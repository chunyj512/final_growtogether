# Routine V2 (Template → Tag Pool 구조)

## 개요

Template → Tag Pool 구조로 전환된 루틴 추천 엔진입니다.

### 핵심 구조

- **Template**: `timeBlocks` (시간대 + 태그) + `fallbackActivities` (태그별 기본 활동)
- **Package**: `overrides` (시간/태그 기반 활동 덮어쓰기)
- **결과**: Package 우선, Template fallback으로 빈 슬롯 채움

## 사용 방법

### 1. 템플릿 마이그레이션 (V1 → V2)

기존 V1 템플릿을 V2 구조로 변환:

```bash
cd functions
node scripts/migrateTemplatesV1toV2.js
```

### 2. 템플릿 시드

새로운 V2 템플릿 추가:

```bash
cd functions
node seed/seedTemplatesV2TagPool.js
```

### 3. 빌드 및 배포

```bash
cd functions
npm run build
firebase deploy --only functions:recommendRoutineV2
```

### 4. 테스트

```bash
curl -X POST \
  -H "Content-Type: application/json" \
  -d '{"childId":"YOUR_CHILD_ID","date":"2025-01-08"}' \
  https://asia-northeast3-growtogether-32133.cloudfunctions.net/recommendRoutineV2
```

## 템플릿 구조

### V2 템플릿 예시

```javascript
{
  id: '12_18m_balanced_v2',
  schemaVersion: 2,
  ageMin: 12,
  ageMax: 18,
  rhythmType: 'balanced',
  timeBlocks: [
    { time: '06:30', tags: ['care', 'bonding'] },
    { time: '07:30', tags: ['meal'] },
    { time: '09:00', tags: ['play', 'sensory'] },
    // ...
  ],
  fallbackActivities: {
    care: [
      { activity: '옷 갈아입기 도와주기', tip: '계절에 맞는 옷을 고르게 도와주세요.' },
      // ...
    ],
    meal: [
      { activity: '식탁 차리기 돕기', tip: '수저/냅킨을 가져오게 하세요.' },
      // ...
    ],
    // ...
  }
}
```

## 패키지 오버라이드 구조

```javascript
{
  id: 'montessori',
  name: '몬테소리 팩',
  overrides: [
    {
      when: { time: '08:30~09:30', ifTagsAny: ['play'] },
      action: 'replace_or_insert',
      item: {
        activity: '물따르기 놀이',
        tags: ['play', 'sensory'],
        tip: '컵 두 개로 물 옮기기.'
      }
    }
  ]
}
```

## 주의사항

- HH:mm 형식 유지 (예: `'06:30'`, `'19:00'`)
- 태그 스펠링 통일 (예: `care`, `meal`, `play`, `sensory`, `language`, `outdoor`, `bonding`, `sleep`, `practical_life`)
- `routine_templates_v2` 컬렉션 사용
- Package 오버라이드가 Template fallback보다 우선순위 높음

## 파일 구조

```
functions/
├── src/
│   ├── types.ts              # 타입 정의
│   ├── recommendRoutineV2.ts # 메인 추천 엔진
│   └── lib/
│       ├── time.ts           # 시간 유틸
│       ├── overrides.ts      # 오버라이드/fallback 로직
│       └── validators.ts     # 템플릿 검증
├── seed/
│   └── seedTemplatesV2TagPool.js  # V2 템플릿 시드
└── scripts/
    └── migrateTemplatesV1toV2.js  # V1→V2 마이그레이션
```

