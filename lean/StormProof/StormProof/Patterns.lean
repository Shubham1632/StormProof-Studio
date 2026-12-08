import StormProof.Safety

namespace StormProof

/-! ### Shared routing facts

Pattern theorems below are sufficient conditions. A topology outside them still
has `topologySafetyGoal`; the compiler leaves that goal open until a proof is supplied.
-/

theorem find?_id_nodup {α : Type} (idOf : α → String) (l : List α) (a : α)
    (hmem : a ∈ l) (nodup : (l.map idOf).Nodup) :
    l.find? (fun x => idOf x == idOf a) = some a := by
  induction l with
  | nil => cases hmem
  | cons head tail ih =>
    rw [List.map_cons, List.nodup_cons] at nodup
    simp [List.mem_cons] at hmem
    cases hmem with
    | inl h =>
      subst h
      exact List.find?_cons_of_pos (by simp)
    | inr h =>
      have hne : ¬ (idOf head == idOf a) = true := by
        intro heq
        have hid : idOf head = idOf a := beq_iff_eq.mp heq
        have : idOf a ∈ tail.map idOf := List.mem_map.mpr ⟨a, h, rfl⟩
        exact nodup.1 (hid ▸ this)
      exact Eq.trans (List.find?_cons_of_neg (p := fun x => idOf x == idOf a) hne) (ih h nodup.2)

theorem find?_none_of_foreign_id (rts : List BoltRuntime) (banned : String) (ids : List String)
    (hmem : ∀ rt ∈ rts, rt.id ∈ ids) (hnot : banned ∉ ids) :
    rts.find? (fun rt => rt.id == banned) = none := by
  induction rts with
  | nil => simp [List.find?_nil]
  | cons rt rest ih =>
    have hrt : rt.id ∈ ids := hmem rt (by simp)
    have hne : ¬ (rt.id == banned) = true := by
      intro h
      exact hnot ((beq_iff_eq.mp h) ▸ hrt)
    exact Eq.trans
      (List.find?_cons_of_neg (p := fun (rt : BoltRuntime) => rt.id == banned) hne)
      (ih (fun rt' hrt' => hmem rt' (List.mem_cons_of_mem _ hrt')))

theorem routedFrom_of_source {ds : List (String × String)} {src : String}
    (h : ∀ d ∈ ds, d.1 = src) : routedFrom ds src = ds.length := by
  induction ds with
  | nil => simp [routedFrom]
  | cons d rest ih =>
    have hd : d.1 = src := h d (by simp)
    have hrest : ∀ x ∈ rest, x.1 = src := by
      intro x hx
      exact h x (List.mem_cons_of_mem _ hx)
    have hbeq : (d.1 == src) = true := beq_iff_eq.mpr hd
    have hih := ih hrest
    rw [routedFrom, List.filter_cons, ite_eq_left hbeq]
    simp [List.length]
    simpa [routedFrom] using hih

theorem arrivalsAt_le_length (ds : List (String × String)) (target : String) :
    arrivalsAt ds target ≤ ds.length := by
  simpa [arrivalsAt] using List.length_filter_le (fun d => d.2 == target) ds

theorem outputCount_lone_spout
    (t : Topology) (s : TopologyState) (sp : Spout) (clock : Nat) (boltIds : List String)
    (hspouts : t.spouts = [sp]) (hs : s.spouts = [{ id := sp.id, clock := clock }])
    (hids : sp.id ∉ boltIds) (hmem : ∀ rt ∈ s.bolts, rt.id ∈ boltIds) :
    outputCount t s sp.id = if sp.interval ≤ clock + 1 then 1 else 0 := by
  have hfindSpout : t.spouts.find? (fun x => x.id == sp.id) = some sp := by
    rw [hspouts]
    exact List.find?_cons_of_pos (by simp)
  have hfindRt : s.spouts.find? (fun x => x.id == sp.id) =
      some { id := sp.id, clock := clock } := by
    rw [hs]
    exact List.find?_cons_of_pos (by simp)
  have hnoBolt : s.bolts.find? (fun rt => rt.id == sp.id) = none :=
    find?_none_of_foreign_id s.bolts sp.id boltIds hmem hids
  simp [outputCount, hfindSpout, hfindRt, hnoBolt, topologyEmitted]

theorem age_singleton_le (r : Nat) (h : r ≤ 1) : age [r] = [] := by
  unfold age
  rw [List.filterMap_cons, List.filterMap_nil]
  simp [h]

theorem age_singleton_gt (r : Nat) (h : 1 < r) : age [r] = [r - 1] := by
  unfold age
  rw [List.filterMap_cons, List.filterMap_nil]
  simp [show ¬ r ≤ 1 by omega]

theorem boltStep_zero_nil (b : Bolt) : boltStep b 0 ⟨0, []⟩ = ⟨0, []⟩ := by
  unfold boltStep
  simp [age]

theorem boltStep_zero_le (b : Bolt) (r : Nat) (h : r ≤ 1) :
    boltStep b 0 ⟨0, [r]⟩ = ⟨0, []⟩ := by
  unfold boltStep
  simp [age_singleton_le r h, Nat.min_eq_right (Nat.zero_le _)]

theorem boltStep_zero_gt (b : Bolt) (r : Nat) (h : 1 < r) :
    boltStep b 0 ⟨0, [r]⟩ = ⟨0, [r - 1]⟩ := by
  unfold boltStep
  simp [age_singleton_gt r h, Nat.min_eq_right (Nat.zero_le _)]

theorem boltStep_one_clear (b : Bolt) (busy : List Nat)
    (hthr : 1 ≤ b.threads) (hage : age busy = []) :
    boltStep b 1 ⟨0, busy⟩ = ⟨0, [b.processingTime]⟩ := by
  unfold boltStep
  simp [hage, Nat.min_eq_right hthr]

theorem TopologyReachable.inductionOn
    {t : Topology} {motive : TopologyState → Prop}
    {s : TopologyState} (hs : TopologyReachable t s)
    (hstart : motive (initialTopologyState t))
    (hstep : ∀ before after, TopologyStep t before after → motive before → motive after) :
    motive s := by
  induction hs with
  | start => exact hstart
  | tick prev step ih => exact hstep _ _ step ih

/-- A sink bolt that receives at most one tuple, and only on ticks `interval` apart. -/
theorem sink_preserved (b : Bolt) (interval clock phase arrivals : Nat) (busy : List Nat)
    (hthr : 1 ≤ b.threads) (htime : b.processingTime ≤ interval)
    (hlen : busy.length ≤ 1) (hinv : BoltInv b phase ⟨0, busy⟩) (hphase : clock ≤ phase)
    (harr : arrivals = 0 ∨ arrivals = 1) (hwhen : arrivals = 1 → interval ≤ clock + 1) :
    let phase' := if arrivals = 1 then 0 else phase + 1
    let next := boltStep b arrivals ⟨0, busy⟩
    BoltInv b phase' next ∧ next.busy.length ≤ 1 ∧ next.queue = 0 := by
  cases harr with
  | inl h0 =>
    subst h0
    have hstep := boltInv_nofire b hinv
    refine ⟨hstep, ?_, hstep.1⟩
    have hbusy : (boltStep b 0 ⟨0, busy⟩).busy = age busy := by
      unfold boltStep
      simp [Nat.min_eq_right (Nat.zero_le _)]
    rw [hbusy]
    exact Nat.le_trans (age_length_le busy) hlen
  | inr h1 =>
    subst h1
    have hfClock : interval ≤ clock + 1 := hwhen rfl
    have hf : interval ≤ phase + 1 := by omega
    have hstep :=
      boltInv_arrive (b := b) (gap := interval) (clock := phase) (n := 1) (by omega) htime hf hinv
    have hfinish : age busy = [] :=
      age_eq_nil fun r hr => by
        have := hinv.2.2 r hr
        omega
    have hclear := boltStep_one_clear b busy hthr hfinish
    refine ⟨hstep, ?_, hstep.1⟩
    simp [hclear]

theorem find?_map_update (l : List BoltRuntime) (id : String) (rt : BoltRuntime)
    (f : BoltRuntime → BoltRuntime)
    (hfind : l.find? (fun x => x.id == id) = some rt) (hf : ∀ x, (f x).id = x.id) :
    (l.map f).find? (fun x => x.id == id) = some (f rt) := by
  induction l with
  | nil => simp [List.find?_nil] at hfind
  | cons head tail ih =>
    by_cases hp : (head.id == id) = true
    · have hhead := List.find?_cons_of_pos (p := fun (x : BoltRuntime) => x.id == id) (a := head) (l := tail) hp
      have hrt : rt = head := by
        have hsames : some rt = some head := hfind.symm.trans hhead
        injection hsames
      rw [hrt]
      have hp' : ((f head).id == id) = true := by simpa [hf head] using hp
      simpa [List.map_cons] using
        List.find?_cons_of_pos (p := fun (x : BoltRuntime) => x.id == id) (a := f head) (l := List.map f tail) hp'
    · have htail := List.find?_cons_of_neg (p := fun (x : BoltRuntime) => x.id == id) (a := head) (l := tail) hp
      have hfindTail : List.find? (fun x => x.id == id) tail = some rt := by
        simpa [htail] using hfind
      have hp' : ¬ ((f head).id == id) = true := by
        intro h
        exact hp (by simpa [hf head] using h)
      simpa [List.map_cons] using Eq.trans
        (List.find?_cons_of_neg (p := fun (x : BoltRuntime) => x.id == id) (a := f head) (l := List.map f tail) hp')
        (ih hfindTail)

/-! ### Fan-out and split

One spout, any number of sink bolts. Each emitted tuple is delivered to exactly
one connected bolt. Every bolt is therefore safe under the full spout rate.
-/

theorem fanout_certificate (t : Topology) (sp : Spout) (bolts : List Bolt)
    (hsp : t.spouts = [sp]) (hbolts : t.bolts = bolts)
    (hroute : t.routing = [{ source := sp.id, targets := bolts.map Bolt.id }])
    (hnonempty : bolts ≠ []) (hids : (sp.id :: bolts.map Bolt.id).Nodup)
    (hside : ∀ b ∈ bolts, 1 ≤ b.threads ∧ b.processingTime ≤ sp.interval) :
    topologySafetyGoal t := by
  have hnot : sp.id ∉ bolts.map Bolt.id := (List.nodup_cons.mp hids).1
  have hnodupBolts : (bolts.map Bolt.id).Nodup := (List.nodup_cons.mp hids).2
  have hany : t.routing.any (fun bundle => bundle.source == sp.id && !bundle.targets.isEmpty) = true := by
    cases bolts with
    | nil => exact absurd rfl hnonempty
    | cons b bs => simp [hroute]
  intro s hs
  suffices hinv : ∃ clock,
      s.spouts = [{ id := sp.id, clock := clock }] ∧
      s.bolts.map (·.id) = bolts.map Bolt.id ∧
      ∀ rt ∈ s.bolts, ∃ b ∈ bolts, rt.id = b.id ∧ rt.queue = 0 ∧ rt.busy.length ≤ 1 ∧
        ∃ phase, clock ≤ phase ∧ BoltInv b phase ⟨0, rt.busy⟩ by
    obtain ⟨_, _, _, hmem⟩ := hinv
    intro rt hrt
    obtain ⟨b, hb, hid, hq, _, _, _, _⟩ := hmem rt hrt
    exact ⟨b, by simpa [hbolts] using hb, hid.symm, by simp [hq]⟩
  refine TopologyReachable.inductionOn
    (motive := fun state =>
      ∃ clock,
        state.spouts = [{ id := sp.id, clock := clock }] ∧
        state.bolts.map (·.id) = bolts.map Bolt.id ∧
        ∀ rt ∈ state.bolts, ∃ b ∈ bolts, rt.id = b.id ∧ rt.queue = 0 ∧ rt.busy.length ≤ 1 ∧
          ∃ phase, clock ≤ phase ∧ BoltInv b phase ⟨0, rt.busy⟩)
    hs ?_ ?_
  · refine ⟨0, ?_, ?_, ?_⟩
    · simp [initialTopologyState, hsp]
    · simp [initialTopologyState, hbolts, List.map_map]
    · intro rt hrt
      simp [initialTopologyState, hbolts, List.mem_map] at hrt
      obtain ⟨b, hb, rfl⟩ := hrt
      exact ⟨b, hb, rfl, rfl, by simp, 0, by simp, boltInv_init b⟩
  · intro before after hstep ih
    obtain ⟨clock, hspouts, hidsEq, hmem⟩ := ih
    cases hstep with
    | tick ds routes_valid route_counts =>
      have hrtIds : ∀ rt ∈ before.bolts, rt.id ∈ bolts.map Bolt.id := by
        intro rt hrt
        have : rt.id ∈ before.bolts.map (·.id) := List.mem_map.mpr ⟨rt, hrt, rfl⟩
        simpa [hidsEq] using this
      have hout := outputCount_lone_spout t before sp clock (bolts.map Bolt.id) hsp hspouts hnot hrtIds
      have hfrom := route_counts sp.id (by simp [hsp])
      have hsrc : ∀ d ∈ ds, d.1 = sp.id ∧ d.2 ∈ bolts.map Bolt.id := by
        intro d hd
        have hchoice : IsRoutingChoice t d.1 d.2 := routes_valid d hd
        rcases hchoice with ⟨bundle, hbundle, hsource, htarget⟩
        have hbundle' : bundle = { source := sp.id, targets := bolts.map Bolt.id } := by
          simpa [hroute, List.mem_singleton] using hbundle
        subst hbundle'
        exact ⟨hsource.symm, htarget⟩
      have hlen : ds.length = if sp.interval ≤ clock + 1 then 1 else 0 := by
        have hcount : routedFrom ds sp.id = ds.length :=
          routedFrom_of_source fun d hd => (hsrc d hd).1
        simpa [hany, hout, hcount] using hfrom
      have harr : ∀ id, arrivalsAt ds id = 0 ∨ arrivalsAt ds id = 1 := by
        intro id
        have hle : arrivalsAt ds id ≤ ds.length := arrivalsAt_le_length ds id
        by_cases hf : sp.interval ≤ clock + 1
        · have : ds.length = 1 := by simpa [hf] using hlen
          omega
        · have : ds.length = 0 := by simpa [hf] using hlen
          omega
      have hwhen : ∀ id, arrivalsAt ds id = 1 → sp.interval ≤ clock + 1 := by
        intro id hone
        by_cases hf : sp.interval ≤ clock + 1
        · exact hf
        · have hzero : ds.length = 0 := by simpa [hf] using hlen
          have hle : arrivalsAt ds id ≤ 0 := by simpa [hzero] using arrivalsAt_le_length ds id
          omega
      let clock' := if sp.interval ≤ clock + 1 then 0 else clock + 1
      let f : BoltRuntime → BoltRuntime := fun rt =>
        match bolts.find? (fun bolt => bolt.id == rt.id) with
        | none => rt
        | some bolt => nextBoltRuntime bolt (arrivalsAt ds rt.id) rt
      have hfId : ∀ rt, (f rt).id = rt.id := by
        intro rt
        cases hfind : bolts.find? (fun bolt => bolt.id == rt.id) with
        | none => simp [f, hfind]
        | some bolt => simp [f, hfind, nextBoltRuntime]
      have hbolts' : (topologyTick t before ds).bolts = before.bolts.map f := by
        unfold topologyTick
        rw [hbolts]
        rfl
      have hspouts' : (topologyTick t before ds).spouts =
          [{ id := sp.id, clock := clock' }] := by
        have hfindS : t.spouts.find? (fun x => x.id == sp.id) = some sp := by
          rw [hsp]
          exact List.find?_cons_of_pos (by simp)
        simp [topologyTick, hspouts, hfindS, nextSpoutRuntime, clock']
      refine ⟨clock', hspouts', ?_, ?_⟩
      · have hmap : (before.bolts.map f).map (·.id) = before.bolts.map (·.id) := by
          induction before.bolts with
          | nil => rfl
          | cons rt rest ihMap => simp [hfId rt, ihMap]
        simpa [hbolts', hmap] using hidsEq
      · intro rt' hrt'
        rw [hbolts'] at hrt'
        obtain ⟨rt, hrt, rfl⟩ := List.mem_map.mp hrt'
        obtain ⟨b, hb, hid, hq, hshort, phase, hphase, hinv⟩ := hmem rt hrt
        have hsideb := hside b hb
        have hfindB : bolts.find? (fun bolt => bolt.id == rt.id) = some b := by
          simpa [hid] using find?_id_nodup Bolt.id bolts b hb hnodupBolts
        have hnext : f rt = nextBoltRuntime b (arrivalsAt ds rt.id) rt := by
          simp [f, hfindB]
        have hrtNext : nextBoltRuntime b (arrivalsAt ds b.id) rt =
            { id := rt.id
              queue := (boltStep b (arrivalsAt ds b.id) ⟨0, rt.busy⟩).queue
              busy := (boltStep b (arrivalsAt ds b.id) ⟨0, rt.busy⟩).busy } := by
          simp [nextBoltRuntime, hq, hid]
        have hpres := sink_preserved b sp.interval clock phase (arrivalsAt ds b.id) rt.busy
          hsideb.1 hsideb.2 hshort hinv hphase (harr b.id) (hwhen b.id)
        rw [hnext, hid]
        refine ⟨b, hb, ?_, ?_, ?_, if arrivalsAt ds b.id = 1 then 0 else phase + 1, ?_, ?_⟩
        · simpa [hrtNext] using hid
        · simpa [hrtNext] using hpres.2.2
        · simpa [hrtNext] using hpres.2.1
        · by_cases ha : arrivalsAt ds b.id = 1
          · have hf := hwhen b.id ha
            simp [ha, hf, clock']
          · have hzero : arrivalsAt ds b.id = 0 := by
              cases harr b.id with
              | inl h => exact h
              | inr h => exact absurd h ha
            simp [hzero, clock']
            by_cases hf : sp.interval ≤ clock + 1
            · simp [hf]
            · simp [hf]
              omega
        · have hpres1 := hpres.1
          have hq0 := hpres.2.2
          have hback :
              ({ queue := 0, busy := (nextBoltRuntime b (arrivalsAt ds b.id) rt).busy } : BoltState) =
                boltStep b (arrivalsAt ds b.id) { queue := 0, busy := rt.busy } := by
            have hbusy : (nextBoltRuntime b (arrivalsAt ds b.id) rt).busy =
                (boltStep b (arrivalsAt ds b.id) { queue := 0, busy := rt.busy }).busy := by
              simp [hrtNext]
            cases hst : boltStep b (arrivalsAt ds b.id) { queue := 0, busy := rt.busy }
            next q bs =>
              rw [hst] at hq0 hbusy
              have : q = 0 := hq0
              subst this
              simp [hbusy]
          rw [hback]
          exact hpres1 

theorem split_certificate (t : Topology) (sp : Spout) (b1 b2 : Bolt)
    (hsp : t.spouts = [sp]) (hbolts : t.bolts = [b1, b2])
    (hroute : t.routing = [{ source := sp.id, targets := [b1.id, b2.id] }])
    (hids : [sp.id, b1.id, b2.id].Nodup)
    (h1 : 1 ≤ b1.threads ∧ b1.processingTime ≤ sp.interval)
    (h2 : 1 ≤ b2.threads ∧ b2.processingTime ≤ sp.interval) :
    topologySafetyGoal t := by
  apply fanout_certificate t sp [b1, b2] hsp hbolts (by simp [hroute]) (by simp) (by simpa using hids)
  intro b hb
  simp [List.mem_cons] at hb
  cases hb with
  | inl h => simp [h, h1]
  | inr h => simp [h, h2]

end StormProof
