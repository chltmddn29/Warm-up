# 커밋 컨벤션

## 브랜치

- 혼자 짧게 진행하는 프로젝트라 `main`에 바로 커밋한다.
- 대신 커밋을 작게 나눈다. 한 커밋은 한 가지 변경만 담고, 커밋 시점에 빌드와 테스트가 통과해야 한다.

## 형식

```
type : 설명
```

- 콜론 앞뒤에 공백 한 칸 (기존 커밋 `chore : 프로젝트 설정`과 같은 형식).
- 설명은 한국어, 명사형으로 끝낸다 (예: "추가", "수정", "분리"). 마침표 없음, 50자 이내.
- 필요하면 한 줄 띄우고 본문에 "왜" 바꿨는지 쓴다.

## 타입

| 타입 | 언제 | 예 |
| --- | --- | --- |
| `feat` | 새 기능 | `feat : 컨디션 체크 화면 추가` |
| `fix` | 버그 수정 | `fix : 일시정지 중 준비 카운트가 흐르는 문제 수정` |
| `refactor` | 동작 변화 없는 구조 변경 | `refactor : 루틴 조합 로직을 routine.py로 분리` |
| `style` | 포맷·린트만 변경 | `style : dart format 적용` |
| `test` | 테스트 추가·수정 | `test : 오프라인 루틴 계산 테스트 추가` |
| `docs` | 문서 | `docs : 아키텍처 문서 작성` |
| `chore` | 설정, 의존성, 빌드 | `chore : dio, go_router 의존성 추가` |

앱과 서버를 함께 바꾼 커밋은 설명에 대상을 적는다 (예: `feat : 서버·앱 루틴 응답에 notices 추가`).

## 커밋 전 확인

```bash
flutter analyze && flutter test
cd server && .venv/bin/ruff check . && .venv/bin/python -m pytest -q
```

- `server/data/exercises.json`을 바꿨다면 `assets/data/exercises.json`도 같은 커밋에 포함한다.
- 커밋하지 않는 것: `server/.venv/`, `*.db`, `.env`, 키스토어·서명 파일, 개인 정보.

## AI가 만든 커밋

AI 에이전트가 커밋할 때도 같은 형식을 따르고, 끝에 `Co-Authored-By:` 줄을 붙인다.
