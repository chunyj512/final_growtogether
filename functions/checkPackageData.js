const admin = require('firebase-admin');

admin.initializeApp({
  projectId: 'growtogether-32133',
});

const db = admin.firestore();

async function checkPackageData() {
  console.log('🔍 패키지 데이터 확인 시작...\n');

  // 1. children 문서 확인
  const childDoc = await db.collection('children').doc('test_child').get();
  if (childDoc.exists) {
    const child = childDoc.data();
    console.log('✅ children/test_child 존재');
    console.log(`   - ageMonth: ${child.ageMonth}`);
    console.log(`   - activeTags: ${JSON.stringify(child.activeTags)}`);
    console.log(`   - selectedPackages: ${JSON.stringify(child.selectedPackages || [])}`);
    
    if (!child.selectedPackages || child.selectedPackages.length === 0) {
      console.log('❌ selectedPackages가 없습니다!');
    }
  } else {
    console.log('❌ children/test_child 문서가 없습니다!');
  }

  console.log('\n');

  // 2. packages 컬렉션 확인
  const packageIds = ['montessori', 'working_parent'];
  for (const pkgId of packageIds) {
    const pkgDoc = await db.collection('packages').doc(pkgId).get();
    if (pkgDoc.exists) {
      const pkg = pkgDoc.data();
      console.log(`✅ packages/${pkgId} 존재`);
      console.log(`   - name: ${pkg.name}`);
      console.log(`   - philosophy: ${pkg.philosophy?.substring(0, 50)}...`);
      console.log(`   - weights: ${JSON.stringify(pkg.weights || {})}`);
      console.log(`   - overrides: ${(pkg.overrides || []).length}개`);
      console.log(`   - gptHints: ${pkg.gptHints ? '있음' : '없음'}`);
    } else {
      console.log(`❌ packages/${pkgId} 문서가 없습니다!`);
    }
    console.log('');
  }

  process.exit(0);
}

checkPackageData().catch((err) => {
  console.error('❌ 에러:', err);
  process.exit(1);
});

