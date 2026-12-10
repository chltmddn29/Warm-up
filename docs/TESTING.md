# 테스트

| 종류 | 위치 | 실행 | 언제 |
| --- | --- | --- | --- |
| 서버 pytest | `server/tests/` | `cd server && .venv/bin/python -m pytest -q` | 서버·데이터 변경 시, 커밋 전 |
| 앱 단위 테스트 | `test/core/` | `flutter test test/core` | 모델·루틴 계산 변경 시, 커밋 전 |
| 위젯 테스트 | `test/features/` | `flutter test test/features` | 화면 변경 시, 커밋 전 |
| Maestro E2E | `.maestro/` | `maestro test .maestro` | 화면 연결 후, 시연 전 |

커밋 전에는 서버 pytest와 `flutter test` 전체가 통과해야 한다.

## 1. 서버 pytest

FastAPI `TestClient`로 실제 엔드포인트를 호출한다. DB는 테스트마다 `tmp_path`의 새 SQLite 파일 (`WARMUP_DB_PATH`).
기록 API 테스트는 `TEST_DATABASE_URL`을 주면 Postgres로도 한 번 더 돈다 (테이블을 지우므로 배포 DB가 아닌 별도 DB를 쓴다).

확인하는 것:
- **데이터**: 앱 asset과 서버 원본 일치, 공통 8개, 부위별 보강 2개 이상, id 중복 없음, 금지 표현 없음
- **`/routines`**: 기본(공통만, 300~360초), 뻐근함 → 보강 추가, 통증 → 건너뛰기 + notice, pain 우선, 보강이 통증 부위를 쓰면 제외, 6부위 모두 뻐근해도 360초 이하, 공백·중복 입력 허용, 알 수 없는 부위 400
- **`POST /sessions`**: 201 + id 증가, `match_time` 생략 가능, `X-Device-Id` 없으면 422, 잘못된 부위·필수값 누락 422
- **`GET /sessions`**: 자기 기기 기록만 최근 순, 빈 목록, `limit`, `X-Device-Id` 없으면 422

## 2. 앱 단위 테스트

### 오프라인 루틴 계산 (가장 중요)

`routine_builder.dart`가 서버 `routine.py`와 **같은 입력에 같은 결과**를 내야 한다. 케이스와 기대값은 `test/fixtures/routine_cases.json` 하나에 두고, 서버 pytest와 앱 `test/core/routine_builder_test.dart`가 같은 파일로 검증한다. 동작 id 순서와 각 `seconds`, `total_seconds`, `notices`까지 비교한다.

| 입력 | 기대 |
| --- | --- |
| 없음 | 공통 8개, 300초 |
| `stiff=ankle,knee` | 공통 8 + ankle 2 + knee 2, 360초 이하 |
| `pain=waist` | `waist_circle` 제외, notice 1개 |
| `stiff=knee&pain=knee` | knee 보강 없음, notice knee |
| `stiff=calf&pain=ankle` | `calf_stretch` 포함, `toe_heel_walk`·`jog`·`heel_raise` 제외 |
| `stiff=ankle&pain=waist` (시연 조합) | 공통 7 + ankle 2 |
| 6부위 모두 stiff | 부위당 1개, 360초 이하, 각 동작 20초 이상 |

기대값은 서버 응답을 기준으로 한다. 규칙을 바꾸면 fixture의 기대값을 고치고 양쪽 테스트를 모두 돌린다.

### 그 밖의 단위 테스트

- 모델 `fromJson`: 서버 응답 예시 JSON 파싱 (`area: null` 포함)
- `routineProvider`: `WarmupApi`를 가짜로 override해 예외를 던지면 `isOffline == true`와 내장 루틴을 반환
- `routinePlayerProvider`: `fakeAsync`로 시간을 흘려 0초 → 3초 준비 → 다음 동작, 일시정지 중 시간 정지, 마지막 동작 후 완료 상태

## 3. 위젯 테스트

`ProviderScope(overrides: [...])`로 API와 기기 ID를 가짜로 바꿔 네트워크 없이 실행한다.

- **홈**: 경기 시간 미설정 문구, 시간 선택 후 남은 시간 표시, 시작 버튼 → 컨디션 화면
- **컨디션 체크**: 기본값 모두 "괜찮아요", 선택 변경, "아파요" 선택 시 상담 안내 표시, 안전 문구 2개 존재
- **루틴 진행**: 첫 동작 정보·진행도 표시, 다음/이전, 일시정지 버튼 전환, 오프라인이면 스낵바, 중단 안내 문구 존재, 화면 꺼짐 방지 켜짐·꺼짐
- **완료**: 저장 성공/실패 문구, 홈으로 이동
- **홈 알림 스위치**: 경기 시간 없음 안내, 켜면 10분 전 예약과 알림 시각 문구, 권한 거부 안내
- **지난 기록**: 홈에서 진입, 빈 목록, 최근 순 카드 내용, 실패 시 다시 시도
- **알림 로직** (`alarm_test.dart`): 10분 전 예약, 경기 시간 변경 시 재예약, 이미 지난 경우, 권한 거부, 끄면 취소, 저장값 복원

요소는 `find.byKey`로 찾는다 (키 규칙은 [CODE_STYLE.md](CODE_STYLE.md#위젯)).

## 4. Maestro E2E

에뮬레이터나 USB로 연결한 실기기에서 실제 서버와 함께 [SCENARIOS.md](SCENARIOS.md)의 기본 흐름을 자동으로 실행한다.

```
.maestro/
  demo_flow.yaml       홈 → 발목 뻐근 + 허리 아파요 → 루틴 2동작 넘기기 → 완료
  offline_flow.yaml    서버를 끈 상태에서 오프라인 스낵바와 루틴 진행 확인
```

- 실행 전: 서버 실행 + `adb reverse tcp:8000 tcp:8000`
- 알림은 시스템 권한 대화상자가 기기마다 달라 E2E에서 제외하고 시연 전에 직접 확인한다.
- 시연 전날(12/10)에 release 빌드로 한 번 더 실행한다.

## 수동 확인 (시연 전 체크리스트)

- [ ] 시연 5분 전 `https://<배포 주소>/health`를 열어 서버를 깨웠다 (무료 플랜은 15분 뒤 잠든다)
- [ ] release 빌드가 배포 서버(https)와 통신한다 (오프라인 스낵바가 뜨지 않는다)
- [ ] 워밍업을 한 번 마친 뒤 지난 기록에 보인다 (서버가 잠들면 기록이 초기화된다)
- [ ] 비행기 모드에서 내장 루틴으로 진행된다
- [ ] 경기 시간을 11분 뒤로 넣으면 1분 뒤 알림이 온다 (선택 기능)
- [ ] 루틴 진행 중 화면이 꺼지지 않는다
- [ ] 화면 녹화 백업본이 폰에 있다
