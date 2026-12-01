"""Clean fixture: parameterized query that Semgrep should not flag."""
import sqlite3


def find_user(conn: sqlite3.Connection, name: str):
    cursor = conn.cursor()
    cursor.execute("SELECT id, name FROM users WHERE name = ?", (name,))
    return cursor.fetchall()
