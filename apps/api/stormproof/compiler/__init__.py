"""Compile a topology document to Lean source.

This package does not import FastAPI, the verification runner, or Docker.
Callers pass a validated document and receive a source string.
"""

from stormproof.compiler.emit import emit
from stormproof.compiler.ir import TopologyIR
from stormproof.compiler.names import CompileError, IdentifierError
from stormproof.compiler.validate import to_ir
from stormproof.schemas import TopologyDocument

__all__ = [
    "CompileError",
    "IdentifierError",
    "TopologyIR",
    "compile",
    "emit",
    "to_ir",
]


def compile(document: TopologyDocument) -> str:
    """Return Lean source for `document`. The same topology always produces the same string."""
    return emit(to_ir(document))
