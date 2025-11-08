const admin = require('firebase-admin');

admin.initializeApp({
  projectId: 'growtogether-32133',
});

const db = admin.firestore();

async function deleteRoutineRecommendations() {
  console.log('🗑️  기존 루틴 추천 데이터 삭제 시작...\n');

  try {
    // 오늘 날짜의 루틴 추천 삭제
    const today = new Date();
    const dateStr = `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, '0')}-${String(today.getDate()).padStart(2, '0')}`;
    const recId = `${dateStr}_test_child`;

    const routineRef = db.collection('routine_recommendations').doc(recId);
    const routineDoc = await routineRef.get();

    if (routineDoc.exists) {
      await routineRef.delete();
      console.log(`✅ routine_recommendations/${recId} 삭제 완료!`);
    } else {
      console.log(`⏭️  routine_recommendations/${recId} 없음 (스킵)`);
    }

    // 또는 모든 test_child 관련 루틴 추천 삭제
    const allRoutines = await db
      .collection('routine_recommendations')
      .where('childId', '==', 'test_child')
      .get();

    if (!allRoutines.empty) {
      const batch = db.batch();
      allRoutines.docs.forEach((doc) => {
        batch.delete(doc.ref);
      });
      await batch.commit();
      console.log(`✅ test_child 관련 루틴 추천 ${allRoutines.size}개 삭제 완료!`);
    } else {
      console.log(`⏭️  test_child 관련 루틴 추천 없음`);
    }

    console.log('\n🎉 삭제 완료! 이제 앱에서 "계획 생성하기"를 다시 눌러주세요.');
  } catch (err) {
    console.error('❌ 에러:', err);
  }

  process.exit(0);
}

deleteRoutineRecommendations();

