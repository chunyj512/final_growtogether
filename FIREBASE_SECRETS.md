# Firebase Secrets 설정 가이드

## OpenAI API 키를 Firebase Secret으로 설정하기

### 방법 1: 대화형으로 설정 (권장)

터미널에서 다음 명령어를 실행하세요:

```bash
firebase functions:secrets:set OPENAI_API_KEY
```

명령어 실행 후:
1. API 키를 입력하라는 프롬프트가 나타납니다
2. OpenAI API 키를 입력하세요 (입력 중에는 화면에 표시되지 않습니다)
3. Enter를 누르면 Secret이 생성됩니다

### 방법 2: 직접 값 입력

```bash
echo 'YOUR_OPENAI_API_KEY_HERE' | firebase functions:secrets:set OPENAI_API_KEY
```

### 방법 3: 파일에서 읽기

```bash
cat ~/.openai_api_key | firebase functions:secrets:set OPENAI_API_KEY
```

## Secret 확인

생성된 Secret을 확인하려면:

```bash
firebase functions:secrets:access OPENAI_API_KEY
```

## Secret 목록 확인

```bash
firebase functions:secrets:list
```

## 배포

Secret을 생성한 후 Functions를 배포하면 자동으로 Secret이 연결됩니다:

```bash
firebase deploy --only functions
```

## 주의사항

- Secret은 프로젝트별로 관리됩니다
- Secret을 삭제하려면: `firebase functions:secrets:destroy OPENAI_API_KEY`
- Secret을 업데이트하려면: `firebase functions:secrets:set OPENAI_API_KEY` (다시 실행)

