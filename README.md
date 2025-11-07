# 🍼 GrowTogether (결선 버전 / 2025.11 기준)

## 📌 개요

**GrowTogether**는 맞벌이 초보 부모를 위한 **AI 기반 공동육아 자동화 앱**입니다.

아이의 하루 루틴을 자동으로 제안하고, 부모는 계획 대신 **체크만 하며 함께 키우는 경험**을 제공합니다.

---

## 🎯 핵심 목표

1. **아이 중심 루틴 설계**
   → AI가 발달 단계·생활 패턴에 맞는 일정을 자동 제안

2. **인지 부하 감소**
   → 부모는 '오늘 뭘 해야 하나'를 고민하지 않고 체크만 수행

3. **보상 구조 제공**
   → 루틴 수행 → 포인트 적립 → 프리미엄 콘텐츠 교환

---

## 🧩 주요 기능 구조

| 기능                    | 설명                                                     | 관련 화면                                                       |
| --------------------- | ------------------------------------------------------ | ----------------------------------------------------------- |
| 🕓 **AI 루틴 추천 & 체크**  | 아이의 나이, 발달 단계, 생활 패턴 기반으로 하루 일정을 자동 추천하고, 부모가 수행 시 체크  | `todo_ai_page.dart`, `todo_page.dart`                       |
| 💬 **AI 상담 (육아 Q&A)** | 부모가 궁금한 점을 실시간으로 질문하면, 육아 논문·전문가 지침 기반 GPT가 응답         | `counselor_selection_page.dart`, `counselor_chat_page.dart` |
| 📘 **AI 육아일기 (프리미엄)** | 하루 체크 기록을 AI가 따뜻한 서술형 일기로 변환 (포인트로 열람 가능)              | `diary_generating_screen.dart`, `diary_preview_screen.dart` |
| 🪙 **포인트 시스템**        | 루틴 완료 시 포인트 적립 → 프리미엄 일기나 확장팩 교환                       | `diary_point_confirm_screen.dart`                           |
| 🧩 **확장팩 시스템**        | 아이의 연령·상황에 따라 선택 가능한 맞춤 패키지 제공 (예: 몬테소리, 수면관리, 편식해결 등) | `package_selection_screen.dart`, `package_detail_modal.dart` |
| 📅 **캘린더**              | 일정 관리 및 루틴 기록 확인                                                | `calendar_screen.dart`                                       |

---

## 🧠 기술 스택

* **Frontend**: Flutter (Dart 3.9+)
* **Backend**: Firebase (Auth, Firestore, Storage)
* **AI 연동**: OpenAI GPT API (Firebase Functions 또는 dart_openai)
* **상태관리**: Provider
* **UI**: Material 3 + Custom Theme (`lib/theme/`)
* **배포**: Firebase Hosting (Web)

---

## 🧰 폴더 구조

```
lib/
├── main.dart                    # 앱 진입점
├── screens/                     # 화면
│   ├── home_page.dart          # 홈 화면
│   ├── todo_ai_page.dart       # AI 루틴 생성
│   ├── todo_page.dart          # 루틴 체크
│   ├── counselor_selection_page.dart  # 상담사 선택
│   ├── counselor_chat_page.dart       # AI 상담 채팅
│   ├── diary_generating_screen.dart   # 일기 생성 중
│   ├── diary_preview_screen.dart      # 일기 미리보기
│   ├── diary_point_confirm_screen.dart # 포인트 확인
│   ├── package_selection_screen.dart  # 확장팩 선택
│   ├── package_detail_modal.dart      # 확장팩 상세
│   ├── calendar_screen.dart           # 캘린더
│   └── ...
├── services/                    # 비즈니스 로직
│   ├── auth_service.dart       # 인증
│   ├── gpt_service.dart        # GPT API 연동
│   └── assignment_engine.dart # 할당 엔진
├── models/                      # 데이터 모델
│   ├── user.dart               # 사용자 모델
│   ├── calendar_event.dart     # 캘린더 이벤트
│   └── suggestion.dart         # 제안 모델
├── providers/                   # 상태 관리
│   ├── user_provider.dart      # 사용자 상태
│   ├── todo_provider.dart      # 할일 상태
│   ├── calendar_provider.dart  # 캘린더 상태
│   └── partner_provider.dart   # 파트너 상태
├── repos/                       # 데이터 레포지토리
│   ├── user_repo.dart          # 사용자 데이터
│   ├── todo_repo.dart          # 할일 데이터
│   ├── todo_ai_repo.dart       # AI 할일 데이터
│   ├── event_repo.dart         # 이벤트 데이터
│   └── config_repo.dart        # 설정 데이터
├── widgets/                     # 재사용 위젯
│   └── counselor_chat_page.dart # 상담 채팅 위젯
├── theme/                       # 테마
│   ├── palette.dart            # 색상 팔레트
│   └── fonts.dart              # 폰트 설정
└── utils/                       # 유틸리티
    ├── gpt_utils.dart          # GPT 유틸
    └── page_transitions.dart   # 페이지 전환
```

---

## 🔄 변경 요약 (과거 → 결선 버전)

| 항목     | 과거 버전          | 결선 버전              |
| ------ | -------------- | ------------------ |
| 핵심 가치  | 감정 케어, 감정 리포트  | 인지 부하 감소 + 루틴 자동화  |
| 중심 데이터 | EmotionModel   | RoutineModel (Todo) |
| AI 역할  | 감정 분석, 상담      | 루틴 생성, 상담, 일기 생성   |
| 주요 화면  | 감정 리포트 / 감정 분석 | 루틴 / 상담 / 일기 / 포인트 |
| 보상 구조  | 없음             | 포인트 적립 + 확장팩 교환    |

---

## 📋 Cursor에게 알려야 할 핵심 포인트

1. **Emotion 및 Report 기능은 완전히 제외됨.**
   → 관련 모델, provider, 화면 사용 금지.
   → `emotion_model.dart`, `emotion_provider.dart` 제거됨
   → `auth_service.dart`의 `updateEmotion`, `updateFatigue` 메서드 사용 금지
   → `user_repo.dart`의 `todayEmotion` 메서드 사용 금지

2. **핵심 모델은 `RoutineModel`(Todo)과 `DiaryModel`.**
   → `models/` 폴더에서 `emotion_model.dart`는 제거됨

3. **GPT는 세 가지 역할만 수행:**
   * AI 루틴 생성 (`todo_ai_repo.dart`)
   * 육아 Q&A 상담 (`counselor_chat_page.dart`)
   * 일기 요약 및 변환 (`diary_generating_screen.dart`)

4. **Firestore 구조는 `users/{uid}/routines` 또는 `users/{uid}/todos` 중심.**

5. **루틴 수행 → 포인트 적립 → 일기 열람/확장팩 교환.**

---

## 🧩 Cursor 프롬프트용 버전 (짧게)

> GrowTogether는 Flutter + Firebase로 개발된 공동육아 자동화 앱입니다.
> 감정 분석·리포트 기능은 모두 제거되었으며,
> AI가 아이의 하루 루틴을 추천하고 부모는 체크만 수행하는 구조입니다.
> 핵심 기능은 루틴 생성, 육아 Q&A 상담, 포인트 기반 프리미엄 일기입니다.
> Emotion 관련 코드는 사용하지 마세요.

---

## 🚀 시작하기

### 필수 요구사항
- Flutter SDK 3.9+
- Firebase 프로젝트 설정
- OpenAI API 키

### 설치
```bash
flutter pub get
```

### 실행
```bash
flutter run
```

---

## 📝 라이선스

이 프로젝트는 비공개 프로젝트입니다.
