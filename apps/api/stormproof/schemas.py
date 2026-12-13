from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


class SpoutSpec(BaseModel):
    model_config = ConfigDict(extra="forbid")

    id: str = Field(min_length=1)
    interval_ms: int = Field(ge=1)


class BoltSpec(BaseModel):
    model_config = ConfigDict(extra="forbid")

    id: str = Field(min_length=1)
    processing_time_ms: int = Field(ge=1)
    threads: int = Field(ge=1)
    queue_capacity: int = Field(ge=1)


class EdgeSpec(BaseModel):
    model_config = ConfigDict(extra="forbid")

    id: str = Field(min_length=1)
    source: str = Field(min_length=1)
    target: str = Field(min_length=1)


class TopologyDocument(BaseModel):
    """HTTP body for the topology check. Pydantic is the API contract."""

    model_config = ConfigDict(extra="forbid")

    spouts: list[SpoutSpec] = Field(min_length=1)
    bolts: list[BoltSpec] = Field(min_length=1)
    edges: list[EdgeSpec] = Field(min_length=1)


class CheckResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    status: Literal["certified", "open", "unsupported", "error"]
    message: str

    ok: bool
    lean_source: str
    output: str


class GenerateResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    status: Literal["certified", "unproved", "invalid"]
    message: str
    ok: bool
    proof: str
    lean_source: str
    output: str
    record_id: int | None = None


class CompileResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    lean_source: str


class ValidationIssue(BaseModel):
    model_config = ConfigDict(extra="forbid")

    kind: Literal["structural", "functional"]
    code: str
    message: str
    node_ids: list[str]


class ValidateResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    ok: bool
    issues: list[ValidationIssue]
