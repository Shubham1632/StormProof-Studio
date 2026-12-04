"""Turn a topology document into a canonical IR, or collect structural issues."""

from stormproof.compiler.ir import BoltIR, BundleIR, SpoutIR, TopologyIR
from stormproof.compiler.issues import Issue
from stormproof.compiler.names import CompileError, IdentifierError, lean_name
from stormproof.schemas import TopologyDocument


def _bolt_cycle(bolts: set[str], adjacency: dict[str, list[str]]) -> list[str] | None:
    visiting: list[str] = []
    visited: set[str] = set()

    def walk(node: str) -> list[str] | None:
        if node in visiting:
            return visiting[visiting.index(node):]
        if node in visited:
            return None
        visiting.append(node)
        for target in adjacency.get(node, []):
            if target not in bolts:
                continue
            found = walk(target)
            if found is not None:
                return found
        visiting.pop()
        visited.add(node)
        return None

    for bolt in sorted(bolts):
        if bolt in visited:
            continue
        found = walk(bolt)
        if found is not None:
            return found
    return None


def _reachable_from_spouts(spout_ids: list[str], adjacency: dict[str, list[str]]) -> set[str]:
    reachable: set[str] = set()
    pending = list(spout_ids)
    while pending:
        node = pending.pop()
        if node in reachable:
            continue
        reachable.add(node)
        pending.extend(adjacency.get(node, []))
    return reachable


def structural_issues(document: TopologyDocument) -> list[Issue]:
    """Every structural problem in `document`, including ones after the first."""
    issues: list[Issue] = []
    node_ids = [spout.id for spout in document.spouts] + [bolt.id for bolt in document.bolts]

    for raw_id in node_ids:
        try:
            lean_name(raw_id)
        except IdentifierError as exc:
            issues.append(Issue("structural", "identifier", str(exc), (raw_id,) if raw_id else ()))

    seen: set[str] = set()
    duplicates: set[str] = set()
    for raw_id in node_ids:
        if raw_id in seen:
            duplicates.add(raw_id)
        seen.add(raw_id)
    for raw_id in sorted(duplicates):
        issues.append(Issue("structural", "duplicate_id", f"{raw_id} is used more than once", (raw_id,)))

    bolt_ids = {bolt.id for bolt in document.bolts}
    known = set(node_ids)
    adjacency: dict[str, list[str]] = {node_id: [] for node_id in known}
    seen_pairs: set[tuple[str, str]] = set()

    for edge in document.edges:
        if edge.source not in known:
            issues.append(Issue("structural", "unknown_source", f"edge {edge.id} leaves unknown node {edge.source}"))
            continue
        if edge.target not in known:
            issues.append(
                Issue(
                    "structural",
                    "unknown_target",
                    f"edge {edge.id} enters unknown node {edge.target}",
                    (edge.source,),
                )
            )
            continue
        if edge.target not in bolt_ids:
            highlight = tuple(node for node in (edge.source, edge.target) if node in known)
            issues.append(Issue("structural", "edge_target", f"edge {edge.id} must enter a bolt", highlight))
            continue
        if edge.source == edge.target:
            issues.append(Issue("structural", "self_loop", f"edge {edge.id} connects a node to itself", (edge.source,)))
            continue
        pair = (edge.source, edge.target)
        if pair in seen_pairs:
            issues.append(
                Issue(
                    "structural",
                    "duplicate_edge",
                    f"duplicate edge from {edge.source} to {edge.target}",
                    (edge.source, edge.target),
                )
            )
            continue
        seen_pairs.add(pair)
        adjacency[edge.source].append(edge.target)

    cycle = _bolt_cycle(bolt_ids, adjacency)
    if cycle is not None:
        issues.append(Issue("structural", "cycle", "the bolt graph contains a cycle", tuple(cycle)))

    for spout in document.spouts:
        if not adjacency.get(spout.id):
            issues.append(Issue("structural", "spout_sink", f"{spout.id} has no outgoing edge", (spout.id,)))

    reachable = _reachable_from_spouts([spout.id for spout in document.spouts], adjacency)
    reported_unreachable: set[str] = set()
    for bolt in document.bolts:
        if bolt.id in reachable or bolt.id in reported_unreachable:
            continue
        reported_unreachable.add(bolt.id)
        issues.append(Issue("structural", "unreachable", f"{bolt.id} is not reachable from a spout", (bolt.id,)))

    return issues


def _topology_ir(document: TopologyDocument) -> TopologyIR:
    """Build the canonical IR. `document` has already passed `structural_issues`."""
    bolt_ids = {bolt.id for bolt in document.bolts}
    adjacency: dict[str, list[str]] = {
        node_id: [] for node_id in [spout.id for spout in document.spouts] + [bolt.id for bolt in document.bolts]
    }
    sources: set[str] = set()
    for edge in document.edges:
        sources.add(edge.source)
        adjacency[edge.source].append(edge.target)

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
        BundleIR(source=source, targets=tuple(sorted(adjacency[source])))
        for source in sorted(sources)
        if adjacency[source] and all(target in bolt_ids for target in adjacency[source])
    )
    return TopologyIR(spouts=spouts, bolts=bolts, routing=routing)


def to_ir(document: TopologyDocument) -> TopologyIR:
    """Validate `document` and return its canonical IR."""
    issues = structural_issues(document)
    if issues:
        first = issues[0]
        if first.code == "identifier":
            raise IdentifierError(first.message)
        raise CompileError(first.message)
    return _topology_ir(document)
