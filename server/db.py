"""완료 기록 저장소.

- `DATABASE_URL`이 있으면 Postgres(배포: Neon)에 저장한다. Render 무료 플랜은 디스크가
  재시작·잠들 때마다 초기화되므로 배포에서는 반드시 설정한다.
  Neon 권장대로 요청은 풀링 주소(`DATABASE_URL`, 호스트에 -pooler)로, 테이블 만들기는
  직접 연결 주소(`DATABASE_URL_UNPOOLED`, 없으면 `DATABASE_URL`)로 한다.
- 없으면 SQLite 파일에 저장한다 (로컬 개발·테스트). 경로는 `WARMUP_DB_PATH`로 바꿀 수 있다.
"""

import json
import os
import sqlite3
from contextlib import closing
from datetime import datetime
from pathlib import Path

DEFAULT_DB_PATH = Path(__file__).parent / "warmup.db"

_SQLITE_SCHEMA = """
CREATE TABLE IF NOT EXISTS session (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    device_id TEXT NOT NULL,
    match_time TEXT,
    stiff TEXT NOT NULL,
    pain TEXT NOT NULL,
    total_seconds INTEGER NOT NULL,
    completed_at TEXT NOT NULL,
    created_at TEXT NOT NULL DEFAULT (datetime('now'))
)
"""

# 값은 SQLite와 같은 문자열 형식으로 저장해 응답 모양을 똑같이 맞춘다.
_POSTGRES_SCHEMA = """
CREATE TABLE IF NOT EXISTS session (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    device_id TEXT NOT NULL,
    match_time TEXT,
    stiff TEXT NOT NULL,
    pain TEXT NOT NULL,
    total_seconds INTEGER NOT NULL,
    completed_at TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
)
"""

_INDEX = "CREATE INDEX IF NOT EXISTS session_device_idx ON session (device_id, completed_at)"


def database_url() -> str | None:
    return os.environ.get("DATABASE_URL") or None


def db_path() -> str:
    return os.environ.get("WARMUP_DB_PATH", str(DEFAULT_DB_PATH))


def _connect(*, direct: bool = False):
    """(연결, 자리표시자) 를 돌려준다. 연결은 `with`로 커밋하고 `closing`으로 닫는다."""
    url = database_url()
    if url:
        import psycopg  # 배포에서만 필요하므로 여기서 불러온다.

        if direct:
            url = os.environ.get("DATABASE_URL_UNPOOLED") or url
        # Neon은 쉬고 있으면 깨어나는 데 몇 초 걸린다.
        # 풀러(PgBouncer 트랜잭션 모드)와 부딪히지 않게 서버 측 prepared statement는 끈다.
        return psycopg.connect(url, connect_timeout=15, prepare_threshold=None), "%s"
    return sqlite3.connect(db_path()), "?"


def init_db() -> None:
    conn, _ = _connect(direct=True)
    with closing(conn), conn:
        conn.execute(_POSTGRES_SCHEMA if database_url() else _SQLITE_SCHEMA)
        conn.execute(_INDEX)


def insert_session(
    device_id: str,
    match_time: datetime | None,
    stiff: list[str],
    pain: list[str],
    total_seconds: int,
    completed_at: datetime,
) -> int:
    conn, p = _connect()
    with closing(conn), conn:
        row = conn.execute(
            f"""
            INSERT INTO session (device_id, match_time, stiff, pain, total_seconds, completed_at)
            VALUES ({p}, {p}, {p}, {p}, {p}, {p})
            RETURNING id
            """,
            (
                device_id,
                match_time.isoformat() if match_time else None,
                json.dumps(stiff),
                json.dumps(pain),
                total_seconds,
                completed_at.isoformat(),
            ),
        ).fetchone()
    return row[0]


def list_sessions(device_id: str, limit: int) -> list[dict]:
    """한 기기의 기록을 최근 완료 순으로."""
    conn, p = _connect()
    with closing(conn), conn:
        rows = conn.execute(
            f"""
            SELECT id, match_time, stiff, pain, total_seconds, completed_at
            FROM session
            WHERE device_id = {p}
            ORDER BY completed_at DESC, id DESC
            LIMIT {p}
            """,
            (device_id, limit),
        ).fetchall()
    return [
        {
            "id": id_,
            "match_time": match_time,
            "stiff": json.loads(stiff),
            "pain": json.loads(pain),
            "total_seconds": total_seconds,
            "completed_at": completed_at,
        }
        for id_, match_time, stiff, pain, total_seconds, completed_at in rows
    ]
