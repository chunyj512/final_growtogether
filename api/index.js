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
      
      // 디버깅: 패키지 정보 로그
      console.log(`📦 [recommendRoutine] childId: ${childId}`);
      console.log(`📦 [recommendRoutine] selectedPackages: ${JSON.stringify(child.selectedPackages || [])}`);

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

      // 선택된 패키지 불러오기
      const selectedPackages = child.selectedPackages || [];
      console.log(`📦 [recommendRoutine] 패키지 개수: ${selectedPackages.length}`);
      
      // v2: 패키지 데이터 로드 및 통합
      const pkgs = [];
      let mergedWeights = {};
      let mergedTimeBias = {morning: 1.0, afternoon: 1.0, evening: 1.0};
      const allTagAdds = new Set();
      const allTagRemoves = new Set();
      const allOverrides = [];
      const allGptHints = [];
      let packageSummaries = '';

      if (selectedPackages.length > 0) {
        console.log(`📦 [recommendRoutine] 패키지 조회 시작: ${selectedPackages.join(', ')}`);
        for (const pkgId of selectedPackages) {
          const pkgDoc = await db.collection('packages').doc(pkgId).get();
          if (pkgDoc.exists) {
            const pkgData = pkgDoc.data();
            pkgs.push(pkgData);

            // weights 통합 (곱셈)
            if (pkgData.weights) {
              for (const [tag, weight] of Object.entries(pkgData.weights)) {
                mergedWeights[tag] = (mergedWeights[tag] || 1.0) * weight;
              }
            }

            // timeBias 통합 (곱셈)
            if (pkgData.timeBias) {
              mergedTimeBias.morning *= (pkgData.timeBias.morning || 1.0);
              mergedTimeBias.afternoon *= (pkgData.timeBias.afternoon || 1.0);
              mergedTimeBias.evening *= (pkgData.timeBias.evening || 1.0);
            }

            // tagMapping 통합
            if (pkgData.tagMapping) {
              if (pkgData.tagMapping.add) {
                pkgData.tagMapping.add.forEach((tag) => allTagAdds.add(tag));
              }
              if (pkgData.tagMapping.remove) {
                pkgData.tagMapping.remove.forEach((tag) => allTagRemoves.add(tag));
              }
            }

            // overrides 수집
            if (pkgData.overrides) {
              allOverrides.push(...pkgData.overrides);
            }

            // gptHints 수집
            if (pkgData.gptHints) {
              allGptHints.push(pkgData.gptHints);
            }

            // 예시 일정 포맷팅
            const examples = (pkgData.scheduleExamples || [])
              .map((e) => {
                if (typeof e === 'object' && e.time && e.activity) {
                  return `${e.time} ${e.activity}${e.tip ? ` (${e.tip})` : ''}`;
                }
                return JSON.stringify(e);
              })
              .join('\n      ');

            packageSummaries += `
[패키지: ${pkgData.name || pkgId}]
- 카테고리: ${pkgData.category || ''}
- 철학: ${pkgData.philosophy || ''}
- 목표: ${(pkgData.goals || []).join(', ')}
- 금기: ${(pkgData.contraindications || []).join(', ')}
- 예시 일정:
      ${examples || '없음'}
`;
            console.log(`✅ [recommendRoutine] 패키지 로드 성공: ${pkgId}`);
          } else {
            console.log(`⚠️ [recommendRoutine] 패키지 없음: ${pkgId}`);
          }
        }
        console.log(`📦 [recommendRoutine] weights: ${JSON.stringify(mergedWeights)}`);
        console.log(`📦 [recommendRoutine] timeBias: ${JSON.stringify(mergedTimeBias)}`);
        console.log(`📦 [recommendRoutine] overrides: ${allOverrides.length}개`);
      } else {
        console.log(`⚠️ [recommendRoutine] 선택된 패키지 없음`);
      }

      // v2: 슬롯 스코어링 및 태그 적용
      const scoredSlots = (base.baseRoutine || []).map((slot) => {
        const slotTime = slot.slot || '12:00';
        const hour = parseInt(slotTime.split(':')[0]);
        let timeBiasMultiplier = 1.0;
        
        // 시간대별 가중치 적용
        if (hour >= 6 && hour < 12) {
          timeBiasMultiplier = mergedTimeBias.morning;
        } else if (hour >= 12 && hour < 18) {
          timeBiasMultiplier = mergedTimeBias.afternoon;
        } else {
          timeBiasMultiplier = mergedTimeBias.evening;
        }

        // 태그별 가중치 적용
        let weight = 1.0;
        const slotTags = slot.tags || [];
        for (const tag of slotTags) {
          if (mergedWeights[tag]) {
            weight *= mergedWeights[tag];
          }
        }
        weight *= timeBiasMultiplier;

        // 태그 추가/제거
        const finalTags = [...slotTags];
        allTagAdds.forEach((tag) => {
          if (!finalTags.includes(tag)) finalTags.push(tag);
        });
        const filteredTags = finalTags.filter((tag) => !allTagRemoves.has(tag));

        return {
          ...slot,
          weight,
          tags: filteredTags,
        };
      });

      // v2: overrides 적용
      const applyOverrides = (slots, overrides) => {
        const result = [...slots];
        const inserted = new Set();

        for (const override of overrides) {
          const {when, action, item} = override;
          if (!when || !item) continue;

          const [startTime, endTime] = (when.time || '').split('~');
          if (!startTime || !endTime) continue;

          const startHour = parseInt(startTime.split(':')[0]);
          const startMin = parseInt(startTime.split(':')[1] || '0');
          const endHour = parseInt(endTime.split(':')[0]);
          const endMin = parseInt(endTime.split(':')[1] || '0');

          const itemTime = item.time || '12:00';
          const itemHour = parseInt(itemTime.split(':')[0]);
          const itemMin = parseInt(itemTime.split(':')[1] || '0');

          // 시간 범위 체크
          const itemMinutes = itemHour * 60 + itemMin;
          const startMinutes = startHour * 60 + startMin;
          const endMinutes = endHour * 60 + endMin;

          if (itemMinutes < startMinutes || itemMinutes > endMinutes) continue;

          // 태그 조건 체크
          if (when.ifTagsAny) {
            const slotHasTag = result.some((s) =>
              (s.tags || []).some((t) => when.ifTagsAny.includes(t))
            );
            if (!slotHasTag) continue;
          }

          // 치환 또는 삽입
          if (action === 'replace_or_insert') {
            const idx = result.findIndex(
              (s) => {
                const sTime = s.slot || '12:00';
                const sHour = parseInt(sTime.split(':')[0]);
                const sMin = parseInt(sTime.split(':')[1] || '0');
                const sMinutes = sHour * 60 + sMin;
                return sMinutes >= startMinutes && sMinutes <= endMinutes;
              }
            );
            if (idx >= 0) {
              result[idx] = {...item, tags: item.tags || []};
            } else if (!inserted.has(itemTime)) {
              result.push({...item, tags: item.tags || []});
              inserted.add(itemTime);
            }
          } else if (action === 'insert' && !inserted.has(itemTime)) {
            result.push({...item, tags: item.tags || []});
            inserted.add(itemTime);
          }
        }

        // 시간순 정렬
        return result.sort((a, b) => {
          const aTime = a.slot || a.time || '00:00';
          const bTime = b.slot || b.time || '00:00';
          const aHour = parseInt(aTime.split(':')[0]);
          const aMin = parseInt(aTime.split(':')[1] || '0');
          const bHour = parseInt(bTime.split(':')[0]);
          const bMin = parseInt(bTime.split(':')[1] || '0');
          return aHour * 60 + aMin - (bHour * 60 + bMin);
        });
      };

      const adaptedSlots = applyOverrides(scoredSlots, allOverrides);

      // GPT 힌트 통합
      const mergedGptHints = {
        style: allGptHints.map((h) => h.style).filter(Boolean).join(', ') || '따뜻하고 실용적',
        do: [...new Set(allGptHints.flatMap((h) => h.do || []))],
        dont: [...new Set(allGptHints.flatMap((h) => h.dont || []))],
        lexicon: [...new Set(allGptHints.flatMap((h) => h.lexicon || []))],
      };

      // OpenAI 클라이언트 초기화 (Secrets에서 가져오기)
      const openai = new OpenAI({apiKey: OPENAI_API_KEY_SECRET.value()});

      // GPT 호출 - v2 패키지 정보 포함
      const adaptedRoutineText = adaptedSlots
        .map((s) => `${s.slot || s.time || '12:00'} ${s.activity}${s.tags ? ` [${s.tags.join(', ')}]` : ''}`)
        .join('\n');

      const gptHintsText = `
[작성 스타일]
- 톤: ${mergedGptHints.style}
- DO: ${mergedGptHints.do.join(', ')}
- DON'T: ${mergedGptHints.dont.join(', ')}
- 추천 어휘: ${mergedGptHints.lexicon.join(', ')}
`;

      // 시스템 메시지로 패키지 반영 강조
      const systemMessage = selectedPackages.length > 0
        ? `너는 육아 전문가야. 사용자가 선택한 패키지(${selectedPackages.join(', ')})의 철학과 특성을 반드시 반영해서 일정을 만들어야 해. 패키지의 예시 일정과 목표를 참고하고, 금기 사항은 절대 포함하지 마.`
        : '너는 육아 전문가야. 아이의 나이와 상황에 맞는 일정을 만들어줘.';

      // 프롬프트 간소화 및 패키지 정보 강조
      const prompt = selectedPackages.length > 0
        ? `[중요] 선택한 패키지: ${selectedPackages.join(', ')} - 이 패키지들의 철학과 특성을 반드시 반영해야 해!

${packageSummaries}

[기본 루틴 템플릿]
${adaptedRoutineText}

[요청]
위 패키지 정보를 바탕으로 하루 루틴을 구성하세요.
- 패키지의 철학과 목표를 반영한 활동을 포함하세요
- 패키지의 예시 일정을 참고하세요
- 금기 사항은 절대 포함하지 마세요
${mergedGptHints.lexicon.length > 0 ? `- 팁에 "${mergedGptHints.lexicon.join(', ')}" 같은 어휘를 자연스럽게 사용하세요` : ''}
- 각 활동에 대해 따뜻하고 실용적인 한 줄 팁을 추가하세요
- JSON 배열로 time, activity, tip 필드만 출력하세요`
        : `
[정보]
- 아이 나이: ${child.ageMonth}개월
- 태그: ${child.activeTags?.join(', ') || '없음'}

[기본 루틴]
${adaptedRoutineText}

[요청]
위 정보를 바탕으로 하루 루틴을 구성하세요. 아이의 나이와 태그를 고려하고, 맞벌이 가정의 특성(등원/하원 시간 등)도 반영하세요.
각 활동에 대해 따뜻하고 실용적인 한 줄 팁을 추가하세요.
JSON 배열로 time, activity, tip 필드만 출력하세요.
`;

      // 디버깅: 프롬프트 길이 및 패키지 정보 확인
      console.log(`📝 [recommendRoutine] 프롬프트 길이: ${prompt.length}자`);
      console.log(`📝 [recommendRoutine] 패키지 요약 길이: ${packageSummaries.length}자`);
      console.log(`📝 [recommendRoutine] 적용된 슬롯 수: ${adaptedSlots.length}개`);
      if (selectedPackages.length > 0) {
        console.log(`📝 [recommendRoutine] GPT 힌트: ${JSON.stringify(mergedGptHints)}`);
        console.log(`📝 [recommendRoutine] 시스템 메시지: ${systemMessage}`);
      }

      const gpt = await openai.chat.completions.create({
        model: 'gpt-4o-mini',
        messages: [
          {role: 'system', content: systemMessage},
          {role: 'user', content: prompt},
        ],
        temperature: 0.7,
      });

      const text = gpt.choices[0].message.content;
      console.log(`📝 [recommendRoutine] GPT 응답 길이: ${text.length}자`);
      console.log(`📝 [recommendRoutine] GPT 응답 일부: ${text.substring(0, 200)}...`);
      
      // JSON 파싱 (코드 블록 제거)
      const jsonMatch = text.match(/\[[\s\S]*\]/);
      const items = jsonMatch ? JSON.parse(jsonMatch[0]) : JSON.parse(text);
      console.log(`✅ [recommendRoutine] 파싱된 아이템 수: ${items.length}개`);

      const recId = `${date}_${childId}`;
      await db.collection('routine_recommendations').doc(recId).set({
        childId,
        date,
        items,
        selectedPackages: selectedPackages,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      res.json({
        recId,
        items,
        appliedPackages: selectedPackages,
      });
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
