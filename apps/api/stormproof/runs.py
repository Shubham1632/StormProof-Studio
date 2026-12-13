"""Append each code-generation run to a SQLite database and a SQL script.

The script is the file to open for a benchmark or a demonstration.
A write failure is logged and reported as a missing id so a finished proof
is still returned.
"""

import logging
import os
import sqlite3
import threading
from datetime import datetime, timezone
from pathlib import Path
from typing import Literal

from stormproof.schemas import TopologyDocument

logger = logging.getLogger(__name__)

REPO_ROOT = Path(__file__).resolve().parents[3]
DEFAULT_RUNS_DIR = REPO_ROOT / "var" / "runs"
GenerationStatus = Literal["certified", "unproved", "invalid", "error"]

_WRITE_LOCK = threading.Lock()
_CREATE_RUNS = """
CREATE TABLE IF NOT EXISTS generation_runs (
    id INTEGER PRIMARY KEY,
    created_at TEXT NOT NULL,
    model TEXT,
    status TEXT NOT NULL,
    ok INTEGER NOT NULL,
    message TEXT NOT NULL,
    http_status INTEGER NOT NULL,
    topology_json TEXT NOT NULL,
    proof TEXT,
    lean_source TEXT,
    lean_output TEXT,
    llm_ms INTEGER,
    lean_ms INTEGER,
    elapsed_ms INTEGER
)
"""
_INSERT_RUN = """
INSERT INTO generation_runs (
    created_at,
    model,
    status,
    ok,
    message,
    http_status,
    topology_json,
    proof,
    lean_source,
    lean_output,
    llm_ms,
    lean_ms,
    elapsed_ms
) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
"""


def runs_directory() -> Path:
    """Directory for the benchmark database and SQL script."""
    override = os.getenv("STORMPROOF_RUNS_DIR")
    if override:
        return Path(override)
    return DEFAULT_RUNS_DIR


def record_generation(
    document: TopologyDocument,
    status: GenerationStatus,
    ok: bool,
    message: str,
    http_status: int,
    proof: str | None = None,
    lean_source: str | None = None,
    lean_output: str | None = None,
    llm_ms: int | None = None,
    lean_ms: int | None = None,
    elapsed_ms: int | None = None,
    runs_directory_override: Path | None = None,
) -> int | None:
    """Store one run and rewrite generations.sql. Return the row id, or None."""
    directory = runs_directory_override or runs_directory()
    model = os.getenv("HF_MODEL") or None
    created_at = datetime.now(timezone.utc).isoformat()
    try:
        directory.mkdir(parents=True, exist_ok=True)
        with _WRITE_LOCK:
            connection = sqlite3.connect(directory / "generations.sqlite")
            try:
                connection.execute(_CREATE_RUNS)
                cursor = connection.execute(
                    _INSERT_RUN,
                    (
                        created_at,
                        model,
                        status,
                        1 if ok else 0,
                        message,
                        http_status,
                        document.model_dump_json(),
                        proof,
                        lean_source,
                        lean_output,
                        llm_ms,
                        lean_ms,
                        elapsed_ms,
                    ),
                )
                record_id = cursor.lastrowid
                if not isinstance(record_id, int):
                    raise sqlite3.Error("SQLite did not assign a run id")
                connection.commit()
                script = "\n".join(connection.iterdump()) + "\n"
            finally:
                connection.close()
            (directory / "generations.sql").write_text(script, encoding="utf-8")
            return record_id
    except (OSError, sqlite3.Error):
        logger.exception("Could not record generation run in %s", directory)
        return None
