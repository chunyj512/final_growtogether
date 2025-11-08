/**
 * recommendRoutineV2 - 일정 추천 엔진 v2
 */

import {onRequest} from 'firebase-functions/v2/https';
import {defineSecret} from 'firebase-functions/params';
import * as admin from 'firebase-admin';
import {timeToZone} from './lib/time';
import {mergeMultiply} from './lib/merge';
import {applyOverrides, applyDynamicRules, Slot} from './lib/overrides';
import {randomizeTime, chooseVariantByTag, ensureDiversity} from './lib/randomize';
import {callOpenAI} from './openai';

if (!admin.apps.length) admin.initializeApp();
const db = admin.firestore();

const OPENAI_API_KEY_SECRET = defineSecret('OPENAI_API_KEY');

function pickRhythm(child: any): 'balanced' | 'active_morning' | 'evening_gentle' {
  const sleepPattern = child.sleepPattern || 'regular';
  
  if (sleepPattern === 'early') return 'active_morning';
  if (sleepPattern === 'late') return 'evening_gentle';
  
  const rand = Math.random();
  if (rand < 0.5) return 'balanced';
  if (rand < 0.8) return 'active_morning';
  return 'evening_gentle';
}

function mergeHints(hints: Array<any>): {
  style: string;
  do: string[];
  dont: string[];
  lexicon: string[];
} {
  return {
    style: hints.map(h => h.style).filter(Boolean).join(', ') || '따뜻하고 실용적',
    do: [...new Set(hints.flatMap(h => h.do || []))],
    dont: [...new Set(hints.flatMap(h => h.dont || []))],
    lexicon: [...new Set(hints.flatMap(h => h.lexicon || []))],
  };
}

function buildPrompt(
  child: any,
  pkgs: Array<any>,
  slots: Slot[],
  gptHints: {style: string; do: string[]; dont: string[]; lexicon: string[]}
): string {
  const packageSummaries = pkgs.map(p => {
    const examples = (p.scheduleExamples || [])
      .map((e: any) => {
        if (typeof e === 'object' && e.time && e.activity) {
          return `${e.time} ${e.activity}${e.tip ? ` (${e.tip})` : ''}`;
        }
        return JSON.stringify(e);
      })
      .join('\n      ');

    return `
[패키지: ${p.name || p.id}]
- 철학: ${p.philosophy || ''}
- 목표: ${(p.goals || []).join(', ')}
- 금기: ${(p.contraindications || []).join(', ')}
- 예시 일정:
      ${examples || '없음'}`;
  }).join('\n');

  const templateText = slots
    .map(s => {
      const time = s.slot || s.time || '12:00';
      const tags = (s.tags || []).join(', ');
      return `${time} ${s.activity}${tags ? ` [${tags}]` : ''}`;
    })
    .join('\n');

  return `[정보]
- 아이 나이: ${child.ageMonth}개월
- 선택 팩: ${pkgs.map(p => p.name || p.id).join(', ')}

${packageSummaries}

- 스타일: ${gptHints.style}
- DO: ${gptHints.do.join(', ') || '없음'}
- DON'T: ${gptHints.dont.join(', ') || '없음'}
- 사용할 어휘: ${gptHints.lexicon.join(', ') || '없음'}

[참고 템플릿] (복붙 금지, 참고만)
${templateText}

[요청]
- 위 참고 구조를 그대로 복사하지 말고, 아이 나이/선택 팩 철학에 맞춘 하루 루틴을 새로 구성하세요.
- 시간은 ±30분 범위에서 조정해도 됩니다.
- 각 항목에는 따뜻하고 실용적인 한 줄 팁을 넣으세요.
- 오직 JSON 배열만 반환하세요. (time, activity, tip)
- 설명이나 추가 텍스트 없이 JSON만 출력하세요.`;
}

function buildSystemMessage(pkgs: Array<any>): string {
  if (pkgs.length > 0) {
    const pkgNames = pkgs.map(p => p.name || p.id).join(', ');
    return `너는 육아 전문가야. 사용자가 선택한 패키지(${pkgNames})의 철학과 특성을 반드시 반영해서 일정을 만들어야 해. 패키지의 예시 일정과 목표를 참고하고, 금기 사항은 절대 포함하지 마. 참고 템플릿을 그대로 복사하지 말고 새롭게 구성해줘.`;
  }
  return '너는 육아 전문가야. 아이의 나이와 상황에 맞는 일정을 만들어줘. 참고 템플릿을 그대로 복사하지 말고 새롭게 구성해줘.';
}

export const recommendRoutineV2 = onRequest(
  {
    cors: true,
    region: 'asia-northeast3',
    secrets: [OPENAI_API_KEY_SECRET],
  },
  async (req, res) => {
    res.set('Access-Control-Allow-Origin', '*');
    res.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');

    if (req.method === 'OPTIONS') {
      res.status(204).send('');
      return;
    }

    try {
      const {childId, date, forceRegenerate: _forceRegenerate, noRandom} = req.body;
      
      if (!childId || !date) {
        res.status(400).json({error: 'childId and date are required'});
        return;
      }

      console.debug(`[recommendRoutineV2] 시작: childId=${childId}, date=${date}`);

      const cdoc = await db.collection('children').doc(childId).get();
      if (!cdoc.exists) {
        res.status(404).json({error: 'child not found'});
        return;
      }
      const child = cdoc.data()!;
      console.debug(`[recommendRoutineV2] child 로드: ageMonth=${child.ageMonth}, sleepPattern=${child.sleepPattern}`);

      const rhythm = pickRhythm(child);
      console.debug(`[recommendRoutineV2] 선택된 리듬: ${rhythm}`);

      const tsnap = await db.collection('routine_templates')
        .where('ageMin', '<=', child.ageMonth)
        .where('ageMax', '>=', child.ageMonth)
        .where('rhythmType', '==', rhythm)
        .limit(1)
        .get();

      let base: any;
      if (tsnap.empty) {
        const fallbackSnap = await db.collection('routine_templates')
          .where('ageMin', '<=', child.ageMonth)
          .where('ageMax', '>=', child.ageMonth)
          .limit(1)
          .get();
        
        if (fallbackSnap.empty) {
          res.status(404).json({error: 'template not found'});
          return;
        }
        
        base = fallbackSnap.docs[0].data();
        console.debug(`[recommendRoutineV2] 기본 템플릿 사용: ${fallbackSnap.docs[0].id}`);
      } else {
        base = tsnap.docs[0].data();
        console.debug(`[recommendRoutineV2] 템플릿 사용: ${tsnap.docs[0].id}`);
      }

      let slots: Slot[] = (base.baseRoutine || []).map((s: any) => ({
        ...s,
        time: s.slot || s.time || '12:00',
        weight: 1.0,
      }));

      const pkgIds: string[] = child.selectedPackages || [];
      console.debug(`[recommendRoutineV2] 패키지 ID: ${pkgIds.join(', ')}`);
      
      const pkgDocs = await Promise.all(
        pkgIds.map(id => db.collection('packages').doc(id).get())
      );
      const pkgs = pkgDocs.filter(d => d.exists).map(d => d.data()!);
      console.debug(`[recommendRoutineV2] 패키지 로드: ${pkgs.length}개`);

      const weights = mergeMultiply(pkgs.map(p => p.weights || {}));
      const bias = mergeMultiply(pkgs.map(p => p.timeBias || {}));

      slots = slots.map((s: Slot) => {
        let w = 1.0;
        for (const t of (s.tags || [])) {
          w *= (weights[t] ?? 1.0);
        }
        const zone = timeToZone(s.time || s.slot || '12:00');
        w *= (bias[zone] ?? 1.0);
        return {...s, weight: w};
      });

      const overrides = pkgs.flatMap(p => p.overrides || []);
      slots = applyOverrides(slots, overrides, {});
      console.debug(`[recommendRoutineV2] 오버라이드 적용: ${overrides.length}개`);

      const dyn = pkgs.flatMap(p => p.dynamicRules || []);
      slots = applyDynamicRules(slots, dyn, {
        eveningWindowShort: false,
        weatherBad: false,
      });

      if (!noRandom) {
        slots = slots.map((s: Slot) => ({
          ...s,
          time: randomizeTime(s.time || s.slot || '12:00', 15),
          activity: chooseVariantByTag(s.activity, s.tags),
        }));
        slots = ensureDiversity(slots);
        console.debug(`[recommendRoutineV2] 랜덤 변주 적용`);
      }

      const gptHints = mergeHints(pkgs.map(p => p.gptHints || {}));
      const systemMessage = buildSystemMessage(pkgs);
      const prompt = buildPrompt(child, pkgs, slots, gptHints);
      
      console.debug(`[recommendRoutineV2] GPT 프롬프트 길이: ${prompt.length}자`);

      const items = await callOpenAI(
        prompt,
        systemMessage,
        slots.map(s => ({
          time: s.time || s.slot,
          slot: s.slot,
          activity: s.activity,
          tags: s.tags,
        }))
      );
      console.debug(`[recommendRoutineV2] GPT 응답: ${items.length}개 아이템`);

      items.sort((a, b) => {
        const [aH, aM] = a.time.split(':').map(Number);
        const [bH, bM] = b.time.split(':').map(Number);
        return (aH * 60 + aM) - (bH * 60 + bM);
      });

      const recId = `${date}_${childId}`;
      await db.collection('routine_recommendations').doc(recId).set({
        childId,
        date,
        items,
        appliedPackages: pkgIds,
        rhythm,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      console.debug(`[recommendRoutineV2] 저장 완료: ${recId}`);

      res.json({
        recId,
        appliedPackages: pkgIds,
        items,
      });
    } catch (error: any) {
      console.error('[recommendRoutineV2] 에러:', error);
      res.status(500).json({error: error.message});
    }
  }
);

