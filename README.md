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

## 🚀 최신 업데이트 (2025.11)

### ✨ Routine V2 시스템 완전 구현

**Template → Tag Pool 구조**
- 템플릿은 시간대와 태그만 제공 (`timeBlocks` + `fallbackActivities`)
- 확장팩(Package)이 실제 활동을 정의하여 우선 적용
- 확장팩이 없는 시간대는 템플릿의 fallback 활동으로 자동 채움

**주요 개선사항**
- ✅ 시간순 정렬 로직 개선 (정확한 시간 계산)
- ✅ 활동 중복 방지 (하루에 같은 활동 2번 방지)
- ✅ 36개월 초과 아이에 대한 fallback 처리
- ✅ 전체 화면 로딩 다이얼로그 추가
- ✅ 일정 완료 UI/UX 개선 (안내 문구 + 색상 채움 방식)

**일정 완료 UX 개선**
- 일정 클릭 시 "왜 이 일정이 추가되었나요?" 안내 문구 표시
- tip 정보를 팝업에 표시하여 일정의 목적을 명확히 전달
- 완료 시 취소선 대신 색상 채움 방식으로 변경 (연한 빨간색 배경 + 테두리)

---

## 🧠 기술 스택

* **Frontend**: Flutter (Dart 3.9+)
* **Backend**: Firebase (Auth, Firestore, Storage)
* **AI 연동**: OpenAI GPT API (Firebase Functions)
* **상태관리**: Provider
* **UI**: Material 3 + Custom Theme (`lib/theme/`)
* **배포**: Firebase Hosting (Web), Firebase Functions (Cloud Functions)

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
│   └── gpt_service.dart        # GPT API 연동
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
│   ├── routine_repo.dart       # 루틴 데이터 (V2)
│   ├── event_repo.dart         # 이벤트 데이터
│   └── config_repo.dart        # 설정 데이터
├── widgets/                     # 재사용 위젯
│   ├── todo_completion_popup.dart  # 일정 완료 팝업
│   └── counselor_chat_page.dart # 상담 채팅 위젯
├── theme/                       # 테마
│   ├── palette.dart            # 색상 팔레트
│   └── fonts.dart              # 폰트 설정
└── utils/                       # 유틸리티
    ├── gpt_utils.dart          # GPT 유틸
    └── page_transitions.dart   # 페이지 전환

functions/
├── src/
│   ├── recommendRoutineV2.ts   # 루틴 추천 Cloud Function (V2)
│   ├── lib/
│   │   ├── overrides.ts        # 패키지 오버라이드 로직
│   │   ├── time.ts             # 시간 유틸리티
│   │   └── validators.ts       # 템플릿 검증
│   └── types.ts                # TypeScript 타입 정의
├── seed/
│   └── seedTemplatesV2TagPool.js  # 템플릿 시드 스크립트
└── packages/                   # 확장팩 데이터
    ├── montessori.js
    ├── attachment.js
    └── ...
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
| 루틴 시스템 | V1 (기본 템플릿) | V2 (Template → Tag Pool) |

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
   * AI 루틴 생성 (`todo_ai_repo.dart` → `recommendRoutineV2` Cloud Function)
   * 육아 Q&A 상담 (`counselor_chat_page.dart`)
   * 일기 요약 및 변환 (`diary_generating_screen.dart`)

4. **Firestore 구조:**
   * `routine_recommendations/{date}_{childId}` - 루틴 추천 데이터
   * `routine_templates_v2/{templateId}` - 템플릿 데이터 (Tag Pool 구조)
   * `packages/{packageId}` - 확장팩 데이터
   * `users/{uid}/routines` 또는 `users/{uid}/todos` - 사용자 루틴

5. **루틴 수행 → 포인트 적립 → 일기 열람/확장팩 교환.**

6. **Routine V2 시스템:**
   * 템플릿은 시간대와 태그만 제공
   * 확장팩이 실제 활동을 정의하여 우선 적용
   * 확장팩이 없는 시간대는 템플릿의 fallback 활동으로 자동 채움
   * 같은 활동이 하루에 두 번 나오지 않도록 중복 방지

---

## 🧩 Cursor 프롬프트용 버전 (짧게)

> GrowTogether는 Flutter + Firebase로 개발된 공동육아 자동화 앱입니다.
> 감정 분석·리포트 기능은 모두 제거되었으며,
> AI가 아이의 하루 루틴을 추천하고 부모는 체크만 수행하는 구조입니다.
> 핵심 기능은 루틴 생성, 육아 Q&A 상담, 포인트 기반 프리미엄 일기입니다.
> Routine V2 시스템은 Template → Tag Pool 구조로, 확장팩이 실제 활동을 정의합니다.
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
cd functions && npm install
```

### 실행
```bash
# Flutter 앱 실행
flutter run

# Cloud Functions 배포
cd functions
npm run build
firebase deploy --only functions:recommendRoutineV2
```

---

## 📝 라이선스

이 프로젝트는 비공개 프로젝트입니다.
