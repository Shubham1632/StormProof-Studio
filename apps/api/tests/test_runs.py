import asyncio
import os
import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from fastapi.testclient import TestClient

from stormproof.lean_runner import generate_proof
from stormproof.llm import LLMError
from stormproof.main import app
from stormproof.runs import record_generation
from stormproof.schemas import BoltSpec, EdgeSpec, SpoutSpec, TopologyDocument


def _document() -> TopologyDocument:
    return TopologyDocument(
        spouts=[SpoutSpec(id="sentences", interval_ms=100)],
        bolts=[BoltSpec(id="split", processing_time_ms=50, threads=1, queue_capacity=10)],
        edges=[EdgeSpec(id="sentences-split", source="sentences", target="split")],
    )


class GenerationRunLogTests(unittest.TestCase):
    def setUp(self) -> None:
        self.runs = tempfile.TemporaryDirectory()
        self.directory = Path(self.runs.name)
        self.previous_model = os.environ.get("HF_MODEL")
        os.environ["HF_MODEL"] = "test-model"

    def tearDown(self) -> None:
        if self.previous_model is None:
            os.environ.pop("HF_MODEL", None)
        else:
            os.environ["HF_MODEL"] = self.previous_model
        self.runs.cleanup()

    def test_sql_file_contains_certified_and_error_rows(self) -> None:
        document = _document()
        certified_id = record_generation(
            document,
            "certified",
            True,
            "Lean checked the generated queue-safety theorem.",
            200,
            proof="decide",
            lean_source="theorem topo_safe",
            lean_output="depends on axioms: [propext]",
            llm_ms=120,
            lean_ms=340,
            elapsed_ms=500,
            runs_directory_override=self.directory,
        )
        error_id = record_generation(
            document,
            "error",
            False,
            "Hugging Face is rate-limiting requests. Try again shortly.",
            503,
            runs_directory_override=self.directory,
        )
        self.assertEqual(certified_id, 1)
        self.assertEqual(error_id, 2)

        script = (self.directory / "generations.sql").read_text(encoding="utf-8")
        self.assertIn("CREATE TABLE", script)
        self.assertEqual(script.count("INSERT INTO"), 2)
        self.assertIn("Lean checked the generated queue-safety theorem.", script)
        self.assertIn("Hugging Face is rate-limiting requests. Try again shortly.", script)
        self.assertIn("test-model", script)

        connection = sqlite3.connect(self.directory / "generations.sqlite")
        try:
            rows = connection.execute(
                "SELECT status, ok, http_status, llm_ms, lean_ms, elapsed_ms FROM generation_runs ORDER BY id"
            ).fetchall()
        finally:
            connection.close()
        self.assertEqual(rows[0], ("certified", 1, 200, 120, 340, 500))
        self.assertEqual(rows[1], ("error", 0, 503, None, None, None))

    def test_generate_proof_records_a_certified_run(self) -> None:
        previous_runs = os.environ.get("STORMPROOF_RUNS_DIR")
        os.environ["STORMPROOF_RUNS_DIR"] = str(self.directory)

        async def proof(_topology_source: str) -> str:
            return "decide"

        try:
            with (
                patch("stormproof.llm.propose_proof", proof),
                patch(
                    "stormproof.lean_runner.run_lean",
                    return_value=(True, "'topo_safe' depends on axioms: [propext]"),
                ),
            ):
                response = asyncio.run(generate_proof(_document()))
        finally:
            if previous_runs is None:
                os.environ.pop("STORMPROOF_RUNS_DIR", None)
            else:
                os.environ["STORMPROOF_RUNS_DIR"] = previous_runs

        self.assertEqual(response.record_id, 1)
        self.assertEqual(response.status, "certified")
        script = (self.directory / "generations.sql").read_text(encoding="utf-8")
        self.assertIn("CREATE TABLE", script)
        self.assertIn("INSERT INTO", script)
        self.assertIn("decide", script)
        connection = sqlite3.connect(self.directory / "generations.sqlite")
        try:
            llm_ms, lean_ms, elapsed_ms = connection.execute(
                "SELECT llm_ms, lean_ms, elapsed_ms FROM generation_runs"
            ).fetchone()
        finally:
            connection.close()
        self.assertGreaterEqual(llm_ms, 0)
        self.assertGreaterEqual(lean_ms, 0)
        self.assertGreaterEqual(elapsed_ms, 0)

    def test_provider_failure_is_recorded_outside_the_repository(self) -> None:
        previous_runs = os.environ.get("STORMPROOF_RUNS_DIR")
        os.environ["STORMPROOF_RUNS_DIR"] = str(self.directory)
        client = TestClient(app)
        payload = {
            "spouts": [{"id": "sentences", "interval_ms": 100}],
            "bolts": [{"id": "split", "processing_time_ms": 50, "threads": 1, "queue_capacity": 10}],
            "edges": [{"id": "sentences-split", "source": "sentences", "target": "split"}],
        }
        try:
            with patch("stormproof.routes.generate_proof", side_effect=LLMError("provider down")):
                response = client.post("/generate", json=payload)
        finally:
            client.close()
            if previous_runs is None:
                os.environ.pop("STORMPROOF_RUNS_DIR", None)
            else:
                os.environ["STORMPROOF_RUNS_DIR"] = previous_runs

        self.assertEqual(response.status_code, 503)
        script = (self.directory / "generations.sql").read_text(encoding="utf-8")
        self.assertIn("CREATE TABLE", script)
        self.assertIn("INSERT INTO", script)
        self.assertIn("provider down", script)

    def test_rejected_topology_is_not_recorded(self) -> None:
        previous_runs = os.environ.get("STORMPROOF_RUNS_DIR")
        os.environ["STORMPROOF_RUNS_DIR"] = str(self.directory)
        client = TestClient(app)
        payload = {
            "spouts": [{"id": "sentences", "interval_ms": 100}],
            "bolts": [
                {"id": "alpha", "processing_time_ms": 50, "threads": 1, "queue_capacity": 10},
                {"id": "beta", "processing_time_ms": 40, "threads": 1, "queue_capacity": 10},
            ],
            "edges": [
                {"id": "in", "source": "sentences", "target": "alpha"},
                {"id": "forward", "source": "alpha", "target": "beta"},
                {"id": "back", "source": "beta", "target": "alpha"},
            ],
        }
        try:
            response = client.post("/generate", json=payload)
        finally:
            client.close()
            if previous_runs is None:
                os.environ.pop("STORMPROOF_RUNS_DIR", None)
            else:
                os.environ["STORMPROOF_RUNS_DIR"] = previous_runs

        self.assertEqual(response.status_code, 422)
        self.assertFalse((self.directory / "generations.sql").exists())


if __name__ == "__main__":
    unittest.main()
