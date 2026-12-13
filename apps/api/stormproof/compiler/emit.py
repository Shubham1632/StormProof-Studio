"""Emit Lean source from a canonical topology IR."""

from stormproof.compiler.coverage import classify
from stormproof.compiler.ir import BoltIR, BundleIR, SpoutIR, TopologyIR
from stormproof.compiler.names import lean_string

COVERAGE_MARKER = "-- stormproof-coverage:"

# The statement that follows `topo_spec`, by coverage.
_GOALS = {
    "certified": (
        "\n"
        "theorem topo_safe : StormProof.SafeSingle topo :=\n"
        "  StormProof.single_bolt_certificate topo _ _ ⟨rfl, rfl, rfl⟩ (by decide) (by decide)\n"
        "\n"
        "#print axioms topo_safe\n"
    ),
    "open": (
        "\n"
        "theorem topo_safe : StormProof.topologySafetyGoal topo := by\n"
        "  sorry\n"
    ),
    "unsupported": "",
}


def _spout_term(spout: SpoutIR) -> str:
    return f"{{ id := {lean_string(spout.id)}, interval := {spout.interval_ms} }}"


def _bolt_term(bolt: BoltIR) -> str:
    return (
        f"{{ id := {lean_string(bolt.id)}, processingTime := {bolt.processing_time_ms}, "
        f"threads := {bolt.threads}, queueCapacity := {bolt.queue_capacity} }}"
    )


def _bundle_term(bundle: BundleIR) -> str:
    targets = ", ".join(lean_string(target) for target in bundle.targets)
    return f"{{ source := {lean_string(bundle.source)}, targets := [{targets}] }}"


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


def emit_instance(ir: TopologyIR) -> str:
    """Return the Lean topology instance for `ir`, with no theorem."""
    return (
        "import StormProof\n\n"
        "open StormProof\n\n"
        f"def topo : StormProof.Topology := {structure_term(ir)}\n"
    )


def emit(ir: TopologyIR) -> str:
    """Return Lean source for `ir`. The same IR always produces the same string.

    The first line records which statement the file claims (see `classify`),
    so the runner can tell "certified" from "left open" without parsing Lean.
    """
    body = structure_term(ir)
    coverage = classify(ir)
    return (
        f"{COVERAGE_MARKER} {coverage}\n"
        "import StormProof\n"
        "\n"
        f"def topo : StormProof.Topology := {body}\n"
        "\n"
        f"theorem topo_spec : topo = {body} := rfl\n"
        f"{_GOALS[coverage]}"
    )
