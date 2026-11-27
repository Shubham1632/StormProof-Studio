import unittest

from stormproof.compiler import IdentifierError, TopologyIR, emit
from stormproof.lean_runner import TopologyShapeError, to_ir
from stormproof.schemas import EdgeRef, NodeRef, TopologyDocument


LINEAR = TopologyIR(
    spout_id="sentences",
    bolt_id="split",
    edge_source="sentences",
    edge_target="split",
)


class CompilerTests(unittest.TestCase):
    def test_emit_is_deterministic_and_uses_the_edge(self) -> None:
        first = emit(LINEAR)
        second = emit(LINEAR)
        self.assertEqual(first, second)
        self.assertIn('theorem topo_spout : topo.spout = "sentences" := rfl', first)
        self.assertIn('theorem topo_bolt : topo.bolt = "split" := rfl', first)
        self.assertIn("def sentences : String := \"sentences\"", first)
        self.assertNotIn("sorry", first)

    def test_keyword_and_unsafe_ids_are_rejected(self) -> None:
        with self.assertRaises(IdentifierError):
            emit(TopologyIR("def", "split", "def", "split"))
        with self.assertRaises(IdentifierError):
            emit(TopologyIR("split-bolt", "other", "split-bolt", "other"))

    def test_shape_mapping(self) -> None:
        document = TopologyDocument(
            spouts=[NodeRef(id="sentences")],
            bolts=[NodeRef(id="split")],
            edges=[EdgeRef(id="sentences-split", source="sentences", target="split")],
        )
        self.assertEqual(to_ir(document), LINEAR)
        with self.assertRaises(TopologyShapeError):
            to_ir(
                TopologyDocument(
                    spouts=[NodeRef(id="sentences"), NodeRef(id="other")],
                    bolts=[NodeRef(id="split")],
                    edges=[EdgeRef(id="e", source="sentences", target="split")],
                )
            )


if __name__ == "__main__":
    unittest.main()
