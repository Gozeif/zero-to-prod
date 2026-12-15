"""Tiny data layer for Shortly. Uses SQLite from Python's standard library."""

import os
import sqlite3

# Where the database file lives. Notice that this is read from the environment
# with a default: in later modules you'll lean on this a lot.
DB_PATH = os.environ.get("SHORTLY_DB_PATH", "shortly.db")


def get_connection() -> sqlite3.Connection:
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    return conn


def init_db() -> None:
    with get_connection() as conn:
        conn.execute(
            """
            CREATE TABLE IF NOT EXISTS links (
                code       TEXT PRIMARY KEY,
                url        TEXT NOT NULL,
                hits       INTEGER NOT NULL DEFAULT 0,
                created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
            )
            """
        )


def insert_link(code: str, url: str) -> None:
    with get_connection() as conn:
        conn.execute("INSERT INTO links (code, url) VALUES (?, ?)", (code, url))


def get_link(code: str) -> sqlite3.Row | None:
    with get_connection() as conn:
        return conn.execute("SELECT * FROM links WHERE code = ?", (code,)).fetchone()


def record_hit(code: str) -> None:
    with get_connection() as conn:
        conn.execute("UPDATE links SET hits = hits + 1 WHERE code = ?", (code,))


def ping() -> bool:
    with get_connection() as conn:
        conn.execute("SELECT 1")
    return True
