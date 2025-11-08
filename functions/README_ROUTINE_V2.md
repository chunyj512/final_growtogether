# Routine V2 (Template → Tag Pool 구조)

## 📋 개요

Routine V2는 **Template → Tag Pool 구조**로 전환된 루틴 추천 엔진입니다. 기존 V1의 고정된 활동 목록 대신, 템플릿은 시간대와 태그만 제공하고 실제 활동은 확장팩(Package)이 정의하는 유연한 구조입니다.

### 🎯 핵심 설계 철학

1. **템플릿 = 시간대 + 태그 풀**: 템플릿은 "언제 무엇을 해야 하는지"의 구조만 제공
2. **확장팩 = 실제 활동 정의**: 확장팩이 구체적인 활동을 정의하여 우선 적용
3. **Fallback = 기본 활동**: 확장팩이 없는 시간대는 템플릿의 기본 활동으로 자동 채움
4. **중복 방지**: 하루에 같은 활동이 두 번 나오지 않도록 보장

---

## 🏗️ 아키텍처

### 데이터 흐름

```
1. 아이 정보 로드 (나이, 리듬 타입, 선택된 확장팩)
   ↓
2. 템플릿 선택 (나이 + 리듬 타입 매칭)
   ↓
3. 슬롯 초기화 (timeBlocks 기반)
   ↓
4. 확장팩 오버라이드 적용 (우선순위 높음)
   ↓
5. Fallback 활동 채우기 (빈 슬롯만)
   ↓
6. 시간순 정렬
   ↓
7. 최종 루틴 생성
```

### 핵심 구조

- **Template**: `timeBlocks` (시간대 + 태그) + `fallbackActivities` (태그별 기본 활동)
- **Package**: `overrides` (시간/태그 기반 활동 덮어쓰기)
- **결과**: Package 우선, Template fallback으로 빈 슬롯 채움

---

## 📊 템플릿 구조

### V2 템플릿 스키마

```typescript
interface TemplateV2 {
  schemaVersion: 2;
  ageMin: number;         // 개월 단위 최소 나이
  ageMax: number;         // 개월 단위 최대 나이
  rhythmType: 'active_morning' | 'balanced' | 'evening_gentle';
  timeBlocks: Array<{ time: HHmm; tags: string[] }>;
  fallbackActivities: Record<string, Array<{ activity: string; tip?: string }>>;
}
```

### 템플릿 예시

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
    { time: '10:30', tags: ['sleep'] },
    { time: '12:00', tags: ['meal', 'bonding'] },
    { time: '13:30', tags: ['outdoor', 'care'] },
    { time: '15:00', tags: ['language', 'bonding'] },
    { time: '16:30', tags: ['play'] },
    { time: '18:00', tags: ['meal', 'bonding'] },
    { time: '19:30', tags: ['care', 'sleep', 'bonding'] }
  ],
  fallbackActivities: {
    care: [
      { activity: '옷 갈아입기 도와주기', tip: '계절에 맞는 옷을 고르게 도와주세요.' },
      { activity: '세수 돕기', tip: '젖은 손수건으로 얼굴을 닦아요.' }
    ],
    meal: [
      { activity: '식탁 차리기 돕기', tip: '수저/냅킨을 가져오게 하세요.' },
      { activity: '함께 식사하기', tip: '눈을 마주치며 먹어요.' }
    ],
    play: [
      { activity: '블록 쌓기 놀이', tip: '천천히 쌓으며 이름을 붙이세요.' },
      { activity: '그림 그리기', tip: '색연필을 고르게 하세요.' }
    ],
    // ... 더 많은 태그별 활동
  }
}
```

---

## 📦 확장팩(Package) 구조

### 확장팩 스키마

```typescript
interface PackageDoc {
  id: string;
  name: string;
  description?: string;
  overrides: PackageOverride[];
}

interface PackageOverride {
  when: {
    time?: `${HHmm}~${HHmm}`;  // 시간 범위 (예: '08:00~09:00')
    ifTagsAny?: string[];        // 태그 조건 (예: ['play', 'sensory'])
  };
  action: 'insert' | 'replace_or_insert';
  item: {
    time?: HHmm;                 // 표시용 시간 (선택)
    activity: string;            // 활동 이름
    tags: string[];              // 태그
    tip?: string;                // 팁
  };
}
```

### 확장팩 예시

```javascript
{
  id: 'montessori',
  name: '몬테소리 팩',
  description: '감각 탐색과 실생활 기술 중심 루틴. 손으로 배우고, 스스로 해보는 하루.',
  overrides: [
    {
      when: { 
        time: '08:00~09:00', 
        ifTagsAny: ['play'] 
      },
      action: 'replace_or_insert',
      item: {
        time: '08:30',
        activity: '물따르기 놀이',
        tags: ['play', 'sensory'],
        tip: '컵 두 개로 물을 옮기게 해보세요.'
      }
    },
    {
      when: { 
        time: '09:00~10:00', 
        ifTagsAny: ['play'] 
      },
      action: 'insert',
      item: {
        time: '09:15',
        activity: '집게로 콩 옮기기',
        tags: ['play', 'fine_motor'],
        tip: '큰 콩을 집게로 옮기게 해보세요.'
      }
    }
    // ... 더 많은 오버라이드
  ]
}
```

### 오버라이드 액션 타입

- **`replace_or_insert`**: 해당 시간대/태그의 기존 활동을 교체하거나, 매칭되는 슬롯이 없으면 새로 추가
- **`insert`**: 빈 슬롯에만 추가 (기존 활동이 있으면 스킵)

---

## ⚙️ 동작 원리

### 1. 템플릿 선택

```typescript
// 아이의 나이와 리듬 타입으로 템플릿 검색
const template = await db
  .collection('routine_templates_v2')
  .where('rhythmType', '==', rhythm)
  .where('ageMax', '>=', age)
  .where('ageMin', '<=', age)
  .limit(1)
  .get();
```

**Fallback 처리:**
- 나이가 36개월 초과 → 36개월로 제한하여 검색
- 리듬 타입 매칭 실패 → 리듬 타입 없이 검색
- 최종 Fallback → 31-36개월 템플릿 사용

### 2. 슬롯 초기화

```typescript
const slots: Slot[] = template.timeBlocks.map((b) => ({
  time: b.time,
  tags: b.tags,
  activity: null,
  __source: 'template' as const,
}));
```

### 3. 확장팩 오버라이드 적용

```typescript
// 선택된 확장팩들의 오버라이드를 모두 수집
const overrides: PackageOverride[] = [];
for (const packageId of selectedPackages) {
  const pkg = await db.collection('packages').doc(packageId).get();
  overrides.push(...(pkg.data()?.overrides ?? []));
}

// 오버라이드 적용 (중복 방지 포함)
applyOverrides(slots, overrides);
```

**중복 방지 로직:**
- 이미 사용된 활동은 스킵
- 한 오버라이드는 한 슬롯에만 적용
- `usedActivities` Set으로 추적

### 4. Fallback 활동 채우기

```typescript
// 빈 슬롯에만 fallback 활동 채우기
fillFallbacks(slots, template.fallbackActivities);
```

**Fallback 선택 로직:**
1. 슬롯의 태그 순서대로 fallback 활동 검색
2. 이미 사용된 활동은 제외
3. 사용 가능한 활동이 없으면 중복 허용 (최소한의 fallback)

### 5. 시간순 정렬

```typescript
slots.sort((a, b) => {
  return toMinutes(a.time) - toMinutes(b.time);
});
```

**정렬 기준:**
- 시간만 기준으로 정렬 (분 단위로 변환하여 비교)
- Package와 Template 구분 없이 시간순만 적용

---

## 🔧 주요 기능

### ✅ 활동 중복 방지

하루에 같은 활동이 두 번 나오지 않도록 보장:

```typescript
// applyOverrides와 fillFallbacks 모두에서 중복 체크
const usedActivities = new Set<string>();

// 이미 사용된 활동은 스킵
if (usedActivities.has(item.activity)) {
  continue;
}

// 활동 적용 시 Set에 추가
usedActivities.add(item.activity);
```

### ✅ 시간순 정렬

정확한 시간 계산을 위해 분 단위로 변환:

```typescript
export function toMinutes(t: HHmm): number {
  const [h, m] = t.split(':').map(Number);
  return h * 60 + m;
}
```

### ✅ 36개월 초과 아이 처리

템플릿 범위를 벗어나는 나이에 대한 fallback:

```typescript
const searchAge = Math.min(age, 36); // 최대 36개월로 제한
```

---

## 🚀 사용 방법

### 1. 템플릿 시드

새로운 V2 템플릿 추가:

```bash
cd functions
node seed/seedTemplatesV2TagPool.js
```

### 2. 확장팩 시드

확장팩 데이터 업데이트:

```bash
cd functions
node seedPackages.js
```

### 3. 빌드 및 배포

```bash
cd functions
npm run build
firebase deploy --only functions:recommendRoutineV2
```

### 4. Firestore 인덱스 배포

```bash
firebase deploy --only firestore:indexes
```

필요한 인덱스:
- `routine_templates_v2`: `rhythmType`, `ageMax`, `ageMin`
- `routine_templates_v2`: `ageMax`, `ageMin`

### 5. 테스트

```bash
curl -X POST \
  -H "Content-Type: application/json" \
  -d '{"childId":"YOUR_CHILD_ID","date":"2025-11-08"}' \
  https://asia-northeast3-growtogether-32133.cloudfunctions.net/recommendRoutineV2
```

---

## 📝 주의사항

### 시간 형식
- **HH:mm 형식 유지** (예: `'06:30'`, `'19:00'`)
- TypeScript 타입: `HHmm = \`${number}${number}:${number}${number}\``

### 태그 스펠링 통일
표준 태그 목록:
- `care`: 돌봄 (기저귀, 목욕 등)
- `meal`: 식사
- `play`: 놀이
- `sensory`: 감각 놀이
- `language`: 언어 발달
- `outdoor`: 야외 활동
- `bonding`: 유대감 형성
- `sleep`: 수면
- `practical_life`: 실생활 기술
- `fine_motor`: 소근육 발달
- `gross_motor`: 대근육 발달

### 컬렉션 이름
- **템플릿**: `routine_templates_v2`
- **확장팩**: `packages`
- **루틴 추천**: `routine_recommendations`

### 우선순위
1. **확장팩 오버라이드** (최우선)
2. **템플릿 fallback** (확장팩이 없는 시간대만)

---

## 📁 파일 구조

```
functions/
├── src/
│   ├── types.ts                    # TypeScript 타입 정의
│   ├── recommendRoutineV2.ts       # 메인 추천 엔진 (Cloud Function)
│   └── lib/
│       ├── time.ts                 # 시간 유틸리티 (toMinutes, within)
│       ├── overrides.ts            # 오버라이드/fallback 로직
│       └── validators.ts           # 템플릿 검증
├── seed/
│   └── seedTemplatesV2TagPool.js   # V2 템플릿 시드 스크립트
├── packages/                       # 확장팩 데이터 파일
│   ├── montessori.js
│   ├── attachment.js
│   ├── autonomy.js
│   └── ...
├── packageData.js                  # 확장팩 통합 파일
└── seedPackages.js                 # 확장팩 시드 스크립트
```

---

## 🔍 디버깅

### 로그 확인

Cloud Function 로그에서 다음 정보 확인:

```
[recommendRoutineV2] child 로드: ageMonth=43, ageInMonths=undefined
[recommendRoutineV2] 선택된 리듬: balanced, 나이: 36개월
[recommendRoutineV2] 템플릿 검색 시작: rhythmType=balanced, age=36
[recommendRoutineV2] 메인 쿼리 결과: 1개
[recommendRoutineV2] 슬롯 초기화: 10개
[recommendRoutineV2] 패키지 오버라이드: 35개
[applyOverrides] 중복 활동 스킵: 집중 놀이(책/블록)
[fillFallbacks] 완료: 8개 채움, 0개 빈 슬롯, 사용된 활동: 10개
[recommendRoutineV2] 정렬 전: 06:30 (390분), 07:00 (420분), ...
[recommendRoutineV2] 정렬 후: 06:30 (390분), 07:00 (420분), ...
```

### 빈 슬롯 확인

활동이 없는 슬롯이 있으면 경고 로그 출력:

```
[fillFallbacks] 활동을 찾을 수 없는 슬롯: time=15:00, tags=language,bonding
```

---

## 🎯 향후 개선 사항

- [ ] 템플릿별 활동 다양성 증가
- [ ] 확장팩 조합 최적화
- [ ] 시간대별 활동 밀도 조절
- [ ] 사용자 피드백 기반 활동 추천
- [ ] A/B 테스트를 통한 템플릿 최적화

---

## 📚 관련 문서

- [TEMPLATE_FORMAT.md](../TEMPLATE_FORMAT.md) - 템플릿 형식 상세 설명
- [TEMPLATE_CHECKLIST.md](../TEMPLATE_CHECKLIST.md) - 템플릿 체크리스트
- [README.md](../README.md) - 프로젝트 전체 README

