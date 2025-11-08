// 기존 openaiChat 함수는 api 코드베이스로 이동되었으므로 비활성화
// const {onRequest} = require('firebase-functions/v2/https');
// const {initializeApp} = require('firebase-admin/app');
// const OpenAI = require('openai');

// // Firebase 초기화
// initializeApp();

// exports.openaiChat = onRequest(
//   {
//     cors: true,
//     region: 'asia-northeast3',
//     secrets: ['OPENAI_API_KEY'],
//   },
//   async (req, res) => {
//     res.set('Access-Control-Allow-Origin', '*');
//     res.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
//     res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');

//     if (req.method === 'OPTIONS') return res.status(204).send('');
//     if (req.method !== 'POST') return res.status(405).json({error: 'Method not allowed'});

//     try {
//       // body 파싱 보정
//       const body = typeof req.body === 'string' ? JSON.parse(req.body) : req.body;
//       const {model, messages} = body;

//       if (!model || !messages || !Array.isArray(messages)) {
//         return res.status(400).json({
//           error: 'Invalid request body. Required: {model: string, messages: array}',
//         });
//       }

//       const apiKey = process.env.OPENAI_API_KEY;
//       if (!apiKey) {
//         return res.status(500).json({error: 'OpenAI API key not configured'});
//       }

//       const openai = new OpenAI({apiKey});

//       const completion = await openai.chat.completions.create({
//         model,
//         messages,
//         temperature: 0.7,
//       });

//       return res.status(200).json(completion);
//     } catch (error) {
//       console.error('🔥 OpenAI API Error:', error);
      
//       // OpenAI API 에러 처리
//       if (error.status === 429) {
//         return res.status(429).json({
//           error: 'OpenAI API quota exceeded',
//           message: 'Please check your OpenAI account billing and quota limits.',
//           details: error.message,
//         });
//       }
      
//       if (error.status === 401) {
//         return res.status(401).json({
//           error: 'OpenAI API authentication failed',
//           message: 'Please check your API key configuration.',
//         });
//       }
      
//       return res.status(500).json({
//         error: 'Internal server error',
//         message: error.message,
//       });
//     }
//   }
// );
