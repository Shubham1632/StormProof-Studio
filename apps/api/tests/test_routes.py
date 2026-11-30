import unittest
from unittest.mock import patch

from fastapi.testclient import TestClient

from stormproof.compiler import compile as compile_topology
from stormproof.main import app
from stormproof.schemas import BoltSpec, EdgeSpec, SpoutSpec, TopologyDocument


class CompileRouteTests(unittest.TestCase):
    def setUp(self) -> None:
        self.client = TestClient(app)
        self.seed_payload = {
            "spouts": [{"id": "sentences", "interval_ms": 100}],
            "bolts": [{"id": "split", "processing_time_ms": 50, "threads": 1, "queue_capacity": 10}],
            "edges": [{"id": "sentences-split", "source": "sentences", "target": "split", "routing": "choice"}],
        }

    def tearDown(self) -> None:
        self.client.close()

    def test_seed_topology_returns_compiler_source_without_running_lean(self) -> None:
        document = TopologyDocument(
            spouts=[SpoutSpec(id="sentences", interval_ms=100)],
            bolts=[BoltSpec(id="split", processing_time_ms=50, threads=1, queue_capacity=10)],
            edges=[EdgeSpec(id="sentences-split", source="sentences", target="split", routing="choice")],
        )
        with patch("stormproof.routes.verify", side_effect=AssertionError("Lean runner must not be used")):
            response = self.client.post("/compile", json=self.seed_payload)
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json(), {"lean_source": compile_topology(document)})

    def test_cycle_returns_compiler_rejection_without_running_lean(self) -> None:
        payload = {
            "spouts": [{"id": "sentences", "interval_ms": 100}],
            "bolts": [
                {"id": "alpha", "processing_time_ms": 50, "threads": 1, "queue_capacity": 10},
                {"id": "beta", "processing_time_ms": 40, "threads": 1, "queue_capacity": 10},
            ],
            "edges": [
                {"id": "in", "source": "sentences", "target": "alpha", "routing": "choice"},
                {"id": "forward", "source": "alpha", "target": "beta", "routing": "choice"},
                {"id": "back", "source": "beta", "target": "alpha", "routing": "choice"},
            ],
        }
        with patch("stormproof.routes.verify", side_effect=AssertionError("Lean runner must not be used")):
            response = self.client.post("/compile", json=payload)
        self.assertEqual(response.status_code, 422)
        self.assertIn("cycle", response.json()["detail"])
        self.assertNotIn("Docker", response.json()["detail"])


if __name__ == "__main__":
    unittest.main()
