namespace StormProof

inductive Routing where
  | choice
  | broadcast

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
  mode : Routing
  targets : List String

structure Topology where
  spouts : List Spout
  bolts : List Bolt
  routing : List Bundle

end StormProof
