# 🤖 AI 일정 기능 개발 가이드

## 📚 필수 읽기 문서 (우선순위 순)

### 1️⃣ 필수 문서 (반드시 읽기)

#### `.cursorrules`
- **목적**: 프로젝트 규칙 및 금지 사항
- **중요 내용**:
  - Emotion 관련 코드 사용 금지
  - 핵심 기능 구조
  - 기술 스택 및 코딩 규칙
- **읽는 이유**: 실수로 금지된 기능을 구현하지 않도록

#### `README.md`
- **목적**: 프로젝트 전체 개요
- **중요 내용**:
  - 프로젝트 목표 및 핵심 가치
  - 주요 기능 구조
  - 기술 스택
- **읽는 이유**: 전체 맥락 이해

#### `PROJECT_STRUCTURE.md`
- **목적**: 파일 구조 및 각 파일의 역할
- **중요 섹션**:
  - `lib/repos/todo_ai_repo.dart` 설명
  - `lib/screens/todo_ai_page.dart` 설명
  - 데이터 흐름 다이어그램
  - Firestore 구조
- **읽는 이유**: 어떤 파일을 수정해야 하는지 파악

### 2️⃣ 핵심 코드 파일 (코드 읽기)

#### `lib/repos/todo_ai_repo.dart`
- **목적**: AI 루틴 추천 로직
- **현재 상태**: 기본 구조는 있으나 완성 필요
- **확인할 내용**:
  - `recommendTodo()` 메서드 구조
  - GPT 프롬프트 구조
  - API 호출 방식
  - 응답 파싱 로직
- **개선 필요 사항**:
  - 실제 일정 데이터 가져오기
  - 에러 처리 강화
  - 로딩 상태 관리

#### `lib/screens/todo_ai_page.dart`
- **목적**: AI 루틴 생성 UI
- **현재 상태**: 기본 UI는 있으나 실제 API 연동 필요
- **확인할 내용**:
  - UI 구조
  - 사용자 입력 처리
  - 추천 결과 표시
  - 저장 기능
- **개선 필요 사항**:
  - 실제 `todo_ai_repo` 연동
  - 로딩 상태 표시
  - 에러 처리 UI
  - 저장 기능 구현

### 3️⃣ 참고 문서 (필요시 참고)

#### `BRANCH_STRATEGY.md`
- **목적**: 브랜치 전략 및 커밋 규칙
- **읽는 이유**: 작업 후 커밋/푸시 방법 확인

#### `lib/repos/todo_repo.dart`
- **목적**: 할일 저장 로직
- **읽는 이유**: AI 추천 결과를 저장할 때 참고

#### `lib/providers/todo_provider.dart`
- **목적**: 할일 상태 관리
- **읽는 이유**: 상태 관리 패턴 이해

#### `lib/services/gpt_service.dart`
- **목적**: GPT API 호출 서비스
- **읽는 이유**: 다른 GPT 사용 예시 참고

## 🎯 개발 작업 체크리스트

### Phase 1: 데이터 준비
- [ ] 사용자 일정 데이터 가져오기
  - `lib/repos/event_repo.dart` 또는 `lib/repos/todo_repo.dart` 참고
  - Firestore에서 오늘 일정 조회
- [ ] 파트너 일정 데이터 가져오기
  - `auth_service.dart`의 `spouseUid` 활용
- [ ] 사용자 정보 가져오기
  - `user_provider.dart` 또는 `user_repo.dart` 활용

### Phase 2: API 연동
- [ ] `todo_ai_repo.dart`의 `recommendTodo()` 메서드 완성
  - 실제 일정 데이터 전달
  - 에러 처리 추가
  - 로딩 상태 반환
- [ ] `todo_ai_page.dart`에서 API 호출
  - `TodoAiRepo` 인스턴스 생성
  - 비동기 처리
  - 로딩 UI 표시

### Phase 3: UI 개선
- [ ] 로딩 상태 표시
  - CircularProgressIndicator 추가
  - 사용자 입력 비활성화
- [ ] 에러 처리 UI
  - 에러 메시지 표시
  - 재시도 버튼
- [ ] 추천 결과 표시 개선
  - 실제 API 응답 데이터 표시
  - 시간, 담당자, 이유 표시

### Phase 4: 저장 기능
- [ ] "이렇게 할래요" 버튼 동작
  - `todo_repo.dart`의 `saveTodo()` 호출
  - Firestore에 저장
  - 성공 메시지 표시
- [ ] "조금 수정할게요" 버튼 동작
  - 시간/담당자 수정 UI
  - 수정 후 저장
- [ ] "제가 직접할래요" 버튼 동작
  - 직접 입력 화면으로 이동

## 🔗 관련 파일 구조

```
lib/
├── repos/
│   ├── todo_ai_repo.dart      ← AI 추천 로직 (수정 필요)
│   └── todo_repo.dart          ← 저장 로직 (참고)
├── screens/
│   ├── todo_ai_page.dart       ← UI (수정 필요)
│   └── todo_page.dart          ← 결과 확인 화면 (참고)
├── providers/
│   ├── todo_provider.dart      ← 상태 관리 (참고)
│   └── user_provider.dart      ← 사용자 정보 (참고)
└── services/
    └── gpt_service.dart        ← GPT 서비스 (참고)
```

## 📝 개발 시 주의사항

### ✅ 해야 할 것
1. **Provider 패턴 사용**: 상태 관리는 Provider로
2. **에러 처리**: try-catch로 모든 API 호출 감싸기
3. **로딩 상태**: 사용자에게 진행 상황 표시
4. **Firestore 구조 준수**: `users/{uid}/todos` 경로 사용

### ❌ 하지 말아야 할 것
1. **Emotion 관련 코드 사용 금지**
   - `emotion_provider.dart` 사용 안 함
   - `auth_service.dart`의 `updateEmotion()` 사용 안 함
   - 감정 데이터를 GPT에 전달하지 않음 (현재 코드에 있지만 제거 필요)
2. **직접 API 키 사용**: Firebase Functions 프록시만 사용
3. **하드코딩**: 사용자 정보는 Provider나 Repo에서 가져오기

## 🚀 빠른 시작 가이드

### 1단계: 현재 코드 이해
```bash
# 핵심 파일 읽기
1. lib/repos/todo_ai_repo.dart
2. lib/screens/todo_ai_page.dart
3. lib/repos/todo_repo.dart (저장 로직 참고)
```

### 2단계: 데이터 흐름 파악
```
사용자 입력 (todo_ai_page)
    ↓
일정 데이터 수집 (event_repo 또는 todo_repo)
    ↓
GPT API 호출 (todo_ai_repo)
    ↓
추천 결과 표시 (todo_ai_page)
    ↓
사용자 확인/수정
    ↓
Firestore 저장 (todo_repo)
```

### 3단계: 개발 시작
1. `todo_ai_page.dart`에서 실제 데이터 가져오기
2. `todo_ai_repo.dart`의 `recommendTodo()` 완성
3. UI에 로딩/에러 상태 추가
4. 저장 기능 구현

## 💡 팁

1. **작은 단위로 커밋**: 기능별로 나눠서 커밋
2. **테스트**: 각 단계마다 실제로 동작하는지 확인
3. **에러 처리**: 예외 상황을 항상 고려
4. **사용자 경험**: 로딩 시간이 길 수 있으니 피드백 중요

## 📞 도움이 필요할 때

- 프로젝트 구조: `PROJECT_STRUCTURE.md`
- 브랜치 전략: `BRANCH_STRATEGY.md`
- Git 워크플로우: `GIT_WORKFLOW_EXPLAINED.md`

---

**Happy Coding! 🚀**

