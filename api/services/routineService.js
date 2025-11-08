/**
 * 루틴 추천 서비스 (V2 로직 통합)
 */
const admin = require('firebase-admin');
const {db} = require('../config/db');
const {timeToMinutes, getTimePeriod, sortSlotsByTime} = require('../utils/timeUtils');
const {callGpt, parseGptResponse} = require('./openaiService');

/**
 * 리듬 선택 (V2 로직)
 */
function pickRhythm(child) {
  const sleepPattern = child.sleepPattern || 'regular';
  
  if (sleepPattern === 'early') return 'active_morning';
  if (sleepPattern === 'late') return 'evening_gentle';
  
  const rand = Math.random();
  if (rand < 0.5) return 'balanced';
  if (rand < 0.8) return 'active_morning';
  return 'evening_gentle';
}

/**
 * 시간을 시간대(zone)로 변환 (V2 로직)
 */
function timeToZone(time) {
  const hour = parseInt(time.split(':')[0]);
  if (hour >= 6 && hour < 12) return 'morning';
  if (hour >= 12 && hour < 18) return 'afternoon';
  return 'evening';
}

/**
 * 가중치 곱셈 병합 (V2 로직)
 */
function mergeMultiply(objs) {
  const result = {};
  for (const obj of objs) {
    for (const [key, value] of Object.entries(obj)) {
      result[key] = (result[key] ?? 1.0) * value;
    }
  }
  return result;
}

/**
 * 시간 랜덤화 (V2 로직)
 */
function randomizeTime(time, variance = 15) {
  const minutes = timeToMinutes(time);
  const varianceMinutes = Math.floor(Math.random() * (variance * 2 + 1)) - variance;
  const newMinutes = Math.max(0, Math.min(1439, minutes + varianceMinutes));
  const hour = Math.floor(newMinutes / 60);
  const min = newMinutes % 60;
  return `${String(hour).padStart(2, '0')}:${String(min).padStart(2, '0')}`;
}

/**
 * 태그별 변형 선택 (V2 로직)
 */
const VARIANTS = {
  play: ['감각 놀이', '도형 맞추기', '음악 흔들기', '블록 쌓기', '퍼즐 맞추기'],
  practical_life: ['컵 따르기', '쌀 옮기기', '장난감 정리', '옷 접기 도움'],
  language: ['책 읽기', '그림 이야기하기', '사물 이름 맞추기', '동요 부르기'],
  outdoor: ['동네 산책', '놀이터 짧은 방문', '마당 관찰', '바깥 공기 쐬기'],
  bonding: ['하루 이야기 나누기', '포옹 20초', '사진 함께 보기', '눈 맞춤 인사'],
  sleep: ['낮잠 준비', '조용한 시간', '조명 낮추기', '편안한 자세'],
  meal: ['아침 식사', '점심 식사', '간식 정리 도움', '함께 식사 준비'],
};

function chooseVariantByTag(originalActivity, tags) {
  if (!tags || tags.length === 0) return originalActivity;

  for (const tag of tags) {
    if (VARIANTS[tag] && VARIANTS[tag].length > 0) {
      const variants = VARIANTS[tag];
      const randomVariant = variants[Math.floor(Math.random() * variants.length)];
      if (originalActivity.includes('놀이') || originalActivity.includes('활동')) {
        return randomVariant;
      }
      return `${originalActivity} (${randomVariant})`;
    }
  }

  return originalActivity;
}

/**
 * 다양성 보장 (V2 로직)
 */
function ensureDiversity(slots) {
  const result = [];
  let consecutiveTagCount = 0;
  let lastTag = null;

  for (const slot of slots) {
    const tags = slot.tags || [];
    const primaryTag = tags[0] || 'other';

    if (primaryTag === lastTag) {
      consecutiveTagCount++;
      if (consecutiveTagCount >= 2) {
        const insertTag = Math.random() > 0.5 ? 'bonding' : 'language';
        const insertTime = slot.time || slot.slot || '12:00';
        const insertMinutes = timeToMinutes(insertTime) - 30;
        
        if (insertMinutes >= 0) {
          const hour = Math.floor(insertMinutes / 60);
          const min = insertMinutes % 60;
          result.push({
            time: `${String(hour).padStart(2, '0')}:${String(min).padStart(2, '0')}`,
            slot: `${String(hour).padStart(2, '0')}:${String(min).padStart(2, '0')}`,
            activity: insertTag === 'bonding' ? '하루 이야기 나누기' : '책 읽기',
            tags: [insertTag],
            weight: 1.0,
          });
        }
        consecutiveTagCount = 0;
      }
    } else {
      consecutiveTagCount = 0;
    }

    lastTag = primaryTag;
    result.push(slot);
  }

  return result;
}

/**
 * 동적 규칙 적용 (V2 로직 - 골격만)
 */
function applyDynamicRules(slots, rules, context) {
  if (!rules || rules.length === 0) return slots;
  console.debug(`[applyDynamicRules] ${rules.length}개 규칙 적용 (골격만)`);
  return slots;
}

/**
 * 아이 정보와 루틴 템플릿 로드 (V2 로직 - 리듬 기반)
 */
async function loadChildAndTemplate(childId) {
  const childDoc = await db.collection('children').doc(childId).get();
  if (!childDoc.exists) {
    throw new Error('child not found');
  }
  const child = childDoc.data();

  // 리듬 선택
  const rhythm = pickRhythm(child);
  console.debug(`[loadChildAndTemplate] 선택된 리듬: ${rhythm}`);

  // 리듬 기반 템플릿 조회
  let tmplSnap = await db
    .collection('routine_templates')
    .where('ageMin', '<=', child.ageMonth)
    .where('ageMax', '>=', child.ageMonth)
    .where('rhythmType', '==', rhythm)
    .limit(1)
    .get();

  // 리듬 기반 템플릿이 없으면 기본 템플릿 사용
  if (tmplSnap.empty) {
    console.debug(`[loadChildAndTemplate] 리듬 기반 템플릿 없음, 기본 템플릿 사용`);
    tmplSnap = await db
      .collection('routine_templates')
      .where('ageMin', '<=', child.ageMonth)
      .where('ageMax', '>=', child.ageMonth)
      .limit(1)
      .get();
  }

  if (tmplSnap.empty) {
    throw new Error('No template found for this age');
  }

  return {
    child,
    template: tmplSnap.docs[0].data(),
    rhythm,
  };
}

/**
 * 패키지 데이터 로드 및 통합
 */
async function loadAndMergePackages(selectedPackages) {
  if (!selectedPackages || selectedPackages.length === 0) {
    return {
      mergedWeights: {},
      mergedTimeBias: {morning: 1.0, afternoon: 1.0, evening: 1.0},
      tagAdds: new Set(),
      tagRemoves: new Set(),
      overrides: [],
      gptHints: [],
      packageSummaries: '',
    };
  }

  const mergedWeights = {};
  const mergedTimeBias = {morning: 1.0, afternoon: 1.0, evening: 1.0};
  const tagAdds = new Set();
  const tagRemoves = new Set();
  const overrides = [];
  const gptHints = [];
  let packageSummaries = '';

  console.log(`📦 [loadAndMergePackages] 패키지 조회 시작: ${selectedPackages.join(', ')}`);

  for (const pkgId of selectedPackages) {
    const pkgDoc = await db.collection('packages').doc(pkgId).get();
    if (!pkgDoc.exists) {
      console.log(`⚠️ [loadAndMergePackages] 패키지 없음: ${pkgId}`);
      continue;
    }

    const pkgData = pkgDoc.data();

    // weights 통합
    if (pkgData.weights) {
      for (const [tag, weight] of Object.entries(pkgData.weights)) {
        mergedWeights[tag] = (mergedWeights[tag] || 1.0) * weight;
      }
    }

    // timeBias 통합
    if (pkgData.timeBias) {
      mergedTimeBias.morning *= (pkgData.timeBias.morning || 1.0);
      mergedTimeBias.afternoon *= (pkgData.timeBias.afternoon || 1.0);
      mergedTimeBias.evening *= (pkgData.timeBias.evening || 1.0);
    }

    // tagMapping 통합
    if (pkgData.tagMapping) {
      if (pkgData.tagMapping.add) {
        pkgData.tagMapping.add.forEach((tag) => tagAdds.add(tag));
      }
      if (pkgData.tagMapping.remove) {
        pkgData.tagMapping.remove.forEach((tag) => tagRemoves.add(tag));
      }
    }

    // overrides 수집
    if (pkgData.overrides) {
      overrides.push(...pkgData.overrides);
    }

    // gptHints 수집
    if (pkgData.gptHints) {
      gptHints.push(pkgData.gptHints);
    }

    // 패키지 요약 생성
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

    console.log(`✅ [loadAndMergePackages] 패키지 로드 성공: ${pkgId}`);
  }

  console.log(`📦 [loadAndMergePackages] weights: ${JSON.stringify(mergedWeights)}`);
  console.log(`📦 [loadAndMergePackages] timeBias: ${JSON.stringify(mergedTimeBias)}`);
  console.log(`📦 [loadAndMergePackages] overrides: ${overrides.length}개`);

  return {
    mergedWeights,
    mergedTimeBias,
    tagAdds,
    tagRemoves,
    overrides,
    gptHints,
    packageSummaries,
  };
}

/**
 * 슬롯에 가중치 및 태그 적용 (V2 로직 - mergeMultiply 사용)
 */
function scoreSlots(baseRoutine, packageData, pkgs) {
  // V2 방식: mergeMultiply 사용
  const weights = mergeMultiply(pkgs.map(p => p.weights || {}));
  const bias = mergeMultiply(pkgs.map(p => p.timeBias || {}));

  return (baseRoutine || []).map((slot) => {
    const slotTime = slot.slot || slot.time || '12:00';
    
    // 태그별 가중치 적용
    let weight = 1.0;
    const slotTags = slot.tags || [];
    for (const tag of slotTags) {
      weight *= (weights[tag] ?? 1.0);
    }
    
    // 시간대 편향 적용
    const zone = timeToZone(slotTime);
    weight *= (bias[zone] ?? 1.0);

    return {
      ...slot,
      time: slot.time || slot.slot || '12:00',
      weight,
      tags: slotTags,
    };
  });
}

/**
 * 오버라이드 적용
 */
function applyOverrides(slots, overrides) {
  if (!overrides || overrides.length === 0) {
    return sortSlotsByTime(slots);
  }

  const result = [...slots];
  const inserted = new Set();

  for (const override of overrides) {
    const {when, action, item} = override;
    if (!when || !item) continue;

    const [startTime, endTime] = (when.time || '').split('~');
    if (!startTime || !endTime) continue;

    const itemTime = item.time || '12:00';
    const itemMinutes = timeToMinutes(itemTime);
    const startMinutes = timeToMinutes(startTime);
    const endMinutes = timeToMinutes(endTime);

    // 시간 범위 체크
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
      const idx = result.findIndex((s) => {
        const sTime = s.slot || '12:00';
        const sMinutes = timeToMinutes(sTime);
        return sMinutes >= startMinutes && sMinutes <= endMinutes;
      });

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

  return sortSlotsByTime(result);
}

/**
 * GPT 힌트 통합 (V2 로직)
 */
function mergeGptHints(gptHints) {
  if (!gptHints || gptHints.length === 0) {
    return {
      style: '따뜻하고 실용적',
      do: [],
      dont: [],
      lexicon: [],
    };
  }

  return {
    style: gptHints.map((h) => h.style).filter(Boolean).join(', ') || '따뜻하고 실용적',
    do: [...new Set(gptHints.flatMap((h) => h.do || []))],
    dont: [...new Set(gptHints.flatMap((h) => h.dont || []))],
    lexicon: [...new Set(gptHints.flatMap((h) => h.lexicon || []))],
  };
}

/**
 * 시스템 메시지 생성 (V2 로직)
 */
function buildSystemMessage(pkgs) {
  if (pkgs.length > 0) {
    const pkgNames = pkgs.map(p => p.name || p.id).join(', ');
    return `너는 육아 전문가야. 사용자가 선택한 패키지(${pkgNames})의 철학과 특성을 반드시 반영해서 일정을 만들어야 해. 패키지의 예시 일정과 목표를 참고하고, 금기 사항은 절대 포함하지 마. 참고 템플릿을 그대로 복사하지 말고 새롭게 구성해줘.`;
  }
  return '너는 육아 전문가야. 아이의 나이와 상황에 맞는 일정을 만들어줘. 참고 템플릿을 그대로 복사하지 말고 새롭게 구성해줘.';
}

/**
 * GPT 프롬프트 생성 (V2 로직)
 */
function buildPrompt(child, pkgs, slots, gptHints) {
  const packageSummaries = pkgs.map(p => {
    const examples = (p.scheduleExamples || [])
      .map((e) => {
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

/**
 * AI 루틴 추천 메인 함수 (V2 로직 통합)
 */
async function generateRoutineRecommendation(childId, date, options = {}) {
  const {forceRegenerate, noRandom} = options;
  
  // 1. 아이 정보 및 템플릿 로드 (리듬 기반)
  const {child, template, rhythm} = await loadChildAndTemplate(childId);
  const selectedPackages = child.selectedPackages || [];
  
  console.log(`📦 [generateRoutineRecommendation] childId: ${childId}, rhythm: ${rhythm}`);
  console.log(`📦 [generateRoutineRecommendation] selectedPackages: ${JSON.stringify(selectedPackages)}`);

  // 2. 기본 슬롯 준비
  let slots = (template.baseRoutine || []).map((s) => ({
    ...s,
    time: s.slot || s.time || '12:00',
    weight: 1.0,
  }));

  // 3. 패키지 데이터 로드
  const pkgDocs = await Promise.all(
    selectedPackages.map(id => db.collection('packages').doc(id).get())
  );
  const pkgs = pkgDocs.filter(d => d.exists).map(d => d.data());
  console.log(`📦 [generateRoutineRecommendation] 패키지 로드: ${pkgs.length}개`);

  // 4. 슬롯 스코어링 (V2 방식)
  slots = scoreSlots(slots, null, pkgs);

  // 5. 오버라이드 적용
  const overrides = pkgs.flatMap(p => p.overrides || []);
  slots = applyOverrides(slots, overrides);
  console.log(`📦 [generateRoutineRecommendation] 오버라이드 적용: ${overrides.length}개`);

  // 6. 동적 규칙 적용
  const dyn = pkgs.flatMap(p => p.dynamicRules || []);
  slots = applyDynamicRules(slots, dyn, {
    eveningWindowShort: false,
    weatherBad: false,
  });

  // 7. 랜덤화 (옵션)
  if (!noRandom) {
    slots = slots.map((s) => ({
      ...s,
      time: randomizeTime(s.time || s.slot || '12:00', 15),
      activity: chooseVariantByTag(s.activity, s.tags),
    }));
    slots = ensureDiversity(slots);
    console.log(`📦 [generateRoutineRecommendation] 랜덤 변주 적용`);
  }

  // 8. GPT 힌트 통합
  const gptHints = mergeGptHints(pkgs.map(p => p.gptHints || {}));
  const systemMessage = buildSystemMessage(pkgs);
  const prompt = buildPrompt(child, pkgs, slots, gptHints);

  console.log(`📝 [generateRoutineRecommendation] 프롬프트 길이: ${prompt.length}자`);
  console.log(`📝 [generateRoutineRecommendation] 적용된 슬롯 수: ${slots.length}개`);

  // 9. GPT 호출
  const gptResponse = await callGpt(systemMessage, prompt);
  console.log(`📝 [generateRoutineRecommendation] GPT 응답 길이: ${gptResponse.length}자`);

  // 10. 응답 파싱
  let items;
  try {
    items = parseGptResponse(gptResponse);
  } catch (parseError) {
    console.warn(`[generateRoutineRecommendation] JSON 파싱 실패, fallback 사용: ${parseError}`);
    // Fallback: 슬롯을 그대로 사용
    items = slots.map(s => ({
      time: s.time || s.slot || '12:00',
      activity: s.activity,
      tip: '따뜻하게 함께해요.',
    }));
  }

  // 11. 시간순 정렬
  items.sort((a, b) => {
    const [aH, aM] = a.time.split(':').map(Number);
    const [bH, bM] = b.time.split(':').map(Number);
    return (aH * 60 + aM) - (bH * 60 + bM);
  });

  console.log(`✅ [generateRoutineRecommendation] 파싱된 아이템 수: ${items.length}개`);

  // 12. Firestore에 저장
  const recId = `${date}_${childId}`;
  const docData = {
    childId,
    date,
    items,
    appliedPackages: selectedPackages,
    rhythm,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  };
  
  console.log(`📦 [generateRoutineRecommendation] 저장할 데이터: appliedPackages=${JSON.stringify(selectedPackages)}`);
  
  await db.collection('routine_recommendations').doc(recId).set(docData, {merge: false});

  return {
    recId,
    items,
    appliedPackages: selectedPackages,
  };
}

module.exports = {
  generateRoutineRecommendation,
};

