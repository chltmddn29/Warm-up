# AI 에이전트 작업 규칙

이 저장소에서 작업하는 AI 에이전트(Claude Code, Codex 등)가 지킬 규칙이다.
사람에게도 같은 규칙이 적용된다.

## 프로젝트 한 줄

경기 10분 전, 전신 워밍업과 오늘 불편한 부위에 맞춘 보강 동작을 안내하는 풋살 준비 앱.
Flutter(Android 실기기) + FastAPI. **12/11 시연이 마감**이라 범위를 늘리지 않는다.

## 작업 전에 읽을 문서

| 작업 | 문서 |
| --- | --- |
| 구조·상태·라우팅·데이터 흐름 | [ARCHITECTURE.md](ARCHITECTURE.md) |
| 화면 동작·문구 | [SCENARIOS.md](SCENARIOS.md) |
| 코드 작성 | [CODE_STYLE.md](CODE_STYLE.md) |
| 테스트 | [TESTING.md](TESTING.md) |
| 커밋 | [COMMIT_CONVENTION.md](COMMIT_CONVENTION.md) |

원본 기획서·기능명세서·API 명세서는 노션 "워밍업 프로젝트"에 있다. 문서끼리 충돌하면 작업을 멈추고 사람에게 묻는다.

## 범위

만드는 것:
- 화면 4개: ① 홈 → ② 컨디션 체크 → ③ 루틴 진행 → ④ 완료, 그리고 홈에서 여는 지난 기록 화면
- API: `GET /health`, `GET /areas`, `GET /routines`, `POST /sessions`, `GET /sessions`
- 서버 실패 시 내장 루틴, 경기 10분 전 로컬 알림

만들지 않는 것 (요청받기 전에는 제안도 하지 않는다):
- 로그인·회원가입, 기록 로컬 임시 저장·재시도
- 서버 푸시 알림, iOS 전용 작업

## API

| 메서드 | 경로 | 요점 |
| --- | --- | --- |
| GET | `/health` | `{"status": "ok"}` |
| GET | `/areas` | `{"areas": [{id, name}]}` 6개 |
| GET | `/routines?stiff=a,b&pain=c` | `{total_seconds, steps[], notices[]}`, 알 수 없는 부위 400 |
| POST | `/sessions` | 헤더 `X-Device-Id` 필수, 바디 `match_time?, stiff, pain, total_seconds, completed_at` → 201 `{id}` |
| GET | `/sessions?limit=30` | 헤더 `X-Device-Id` 필수, 그 기기의 기록만 최근 순 → `{"sessions": [{id, match_time, stiff, pain, total_seconds, completed_at}]}` |

부위 ID: `ankle` 발목, `knee` 무릎, `thigh` 허벅지, `calf` 종아리, `waist` 허리, `shoulder` 어깨.
루틴 조합 규칙은 [ARCHITECTURE.md](ARCHITECTURE.md#루틴-조합-규칙-서버앱-공통)에 있고 서버와 앱이 똑같이 구현한다.

## 반드시 지킬 것

1. **안전 문구**: "하다가 아프면 바로 멈추세요", "경기 전 준비 루틴이며 의료 조언이 아니에요"를 컨디션 체크·루틴 진행·완료 화면에 둔다. 문구는 `core/constants/texts.dart` 상수만 쓴다.
2. **금지 표현**: "치료", "부상 방지", "예방" 등 효과를 보장하는 말을 UI·데이터·커밋 메시지·문서 어디에도 쓰지 않는다.
3. **동작 설명은 직접 쓴다.** FIFA 11+ 등 외부 자료의 문장·이미지를 복사하지 않는다.
4. **통증 처리**: 아픈 부위는 보강 없이 상담 안내만, 그 부위를 쓰는 동작은 건너뛴다. 앱은 진단하지 않고 사용자가 고른 대로 안내한다.
5. **데이터 동기화**: `server/data/exercises.json`을 고치면 `assets/data/exercises.json`에 그대로 복사하고 같은 커밋에 넣는다.
6. **서버·앱 규칙 일치**: 루틴 규칙을 바꾸면 `routine.py`, `routine_builder.dart`, 양쪽 테스트를 함께 고친다.
7. **알림은 선택 기능**: 권한이 거부되거나 실패해도 앱의 나머지 기능은 그대로 동작해야 한다.

## 작업 방식

- 변경은 요청받은 범위만. 관련 없는 리팩터링·파일 이동을 끼워 넣지 않는다.
- 새 패키지는 [ARCHITECTURE.md](ARCHITECTURE.md#기술-선택) 목록 밖이면 추가 전에 사람에게 묻는다.
- 화면을 만들면 Maestro·위젯 테스트용 `Key`를 함께 단다.
- 작업을 끝내기 전에 실행한다:
  ```bash
  flutter analyze && flutter test
  cd server && .venv/bin/ruff check . && .venv/bin/python -m pytest -q
  ```
- 실패한 검사가 있으면 고치거나, 고치지 못한 이유를 보고한다. 통과하지 않았는데 완료라고 하지 않는다.
- 커밋·푸시는 사람이 요청할 때만 한다. 형식은 [COMMIT_CONVENTION.md](COMMIT_CONVENTION.md).
- UI 문구는 해요체 한국어.

## 개발 환경

```bash
# 서버
cd server && uv venv .venv && uv pip install -p .venv -r requirements-dev.txt
cd server && .venv/bin/uvicorn main:app --reload --port 8000

# 앱 (USB 연결 실기기)
adb reverse tcp:8000 tcp:8000
flutter run
```

시연은 `flutter run --release --dart-define=API_BASE_URL=https://<배포 주소>`로 케이블 없이 한다.
서버는 Render 무료 플랜에 `render.yaml`로 배포한다 (절차·주의점: [server/README.md](../server/README.md#배포-render)).
`server/requirements.txt`는 버전을 고정한다. 올릴 때는 pytest를 통과시킨 뒤 바꾼다.
