from fastapi import APIRouter, HTTPException

from stormproof.compiler import CompileError, compile as compile_topology
from stormproof.lean_runner import verify
from stormproof.schemas import CheckResponse, CompileResponse, TopologyDocument

router = APIRouter()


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
