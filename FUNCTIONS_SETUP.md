# Firebase Functions 설정 가이드

## 환경 변수 설정

Firebase Functions에 OpenAI API 키를 설정해야 합니다:

### 방법 1: Firebase CLI 사용
```bash
firebase functions:secrets:set OPENAI_API_KEY
```
(프롬프트가 나타나면 API 키 입력)

### 방법 2: Firebase Console 사용
1. Firebase Console → Functions → 환경 변수
2. `OPENAI_API_KEY` 추가

## 배포

```bash
# Functions만 배포
firebase deploy --only functions

# 전체 배포 (Functions + Firestore Rules)
firebase deploy
```

## 로컬 테스트

```bash
cd functions
npm run serve
```

## Functions URL

배포 후 Functions URL:
- `https://asia-northeast3-growtogether-32133.cloudfunctions.net/openaiChat`

## 프론트엔드 연동

프론트엔드는 `/api/openai/chat` 경로를 사용합니다.
Firebase Hosting의 rewrite 규칙이 이를 Functions로 라우팅합니다.

## 다음 단계

1. OpenAI API 키를 Firebase Functions 환경 변수로 설정
2. `firebase deploy --only functions` 실행
3. Firestore Rules 배포: `firebase deploy --only firestore:rules`
