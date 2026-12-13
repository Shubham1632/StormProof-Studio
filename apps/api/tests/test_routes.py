import os
import tempfile
import unittest
from unittest.mock import patch

from fastapi.testclient import TestClient

from stormproof.compiler import compile as compile_topology
from stormproof.main import app
from stormproof.schemas import BoltSpec, EdgeSpec, SpoutSpec, TopologyDocument


class CompileRouteTests(unittest.TestCase):
    def setUp(self) -> None:
        self.runs_dir = tempfile.TemporaryDirectory()
        self.previous_runs_dir = os.environ.get("STORMPROOF_RUNS_DIR")
        os.environ["STORMPROOF_RUNS_DIR"] = self.runs_dir.name
        self.client = TestClient(app)
        self.seed_payload = {
            "spouts": [{"id": "sentences", "interval_ms": 100}],
            "bolts": [{"id": "split", "processing_time_ms": 50, "threads": 1, "queue_capacity": 10}],
            "edges": [{"id": "sentences-split", "source": "sentences", "target": "split"}],
        }

    def tearDown(self) -> None:
        self.client.close()
        if self.previous_runs_dir is None:
            os.environ.pop("STORMPROOF_RUNS_DIR", None)
        else:
            os.environ["STORMPROOF_RUNS_DIR"] = self.previous_runs_dir
        self.runs_dir.cleanup()

    def test_seed_topology_returns_instance_without_running_lean(self) -> None:
        document = TopologyDocument(
            spouts=[SpoutSpec(id="sentences", interval_ms=100)],
            bolts=[BoltSpec(id="split", processing_time_ms=50, threads=1, queue_capacity=10)],
            edges=[EdgeSpec(id="sentences-split", source="sentences", target="split")],
        )
        with patch("stormproof.routes.verify", side_effect=AssertionError("Lean runner must not be used")):
            response = self.client.post("/compile", json=self.seed_payload)
        self.assertEqual(response.status_code, 200)
        source = response.json()["lean_source"]
        self.assertEqual(source, compile_topology(document))
        self.assertIn("import StormProof", source)
        self.assertIn("def topo : StormProof.Topology :=", source)
        self.assertNotIn("theorem", source)
        self.assertNotIn("stormproof-coverage", source)

    def test_cycle_is_rejected_by_compile_without_running_lean(self) -> None:
        with patch("stormproof.routes.verify", side_effect=AssertionError("Lean runner must not be used")):
            response = self.client.post("/compile", json=self._cycle_payload())
        self.assertEqual(response.status_code, 422)
        self.assertIn("cycle", response.json()["detail"])

    def test_cycle_is_reported_by_validate_with_both_bolts(self) -> None:
        with patch("stormproof.routes.verify", side_effect=AssertionError("Lean runner must not be used")):
            response = self.client.post("/validate", json=self._cycle_payload())
        self.assertEqual(response.status_code, 200)
        body = response.json()
        self.assertFalse(body["ok"])
        self.assertEqual(len(body["issues"]), 1)
        issue = body["issues"][0]
        self.assertEqual(issue["kind"], "structural")
        self.assertIn("cycle", issue["message"])
        self.assertEqual(issue["node_ids"], ["alpha", "beta"])

    def test_overloaded_bolt_is_a_functional_issue(self) -> None:
        payload = {
            "spouts": [{"id": "sentences", "interval_ms": 10}],
            "bolts": [{"id": "split", "processing_time_ms": 40, "threads": 1, "queue_capacity": 1}],
            "edges": [{"id": "sentences-split", "source": "sentences", "target": "split"}],
        }
        response = self.client.post("/validate", json=payload)
        self.assertEqual(response.status_code, 200)
        body = response.json()
        self.assertFalse(body["ok"])
        self.assertEqual(body["issues"][0]["kind"], "functional")
        self.assertEqual(body["issues"][0]["node_ids"], ["split"])

    def test_seed_topology_validates(self) -> None:
        response = self.client.post("/validate", json=self.seed_payload)
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json(), {"ok": True, "issues": []})

    def _cycle_payload(self) -> dict[str, list[dict[str, object]]]:
        return {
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


if __name__ == "__main__":
    unittest.main()
