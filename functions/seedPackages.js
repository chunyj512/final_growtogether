const admin = require('firebase-admin');

admin.initializeApp({
  projectId: 'growtogether-32133',
});

const db = admin.firestore();

// 패키지 v2 스키마 (9개)
const packages = [
  {
    id: 'montessori',
    name: '몬테소리 팩',
    category: '양육 철학',
    ageRange: {min: 10, max: 36},
    philosophy: '아이가 스스로 선택·집중하도록 환경을 준비하고 기다린다.',
    goals: ['자기주도성', '집중 지속', '생활기술 습득'],
    contraindications: ['과도한 개입', '지시형 놀이 강요'],
    contextHints: {preferMorningSelfPlay: true},
    tagMapping: {add: ['self_play', 'practical_life'], remove: []},
    weights: {play: 1.2, practical_life: 1.4, language: 1.1, eveningBonding: 0.95},
    timeBias: {morning: 1.15, afternoon: 1.0, evening: 0.95},
    overrides: [
      {
        when: {time: '09:00~10:30', ifTagsAny: ['play']},
        action: 'replace_or_insert',
        item: {
          time: '09:30',
          activity: '감각 놀이(컵 따르기/콩 옮기기)',
          tags: ['play', 'practical_life'],
          tip: '스스로 시도하게 두세요.',
        },
      },
      {
        when: {time: '12:00~13:00', ifTagsAny: ['meal']},
        action: 'insert',
        item: {
          time: '12:40',
          activity: '생활 기술(식기 정리)',
          tags: ['practical_life'],
          tip: '작은 역할을 맡겨보세요.',
        },
      },
    ],
    dynamicRules: [{if: 'eveningWindowShort', then: 'preferShortFocusPlay'}],
    scheduleExamples: [
      {time: '09:30', activity: '감각 놀이', tip: '탐색 주도권을 아이에게.'},
      {time: '12:40', activity: '생활 기술', tip: '완벽보다 시도.'},
    ],
    gptHints: {
      style: '간결·따뜻·지시형',
      do: ['자기 선택 존중', '1줄 팁'],
      dont: ['지나친 설명'],
      lexicon: ['스스로', '관찰', '환경 준비'],
    },
    kpiSignals: {diversityTarget: 0.4, eveningBondingPresence: true, outdoorPerDayMax: 1},
    localization: {tone: '따뜻하고 실용적', honorific: true},
  },
  {
    id: 'attachment',
    name: '애착 육아 팩',
    category: '양육 철학',
    ageRange: {min: 0, max: 24},
    philosophy: '안정적 애착 형성: 예측 가능한 교감 루틴과 충분한 스킨십.',
    goals: ['정서 안정', '신뢰감 형성'],
    contraindications: ['잦은 스케줄 변경', '성급한 분리'],
    contextHints: {preferEveningBonding: true},
    tagMapping: {add: ['bonding', 'soothing'], remove: []},
    weights: {care: 1.2, sleep: 1.15, bonding: 1.4, play: 1.0},
    timeBias: {morning: 1.0, afternoon: 1.0, evening: 1.2},
    overrides: [
      {
        when: {time: '07:00~08:30'},
        action: 'insert',
        item: {
          time: '08:00',
          activity: '아침 포옹·눈맞춤',
          tags: ['bonding'],
          tip: '부드러운 목소리로 인사하세요.',
        },
      },
      {
        when: {time: '19:00~20:00'},
        action: 'replace_or_insert',
        item: {
          time: '19:30',
          activity: '취침 전 교감 루틴',
          tags: ['bonding', 'sleep'],
          tip: '짧은 동화와 포옹으로 마무리.',
        },
      },
    ],
    dynamicRules: [{if: 'hasSeparationAnxiety', then: 'prependGoodbyeRitual'}],
    scheduleExamples: [
      {time: '08:00', activity: '아침 포옹', tip: '하루 시작 인사.'},
      {time: '19:30', activity: '취침 전 교감', tip: '조용한 시간 확보.'},
    ],
    gptHints: {
      style: '안심주는 톤',
      do: ['예측 가능성', '감정 명명'],
      dont: ['과한 활동'],
      lexicon: ['포옹', '눈맞춤', '안심'],
    },
    kpiSignals: {diversityTarget: 0.3, eveningBondingPresence: true, outdoorPerDayMax: 1},
    localization: {tone: '따뜻하고 차분', honorific: true},
  },
  {
    id: 'autonomy',
    name: '자율 존중 팩',
    category: '양육 철학',
    ageRange: {min: 18, max: 48},
    philosophy: '선택지를 제시하고 스스로 결정하도록 존중.',
    goals: ['선택 능력', '독립성'],
    contraindications: ['선택지 과다', '시간 압박'],
    contextHints: {preferMorningSelfPlay: true},
    tagMapping: {add: ['choice_making'], remove: []},
    weights: {play: 1.15, choice_making: 1.4, language: 1.05},
    timeBias: {morning: 1.1, afternoon: 1.05, evening: 1.0},
    overrides: [
      {
        when: {time: '08:00~09:00'},
        action: 'insert',
        item: {
          time: '08:30',
          activity: '옷 고르기(2~3가지)',
          tags: ['choice_making'],
          tip: '옵션을 좁게 제시하세요.',
        },
      },
    ],
    dynamicRules: [{if: 'eveningWindowShort', then: 'preferStoryPick'}],
    scheduleExamples: [
      {time: '08:30', activity: '옷 고르기', tip: '두세 가지 중 선택.'},
      {time: '19:00', activity: '책 고르기', tip: '마무리는 아이 선택으로.'},
    ],
    gptHints: {
      style: '간결·선택 존중',
      do: ['2~3 옵션 제시'],
      dont: ['강요'],
      lexicon: ['선택', '직접 고르기'],
    },
    kpiSignals: {diversityTarget: 0.4, eveningBondingPresence: true, outdoorPerDayMax: 1},
    localization: {tone: '따뜻하고 실용적', honorific: true},
  },
  {
    id: 'working_parent',
    name: '맞벌이 부모 팩',
    category: '생활 & 상황 맞춤',
    ageRange: {min: 12, max: 48},
    philosophy: '아침·저녁 집중 교감, 낮엔 가이드/케어 중심.',
    goals: ['짧지만 질 높은 교감', '일관된 루틴'],
    contraindications: ['저녁 과한 외출 계획'],
    contextHints: {
      preferEveningBonding: true,
      schoolHours: {start: '08:30', end: '17:30'},
    },
    tagMapping: {add: ['bonding', 'structured_day'], remove: []},
    weights: {bonding: 1.4, eveningBonding: 1.5, play: 1.0, outdoor: 0.9},
    timeBias: {morning: 1.1, afternoon: 0.95, evening: 1.2},
    overrides: [
      {
        when: {time: '07:00~08:00'},
        action: 'insert',
        item: {
          time: '07:15',
          activity: '아침 인사·짧은 포옹',
          tags: ['bonding'],
          tip: '짧아도 매일 꾸준히.',
        },
      },
      {
        when: {time: '18:30~20:00'},
        action: 'replace_or_insert',
        item: {
          time: '19:00',
          activity: '저녁 가족 시간(하루 이야기)',
          tags: ['bonding'],
          tip: '화면 없이 대화 집중.',
        },
      },
    ],
    dynamicRules: [{if: 'eveningWindowShort', then: 'preferShortStoryAndHug'}],
    scheduleExamples: [
      {time: '07:15', activity: '아침 포옹', tip: '매일 작은 연결.'},
      {time: '19:00', activity: '가족 시간', tip: '하루 나눔.'},
    ],
    gptHints: {
      style: '실용·시간제약 고려',
      do: ['짧고 질 높은 활동'],
      dont: ['복잡한 준비물'],
      lexicon: ['짧지만 꾸준히', '하루 나눔'],
    },
    kpiSignals: {diversityTarget: 0.35, eveningBondingPresence: true, outdoorPerDayMax: 1},
    localization: {tone: '따뜻하고 실용적', honorific: true},
  },
  {
    id: 'working_mom_dad',
    name: '워킹맘&대디 팩',
    category: '생활 & 상황 맞춤',
    ageRange: {min: 12, max: 48},
    philosophy: '퇴근 후 짧은 시간의 고밀도 교감.',
    goals: ['고품질 집중 시간', '취침 전 안정'],
    contraindications: ['늦은 강도 높은 활동'],
    contextHints: {preferEveningBonding: true},
    tagMapping: {add: ['focus_play', 'bonding'], remove: []},
    weights: {focus_play: 1.5, bonding: 1.4, sleep: 1.1},
    timeBias: {evening: 1.25, morning: 1.0, afternoon: 0.9},
    overrides: [
      {
        when: {time: '18:00~20:30'},
        action: 'replace_or_insert',
        item: {
          time: '19:40',
          activity: '집중 놀이(책/블록)',
          tags: ['focus_play', 'bonding'],
          tip: '화면 치우고 집중.',
        },
      },
      {
        when: {time: '20:00~21:00'},
        action: 'insert',
        item: {
          time: '20:30',
          activity: '수면 준비(조명 낮추기)',
          tags: ['sleep'],
          tip: '동일한 절차 유지.',
        },
      },
    ],
    dynamicRules: [{if: 'eveningWindowShort', then: 'skipOutdoorAfter18'}],
    scheduleExamples: [
      {time: '19:40', activity: '집중 놀이', tip: '짧아도 깊게.'},
      {time: '20:30', activity: '수면 준비', tip: '규칙 유지.'},
    ],
    gptHints: {
      style: '간결·집중',
      do: ['화면 배제', '짧은 활동'],
      dont: ['장거리 외출'],
      lexicon: ['집중', '짧고 깊게'],
    },
    kpiSignals: {diversityTarget: 0.3, eveningBondingPresence: true, outdoorPerDayMax: 0},
    localization: {tone: '따뜻하고 실용적', honorific: true},
  },
  {
    id: 'grandparents',
    name: '조부모 돌봄 팩',
    category: '생활 & 상황 맞춤',
    ageRange: {min: 12, max: 60},
    philosophy: '세대 간 교감과 안전한 활동.',
    goals: ['안전', '느린 리듬', '대화·이야기 공유'],
    contraindications: ['복잡한 준비물', '빠른 이동'],
    contextHints: {preferMorningSelfPlay: false},
    tagMapping: {add: ['storytelling', 'gentle_outdoor'], remove: ['high_intensity']},
    weights: {gentle_outdoor: 1.2, storytelling: 1.4, play: 1.0},
    timeBias: {morning: 1.05, afternoon: 1.1, evening: 0.95},
    overrides: [
      {
        when: {time: '10:30~12:00'},
        action: 'insert',
        item: {
          time: '11:00',
          activity: '옛날 이야기·사진 보기',
          tags: ['storytelling'],
          tip: '가족 이야기 나눠요.',
        },
      },
    ],
    dynamicRules: [{if: 'weatherBad', then: 'swapOutdoorToIndoorStory'}],
    scheduleExamples: [
      {time: '09:00', activity: '천천히 산책', tip: '안전 우선.'},
      {time: '11:00', activity: '옛날 이야기', tip: '사진 함께 보기.'},
    ],
    gptHints: {
      style: '안전·따뜻',
      do: ['천천히', '쉬운 준비'],
      dont: ['격한 활동'],
      lexicon: ['옛이야기', '차분히'],
    },
    kpiSignals: {diversityTarget: 0.35, eveningBondingPresence: false, outdoorPerDayMax: 1},
    localization: {tone: '따뜻하고 차분', honorific: true},
  },
  {
    id: 'picky_eating',
    name: '편식 해결 팩',
    category: '문제 해결',
    ageRange: {min: 18, max: 48},
    philosophy: '먹이기보다 탐색·노출·참여.',
    goals: ['음식 탐색', '긍정 경험', '참여감'],
    contraindications: ['강압', '협박 보상'],
    contextHints: {},
    tagMapping: {add: ['food_exposure', 'participation'], remove: ['pressure_eat']},
    weights: {meal: 1.0, food_exposure: 1.5, participation: 1.4},
    timeBias: {morning: 1.0, afternoon: 1.1, evening: 1.0},
    overrides: [
      {
        when: {time: '09:30~11:00'},
        action: 'insert',
        item: {
          time: '10:00',
          activity: '재료 탐색(색·향·촉감)',
          tags: ['food_exposure'],
          tip: '먹지 않아도 OK.',
        },
      },
      {
        when: {time: '15:00~16:30'},
        action: 'insert',
        item: {
          time: '15:30',
          activity: '간식 만들기(과일 꼬치)',
          tags: ['participation'],
          tip: '함께 만들며 즐겁게.',
        },
      },
    ],
    dynamicRules: [{if: 'mealRefusalToday', then: 'addNonPressuredChatAt19'}],
    scheduleExamples: [
      {time: '10:00', activity: '재료 탐색', tip: '관찰·만지기.'},
      {time: '15:30', activity: '간식 만들기', tip: '참여 강조.'},
    ],
    gptHints: {
      style: '긍정·비강압',
      do: ['탐색', '참여'],
      dont: ['강요'],
      lexicon: ['경험', '탐색', '함께 만들기'],
    },
    kpiSignals: {diversityTarget: 0.45, eveningBondingPresence: true, outdoorPerDayMax: 1},
    localization: {tone: '따뜻하고 긍정적', honorific: true},
  },
  {
    id: 'separation_anxiety',
    name: '분리 불안 팩',
    category: '문제 해결',
    ageRange: {min: 8, max: 36},
    philosophy: '예고·의식·재회 루틴의 일관성.',
    goals: ['예측 가능성', '안심', '점진적 분리'],
    contraindications: ['갑작스런 이별', '시간 거짓말'],
    contextHints: {preferMorningGoodbyeRitual: true},
    tagMapping: {add: ['goodbye_ritual', 'reunion_bonding'], remove: []},
    weights: {bonding: 1.2, goodbye_ritual: 1.5, reunion_bonding: 1.4},
    timeBias: {morning: 1.2, evening: 1.15},
    overrides: [
      {
        when: {time: '07:30~08:30'},
        action: 'insert',
        item: {
          time: '08:00',
          activity: '작별 인사 루틴',
          tags: ['goodbye_ritual'],
          tip: '언제 만나는지 명확히.',
        },
      },
      {
        when: {time: '17:30~19:00'},
        action: 'insert',
        item: {
          time: '18:00',
          activity: '재회 시간(포옹·이야기)',
          tags: ['reunion_bonding'],
          tip: '하루를 나눠요.',
        },
      },
    ],
    dynamicRules: [{if: 'schoolStartSoon', then: 'addShortPhotoCharm'}],
    scheduleExamples: [
      {time: '08:00', activity: '작별 의식', tip: '짧고 확실하게.'},
      {time: '18:00', activity: '재회 루틴', tip: '안정감 회복.'},
    ],
    gptHints: {
      style: '안심·일관',
      do: ['예고', '재회 강조'],
      dont: ['질질 끌기'],
      lexicon: ['다시 만날 시간', '기다림'],
    },
    kpiSignals: {diversityTarget: 0.3, eveningBondingPresence: true, outdoorPerDayMax: 1},
    localization: {tone: '따뜻하고 안심', honorific: true},
  },
  {
    id: 'development_delay',
    name: '발달 지연 케어 팩',
    category: '문제 해결',
    ageRange: {min: 6, max: 48},
    philosophy: '영역별(언어·인지·운동·감각) 맞춤 자극, 과제 난이도 조절.',
    goals: ['영역별 점진 향상', '성취 경험'],
    contraindications: ['과도한 난이도 상승', '비교/비난'],
    contextHints: {preferMorningTherapyLike: true},
    tagMapping: {add: ['lang_dev', 'cog_dev', 'motor_dev', 'sensory_dev'], remove: []},
    weights: {lang_dev: 1.3, cog_dev: 1.25, motor_dev: 1.25, sensory_dev: 1.2},
    timeBias: {morning: 1.15, afternoon: 1.1, evening: 0.95},
    overrides: [
      {
        when: {time: '09:00~11:00'},
        action: 'insert',
        item: {
          time: '09:30',
          activity: '언어 활동(단어 놀이/간단 지시)',
          tags: ['lang_dev'],
          tip: '짧고 반복적으로.',
        },
      },
      {
        when: {time: '14:00~16:00'},
        action: 'insert',
        item: {
          time: '14:30',
          activity: '운동 활동(균형/걷기)',
          tags: ['motor_dev'],
          tip: '성공 경험 기록.',
        },
      },
    ],
    dynamicRules: [{if: 'fatigueHigh', then: 'reduceIntensityAndAddRest'}],
    scheduleExamples: [
      {time: '09:30', activity: '언어 활동', tip: '반복·칭찬.'},
      {time: '14:30', activity: '운동 활동', tip: '작은 성공 축하.'},
    ],
    gptHints: {
      style: '구체·격려',
      do: ['짧은 과제', '난이도 단계'],
      dont: ['비교'],
      lexicon: ['작은 성공', '단계적'],
    },
    kpiSignals: {diversityTarget: 0.4, eveningBondingPresence: true, outdoorPerDayMax: 1},
    localization: {tone: '따뜻하고 격려', honorific: true},
  },
];

async function seedPackages() {
  console.log('🌱 패키지 v2 데이터 생성 시작...\n');

  for (const pkg of packages) {
    const docRef = db.collection('packages').doc(pkg.id);
    const doc = await docRef.get();

    // v2 스키마로 업데이트 (기존 문서가 있어도 덮어쓰기)
    await docRef.set(pkg, {merge: false});
    console.log(`✅ packages/${pkg.id} 생성/업데이트 완료!`);
  }

  console.log('\n🎉 패키지 v2 데이터 생성 완료!');
  console.log(`\n📝 생성된 패키지: ${packages.length}개`);
  console.log(`\n✨ v2 기능:`);
  console.log(`   - weights: 활동 태그별 가중치`);
  console.log(`   - timeBias: 시간대별 선호도`);
  console.log(`   - overrides: 시간/조건 기반 치환`);
  console.log(`   - dynamicRules: 동적 규칙 적용`);
  console.log(`   - gptHints: GPT 문체/어휘 힌트`);
  console.log(`\n💡 이제 children 문서에 selectedPackages 필드를 추가하면 됩니다!`);
  console.log(`예: selectedPackages: ["montessori", "working_parent"]`);

  process.exit(0);
}

seedPackages().catch((err) => {
  console.error('❌ 에러:', err);
  process.exit(1);
});
