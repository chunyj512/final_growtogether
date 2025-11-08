const admin = require('firebase-admin');
const packages = require('./packageData');

admin.initializeApp({
  projectId: 'growtogether-32133',
});

const db = admin.firestore();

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
