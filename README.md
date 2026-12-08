# Warm-up

경기 10분 전, 전신 워밍업과 오늘 불편한 부위에 맞춘 보강 동작을 안내하는 풋살 준비 앱

> 경기 전 준비 루틴이며 의료 조언이 아니에요. 하다가 아프면 바로 멈추세요.

## 이렇게 씁니다

1. **경기 시간 정하기**: 홈에서 경기 시간을 고르면 남은 시간이 보이고, 원하면 경기 10분 전 알림을 켤 수 있어요.
2. **컨디션 체크**: 발목·무릎·허벅지·종아리·허리·어깨를 "괜찮아요 / 뻐근해요 / 아파요" 중에서 골라요.
3. **루틴 진행**: 공통 워밍업 동작에 오늘 컨디션에 맞춘 루틴이 만들어지고, 타이머를 따라 동작이 하나씩 넘어가요.
   - 뻐근한 부위가 있으면 그 부위 보강 동작이 추가돼요.
   - 아픈 부위가 있으면 보강 대신 전문가 상담을 안내하고, 그 부위를 쓰는 동작은 건너뛰어요.
4. **완료와 기록**: 걸린 시간과 오늘 상태가 기록으로 남고, 홈에서 지난 워밍업 기록을 볼 수 있어요.

서버에 연결되지 않아도 앱에 내장된 기본 루틴으로 워밍업을 진행할 수 있어요.

## 구성

| 영역 | 기술 |
| --- | --- |
| 앱 | Flutter (Android), Riverpod, dio, go_router, 로컬 알림 |
| 서버 | FastAPI (Python), Render 배포 |

API: `GET /health`, `GET /areas`, `GET /routines`, `POST /sessions`, `GET /sessions`

## 실행 방법

### 1. 서버

```bash
cd server
uv venv .venv && uv pip install -p .venv -r requirements-dev.txt
.venv/bin/uvicorn main:app --reload --port 8000
```

API 문서: http://localhost:8000/docs

### 2. 앱 (USB로 연결한 Android 기기)

```bash
adb reverse tcp:8000 tcp:8000
flutter pub get
flutter run
```

배포된 서버에 붙이려면 주소를 넘겨요.

```bash
flutter run --release --dart-define=API_BASE_URL=https://<배포 주소>
```

### 테스트

```bash
flutter analyze && flutter test
cd server && .venv/bin/ruff check . && .venv/bin/python -m pytest -q
```

## 문서

- [docs/SCENARIOS.md](docs/SCENARIOS.md): 화면별 사용자 흐름
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md): 구조와 루틴 조합 규칙
- [server/README.md](server/README.md): 서버 실행·배포
