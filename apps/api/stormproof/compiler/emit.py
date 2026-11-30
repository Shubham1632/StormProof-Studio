"""Emit Lean source from a canonical topology IR."""

from stormproof.compiler.ir import BoltIR, BundleIR, SpoutIR, TopologyIR
from stormproof.compiler.names import lean_string


def _spout_term(spout: SpoutIR) -> str:
    return f"{{ id := {lean_string(spout.id)}, interval := {spout.interval_ms} }}"


def _bolt_term(bolt: BoltIR) -> str:
    return (
        f"{{ id := {lean_string(bolt.id)}, processingTime := {bolt.processing_time_ms}, "
        f"threads := {bolt.threads}, queueCapacity := {bolt.queue_capacity} }}"
    )


def _bundle_term(bundle: BundleIR) -> str:
    targets = ", ".join(lean_string(target) for target in bundle.targets)
    mode = f"StormProof.Routing.{bundle.mode}"
    return f"{{ source := {lean_string(bundle.source)}, mode := {mode}, targets := [{targets}] }}"


def _term_list(items: list[str]) -> str:
    if not items:
        return "[]"
    inner = ",\n    ".join(items)
    return f"[\n    {inner}\n  ]"


def structure_term(ir: TopologyIR) -> str:
    """Return the Lean structure literal for `ir`."""
    spouts = _term_list([_spout_term(spout) for spout in ir.spouts])
    bolts = _term_list([_bolt_term(bolt) for bolt in ir.bolts])
    routing = _term_list([_bundle_term(bundle) for bundle in ir.routing])
    return f"{{\n  spouts := {spouts},\n  bolts := {bolts},\n  routing := {routing}\n}}"


def emit(ir: TopologyIR) -> str:
    """Return Lean source for `ir`. The same IR always produces the same string."""
    body = structure_term(ir)
    return (
        "import StormProof\n"
        "\n"
        f"def topo : StormProof.Topology := {body}\n"
        "\n"
        f"theorem topo_spec : topo = {body} := rfl\n"
    )
