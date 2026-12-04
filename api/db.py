"""Open the SkillTrack PostgreSQL connection."""

import os

import psycopg
from psycopg.rows import dict_row


def environment(name):
    """Return one required database setting from the environment."""
    value = os.environ.get(name)
    if not value:
        raise RuntimeError(f"missing environment variable {name}")
    return value


def connect():
    """Open one PostgreSQL connection using the SKILLTRACK_DB (HOST, PORT, USER, PASSWORD, NAME) environment variables."""
    return psycopg.connect(
        host=environment("SKILLTRACK_DB_HOST"),
        port=environment("SKILLTRACK_DB_PORT"),
        user=environment("SKILLTRACK_DB_USER"),
        password=environment("SKILLTRACK_DB_PASSWORD"),
        dbname=environment("SKILLTRACK_DB_NAME"),
        row_factory=dict_row,
    )
