# 🌿 브랜치 전략 가이드

## 브랜치 네이밍 규칙

### 기능 브랜치
```
feature/기능명-간단설명
```

예시:
- `feature/ai-routine-generation` - AI 루틴 생성
- `feature/todo-check-system` - 루틴 체크 시스템
- `feature/counselor-chat` - AI 상담 기능
- `feature/diary-generation` - 일기 생성
- `feature/point-system` - 포인트 시스템
- `feature/package-selection` - 확장팩 선택

### 버그 수정 브랜치
```
fix/버그명-간단설명
```

예시:
- `fix/todo-save-error` - 할일 저장 오류 수정
- `fix/calendar-display` - 캘린더 표시 오류 수정

### 리팩토링 브랜치
```
refactor/리팩토링-대상
```

예시:
- `refactor/todo-provider` - TodoProvider 리팩토링
- `refactor/firestore-structure` - Firestore 구조 개선

## 작업 흐름

### 1. 새 기능 시작하기

```bash
# main 브랜치에서 최신 코드 가져오기
git checkout main
git pull origin main

# 새 기능 브랜치 생성 및 이동
git checkout -b feature/기능명-간단설명

# 작업 시작...
```

### 2. 커밋 메시지 규칙

```
타입: 간단한 설명

상세 설명 (선택사항)
- 변경 사항 1
- 변경 사항 2
```

**타입 종류:**
- `feat`: 새로운 기능
- `fix`: 버그 수정
- `refactor`: 리팩토링
- `docs`: 문서 수정
- `style`: 코드 포맷팅
- `chore`: 빌드/설정 변경

**예시:**
```bash
git commit -m "feat: AI 루틴 추천 기능 구현

- todo_ai_repo에 GPT 연동 추가
- todo_ai_page UI 구현
- 추천 결과 표시 및 저장 기능"
```

### 3. 브랜치 푸시하기

```bash
# 첫 푸시 (브랜치 생성)
git push -u origin feature/기능명-간단설명

# 이후 업데이트
git push
```

### 4. Pull Request 생성

1. GitHub에서 브랜치 푸시 후 PR 생성
2. PR 제목: `[타입] 기능명: 간단한 설명`
3. PR 설명에 변경 사항 상세히 작성
4. 리뷰 요청

### 5. PR 머지 후 정리

```bash
# main으로 돌아가기
git checkout main
git pull origin main

# 로컬 브랜치 삭제 (선택사항)
git branch -d feature/기능명-간단설명
```

## 주요 기능별 브랜치 계획

### Phase 1: 핵심 기능
1. ✅ `feature/project-setup` - 프로젝트 초기 설정 (완료)
2. `feature/ai-routine-generation` - AI 루틴 생성
3. `feature/todo-check-system` - 루틴 체크 시스템
4. `feature/counselor-chat` - AI 상담 기능

### Phase 2: 프리미엄 기능
5. `feature/diary-generation` - 일기 생성
6. `feature/point-system` - 포인트 시스템
7. `feature/package-selection` - 확장팩 선택

### Phase 3: 부가 기능
8. `feature/calendar-integration` - 캘린더 연동
9. `feature/partner-connection` - 파트너 연결
10. `feature/user-settings` - 사용자 설정

## 주의사항

1. **main 브랜치는 항상 안정적이어야 함**
   - 직접 커밋하지 않기
   - PR을 통해서만 머지

2. **브랜치당 하나의 기능만**
   - 여러 기능을 한 브랜치에 넣지 않기
   - 작은 단위로 나누기

3. **정기적으로 main과 동기화**
   ```bash
   git checkout feature/내-브랜치
   git merge main  # 또는 git rebase main
   ```

4. **커밋은 작은 단위로**
   - 논리적으로 나눠서 커밋
   - 의미 있는 커밋 메시지 작성

