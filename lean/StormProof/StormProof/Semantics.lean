import StormProof.Basic

namespace StormProof

/-! ### State of each part

One tick is one millisecond: `Spout.interval` and `Bolt.processingTime`
(both in ms) are used directly as numbers of ticks. -/

/-- State of the spout: ticks since its last emission. -/
structure SpoutState where
  clock : Nat

/-- State of the bolt: queue length (not clamped) and the remaining ticks
    of every busy thread. -/
structure BoltState where
  queue : Nat
  busy  : List Nat

/-- State of the whole system: global time plus the state of each part. -/
structure State where
  t     : Nat
  spout : SpoutState
  bolt  : BoltState

def init : State := { t := 0, spout := ⟨0⟩, bolt := ⟨0, []⟩ }

/-- Safe: the bolt queue does not exceed its capacity. -/
def isSafe (b : Bolt) (s : State) : Prop := s.bolt.queue ≤ b.queueCapacity

/-! ### Behaviour -/

/-- One tick for the busy threads: a thread with at most one tick left
    finishes, the others count down by one. -/
def age (l : List Nat) : List Nat :=
  l.filterMap (fun r => if r ≤ 1 then none else some (r - 1))

/-- Next state of the spout: its clock resets when it fires. -/
def spoutStep (sp : Spout) (s : SpoutState) : SpoutState :=
  if s.clock + 1 ≥ sp.interval then ⟨0⟩ else ⟨s.clock + 1⟩

/-- Number of tuples the spout emits in this tick. -/
def emitted (sp : Spout) (s : SpoutState) : Nat :=
  if s.clock + 1 ≥ sp.interval then 1 else 0

/-- Next state of the bolt, given the number of arriving tuples. -/
def boltStep (b : Bolt) (arrivals : Nat) (s : BoltState) : BoltState :=
  let aged  := age s.busy
  let free  := b.threads - aged.length
  let q     := s.queue + arrivals
  let taken := min free q
  { queue := q - taken
    busy  := aged ++ List.replicate taken b.processingTime }

/-- One clock tick of the whole system: the spout's output feeds the bolt. -/
def step (sp : Spout) (b : Bolt) (s : State) : State :=
  { t     := s.t + 1
    spout := spoutStep sp s.spout
    bolt  := boltStep b (emitted sp s.spout) s.bolt }

/-! ### Multi-node tick semantics -/

/-- Number of tuples completed by a bolt during this tick. -/
def completed (runtime : BoltRuntime) : Nat :=
  (runtime.busy.filter (fun remaining => remaining ≤ 1)).length

/-- Number of tuples emitted by a spout during this tick. -/
def topologyEmitted (spout : Spout) (runtime : SpoutRuntime) : Nat :=
  if runtime.clock + 1 ≥ spout.interval then 1 else 0

/-- Available output tuples for a node, before choosing their routes. -/
def outputCount (topology : Topology) (state : TopologyState) (source : String) : Nat :=
  let spoutCount := match topology.spouts.find? (fun spout => spout.id == source) with
    | none => 0
    | some spout => match state.spouts.find? (fun runtime => runtime.id == source) with
      | none => 0
      | some runtime => topologyEmitted spout runtime
  let boltCount := match state.bolts.find? (fun runtime => runtime.id == source) with
    | none => 0
    | some runtime => completed runtime
  spoutCount + boltCount

def routedFrom (deliveries : List (String × String)) (source : String) : Nat :=
  (deliveries.filter (fun delivery => delivery.1 == source)).length

/-- Count all tuples routed to one target in a tick. -/
def arrivalsAt (deliveries : List (String × String)) (target : String) : Nat :=
  (deliveries.filter (fun delivery => delivery.2 == target)).length

def nextSpoutRuntime (spout : Spout) (runtime : SpoutRuntime) : SpoutRuntime :=
  { runtime with clock := if runtime.clock + 1 ≥ spout.interval then 0 else runtime.clock + 1 }

def nextBoltRuntime (bolt : Bolt) (arrivals : Nat) (runtime : BoltRuntime) : BoltRuntime :=
  let next := boltStep bolt arrivals { queue := runtime.queue, busy := runtime.busy }
  { runtime with queue := next.queue, busy := next.busy }

/-- State produced by a tick with the given nondeterministic route choices. -/
def topologyTick (topology : Topology) (state : TopologyState)
    (deliveries : List (String × String)) : TopologyState :=
  { time := state.time + 1
    spouts := state.spouts.map fun runtime =>
      match topology.spouts.find? (fun spout => spout.id == runtime.id) with
      | none => runtime
      | some spout => nextSpoutRuntime spout runtime
    bolts := state.bolts.map fun runtime =>
      match topology.bolts.find? (fun bolt => bolt.id == runtime.id) with
      | none => runtime
      | some bolt => nextBoltRuntime bolt (arrivalsAt deliveries runtime.id) runtime }

/-- One tick is valid when every produced tuple takes exactly one connected edge.
    Nodes without outgoing edges consume their completed tuples. -/
inductive TopologyStep (topology : Topology) : TopologyState → TopologyState → Prop
  | tick {state : TopologyState} {deliveries : List (String × String)}
      (routes_valid : ∀ delivery ∈ deliveries,
        IsRoutingChoice topology delivery.1 delivery.2)
      (route_counts : ∀ source,
        source ∈ topology.spouts.map Spout.id ∨ source ∈ topology.bolts.map Bolt.id →
        routedFrom deliveries source =
          if (topology.routing.any fun bundle => bundle.source == source && !bundle.targets.isEmpty)
          then outputCount topology state source else 0) :
      TopologyStep topology state (topologyTick topology state deliveries)

inductive TopologyReachable (topology : Topology) : TopologyState → Prop
  | start : TopologyReachable topology (initialTopologyState topology)
  | tick {before after : TopologyState} :
      TopologyReachable topology before → TopologyStep topology before after →
      TopologyReachable topology after

inductive Reachable (sp : Spout) (b : Bolt) : State → Prop
  | start : Reachable sp b init
  | tick {s : State} : Reachable sp b s → Reachable sp b (step sp b s)

end StormProof
