/**
 * 루틴 추천 서비스
 */
const admin = require('firebase-admin');
const {db} = require('../config/db');
const {timeToMinutes, getTimePeriod, sortSlotsByTime} = require('../utils/timeUtils');
const {callGpt, parseGptResponse} = require('./openaiService');

/**
 * 아이 정보와 루틴 템플릿 로드
 */
async function loadChildAndTemplate(childId) {
  const childDoc = await db.collection('children').doc(childId).get();
  if (!childDoc.exists) {
    throw new Error('child not found');
  }
  const child = childDoc.data();

  const tmplSnap = await db
    .collection('routine_templates')
    .where('ageMin', '<=', child.ageMonth)
    .where('ageMax', '>=', child.ageMonth)
    .limit(1)
    .get();

  if (tmplSnap.empty) {
    throw new Error('No template found for this age');
  }

  return {
    child,
    template: tmplSnap.docs[0].data(),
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
 * 슬롯에 가중치 및 태그 적용
 */
function scoreSlots(baseRoutine, packageData) {
  const {mergedWeights, mergedTimeBias, tagAdds, tagRemoves} = packageData;

  return (baseRoutine || []).map((slot) => {
    const slotTime = slot.slot || '12:00';
    const hour = parseInt(slotTime.split(':')[0]);
    const timePeriod = getTimePeriod(hour);
    const timeBiasMultiplier = mergedTimeBias[timePeriod] || 1.0;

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
    tagAdds.forEach((tag) => {
      if (!finalTags.includes(tag)) finalTags.push(tag);
    });
    const filteredTags = finalTags.filter((tag) => !tagRemoves.has(tag));

    return {
      ...slot,
      weight,
      tags: filteredTags,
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
 * GPT 힌트 통합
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
 * 시스템 메시지 생성
 */
function buildSystemMessage(selectedPackages) {
  if (selectedPackages.length > 0) {
    return `너는 육아 전문가야. 사용자가 선택한 패키지(${selectedPackages.join(', ')})의 철학과 특성을 반드시 반영해서 일정을 만들어야 해. 패키지의 예시 일정과 목표를 참고하고, 금기 사항은 절대 포함하지 마.`;
  }
  return '너는 육아 전문가야. 아이의 나이와 상황에 맞는 일정을 만들어줘.';
}

/**
 * GPT 프롬프트 생성
 */
function buildPrompt(child, adaptedSlots, packageData, selectedPackages) {
  const {packageSummaries, gptHints} = packageData;
  const mergedGptHints = mergeGptHints(gptHints);

  const adaptedRoutineText = adaptedSlots
    .map((s) => `${s.slot || s.time || '12:00'} ${s.activity}${s.tags ? ` [${s.tags.join(', ')}]` : ''}`)
    .join('\n');

  if (selectedPackages.length > 0) {
    return `[중요] 선택한 패키지: ${selectedPackages.join(', ')} - 이 패키지들의 철학과 특성을 반드시 반영해야 해!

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
- JSON 배열로 time, activity, tip 필드만 출력하세요`;
  }

  return `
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
}

/**
 * AI 루틴 추천 메인 함수
 */
async function generateRoutineRecommendation(childId, date) {
  // 1. 아이 정보 및 템플릿 로드
  const {child, template} = await loadChildAndTemplate(childId);
  const selectedPackages = child.selectedPackages || [];
  
  console.log(`📦 [generateRoutineRecommendation] childId: ${childId}`);
  console.log(`📦 [generateRoutineRecommendation] selectedPackages: ${JSON.stringify(selectedPackages)}`);

  // 2. 패키지 데이터 로드 및 통합
  const packageData = await loadAndMergePackages(selectedPackages);

  // 3. 슬롯 스코어링
  const scoredSlots = scoreSlots(template.baseRoutine, packageData);

  // 4. 오버라이드 적용
  const adaptedSlots = applyOverrides(scoredSlots, packageData.overrides);

  // 5. 프롬프트 생성
  const systemMessage = buildSystemMessage(selectedPackages);
  const prompt = buildPrompt(child, adaptedSlots, packageData, selectedPackages);

  console.log(`📝 [generateRoutineRecommendation] 프롬프트 길이: ${prompt.length}자`);
  console.log(`📝 [generateRoutineRecommendation] 적용된 슬롯 수: ${adaptedSlots.length}개`);

  // 6. GPT 호출
  const gptResponse = await callGpt(systemMessage, prompt);
  console.log(`📝 [generateRoutineRecommendation] GPT 응답 길이: ${gptResponse.length}자`);

  // 7. 응답 파싱
  const items = parseGptResponse(gptResponse);
  console.log(`✅ [generateRoutineRecommendation] 파싱된 아이템 수: ${items.length}개`);

  // 8. Firestore에 저장
  const recId = `${date}_${childId}`;
  await db.collection('routine_recommendations').doc(recId).set({
    childId,
    date,
    items,
    selectedPackages,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return {
    recId,
    items,
    appliedPackages: selectedPackages,
  };
}

module.exports = {
  generateRoutineRecommendation,
};

