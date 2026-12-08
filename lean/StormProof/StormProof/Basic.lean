namespace StormProof

structure Spout where
  id : String
  interval : Nat

structure Bolt where
  id : String
  processingTime : Nat
  threads : Nat
  queueCapacity : Nat

structure Bundle where
  source : String
  targets : List String

structure Topology where
  spouts : List Spout
  bolts : List Bolt
  routing : List Bundle

/-- Runtime state for one spout in a multi-node topology. -/
structure SpoutRuntime where
  id : String
  clock : Nat

/-- Runtime state for one bolt in a multi-node topology. -/
structure BoltRuntime where
  id : String
  queue : Nat
  busy : List Nat

/-- Runtime state indexed by the topology's node identifiers. -/
structure TopologyState where
  time : Nat
  spouts : List SpoutRuntime
  bolts : List BoltRuntime

/-- Initial runtime state, with empty queues and idle processing threads. -/
def initialTopologyState (topology : Topology) : TopologyState :=
  { time := 0
    spouts := topology.spouts.map fun spout => { id := spout.id, clock := 0 }
    bolts := topology.bolts.map fun bolt => { id := bolt.id, queue := 0, busy := [] } }

/-- A routing choice sends a tuple from a source to one connected target. -/
def IsRoutingChoice (topology : Topology) (source target : String) : Prop :=
  ∃ bundle ∈ topology.routing, bundle.source = source ∧ target ∈ bundle.targets

/-- Every runtime bolt queue is within the configured capacity of its bolt. -/
def QueuesBounded (topology : Topology) (state : TopologyState) : Prop :=
  ∀ runtime ∈ state.bolts, ∃ bolt ∈ topology.bolts,
    bolt.id = runtime.id ∧ runtime.queue ≤ bolt.queueCapacity

/-- Goal shape for topology-specific queue safety proofs. -/
def TopologySafe (topology : Topology) (reachable : TopologyState → Prop) : Prop :=
  ∀ state, reachable state → QueuesBounded topology state

end StormProof
