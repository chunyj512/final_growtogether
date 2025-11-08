# 루틴 템플릿 양식 가이드

## 📋 템플릿 전체 구조

```javascript
{
  id: '연령대_리듬타입',  // 예: '12_18m_active_morning'
  data: {
    ageMin: 12,                    // 필수: 최소 연령 (개월)
    ageMax: 18,                    // 필수: 최대 연령 (개월)
    rhythmType: 'active_morning',  // 필수: 리듬 타입
    baseRoutine: [                 // 필수: 기본 루틴 배열
      // 슬롯 객체들...
    ]
  }
}
```

---

## 🎯 리듬 타입 (rhythmType)

**필수 필드**, 다음 중 하나를 선택:

- `'active_morning'` - 일찍 일어나고 오전에 활발한 타입
- `'balanced'` - 균형잡힌 일과 타입
- `'evening_gentle'` - 늦게 일어나고 저녁에 여유로운 타입

---

## 📝 슬롯 (baseRoutine 배열의 각 항목) 구조

### 필수 필드

```javascript
{
  slot: '07:00',              // 필수: 시간 (HH:mm 형식)
  activity: '기상 및 아침 인사', // 필수: 활동명
  tags: ['care', 'bonding']   // 필수: 태그 배열 (최소 1개)
}
```

### 선택 필드

```javascript
{
  slot: '08:00',
  activity: '활발한 놀이',
  tags: ['play', 'sensory'],
  context: '감각 중심',        // 선택: 활동의 맥락/상황
  purpose: '탐색/집중'         // 선택: 활동의 목적
}
```

---

## 🏷️ 사용 가능한 태그

각 슬롯은 **최소 1개 이상의 태그**를 가져야 합니다.

### 기본 태그 카테고리

- **`care`** - 돌봄 활동
  - 예: 기상, 목욕, 취침 준비, 옷 입기 등

- **`meal`** - 식사 관련
  - 예: 아침 식사, 점심, 저녁, 간식, 수유, 이유식 등

- **`sleep`** - 수면 관련
  - 예: 낮잠, 취침, 수면 준비 등

- **`play`** - 놀이 활동
  - 예: 자유 놀이, 역할놀이, 상상놀이 등

- **`sensory`** - 감각 활동
  - 예: 감각 놀이, 촉각 탐색, 소리 듣기 등

- **`language`** - 언어 활동
  - 예: 책 읽기, 노래 부르기, 이야기 나누기 등

- **`outdoor`** - 야외 활동
  - 예: 산책, 놀이터, 바깥 나들이 등

- **`bonding`** - 유대감 형성
  - 예: 눈 맞춤, 포옹, 함께 보내는 시간 등

- **`practical_life`** - 실생활 활동
  - 예: 정리, 옷 접기, 도움 주기 등

### 태그 조합 예시

태그는 여러 개를 조합하여 활동의 특성을 더 정확하게 표현할 수 있습니다:

- `['care', 'bonding']` - 돌봄 + 유대감
  - 예: 기상 및 아침 인사, 취침 준비

- `['play', 'sensory']` - 놀이 + 감각
  - 예: 감각 놀이, 촉각 탐색

- `['language', 'bonding']` - 언어 + 유대감
  - 예: 책 읽기, 노래 부르기

- `['care', 'sleep', 'bonding']` - 돌봄 + 수면 + 유대감
  - 예: 취침 준비, 낮잠 전 루틴

- `['meal', 'bonding']` - 식사 + 유대감
  - 예: 함께하는 식사 시간

- `['outdoor', 'sensory']` - 야외 + 감각
  - 예: 바깥에서의 자연 탐색

---

## 📊 실제 템플릿 예시

### 예시 1: active_morning 리듬

일찍 일어나고 오전에 활발한 타입의 템플릿 예시입니다.

```javascript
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
}
```

**특징**: 
- 일찍 기상 (06:30)
- 오전에 활발한 놀이 활동
- 오후에는 비교적 여유로운 활동

### 예시 2: balanced 리듬

균형잡힌 일과 타입의 템플릿 예시입니다.

```javascript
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
}
```

**특징**:
- 표준적인 기상 시간 (07:00)
- 오전과 오후 활동의 균형
- 적절한 낮잠 시간 배치

### 예시 3: evening_gentle 리듬

늦게 일어나고 저녁에 여유로운 타입의 템플릿 예시입니다.

```javascript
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
}
```

**특징**:
- 늦은 기상 시간 (08:00)
- 오전에는 조용한 활동
- 저녁 시간을 활용한 여유로운 루틴

---

## 💡 작성 팁

### 1. 시간 간격
- 슬롯 간 적절한 시간 간격 유지 (최소 30분~1시간)
- 아이의 연령대에 맞는 활동 시간 고려
- 식사 전후 시간 여유 확보

### 2. 태그 다양성
- 다양한 태그 조합으로 활동의 특성 표현
- 단일 태그보다는 의미 있는 조합 사용 권장
- 예: `['play', 'sensory']` > `['play']`

### 3. 맥락 정보 활용
- `context`와 `purpose` 필드를 활용하면 GPT가 더 정확한 추천 가능
- 선택 필드이지만, 제공 시 더 풍부한 일정 생성 가능
- 예: `context: '감각 중심'`, `purpose: '탐색/집중'`

### 4. 연령대별 특성 고려
- 각 연령대의 발달 단계를 고려한 활동 배치
- 신생아: 수유 중심, 짧은 깨어있는 시간
- 유아: 놀이와 탐색 활동 증가
- 걸음마기: 독립성과 자기주도성 증가

---

## ⚠️ 주의사항

1. **시간 형식**: `slot` 필드는 반드시 `'HH:mm'` 형식 (예: `'07:00'`, `'19:30'`)
2. **태그 필수**: 각 슬롯은 최소 1개 이상의 태그 필요
3. **ID 명명 규칙**: `{ageMin}_{ageMax}m_{rhythmType}` 형식 권장
4. **연령 범위**: `ageMin`과 `ageMax`는 겹치지 않도록 주의
5. **리듬 타입**: 각 연령대마다 3가지 리듬 타입 모두 필요

---

## 📝 템플릿 추가 방법

### 1. 파일 수정
`functions/seedTemplatesV2.js` 파일의 `templates` 배열에 새 템플릿을 추가합니다.

### 2. 실행
터미널에서 다음 명령어를 실행합니다:

```bash
cd functions
node seedTemplatesV2.js
```

### 3. 확인
Firebase Console의 Firestore에서 `routine_templates` 컬렉션에 새 템플릿이 추가되었는지 확인합니다.

---

## 🔍 템플릿 검증 체크리스트

템플릿을 작성한 후 다음 항목을 확인하세요:

- [ ] `id` 필드가 올바른 형식인가? (`{ageMin}_{ageMax}m_{rhythmType}`)
- [ ] `ageMin`과 `ageMax`가 올바르게 설정되었는가?
- [ ] `rhythmType`이 3가지 중 하나인가? (`active_morning`, `balanced`, `evening_gentle`)
- [ ] `baseRoutine` 배열이 비어있지 않은가?
- [ ] 각 슬롯에 `slot`, `activity`, `tags` 필드가 모두 있는가?
- [ ] 각 슬롯의 `tags` 배열이 최소 1개 이상인가?
- [ ] 시간 형식이 `HH:mm` 형식인가?
- [ ] 슬롯 간 시간 간격이 적절한가? (최소 30분)
- [ ] 하루 일정이 논리적으로 흐르는가? (기상 → 식사 → 활동 → 수면 등)

---

## 📊 연령대별 특징 요약

### 0-3개월 (신생아)
- 수유 중심, 짧은 깨어있는 시간
- 수면이 많음 (하루 14-17시간)
- 기본적인 돌봄 활동 중심

### 4-6개월
- 이유식 시작
- 낮잠 패턴 정착 (보통 2-3회)
- 감각 놀이 시작

### 7-9개월
- 기기 시작
- 이유식 다양화
- 탐색 활동 증가

### 10-12개월
- 서기/걷기 시작
- 손가락 음식
- 독립성 증가

### 12-18개월
- 걷기, 언어 발달
- 자기주도성 증가
- 낮잠 1-2회

### 19-24개월
- 언어 폭발기
- 상상놀이 시작
- 낮잠 1회로 감소

### 25-30개월
- 문장 말하기
- 역할놀이
- 배변 훈련 시작

### 31-36개월
- 사회성 발달
- 규칙 이해
- 유치원 준비
