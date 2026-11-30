"""Canonical topology intermediate representation.

Lists on a `TopologyIR` are already sorted. Edge ids are not part of the IR.
"""

from dataclasses import dataclass
from typing import Literal


RoutingMode = Literal["choice", "broadcast"]


@dataclass(frozen=True)
class SpoutIR:
    id: str
    interval_ms: int


@dataclass(frozen=True)
class BoltIR:
    id: str
    processing_time_ms: int
    threads: int
    queue_capacity: int


@dataclass(frozen=True)
class BundleIR:
    source: str
    mode: RoutingMode
    targets: tuple[str, ...]


@dataclass(frozen=True)
class TopologyIR:
    spouts: tuple[SpoutIR, ...]
    bolts: tuple[BoltIR, ...]
    routing: tuple[BundleIR, ...]
