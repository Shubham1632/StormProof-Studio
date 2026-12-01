"""Decide which Lean statement a topology can be checked against."""

from typing import Literal

from stormproof.compiler.ir import TopologyIR

Coverage = Literal["certified", "open", "unsupported"]


def classify(ir: TopologyIR) -> Coverage:
    """Return how far the Lean library covers `ir`.

    - `unsupported`: not one spout feeding one bolt. No theorem exists yet.
    - `open`: one spout feeding one bolt, but the side conditions of the
      library theorem do not hold. The goal is stated and left open.
    - `certified`: one spout feeding one bolt, and the side conditions hold
      (at least one thread, processing time at most the spout interval).
      Lean still checks all of this; this only chooses the statement to emit.
    """
    if len(ir.spouts) != 1 or len(ir.bolts) != 1 or len(ir.routing) != 1:
        return "unsupported"
    spout, bolt, bundle = ir.spouts[0], ir.bolts[0], ir.routing[0]
    if bundle.source != spout.id or bundle.targets != (bolt.id,):
        return "unsupported"
    if bolt.threads >= 1 and bolt.processing_time_ms <= spout.interval_ms:
        return "certified"
    return "open"
