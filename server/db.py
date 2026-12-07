"""완료 기록 저장용 SQLite. 경로는 WARMUP_DB_PATH 환경변수로 바꿀 수 있다."""

import json
import os
import sqlite3
from datetime import datetime
from pathlib import Path

DEFAULT_DB_PATH = Path(__file__).parent / "warmup.db"


def db_path() -> str:
    return os.environ.get("WARMUP_DB_PATH", str(DEFAULT_DB_PATH))


def connect() -> sqlite3.Connection:
    return sqlite3.connect(db_path())


def init_db() -> None:
    with connect() as conn:
        conn.execute(
            """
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
        )


def insert_session(
    device_id: str,
    match_time: datetime | None,
    stiff: list[str],
    pain: list[str],
    total_seconds: int,
    completed_at: datetime,
) -> int:
    with connect() as conn:
        cur = conn.execute(
            """
            INSERT INTO session (device_id, match_time, stiff, pain, total_seconds, completed_at)
            VALUES (?, ?, ?, ?, ?, ?)
            """,
            (
                device_id,
                match_time.isoformat() if match_time else None,
                json.dumps(stiff),
                json.dumps(pain),
                total_seconds,
                completed_at.isoformat(),
            ),
        )
        return cur.lastrowid


def list_sessions(device_id: str, limit: int) -> list[dict]:
    """한 기기의 기록을 최근 완료 순으로."""
    with connect() as conn:
        conn.row_factory = sqlite3.Row
        rows = conn.execute(
            """
            SELECT id, match_time, stiff, pain, total_seconds, completed_at
            FROM session
            WHERE device_id = ?
            ORDER BY completed_at DESC, id DESC
            LIMIT ?
            """,
            (device_id, limit),
        ).fetchall()
    return [
        {
            "id": r["id"],
            "match_time": r["match_time"],
            "stiff": json.loads(r["stiff"]),
            "pain": json.loads(r["pain"]),
            "total_seconds": r["total_seconds"],
            "completed_at": r["completed_at"],
        }
        for r in rows
    ]
