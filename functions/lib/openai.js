"use strict";
/**
 * OpenAI API 호출 래퍼
 */
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.callOpenAI = callOpenAI;
const openai_1 = __importDefault(require("openai"));
const params_1 = require("firebase-functions/params");
const OPENAI_API_KEY_SECRET = (0, params_1.defineSecret)('OPENAI_API_KEY');
function getApiKey() {
    const envKey = process.env.OPENAI_API_KEY;
    if (envKey)
        return envKey;
    try {
        return OPENAI_API_KEY_SECRET.value();
    }
    catch {
        throw new Error('OpenAI API key not configured');
    }
}
async function callOpenAI(prompt, systemMessage, fallbackSlots) {
    const openai = new openai_1.default({ apiKey: getApiKey() });
    try {
        const completion = await openai.chat.completions.create({
            model: 'gpt-4o-mini',
            messages: [
                { role: 'system', content: systemMessage },
                { role: 'user', content: prompt },
            ],
            temperature: 0.7,
        });
        const content = completion.choices[0]?.message?.content || '';
        console.debug(`[callOpenAI] GPT 응답 길이: ${content.length}자`);
        const jsonMatch = content.match(/\[[\s\S]*\]/);
        const jsonStr = jsonMatch ? jsonMatch[0] : content;
        try {
            const items = JSON.parse(jsonStr);
            console.debug(`[callOpenAI] 파싱 성공: ${items.length}개 아이템`);
            return items.map(item => ({
                time: item.time,
                activity: item.activity,
                tip: item.tip || '따뜻하게 함께해요.',
            }));
        }
        catch (parseError) {
            console.warn(`[callOpenAI] JSON 파싱 실패, fallback 사용: ${parseError}`);
            return fallbackSlots.map(slot => ({
                time: slot.time || slot.slot || '12:00',
                activity: slot.activity,
                tip: '따뜻하게 함께해요.',
            }));
        }
    }
    catch (error) {
        console.error(`[callOpenAI] OpenAI API 에러: ${error.message}`);
        return fallbackSlots.map(slot => ({
            time: slot.time || slot.slot || '12:00',
            activity: slot.activity,
            tip: '따뜻하게 함께해요.',
        }));
    }
}
//# sourceMappingURL=openai.js.map