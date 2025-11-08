const admin = require('firebase-admin');

// Firebase 프로젝트 ID 명시
admin.initializeApp({
  projectId: 'growtogether-32133',
});

const db = admin.firestore();

async function seedAllData() {
  console.log('🌱 앱 테스트용 기본 데이터 생성 시작...\n');

  // 1. 루틴 템플릿 (이미 있으면 스킵)
  const templates = [
    {
      id: '12_18m',
      data: {
        ageMin: 12,
        ageMax: 18,
        baseRoutine: [
          {slot: '07:00', activity: '기상', tags: ['care']},
          {slot: '08:00', activity: '아침 식사', tags: ['meal']},
          {slot: '09:00', activity: '놀이', tags: ['play']},
          {slot: '10:00', activity: '낮잠', tags: ['sleep']},
          {slot: '12:00', activity: '점심', tags: ['meal']},
          {slot: '13:00', activity: '산책', tags: ['outdoor']},
          {slot: '15:00', activity: '책 읽기', tags: ['language']},
          {slot: '19:30', activity: '취침 준비', tags: ['sleep']},
        ],
      },
    },
    {
      id: '12_18m_dual_income',
      data: {
        ageMin: 12,
        ageMax: 18,
        packType: 'dual_income',
        baseRoutine: [
          {slot: '06:30', activity: '기상', tags: ['care']},
          {slot: '07:00', activity: '아침 식사', tags: ['meal']},
          {slot: '07:30', activity: '등원 준비', tags: ['care']},
          {slot: '08:00', activity: '등원', tags: ['outdoor']},
          {slot: '12:00', activity: '점심 (어린이집)', tags: ['meal']},
          {slot: '13:00', activity: '낮잠', tags: ['sleep']},
          {slot: '17:00', activity: '하원', tags: ['outdoor']},
          {slot: '18:00', activity: '저녁 식사', tags: ['meal']},
          {slot: '19:00', activity: '목욕', tags: ['care']},
          {slot: '19:30', activity: '취침 준비', tags: ['sleep']},
        ],
      },
    },
    {
      id: '12_18m_fulltime_mom',
      data: {
        ageMin: 12,
        ageMax: 18,
        packType: 'fulltime_mom',
        baseRoutine: [
          {slot: '07:30', activity: '기상', tags: ['care']},
          {slot: '08:00', activity: '아침 식사', tags: ['meal']},
          {slot: '09:00', activity: '실내 놀이', tags: ['play']},
          {slot: '10:00', activity: '간식', tags: ['meal']},
          {slot: '11:00', activity: '낮잠', tags: ['sleep']},
          {slot: '12:30', activity: '점심', tags: ['meal']},
          {slot: '14:00', activity: '산책/공원', tags: ['outdoor']},
          {slot: '15:30', activity: '책 읽기', tags: ['language']},
          {slot: '17:00', activity: '저녁 준비 도와주기', tags: ['play']},
          {slot: '18:00', activity: '저녁 식사', tags: ['meal']},
          {slot: '19:00', activity: '목욕', tags: ['care']},
          {slot: '20:00', activity: '취침', tags: ['sleep']},
        ],
      },
    },
    {
      id: '12_18m_grandparents',
      data: {
        ageMin: 12,
        ageMax: 18,
        packType: 'grandparents',
        baseRoutine: [
          {slot: '08:00', activity: '기상', tags: ['care']},
          {slot: '08:30', activity: '아침 식사', tags: ['meal']},
          {slot: '09:30', activity: '할머니/할아버지와 놀이', tags: ['play']},
          {slot: '11:00', activity: '낮잠', tags: ['sleep']},
          {slot: '12:30', activity: '점심', tags: ['meal']},
          {slot: '14:00', activity: '마당/공원 산책', tags: ['outdoor']},
          {slot: '15:00', activity: '동화책 읽기', tags: ['language']},
          {slot: '16:00', activity: '간식', tags: ['meal']},
          {slot: '18:00', activity: '저녁 식사', tags: ['meal']},
          {slot: '19:00', activity: '목욕', tags: ['care']},
          {slot: '20:00', activity: '취침', tags: ['sleep']},
        ],
      },
    },
  ];

  for (const template of templates) {
    const docRef = db.collection('routine_templates').doc(template.id);
    const doc = await docRef.get();
    if (!doc.exists) {
      await docRef.set(template.data);
      console.log(`✅ routine_templates/${template.id} 생성 완료!`);
    } else {
      console.log(`⏭️  routine_templates/${template.id} 이미 존재 (스킵)`);
    }
  }

  // 2. 테스트용 아이 데이터
  const testChild = {
    ageMonth: 15,
    activeTags: ['play', 'outdoor', 'language'],
    name: '테스트 아이',
    selectedPackages: ['montessori', 'working_parent'], // 패키지 정보 추가
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  };
  
  const childRef = db.collection('children').doc('test_child');
  const childDoc = await childRef.get();
  if (childDoc.exists) {
    // 기존 문서 업데이트 (selectedPackages 필드 추가)
    await childRef.update({
      selectedPackages: ['montessori', 'working_parent'],
    });
    console.log('✅ children/test_child 업데이트 완료! (selectedPackages 추가)');
  } else {
    await childRef.set(testChild);
    console.log('✅ children/test_child 생성 완료!');
  }

  // 3. 오늘 날짜의 샘플 루틴 추천 데이터
  const today = new Date();
  const dateStr = `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, '0')}-${String(today.getDate()).padStart(2, '0')}`;
  const recId = `${dateStr}_test_child`;
  
  const sampleRoutine = {
    childId: 'test_child',
    date: dateStr,
    items: [
      {
        time: '07:00',
        activity: '기상',
        tip: '아침 햇살을 느끼며 하루를 시작해요.',
      },
      {
        time: '08:00',
        activity: '아침 식사',
        tip: '영양 가득한 아침으로 에너지를 채워주세요.',
      },
      {
        time: '09:00',
        activity: '놀이',
        tip: '자유롭게 놀면서 상상력을 키워요.',
      },
      {
        time: '10:00',
        activity: '낮잠',
        tip: '편안한 환경에서 푹 쉬어주세요.',
      },
      {
        time: '12:00',
        activity: '점심',
        tip: '색다른 재료로 식사를 즐겨보세요.',
      },
      {
        time: '13:00',
        activity: '산책',
        tip: '신선한 공기를 마시며 자연을 느껴요.',
      },
      {
        time: '15:00',
        activity: '책 읽기',
        tip: '책 속의 이야기를 함께 나눠보세요.',
      },
      {
        time: '19:30',
        activity: '취침 준비',
        tip: '편안한 분위기에서 하루를 마무리해요.',
      },
    ],
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  };

  const routineRef = db.collection('routine_recommendations').doc(recId);
  const routineDoc = await routineRef.get();
  if (!routineDoc.exists) {
    await routineRef.set(sampleRoutine);
    console.log(`✅ routine_recommendations/${recId} 생성 완료!`);
  } else {
    console.log(`⏭️  routine_recommendations/${recId} 이미 존재 (스킵)`);
  }

  console.log('\n🎉 앱 테스트용 기본 데이터 생성 완료!');
  console.log(`\n📝 생성된 데이터:`);
  console.log(`   - 루틴 템플릿: ${templates.length}개`);
  console.log(`   - 테스트 아이: test_child`);
  console.log(`   - 오늘 루틴 추천: ${recId}`);
  console.log(`\n✨ 이제 앱에서 바로 테스트할 수 있습니다!`);
  
  process.exit(0);
}

seedAllData().catch((err) => {
  console.error('❌ 에러:', err);
  process.exit(1);
});

