# 아키텍처

## 전체 구성

```
[Flutter 앱 (Android)] ──HTTPS/JSON──▶ [FastAPI 서버] ──▶ [Postgres(Neon) / 로컬은 SQLite]
        │                                   │
        └─ assets/data/exercises.json  ◀─복사─ server/data/exercises.json (원본)
```

- 모노레포 하나에 앱(`lib/`)과 서버(`server/`)를 둔다.
- 동작 데이터의 원본은 `server/data/exercises.json`이고, 앱은 같은 파일의 복사본을 내장한다.
- 서버가 실패하면 앱이 내장 데이터로 같은 규칙의 루틴을 직접 계산한다 (F-07).
- 알림은 서버와 무관하게 기기 로컬 알림으로 처리한다 (F-08).

## 앱 (Flutter)

### 기술 선택

| 항목 | 선택 | 이유 |
| --- | --- | --- |
| 상태 관리 | `flutter_riverpod` (코드 생성 없이 `Notifier`/`FutureProvider`) | 화면 간 상태 공유, 테스트에서 override 쉬움 |
| HTTP | `dio` | 타임아웃, 인터셉터로 `X-Device-Id` 헤더 공통 처리 |
| 라우팅 | `go_router` | 선언형 라우팅, 화면 4개 경로 관리 |
| 기기 ID | `shared_preferences` + `uuid` | 처음 실행 때 만든 ID를 저장해 재사용 |
| 알림 | `flutter_local_notifications` + `timezone` | 경기 10분 전 로컬 예약. Android compileSdk 37, desugaring 필요 |
| 화면 꺼짐 방지 | `wakelock_plus` | 루틴 진행 화면에서만 켬 (`ScreenAwake`로 감싸 테스트에서 가짜로 교체) |
| 한국어 UI | `flutter_localizations` (SDK) | 시간 선택기 등 기본 위젯 한국어 |
| 테스트 | `fake_async` (dev) | 타이머 단위 테스트 |

새 패키지는 위 목록 밖이면 추가 전에 이유를 남긴다.

### 폴더 구조 (기능별)

```
lib/
  main.dart                  ProviderScope, 앱 시작
  app.dart                   MaterialApp.router, 테마
  router.dart                go_router 경로 정의
  core/
    api/
      api_client.dart        Dio 생성 (baseUrl, 타임아웃, X-Device-Id 인터셉터)
      warmup_api.dart        getAreas, getRoutine, postSession
    models/
      area.dart              Area, Condition(ok/stiff/pain)
      routine.dart           Routine, RoutineStep, Notice
      session.dart           SessionRequest
    routine/
      exercise_data.dart     assets JSON 로드
      routine_builder.dart   서버 routine.py와 같은 규칙의 오프라인 계산
    device/device_id.dart
    device/screen_awake.dart 화면 꺼짐 방지
    notifications/match_alarm.dart
    constants/texts.dart     안전 문구 등 고정 문구
    theme/app_theme.dart     디자인 색상, 테마
    providers.dart           앱 전역 Provider
    format.dart              시간 표시, 한국어 조사
    widgets/                 SafetyNotice 등 공통 위젯
  features/
    home/                    ① 홈
    condition/               ② 컨디션 체크
    routine/                 ③ 루틴 진행 (타이머 컨트롤러 포함)
                             exercise_figure.dart: 자세 캐릭터(CustomPainter), exercise_motions.dart: 동작 ID별 자세
    complete/                ④ 완료
```

운동 자세 캐릭터는 이미지 파일 없이 코드로 그린다. 동작을 추가하면 `exercise_motions.dart`에 같은 ID의 움직임을 넣는다 (테스트가 빠진 ID를 잡는다).

각 `features/<화면>/`에는 `<화면>_screen.dart`와 필요하면 `<화면>_providers.dart`(또는 `_controller.dart`)를 둔다.

### 라우팅

| 경로 | 화면 |
| --- | --- |
| `/` | ① 홈 |
| `/condition` | ② 컨디션 체크 |
| `/routine` | ③ 루틴 진행 |
| `/complete` | ④ 완료 |
| `/history` | 지난 기록 (홈에서 진입) |

화면 간 데이터는 경로 파라미터가 아니라 Riverpod 상태로 넘긴다.

### 상태 (Provider)

| Provider | 종류 | 내용 |
| --- | --- | --- |
| `matchTimeProvider` | `Notifier<DateTime?>` | 경기 시간. 기기에 저장, 지난 시각이면 버림 |
| `alarmEnabledProvider` | `Notifier<bool>` | 10분 전 알림 스위치. 기기에 저장, 경기 시간이 바뀌면 재예약 |
| `historyProvider` | `FutureProvider` | `GET /sessions`. 실패 시 화면에서 다시 시도 |
| `conditionProvider` | `Notifier<Map<String, Condition>>` | 부위별 상태 (기본 ok) |
| `routineProvider` | `FutureProvider<RoutineResult>` | 서버 루틴, 실패 시 내장 루틴. `isOffline` 포함 |
| `routinePlayerProvider` | `Notifier<PlayerState>` | 현재 동작, 남은 초, 일시정지, 경과 시간 |
| `completedWorkoutProvider` | `Notifier<CompletedWorkout?>` | 완료 화면에 넘길 요약 (경과 시간, 동작 수, 컨디션) |
| `sessionSaveProvider` | `FutureProvider` | `POST /sessions`. Riverpod 3 자동 재시도를 끈다 |
| `exerciseDataProvider`, `deviceIdProvider`, `sharedPreferencesProvider`, `matchAlarmProvider` | `Provider` | `main()`에서 미리 불러와 override |
| `apiProvider` | `Provider` | 의존성 주입 (테스트에서 override) |

### 루틴 불러오기 (F-03, F-07)

1. `GET /routines?stiff=..&pain=..` 호출 (연결 3초, 응답 5초 타임아웃)
2. 실패하거나 타임아웃이면 `routine_builder.dart`로 내장 데이터에서 계산
3. 내장 루틴을 썼으면 루틴 화면에서 스낵바 1회: "오프라인 기본 루틴으로 진행해요"

### 루틴 진행 (F-05)

- 동작마다 `seconds`부터 1초씩 감소. 0초가 되면 진동(HapticFeedback) 후 3초 준비 카운트, 자동으로 다음 동작.
- 이전/다음 버튼, 일시정지/재개. 일시정지 중에는 준비 카운트도 멈춘다.
- 마지막 동작이 끝나면 `/complete`로 이동하고 실제 경과 시간을 넘긴다.
- 화면에 항상 "하다가 아프면 바로 멈추세요"를 표시한다.
- 루틴 화면이 떠 있는 동안 화면 꺼짐 방지를 켜고, 화면을 벗어나면 끈다.

### 10분 전 알림 (F-08)

- `core/notifications/match_alarm.dart`의 `MatchAlarm`이 예약·취소를 맡는다 (테스트에서는 가짜로 교체).
- 스위치를 켜면: 경기 시간이 없으면 안내만, 알림 시각(경기 - 10분)이 지났으면 안내만, 알림 권한을 요청해 거부되면 꺼진 채 안내.
- 정확한 알람 권한이 없으면 설정 화면으로 한 번 안내하고, 그래도 없으면 대략적인 시각(inexact)으로 예약한다.
- 경기 시간과 스위치 상태는 `shared_preferences`에 저장해, 알림을 눌러 앱을 다시 열어도 홈에 그대로 보인다.
- 경기 시간을 바꾸면 기존 알림을 취소하고 다시 예약한다.

### 지난 기록 (F-09)

- `GET /sessions`로 이 기기(`X-Device-Id`)의 기록만 최근 순으로 받는다. 로컬에 따로 저장하지 않는다.

### 완료 기록 (F-06)

- `POST /sessions`에 `match_time`, `stiff`, `pain`, `total_seconds`, `completed_at`을 보낸다.
- 실패하면 "기록을 저장하지 못했어요" 안내만 하고 재시도·로컬 저장은 하지 않는다.

### 서버 주소

- `--dart-define=API_BASE_URL=...`로 주입. 기본값 `http://localhost:8000` (`adb reverse tcp:8000 tcp:8000` 사용).
- 시연: `flutter run --release --dart-define=API_BASE_URL=https://<배포 주소>`
- 개발용 http 통신을 위해 debug 매니페스트에서만 cleartext를 허용한다.

## 서버 (FastAPI)

```
server/
  main.py            엔드포인트, 요청 검증
  routine.py         데이터 로드, 루틴 조합 (FastAPI와 분리된 순수 함수)
  db.py              DATABASE_URL 있으면 Postgres, 없으면 SQLite (WARMUP_DB_PATH)
  data/exercises.json
  tests/
```

- 인증 없음. 기록 구분용 `X-Device-Id` 헤더만 받는다.
- 엔드포인트와 응답 형식은 노션 "API 명세서"를 따른다. 요약은 [AGENTS.md](AGENTS.md#api) 참고.
- 배포: Render 무료 플랜, 저장소 루트 `render.yaml`(Blueprint). 절차는 [server/README.md](../server/README.md#배포-render).
- Render 무료 플랜 디스크는 재시작 때 초기화되므로, 배포에서는 기록을 Neon 무료 Postgres에 저장한다 (`DATABASE_URL`).

## 동작 데이터 (`exercises.json`)

| 필드 | 설명 |
| --- | --- |
| `rules` | `max_total_seconds`(360), `min_common_seconds`(20), `area_steps_per_stiff_area`(2) |
| `pain_notice` | 통증 부위 안내 문구 |
| `areas[]` | `id`, `name` |
| `steps[]` | `id`, `name`, `seconds`, `description`, `caution`, `type`(common/area), `area`, `uses`, `source` |

`uses`는 그 동작이 쓰는 부위로, 통증 부위 동작을 건너뛸 때 쓴다. API 응답에는 내보내지 않는다.

### 루틴 조합 규칙 (서버·앱 공통)

1. 알 수 없는 부위 ID → 서버 400 / 앱은 무시
2. 같은 부위가 stiff와 pain에 모두 있으면 pain 우선
3. 공통 동작 중 `uses`에 통증 부위가 있으면 제외
4. 뻐근한 부위마다 보강 동작을 `areas` 순서대로 최대 2개 추가 (통증 부위를 쓰는 보강은 제외)
5. 공통 동작을 최소 시간으로 줄여도 360초를 넘으면 부위당 1개로 줄임
6. 총합이 360초를 넘으면 공통 동작 시간을 비율대로 줄임 (5초 단위 내림, 최소 20초)
7. 순서: 공통 동작 → 보강 동작(부위 순)
8. 통증 부위마다 `notices`에 안내 추가
