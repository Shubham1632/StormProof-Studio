import StormProof.Semantics

namespace StormProof

/-- Queue-safety proof goal for every state reachable under the multi-node
    transition relation. -/
def topologySafetyGoal (topology : Topology) : Prop :=
  TopologySafe topology (TopologyReachable topology)

/-! ### Facts about `age` -/

theorem age_length_le (l : List Nat) : (age l).length ≤ l.length := by
  unfold age
  exact List.length_filterMap_le _ _

theorem mem_age {l : List Nat} {r : Nat} (h : r ∈ age l) :
    ∃ r' ∈ l, 1 < r' ∧ r = r' - 1 := by
  unfold age at h
  rw [List.mem_filterMap] at h
  obtain ⟨r', hr', hfm⟩ := h
  by_cases h1 : r' ≤ 1
  · simp [h1] at hfm
  · simp [h1] at hfm
    exact ⟨r', hr', by omega, hfm.symm⟩

theorem age_eq_nil {l : List Nat} (h : ∀ r ∈ l, r ≤ 1) : age l = [] := by
  unfold age
  rw [List.filterMap_eq_nil_iff]
  intro r hr
  have h_le := h r hr
  simp [h_le]

/-! ### Invariant of the bolt, relative to the spout clock -/

def BoltInv (b : Bolt) (clock : Nat) (s : BoltState) : Prop :=
  s.queue = 0 ∧ s.busy.length ≤ b.threads ∧
  ∀ r ∈ s.busy, r + clock ≤ b.processingTime

theorem boltInv_init (b : Bolt) : BoltInv b 0 ⟨0, []⟩ := by
  refine ⟨rfl, ?_, ?_⟩ <;> simp

/-- On a tick that finishes every busy thread, `n` arrivals occupy `n` free threads. -/
theorem boltInv_arrive {b : Bolt} {gap clock n : Nat} {s : BoltState}
    (hn : n ≤ b.threads) (ht : b.processingTime ≤ gap) (hf : gap ≤ clock + 1)
    (h : BoltInv b clock s) : BoltInv b 0 (boltStep b n s) := by
  obtain ⟨hq, _, hrem⟩ := h
  have hfinish : age s.busy = [] :=
    age_eq_nil fun r hr => by
      have := hrem r hr
      omega
  have htake : min b.threads n = n := Nat.min_eq_right hn
  unfold boltStep
  simp [BoltInv, hfinish, hq, htake, List.length_replicate, hn]

/-- The spout fires: every old thread finishes, one is free for the tuple. -/
theorem boltInv_fire (sp : Spout) (b : Bolt) {clock : Nat} {s : BoltState}
    (h_thr : 1 ≤ b.threads) (h_time : b.processingTime ≤ sp.interval)
    (hf : clock + 1 ≥ sp.interval) (h : BoltInv b clock s) :
    BoltInv b 0 (boltStep b 1 s) := by
  obtain ⟨h_queue, _, h_rem⟩ := h
  have h_finish : age s.busy = [] :=
    age_eq_nil (fun r hr => by have := h_rem r hr; omega)
  have h_one : min b.threads 1 = 1 := Nat.min_eq_right h_thr
  unfold boltStep
  simp [BoltInv, h_finish, h_queue, h_one]
  exact h_thr

/-- No emission: the queue stays empty, remaining times shift by one. -/
theorem boltInv_nofire (b : Bolt) {clock : Nat} {s : BoltState}
    (h : BoltInv b clock s) : BoltInv b (clock + 1) (boltStep b 0 s) := by
  obtain ⟨h_queue, h_len, h_rem⟩ := h
  have h_len' : (age s.busy).length ≤ b.threads :=
    Nat.le_trans (age_length_le s.busy) h_len
  unfold boltStep
  simp [BoltInv, h_queue]
  refine ⟨h_len', ?_⟩
  intro r hr
  obtain ⟨r', hr', h_gt, rfl⟩ := mem_age hr
  have := h_rem r' hr'
  omega

/-! ### Invariant of the whole system -/

def Inv (b : Bolt) (s : State) : Prop := BoltInv b s.spout.clock s.bolt

theorem inv_init (b : Bolt) : Inv b init := boltInv_init b

theorem inv_step (sp : Spout) (b : Bolt) {s : State}
    (h_thr : 1 ≤ b.threads) (h_time : b.processingTime ≤ sp.interval)
    (h : Inv b s) : Inv b (step sp b s) := by
  by_cases hf : s.spout.clock + 1 ≥ sp.interval
  · have h_emit : emitted sp s.spout = 1 := by simp [emitted, hf]
    have h_clock : (spoutStep sp s.spout).clock = 0 := by simp [spoutStep, hf]
    unfold Inv step
    simp only [h_emit, h_clock]
    exact boltInv_fire sp b h_thr h_time hf h
  · have h_emit : emitted sp s.spout = 0 := by simp [emitted, hf]
    have h_clock : (spoutStep sp s.spout).clock = s.spout.clock + 1 := by
      simp [spoutStep, hf]
    unfold Inv step
    simp only [h_emit, h_clock]
    exact boltInv_nofire b h

theorem no_overload (sp : Spout) (b : Bolt)
    (h_thr : 1 ≤ b.threads) (h_time : b.processingTime ≤ sp.interval) :
    ∀ s, Reachable sp b s → isSafe b s := by
  have key : ∀ s, Reachable sp b s → Inv b s := by
    intro s hs
    induction hs with
    | start => exact inv_init b
    | tick h ih => exact inv_step sp b h_thr h_time ih
  intro s hs
  have hq : s.bolt.queue = 0 := (key s hs).1
  simp [isSafe, hq]

/-! ### From the topology to the theorem -/

/-- `t` is exactly one spout `sp` feeding exactly one bolt `b`. -/
def IsSingleBolt (t : Topology) (sp : Spout) (b : Bolt) : Prop :=
  t.spouts = [sp] ∧ t.bolts = [b] ∧
  t.routing.map (fun r => (r.source, r.targets)) = [(sp.id, [b.id])]

/-- The topology is a single spout feeding a single bolt, and that bolt's
    queue never exceeds its capacity. -/
def SafeSingle (t : Topology) : Prop :=
  ∃ sp b, IsSingleBolt t sp b ∧ ∀ s, Reachable sp b s → isSafe b s

/-- Certificate for the single-bolt case: the shape plus the two side
    conditions of `no_overload` give `SafeSingle`. -/
theorem single_bolt_certificate (t : Topology) (sp : Spout) (b : Bolt)
    (h_shape : IsSingleBolt t sp b)
    (h_thr : 1 ≤ b.threads) (h_time : b.processingTime ≤ sp.interval) :
    SafeSingle t :=
  ⟨sp, b, h_shape, no_overload sp b h_thr h_time⟩

end StormProof
