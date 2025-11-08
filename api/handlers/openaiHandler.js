/**
 * OpenAI 프록시 HTTP 핸들러
 */
const {onRequest} = require('firebase-functions/v2/https');
const OpenAI = require('openai');
const {OPENAI_API_KEY_SECRET} = require('../services/openaiService');

/**
 * CORS 헤더 설정 헬퍼
 */
function setCorsHeaders(res) {
  res.set('Access-Control-Allow-Origin', '*');
  res.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');
}

/**
 * OpenAI Chat 프록시 (웹에서 사용)
 */
exports.openaiChat = onRequest(
  {
    cors: true,
    region: 'asia-northeast3',
    secrets: [OPENAI_API_KEY_SECRET],
  },
  async (req, res) => {
    setCorsHeaders(res);

    if (req.method === 'OPTIONS') return res.status(204).send('');

    try {
      const {model, messages} = req.body;
      
      if (!model || !messages) {
        return res.status(400).json({error: 'model and messages are required'});
      }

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

