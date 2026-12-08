import StormProof

open StormProof

def slowBolt : Bolt := { id := "b", processingTime := 5, threads := 1, queueCapacity := 1 }

def fastSpout : Spout := { id := "s", interval := 1 }

def unsafeSingle : Topology where
  spouts := [fastSpout]
  bolts := [slowBolt]
  routing := [{ source := fastSpout.id, targets := [slowBolt.id] }]

theorem bogus : SafeSingle unsafeSingle :=
  single_bolt_certificate unsafeSingle fastSpout slowBolt
    (by simp [unsafeSingle, fastSpout, slowBolt, IsSingleBolt]) (by decide) (by decide)
