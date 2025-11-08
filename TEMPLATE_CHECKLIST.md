# 루틴 템플릿 추가 체크리스트

## 현재 상태
- ✅ **모든 템플릿 완료!** (총 24개)
- ✅ 0-3개월: 3개 템플릿 (active_morning, balanced, evening_gentle)
- ✅ 4-6개월: 3개 템플릿
- ✅ 7-9개월: 3개 템플릿
- ✅ 10-12개월: 3개 템플릿
- ✅ 12-18개월: 3개 템플릿
- ✅ 19-24개월: 3개 템플릿
- ✅ 25-30개월: 3개 템플릿
- ✅ 31-36개월: 3개 템플릿

## 필요한 템플릿 리스트

### 리듬 타입 설명
- **active_morning**: 일찍 일어나고 오전에 활발한 타입
- **balanced**: 균형잡힌 일과 타입
- **evening_gentle**: 늦게 일어나고 저녁에 여유로운 타입

---

## 📋 연령대별 템플릿 체크리스트

### 0-3개월 (신생아)
- [x] `0_3m_active_morning` - active_morning 리듬
- [x] `0_3m_balanced` - balanced 리듬
- [x] `0_3m_evening_gentle` - evening_gentle 리듬

**특징**: 수유 중심, 짧은 깨어있는 시간, 수면이 많음

---

### 4-6개월
- [x] `4_6m_active_morning` - active_morning 리듬
- [x] `4_6m_balanced` - balanced 리듬
- [x] `4_6m_evening_gentle` - evening_gentle 리듬

**특징**: 이유식 시작, 낮잠 패턴 정착, 감각 놀이 시작

---

### 7-9개월
- [x] `7_9m_active_morning` - active_morning 리듬
- [x] `7_9m_balanced` - balanced 리듬
- [x] `7_9m_evening_gentle` - evening_gentle 리듬

**특징**: 기기 시작, 이유식 다양화, 탐색 활동 증가

---

### 10-12개월
- [x] `10_12m_active_morning` - active_morning 리듬
- [x] `10_12m_balanced` - balanced 리듬
- [x] `10_12m_evening_gentle` - evening_gentle 리듬

**특징**: 서기/걷기 시작, 손가락 음식, 독립성 증가

---

### 12-18개월 ✅
- [x] `12_18m_active_morning` - active_morning 리듬
- [x] `12_18m_balanced` - balanced 리듬
- [x] `12_18m_evening_gentle` - evening_gentle 리듬

**특징**: 걷기, 언어 발달, 자기주도성 증가

---

### 19-24개월
- [x] `19_24m_active_morning` - active_morning 리듬
- [x] `19_24m_balanced` - balanced 리듬
- [x] `19_24m_evening_gentle` - evening_gentle 리듬

**특징**: 언어 폭발기, 상상놀이 시작, 낮잠 1회로 감소

---

### 25-30개월
- [x] `25_30m_active_morning` - active_morning 리듬
- [x] `25_30m_balanced` - balanced 리듬
- [x] `25_30m_evening_gentle` - evening_gentle 리듬

**특징**: 문장 말하기, 역할놀이, 배변 훈련 시작

---

### 31-36개월
- [x] `31_36m_active_morning` - active_morning 리듬
- [x] `31_36m_balanced` - balanced 리듬
- [x] `31_36m_evening_gentle` - evening_gentle 리듬

**특징**: 사회성 발달, 규칙 이해, 유치원 준비

---

## 📝 템플릿 구조 예시

```javascript
{
  id: '연령대_리듬타입',  // 예: '4_6m_balanced'
  data: {
    ageMin: 4,           // 최소 연령 (개월)
    ageMax: 6,           // 최대 연령 (개월)
    rhythmType: 'balanced', // 'active_morning' | 'balanced' | 'evening_gentle'
    baseRoutine: [
      {
        slot: '07:00',                    // 시간 (HH:mm 형식)
        activity: '기상 및 아침 인사',      // 활동명
        tags: ['care', 'bonding'],        // 태그 배열
        context: '햇살/눈맞춤',            // 선택적: 맥락
        purpose: '안정감 형성'            // 선택적: 목적
      },
      // ... 더 많은 슬롯들
    ]
  }
}
```

## 🏷️ 사용 가능한 태그

- **care**: 돌봄 (기상, 목욕, 취침 준비 등)
- **meal**: 식사 (아침, 점심, 저녁, 간식)
- **sleep**: 수면 (낮잠, 취침)
- **play**: 놀이 (감각 놀이, 자유 놀이 등)
- **sensory**: 감각 활동
- **language**: 언어 활동 (책 읽기, 노래 등)
- **outdoor**: 야외 활동 (산책, 놀이터 등)
- **bonding**: 유대감 형성 활동
- **practical_life**: 실생활 활동 (정리, 옷 입기 등)

## 📊 통계

- **총 필요한 템플릿**: 24개 (8개 연령대 × 3개 리듬 타입)
- **현재 있는 템플릿**: 24개 ✅ **완료!**
- **추가 필요한 템플릿**: 0개

## 🎉 완료 상태

모든 연령대의 템플릿이 완성되었습니다! `functions/seed/seedTemplatesV2TagPool.js` 파일에 모든 템플릿이 포함되어 있습니다.

### 실행 방법

```bash
cd functions
node seed/seedTemplatesV2TagPool.js
```

이 명령어로 Firestore의 `routine_templates_v2` 컬렉션에 모든 템플릿이 생성/업데이트됩니다.

### 템플릿 구조 (V2)

V2 템플릿은 `timeBlocks` + `fallbackActivities` 구조를 사용합니다:

```javascript
{
  id: '0_3m_active_morning_v2',
  schemaVersion: 2,
  ageMin: 0,
  ageMax: 3,
  rhythmType: 'active_morning',
  timeBlocks: [
    { time: '06:00', tags: ['care', 'bonding'] },
    { time: '07:00', tags: ['meal'] },
    // ...
  ],
  fallbackActivities: {
    care: [{ activity: '기저귀 갈기', tip: '...' }],
    meal: [{ activity: '수유', tip: '...' }],
    // ...
  }
}
```

