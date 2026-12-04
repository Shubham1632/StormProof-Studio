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

inductive Reachable (sp : Spout) (b : Bolt) : State → Prop
  | start : Reachable sp b init
  | tick {s : State} : Reachable sp b s → Reachable sp b (step sp b s)

end StormProof
