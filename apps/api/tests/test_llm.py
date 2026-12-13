import json
import unittest
from unittest.mock import patch
from urllib.request import Request

from stormproof.llm import (
    LLMError,
    _PROOF_SYSTEM_MESSAGE,
    _clean_proof,
    _library_context,
    _normalize_tactic_layout,
    _request_proof,
)


class _ProofResponse:
    def __enter__(self) -> "_ProofResponse":
        return self

    def __exit__(self, exc_type: object, exc: object, traceback: object) -> bool:
        return False

    def read(self) -> bytes:
        return json.dumps({"choices": [{"message": {"content": "decide"}}]}).encode("utf-8")


class ProofInstructionTests(unittest.TestCase):
    def test_library_context_labels_examples_as_proofs_to_imitate(self) -> None:
        context = _library_context()
        header, _, body = context.partition("### lean/StormProof/StormProof/Examples.lean")
        self.assertIn("### lean/StormProof/StormProof/Patterns.lean", header)
        self.assertTrue(body.startswith("\nWorked proofs to imitate."))
        self.assertIn("singleExample", body)
        self.assertIn("splitExample", body)
        self.assertIn("fanoutExample", body)
        self.assertIn("rcases hb with rfl | rfl | rfl", body)
        self.assertIn("subst hb", body)

    def test_request_sends_decide_instruction_without_calling_the_provider(self) -> None:
        captured: list[dict[str, object]] = []

        def fake_urlopen(request: Request, timeout: float | None = None) -> _ProofResponse:
            del timeout
            assert request.data is not None
            captured.append(json.loads(request.data.decode("utf-8")))
            return _ProofResponse()

        with patch("stormproof.llm.urlopen", fake_urlopen):
            proof = _request_proof("token", "model", "def topo := ()", "library-body")

        self.assertEqual(proof, "decide")
        self.assertEqual(len(captured), 1)
        messages = captured[0]["messages"]
        assert isinstance(messages, list)
        system = messages[0]["content"]
        user = messages[1]["content"]
        self.assertEqual(system, _PROOF_SYSTEM_MESSAGE)
        self.assertIn("library-body", user)
        self.assertIn("fanout_certificate", system)
        self.assertIn("split_certificate", system)
        self.assertIn("1 ≤ b.threads ∧ b.processingTime ≤ sp.interval", system)
        self.assertIn("`decide` may take the conjunction directly", system)
        self.assertIn("{ id := ..., processingTime := 50, ... }.processingTime", system)
        self.assertIn("`constructor <;> omega` is the failure mode to avoid", system)
        self.assertIn("Do not mention `singleExample`, `splitExample`, `fanoutExample`", system)
        self.assertIn("Never use `sorry`", system)
        self.assertIn("Do not indent `intro`, `simp`, `cases`, or `decide`", system)


class TacticLayoutTests(unittest.TestCase):
    def test_indented_intro_is_pulled_out_of_apply(self) -> None:
        proof = "\n".join([
            "apply StormProof.fanout_certificate topo sp bolts rfl rfl rfl (by simp) (by decide)",
            "  intro b hb",
            "  simp [List.mem_cons] at hb",
            "  cases hb with",
            "  | inl h => subst h; decide",
            "  | inr h => subst h; decide",
        ])
        normalized = _normalize_tactic_layout(proof)
        self.assertEqual(
            normalized,
            "\n".join([
                "apply StormProof.fanout_certificate topo sp bolts rfl rfl rfl (by simp) (by decide)",
                "intro b hb",
                "simp [List.mem_cons] at hb",
                "cases hb with",
                "  | inl h => subst h; decide",
                "  | inr h => subst h; decide",
            ]),
        )

    def test_bullet_body_stays_indented(self) -> None:
        proof = "\n".join([
            "refine StormProof.fanout_certificate topo sp [b] rfl rfl rfl (by simp) ?_ ?_",
            "· decide",
            "· intro b hb",
            "  simp [List.mem_cons] at hb",
            "  subst hb",
            "  decide",
        ])
        self.assertEqual(_normalize_tactic_layout(proof), proof)

    def test_nested_by_keeps_its_body(self) -> None:
        proof = "\n".join([
            "have h : True := by",
            "  intro b hb",
            "  simp at hb",
            "exact h",
        ])
        self.assertEqual(_normalize_tactic_layout(proof), proof)

    def test_deeper_bullet_is_aligned_with_refine(self) -> None:
        proof = "\n".join([
            "refine foo ?_ ?_",
            "  · intro b hb",
            "    simp [List.mem_cons] at hb",
        ])
        self.assertEqual(
            _normalize_tactic_layout(proof),
            "\n".join([
                "refine foo ?_ ?_",
                "· intro b hb",
                "  simp [List.mem_cons] at hb",
            ]),
        )

    def test_clean_proof_strips_the_fence_and_fixes_layout(self) -> None:
        raw = "```lean\nby\n  apply foo\n    intro b hb\n    simp [List.mem_cons] at hb\n```"
        self.assertEqual(
            _clean_proof(raw),
            "\n".join([
                "  apply foo",
                "  intro b hb",
                "  simp [List.mem_cons] at hb",
            ]),
        )

    def test_empty_proof_is_rejected(self) -> None:
        with self.assertRaises(LLMError):
            _clean_proof("```lean\n```")


if __name__ == "__main__":
    unittest.main()
