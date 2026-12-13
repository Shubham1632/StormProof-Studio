import unittest

from stormproof.llm import LLMError, _clean_proof, _normalize_tactic_layout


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
