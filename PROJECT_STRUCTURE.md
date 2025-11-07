# 📁 GrowTogether 프로젝트 파일 구조 상세 설명

## 📋 목차
1. [프로젝트 개요](#프로젝트-개요)
2. [핵심 아키텍처](#핵심-아키텍처)
3. [파일별 상세 설명](#파일별-상세-설명)
4. [데이터 흐름](#데이터-흐름)
5. [Firestore 구조](#firestore-구조)

---

## 프로젝트 개요

**GrowTogether**는 맞벌이 초보 부모를 위한 AI 기반 공동육아 자동화 앱입니다.

### 기술 스택
- **Frontend**: Flutter (Dart 3.9+)
- **Backend**: Firebase (Auth, Firestore, Storage)
- **AI**: OpenAI GPT API (Firebase Functions 프록시)
- **State Management**: Provider 패턴
- **UI**: Material 3 + Custom Theme

---

## 핵심 아키텍처

```
┌─────────────────────────────────────────┐
│         UI Layer (Screens)              │
│  todo_page, counselor_chat, diary...   │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│      State Management (Providers)        │
│  user_provider, todo_provider...         │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│      Data Layer (Repos)                  │
│  todo_repo, user_repo, todo_ai_repo...  │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│      Services Layer                      │
│  auth_service, gpt_service...            │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│      Firebase Backend                    │
│  Auth, Firestore, Storage                 │
└──────────────────────────────────────────┘
```

---

## 파일별 상세 설명

### 🎯 진입점

#### `lib/main.dart`
- **역할**: 앱의 진입점
- **현재 상태**: 기본 Flutter 템플릿 코드 (실제 앱 로직은 `main.dart.backup`에 있음)
- **주요 기능**:
  - MaterialApp 초기화
  - 라우팅 설정
  - Provider 설정

---

### 📱 화면 (Screens)

#### `lib/screens/home_page.dart`
- **역할**: 메인 홈 화면
- **기능**:
  - 하단 네비게이션 바 (캘린더, 투두, 홈, AI, 설정)
  - 진행률 표시
  - 주요 기능으로 이동하는 네비게이션

#### `lib/screens/todo_ai_page.dart`
- **역할**: AI 루틴 생성 화면
- **기능**:
  - 사용자가 할 일을 텍스트로 입력
  - AI가 시간, 담당자, 이유를 추천
  - 추천 결과를 카드로 표시
  - "이렇게 할래요", "조금 수정할게요", "제가 직접할래요" 선택
- **연동**:
  - `todo_ai_repo.dart`: AI 추천 로직
  - `todo_repo.dart`: 최종 저장

#### `lib/screens/todo_page.dart`
- **역할**: 루틴 체크 화면
- **기능**:
  - 날짜별 루틴 목록 표시
  - 부모별 필터링 (엄마/아빠/전체)
  - 루틴 완료 체크
  - 확장팩 활동 상세 보기
  - 완료된 루틴은 취소선 표시
- **주요 위젯**:
  - `CalendarDayItem`: 날짜 선택 바
  - `TodoCompletionPopup`: 완료 확인 팝업
  - `ActivityDetailModal`: 확장팩 활동 상세

#### `lib/screens/counselor_selection_page.dart`
- **역할**: AI 상담사 선택 화면
- **기능**:
  - 3명의 상담사 캐릭터 선택
  - 각 상담사별 특성 표시

#### `lib/screens/counselor_chat_page.dart` (위젯)
- **역할**: AI 상담 채팅 화면
- **기능**:
  - 실시간 GPT와의 Q&A
  - 자주 묻는 질문 카드 표시
  - 음성 입력 지원 (UI만)
  - 메시지 전송
- **연동**:
  - `gpt_service.dart`: GPT API 호출

#### `lib/screens/diary_activity_selection_screen.dart`
- **역할**: 일기 작성을 위한 활동 선택 화면
- **기능**:
  - 하루 동안 수행한 활동 선택
  - 해시태그 표시
  - 추가 메모 입력

#### `lib/screens/diary_generating_screen.dart`
- **역할**: AI 일기 생성 중 화면
- **기능**:
  - 로딩 애니메이션
  - 생성 중 메시지 표시
  - 3초 후 자동으로 미리보기 화면으로 이동
- **연동**:
  - `diary_preview_screen.dart`: 생성된 일기 표시

#### `lib/screens/diary_preview_screen.dart`
- **역할**: 생성된 일기 미리보기
- **기능**:
  - AI가 생성한 일기 텍스트 표시
  - 포인트로 열람 확인
  - 저장/공유 기능

#### `lib/screens/diary_point_confirm_screen.dart`
- **역할**: 포인트 확인 화면
- **기능**:
  - 일기 열람 시 포인트 차감 확인
  - 현재 포인트 잔액 표시

#### `lib/screens/package_selection_screen.dart`
- **역할**: 확장팩 선택 화면
- **기능**:
  - 카테고리별 패키지 목록
  - 패키지 상세 정보 모달
  - 패키지 적용
- **데이터**:
  - `package_data.dart`: 패키지 정보

#### `lib/screens/package_detail_modal.dart`
- **역할**: 확장팩 상세 정보 모달
- **기능**:
  - 패키지 설명
  - 추천 연령
  - 예상 효과
  - 일정 예시

#### `lib/screens/calendar_screen.dart`
- **역할**: 캘린더 화면
- **기능**:
  - 월별 일정 표시
  - 이벤트 추가/수정/삭제
  - 루틴과 연동된 이벤트 표시

#### `lib/screens/settings_screen.dart`
- **역할**: 설정 화면
- **기능**:
  - 사용자 정보 수정
  - 파트너 연결
  - 로그아웃

---

### 🧩 모델 (Models)

#### `lib/models/user.dart`
- **역할**: 사용자 데이터 모델
- **필드**:
  - `id`: 사용자 UID
  - `nickname`: 닉네임
  - `role`: 역할 (엄마, 아빠, 조부모 등)
  - `email`: 이메일
- **메서드**:
  - `fromMap()`: Firestore 데이터 → User 객체
  - `toMap()`: User 객체 → Firestore 데이터

#### `lib/models/calendar_event.dart`
- **역할**: 캘린더 이벤트 모델
- **필드**:
  - `id`: 이벤트 ID
  - `title`: 제목
  - `content`: 내용
  - `location`: 장소
  - `parent`: 담당자
  - `icon`: 아이콘
  - `color`: 색상
  - `start`: 시작 시간
  - `end`: 종료 시간

#### `lib/models/suggestion.dart`
- **역할**: AI 추천 모델
- **필드**:
  - `assignedTo`: 담당자 UID
  - `start`: 시작 시간
  - `end`: 종료 시간
  - `slotLabel`: 시간대 레이블
  - `message`: 추천 메시지
  - `location`: 장소 (옵션)
  - `icon`: 아이콘 (옵션)

#### `lib/models/emotion_model.dart` ⚠️
- **역할**: 감정 모델 (사용 금지)
- **상태**: 제거 예정 / 사용하지 않음
- **주의**: 프로젝트에서 Emotion 기능은 완전히 제외됨

---

### 🔄 상태 관리 (Providers)

#### `lib/providers/user_provider.dart`
- **역할**: 사용자 상태 관리
- **상태**:
  - `_currentUser`: 현재 로그인한 사용자
- **메서드**:
  - `login(User)`: 로그인
  - `logout()`: 로그아웃
  - `updateUser(User)`: 사용자 정보 업데이트

#### `lib/providers/todo_provider.dart`
- **역할**: 할일 상태 관리
- **상태**:
  - `_todos`: 할일 목록 (Map<String, String> 리스트)
- **메서드**:
  - `addTodo()`: 할일 추가
  - `removeTodo()`: 할일 제거
  - `clearTodos()`: 전체 삭제
  - `refreshForUser()`: Firestore에서 새로고침

#### `lib/providers/calendar_provider.dart`
- **역할**: 캘린더 이벤트 상태 관리
- **상태**:
  - `_events`: 이벤트 목록
- **메서드**:
  - `addEvent()`: 이벤트 추가
  - `removeEvent()`: 이벤트 제거
  - `getEventsForDay()`: 특정 날짜의 이벤트 조회

#### `lib/providers/partner_provider.dart`
- **역할**: 파트너 상태 관리
- **기능**: 파트너 연결 상태 관리

#### `lib/providers/emotion_provider.dart` ⚠️
- **역할**: 감정 상태 관리 (사용 금지)
- **상태**: 제거 예정 / 사용하지 않음

---

### 💾 데이터 레포지토리 (Repos)

#### `lib/repos/todo_repo.dart`
- **역할**: 할일 데이터 CRUD
- **주요 메서드**:
  - `saveTodo()`: 단일 할일 저장
    - Firestore 경로: `users/{uid}/todos/{todoId}`
    - 옵션으로 이벤트도 함께 생성 가능
  - `saveTodosBatch()`: 여러 할일 일괄 저장
    - 반복 루틴 생성 시 사용
- **데이터 구조**:
  ```dart
  {
    'title': String,
    'done': bool,
    'assignedTo': String (UID),
    'assignedToName': String,
    'start': Timestamp,
    'end': Timestamp,
    'ownerUid': String,
    'createdAt': Timestamp,
    'updatedAt': Timestamp,
  }
  ```

#### `lib/repos/todo_ai_repo.dart`
- **역할**: AI 루틴 추천
- **주요 메서드**:
  - `recommendTodo()`: GPT를 통한 루틴 추천
    - 입력: 작업 텍스트, 내 일정, 파트너 일정, 감정 상태
    - 출력: `{assignedTo, time, reason}`
- **프롬프트 구조**:
  - 시스템 프롬프트: 시간대별 루틴 규칙
  - 사용자 프롬프트: 일정 + 감정 + 요청 작업
- **API**: Firebase Functions 프록시 (`/api/openai/chat`)

#### `lib/repos/user_repo.dart`
- **역할**: 사용자 데이터 조회
- **주요 메서드**:
  - `userDoc()`: 사용자 문서 조회
  - `todayEmotion()` ⚠️: 감정 조회 (사용 금지)

#### `lib/repos/event_repo.dart`
- **역할**: 캘린더 이벤트 데이터 관리

#### `lib/repos/config_repo.dart`
- **역할**: 앱 설정 데이터 관리

---

### 🔧 서비스 (Services)

#### `lib/services/auth_service.dart`
- **역할**: Firebase 인증 및 사용자 관리
- **주요 메서드**:
  - `signUp()`: 회원가입
    - Firebase Auth 계정 생성
    - Firestore에 사용자 문서 생성
    - 초대 코드 생성 (`codes/{code}`)
  - `login()`: 로그인
  - `linkSpouseByInviteCode()`: 파트너 연결
    - 초대 코드로 파트너 찾기
    - 양쪽 사용자 문서에 `spouseUid` 업데이트
  - `updateDday()`: 출산 예정일 업데이트
  - `updateEmotion()` ⚠️: 감정 업데이트 (사용 금지)
  - `updateFatigue()` ⚠️: 피로도 업데이트 (사용 금지)
  - `logout()`: 로그아웃
  - `authStateChanges`: 인증 상태 스트림

#### `lib/services/gpt_service.dart`
- **역할**: OpenAI GPT API 호출
- **주요 메서드**:
  - `getAnswerFromMessages()`: 메시지 리스트로 GPT 응답 받기
- **API 구조**:
  - 엔드포인트: `/api/openai/chat` (Firebase Functions 프록시)
  - 모델: `gpt-4o-mini`
  - 페이로드: `{model, messages: [{role, content}]}`

#### `lib/services/assignment_engine.dart`
- **역할**: 루틴 할당 엔진
- **기능**: 부모 간 루틴 자동 할당 로직

---

### 🎨 UI 위젯 (Widgets)

#### `lib/widgets/counselor_chat_page.dart`
- **역할**: 상담 채팅 위젯 (재사용 가능)
- **기능**: 채팅 UI 컴포넌트

#### `lib/widgets/calendar_day_item.dart`
- **역할**: 캘린더 날짜 아이템
- **기능**: 날짜, 요일 표시, 선택 상태

#### `lib/widgets/todo_completion_popup.dart`
- **역할**: 할일 완료 확인 팝업
- **기능**: 완료 확인 다이얼로그

#### `lib/widgets/todo_recommend_popup.dart`
- **역할**: AI 추천 팝업
- **기능**: 추천 결과 표시

#### `lib/widgets/todo_tile.dart`
- **역할**: 할일 리스트 아이템
- **기능**: 할일 카드 UI

#### `lib/widgets/schedule_card.dart`
- **역할**: 일정 카드
- **기능**: 일정 정보 표시

#### `lib/widgets/schedule_item.dart`
- **역할**: 일정 아이템
- **기능**: 일정 리스트 아이템

#### `lib/widgets/calendar_box.dart`
- **역할**: 캘린더 박스
- **기능**: 캘린더 위젯

#### `lib/widgets/mood_box.dart` ⚠️
- **역할**: 감정 입력 박스 (사용 금지)
- **상태**: 제거 예정

#### `lib/widgets/auth_gate.dart`
- **역할**: 인증 게이트
- **기능**: 로그인 상태에 따라 화면 분기

#### `lib/widgets/bottom_navi_bar.dart`
- **역할**: 하단 네비게이션 바
- **기능**: 화면 간 이동

---

### 🎨 테마 (Theme)

#### `lib/theme/palette.dart`
- **역할**: 색상 팔레트 정의
- **주요 색상**:
  - `mainRed`: 메인 레드 (#D26A5C)
  - `lightRed`: 연한 레드 (#FFF4F2)
  - `softRed`: 부드러운 레드 (#FDEDE6)
  - `background`: 배경색 (#FAF9F9)
  - `mealBox`: 식사 카드 색상
  - `washBox`: 목욕 카드 색상
  - `schoolBox`: 등원 카드 색상

#### `lib/theme/fonts.dart`
- **역할**: 폰트 설정
- **폰트**: BMJUA (한글 폰트)

---

### 🛠️ 유틸리티 (Utils)

#### `lib/utils/gpt_utils.dart`
- **역할**: GPT 관련 유틸리티 함수

#### `lib/utils/page_transitions.dart`
- **역할**: 페이지 전환 애니메이션
- **제공 클래스**:
  - `SlidePageRoute`: 슬라이드 전환
  - `FadePageRoute`: 페이드 전환

---

### 📦 데이터 (Data)

#### `lib/data/package_data.dart`
- **역할**: 확장팩 데이터 정의
- **구조**:
  - 카테고리별 패키지 목록
  - 각 패키지의 상세 정보:
    - 설명
    - 추천 연령
    - 일정 예시
    - 예상 효과
    - 아이콘

---

## 데이터 흐름

### 1. AI 루틴 생성 흐름
```
사용자 입력 (todo_ai_page)
    ↓
todo_ai_repo.recommendTodo()
    ↓
GPT API 호출 (gpt_service)
    ↓
추천 결과 반환
    ↓
사용자 확인/수정
    ↓
todo_repo.saveTodo()
    ↓
Firestore 저장
```

### 2. 루틴 체크 흐름
```
todo_page 화면 로드
    ↓
Firestore에서 todos 조회
    ↓
todo_provider 상태 업데이트
    ↓
UI에 루틴 목록 표시
    ↓
사용자가 완료 체크
    ↓
Firestore에 done=true 업데이트
    ↓
포인트 적립 (자동)
```

### 3. AI 상담 흐름
```
사용자 질문 입력 (counselor_chat_page)
    ↓
gpt_service.getAnswerFromMessages()
    ↓
GPT API 호출
    ↓
응답 받아서 UI에 표시
```

### 4. 일기 생성 흐름
```
활동 선택 (diary_activity_selection_screen)
    ↓
추가 메모 입력
    ↓
diary_generating_screen (로딩)
    ↓
GPT로 일기 생성
    ↓
diary_preview_screen (미리보기)
    ↓
포인트 차감 후 저장
```

---

## Firestore 구조

### 사용자 컬렉션
```
users/
  {uid}/
    - name: String
    - email: String
    - dday: Timestamp (출산 예정일)
    - spouseUid: String?
    - inviteCode: String
    - createdAt: Timestamp
    - updatedAt: Timestamp
    
    todos/              # 할일 서브컬렉션
      {todoId}/
        - title: String
        - done: bool
        - assignedTo: String (UID)
        - assignedToName: String
        - start: Timestamp
        - end: Timestamp
        - ownerUid: String
        - createdAt: Timestamp
        - updatedAt: Timestamp
    
    events/             # 이벤트 서브컬렉션
      {eventId}/
        - title: String
        - content: String
        - location: String
        - parent: String
        - start: Timestamp
        - end: Timestamp
        - icon: String
        - color: String
        - ownerUid: String
        - createdAt: Timestamp
        - updatedAt: Timestamp
```

### 초대 코드 컬렉션
```
codes/
  {code}/               # 대문자 코드
    - uid: String       # 코드 소유자 UID
```

---

## ⚠️ 주의사항

### 사용 금지 항목
1. **Emotion 관련 코드**
   - `emotion_model.dart`
   - `emotion_provider.dart`
   - `auth_service.dart`의 `updateEmotion()`, `updateFatigue()`
   - `user_repo.dart`의 `todayEmotion()`
   - `mood_box.dart` 위젯

2. **감정 분석/리포트 기능**
   - 모든 감정 관련 UI
   - 감정 리포트 화면

### 핵심 원칙
- **아이 중심**: 루틴은 아이의 발달 단계에 맞춤
- **인지 부하 감소**: 부모는 체크만 수행
- **포인트 기반**: 루틴 완료 → 포인트 적립 → 프리미엄 콘텐츠

---

## 📝 추가 개발 가이드

### 새로운 화면 추가 시
1. `lib/screens/`에 파일 생성
2. 필요시 Provider 추가
3. 필요시 Repo 추가
4. Firestore 구조 설계
5. 라우팅 추가 (`main.dart`)

### AI 기능 추가 시
1. `gpt_service.dart`에 메서드 추가
2. 프롬프트 설계
3. 응답 파싱 로직 구현
4. 에러 처리

### 새로운 모델 추가 시
1. `lib/models/`에 파일 생성
2. `fromMap()`, `toMap()` 메서드 구현
3. Firestore 문서 구조와 일치시키기

---

이 문서는 프로젝트의 현재 상태를 반영하며, 지속적으로 업데이트됩니다.

