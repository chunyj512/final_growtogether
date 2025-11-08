/**
 * OpenAI 서비스
 */
const OpenAI = require('openai');
const {defineSecret} = require('firebase-functions/params');

const OPENAI_API_KEY_SECRET = defineSecret('OPENAI_API_KEY');

/**
 * GPT 호출
 */
async function callGpt(systemMessage, prompt, options = {}) {
  const openai = new OpenAI({apiKey: OPENAI_API_KEY_SECRET.value()});

  const gpt = await openai.chat.completions.create({
    model: options.model || 'gpt-4o-mini',
    messages: [
      {role: 'system', content: systemMessage},
      {role: 'user', content: prompt},
    ],
    temperature: options.temperature || 0.7,
  });

  return gpt.choices[0].message.content;
}

/**
 * GPT 응답 파싱 (JSON 배열 추출)
 */
function parseGptResponse(text) {
  const jsonMatch = text.match(/\[[\s\S]*\]/);
  return jsonMatch ? JSON.parse(jsonMatch[0]) : JSON.parse(text);
}

module.exports = {
  callGpt,
  parseGptResponse,
  OPENAI_API_KEY_SECRET,
};

