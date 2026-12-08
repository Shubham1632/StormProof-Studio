import StormProof.Patterns

namespace StormProof

def singleSpout : Spout := { id := "spout", interval := 4 }

def singleBolt : Bolt := { id := "bolt", processingTime := 3, threads := 1, queueCapacity := 2 }

def singleExample : Topology where
  spouts := [singleSpout]
  bolts := [singleBolt]
  routing := [{ source := singleSpout.id, targets := [singleBolt.id] }]

theorem singleExample_queues_bounded : topologySafetyGoal singleExample := by
  refine fanout_certificate singleExample singleSpout [singleBolt] rfl rfl rfl (by simp) ?_ ?_
  · decide
  · intro b hb
    simp [List.mem_cons] at hb
    subst hb
    decide

theorem singleExample_certificate : SafeSingle singleExample := by
  refine single_bolt_certificate singleExample singleSpout singleBolt ?_ (by decide) (by decide)
  simp [singleExample, singleSpout, singleBolt, IsSingleBolt]

def splitLeft : Bolt := { id := "alpha", processingTime := 3, threads := 1, queueCapacity := 2 }

def splitRight : Bolt := { id := "beta", processingTime := 4, threads := 1, queueCapacity := 2 }

def splitExample : Topology where
  spouts := [singleSpout]
  bolts := [splitLeft, splitRight]
  routing := [{ source := singleSpout.id, targets := [splitLeft.id, splitRight.id] }]

theorem splitExample_queues_bounded : topologySafetyGoal splitExample := by
  refine split_certificate splitExample singleSpout splitLeft splitRight rfl rfl rfl ?_ ?_ ?_
  · decide
  · decide
  · decide

def gammaBolt : Bolt := { id := "gamma", processingTime := 2, threads := 2, queueCapacity := 1 }

def fanoutExample : Topology where
  spouts := [singleSpout]
  bolts := [splitLeft, splitRight, gammaBolt]
  routing := [{ source := singleSpout.id, targets := [splitLeft.id, splitRight.id, gammaBolt.id] }]

theorem fanoutExample_queues_bounded : topologySafetyGoal fanoutExample := by
  refine fanout_certificate fanoutExample singleSpout [splitLeft, splitRight, gammaBolt] rfl rfl rfl
    (by simp) ?_ ?_
  · decide
  · intro b hb
    simp [List.mem_cons] at hb
    rcases hb with rfl | rfl | rfl
    · decide
    · decide
    · decide

end StormProof
