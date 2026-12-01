import unittest
from typing import Literal

from stormproof.compiler import CompileError, IdentifierError, compile as compile_topology
from stormproof.schemas import BoltSpec, EdgeSpec, SpoutSpec, TopologyDocument

Routing = Literal["choice", "broadcast"]


def document(
    spouts: list[tuple[str, int]],
    bolts: list[tuple[str, int, int, int]],
    edges: list[tuple[str, str, str, Routing]],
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
        edges=[
            EdgeSpec(id=edge_id, source=source, target=target, routing=routing)
            for edge_id, source, target, routing in edges
        ],
    )


SEED = document(
    [("sentences", 100)],
    [("split", 50, 1, 10)],
    [("sentences-split", "sentences", "split", "choice")],
)


class CompilerTests(unittest.TestCase):
    def test_seed_graph_is_deterministic_and_records_configuration(self) -> None:
        first = compile_topology(SEED)
        second = compile_topology(SEED)
        self.assertEqual(first, second)
        self.assertIn('def topo : StormProof.Topology :=', first)
        self.assertIn('theorem topo_spec : topo = ', first)
        self.assertIn('{ id := "sentences", interval := 100 }', first)
        self.assertIn(
            '{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }',
            first,
        )
        self.assertIn(
            '{ source := "sentences", mode := StormProof.Routing.choice, targets := ["split"] }',
            first,
        )
        self.assertNotIn("sorry", first)
        self.assertEqual(first.count("interval := 100"), 2)

    def test_list_order_does_not_change_the_source(self) -> None:
        shuffled = document(
            [("other", 20), ("sentences", 100)],
            [("zeta", 5, 2, 4), ("split", 50, 1, 10)],
            [
                ("zeta-split", "zeta", "split", "broadcast"),
                ("other-split", "other", "split", "broadcast"),
                ("sentences-zeta", "sentences", "zeta", "choice"),
                ("sentences-split", "sentences", "split", "choice"),
            ],
        )
        ordered = document(
            [("sentences", 100), ("other", 20)],
            [("split", 50, 1, 10), ("zeta", 5, 2, 4)],
            [
                ("sentences-split", "sentences", "split", "choice"),
                ("sentences-zeta", "sentences", "zeta", "choice"),
                ("other-split", "other", "split", "broadcast"),
                ("zeta-split", "zeta", "split", "broadcast"),
            ],
        )
        self.assertEqual(compile_topology(shuffled), compile_topology(ordered))

    def test_fan_out_targets_are_sorted_under_one_mode(self) -> None:
        source = compile_topology(
            document(
                [("sentences", 100)],
                [("beta", 50, 1, 10), ("alpha", 40, 2, 8)],
                [
                    ("to-beta", "sentences", "beta", "choice"),
                    ("to-alpha", "sentences", "alpha", "choice"),
                ],
            )
        )
        self.assertIn(
            '{ source := "sentences", mode := StormProof.Routing.choice, targets := ["alpha", "beta"] }',
            source,
        )
        self.assertEqual(source.count("mode :="), 2)

    def test_keyword_and_unsafe_ids_are_rejected(self) -> None:
        with self.assertRaises(IdentifierError):
            compile_topology(document([("def", 100)], [("split", 50, 1, 10)], [("e", "def", "split", "choice")]))
        with self.assertRaises(IdentifierError):
            compile_topology(
                document([("split-bolt", 100)], [("other", 50, 1, 10)], [("e", "split-bolt", "other", "choice")])
            )
        with self.assertRaises(CompileError):
            compile_topology(document([("topo", 100)], [("split", 50, 1, 10)], [("e", "topo", "split", "choice")]))

    def test_edge_into_a_spout_is_rejected(self) -> None:
        with self.assertRaises(CompileError) as raised:
            compile_topology(
                document(
                    [("sentences", 100)],
                    [("split", 50, 1, 10)],
                    [("back", "split", "sentences", "choice")],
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
                        ("in", "sentences", "alpha", "choice"),
                        ("forward", "alpha", "beta", "choice"),
                        ("back", "beta", "alpha", "choice"),
                    ],
                )
            )
        self.assertIn("cycle", str(raised.exception))

    def test_mixed_routing_is_rejected(self) -> None:
        with self.assertRaises(CompileError) as raised:
            compile_topology(
                document(
                    [("sentences", 100)],
                    [("alpha", 50, 1, 10), ("beta", 40, 1, 10)],
                    [
                        ("to-alpha", "sentences", "alpha", "choice"),
                        ("to-beta", "sentences", "beta", "broadcast"),
                    ],
                )
            )
        self.assertIn("share one routing mode", str(raised.exception))

    def test_unreachable_bolt_is_rejected(self) -> None:
        with self.assertRaises(CompileError) as raised:
            compile_topology(
                document(
                    [("sentences", 100)],
                    [("split", 50, 1, 10), ("orphan", 40, 1, 10)],
                    [("sentences-split", "sentences", "split", "choice")],
                )
            )
        self.assertIn("orphan is not reachable from a spout", str(raised.exception))

    # --- coverage: which statement the generated file claims ---

    def test_seed_claims_the_safety_theorem(self) -> None:
        source = compile_topology(SEED)
        self.assertTrue(source.startswith("-- stormproof-coverage: certified\n"))
        self.assertIn("theorem topo_safe : StormProof.SafeSingle topo :=", source)
        self.assertIn("single_bolt_certificate topo _ _", source)
        self.assertIn("#print axioms topo_safe", source)

    def test_slow_bolt_leaves_the_goal_open(self) -> None:
        source = compile_topology(
            document(
                [("sentences", 100)],
                [("split", 150, 1, 10)],
                [("sentences-split", "sentences", "split", "choice")],
            )
        )
        self.assertTrue(source.startswith("-- stormproof-coverage: open\n"))
        self.assertIn("sorry", source)
        self.assertNotIn("#print axioms", source)

    def test_processing_time_equal_to_interval_is_certified(self) -> None:
        source = compile_topology(
            document(
                [("sentences", 100)],
                [("split", 100, 1, 10)],
                [("sentences-split", "sentences", "split", "choice")],
            )
        )
        self.assertTrue(source.startswith("-- stormproof-coverage: certified\n"))

    def test_other_shapes_state_no_goal(self) -> None:
        fan_out = compile_topology(
            document(
                [("sentences", 100)],
                [("beta", 50, 1, 10), ("alpha", 40, 2, 8)],
                [
                    ("to-beta", "sentences", "beta", "choice"),
                    ("to-alpha", "sentences", "alpha", "choice"),
                ],
            )
        )
        self.assertTrue(fan_out.startswith("-- stormproof-coverage: unsupported\n"))
        self.assertNotIn("topo_safe", fan_out)
        self.assertNotIn("sorry", fan_out)


if __name__ == "__main__":
    unittest.main()
