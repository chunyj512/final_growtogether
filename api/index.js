const {onRequest} = require('firebase-functions/v2/https');
const {defineSecret} = require('firebase-functions/params');
const admin = require('firebase-admin');
const OpenAI = require('openai');

/**
 * 같이 키우기 Cloud Functions (기본 MVP)
 * - recommendRoutine : AI 일정 추천
 * - checkRoutine     : 루틴 완료 체크 + 포인트 적립
 * - generateDiary    : 하루 일기 생성 (GPT)
 */

admin.initializeApp();
const db = admin.firestore();

// Firebase Secrets 정의
const OPENAI_API_KEY_SECRET = defineSecret('OPENAI_API_KEY');

// ④ OpenAI Chat 프록시 (웹에서 사용)
exports.openaiChat = onRequest(
  {
    cors: true,
    region: 'asia-northeast3',
    secrets: [OPENAI_API_KEY_SECRET],
  },
  async (req, res) => {
    res.set('Access-Control-Allow-Origin', '*');
    res.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');

    if (req.method === 'OPTIONS') return res.status(204).send('');

    try {
      const {model, messages} = req.body;
      
      if (!model || !messages) {
        return res.status(400).json({error: 'model and messages are required'});
      }

      // OpenAI 클라이언트 초기화 (Secrets에서 가져오기)
      const openai = new OpenAI({apiKey: OPENAI_API_KEY_SECRET.value()});

      const gpt = await openai.chat.completions.create({
        model: model || 'gpt-4o-mini',
        messages: messages,
      });

      res.json({
        choices: [{
          message: {
            content: gpt.choices[0].message.content,
          },
        }],
      });
    } catch (err) {
      console.error('🔥 openaiChat error:', err);
      res.status(500).json({error: err.message});
    }
  }
);

// ① AI 루틴 추천
exports.recommendRoutine = onRequest(
  {
    cors: true,
    region: 'asia-northeast3',
    secrets: [OPENAI_API_KEY_SECRET],
  },
  async (req, res) => {
    res.set('Access-Control-Allow-Origin', '*');
    res.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');

    if (req.method === 'OPTIONS') return res.status(204).send('');

    try {
      const {childId, date} = req.body;
      if (!childId || !date) {
        return res.status(400).json({error: 'childId and date are required'});
      }

      const childDoc = await db.collection('children').doc(childId).get();
      if (!childDoc.exists) {
        return res.status(404).json({error: 'child not found'});
      }
      const child = childDoc.data();

      // 기본 루틴 불러오기
      const tmplSnap = await db
        .collection('routine_templates')
        .where('ageMin', '<=', child.ageMonth)
        .where('ageMax', '>=', child.ageMonth)
        .limit(1)
        .get();

      if (tmplSnap.empty) {
        return res.status(404).json({error: 'No template found for this age'});
      }

      const base = tmplSnap.docs[0].data();

      // OpenAI 클라이언트 초기화 (Secrets에서 가져오기)
      const openai = new OpenAI({apiKey: OPENAI_API_KEY_SECRET.value()});

      // GPT 호출
      const prompt = `
[정보]
- 아이 나이: ${child.ageMonth}개월
- 태그: ${child.activeTags?.join(', ') || '없음'}

[루틴 초안]
${base.baseRoutine?.map((r) => `${r.slot} ${r.activity}`).join('\n') || '없음'}

[요청]
위 루틴을 간결하고 따뜻하게 다듬고, 각 시간별로 한 줄 팁을 추가하세요.
JSON 배열로 time, activity, tip 필드만 출력.
`;

      const gpt = await openai.chat.completions.create({
        model: 'gpt-4o-mini',
        messages: [{role: 'user', content: prompt}],
        temperature: 0.7,
      });

      const text = gpt.choices[0].message.content;
      // JSON 파싱 (코드 블록 제거)
      const jsonMatch = text.match(/\[[\s\S]*\]/);
      const items = jsonMatch ? JSON.parse(jsonMatch[0]) : JSON.parse(text);

      const recId = `${date}_${childId}`;
      await db.collection('routine_recommendations').doc(recId).set({
        childId,
        date,
        items,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      res.json({recId, items});
    } catch (err) {
      console.error('🔥 recommendRoutine error:', err);
      res.status(500).json({error: err.message});
    }
  }
);

// ② 루틴 체크 + 포인트
exports.checkRoutine = onRequest(
  {
    cors: true,
    region: 'asia-northeast3',
  },
  async (req, res) => {
    res.set('Access-Control-Allow-Origin', '*');
    res.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');

    if (req.method === 'OPTIONS') return res.status(204).send('');

    try {
      const {recId, time, completed, userId} = req.body;
      if (!recId || !userId) {
        return res.status(400).json({error: 'recId and userId are required'});
      }

      const userRef = db.collection('users').doc(userId);
      const userDoc = await userRef.get();

      if (!userDoc.exists) {
        return res.status(404).json({error: 'user not found'});
      }

      const user = userDoc.data();
      const newPoints = (user.points || 0) + (completed ? 10 : 0);

      await userRef.update({points: newPoints});
      await db.collection('routine_logs').add({
        recId,
        time,
        completed,
        userId,
        completedAt: admin.firestore.FieldValue.serverTimestamp(),
        point: completed ? 10 : 0,
      });

      res.json({ok: true, addedPoint: completed ? 10 : 0, totalPoints: newPoints});
    } catch (err) {
      console.error('🔥 checkRoutine error:', err);
      res.status(500).json({error: err.message});
    }
  }
);

// ③ 하루 일기 생성
exports.generateDiary = onRequest(
  {
    cors: true,
    region: 'asia-northeast3',
    secrets: [OPENAI_API_KEY_SECRET],
  },
  async (req, res) => {
    res.set('Access-Control-Allow-Origin', '*');
    res.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');

    if (req.method === 'OPTIONS') return res.status(204).send('');

    try {
      const {childId, date, selectedTimes, userNote} = req.body;
      if (!childId || !date) {
        return res.status(400).json({error: 'childId and date are required'});
      }

      const recDoc = await db
        .collection('routine_recommendations')
        .doc(`${date}_${childId}`)
        .get();

      if (!recDoc.exists) {
        return res.status(404).json({error: 'routine recommendation not found'});
      }

      const recData = recDoc.data();
      const items = (recData.items || []).filter((i) =>
        selectedTimes ? selectedTimes.includes(i.time) : true
      );

      // OpenAI 클라이언트 초기화 (Secrets에서 가져오기)
      const openai = new OpenAI({apiKey: OPENAI_API_KEY_SECRET.value()});

      const prompt = `
[루틴 요약]
${items.map((i) => `${i.time} ${i.activity} (${i.tip || ''})`).join('\n')}
[부모 메모]
${userNote || '없음'}
아이의 하루를 부모 시점의 짧은 일기로 써줘. 따뜻하게, 한글로.
`;

      const gpt = await openai.chat.completions.create({
        model: 'gpt-4o-mini',
        messages: [{role: 'user', content: prompt}],
        temperature: 0.7,
      });

      const diary = gpt.choices[0].message.content;
      res.json({preview: diary, pointsToUse: 50});
    } catch (err) {
      console.error('🔥 generateDiary error:', err);
      res.status(500).json({error: err.message});
    }
  }
);
