const admin = require('firebase-admin');

admin.initializeApp({
  projectId: 'growtogether-32133',
});

const db = admin.firestore();

// 패키지 이름 -> ID 매핑
const packageIdMap = {
  '몬테소리 팩': 'montessori',
  '애착 육아 팩': 'attachment',
  '자율 존중 팩': 'autonomy',
  '맞벌이 부모 팩': 'working_parent',
  '워킹맘&대디 팩': 'working_mom_dad',
  '조부모 돌봄 팩': 'grandparents',
  '편식 해결 팩': 'picky_eating',
  '분리 불안 팩': 'separation_anxiety',
  '발달 지연 케어 팩': 'development_delay',
};

// 패키지 데이터 (package_data.dart에서 변환)
const packages = [
  {
    id: 'montessori',
    name: '몬테소리 팩',
    category: '양육 철학',
    description: '아이가 스스로 탐색·선택·집중하며 배우는 자율성 중심 패키지입니다.\n부모는 \'가르치는 사람\'이 아닌 \'준비하고 기다려주는 동반자\'가 됩니다.\n완벽한 결과보다 \'시도 자체\'를 존중하는 루틴으로 구성되어 있어요.',
    philosophy: '아이가 스스로 선택하고 집중할 수 있는 환경을 조성합니다. 부모는 관찰하고 기다리는 역할을 합니다.',
    scheduleExamples: [
      {time: '09:00', activity: '감각 놀이 (컵 따르기 / 쌀 옮기기)', tip: '스스로 탐색할 기회를 주세요.'},
      {time: '12:30', activity: '생활 기술 활동 (식기 정리)', tip: '완벽보다 시도 과정을 존중하세요.'},
      {time: '16:00', activity: '자율 놀이 시간 (스스로 장난감 정리)', tip: '아이가 선택한 활동에 집중할 수 있도록 조용한 환경을 만들어주세요.'},
      {time: '19:30', activity: '집중 루틴 (책 한 권 읽기, 불빛 줄이기)', tip: '편안한 분위기에서 하루를 마무리하세요.'},
    ],
    recommendedAge: '생후 10~36개월',
  },
  {
    id: 'attachment',
    name: '애착 육아 팩',
    category: '양육 철학',
    description: '스킨십과 교감을 강화하여 아이의 정서를 안정시키는 패키지입니다.\n부모와의 신뢰 관계를 바탕으로 아이가 안전감을 느끼고, 정서적 발달을 돕는 루틴으로 구성되어 있어요.',
    philosophy: '부모와의 신뢰 관계를 바탕으로 아이의 정서적 안정을 도모합니다.',
    scheduleExamples: [
      {time: '08:00', activity: '아침 포옹과 인사 (하루 시작하기)', tip: '따뜻한 포옹으로 하루를 시작하세요.'},
      {time: '10:00', activity: '수유/이유식 시간 (눈 맞춤하며 교감)', tip: '아이와 눈을 맞추며 교감하세요.'},
      {time: '14:00', activity: '목욕 시간 (스킨십과 마사지)', tip: '부드러운 마사지로 아이를 안심시켜주세요.'},
      {time: '19:30', activity: '취침 전 포옹과 이야기 나누기', tip: '하루를 따뜻하게 마무리하세요.'},
    ],
    recommendedAge: '생후 0~24개월',
  },
  {
    id: 'autonomy',
    name: '자율 존중 팩',
    category: '양육 철학',
    description: '아이의 자율성을 키워주는 육아 패키지입니다.\n아이가 스스로 선택하고 결정하는 기회를 제공하여 독립성을 기를 수 있도록 돕는 루틴으로 구성되어 있어요.',
    philosophy: '아이의 선택과 결정을 존중하여 독립성을 기릅니다.',
    scheduleExamples: [
      {time: '08:30', activity: '옷 고르기 (아이가 직접 선택)', tip: '2-3가지 옵션 중 선택할 수 있게 해주세요.'},
      {time: '10:00', activity: '간식 선택 (2가지 중 하나 고르기)', tip: '아이가 직접 선택하도록 기다려주세요.'},
      {time: '15:00', activity: '놀이 선택 (자유롭게 놀이 방법 결정)', tip: '아이가 원하는 놀이를 스스로 선택하도록 하세요.'},
      {time: '19:00', activity: '책 고르기 (읽고 싶은 책 선택)', tip: '아이가 읽고 싶은 책을 직접 선택하도록 하세요.'},
    ],
    recommendedAge: '생후 18~48개월',
  },
  {
    id: 'working_parent',
    name: '맞벌이 부모 팩',
    category: '생활 & 상황 맞춤',
    description: '아침·저녁에 교감하고 낮에 가이드를 제공하는 맞벌이 부모 전용 패키지입니다.\n제한된 시간 안에서도 아이와의 깊은 교감을 유지할 수 있는 루틴으로 구성되어 있어요.',
    philosophy: '제한된 시간 안에서도 아이와의 깊은 교감을 유지합니다.',
    scheduleExamples: [
      {time: '07:00', activity: '아침 인사와 포옹 (하루 시작하기)', tip: '짧지만 따뜻한 인사로 하루를 시작하세요.'},
      {time: '07:30', activity: '함께 아침 준비 (간단한 도움 요청)', tip: '아이가 할 수 있는 작은 일을 함께 해보세요.'},
      {time: '12:00', activity: '점심 시간 체크인 (짧은 영상 통화)', tip: '낮 시간에도 아이와 연결감을 유지하세요.'},
      {time: '19:00', activity: '저녁 식사와 하루 이야기 나누기', tip: '하루 동안 있었던 일을 함께 나눠보세요.'},
    ],
    recommendedAge: '생후 12~48개월',
  },
  {
    id: 'working_mom_dad',
    name: '워킹맘&대디 팩',
    category: '생활 & 상황 맞춤',
    description: '퇴근 후 짧은 시간 안에 아이와 깊이 교감할 수 있도록 설계된 맞벌이 부모 전용 패키지입니다.\n\'시간의 길이\'보다 \'집중의 질\'을 높이는 루틴으로 하루를 따뜻하게 마무리할 수 있어요.',
    philosophy: '짧은 시간에도 집중의 질을 높여 깊은 교감을 만듭니다.',
    scheduleExamples: [
      {time: '18:30', activity: '귀가 후 포옹 (하루 이야기 나누기)', tip: '따뜻한 포옹으로 하루를 시작하세요.'},
      {time: '19:00', activity: '함께 식사 준비·정리', tip: '함께하는 시간을 만들어보세요.'},
      {time: '19:40', activity: '집중 놀이 시간 (책 읽기, 블록 놀이 등)', tip: '스마트폰을 멀리하고 아이에게 집중하세요.'},
      {time: '20:30', activity: '수면 준비·불빛 줄이기', tip: '편안한 분위기에서 하루를 마무리하세요.'},
    ],
    recommendedAge: '12~48개월',
  },
  {
    id: 'grandparents',
    name: '조부모 돌봄 팩',
    category: '생활 & 상황 맞춤',
    description: '조부모와 함께하는 육아 패키지입니다.\n조부모와 손자녀가 함께 즐겁고 안전하게 시간을 보낼 수 있는 루틴으로 구성되어 있어요.',
    philosophy: '세대 간 교감을 통해 아이의 성장을 돕습니다.',
    scheduleExamples: [
      {time: '09:00', activity: '조부모와 함께 산책하기', tip: '천천히 걸으며 자연을 관찰하세요.'},
      {time: '11:00', activity: '옛날 이야기 들려주기', tip: '조부모의 경험과 이야기를 나눠보세요.'},
      {time: '14:00', activity: '함께 만들기 활동 (간단한 공예)', tip: '안전한 재료로 함께 만들기를 해보세요.'},
      {time: '16:00', activity: '간식 시간과 대화 나누기', tip: '함께 간식을 먹으며 대화를 나눠보세요.'},
    ],
    recommendedAge: '생후 12~60개월',
  },
  {
    id: 'picky_eating',
    name: '편식 해결 팩',
    category: '문제 해결',
    description: '놀이를 통해 새로운 음식에 친숙해지도록 돕는 식습관 개선 패키지입니다.\n\'먹이기\'보다 \'탐색하기\'에 초점을 두어, 아이가 스스로 음식의 질감과 향을 경험하며 거부감을 줄일 수 있어요.',
    philosophy: '음식을 강요하지 않고 즐겁게 경험하도록 돕습니다.',
    scheduleExamples: [
      {time: '10:00', activity: '재료 탐색 놀이 (야채 색 관찰하기)', tip: '음식을 먹지 않고 관찰하고 만져보세요.'},
      {time: '12:30', activity: '점심 시간, 아기가 고른 재료 플레이팅', tip: '아이가 선택한 재료로 예쁘게 담아주세요.'},
      {time: '15:30', activity: '간식 준비 (과일 꼬치 만들기)', tip: '함께 만들면서 즐거움을 느끼게 하세요.'},
      {time: '19:00', activity: '오늘 먹은 음식 이야기 나누기', tip: '오늘 먹은 음식에 대해 긍정적으로 이야기하세요.'},
    ],
    recommendedAge: '생후 18개월~48개월',
  },
  {
    id: 'separation_anxiety',
    name: '분리 불안 팩',
    category: '문제 해결',
    description: '점진적 분리훈련으로 아이를 안심시키는 패키지입니다.\n부모와의 분리에 대한 불안을 줄이고, 안전한 환경에서 독립성을 기를 수 있도록 돕는 루틴으로 구성되어 있어요.',
    philosophy: '점진적으로 분리 불안을 극복하도록 돕습니다.',
    scheduleExamples: [
      {time: '08:00', activity: '작별 인사 루틴 (안전한 작별 인사)', tip: '언제 돌아올지 명확히 알려주세요.'},
      {time: '12:00', activity: '사진 보내기 (부모의 사진 보여주기)', tip: '부모의 사진을 보여주며 안심시켜주세요.'},
      {time: '15:00', activity: '작은 선물 전달 (부모가 준비한 것)', tip: '부모가 준비한 작은 선물을 전달하세요.'},
      {time: '18:00', activity: '재회 시간 (따뜻한 포옹과 인사)', tip: '따뜻하게 포옹하며 하루를 마무리하세요.'},
    ],
    recommendedAge: '생후 8~36개월',
  },
  {
    id: 'development_delay',
    name: '발달 지연 케어 팩',
    category: '문제 해결',
    description: '아이의 발달 단계에 맞는 맞춤 육아 패키지입니다.\n언어, 인지, 운동 발달 등 각 영역을 고려한 활동으로 아이의 성장을 돕는 루틴으로 구성되어 있어요.',
    philosophy: '발달 영역별로 적절한 자극을 제공하여 성장을 돕습니다.',
    scheduleExamples: [
      {time: '09:00', activity: '언어 발달 활동 (단어 놀이, 동화 읽기)', tip: '아이의 수준에 맞는 언어 활동을 제공하세요.'},
      {time: '11:00', activity: '인지 발달 놀이 (퍼즐, 블록 쌓기)', tip: '아이가 성취감을 느낄 수 있는 활동을 선택하세요.'},
      {time: '14:00', activity: '운동 발달 활동 (걷기, 뛰기, 균형잡기)', tip: '아이의 능력에 맞는 운동 활동을 제공하세요.'},
      {time: '16:00', activity: '감각 발달 놀이 (음악, 리듬 활동)', tip: '다양한 감각 자극을 제공하세요.'},
    ],
    recommendedAge: '생후 6~48개월',
  },
];

async function seedPackages() {
  console.log('🌱 패키지 데이터 생성 시작...\n');

  for (const pkg of packages) {
    const docRef = db.collection('packages').doc(pkg.id);
    const doc = await docRef.get();
    
    if (!doc.exists) {
      await docRef.set({
        name: pkg.name,
        category: pkg.category,
        description: pkg.description,
        philosophy: pkg.philosophy,
        scheduleExamples: pkg.scheduleExamples,
        recommendedAge: pkg.recommendedAge,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      console.log(`✅ packages/${pkg.id} 생성 완료!`);
    } else {
      console.log(`⏭️  packages/${pkg.id} 이미 존재 (스킵)`);
    }
  }

  console.log('\n🎉 패키지 데이터 생성 완료!');
  console.log(`\n📝 생성된 패키지: ${packages.length}개`);
  console.log(`\n✨ 이제 children 문서에 selectedPackages 필드를 추가하면 됩니다!`);
  console.log(`예: selectedPackages: ["montessori", "working_parent"]`);
  
  process.exit(0);
}

seedPackages().catch((err) => {
  console.error('❌ 에러:', err);
  process.exit(1);
});

