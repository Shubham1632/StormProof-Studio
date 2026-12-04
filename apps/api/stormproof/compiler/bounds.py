"""Exhaustive queue-bound search for a canonical topology."""

from collections import deque
from itertools import product

from stormproof.compiler.ir import BoltIR, TopologyIR
from stormproof.compiler.issues import Issue

STATE_LIMIT = 200_000

Clocks = tuple[int, ...]
Queues = tuple[int, ...]
Busy = tuple[tuple[int, ...], ...]
State = tuple[Clocks, Queues, Busy]
Overflow = tuple[str, int, int]

_LIMIT = Issue(
    "structural",
    "exploration_limit",
    "Validation did not finish because the state space is too large.",
)


def _bolt_step(bolt: BoltIR, aged: tuple[int, ...], queue: int, arrivals: int) -> tuple[int, tuple[int, ...]]:
    free = bolt.threads - len(aged)
    if free < 0:
        free = 0
    pending = queue + arrivals
    taken = min(free, pending)
    started = (bolt.processing_time_ms,) * taken
    return pending - taken, tuple(sorted(aged + started))


def _age(busy: tuple[int, ...]) -> tuple[tuple[int, ...], int]:
    aged = tuple(sorted(remaining - 1 for remaining in busy if remaining > 1))
    finished = sum(1 for remaining in busy if remaining <= 1)
    return aged, finished


def _deliveries(
    emissions: list[str],
    choices: dict[str, tuple[str, ...]],
    bolt_index: dict[str, int],
    bolt_count: int,
) -> list[list[int]]:
    if not emissions:
        return [[0] * bolt_count]
    routes = [choices.get(source, ()) or (None,) for source in emissions]
    deliveries: list[list[int]] = []
    for combo in product(*routes):
        arrivals = [0] * bolt_count
        for target in combo:
            if target is None:
                continue
            arrivals[bolt_index[target]] += 1
        deliveries.append(arrivals)
    return deliveries


def check_queue_bounds(ir: TopologyIR) -> list[Issue]:
    """Bolts whose queue can exceed capacity under some routing choices.

    The search is every reachable state of the simplified Storm step. A tuple
    from a source with several targets is delivered to one target, and each
    combination is explored. A finishing thread emits one tuple.
    """
    choices = {bundle.source: bundle.targets for bundle in ir.routing}
    bolt_index = {bolt.id: index for index, bolt in enumerate(ir.bolts)}
    initial: State = (
        tuple(0 for _ in ir.spouts),
        tuple(0 for _ in ir.bolts),
        tuple(() for _ in ir.bolts),
    )
    seen: set[State] = {initial}
    pending: deque[State] = deque([initial])
    found: dict[str, Issue] = {}

    while pending:
        clocks, queues, busy = pending.popleft()
        emissions: list[str] = []
        new_clocks: list[int] = []
        for index, spout in enumerate(ir.spouts):
            clock = clocks[index]
            if clock + 1 >= spout.interval_ms:
                emissions.append(spout.id)
                new_clocks.append(0)
            else:
                new_clocks.append(clock + 1)

        aged_busy: list[tuple[int, ...]] = []
        for index, bolt in enumerate(ir.bolts):
            aged, finished = _age(busy[index])
            aged_busy.append(aged)
            emissions.extend([bolt.id] * finished)

        clock_tuple = tuple(new_clocks)
        for arrivals in _deliveries(emissions, choices, bolt_index, len(ir.bolts)):
            new_queues: list[int] = []
            new_busy: list[tuple[int, ...]] = []
            overflows: list[Overflow] = []
            for index, bolt in enumerate(ir.bolts):
                queue, next_busy = _bolt_step(bolt, aged_busy[index], queues[index], arrivals[index])
                if queue > bolt.queue_capacity:
                    overflows.append((bolt.id, queue, bolt.queue_capacity))
                new_queues.append(queue)
                new_busy.append(next_busy)

            for bolt_id, reached, capacity in overflows:
                if bolt_id in found:
                    continue
                found[bolt_id] = Issue(
                    "functional",
                    "queue_bound",
                    f"{bolt_id} queue can reach {reached}, above its capacity of {capacity}",
                    (bolt_id,),
                )
            if overflows:
                continue

            next_state: State = (clock_tuple, tuple(new_queues), tuple(new_busy))
            if next_state in seen:
                continue
            if len(seen) >= STATE_LIMIT:
                return [_LIMIT]
            seen.add(next_state)
            pending.append(next_state)

    return [found[bolt_id] for bolt_id in sorted(found)]
