"""Issues reported by structural and queue-bound validation."""

from dataclasses import dataclass
from typing import Literal

IssueKind = Literal["structural", "functional"]


@dataclass(frozen=True)
class Issue:
    kind: IssueKind
    code: str
    message: str
    node_ids: tuple[str, ...] = ()
