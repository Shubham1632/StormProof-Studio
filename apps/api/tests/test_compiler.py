import unittest
from stormproof.compiler import CompileError, IdentifierError, compile as compile_topology, emit, to_ir
from stormproof.schemas import BoltSpec, EdgeSpec, SpoutSpec, TopologyDocument

def document(
    spouts: list[tuple[str, int]],
    bolts: list[tuple[str, int, int, int]],
    edges: list[tuple[str, str, str]],
) -> TopologyDocument:
    return TopologyDocument(
        spouts=[SpoutSpec(id=spout_id, interval_ms=interval) for spout_id, interval in spouts],
        bolts=[
            BoltSpec(
                id=bolt_id,
                processing_time_ms=processing_time,
                threads=threads,
                queue_capacity=capacity,
            )
            for bolt_id, processing_time, threads, capacity in bolts
        ],
        edges=[EdgeSpec(id=edge_id, source=source, target=target) for edge_id, source, target in edges],
    )


SEED = document(
    [("sentences", 100)],
    [("split", 50, 1, 10)],
    [("sentences-split", "sentences", "split")],
)


class CompilerTests(unittest.TestCase):
    def test_seed_graph_is_deterministic_and_records_configuration(self) -> None:
        first = compile_topology(SEED)
        second = compile_topology(SEED)
        self.assertEqual(first, second)
        self.assertTrue(first.startswith("import StormProof\n"))
        self.assertIn("open StormProof\n", first)
        self.assertIn('def topo : StormProof.Topology :=', first)
        self.assertNotIn("theorem", first)
        self.assertNotIn("stormproof-coverage", first)
        self.assertIn('{ id := "sentences", interval := 100 }', first)
        self.assertIn(
            '{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }',
            first,
        )
        self.assertIn(
            '{ source := "sentences", targets := ["split"] }',
            first,
        )
        self.assertNotIn("sorry", first)
        self.assertEqual(first.count("interval := 100"), 1)

    def test_list_order_does_not_change_the_source(self) -> None:
        shuffled = document(
            [("other", 20), ("sentences", 100)],
            [("zeta", 5, 2, 4), ("split", 50, 1, 10)],
            [
                ("zeta-split", "zeta", "split"),
                ("other-split", "other", "split"),
                ("sentences-zeta", "sentences", "zeta"),
                ("sentences-split", "sentences", "split"),
            ],
        )
        ordered = document(
            [("sentences", 100), ("other", 20)],
            [("split", 50, 1, 10), ("zeta", 5, 2, 4)],
            [
                ("sentences-split", "sentences", "split"),
                ("sentences-zeta", "sentences", "zeta"),
                ("other-split", "other", "split"),
                ("zeta-split", "zeta", "split"),
            ],
        )
        self.assertEqual(compile_topology(shuffled), compile_topology(ordered))

    def test_fan_out_targets_are_sorted_under_one_bundle(self) -> None:
        source = compile_topology(
            document(
                [("sentences", 100)],
                [("beta", 50, 1, 10), ("alpha", 40, 2, 8)],
                [
                    ("to-beta", "sentences", "beta"),
                    ("to-alpha", "sentences", "alpha"),
                ],
            )
        )
        self.assertIn(
            '{ source := "sentences", targets := ["alpha", "beta"] }',
            source,
        )
        self.assertNotIn("mode :=", source)

    def test_keyword_and_unsafe_ids_are_rejected(self) -> None:
        with self.assertRaises(IdentifierError):
            compile_topology(document([("def", 100)], [("split", 50, 1, 10)], [("e", "def", "split")]))
        with self.assertRaises(IdentifierError):
            compile_topology(
                document([("split-bolt", 100)], [("other", 50, 1, 10)], [("e", "split-bolt", "other")])
            )
        with self.assertRaises(CompileError):
            compile_topology(document([("topo", 100)], [("split", 50, 1, 10)], [("e", "topo", "split")]))

    def test_edge_into_a_spout_is_rejected(self) -> None:
        with self.assertRaises(CompileError) as raised:
            compile_topology(
                document(
                    [("sentences", 100)],
                    [("split", 50, 1, 10)],
                    [("back", "split", "sentences")],
                )
            )
        self.assertIn("must enter a bolt", str(raised.exception))

    def test_cycle_is_rejected(self) -> None:
        with self.assertRaises(CompileError) as raised:
            compile_topology(
                document(
                    [("sentences", 100)],
                    [("alpha", 50, 1, 10), ("beta", 40, 1, 10)],
                    [
                        ("in", "sentences", "alpha"),
                        ("forward", "alpha", "beta"),
                        ("back", "beta", "alpha"),
                    ],
                )
            )
        self.assertIn("cycle", str(raised.exception))

    def test_unreachable_bolt_is_rejected(self) -> None:
        with self.assertRaises(CompileError) as raised:
            compile_topology(
                document(
                    [("sentences", 100)],
                    [("split", 50, 1, 10), ("orphan", 40, 1, 10)],
                    [("sentences-split", "sentences", "split")],
                )
            )
        self.assertIn("orphan is not reachable from a spout", str(raised.exception))

    # --- coverage: which statement the generated file claims ---

    def test_seed_claims_the_safety_theorem(self) -> None:
        source = emit(to_ir(SEED))
        self.assertTrue(source.startswith("-- stormproof-coverage: certified\n"))
        self.assertIn("theorem topo_safe : StormProof.SafeSingle topo :=", source)
        self.assertIn("single_bolt_certificate topo _ _", source)
        self.assertIn("#print axioms topo_safe", source)

    def test_slow_bolt_leaves_the_goal_open(self) -> None:
        source = emit(to_ir(document(
            [("sentences", 100)],
            [("split", 150, 1, 10)],
            [("sentences-split", "sentences", "split")],
        )))
        self.assertTrue(source.startswith("-- stormproof-coverage: open\n"))
        self.assertIn("sorry", source)
        self.assertNotIn("#print axioms", source)

    def test_processing_time_equal_to_interval_is_certified(self) -> None:
        source = emit(to_ir(document(
            [("sentences", 100)],
            [("split", 100, 1, 10)],
            [("sentences-split", "sentences", "split")],
        )))
        self.assertTrue(source.startswith("-- stormproof-coverage: certified\n"))

    def test_other_shapes_get_an_open_topology_safety_goal(self) -> None:
        fan_out = emit(to_ir(
            document(
                [("sentences", 100)],
                [("beta", 50, 1, 10), ("alpha", 40, 2, 8)],
                [
                    ("to-beta", "sentences", "beta"),
                    ("to-alpha", "sentences", "alpha"),
                ],
            )
        ))
        self.assertTrue(fan_out.startswith("-- stormproof-coverage: open\n"))
        self.assertIn("StormProof.topologySafetyGoal topo", fan_out)
        self.assertIn("sorry", fan_out)


if __name__ == "__main__":
    unittest.main()
