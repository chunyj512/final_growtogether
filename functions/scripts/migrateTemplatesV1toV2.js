/**
 * V1 → V2 템플릿 마이그레이션 스크립트
 * 
 * V1 구조: { baseRoutine: [{ slot, activity, tags }] }
 * V2 구조: { timeBlocks: [{ time, tags }], fallbackActivities: {...} }
 * 
 * 사용법: node scripts/migrateTemplatesV1toV2.js
 */

const admin = require('firebase-admin');

admin.initializeApp({
  projectId: 'growtogether-32133',
});

const db = admin.firestore();

const FALLBACK_DEFAULTS = {
  care: [
    { activity: '옷 갈아입기 도와주기', tip: '계절에 맞는 옷을 고르게 도와주세요.' },
    { activity: '손 씻기 연습', tip: '놀이처럼 비누 거품을 만들어 보세요.' },
  ],
  meal: [
    { activity: '식탁 차리기 돕기', tip: '수저/냅킨을 가져오게 하세요.' },
    { activity: '색깔 찾기', tip: '"빨간 음식 뭐가 있을까?"' },
  ],
  play: [
    { activity: '블록 쌓기', tip: '낮은 탑부터 시작하세요.' },
    { activity: '공 굴리기', tip: '주고받기 규칙을 알려주세요.' },
  ],
  sensory: [
    { activity: '쌀놀이', tip: '다양한 용기로 옮겨 담아보세요.' },
    { activity: '천 질감 탐색', tip: '수건/스카프로 촉감 비교.' },
  ],
  language: [
    { activity: '그림책 읽기', tip: '같은 책을 반복하면 효과적입니다.' },
    { activity: '사물 이름 말하기', tip: '짧은 단어로 또박또박.' },
  ],
  outdoor: [
    { activity: '짧은 산책', tip: '주변 냄새/바람을 언어로 표현.' },
  ],
  bonding: [
    { activity: '포옹하며 아침 인사', tip: '눈맞춤으로 안정감 제공.' },
    { activity: '잠자리 대화', tip: '좋았던 일을 떠올리게 하세요.' },
  ],
  sleep: [
    { activity: '자장가', tip: '조도를 낮추고 반복 멜로디.' },
  ],
  practical_life: [
    { activity: '장난감 정리', tip: '색/종류별로 분류해 보세요.' },
  ],
};

async function migrate() {
  console.log('🔄 V1 → V2 템플릿 마이그레이션 시작...\n');

  const snap = await db.collection('routine_templates').get();
  console.log(`📋 발견된 V1 템플릿: ${snap.size}개\n`);

  for (const doc of snap.docs) {
    const d = doc.data();
    
    // V1 구조에서 timeBlocks 추출
    const timeBlocks = (d.baseRoutine || []).map((r) => ({
      time: r.slot || r.time || '12:00',
      tags: r.tags || [],
    }));

    // V2 구조 생성
    const v2 = {
      schemaVersion: 2,
      ageMin: d.ageMin,
      ageMax: d.ageMax,
      rhythmType: d.rhythmType || 'balanced',
      timeBlocks,
      fallbackActivities: FALLBACK_DEFAULTS,
    };

    // ID 생성: 기존 ID에 _v2 추가하거나 새로 생성
    const v2Id = doc.id.includes('_v2') ? doc.id : `${doc.id}_v2`;

    await db.collection('routine_templates_v2').doc(v2Id).set(v2, { merge: true });
    console.log(`✅ migrated ${doc.id} → ${v2Id} (${timeBlocks.length}개 timeBlocks)`);
  }

  console.log('\n🎉 마이그레이션 완료!');
  process.exit(0);
}

migrate().catch((err) => {
  console.error('❌ 에러:', err);
  process.exit(1);
});

