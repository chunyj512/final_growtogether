/**
 * 일기 관련 HTTP 핸들러
 */
const {onRequest} = require('firebase-functions/v2/https');
const {OPENAI_API_KEY_SECRET} = require('../services/openaiService');
const {generateDiary} = require('../services/diaryService');

/**
 * CORS 헤더 설정 헬퍼
 */
function setCorsHeaders(res) {
  res.set('Access-Control-Allow-Origin', '*');
  res.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');
}

/**
 * 하루 일기 생성 핸들러
 */
exports.generateDiary = onRequest(
  {
    cors: true,
    region: 'asia-northeast3',
    secrets: [OPENAI_API_KEY_SECRET],
  },
  async (req, res) => {
    setCorsHeaders(res);

    if (req.method === 'OPTIONS') return res.status(204).send('');

    try {
      const {childId, date, selectedTimes, userNote, activities} = req.body;
      if (!childId || !date) {
        return res.status(400).json({error: 'childId and date are required'});
      }

      const result = await generateDiary(childId, date, selectedTimes, userNote, activities);
      res.json(result);
    } catch (err) {
      console.error('🔥 generateDiary error:', err);
      res.status(500).json({error: err.message});
    }
  }
);

