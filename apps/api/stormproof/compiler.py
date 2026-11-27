"""JSON-free Lean emission.

This module does not import FastAPI, the verification runner, or Docker.
Callers map a validated document onto `TopologyIR` and receive a source string.
"""

from dataclasses import dataclass

LEAN_KEYWORDS = frozenset(
    {
        "abbrev",
        "and",
        "at",
        "attribute",
        "axiom",
        "break",
        "by",
        "catch",
        "class",
        "continue",
        "def",
        "do",
        "else",
        "end",
        "example",
        "export",
        "false",
        "finally",
        "for",
        "from",
        "fun",
        "have",
        "if",
        "import",
        "in",
        "inductive",
        "initialize",
        "instance",
        "let",
        "lemma",
        "match",
        "mutual",
        "namespace",
        "noncomputable",
        "not",
        "opaque",
        "open",
        "or",
        "partial",
        "private",
        "protected",
        "return",
        "section",
        "set_option",
        "show",
        "sorry",
        "structure",
        "theorem",
        "then",
        "throw",
        "true",
        "try",
        "universe",
        "unless",
        "unsafe",
        "variable",
        "where",
        "with",
    }
)

_GENERATED_NAMES = frozenset({"topo", "topo_spout", "topo_bolt"})


class IdentifierError(ValueError):
    """A topology id cannot be used as a Lean identifier."""


@dataclass(frozen=True)
class TopologyIR:
    spout_id: str
    bolt_id: str
    edge_source: str
    edge_target: str


def lean_name(raw_id: str) -> str:
    """Map a raw id to a Lean identifier, or reject it.

    Accepted names match ``[A-Za-z][A-Za-z0-9_]*`` and are not Lean keywords.
    """
    if not raw_id or not raw_id[0].isascii() or not raw_id[0].isalpha():
        raise IdentifierError(f"{raw_id!r} is not a Lean identifier")
    if not all(character.isascii() and (character.isalnum() or character == "_") for character in raw_id):
        raise IdentifierError(f"{raw_id!r} is not a Lean identifier")
    if raw_id in LEAN_KEYWORDS or raw_id in _GENERATED_NAMES:
        raise IdentifierError(f"{raw_id!r} is reserved in the generated Lean file")
    return raw_id


def lean_string(value: str) -> str:
    escaped = (
        value.replace("\\", "\\\\")
        .replace("\"", "\\\"")
        .replace("\n", "\\n")
        .replace("\r", "\\r")
    )
    return f"\"{escaped}\""


def emit(ir: TopologyIR) -> str:
    """Return Lean source for `ir`. The same IR always produces the same string."""
    spout = lean_name(ir.spout_id)
    bolt = lean_name(ir.bolt_id)
    if spout == bolt:
        raise IdentifierError("spout and bolt map to the same Lean name")

    spout_def = lean_string(ir.spout_id)
    bolt_def = lean_string(ir.bolt_id)
    spout_fact = lean_string(ir.edge_source)
    bolt_fact = lean_string(ir.edge_target)

    return (
        "import StormProof\n"
        "\n"
        f"def {spout} : String := {spout_def}\n"
        f"def {bolt} : String := {bolt_def}\n"
        "\n"
        "def topo : StormProof.Topology := {\n"
        f"  spout := {spout}\n"
        f"  bolt := {bolt}\n"
        "}\n"
        "\n"
        f"theorem topo_spout : topo.spout = {spout_fact} := rfl\n"
        f"theorem topo_bolt : topo.bolt = {bolt_fact} := rfl\n"
    )
