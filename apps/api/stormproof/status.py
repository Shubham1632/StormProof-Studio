"""Turn a Lean run into a status the web app can show.

Pure functions, no Docker: the runner calls `judge` with what Lean printed.
"""

import re
from typing import Literal

CheckStatus = Literal["certified", "open", "unsupported", "error"]

# Axioms a certified proof may rely on. Anything else, `sorryAx` included, fails the audit.
ALLOWED_AXIOMS = frozenset({"propext", "Classical.choice", "Quot.sound"})

_MARKER = re.compile(r"^-- stormproof-coverage: (\w+)", re.MULTILINE)
_AXIOMS = re.compile(r"depends on axioms: \[(.*?)\]", re.DOTALL)
_NO_AXIOMS = "does not depend on any axioms"


def coverage_of(source: str) -> str | None:
    match = _MARKER.search(source)
    return match.group(1) if match else None


def axioms_of(output: str) -> frozenset[str] | None:
    """The axioms `#print axioms` reported, or None if it printed nothing readable."""
    if _NO_AXIOMS in output:
        return frozenset()
    match = _AXIOMS.search(output)
    if match is None:
        return None
    names = [name.strip() for name in match.group(1).split(",") if name.strip()]
    return frozenset(names)


def judge(source: str, lean_ok: bool, output: str) -> tuple[CheckStatus, str]:
    """Return (status, message) for one Lean run of `source`."""
    if not lean_ok:
        return "error", "Lean did not accept the generated file."
    coverage = coverage_of(source)
    if coverage == "unsupported":
        return "unsupported", "The graph compiled, but no theorem covers this shape yet."
    if coverage == "open":
        return (
            "open",
            "The theorem does not apply to these numbers, so the goal is left open. "
            "This does not mean the topology is unsafe.",
        )
    if coverage != "certified":
        return "error", "The generated file does not say what it claims."
    axioms = axioms_of(output)
    if axioms is None:
        return "error", "The axiom audit printed nothing readable."
    extra = sorted(axioms - ALLOWED_AXIOMS)
    if extra:
        return "error", f"The proof relies on unexpected axioms: {', '.join(extra)}."
    if "declaration uses" in output:
        return "error", "Lean reported an incomplete declaration, so it is not a certificate."
    return "certified", "Lean checked the safety theorem for this topology."
