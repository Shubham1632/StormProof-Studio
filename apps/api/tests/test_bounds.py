import unittest

from stormproof.compiler import check_queue_bounds, to_ir
from stormproof.compiler.issues import Issue
from tests.test_compiler import document


class QueueBoundTests(unittest.TestCase):
    def test_safe_single_bolt_has_no_issues(self) -> None:
        ir = to_ir(document([("sentences", 100)], [("split", 50, 1, 10)], [("e", "sentences", "split")]))
        self.assertEqual(check_queue_bounds(ir), [])

    def test_overloaded_single_bolt_names_that_bolt(self) -> None:
        ir = to_ir(document([("sentences", 10)], [("split", 40, 1, 1)], [("e", "sentences", "split")]))
        issues = check_queue_bounds(ir)
        self.assertEqual(
            issues,
            [
                Issue(
                    "functional",
                    "queue_bound",
                    "split receives tuples faster than it can process them, so its queue grows above its capacity of 1",
                    ("split",),
                )
            ],
        )

    def test_fan_out_reports_only_the_slow_bolt(self) -> None:
        ir = to_ir(
            document(
                [("sentences", 10)],
                [("fast", 5, 1, 2), ("slow", 40, 1, 1)],
                [("to-fast", "sentences", "fast"), ("to-slow", "sentences", "slow")],
            )
        )
        issues = check_queue_bounds(ir)
        self.assertEqual([issue.node_ids for issue in issues], [("slow",)])
        self.assertTrue(all(issue.kind == "functional" and issue.code == "queue_bound" for issue in issues))

    def test_chain_stays_within_capacity(self) -> None:
        ir = to_ir(
            document(
                [("sentences", 10)],
                [("alpha", 5, 1, 2), ("beta", 5, 1, 2)],
                [("in", "sentences", "alpha"), ("on", "alpha", "beta")],
            )
        )
        self.assertEqual(check_queue_bounds(ir), [])

    def test_adversarial_fan_out_charges_each_target_the_full_rate(self) -> None:
        ir = to_ir(
            document(
                [("sentences", 10)],
                [("alpha", 15, 1, 10), ("beta", 15, 1, 10)],
                [("to-alpha", "sentences", "alpha"), ("to-beta", "sentences", "beta")],
            )
        )
        issues = check_queue_bounds(ir)
        self.assertEqual(
            issues,
            [
                Issue(
                    "functional",
                    "queue_bound",
                    "alpha receives tuples faster than it can process them, so its queue grows above its capacity of 10",
                    ("alpha",),
                ),
                Issue(
                    "functional",
                    "queue_bound",
                    "beta receives tuples faster than it can process them, so its queue grows above its capacity of 10",
                    ("beta",),
                ),
            ],
        )

    def test_same_tick_burst_over_capacity_with_a_safe_rate(self) -> None:
        ir = to_ir(
            document(
                [("a", 40), ("b", 40), ("c", 40)],
                [("merge", 10, 1, 1)],
                [("a-merge", "a", "merge"), ("b-merge", "b", "merge"), ("c-merge", "c", "merge")],
            )
        )
        self.assertEqual(
            check_queue_bounds(ir),
            [
                Issue(
                    "functional",
                    "queue_bound",
                    "merge queue can reach 2, above its capacity of 1",
                    ("merge",),
                )
            ],
        )

    def test_burst_that_fills_capacity_is_kept(self) -> None:
        ir = to_ir(
            document(
                [("a", 50), ("b", 50)],
                [("merge", 10, 1, 1)],
                [("a-merge", "a", "merge"), ("b-merge", "b", "merge")],
            )
        )
        self.assertEqual(check_queue_bounds(ir), [])

    def test_fast_bolt_behind_a_slow_bolt_is_not_rejected(self) -> None:
        ir = to_ir(
            document(
                [("sentences", 10)],
                [("slow", 50, 1, 10), ("fast", 40, 1, 1)],
                [("in", "sentences", "slow"), ("on", "slow", "fast")],
            )
        )
        issues = check_queue_bounds(ir)
        self.assertEqual([issue.node_ids for issue in issues], [("slow",)])
        self.assertEqual(
            issues[0].message,
            "slow receives tuples faster than it can process them, so its queue grows above its capacity of 10",
        )

    def test_equal_rate_is_not_rejected(self) -> None:
        ir = to_ir(document([("sentences", 10)], [("split", 10, 1, 1)], [("e", "sentences", "split")]))
        self.assertEqual(check_queue_bounds(ir), [])


if __name__ == "__main__":
    unittest.main()
