const admin = require('firebase-admin');

admin.initializeApp({
  projectId: 'growtogether-32133',
});

const db = admin.firestore();

async function seedTemplatesV2() {
  console.log('🌱 V2 템플릿 (rhythmType 포함) 생성 시작...\n');

  const templates = [
    {
      id: '12_18m_active_morning',
      data: {
        ageMin: 12,
        ageMax: 18,
        rhythmType: 'active_morning',
        baseRoutine: [
          {slot: '06:30', activity: '기상 및 아침 인사', tags: ['care', 'bonding'], context: '햇살/눈맞춤', purpose: '안정감 형성'},
          {slot: '07:00', activity: '아침 식사', tags: ['meal']},
          {slot: '08:00', activity: '활발한 놀이', tags: ['play', 'sensory'], context: '감각 중심', purpose: '탐색/집중'},
          {slot: '10:00', activity: '낮잠', tags: ['sleep']},
          {slot: '12:00', activity: '점심', tags: ['meal']},
          {slot: '13:00', activity: '산책', tags: ['outdoor']},
          {slot: '15:00', activity: '책 읽기', tags: ['language', 'bonding']},
          {slot: '19:30', activity: '취침 준비', tags: ['care', 'sleep', 'bonding']},
        ],
      },
    },
    {
      id: '12_18m_balanced',
      data: {
        ageMin: 12,
        ageMax: 18,
        rhythmType: 'balanced',
        baseRoutine: [
          {slot: '07:00', activity: '기상 및 아침 인사', tags: ['care', 'bonding']},
          {slot: '08:00', activity: '아침 식사', tags: ['meal']},
          {slot: '09:30', activity: '놀이', tags: ['play', 'sensory'], context: '감각 중심', purpose: '탐색/집중'},
          {slot: '10:30', activity: '낮잠', tags: ['sleep']},
          {slot: '12:00', activity: '점심', tags: ['meal']},
          {slot: '15:00', activity: '책 읽기', tags: ['language', 'bonding']},
          {slot: '19:30', activity: '취침 준비', tags: ['care', 'sleep', 'bonding']},
        ],
      },
    },
    {
      id: '12_18m_evening_gentle',
      data: {
        ageMin: 12,
        ageMax: 18,
        rhythmType: 'evening_gentle',
        baseRoutine: [
          {slot: '08:00', activity: '기상 및 아침 인사', tags: ['care', 'bonding']},
          {slot: '08:30', activity: '아침 식사', tags: ['meal']},
          {slot: '10:00', activity: '조용한 놀이', tags: ['play']},
          {slot: '11:00', activity: '낮잠', tags: ['sleep']},
          {slot: '12:30', activity: '점심', tags: ['meal']},
          {slot: '14:00', activity: '책 읽기', tags: ['language', 'bonding']},
          {slot: '18:00', activity: '저녁 식사', tags: ['meal']},
          {slot: '19:00', activity: '목욕', tags: ['care']},
          {slot: '20:00', activity: '취침 준비', tags: ['care', 'sleep', 'bonding']},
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
      await docRef.update(template.data);
      console.log(`✅ routine_templates/${template.id} 업데이트 완료!`);
    }
  }

  console.log('\n🎉 V2 템플릿 생성 완료!');
  process.exit(0);
}

seedTemplatesV2().catch((err) => {
  console.error('❌ 에러:', err);
  process.exit(1);
});

