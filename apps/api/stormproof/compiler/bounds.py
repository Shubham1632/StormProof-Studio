"""Integer pre-filter for bolts already guaranteed to overload.

Silence is not a proof. A bolt is reported only when its worst-case arrival
rate is strictly above its service rate, or one tick can leave more tuples
waiting than its queue can hold. Lean remains the real check.
"""

import math

from stormproof.compiler.ir import BoltIR, TopologyIR
from stormproof.compiler.issues import Issue

Rate = tuple[int, int]


def _reduce(count: int, period: int) -> Rate:
    divisor = math.gcd(count, period)
    return count // divisor, period // divisor


def _add(left: Rate, right: Rate) -> Rate:
    period = math.lcm(left[1], right[1])
    count = left[0] * (period // left[1]) + right[0] * (period // right[1])
    return _reduce(count, period)


def _min_rate(left: Rate, right: Rate) -> Rate:
    if left[0] * right[1] <= right[0] * left[1]:
        return left
    return right


def _rate_exceeds(arrival: Rate, bolt: BoltIR) -> bool:
    return arrival[0] * bolt.processing_time_ms > bolt.threads * arrival[1]


def _bolt_order(ir: TopologyIR) -> list[str]:
    bolt_ids = [bolt.id for bolt in ir.bolts]
    known = set(bolt_ids)
    outgoing: dict[str, list[str]] = {bolt_id: [] for bolt_id in bolt_ids}
    incoming = {bolt_id: 0 for bolt_id in bolt_ids}
    for bundle in ir.routing:
        if bundle.source not in known:
            continue
        for target in bundle.targets:
            if target not in known:
                continue
            outgoing[bundle.source].append(target)
            incoming[target] += 1

    ready = sorted(bolt_id for bolt_id, degree in incoming.items() if degree == 0)
    order: list[str] = []
    while ready:
        node = ready.pop(0)
        order.append(node)
        for target in outgoing[node]:
            incoming[target] -= 1
            if incoming[target] == 0:
                ready.append(target)
        ready.sort()
    return order


def _predecessors(ir: TopologyIR) -> dict[str, list[str]]:
    incoming: dict[str, list[str]] = {bolt.id: [] for bolt in ir.bolts}
    for bundle in ir.routing:
        for target in bundle.targets:
            if target in incoming:
                incoming[target].append(bundle.source)
    return incoming


def _queue_issue(bolt: BoltIR, rate_exceeds: bool, waiting: int) -> Issue:
    capacity = bolt.queue_capacity
    if rate_exceeds and waiting > capacity:
        message = (
            f"{bolt.id} receives tuples faster than it can process them, "
            f"and one tick can leave {waiting} waiting, above its capacity of {capacity}"
        )
    elif rate_exceeds:
        message = (
            f"{bolt.id} receives tuples faster than it can process them, "
            f"so its queue grows above its capacity of {capacity}"
        )
    else:
        message = f"{bolt.id} queue can reach {waiting}, above its capacity of {capacity}"
    return Issue("functional", "queue_bound", message, (bolt.id,))


def check_queue_bounds(ir: TopologyIR) -> list[Issue]:
    """Bolts forced to overload by arrival rate or by one same-tick burst.

    Each target is charged the full output of a source, not a share of it.
    A bolt forwards the minimum of its worst-case arrival rate and its
    service rate. Spouts that share a tick are every direct spout predecessor,
    because every clock starts at 0.
    """
    spout_ids = {spout.id for spout in ir.spouts}
    bolt_by_id = {bolt.id: bolt for bolt in ir.bolts}
    predecessors = _predecessors(ir)
    output: dict[str, Rate] = {spout.id: _reduce(1, spout.interval_ms) for spout in ir.spouts}
    issues: list[Issue] = []

    for bolt_id in _bolt_order(ir):
        bolt = bolt_by_id[bolt_id]
        arrival: Rate = (0, 1)
        burst = 0
        for source in predecessors[bolt_id]:
            arrival = _add(arrival, output[source])
            if source in spout_ids:
                burst += 1
            else:
                burst += bolt_by_id[source].threads

        waiting = burst - bolt.threads
        rate_exceeds = _rate_exceeds(arrival, bolt)
        output[bolt_id] = _min_rate(arrival, _reduce(bolt.threads, bolt.processing_time_ms))
        if rate_exceeds or waiting > bolt.queue_capacity:
            issues.append(_queue_issue(bolt, rate_exceeds, waiting))

    return sorted(issues, key=lambda issue: issue.node_ids)
