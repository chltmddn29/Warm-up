# 워밍업 API (FastAPI)

## 로컬 실행

```bash
cd server
uv venv .venv && uv pip install -p .venv -r requirements-dev.txt
.venv/bin/uvicorn main:app --reload --port 8000
```

- 문서: http://localhost:8000/docs
- 안드로이드 실기기 연결: `adb reverse tcp:8000 tcp:8000`

## 테스트

```bash
.venv/bin/python -m pytest -q
```

## 동작 데이터

- 원본: `server/data/exercises.json`
- 앱 내장 복사본: `assets/data/exercises.json` (서버 실패 시 사용)
- 원본을 고치면 복사본도 갱신: `cp server/data/exercises.json assets/data/exercises.json`
  (두 파일이 다르면 테스트가 실패합니다)

## 배포 (Render)

저장소 루트의 `render.yaml`(Blueprint)에 설정이 있다.

1. Render 대시보드 → **New → Blueprint** → 이 GitHub 저장소 선택 → Apply
   - `DATABASE_URL`을 물으면 아래 Neon 연결 주소를 넣는다.
2. 빌드가 끝나면 `https://warmup-api-xxxx.onrender.com/health`가 `{"status":"ok"}`인지 확인
3. 앱 release 빌드에 주소를 넣는다:
   ```bash
   flutter build apk --release --dart-define=API_BASE_URL=https://<배포 주소>
   ```

설정 요약: Root Directory `server`, Python 3.13.5, `pip install -r requirements.txt`,
`uvicorn main:app --host 0.0.0.0 --port $PORT`, 헬스체크 `/health`.
`server/` 밖(앱 코드)만 바뀐 커밋은 다시 배포하지 않는다.

무료 플랜 주의점:
- **15분 동안 요청이 없으면 잠든다.** 깨어나는 데 1분 가까이 걸리고, 그동안 앱은 3초 만에 포기하고
  내장 루틴으로 진행한다. 시연 5분 전에 브라우저로 `/health`를 열어 깨워 둔다.
- **디스크가 재시작·잠들 때마다 초기화된다.** 그래서 기록은 서버 디스크(SQLite)가 아니라
  Neon 무료 Postgres에 저장한다. `DATABASE_URL`이 비어 있으면 SQLite로 저장돼 기록이 사라진다.

### 기록 DB (Neon)

Neon 프로젝트 `Warm-up`의 `production` 브랜치를 쓴다. 저장소 루트는 `neon init`으로 연결돼 있고
(`neon.ts`, `.neon`), `npx neon@latest env pull`을 하면 연결 주소가 `.env.local`(git 제외)에 받아진다.

1. Render 대시보드 → warmup-api → **Environment**에 두 값을 넣고 저장 (다시 배포된다)
   - `DATABASE_URL`: 풀링 주소 (호스트에 `-pooler`). 요청 처리용
   - `DATABASE_URL_UNPOOLED`: 직접 연결 주소. 서버 시작 때 테이블 만들기용
   값은 `.env.local`이나 Neon 대시보드 **Connect**에서 복사한다.
2. 로컬 서버를 Neon에 붙여 확인하려면: `set -a && . ../.env.local && set +a` 뒤에 uvicorn 실행
   (평소 로컬 개발은 이 값 없이 SQLite를 쓴다)
3. 확인: 앱으로 워밍업을 한 번 마친 뒤 Render에서 **Manual Deploy → Restart service** 를 해도
   지난 기록이 남아 있으면 된다.

테이블은 서버가 시작할 때 없으면 만든다. 연결 주소는 비밀번호가 들어 있으니 저장소·채팅에 남기지 않는다.
