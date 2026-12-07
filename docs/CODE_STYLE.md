# 코드 스타일

## 공통

- 코드 식별자는 영어, 주석·문서·UI 문구는 한국어.
- 주석은 "왜"가 필요한 곳에만 쓴다. 코드를 그대로 읽어주는 주석은 쓰지 않는다.
- 매직 넘버는 이름 있는 상수로 둔다 (예: `maxTotalSeconds = 360`). 루틴 규칙 수치는 `exercises.json`의 `rules`를 쓴다.

## Dart / Flutter

### 린트

`analysis_options.yaml`: `flutter_lints` + 아래 규칙.

| 규칙 | 의미 |
| --- | --- |
| `prefer_single_quotes` | 문자열은 작은따옴표 |
| `prefer_const_constructors`, `prefer_const_declarations`, `prefer_const_literals_to_create_immutables` | 가능한 곳은 `const` |
| `prefer_final_locals`, `prefer_final_in_for_each` | 재할당 없는 지역 변수는 `final` |
| `always_declare_return_types` | 함수 반환 타입 명시 |
| `avoid_print` | `print` 대신 `debugPrint` 또는 `log` |
| `unawaited_futures` | `Future`를 버릴 땐 `unawaited()`로 의도 표시 |
| `use_build_context_synchronously` | `await` 뒤 `context` 사용 전 `mounted` 확인 |

- 포맷은 `dart format .` (기본 80자). 커밋 전 `flutter analyze`에 경고가 없어야 한다.

### 이름

| 대상 | 규칙 | 예 |
| --- | --- | --- |
| 파일 | `snake_case.dart` | `routine_screen.dart` |
| 클래스·위젯·enum | `PascalCase` | `RoutineScreen`, `Condition` |
| 변수·함수·enum 값 | `camelCase` | `remainingSeconds`, `Condition.stiff` |
| Provider | `camelCase` + `Provider` | `routinePlayerProvider` |
| 화면 위젯 | `<이름>Screen` | `ConditionScreen` |

### 위젯

- 화면 하나가 200줄을 넘으면 하위 위젯을 같은 폴더의 private 위젯(`_StepCard`)이나 별도 파일로 나눈다.
- 위젯을 반환하는 메서드(`Widget _buildX()`)보다 작은 위젯 클래스를 선호한다.
- `ref.watch`는 `build`에서, `ref.read`는 콜백(onPressed 등)에서 쓴다.
- 상태 변경 로직은 위젯이 아니라 `Notifier`에 둔다. 위젯은 그리기와 이벤트 전달만.
- 버튼·선택지 등 Maestro와 위젯 테스트에서 누를 요소에는 `Key('condition_ankle_stiff')`처럼 고정 키를 단다.

### 모델

- 불변 클래스(`final` 필드 + `const` 생성자). `fromJson` 팩토리는 직접 작성한다 (코드 생성 없음).
- JSON 키는 서버와 같은 `snake_case`, Dart 필드는 `camelCase`로 변환.

### UI 문구

- 해요체. 예: "오늘 불편한 곳이 있나요?", "다음 동작으로 넘어가요".
- 안전 문구는 `core/constants/texts.dart`의 상수만 쓴다.
- 금지 표현: "치료", "부상 방지", "예방" 등 효과를 보장하는 말.

## Python / FastAPI

### 린트·포맷

`server/ruff.toml`: 줄 길이 100, 규칙 `E, F, I, UP, B`.

```bash
cd server && .venv/bin/ruff check . && .venv/bin/ruff format .
```

### 작성 규칙

- 모든 함수에 타입 힌트. Python 3.11+ 문법 (`list[str]`, `str | None`).
- 엔드포인트는 `main.py`에서 요청 검증·응답만 하고, 로직은 `routine.py`처럼 FastAPI를 모르는 순수 함수로 분리한다.
- 요청 바디는 Pydantic 모델로 검증한다 (실패 시 FastAPI 기본 422).
- 명세에 정해진 오류(알 수 없는 부위 400)는 `HTTPException`으로 `detail`에 한국어 메시지.
- 응답 필드 이름은 API 명세와 정확히 같게 (`total_seconds`, `steps`, `notices`).
- SQL은 항상 `?` 파라미터 바인딩. 문자열 포매팅으로 쿼리를 만들지 않는다.

## JSON 데이터

- 2칸 들여쓰기, UTF-8.
- 동작 설명은 직접 쓴 해요체 문장. 외부 자료(FIFA 11+ 등)의 문장·이미지를 복사하지 않는다.
