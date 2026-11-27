from pydantic import BaseModel, ConfigDict, Field


class NodeRef(BaseModel):
    model_config = ConfigDict(extra="forbid")

    id: str = Field(min_length=1)


class EdgeRef(BaseModel):
    model_config = ConfigDict(extra="forbid")

    id: str = Field(min_length=1)
    source: str = Field(min_length=1)
    target: str = Field(min_length=1)


class TopologyDocument(BaseModel):
    """HTTP body for the setup check. Pydantic is the API contract."""

    model_config = ConfigDict(extra="forbid")

    spouts: list[NodeRef] = Field(min_length=1)
    bolts: list[NodeRef] = Field(min_length=1)
    edges: list[EdgeRef] = Field(min_length=1)


class CheckResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    ok: bool
    lean_source: str
    output: str
