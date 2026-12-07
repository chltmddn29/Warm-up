# 워밍업 (Warm-up)

경기 10분 전, 전신 워밍업과 오늘 불편한 부위에 맞춘 보강 동작을 안내하는 풋살 준비 앱.
Flutter(Android) + FastAPI 모노레포. 12/11 시연이 마감이라 범위를 늘리지 않는다.

**작업 규칙은 [docs/AGENTS.md](docs/AGENTS.md)를 따른다.** 범위, 안전 문구, 금지 표현, 데이터 동기화 규칙이 모두 거기 있다.

## 문서

- [docs/AGENTS.md](docs/AGENTS.md): AI 작업 규칙, 범위, API 요약 (먼저 읽기)
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md): 폴더 구조, Riverpod·dio·go_router, 루틴 조합 규칙
- [docs/SCENARIOS.md](docs/SCENARIOS.md): 화면별 사용자 흐름과 문구, 시연 조합
- [docs/CODE_STYLE.md](docs/CODE_STYLE.md): Dart·Python 스타일, 린트
- [docs/TESTING.md](docs/TESTING.md): pytest, 단위·위젯 테스트, Maestro
- [docs/COMMIT_CONVENTION.md](docs/COMMIT_CONVENTION.md): `type : 설명`, main 직접 커밋

## 자주 쓰는 명령

```bash
flutter analyze && flutter test
cd server && .venv/bin/ruff check . && .venv/bin/python -m pytest -q
cd server && .venv/bin/uvicorn main:app --reload --port 8000
adb reverse tcp:8000 tcp:8000
```
