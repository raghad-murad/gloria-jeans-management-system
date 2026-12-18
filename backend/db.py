# backend/db.py
"""Database connection helpers. Credentials come from the .env file."""

import os
from contextlib import contextmanager

import mysql.connector


def get_db_connection():
    """Open a new connection to the MySQL database using values from .env."""
    return mysql.connector.connect(
        host=os.getenv('DB_HOST', 'localhost'),
        user=os.getenv('DB_USER', 'root'),
        password=os.getenv('DB_PASSWORD', ''),
        database=os.getenv('DB_NAME', 'Gloria_Jeans_Management_System_db'),
    )


@contextmanager
def db_cursor(commit=False):
    """
    Yield a dictionary cursor and always close the connection afterwards.

    If commit=True the transaction is committed when the block finishes.
    Any exception rolls the transaction back and is re-raised, so the
    global error handler in app.py can log it and return a generic message.
    """
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        yield cursor
        if commit:
            conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        cursor.close()
        conn.close()
