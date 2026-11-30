"""Turn a topology document into a canonical IR, or reject it."""

from stormproof.compiler.ir import BoltIR, BundleIR, RoutingMode, SpoutIR, TopologyIR
from stormproof.compiler.names import CompileError, lean_name
from stormproof.schemas import TopologyDocument


def _bolt_graph_has_cycle(bolts: set[str], adjacency: dict[str, list[str]]) -> bool:
    visiting: set[str] = set()
    visited: set[str] = set()

    def walk(node: str) -> bool:
        if node in visiting:
            return True
        if node in visited:
            return False
        visiting.add(node)
        for target in adjacency[node]:
            if target in bolts and walk(target):
                return True
        visiting.remove(node)
        visited.add(node)
        return False

    return any(walk(bolt) for bolt in bolts)


def _reachable_from_spouts(spout_ids: list[str], adjacency: dict[str, list[str]]) -> set[str]:
    reachable: set[str] = set()
    pending = list(spout_ids)
    while pending:
        node = pending.pop()
        if node in reachable:
            continue
        reachable.add(node)
        pending.extend(adjacency[node])
    return reachable


def to_ir(document: TopologyDocument) -> TopologyIR:
    """Validate `document` and return its canonical IR."""
    for raw_id in [spout.id for spout in document.spouts] + [bolt.id for bolt in document.bolts]:
        lean_name(raw_id)

    seen: set[str] = set()
    for raw_id in [spout.id for spout in document.spouts] + [bolt.id for bolt in document.bolts]:
        if raw_id in seen:
            raise CompileError(f"{raw_id} is used more than once")
        seen.add(raw_id)

    bolt_ids = {bolt.id for bolt in document.bolts}
    adjacency: dict[str, list[str]] = {node_id: [] for node_id in seen}
    seen_pairs: set[tuple[str, str]] = set()
    modes: dict[str, RoutingMode] = {}

    for edge in document.edges:
        if edge.source not in seen:
            raise CompileError(f"edge {edge.id} leaves unknown node {edge.source}")
        if edge.target not in seen:
            raise CompileError(f"edge {edge.id} enters unknown node {edge.target}")
        if edge.target not in bolt_ids:
            raise CompileError(f"edge {edge.id} must enter a bolt")
        if edge.source == edge.target:
            raise CompileError(f"edge {edge.id} connects a node to itself")
        pair = (edge.source, edge.target)
        if pair in seen_pairs:
            raise CompileError(f"duplicate edge from {edge.source} to {edge.target}")
        seen_pairs.add(pair)
        previous = modes.get(edge.source)
        if previous is not None and previous != edge.routing:
            raise CompileError(f"edges from {edge.source} must share one routing mode")
        modes[edge.source] = edge.routing
        adjacency[edge.source].append(edge.target)

    if _bolt_graph_has_cycle(bolt_ids, adjacency):
        raise CompileError("the bolt graph contains a cycle")

    for spout in document.spouts:
        if not adjacency[spout.id]:
            raise CompileError(f"{spout.id} has no outgoing edge")

    reachable = _reachable_from_spouts([spout.id for spout in document.spouts], adjacency)
    for bolt in document.bolts:
        if bolt.id not in reachable:
            raise CompileError(f"{bolt.id} is not reachable from a spout")

    spouts = tuple(
        sorted(
            (SpoutIR(id=spout.id, interval_ms=spout.interval_ms) for spout in document.spouts),
            key=lambda item: item.id,
        )
    )
    bolts = tuple(
        sorted(
            (
                BoltIR(
                    id=bolt.id,
                    processing_time_ms=bolt.processing_time_ms,
                    threads=bolt.threads,
                    queue_capacity=bolt.queue_capacity,
                )
                for bolt in document.bolts
            ),
            key=lambda item: item.id,
        )
    )
    routing = tuple(
        BundleIR(source=source, mode=modes[source], targets=tuple(sorted(adjacency[source])))
        for source in sorted(modes)
    )
    return TopologyIR(spouts=spouts, bolts=bolts, routing=routing)
