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
                    "split queue can reach 2, above its capacity of 1",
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
        self.assertTrue(all(issue.kind == "functional" for issue in issues))

    def test_chain_stays_within_capacity(self) -> None:
        ir = to_ir(
            document(
                [("sentences", 10)],
                [("alpha", 5, 1, 2), ("beta", 5, 1, 2)],
                [("in", "sentences", "alpha"), ("on", "alpha", "beta")],
            )
        )
        self.assertEqual(check_queue_bounds(ir), [])


if __name__ == "__main__":
    unittest.main()
