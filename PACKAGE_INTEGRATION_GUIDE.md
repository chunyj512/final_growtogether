# 패키지 통합 가이드

## 📋 개요

이 가이드는 패키지 정보를 GPT 일정 추천에 통합하는 방법을 설명합니다.

---

## 🔧 구현 완료 사항

### 1. `api/index.js` 수정 완료

`recommendRoutine` 함수가 이제 패키지 정보를 GPT에게 전달합니다:

- `children` 문서에서 `selectedPackages` 필드 읽기
- `packages` 컬렉션에서 패키지 상세 정보 조회
- 패키지 철학과 예시 일정을 GPT 프롬프트에 포함
- 생성된 루틴에 `selectedPackages` 정보 저장

### 2. 패키지 시드 스크립트 생성

`functions/seedPackages.js` 파일이 생성되었습니다. 이 스크립트는:
- 9개의 패키지를 `packages` 컬렉션에 저장
- 각 패키지의 철학, 설명, 예시 일정 포함

---

## 🚀 사용 방법

### 1단계: 패키지 데이터 생성

```bash
cd functions
node seedPackages.js
```

이 명령어는 다음 패키지들을 Firestore에 생성합니다:
- `montessori` (몬테소리 팩)
- `attachment` (애착 육아 팩)
- `autonomy` (자율 존중 팩)
- `working_parent` (맞벌이 부모 팩)
- `working_mom_dad` (워킹맘&대디 팩)
- `grandparents` (조부모 돌봄 팩)
- `picky_eating` (편식 해결 팩)
- `separation_anxiety` (분리 불안 팩)
- `development_delay` (발달 지연 케어 팩)

### 2단계: children 문서에 패키지 추가

Firestore Console에서 `children/{childId}` 문서를 열고 `selectedPackages` 필드를 추가하세요:

```json
{
  "ageMonth": 15,
  "activeTags": ["play", "outdoor"],
  "name": "테스트 아이",
  "selectedPackages": ["montessori", "working_parent"]
}
```

또는 코드로:

```javascript
await db.collection('children').doc('test_child').update({
  selectedPackages: ['montessori', 'working_parent']
});
```

### 3단계: Functions 배포

```bash
cd api
firebase deploy --only functions:recommendRoutine
```

### 4단계: 테스트

```bash
curl -X POST https://asia-northeast3-growtogether-32133.cloudfunctions.net/recommendRoutine \
  -H "Content-Type: application/json" \
  -d '{"childId":"test_child","date":"2025-01-15"}'
```

---

## 📊 패키지 ID 매핑

| 한글 이름 | 영문 ID |
|---------|---------|
| 몬테소리 팩 | `montessori` |
| 애착 육아 팩 | `attachment` |
| 자율 존중 팩 | `autonomy` |
| 맞벌이 부모 팩 | `working_parent` |
| 워킹맘&대디 팩 | `working_mom_dad` |
| 조부모 돌봄 팩 | `grandparents` |
| 편식 해결 팩 | `picky_eating` |
| 분리 불안 팩 | `separation_anxiety` |
| 발달 지연 케어 팩 | `development_delay` |

---

## 🎯 예상 결과

### 패키지 없이 (기존)
```json
[
  {"time": "07:00", "activity": "기상", "tip": "아침 햇살을 느끼며 하루를 시작해요."},
  {"time": "08:00", "activity": "아침 식사", "tip": "영양 가득한 아침으로 에너지를 채워주세요."},
  ...
]
```

### 몬테소리 팩 + 맞벌이 부모 팩 선택 시
```json
[
  {"time": "07:00", "activity": "기상", "tip": "아이가 스스로 일어날 수 있도록 자연스럽게 깨워주세요."},
  {"time": "07:30", "activity": "함께 아침 준비", "tip": "아이가 선택할 수 있는 옵션을 제공하세요."},
  {"time": "09:00", "activity": "감각 놀이 (컵 따르기)", "tip": "스스로 탐색할 기회를 주세요. 완벽하지 않아도 괜찮아요."},
  {"time": "12:30", "activity": "생활 기술 활동 (식기 정리)", "tip": "시도하는 과정을 존중하세요."},
  {"time": "19:00", "activity": "저녁 식사와 하루 이야기", "tip": "제한된 시간이지만 아이에게 집중하세요."},
  ...
]
```

---

## 🔍 디버깅

### 패키지가 적용되지 않는 경우

1. **children 문서 확인**
   ```javascript
   const child = await db.collection('children').doc('test_child').get();
   console.log('selectedPackages:', child.data().selectedPackages);
   ```

2. **packages 컬렉션 확인**
   ```javascript
   const pkg = await db.collection('packages').doc('montessori').get();
   console.log('package data:', pkg.data());
   ```

3. **Functions 로그 확인**
   Firebase Console → Functions → recommendRoutine → 로그에서 프롬프트 확인

---

## 📝 다음 단계

1. ✅ 패키지 데이터 Firestore에 저장
2. ✅ recommendRoutine 함수 수정
3. ⏳ Flutter 앱에서 패키지 선택 시 children 문서 업데이트
4. ⏳ 패키지 선택 UI와 연동

---

## 🎨 Flutter 앱 연동 예시

패키지 선택 시 children 문서를 업데이트하는 코드:

```dart
Future<void> updateChildPackages(String childId, List<String> packageIds) async {
  await FirebaseFirestore.instance
    .collection('children')
    .doc(childId)
    .update({
      'selectedPackages': packageIds,
    });
}
```

패키지 이름을 ID로 변환:

```dart
String getPackageId(String packageName) {
  final map = {
    '몬테소리 팩': 'montessori',
    '애착 육아 팩': 'attachment',
    '자율 존중 팩': 'autonomy',
    '맞벌이 부모 팩': 'working_parent',
    '워킹맘&대디 팩': 'working_mom_dad',
    '조부모 돌봄 팩': 'grandparents',
    '편식 해결 팩': 'picky_eating',
    '분리 불안 팩': 'separation_anxiety',
    '발달 지연 케어 팩': 'development_delay',
  };
  return map[packageName] ?? '';
}
```

