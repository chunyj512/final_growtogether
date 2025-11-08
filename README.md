# 🌿 GrowTogether

> 맞벌이 초보 부모를 위한 AI 기반 공동육아 자동화 앱

[![Flutter](https://img.shields.io/badge/Flutter-3.9+-02569B?logo=flutter)](https://flutter.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-Enabled-FFCA28?logo=firebase)](https://firebase.google.com/)
[![Dart](https://img.shields.io/badge/Dart-3.9+-0175C2?logo=dart)](https://dart.dev/)

---

## 📖 목차

- [프로젝트 소개](#-프로젝트-소개)
- [주요 기능](#-주요-기능)
- [기술 스택](#-기술-스택)
- [시작하기](#-시작하기)
- [프로젝트 구조](#-프로젝트-구조)
- [개발 가이드](#-개발-가이드)
- [배포](#-배포)
- [기여하기](#-기여하기)

---

## 🎯 프로젝트 소개

**GrowTogether**는 맞벌이 초보 부모를 위한 **AI 기반 공동육아 자동화 앱**입니다.

### 핵심 가치

- **인지 부하 감소**: 부모는 "오늘 뭘 해야 하나"를 고민하지 않고, AI가 제안한 루틴을 체크만 하면 됩니다
- **아이 중심 설계**: AI가 아이의 발달 단계, 생활 패턴에 맞는 일정을 자동으로 제안합니다
- **따뜻한 AI**: 감정적으로 부드럽고 안정적인 UX로 부모의 피로를 최소화합니다
- **보상 구조**: 루틴 수행 시 포인트를 적립하고, 프리미엄 콘텐츠(일기, 확장팩)로 교환할 수 있습니다

### 서비스 키워드

- 🧘 **휴식**: 부모의 인지 부하 감소
- 💚 **감정 완화**: 따뜻하고 부드러운 UX
- 🤖 **따뜻한 AI**: 감정적으로 안정적인 AI 상호작용

---

## ✨ 주요 기능

### 1. 🤖 AI 루틴 추천 & 체크

아이의 나이, 발달 단계, 생활 패턴을 기반으로 하루 일정을 자동 추천합니다.

- **Routine V2 시스템**: Template → Tag Pool 구조
- 시간대별 활동 자동 배치
- 확장팩(Package) 기반 맞춤 활동 제공
- 활동 중복 방지 (하루에 같은 활동 2번 방지)
- 완료 시 포인트 자동 적립

**관련 화면**: `lib/screens/todo/todo_ai_page.dart`, `lib/screens/todo/todo_page.dart`

### 2. 💬 AI 육아 상담 (Q&A)

부모가 궁금한 점을 실시간으로 질문하면, 육아 논문 및 전문가 지침 기반 GPT가 응답합니다.

- 3가지 상담사 캐릭터 선택 가능
- 실시간 채팅 인터페이스
- 육아 전문 지식 기반 답변

**관련 화면**: `lib/screens/counselor/counselor_selection_page.dart`, `lib/widgets/counselor_chat_page.dart`

### 3. 📘 AI 육아일기 (프리미엄)

하루 체크 기록을 AI가 따뜻한 서술형 일기로 변환합니다.

- 포인트로 열람 가능 (30포인트)
- 활동 기록 자동 요약
- 추가 메모 및 태그 기능
- 감정적으로 따뜻한 문체로 작성

**관련 화면**: `lib/screens/diary/diary_generating_screen.dart`, `lib/screens/diary/diary_preview_screen.dart`

### 4. 🪙 포인트 시스템

루틴 완료 시 포인트를 적립하고, 프리미엄 콘텐츠로 교환할 수 있습니다.

- 루틴 완료 시 자동 적립
- 프리미엄 일기 열람 (30포인트)
- 확장팩 교환

**관련 화면**: `lib/providers/points_provider.dart`, `lib/screens/diary/diary_point_confirm_screen.dart`

### 5. 🧩 확장팩 시스템

아이의 연령·상황에 따라 선택 가능한 맞춤 패키지를 제공합니다.

- 몬테소리 교육법
- 애착 형성
- 수면 관리
- 편식 해결
- 발달 지연 대응
- 할머니/할아버지 돌봄
- 자율성 발달
- 등

**관련 화면**: `lib/screens/package/package_selection_screen.dart`, `lib/screens/package/package_detail_modal.dart`

### 6. 📅 캘린더

일정 관리 및 루틴 기록을 확인할 수 있습니다.

- 월별 루틴 기록 확인
- 일기 작성 내역 확인
- 일정 추가 기능

**관련 화면**: `lib/screens/calendar/calendar_screen.dart`

---

## 🛠 기술 스택

### Frontend
- **Flutter** 3.9+ (Dart 3.9+)
- **Material 3** + Custom Theme
- **Provider** (상태 관리)
- **Table Calendar** (캘린더 위젯)

### Backend
- **Firebase Authentication** (사용자 인증)
- **Cloud Firestore** (데이터베이스)
- **Firebase Storage** (파일 저장)
- **Firebase Functions** (서버리스 함수)
- **Firebase Hosting** (웹 호스팅)

### AI
- **OpenAI GPT API** (루틴 생성, 상담, 일기 생성)
- Firebase Functions를 통한 안전한 API 호출

### 개발 도구
- **Flutter Localizations** (다국어 지원)
- **Intl** (날짜/시간 포맷팅)
- **Flutter Dotenv** (환경 변수 관리)

---

## 🚀 시작하기

### 필수 요구사항

- Flutter SDK 3.9 이상
- Dart SDK 3.9 이상
- Node.js 22 이상 (Firebase Functions용)
- Firebase 프로젝트 설정 완료
- OpenAI API 키

### 설치

1. **저장소 클론**
```bash
git clone https://github.com/chunyj512/growtogether_ver2.git
cd growtogether_ver2
```

2. **Flutter 의존성 설치**
```bash
flutter pub get
```

3. **Firebase Functions 의존성 설치**
```bash
cd functions
npm install
cd ..
```

4. **환경 변수 설정**

네이티브 개발용 `.env` 파일 생성 (웹에서는 Firebase Functions의 환경 변수 사용):
```bash
# .env (네이티브 개발용, 웹에서는 사용하지 않음)
OPENAI_API_KEY=your_openai_api_key_here
```

5. **Firebase 설정**

- `firebase_options.dart` 파일이 자동 생성되어 있어야 합니다
- Firebase 프로젝트 설정이 완료되어 있어야 합니다

### 실행

#### 개발 모드

```bash
# Flutter 앱 실행 (웹)
flutter run -d chrome

# Flutter 앱 실행 (iOS)
flutter run -d ios

# Flutter 앱 실행 (Android)
flutter run -d android
```

#### Firebase Functions 로컬 테스트

```bash
cd functions
npm run build
firebase emulators:start --only functions
```

---

## 📁 프로젝트 구조

```
growtogether/
├── lib/
│   ├── main.dart                    # 앱 진입점
│   ├── firebase_options.dart        # Firebase 설정
│   │
│   ├── screens/                     # 화면
│   │   ├── auth/                   # 인증 화면
│   │   │   ├── start_screen.dart
│   │   │   ├── login_screen.dart
│   │   │   ├── signup_screen.dart
│   │   │   └── child_info_setup_screen.dart
│   │   ├── home/                   # 홈 화면
│   │   │   └── home_page.dart
│   │   ├── todo/                   # 루틴 관련
│   │   │   ├── todo_page.dart      # 루틴 체크
│   │   │   ├── todo_ai_page.dart   # AI 루틴 생성
│   │   │   ├── task_detail_page.dart
│   │   │   └── activity_detail_modal.dart
│   │   ├── counselor/              # AI 상담
│   │   │   ├── counselor_selection_page.dart
│   │   │   └── counselor_chat_page.dart
│   │   ├── diary/                  # 일기
│   │   │   ├── diary_point_confirm_screen.dart
│   │   │   ├── diary_activity_selection_screen.dart
│   │   │   ├── diary_additional_input_screen.dart
│   │   │   ├── diary_generating_screen.dart
│   │   │   ├── diary_preview_screen.dart
│   │   │   └── diary_detail_screen.dart
│   │   ├── package/                # 확장팩
│   │   │   ├── package_selection_screen.dart
│   │   │   └── package_detail_modal.dart
│   │   ├── calendar/               # 캘린더
│   │   │   ├── calendar_screen.dart
│   │   │   └── add_schedule_bottom_screen.dart
│   │   ├── partner/                # 파트너 연결
│   │   │   ├── connect_partner_screen.dart
│   │   │   └── connect_complete_screen.dart
│   │   └── settings/               # 설정
│   │       └── settings_screen.dart
│   │
│   ├── providers/                   # 상태 관리 (Provider)
│   │   ├── user_provider.dart      # 사용자 상태
│   │   ├── todo_provider.dart      # 루틴 상태
│   │   ├── calendar_provider.dart  # 캘린더 상태
│   │   ├── partner_provider.dart   # 파트너 상태
│   │   └── points_provider.dart    # 포인트 상태
│   │
│   ├── repos/                       # 데이터 레포지토리
│   │   ├── user_repo.dart          # 사용자 데이터
│   │   ├── todo_repo.dart          # 루틴 데이터
│   │   ├── todo_ai_repo.dart       # AI 루틴 데이터
│   │   ├── routine_repo.dart       # 루틴 데이터 (V2)
│   │   ├── diary_repo.dart         # 일기 데이터
│   │   ├── event_repo.dart         # 이벤트 데이터
│   │   └── config_repo.dart       # 설정 데이터
│   │
│   ├── services/                    # 비즈니스 로직
│   │   ├── auth_service.dart       # 인증 서비스
│   │   ├── gpt_service.dart        # GPT API 연동
│   │   └── ai/                     # AI 클라이언트
│   │       ├── ai_client.dart
│   │       ├── ai_client_web.dart
│   │       └── ai_client_io.dart
│   │
│   ├── models/                      # 데이터 모델
│   │   ├── user.dart               # 사용자 모델
│   │   ├── calendar_event.dart     # 캘린더 이벤트
│   │   └── suggestion.dart         # 제안 모델
│   │
│   ├── widgets/                     # 재사용 위젯
│   │   ├── auth_gate.dart          # 인증 게이트
│   │   ├── calendar_day_item.dart  # 날짜 선택 아이템
│   │   ├── todo_completion_popup.dart
│   │   ├── todo_tile.dart
│   │   ├── points_earned_animation.dart
│   │   └── counselor_chat_page.dart
│   │
│   ├── theme/                       # 테마
│   │   ├── palette.dart            # 색상 팔레트
│   │   └── fonts.dart              # 폰트 설정
│   │
│   └── utils/                       # 유틸리티
│       ├── page_transitions.dart   # 페이지 전환 효과
│       └── gpt_utils.dart          # GPT 유틸리티
│
├── functions/                       # Firebase Functions
│   ├── src/
│   │   ├── index.ts                # Functions 진입점
│   │   ├── recommendRoutineV2.ts   # 루틴 추천 (V2)
│   │   ├── openai.ts               # OpenAI 연동
│   │   ├── types.ts                # TypeScript 타입
│   │   └── lib/                    # 라이브러리
│   │       ├── overrides.ts        # 패키지 오버라이드
│   │       ├── time.ts             # 시간 유틸리티
│   │       └── validators.ts       # 템플릿 검증
│   ├── packages/                   # 확장팩 데이터
│   │   ├── montessori.js
│   │   ├── attachment.js
│   │   ├── development_delay.js
│   │   ├── grandparents.js
│   │   ├── picky_eating.js
│   │   ├── separation_anxiety.js
│   │   └── working_mom_dad.js
│   └── seed/                       # 시드 데이터
│       └── seedTemplatesV2TagPool.js
│
├── api/                            # Express API (선택적)
│   ├── handlers/
│   ├── services/
│   └── config/
│
├── assets/                         # 리소스
│   ├── fonts/                      # 폰트 파일
│   └── images/                     # 이미지 파일
│
├── firebase.json                   # Firebase 설정
├── firestore.rules                 # Firestore 보안 규칙
├── firestore.indexes.json          # Firestore 인덱스
├── storage.rules                   # Storage 보안 규칙
└── pubspec.yaml                    # Flutter 의존성
```

---

## 💻 개발 가이드

### 코딩 규칙

#### 🚫 금지 사항

- **Emotion 관련 코드 사용 금지**
  - `emotion_model.dart`, `emotion_provider.dart` 사용 금지
  - `auth_service.dart`의 `updateEmotion()`, `updateFatigue()` 메서드 사용 금지
  - `user_repo.dart`의 `todayEmotion()` 메서드 사용 금지
  - 감정 분석, 감정 리포트 관련 기능 구현 금지

#### ✅ 핵심 기능

1. **AI 루틴 생성**: `todo_ai_page.dart`, `todo_ai_repo.dart`
2. **루틴 체크**: `todo_page.dart`, `todo_provider.dart`
3. **AI 상담**: `counselor_chat_page.dart`, `gpt_service.dart`
4. **일기 생성**: `diary_generating_screen.dart`, `diary_preview_screen.dart`
5. **포인트 시스템**: 루틴 완료 시 포인트 적립
6. **확장팩**: `package_selection_screen.dart`, `package_detail_modal.dart`

### 상태 관리

**Provider 패턴** 사용:
- `UserProvider`: 사용자 정보 및 인증 상태
- `TodoProvider`: 루틴 및 할일 상태
- `CalendarProvider`: 캘린더 이벤트 상태
- `PartnerProvider`: 파트너 연결 상태
- `PointsProvider`: 포인트 적립 및 사용

### 페이지 전환

**부드러운 페이드 전환** 적용:
- 스와이프 제스처 완전히 비활성화
- 모든 페이지 이동 시 페이드 전환만 사용
- `AppNavigator` 유틸리티 클래스 사용

```dart
// 기본 페이드 전환
AppNavigator.to(context, NextPage());

// 스케일 전환 (새로운 정보 등장)
AppNavigator.toWithScale(context, DetailPage());

// 하단에서 올라오는 전환 (모달 느낌)
AppNavigator.toWithBottomSlide(context, ModalPage());
```

### Firestore 구조

```
users/
  {uid}/
    routines/          # 사용자 루틴
    todos/             # 할일 목록
    points/            # 포인트 내역
    packages/          # 선택한 확장팩

routine_recommendations/
  {date}_{childId}/    # 루틴 추천 데이터

routine_templates_v2/
  {templateId}/        # 템플릿 데이터 (Tag Pool 구조)

packages/
  {packageId}/         # 확장팩 데이터

diaries/
  {childId}/
    {date}/            # 일기 데이터
```

### GPT 사용

GPT는 **3가지 용도로만** 사용:
1. **루틴 생성**: `recommendRoutineV2` Cloud Function
2. **상담**: `counselor_chat_page.dart`에서 실시간 Q&A
3. **일기 생성**: `diary_generating_screen.dart`에서 일기 변환

### Routine V2 시스템

**Template → Tag Pool 구조**:
- 템플릿은 시간대(`timeBlocks`)와 태그(`fallbackActivities`)만 제공
- 확장팩(Package)이 실제 활동을 정의하여 우선 적용
- 확장팩이 없는 시간대는 템플릿의 fallback 활동으로 자동 채움
- 같은 활동이 하루에 두 번 나오지 않도록 중복 방지

---

## 🚀 배포

### Firebase Functions 배포

```bash
cd functions
npm run build
firebase deploy --only functions:recommendRoutineV2
```

### Firebase Hosting 배포 (웹)

```bash
# Flutter 웹 빌드
flutter build web

# Firebase Hosting 배포
firebase deploy --only hosting
```

### 환경 변수 설정

Firebase Functions의 환경 변수 설정:
```bash
firebase functions:config:set openai.api_key="your_openai_api_key"
```

---

## 📝 주요 변경 이력

### 2025.11 - Routine V2 시스템 완전 구현

- ✅ Template → Tag Pool 구조 적용
- ✅ 시간순 정렬 로직 개선
- ✅ 활동 중복 방지
- ✅ 36개월 초과 아이에 대한 fallback 처리
- ✅ 일정 완료 UI/UX 개선

### 2025.11 - UX 개선

- ✅ 스와이프 제스처 완전히 비활성화
- ✅ 부드러운 페이드 전환 적용
- ✅ 네비게이션 바 전환 효과 개선
- ✅ 웹 환경 에러 핸들러 수정

---

## 🤝 기여하기

이 프로젝트는 비공개 프로젝트입니다. 기여는 프로젝트 관리자의 승인 하에 진행됩니다.

### 개발 시 주의사항

1. **Emotion 관련 기능은 절대 구현하지 마세요**
2. **Provider 패턴을 일관되게 사용하세요**
3. **페이지 전환은 `AppNavigator`를 사용하세요**
4. **Firestore 보안 규칙을 준수하세요**

---

## 📄 라이선스

이 프로젝트는 비공개 프로젝트입니다.

---

## 📞 문의

프로젝트 관련 문의사항이 있으시면 이슈를 등록해주세요.

---

**Made with ❤️ for busy parents**
