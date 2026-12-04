from fastapi import APIRouter, HTTPException

from stormproof.compiler import CompileError, Issue, compile as compile_topology, validate_topology
from stormproof.lean_runner import verify
from stormproof.schemas import (
    CheckResponse,
    CompileResponse,
    TopologyDocument,
    ValidateResponse,
    ValidationIssue,
)

router = APIRouter()


def _issue_response(issues: list[Issue]) -> list[ValidationIssue]:
    return [
        ValidationIssue(kind=issue.kind, code=issue.code, message=issue.message, node_ids=list(issue.node_ids))
        for issue in issues
    ]


@router.post("/validate", response_model=ValidateResponse)
def validate_document(document: TopologyDocument) -> ValidateResponse:
    issues = validate_topology(document)
    return ValidateResponse(ok=not issues, issues=_issue_response(issues))


@router.post("/compile", response_model=CompileResponse)
def compile_document(document: TopologyDocument) -> CompileResponse:
    try:
        return CompileResponse(lean_source=compile_topology(document))
    except CompileError as exc:
        raise HTTPException(status_code=422, detail=str(exc)) from exc


@router.post("/check", response_model=CheckResponse)
def check_topology(document: TopologyDocument) -> CheckResponse:
    try:
        return verify(document)
    except CompileError as exc:
        raise HTTPException(status_code=422, detail=str(exc)) from exc
