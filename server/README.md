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

- Root Directory: `server`
- Build: `pip install -r requirements.txt`
- Start: `uvicorn main:app --host 0.0.0.0 --port $PORT`
- 무료 플랜은 디스크가 재시작 때 초기화되므로 기록(SQLite)은 시연용으로만 봅니다.
