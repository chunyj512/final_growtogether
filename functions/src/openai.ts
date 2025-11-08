/**
 * OpenAI API 호출 래퍼
 */

import OpenAI from 'openai';
import {defineSecret} from 'firebase-functions/params';

const OPENAI_API_KEY_SECRET = defineSecret('OPENAI_API_KEY');

function getApiKey(): string {
  const envKey = process.env.OPENAI_API_KEY;
  if (envKey) return envKey;
  
  try {
    return OPENAI_API_KEY_SECRET.value();
  } catch {
    throw new Error('OpenAI API key not configured');
  }
}

export async function callOpenAI(
  prompt: string,
  systemMessage: string,
  fallbackSlots: Array<{time?: string; slot?: string; activity: string; tags?: string[]}>
): Promise<Array<{time: string; activity: string; tip: string}>> {
  const openai = new OpenAI({apiKey: getApiKey()});

  try {
    const completion = await openai.chat.completions.create({
      model: 'gpt-4o-mini',
      messages: [
        {role: 'system', content: systemMessage},
        {role: 'user', content: prompt},
      ],
      temperature: 0.7,
    });

    const content = completion.choices[0]?.message?.content || '';
    console.debug(`[callOpenAI] GPT 응답 길이: ${content.length}자`);

    const jsonMatch = content.match(/\[[\s\S]*\]/);
    const jsonStr = jsonMatch ? jsonMatch[0] : content;

    try {
      const items = JSON.parse(jsonStr) as Array<{time: string; activity: string; tip?: string}>;
      console.debug(`[callOpenAI] 파싱 성공: ${items.length}개 아이템`);
      
      return items.map(item => ({
        time: item.time,
        activity: item.activity,
        tip: item.tip || '따뜻하게 함께해요.',
      }));
    } catch (parseError) {
      console.warn(`[callOpenAI] JSON 파싱 실패, fallback 사용: ${parseError}`);
      return fallbackSlots.map(slot => ({
        time: slot.time || slot.slot || '12:00',
        activity: slot.activity,
        tip: '따뜻하게 함께해요.',
      }));
    }
  } catch (error: any) {
    console.error(`[callOpenAI] OpenAI API 에러: ${error.message}`);
    return fallbackSlots.map(slot => ({
      time: slot.time || slot.slot || '12:00',
      activity: slot.activity,
      tip: '따뜻하게 함께해요.',
    }));
  }
}

