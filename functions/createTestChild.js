const admin = require('firebase-admin');

// Firebase 프로젝트 ID 명시
admin.initializeApp({
  projectId: 'growtogether-32133',
});

const db = admin.firestore();

async function createTestChild() {
  // 테스트용 child 데이터 생성
  await db.collection('children').doc('test_child').set({
    ageMonth: 15,
    activeTags: ['play', 'outdoor'],
    name: '테스트 아이',
  });
  console.log('✅ children/test_child 생성 완료!');
  process.exit(0);
}

createTestChild().catch((err) => {
  console.error('❌ 에러:', err);
  process.exit(1);
});

