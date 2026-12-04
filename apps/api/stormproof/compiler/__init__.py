"""Compile a topology document to Lean source.

This package does not import FastAPI, the verification runner, or Docker.
Callers pass a validated document and receive a source string.
"""

from stormproof.compiler.bounds import check_queue_bounds
from stormproof.compiler.emit import emit, emit_instance
from stormproof.compiler.ir import TopologyIR
from stormproof.compiler.issues import Issue
from stormproof.compiler.names import CompileError, IdentifierError
from stormproof.compiler.validate import structural_issues, to_ir
from stormproof.schemas import TopologyDocument

__all__ = [
    "CompileError",
    "IdentifierError",
    "Issue",
    "TopologyIR",
    "check_queue_bounds",
    "compile",
    "emit",
    "emit_instance",
    "structural_issues",
    "to_ir",
    "validate_topology",
]


def compile(document: TopologyDocument) -> str:
    """Return the Lean instance for `document`. The same topology always produces the same string."""
    return emit_instance(to_ir(document))


def validate_topology(document: TopologyDocument) -> list[Issue]:
    """Structural issues, or queue-bound issues when the graph is well formed."""
    issues = structural_issues(document)
    if issues:
        return issues
    return check_queue_bounds(to_ir(document))
