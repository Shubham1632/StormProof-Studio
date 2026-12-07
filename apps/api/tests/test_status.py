import unittest

from stormproof.status import axioms_of, judge

CERTIFIED = "-- stormproof-coverage: certified\nimport StormProof\n"
OPEN = "-- stormproof-coverage: open\nimport StormProof\n"
UNSUPPORTED = "-- stormproof-coverage: unsupported\nimport StormProof\n"
GOOD_AXIOMS = "'topo_safe' depends on axioms: [propext, Quot.sound]"


class StatusTests(unittest.TestCase):
    def test_certified_needs_a_clean_axiom_audit(self) -> None:
        status, _ = judge(CERTIFIED, True, GOOD_AXIOMS)
        self.assertEqual(status, "certified")

    def test_no_axioms_at_all_is_fine(self) -> None:
        status, _ = judge(CERTIFIED, True, "'topo_safe' does not depend on any axioms")
        self.assertEqual(status, "certified")

    def test_sorry_axiom_is_an_error(self) -> None:
        status, message = judge(CERTIFIED, True, "'topo_safe' depends on axioms: [propext, sorryAx]")
        self.assertEqual(status, "error")
        self.assertIn("sorryAx", message)

    def test_sorry_warning_is_an_error(self) -> None:
        output = "Check.lean:3:8: warning: declaration uses `sorry`\n" + GOOD_AXIOMS
        status, _ = judge(CERTIFIED, True, output)
        self.assertEqual(status, "error")

    def test_missing_audit_output_is_an_error(self) -> None:
        status, _ = judge(CERTIFIED, True, "")
        self.assertEqual(status, "error")

    def test_open_goal_is_not_called_unsafe(self) -> None:
        status, message = judge(OPEN, True, "Check.lean:3:8: warning: declaration uses `sorry`")
        self.assertEqual(status, "open")
        self.assertIn("does not mean the topology is unsafe", message)

    def test_unsupported_shape(self) -> None:
        status, _ = judge(UNSUPPORTED, True, "")
        self.assertEqual(status, "unsupported")

    def test_lean_failure_is_always_an_error(self) -> None:
        for source in (CERTIFIED, OPEN, UNSUPPORTED):
            status, _ = judge(source, False, "error")
            self.assertEqual(status, "error")

    def test_missing_marker_is_an_error(self) -> None:
        status, _ = judge("import StormProof\n", True, GOOD_AXIOMS)
        self.assertEqual(status, "error")

    def test_axiom_list_may_wrap_lines(self) -> None:
        self.assertEqual(
            axioms_of("'t' depends on axioms: [propext,\n  Classical.choice,\n  Quot.sound]"),
            frozenset({"propext", "Classical.choice", "Quot.sound"}),
        )


if __name__ == "__main__":
    unittest.main()
