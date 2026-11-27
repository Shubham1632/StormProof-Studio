from fastapi import APIRouter, HTTPException

from stormproof.compiler import IdentifierError
from stormproof.lean_runner import TopologyShapeError, verify
from stormproof.schemas import CheckResponse, TopologyDocument

router = APIRouter()


@router.post("/check", response_model=CheckResponse)
def check_topology(document: TopologyDocument) -> CheckResponse:
    try:
        return verify(document)
    except (TopologyShapeError, IdentifierError) as exc:
        raise HTTPException(status_code=422, detail=str(exc)) from exc
