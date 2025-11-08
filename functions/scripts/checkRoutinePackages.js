/**
 * routine_recommendations 문서의 패키지 적용 여부를 터미널에서 확인하는 스크립트
 *
 * 사용법:
 *   node scripts/checkRoutinePackages.js <childId> <date>
 *
 * 예시:
 *   node scripts/checkRoutinePackages.js pCGMesM7KFRur5QIUkz0t3SRkao1 2025-11-08
 */

const admin = require('firebase-admin');

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

async function main() {
  const [, , childId, date] = process.argv;

  if (!childId || !date) {
    console.error('Usage: node scripts/checkRoutinePackages.js <childId> <date>');
    process.exit(1);
  }

  const recId = `${date}_${childId}`;

  try {
    const doc = await db.collection('routine_recommendations').doc(recId).get();
    if (!doc.exists) {
      console.log(`⚠️ routine_recommendations/${recId} 문서를 찾을 수 없습니다.`);
      return;
    }

    const data = doc.data();
    console.log(`✅ routine_recommendations/${recId} 문서`);
    console.log(`- appliedPackages: ${JSON.stringify(data.appliedPackages)}`);
    console.log(`- selectedPackages: ${JSON.stringify(data.selectedPackages)}`);
    console.log(`- items: ${Array.isArray(data.items) ? data.items.length : 0}개`);
    console.log(`- 저장 필드: ${Object.keys(data).join(', ')}`);
  } catch (err) {
    console.error('❌ 문서 조회 실패:', err);
    process.exit(1);
  }
}

main();

