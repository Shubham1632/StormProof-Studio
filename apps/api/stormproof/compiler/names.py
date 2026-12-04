"""Lean identifier checks and string literals for generated source."""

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

_GENERATED_NAMES = frozenset({"topo", "topo_spec"})


class CompileError(ValueError):
    """The document cannot be compiled."""


class IdentifierError(CompileError):
    """A topology id cannot be used as a Lean identifier."""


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
        .replace('"', '\\"')
        .replace("\n", "\\n")
        .replace("\r", "\\r")
    )
    return f'"{escaped}"'
