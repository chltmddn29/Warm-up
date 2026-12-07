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
- **디스크가 재시작·잠들 때마다 초기화된다.** 기록(SQLite)이 사라지므로, 기록 화면은 시연 당일
  워밍업을 한 번 마친 뒤에 보여 준다.
