BEGIN TRANSACTION;
CREATE TABLE generation_runs (
    id INTEGER PRIMARY KEY,
    created_at TEXT NOT NULL,
    model TEXT,
    status TEXT NOT NULL,
    ok INTEGER NOT NULL,
    message TEXT NOT NULL,
    http_status INTEGER NOT NULL,
    topology_json TEXT NOT NULL,
    proof TEXT,
    lean_source TEXT,
    lean_output TEXT,
    llm_ms INTEGER,
    lean_ms INTEGER,
    elapsed_ms INTEGER
);
INSERT INTO "generation_runs" VALUES(1,'2026-12-13T16:58:46.237708+00:00','deepseek-ai/DeepSeek-V4.1-Flash','invalid',0,'Lean did not accept the generated proof.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}','refine fanout_certificate topo { id := "sentences", interval := 100 }
    [{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }]
    rfl rfl rfl (by simp) ?_ ?_
· decide
· intro b hb
  simp [List.mem_cons] at hb
  subst hb
  decide','import StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine fanout_certificate topo { id := "sentences", interval := 100 }
      [{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }]
      rfl rfl rfl (by simp) ?_ ?_
  · decide
  · intro b hb
    simp [List.mem_cons] at hb
    subst hb
    decide

#print axioms topo_safe
','/opt/stormproof/checkrun/Check.lean:16:9: error(lean.unknownIdentifier): Unknown identifier `fanout_certificate`
/opt/stormproof/checkrun/Check.lean:19:2: error: No goals to be solved
''topo_safe'' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
 Container stormproof-check-414d759f Creating 
 Container stormproof-check-414d759f Created',13310,4235,17546);
INSERT INTO "generation_runs" VALUES(2,'2026-12-13T17:15:42.086789+00:00','google/gemma-4-26B-A4B-it:deepinfra','invalid',0,'Lean did not accept the generated proof.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}','refine single_bolt_certificate topo { id := "sentences", interval := 100 } { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 } ?_ (by decide) (by decide)
simp [topo, IsSingleBolt]','import StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine single_bolt_certificate topo { id := "sentences", interval := 100 } { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 } ?_ (by decide) (by decide)
  simp [topo, IsSingleBolt]

#print axioms topo_safe
','/opt/stormproof/checkrun/Check.lean:16:9: error(lean.unknownIdentifier): Unknown identifier `single_bolt_certificate`
/opt/stormproof/checkrun/Check.lean:17:2: error: No goals to be solved
''topo_safe'' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
 Container stormproof-check-dd48a102 Creating 
 Container stormproof-check-dd48a102 Created',1707,1233,2941);
INSERT INTO "generation_runs" VALUES(3,'2026-12-13T17:16:22.765312+00:00','google/gemma-4-26B-A4B-it:deepinfra','invalid',0,'Lean did not accept the generated proof.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}','refine single_bolt_certificate topo { id := "sentences", interval := 100 } { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 } ?_ (by decide) (by decide)
simp [topo, IsSingleBolt]','import StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine single_bolt_certificate topo { id := "sentences", interval := 100 } { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 } ?_ (by decide) (by decide)
  simp [topo, IsSingleBolt]

#print axioms topo_safe
','/opt/stormproof/checkrun/Check.lean:16:9: error(lean.unknownIdentifier): Unknown identifier `single_bolt_certificate`
/opt/stormproof/checkrun/Check.lean:17:2: error: No goals to be solved
''topo_safe'' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
 Container stormproof-check-144b09a0 Creating 
 Container stormproof-check-144b09a0 Created',1923,1126,3049);
INSERT INTO "generation_runs" VALUES(4,'2026-12-13T17:19:48.826470+00:00','google/gemma-4-26B-A4B-it:deepinfra','invalid',0,'Lean did not accept the generated proof.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}','refine single_bolt_certificate topo { id := "sentences", interval := 100 } { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 } ?_ (by decide) (by decide)
simp [topo, IsSingleBolt]','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine single_bolt_certificate topo { id := "sentences", interval := 100 } { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 } ?_ (by decide) (by decide)
  simp [topo, IsSingleBolt]

#print axioms topo_safe
','/opt/stormproof/checkrun/Check.lean:18:2: error: Type mismatch
  single_bolt_certificate topo { id := "sentences", interval := 100 }
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 } ?m.10
    (of_decide_eq_true (id (Eq.refl true))) (of_decide_eq_true (id (Eq.refl true)))
has type
  SafeSingle topo
but is expected to have type
  topologySafetyGoal topo
''topo_safe'' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
 Container stormproof-check-7981bdae Creating 
 Container stormproof-check-7981bdae Created',1371,1085,2457);
INSERT INTO "generation_runs" VALUES(5,'2026-12-13T17:24:21.041841+00:00','openai/gpt-oss-120b:coreweave','invalid',0,'Lean did not accept the generated proof.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}','refine fanout_certificate topo
    ({ id := "sentences", interval := 100 } : Spout)
    [{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 } : Bolt] ?_ ?_ ?_ ?_ ?_ ?_
· simp [topo]
· simp [topo]
· simp [topo]
· decide
· decide
· intro b hb
  simp [List.mem_singleton] at hb
  subst hb
  decide','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine fanout_certificate topo
      ({ id := "sentences", interval := 100 } : Spout)
      [{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 } : Bolt] ?_ ?_ ?_ ?_ ?_ ?_
  · simp [topo]
  · simp [topo]
  · simp [topo]
  · decide
  · decide
  · intro b hb
    simp [List.mem_singleton] at hb
    subst hb
    decide

#print axioms topo_safe
','/opt/stormproof/checkrun/Check.lean:20:7: error: invalid {...} notation, structure type expected
  Nat
/opt/stormproof/checkrun/Check.lean:20:84: error: Type mismatch
  Bolt
has type
  Type
of sort `Type 1` but is expected to have type
  Nat
of sort `Type`
/opt/stormproof/checkrun/Check.lean:22:2: error: unsolved goals
case refine_2
âŠ¢ [{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }] = sorry ()
/opt/stormproof/checkrun/Check.lean:23:2: error: unsolved goals
case refine_3
âŠ¢ ["split"] = List.map Bolt.id (sorry ())
/opt/stormproof/checkrun/Check.lean:28:4: error: Tactic `subst` failed: did not find equation for eliminating ''hb''

case refine_6
b : Bolt
hb : b âˆˆ sorry ()
âŠ¢ 1 â‰¤ b.threads âˆ§ b.processingTime â‰¤ { id := "sentences", interval := 100 }.interval
/opt/stormproof/checkrun/Check.lean:27:10: warning: This simp argument is unused:
  List.mem_singleton

Hint: Omit it from the simp argument list.
  [apply] simp at hb

Note: This linter can be disabled with `set_option linter.unusedSimpArgs false`
''topo_safe'' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
 Container stormproof-check-b013bd75 Creating 
 Container stormproof-check-b013bd75 Created',33719,1220,34939);
INSERT INTO "generation_runs" VALUES(6,'2026-12-13T17:29:25.951918+00:00','meta-llama/Llama-3.2-3B-Instruct:parasail','error',0,'Hugging Face is rate-limiting requests. Try again shortly.',503,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}',NULL,NULL,NULL,NULL,NULL,NULL);
INSERT INTO "generation_runs" VALUES(7,'2026-12-13T17:29:32.963740+00:00','meta-llama/Llama-3.2-3B-Instruct:parasail','error',0,'Hugging Face is rate-limiting requests. Try again shortly.',503,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}',NULL,NULL,NULL,NULL,NULL,NULL);
INSERT INTO "generation_runs" VALUES(8,'2026-12-13T17:29:45.716367+00:00','meta-llama/Llama-3.2-3B-Instruct:parasail','error',0,'Hugging Face is rate-limiting requests. Try again shortly.',503,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}',NULL,NULL,NULL,NULL,NULL,NULL);
INSERT INTO "generation_runs" VALUES(9,'2026-12-13T17:30:02.396526+00:00','meta-llama/Llama-3.2-3B-Instruct:parasail','invalid',0,'Lean did not accept the generated proof.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}','theorem topo : StormProof.TopologySafe topo (TopologyReachable topo) := by
  cases topo.spouts with
  | nil => by simp
  | cons sp tail ih =>
    have hspouts : topo.spouts = [sp] := rfl
    have hbolts : topo.bolts = [sp.bolts.head] := rfl
    have hrouting : topo.routing = [{ source := sp.id, targets := [sp.bolts.head.id] }] := rfl
    refine singleExample_queues_bounded (ih hspouts hbolts hrouting)
    · decide
    · intro b hb
      simp [List.mem_cons] at hb
      subst hb
      decide','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  theorem topo : StormProof.TopologySafe topo (TopologyReachable topo) := by
    cases topo.spouts with
    | nil => by simp
    | cons sp tail ih =>
      have hspouts : topo.spouts = [sp] := rfl
      have hbolts : topo.bolts = [sp.bolts.head] := rfl
      have hrouting : topo.routing = [{ source := sp.id, targets := [sp.bolts.head.id] }] := rfl
      refine singleExample_queues_bounded (ih hspouts hbolts hrouting)
      · decide
      · intro b hb
        simp [List.mem_cons] at hb
        subst hb
        decide

#print axioms topo_safe
','/opt/stormproof/checkrun/Check.lean:17:58: error: unsolved goals
âŠ¢ topologySafetyGoal topo
/opt/stormproof/checkrun/Check.lean:20:12: error: unexpected token ''by''; expected ''?'', ''_'', ''{'' or tactic
''topo_safe'' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
 Container stormproof-check-448e24f9 Creating 
 Container stormproof-check-448e24f9 Created',1433,1130,2564);
INSERT INTO "generation_runs" VALUES(10,'2026-12-13T17:33:11.239335+00:00','google/gemma-4-31B-it:coreweave','invalid',0,'Lean did not accept the generated proof.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}','let sp := { id := "sentences", interval := 100 }
let b := { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
refine fanout_certificate topo sp [b] rfl rfl rfl (by simp) ?_ ?_
· decide
· intro b_val hb
  simp [List.mem_cons] at hb
  subst hb
  decide','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  let sp := { id := "sentences", interval := 100 }
  let b := { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  refine fanout_certificate topo sp [b] rfl rfl rfl (by simp) ?_ ?_
  · decide
  · intro b_val hb
    simp [List.mem_cons] at hb
    subst hb
    decide

#print axioms topo_safe
','/opt/stormproof/checkrun/Check.lean:18:12: error: invalid {...} notation, expected type is not known
/opt/stormproof/checkrun/Check.lean:17:58: error: unsolved goals
âŠ¢ topologySafetyGoal topo
''topo_safe'' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
 Container stormproof-check-6d4829f4 Creating 
 Container stormproof-check-6d4829f4 Created',2800,1207,4007);
INSERT INTO "generation_runs" VALUES(11,'2026-12-13T17:36:43.758276+00:00','nvidia/NVIDIA-Nemotron-3-Ultra-550B-A55B-BF16:fireworks-ai','certified',1,'Lean checked the generated queue-safety theorem.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}','refine fanout_certificate topo { id := "sentences", interval := 100 } [{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }] rfl rfl rfl (by decide) ?_ ?_
· decide
· intro b hb
  simp [List.mem_cons] at hb
  subst hb
  decide','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine fanout_certificate topo { id := "sentences", interval := 100 } [{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }] rfl rfl rfl (by decide) ?_ ?_
  · decide
  · intro b hb
    simp [List.mem_cons] at hb
    subst hb
    decide

#print axioms topo_safe
','''topo_safe'' depends on axioms: [propext, Classical.choice, Quot.sound]
 Container stormproof-check-1100b095 Creating 
 Container stormproof-check-1100b095 Created',14275,1214,15489);
INSERT INTO "generation_runs" VALUES(12,'2026-12-13T17:41:55.701848+00:00','meta-llama/Llama-3.3-70B-Instruct:deepinfra','error',0,'Hugging Face is rate-limiting requests. Try again shortly.',503,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}',NULL,NULL,NULL,NULL,NULL,NULL);
INSERT INTO "generation_runs" VALUES(13,'2026-12-13T17:42:20.969901+00:00','meta-llama/Llama-3.3-70B-Instruct:deepinfra','invalid',0,'Lean did not accept the generated proof.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}','refine fanout_certificate topo topo.spouts[0] topo.bolts rfl rfl (by simp) (by simp) (by decide) (by intro b hb; decide)','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine fanout_certificate topo topo.spouts[0] topo.bolts rfl rfl (by simp) (by simp) (by decide) (by intro b hb; decide)

#print axioms topo_safe
','/opt/stormproof/checkrun/Check.lean:18:71: error: `simp` made no progress

Note: The target expression is not type-correct under the `implicit` transparency level, which may have triggered the failure. This is usually caused by unfolding of semireducible definitions in prior tactic steps. Use `set_option linter.tacticCheckInstances true` to investigate the source of the issue.
Full error:
  Application type mismatch: The argument
    Eq.refl true
  has type
    true = true
  but is expected to have type
    decide (0 < topo.spouts.length) = true
  in the application
    id (Eq.refl true)
/opt/stormproof/checkrun/Check.lean:18:78: error: unsolved goals
âŠ¢ Â¬topo.bolts = []
/opt/stormproof/checkrun/Check.lean:18:115: error: Expected type must not contain free variables
  1 â‰¤ b.threads âˆ§ b.processingTime â‰¤ topo.spouts[0].interval

Hint: Use the `+revert` option to automatically clean up and revert free variables
''topo_safe'' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
 Container stormproof-check-14daaf1b Creating 
 Container stormproof-check-14daaf1b Created',5589,1559,7149);
INSERT INTO "generation_runs" VALUES(14,'2026-12-13T17:44:24.825805+00:00','mistralai/Mistral-Large-4-1T-A52B:mistral','certified',1,'Lean checked the generated queue-safety theorem.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}','refine StormProof.fanout_certificate topo { id := "sentences", interval := 100 } [{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }] rfl rfl rfl (by simp) (by decide) ?_
intro b hb
simp [List.mem_cons] at hb
subst hb
decide','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine StormProof.fanout_certificate topo { id := "sentences", interval := 100 } [{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }] rfl rfl rfl (by simp) (by decide) ?_
  intro b hb
  simp [List.mem_cons] at hb
  subst hb
  decide

#print axioms topo_safe
','''topo_safe'' depends on axioms: [propext, Classical.choice, Quot.sound]
 Container stormproof-check-5af65d3d Creating 
 Container stormproof-check-5af65d3d Created',49986,1252,51239);
INSERT INTO "generation_runs" VALUES(15,'2026-12-13T17:48:11.791414+00:00','deepseek-ai/DeepSeek-V4.1-Flash-1017:cohere','certified',1,'Lean checked the generated queue-safety theorem.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}','refine fanout_certificate topo
    { id := "sentences", interval := 100 }
    [{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }]
    rfl rfl rfl (by simp) ?_ ?_
· decide
· intro b hb
  simp [List.mem_cons] at hb
  subst hb
  decide','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine fanout_certificate topo
      { id := "sentences", interval := 100 }
      [{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }]
      rfl rfl rfl (by simp) ?_ ?_
  · decide
  · intro b hb
    simp [List.mem_cons] at hb
    subst hb
    decide

#print axioms topo_safe
','''topo_safe'' depends on axioms: [propext, Classical.choice, Quot.sound]
 Container stormproof-check-b01d8239 Creating 
 Container stormproof-check-b01d8239 Created',20208,1310,21519);
INSERT INTO "generation_runs" VALUES(16,'2026-12-13T17:50:59.265783+00:00','Qwen/Qwen4-35B-A3B:deepinfra','certified',1,'Lean checked the generated queue-safety theorem.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}','refine StormProof.fanout_certificate topo { id := "sentences", interval := 100 } [ { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 } ] rfl rfl rfl (by simp) ?_ ?_
· decide
· intro b hb
  simp [List.mem_cons] at hb
  subst hb
  decide','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine StormProof.fanout_certificate topo { id := "sentences", interval := 100 } [ { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 } ] rfl rfl rfl (by simp) ?_ ?_
  · decide
  · intro b hb
    simp [List.mem_cons] at hb
    subst hb
    decide

#print axioms topo_safe
','''topo_safe'' depends on axioms: [propext, Classical.choice, Quot.sound]
 Container stormproof-check-a4c37662 Creating 
 Container stormproof-check-a4c37662 Created',49073,1174,50248);
INSERT INTO "generation_runs" VALUES(17,'2026-12-13T17:54:06.119335+00:00','thinkingmachines/Inkling-2-Mini:primeintellect','certified',1,'Lean checked the generated queue-safety theorem.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}','refine fanout_certificate topo { id := "sentences", interval := 100 }
  [{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }]
  rfl rfl rfl (by simp) ?_ ?_
· decide
· intro b hb
  simp [List.mem_cons] at hb
  subst hb
  decide','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine fanout_certificate topo { id := "sentences", interval := 100 }
    [{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }]
    rfl rfl rfl (by simp) ?_ ?_
  · decide
  · intro b hb
    simp [List.mem_cons] at hb
    subst hb
    decide

#print axioms topo_safe
','''topo_safe'' depends on axioms: [propext, Classical.choice, Quot.sound]
 Container stormproof-check-155fb6b0 Creating 
 Container stormproof-check-155fb6b0 Created',19139,1081,20221);
INSERT INTO "generation_runs" VALUES(18,'2026-12-13T17:54:52.878459+00:00','thinkingmachines/Inkling-2-Mini:primeintellect','certified',1,'Lean checked the generated queue-safety theorem.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10},{"id":"bolt_2","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"},{"id":"sentences-bolt_2","source":"sentences","target":"bolt_2"}]}','refine fanout_certificate topo { id := "sentences", interval := 100 } [{ id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 }, { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }] rfl rfl rfl (by simp) ?_ ?_
· decide
· intro b hb
  simp [List.mem_cons] at hb
  rcases hb with rfl | rfl
  · decide
  · decide','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 },
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["bolt_2", "split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine fanout_certificate topo { id := "sentences", interval := 100 } [{ id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 }, { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }] rfl rfl rfl (by simp) ?_ ?_
  · decide
  · intro b hb
    simp [List.mem_cons] at hb
    rcases hb with rfl | rfl
    · decide
    · decide

#print axioms topo_safe
','''topo_safe'' depends on axioms: [propext, Classical.choice, Quot.sound]
 Container stormproof-check-b9809dbe Creating 
 Container stormproof-check-b9809dbe Created',27547,1167,28715);
INSERT INTO "generation_runs" VALUES(19,'2026-12-13T17:56:07.451546+00:00','thinkingmachines/Inkling-2-Mini:primeintellect','certified',1,'Lean checked the generated queue-safety theorem.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10},{"id":"bolt_2","processing_time_ms":50,"threads":1,"queue_capacity":10},{"id":"bolt_3","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"},{"id":"sentences-bolt_2","source":"sentences","target":"bolt_2"},{"id":"sentences-bolt_3","source":"sentences","target":"bolt_3"}]}','refine fanout_certificate topo
  { id := "sentences", interval := 100 }
  [ { id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 },
    { id := "bolt_3", processingTime := 50, threads := 1, queueCapacity := 10 },
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 } ]
  rfl rfl rfl (by simp) ?_ ?_
· decide
· intro b hb
  simp [List.mem_cons] at hb
  rcases hb with rfl | rfl | rfl
  · decide
  · decide
  · decide','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 },
    { id := "bolt_3", processingTime := 50, threads := 1, queueCapacity := 10 },
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["bolt_2", "bolt_3", "split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine fanout_certificate topo
    { id := "sentences", interval := 100 }
    [ { id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 },
      { id := "bolt_3", processingTime := 50, threads := 1, queueCapacity := 10 },
      { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 } ]
    rfl rfl rfl (by simp) ?_ ?_
  · decide
  · intro b hb
    simp [List.mem_cons] at hb
    rcases hb with rfl | rfl | rfl
    · decide
    · decide
    · decide

#print axioms topo_safe
','''topo_safe'' depends on axioms: [propext, Classical.choice, Quot.sound]
 Container stormproof-check-9dce38cb Creating 
 Container stormproof-check-9dce38cb Created',11702,1141,12843);
INSERT INTO "generation_runs" VALUES(20,'2026-12-13T17:58:58.923075+00:00','meta-llama/Llama-3.3-70B-Instruct:deepinfra','invalid',0,'Lean did not accept the generated proof.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}','refine fanout_certificate topo topo.spouts.head [topo.bolts.head]?_?_?_?_?_
· simp [topo]
· simp [topo]
· simp [topo]
· simp [topo]
· intro b hb
  simp [List.mem_cons] at hb
  subst hb
  decide','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine fanout_certificate topo topo.spouts.head [topo.bolts.head]?_?_?_?_?_
  · simp [topo]
  · simp [topo]
  · simp [topo]
  · simp [topo]
  · intro b hb
    simp [List.mem_cons] at hb
    subst hb
    decide

#print axioms topo_safe
','/opt/stormproof/checkrun/Check.lean:18:33: error: Application type mismatch: The argument
  topo.spouts.head
has type
  topo.spouts â‰  [] â†’ Spout
but is expected to have type
  Spout
in the application
  fanout_certificate topo topo.spouts.head
/opt/stormproof/checkrun/Check.lean:18:51: error: Application type mismatch: The argument
  topo.bolts.head
has type
  topo.bolts â‰  [] â†’ Bolt
but is expected to have type
  Bolt
in the application
  List.cons topo.bolts.head
/opt/stormproof/checkrun/Check.lean:18:67: error: unexpected token ''?''; expected ''binder_predicate''
''topo_safe'' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
 Container stormproof-check-3665d4c9 Creating 
 Container stormproof-check-3665d4c9 Created',15818,1149,16968);
INSERT INTO "generation_runs" VALUES(21,'2026-12-13T18:00:00.936337+00:00','meta-llama/Llama-4-Maverick-17B-128E-Instruct:parasail','invalid',0,'Lean did not accept the generated proof.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}','refine split_certificate topo topo.spouts.head! (by simp; decide) topo.bolts.head! topo.bolts.tail!.head! rfl rfl rfl (by decide) (by decide; decide) (by decide; decide)','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine split_certificate topo topo.spouts.head! (by simp; decide) topo.bolts.head! topo.bolts.tail!.head! rfl rfl rfl (by decide) (by decide; decide) (by decide; decide)

#print axioms topo_safe
','/opt/stormproof/checkrun/Check.lean:18:32: error(lean.synthInstanceFailed): failed to synthesize instance of type class
  Inhabited Spout

Hint: Adding the command `deriving instance Inhabited for StormProof.Spout` may allow Lean to derive the missing instance.
/opt/stormproof/checkrun/Check.lean:18:68: error(lean.synthInstanceFailed): failed to synthesize instance of type class
  Inhabited Bolt

Hint: Adding the command `deriving instance Inhabited for StormProof.Bolt` may allow Lean to derive the missing instance.
/opt/stormproof/checkrun/Check.lean:18:85: error(lean.synthInstanceFailed): failed to synthesize instance of type class
  Inhabited Bolt

Hint: Adding the command `deriving instance Inhabited for StormProof.Bolt` may allow Lean to derive the missing instance.
/opt/stormproof/checkrun/Check.lean:18:54: error: `simp` made no progress
/opt/stormproof/checkrun/Check.lean:18:156: error: Application type mismatch: The argument
  TopologyState
has type
  Type
of sort `Type 1` but is expected to have type
  Prop
of sort `Type` in the application
  @decide TopologyState
''topo_safe'' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
 Container stormproof-check-08bf2b01 Creating 
 Container stormproof-check-08bf2b01 Created',2387,1111,3499);
INSERT INTO "generation_runs" VALUES(22,'2026-12-13T18:01:03.367012+00:00','MiniMaxAI/MiniMax-M3:deepinfra','certified',1,'Lean checked the generated queue-safety theorem.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}','refine fanout_certificate topo { id := "sentences", interval := 100 } [{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }] rfl rfl rfl (by simp) ?_ ?_
· decide
· intro b hb
  simp [List.mem_cons] at hb
  subst hb
  decide','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine fanout_certificate topo { id := "sentences", interval := 100 } [{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }] rfl rfl rfl (by simp) ?_ ?_
  · decide
  · intro b hb
    simp [List.mem_cons] at hb
    subst hb
    decide

#print axioms topo_safe
','''topo_safe'' depends on axioms: [propext, Classical.choice, Quot.sound]
 Container stormproof-check-3887059d Creating 
 Container stormproof-check-3887059d Created',26185,1082,27267);
INSERT INTO "generation_runs" VALUES(23,'2026-12-13T18:02:26.029245+00:00','tencent/Hy4-flash:fireworks-ai','certified',1,'Lean checked the generated queue-safety theorem.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"}]}','refine StormProof.fanout_certificate topo { id := "sentences", interval := 100 } [{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }] rfl rfl rfl (by simp) (by decide) ?_
intro b hb
simp [List.mem_cons] at hb
rcases hb with rfl
decide','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine StormProof.fanout_certificate topo { id := "sentences", interval := 100 } [{ id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }] rfl rfl rfl (by simp) (by decide) ?_
  intro b hb
  simp [List.mem_cons] at hb
  rcases hb with rfl
  decide

#print axioms topo_safe
','''topo_safe'' depends on axioms: [propext, Classical.choice, Quot.sound]
 Container stormproof-check-99e86ab9 Creating 
 Container stormproof-check-99e86ab9 Created',38205,1089,39295);
INSERT INTO "generation_runs" VALUES(24,'2026-12-13T18:04:32.236529+00:00','tencent/Hy4-flash:fireworks-ai','certified',1,'Lean checked the generated queue-safety theorem.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10},{"id":"bolt_2","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"},{"id":"sentences-bolt_2","source":"sentences","target":"bolt_2"}]}','refine StormProof.split_certificate topo { id := "sentences", interval := 100 } { id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 } { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 } rfl rfl rfl (by decide) (by decide) (by decide)','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 },
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["bolt_2", "split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine StormProof.split_certificate topo { id := "sentences", interval := 100 } { id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 } { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 } rfl rfl rfl (by decide) (by decide) (by decide)

#print axioms topo_safe
','''topo_safe'' depends on axioms: [propext, Classical.choice, Quot.sound]
 Container stormproof-check-3924d366 Creating 
 Container stormproof-check-3924d366 Created',34001,1497,35499);
INSERT INTO "generation_runs" VALUES(25,'2026-12-13T18:06:28.856809+00:00','tencent/Hy4-flash:fireworks-ai','certified',1,'Lean checked the generated queue-safety theorem.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":50,"threads":1,"queue_capacity":10},{"id":"bolt_2","processing_time_ms":50,"threads":1,"queue_capacity":10},{"id":"bolt_3","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"},{"id":"sentences-bolt_2","source":"sentences","target":"bolt_2"},{"id":"sentences-bolt_3","source":"sentences","target":"bolt_3"}]}','refine StormProof.fanout_certificate topo (sp := { id := "sentences", interval := 100 })
    (bolts := [
      { id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 },
      { id := "bolt_3", processingTime := 50, threads := 1, queueCapacity := 10 },
      { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
    ]) ?_ ?_ ?_ ?_ ?_ ?_
· rfl
· rfl
· rfl
· decide
· decide
· intro b hb
  simp [List.mem_cons] at hb
  rcases hb with rfl | rfl | rfl
  · decide
  · decide
  · decide','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 },
    { id := "bolt_3", processingTime := 50, threads := 1, queueCapacity := 10 },
    { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["bolt_2", "bolt_3", "split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine StormProof.fanout_certificate topo (sp := { id := "sentences", interval := 100 })
      (bolts := [
        { id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 },
        { id := "bolt_3", processingTime := 50, threads := 1, queueCapacity := 10 },
        { id := "split", processingTime := 50, threads := 1, queueCapacity := 10 }
      ]) ?_ ?_ ?_ ?_ ?_ ?_
  · rfl
  · rfl
  · rfl
  · decide
  · decide
  · intro b hb
    simp [List.mem_cons] at hb
    rcases hb with rfl | rfl | rfl
    · decide
    · decide
    · decide

#print axioms topo_safe
','''topo_safe'' depends on axioms: [propext, Classical.choice, Quot.sound]
 Container stormproof-check-7c8352b9 Creating 
 Container stormproof-check-7c8352b9 Created',45464,1141,46606);
INSERT INTO "generation_runs" VALUES(26,'2026-12-13T18:11:18.227972+00:00','tencent/Hy4-flash:fireworks-ai','certified',1,'Lean checked the generated queue-safety theorem.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"split","processing_time_ms":80,"threads":1,"queue_capacity":10},{"id":"bolt_2","processing_time_ms":20,"threads":1,"queue_capacity":10},{"id":"bolt_3","processing_time_ms":100,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-split","source":"sentences","target":"split"},{"id":"sentences-bolt_2","source":"sentences","target":"bolt_2"},{"id":"sentences-bolt_3","source":"sentences","target":"bolt_3"}]}','refine StormProof.fanout_certificate topo { id := "sentences", interval := 100 }
    [ { id := "bolt_2", processingTime := 20, threads := 1, queueCapacity := 10 },
      { id := "bolt_3", processingTime := 100, threads := 1, queueCapacity := 10 },
      { id := "split", processingTime := 80, threads := 1, queueCapacity := 10 } ]
    rfl rfl rfl ?_ ?_ ?_
· decide
· decide
· intro b hb
  simp [List.mem_cons] at hb
  rcases hb with rfl | rfl | rfl
  · decide
  · decide
  · decide','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "bolt_2", processingTime := 20, threads := 1, queueCapacity := 10 },
    { id := "bolt_3", processingTime := 100, threads := 1, queueCapacity := 10 },
    { id := "split", processingTime := 80, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["bolt_2", "bolt_3", "split"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  refine StormProof.fanout_certificate topo { id := "sentences", interval := 100 }
      [ { id := "bolt_2", processingTime := 20, threads := 1, queueCapacity := 10 },
        { id := "bolt_3", processingTime := 100, threads := 1, queueCapacity := 10 },
        { id := "split", processingTime := 80, threads := 1, queueCapacity := 10 } ]
      rfl rfl rfl ?_ ?_ ?_
  · decide
  · decide
  · intro b hb
    simp [List.mem_cons] at hb
    rcases hb with rfl | rfl | rfl
    · decide
    · decide
    · decide

#print axioms topo_safe
','''topo_safe'' depends on axioms: [propext, Classical.choice, Quot.sound]
 Container stormproof-check-b0b61121 Creating 
 Container stormproof-check-b0b61121 Created',65338,1107,66446);
INSERT INTO "generation_runs" VALUES(27,'2026-12-13T18:17:41.342399+00:00','tencent/Hy4-flash:fireworks-ai','invalid',0,'Lean did not accept the generated proof.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"bolt_2","processing_time_ms":150,"threads":2,"queue_capacity":10}],"edges":[{"id":"sentences-bolt_2","source":"sentences","target":"bolt_2"}]}','intro s hs
let bolt0 : Bolt :=
  { id := "bolt_2", processingTime := 150, threads := 2, queueCapacity := 10 }
let P : TopologyState → Prop := fun st =>
  ∃ clock rt,
    st.spouts = [{ id := "sentences", clock := clock }] ∧
    st.bolts = [rt] ∧
    rt.id = "bolt_2" ∧
    rt.queue = 0 ∧
    clock ≤ 99 ∧
    rt.busy.length ≤ 2 ∧
    (50 ≤ clock → rt.busy.length ≤ 1) ∧
    (rt.busy.length = 2 → ∃ r ∈ rt.busy, r + clock ≤ 50) ∧
    (∀ r ∈ rt.busy, r + clock ≤ 150)
have arrivalsAt_eq_length_of_target :
      ∀ ds : List (String × String),
        (∀ d ∈ ds, d.2 = "bolt_2") →
        arrivalsAt ds "bolt_2" = ds.length := by
intro ds
induction ds with
    | nil =>
        intro htarget
        simp [arrivalsAt]
    | cons d rest ih =>
        intro htarget
        have hd : d.2 = "bolt_2" := htarget d (by simp)
        have hrest : ∀ x ∈ rest, x.2 = "bolt_2" := by
          intro x hx
          exact htarget x (List.mem_cons_of_mem d hx)
        have hih :
            (List.filter (fun delivery : String × String => delivery.2 == "bolt_2") rest).length =
              rest.length := by
          simpa [arrivalsAt] using ih hrest
        have hdeq : (d.2 == "bolt_2") = true := by
          simpa [hd]
        simp [arrivalsAt, hdeq, hih]
have age_len_le_one_of_small :
      ∀ (l : List Nat), l.length ≤ 2 → (∃ r, r ∈ l ∧ r ≤ 1) → (age l).length ≤ 1 := by
intro l hlen hex
cases l with
    | nil =>
        simp [age]
    | cons a tl =>
        cases tl with
        | nil =>
            simp [age]
        | cons b tl =>
            cases tl with
            | nil =>
                rcases hex with ⟨r, hr, hrle⟩
                simp at hr
                rcases hr with rfl | rfl
                · simp [age, hrle]
                · by_cases ha : a ≤ 1
                  · simp [age, ha]
                  · simp [age, ha, hrle]
            | cons c tl =>
                simp at hlen
                omega
have age_rem_le :
      ∀ {l : List Nat} {clock : Nat}, (∀ r ∈ l, r + clock ≤ 150) →
        ∀ r'' ∈ age l, r'' + (clock + 1) ≤ 150 := by
intro l clock hrem r'' hr''
obtain ⟨u, hu, hgt, hru⟩ := mem_age hr''
have hu150 := hrem u hu
omega
have age_min_preserve :
      ∀ {l : List Nat} {clock : Nat}, l.length ≤ 2 →
        (l.length = 2 → ∃ r ∈ l, r + clock ≤ 50) →
        (age l).length = 2 →
        ∃ r'' ∈ age l, r'' + (clock + 1) ≤ 50 := by
intro l clock hlen hmin hagelen
cases l with
    | nil =>
        simp [age] at hagelen
    | cons a tl =>
        cases tl with
        | nil =>
            simp [age] at hagelen
        | cons b tl =>
            cases tl with
            | nil =>
                have hmin_ab : ∃ r ∈ [a, b], r + clock ≤ 50 := hmin (by simp)
                rcases hmin_ab with ⟨r, hr, hrle⟩
                simp at hr
                rcases hr with rfl | rfl
                · have ha_gt : 1 < a := by
                    by_contra hnot
                    have ha_le : a ≤ 1 := by omega
                    have hsmall : (age [a, b]).length ≤ 1 :=
                      age_len_le_one_of_small [a, b] (by simp) ⟨a, by simp, ha_le⟩
                    omega
                  have hamem : a - 1 ∈ age [a, b] := by
                    simp [age, show ¬ a ≤ 1 by omega]
                  refine ⟨a - 1, hamem, ?_⟩
                  omega
                · have hb_gt : 1 < b := by
                    by_contra hnot
                    have hb_le : b ≤ 1 := by omega
                    have hsmall : (age [a, b]).length ≤ 1 :=
                      age_len_le_one_of_small [a, b] (by simp) ⟨b, by simp, hb_le⟩
                    omega
                  have hbmem : b - 1 ∈ age [a, b] := by
                    by_cases ha : a ≤ 1
                    · simp [age, ha, show ¬ b ≤ 1 by omega]
                    · simp [age, ha, show ¬ b ≤ 1 by omega]
                  refine ⟨b - 1, hbmem, ?_⟩
                  omega
            | cons c tl =>
                simp at hlen
                omega
have hPs : P s := by
  refine TopologyReachable.inductionOn (t := topo) (motive := P) hs ?_ ?_
  · refine ⟨0, ({ id := "bolt_2", queue := 0, busy := [] } : BoltRuntime), ?_, ?_, rfl, rfl, by decide, by simp, ?_, ?_, ?_⟩
    · simp [initialTopologyState, topo]
    · simp [initialTopologyState, topo]
    · intro h
      omega
    · intro h
      simp at h
    · intro r hr
      simp at hr
  · intro before after hstep ih
    cases hstep with
    | tick ds routes_valid route_counts =>
      obtain ⟨clock, rt, hspouts, hbolts, hid, hq, hclock, hlen, hnear, hmin, hrem⟩ := ih
      have hsrc : ∀ d ∈ ds, d.1 = "sentences" ∧ d.2 = "bolt_2" := by
        intro d hd
        have hc := routes_valid d hd
        rcases hc with ⟨bundle, hbundle, hsource, htarget⟩
        have hbundle'' : bundle = { source := "sentences", targets := ["bolt_2"] } := by
          simpa [topo] using hbundle
        rw [hbundle''] at hsource htarget
        constructor
        · simpa using hsource.symm
        · simpa using htarget
      have hrouted : routedFrom ds "sentences" = ds.length := by
        exact routedFrom_of_source (fun d hd => (hsrc d hd).1)
      have harrLen : arrivalsAt ds "bolt_2" = ds.length :=
        arrivalsAt_eq_length_of_target ds (fun d hd => (hsrc d hd).2)
      have hmemBolts : ∀ rt'' ∈ before.bolts, rt''.id ∈ ["bolt_2"] := by
        intro rt'' hrt''
        have hrteq : rt'' = rt := by
          simpa [hbolts] using hrt''
        simpa [hrteq, hid]
      have hout0 := outputCount_lone_spout topo before
        ({ id := "sentences", interval := 100 } : Spout) clock ["bolt_2"]
        (by simp [topo]) hspouts (by decide) hmemBolts
      have hout : outputCount topo before "sentences" =
          if 100 ≤ clock + 1 then 1 else 0 := by
        simpa using hout0
      have hany :
          topo.routing.any
            (fun bundle => bundle.source == "sentences" && !bundle.targets.isEmpty) = true := by
        simp [topo]
      have hcount := route_counts "sentences" (by simp [topo])
      have hdsLen : ds.length = if 100 ≤ clock + 1 then 1 else 0 := by
        simpa [hany, hout, hrouted] using hcount
      have hbolts_e : (topologyTick topo before ds).bolts =
          [nextBoltRuntime bolt0 (arrivalsAt ds "bolt_2") rt] := by
        simp [topologyTick, topo, hbolts, hid, bolt0]
      have hspouts_e : (topologyTick topo before ds).spouts =
          [{ id := "sentences", clock := if 100 ≤ clock + 1 then 0 else clock + 1 }] := by
        simp [topologyTick, topo, hspouts, nextSpoutRuntime]
      by_cases hf : 100 ≤ clock + 1
      · have hds1 : ds.length = 1 := by
          simpa [hf] using hdsLen
        have harr1 : arrivalsAt ds "bolt_2" = 1 := by
          simpa [harrLen, hds1]
        have hbolts'' : (topologyTick topo before ds).bolts =
            [nextBoltRuntime bolt0 1 rt] := by
          simpa [harr1] using hbolts_e
        have hspouts'' : (topologyTick topo before ds).spouts =
            [{ id := "sentences", clock := 0 }] := by
          simpa [hf] using hspouts_e
        have hclock99 : clock = 99 := by omega
        have hlen_old_le1 : rt.busy.length ≤ 1 := hnear (by omega)
        have hagedlen_le1 : (age rt.busy).length ≤ 1 :=
          Nat.le_trans (age_length_le rt.busy) hlen_old_le1
        have hfree : 1 ≤ 2 - (age rt.busy).length := by omega
        have htaken : min (2 - (age rt.busy).length) 1 = 1 := Nat.min_eq_right hfree
        have hqnext : (nextBoltRuntime bolt0 1 rt).queue = 0 := by
          simp [nextBoltRuntime, hq, bolt0, boltStep, htaken]
        have hbusy_next : (nextBoltRuntime bolt0 1 rt).busy = age rt.busy ++ [150] := by
          simp [nextBoltRuntime, hq, bolt0, boltStep, htaken]
        refine ⟨0, nextBoltRuntime bolt0 1 rt, hspouts'', hbolts'', ?_, hqnext, by omega, ?_, ?_, ?_, ?_⟩
        · simp [nextBoltRuntime, hid]
        · rw [hbusy_next]
          simp
          omega
        · intro h
          exfalso
          omega
        · intro hnewlen
          rw [hbusy_next] at hnewlen ⊢
          cases hage : age rt.busy with
          | nil =>
              simp [hage] at hnewlen
          | cons r'' tail =>
              have hr''_age : r'' ∈ age rt.busy := by simp [hage]
              obtain ⟨u, hu, hgt, hru⟩ := mem_age hr''_age
              have hu150 := hrem u hu
              refine ⟨r'', ?_, ?_⟩
              · simp [hage]
              · omega
        · intro r'''' hr''''
          rw [hbusy_next] at hr''''
          simp at hr''''
          rcases hr'''' with hr''''age | hr''''eq
          · obtain ⟨u, hu, hgt, hru⟩ := mem_age hr''''age
            have hu150 := hrem u hu
            omega
          · subst r''''
            omega
      · have hds0 : ds.length = 0 := by
          simpa [hf] using hdsLen
        have harr0 : arrivalsAt ds "bolt_2" = 0 := by
          simpa [harrLen, hds0]
        have hbolts'' : (topologyTick topo before ds).bolts =
            [nextBoltRuntime bolt0 0 rt] := by
          simpa [harr0] using hbolts_e
        have hspouts'' : (topologyTick topo before ds).spouts =
            [{ id := "sentences", clock := clock + 1 }] := by
          simpa [hf] using hspouts_e
        have hclock_le98 : clock ≤ 98 := by omega
        have hqnext : (nextBoltRuntime bolt0 0 rt).queue = 0 := by
          simp [nextBoltRuntime, hq, bolt0, boltStep]
        have hbusy_next : (nextBoltRuntime bolt0 0 rt).busy = age rt.busy := by
          simp [nextBoltRuntime, hq, bolt0, boltStep]
        refine ⟨clock + 1, nextBoltRuntime bolt0 0 rt, hspouts'', hbolts'', ?_, hqnext, by omega, ?_, ?_, ?_, ?_⟩
        · simp [nextBoltRuntime, hid]
        · rw [hbusy_next]
          exact Nat.le_trans (age_length_le rt.busy) hlen
        · intro h50next
          rw [hbusy_next]
          by_cases h50old : 50 ≤ clock
          · exact Nat.le_trans (age_length_le rt.busy) (hnear h50old)
          · have hclock49 : clock = 49 := by omega
            by_cases hle1 : rt.busy.length ≤ 1
            · exact Nat.le_trans (age_length_le rt.busy) hle1
            · have hlen2 : rt.busy.length = 2 := by omega
              obtain ⟨u, hu, hule⟩ := hmin hlen2
              have hu1 : u ≤ 1 := by omega
              exact age_len_le_one_of_small rt.busy hlen ⟨u, hu, hu1⟩
        · intro hnewlen
          rw [hbusy_next] at hnewlen ⊢
          exact age_min_preserve hlen (fun hlen2 => hmin hlen2) hnewlen
        · intro r'' hr''
          rw [hbusy_next] at hr''
          exact age_rem_le hrem hr''
obtain ⟨clock, rt, hspouts, hbolts, hid, hq, hclock, hlen, hnear, hmin, hrem⟩ := hPs
intro rt'' hrt''
have hrteq : rt'' = rt := by
  simpa [hbolts] using hrt''
subst rt''
refine ⟨bolt0, ?_, ?_, ?_⟩
· simp [topo, bolt0]
· simp [bolt0, hid]
· simp [bolt0, hq]','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "bolt_2", processingTime := 150, threads := 2, queueCapacity := 10 }
  ],
  routing := [
    { source := "sentences", targets := ["bolt_2"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  intro s hs
  let bolt0 : Bolt :=
    { id := "bolt_2", processingTime := 150, threads := 2, queueCapacity := 10 }
  let P : TopologyState → Prop := fun st =>
    ∃ clock rt,
      st.spouts = [{ id := "sentences", clock := clock }] ∧
      st.bolts = [rt] ∧
      rt.id = "bolt_2" ∧
      rt.queue = 0 ∧
      clock ≤ 99 ∧
      rt.busy.length ≤ 2 ∧
      (50 ≤ clock → rt.busy.length ≤ 1) ∧
      (rt.busy.length = 2 → ∃ r ∈ rt.busy, r + clock ≤ 50) ∧
      (∀ r ∈ rt.busy, r + clock ≤ 150)
  have arrivalsAt_eq_length_of_target :
        ∀ ds : List (String × String),
          (∀ d ∈ ds, d.2 = "bolt_2") →
          arrivalsAt ds "bolt_2" = ds.length := by
  intro ds
  induction ds with
      | nil =>
          intro htarget
          simp [arrivalsAt]
      | cons d rest ih =>
          intro htarget
          have hd : d.2 = "bolt_2" := htarget d (by simp)
          have hrest : ∀ x ∈ rest, x.2 = "bolt_2" := by
            intro x hx
            exact htarget x (List.mem_cons_of_mem d hx)
          have hih :
              (List.filter (fun delivery : String × String => delivery.2 == "bolt_2") rest).length =
                rest.length := by
            simpa [arrivalsAt] using ih hrest
          have hdeq : (d.2 == "bolt_2") = true := by
            simpa [hd]
          simp [arrivalsAt, hdeq, hih]
  have age_len_le_one_of_small :
        ∀ (l : List Nat), l.length ≤ 2 → (∃ r, r ∈ l ∧ r ≤ 1) → (age l).length ≤ 1 := by
  intro l hlen hex
  cases l with
      | nil =>
          simp [age]
      | cons a tl =>
          cases tl with
          | nil =>
              simp [age]
          | cons b tl =>
              cases tl with
              | nil =>
                  rcases hex with ⟨r, hr, hrle⟩
                  simp at hr
                  rcases hr with rfl | rfl
                  · simp [age, hrle]
                  · by_cases ha : a ≤ 1
                    · simp [age, ha]
                    · simp [age, ha, hrle]
              | cons c tl =>
                  simp at hlen
                  omega
  have age_rem_le :
        ∀ {l : List Nat} {clock : Nat}, (∀ r ∈ l, r + clock ≤ 150) →
          ∀ r'' ∈ age l, r'' + (clock + 1) ≤ 150 := by
  intro l clock hrem r'' hr''
  obtain ⟨u, hu, hgt, hru⟩ := mem_age hr''
  have hu150 := hrem u hu
  omega
  have age_min_preserve :
        ∀ {l : List Nat} {clock : Nat}, l.length ≤ 2 →
          (l.length = 2 → ∃ r ∈ l, r + clock ≤ 50) →
          (age l).length = 2 →
          ∃ r'' ∈ age l, r'' + (clock + 1) ≤ 50 := by
  intro l clock hlen hmin hagelen
  cases l with
      | nil =>
          simp [age] at hagelen
      | cons a tl =>
          cases tl with
          | nil =>
              simp [age] at hagelen
          | cons b tl =>
              cases tl with
              | nil =>
                  have hmin_ab : ∃ r ∈ [a, b], r + clock ≤ 50 := hmin (by simp)
                  rcases hmin_ab with ⟨r, hr, hrle⟩
                  simp at hr
                  rcases hr with rfl | rfl
                  · have ha_gt : 1 < a := by
                      by_contra hnot
                      have ha_le : a ≤ 1 := by omega
                      have hsmall : (age [a, b]).length ≤ 1 :=
                        age_len_le_one_of_small [a, b] (by simp) ⟨a, by simp, ha_le⟩
                      omega
                    have hamem : a - 1 ∈ age [a, b] := by
                      simp [age, show ¬ a ≤ 1 by omega]
                    refine ⟨a - 1, hamem, ?_⟩
                    omega
                  · have hb_gt : 1 < b := by
                      by_contra hnot
                      have hb_le : b ≤ 1 := by omega
                      have hsmall : (age [a, b]).length ≤ 1 :=
                        age_len_le_one_of_small [a, b] (by simp) ⟨b, by simp, hb_le⟩
                      omega
                    have hbmem : b - 1 ∈ age [a, b] := by
                      by_cases ha : a ≤ 1
                      · simp [age, ha, show ¬ b ≤ 1 by omega]
                      · simp [age, ha, show ¬ b ≤ 1 by omega]
                    refine ⟨b - 1, hbmem, ?_⟩
                    omega
              | cons c tl =>
                  simp at hlen
                  omega
  have hPs : P s := by
    refine TopologyReachable.inductionOn (t := topo) (motive := P) hs ?_ ?_
    · refine ⟨0, ({ id := "bolt_2", queue := 0, busy := [] } : BoltRuntime), ?_, ?_, rfl, rfl, by decide, by simp, ?_, ?_, ?_⟩
      · simp [initialTopologyState, topo]
      · simp [initialTopologyState, topo]
      · intro h
        omega
      · intro h
        simp at h
      · intro r hr
        simp at hr
    · intro before after hstep ih
      cases hstep with
      | tick ds routes_valid route_counts =>
        obtain ⟨clock, rt, hspouts, hbolts, hid, hq, hclock, hlen, hnear, hmin, hrem⟩ := ih
        have hsrc : ∀ d ∈ ds, d.1 = "sentences" ∧ d.2 = "bolt_2" := by
          intro d hd
          have hc := routes_valid d hd
          rcases hc with ⟨bundle, hbundle, hsource, htarget⟩
          have hbundle'' : bundle = { source := "sentences", targets := ["bolt_2"] } := by
            simpa [topo] using hbundle
          rw [hbundle''] at hsource htarget
          constructor
          · simpa using hsource.symm
          · simpa using htarget
        have hrouted : routedFrom ds "sentences" = ds.length := by
          exact routedFrom_of_source (fun d hd => (hsrc d hd).1)
        have harrLen : arrivalsAt ds "bolt_2" = ds.length :=
          arrivalsAt_eq_length_of_target ds (fun d hd => (hsrc d hd).2)
        have hmemBolts : ∀ rt'' ∈ before.bolts, rt''.id ∈ ["bolt_2"] := by
          intro rt'' hrt''
          have hrteq : rt'' = rt := by
            simpa [hbolts] using hrt''
          simpa [hrteq, hid]
        have hout0 := outputCount_lone_spout topo before
          ({ id := "sentences", interval := 100 } : Spout) clock ["bolt_2"]
          (by simp [topo]) hspouts (by decide) hmemBolts
        have hout : outputCount topo before "sentences" =
            if 100 ≤ clock + 1 then 1 else 0 := by
          simpa using hout0
        have hany :
            topo.routing.any
              (fun bundle => bundle.source == "sentences" && !bundle.targets.isEmpty) = true := by
          simp [topo]
        have hcount := route_counts "sentences" (by simp [topo])
        have hdsLen : ds.length = if 100 ≤ clock + 1 then 1 else 0 := by
          simpa [hany, hout, hrouted] using hcount
        have hbolts_e : (topologyTick topo before ds).bolts =
            [nextBoltRuntime bolt0 (arrivalsAt ds "bolt_2") rt] := by
          simp [topologyTick, topo, hbolts, hid, bolt0]
        have hspouts_e : (topologyTick topo before ds).spouts =
            [{ id := "sentences", clock := if 100 ≤ clock + 1 then 0 else clock + 1 }] := by
          simp [topologyTick, topo, hspouts, nextSpoutRuntime]
        by_cases hf : 100 ≤ clock + 1
        · have hds1 : ds.length = 1 := by
            simpa [hf] using hdsLen
          have harr1 : arrivalsAt ds "bolt_2" = 1 := by
            simpa [harrLen, hds1]
          have hbolts'' : (topologyTick topo before ds).bolts =
              [nextBoltRuntime bolt0 1 rt] := by
            simpa [harr1] using hbolts_e
          have hspouts'' : (topologyTick topo before ds).spouts =
              [{ id := "sentences", clock := 0 }] := by
            simpa [hf] using hspouts_e
          have hclock99 : clock = 99 := by omega
          have hlen_old_le1 : rt.busy.length ≤ 1 := hnear (by omega)
          have hagedlen_le1 : (age rt.busy).length ≤ 1 :=
            Nat.le_trans (age_length_le rt.busy) hlen_old_le1
          have hfree : 1 ≤ 2 - (age rt.busy).length := by omega
          have htaken : min (2 - (age rt.busy).length) 1 = 1 := Nat.min_eq_right hfree
          have hqnext : (nextBoltRuntime bolt0 1 rt).queue = 0 := by
            simp [nextBoltRuntime, hq, bolt0, boltStep, htaken]
          have hbusy_next : (nextBoltRuntime bolt0 1 rt).busy = age rt.busy ++ [150] := by
            simp [nextBoltRuntime, hq, bolt0, boltStep, htaken]
          refine ⟨0, nextBoltRuntime bolt0 1 rt, hspouts'', hbolts'', ?_, hqnext, by omega, ?_, ?_, ?_, ?_⟩
          · simp [nextBoltRuntime, hid]
          · rw [hbusy_next]
            simp
            omega
          · intro h
            exfalso
            omega
          · intro hnewlen
            rw [hbusy_next] at hnewlen ⊢
            cases hage : age rt.busy with
            | nil =>
                simp [hage] at hnewlen
            | cons r'' tail =>
                have hr''_age : r'' ∈ age rt.busy := by simp [hage]
                obtain ⟨u, hu, hgt, hru⟩ := mem_age hr''_age
                have hu150 := hrem u hu
                refine ⟨r'', ?_, ?_⟩
                · simp [hage]
                · omega
          · intro r'''' hr''''
            rw [hbusy_next] at hr''''
            simp at hr''''
            rcases hr'''' with hr''''age | hr''''eq
            · obtain ⟨u, hu, hgt, hru⟩ := mem_age hr''''age
              have hu150 := hrem u hu
              omega
            · subst r''''
              omega
        · have hds0 : ds.length = 0 := by
            simpa [hf] using hdsLen
          have harr0 : arrivalsAt ds "bolt_2" = 0 := by
            simpa [harrLen, hds0]
          have hbolts'' : (topologyTick topo before ds).bolts =
              [nextBoltRuntime bolt0 0 rt] := by
            simpa [harr0] using hbolts_e
          have hspouts'' : (topologyTick topo before ds).spouts =
              [{ id := "sentences", clock := clock + 1 }] := by
            simpa [hf] using hspouts_e
          have hclock_le98 : clock ≤ 98 := by omega
          have hqnext : (nextBoltRuntime bolt0 0 rt).queue = 0 := by
            simp [nextBoltRuntime, hq, bolt0, boltStep]
          have hbusy_next : (nextBoltRuntime bolt0 0 rt).busy = age rt.busy := by
            simp [nextBoltRuntime, hq, bolt0, boltStep]
          refine ⟨clock + 1, nextBoltRuntime bolt0 0 rt, hspouts'', hbolts'', ?_, hqnext, by omega, ?_, ?_, ?_, ?_⟩
          · simp [nextBoltRuntime, hid]
          · rw [hbusy_next]
            exact Nat.le_trans (age_length_le rt.busy) hlen
          · intro h50next
            rw [hbusy_next]
            by_cases h50old : 50 ≤ clock
            · exact Nat.le_trans (age_length_le rt.busy) (hnear h50old)
            · have hclock49 : clock = 49 := by omega
              by_cases hle1 : rt.busy.length ≤ 1
              · exact Nat.le_trans (age_length_le rt.busy) hle1
              · have hlen2 : rt.busy.length = 2 := by omega
                obtain ⟨u, hu, hule⟩ := hmin hlen2
                have hu1 : u ≤ 1 := by omega
                exact age_len_le_one_of_small rt.busy hlen ⟨u, hu, hu1⟩
          · intro hnewlen
            rw [hbusy_next] at hnewlen ⊢
            exact age_min_preserve hlen (fun hlen2 => hmin hlen2) hnewlen
          · intro r'' hr''
            rw [hbusy_next] at hr''
            exact age_rem_le hrem hr''
  obtain ⟨clock, rt, hspouts, hbolts, hid, hq, hclock, hlen, hnear, hmin, hrem⟩ := hPs
  intro rt'' hrt''
  have hrteq : rt'' = rt := by
    simpa [hbolts] using hrt''
  subst rt''
  refine ⟨bolt0, ?_, ?_, ?_⟩
  · simp [topo, bolt0]
  · simp [bolt0, hid]
  · simp [bolt0, hq]

#print axioms topo_safe
','/opt/stormproof/checkrun/Check.lean:105:23: error: unknown tactic
/opt/stormproof/checkrun/Check.lean:35:48: error: unsolved goals
s : TopologyState
hs : TopologyReachable topo s
bolt0 : Bolt := { id := "bolt_2", processingTime := 150, threads := 2, queueCapacity := 10 }
P : TopologyState â†’ Prop :=
  fun st =>
    âˆƒ clock rt,
      st.spouts = [{ id := "sentences", clock := clock }] âˆ§
        st.bolts = [rt] âˆ§
          rt.id = "bolt_2" âˆ§
            rt.queue = 0 âˆ§
              clock â‰¤ 99 âˆ§
                rt.busy.length â‰¤ 2 âˆ§
                  (50 â‰¤ clock â†’ rt.busy.length â‰¤ 1) âˆ§
                    (rt.busy.length = 2 â†’ âˆƒ r, r âˆˆ rt.busy âˆ§ r + clock â‰¤ 50) âˆ§
                      âˆ€ (r : Nat), r âˆˆ rt.busy â†’ r + clock â‰¤ 150
âŠ¢ âˆ€ (ds : List (String Ã— String)),
    (âˆ€ (d : String Ã— String), d âˆˆ ds â†’ d.snd = "bolt_2") â†’ arrivalsAt ds "bolt_2" = ds.length
/opt/stormproof/checkrun/Check.lean:38:6: error: Invalid alternative name `nil`: Expected `mk`
/opt/stormproof/checkrun/Check.lean:41:6: error: Invalid alternative name `cons`: Expected `mk`
/opt/stormproof/checkrun/Check.lean:37:2: error: Alternative `mk` has not been provided
''topo_safe'' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
 Container stormproof-check-cce95f57 Creating 
 Container stormproof-check-cce95f57 Created',334318,1168,335487);
INSERT INTO "generation_runs" VALUES(28,'2026-12-13T18:26:44.652379+00:00','tencent/Hy4-flash:fireworks-ai','invalid',0,'Lean did not accept the generated proof.',200,'{"spouts":[{"id":"sentences","interval_ms":100}],"bolts":[{"id":"bolt_2","processing_time_ms":50,"threads":1,"queue_capacity":10},{"id":"bolt_3","processing_time_ms":50,"threads":1,"queue_capacity":10}],"edges":[{"id":"sentences-bolt_2","source":"sentences","target":"bolt_2"},{"id":"bolt_2-bolt_3","source":"bolt_2","target":"bolt_3"}]}','intro s hs
let ChainInv : TopologyState → Prop := fun state =>
  ∃ c d : Nat, ∃ started seen3 : Bool, ∃ rt2 rt3 : BoltRuntime,
    state.spouts = [{ id := "sentences", clock := c }] ∧
    state.bolts = [rt2, rt3] ∧
    rt2.id = "bolt_2" ∧
    rt3.id = "bolt_3" ∧
    c ≤ 99 ∧
    rt2.queue = 0 ∧
    rt3.queue = 0 ∧
    (if started = true then
      if c ≤ 49 then rt2.busy = [50 - c] else rt2.busy = []
    else rt2.busy = []) ∧
    (seen3 = true → started = true) ∧
    (if seen3 = true then
      (c ≤ 49 ∧ d = c + 50) ∨ (50 ≤ c ∧ d = c - 50)
    else 50 ≤ d) ∧
    (if seen3 = true then
      if d ≤ 49 then rt3.busy = [50 - d] else rt3.busy = []
    else rt3.busy = [])
suffices hchain : ChainInv s by
  dsimp [ChainInv] at hchain
  rcases hchain with ⟨c, d, started, seen3, rt2, rt3, hsp, hbolts, h2id, h3id, hc, hq2, hq3, hbusy2, hseen, hrel, hbusy3⟩
  intro rt hrt
  rw [hbolts] at hrt
  simp at hrt
  rcases hrt with rfl | rfl
  · refine ⟨{ id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 }, by simp [topo], ?_, ?_⟩
    · simpa [h2id]
    · simp [hq2]
  · refine ⟨{ id := "bolt_3", processingTime := 50, threads := 1, queueCapacity := 10 }, by simp [topo], ?_, ?_⟩
    · simpa [h3id]
    · simp [hq3]
refine TopologyReachable.inductionOn (motive := ChainInv) hs ?_ ?_
· dsimp [ChainInv]
  refine ⟨0, 50, false, false,
    { id := "bolt_2", queue := 0, busy := [] },
    { id := "bolt_3", queue := 0, busy := [] }, ?_⟩
  simp [initialTopologyState, topo]
· intro before after hstep ih
  dsimp [ChainInv] at ih ⊢
  rcases ih with ⟨c, d, started, seen3, rt2, rt3, hsp, hbolts, h2id, h3id, hc, hq2, hq3, hbusy2, hseen, hrel, hbusy3⟩
  cases hstep with
  | tick ds routes_valid route_counts =>
    have hsrc : ∀ d ∈ ds,
        (d.1 = "sentences" ∧ d.2 = "bolt_2") ∨
        (d.1 = "bolt_2" ∧ d.2 = "bolt_3") := by
      intro d hd
      rcases routes_valid d hd with ⟨bundle, hbundle, hsource, htarget⟩
      simp [topo] at hbundle
      rcases hbundle with rfl | rfl
      · right
        constructor
        · simpa using hsource.symm
        · simpa using htarget
      · left
        constructor
        · simpa using hsource.symm
        · simpa using htarget
    have hsplit_aux : ∀ (l : List (String × String)),
        (∀ d ∈ l,
          (d.1 = "sentences" ∧ d.2 = "bolt_2") ∨
          (d.1 = "bolt_2" ∧ d.2 = "bolt_3")) →
        arrivalsAt l "bolt_2" = routedFrom l "sentences" ∧
        arrivalsAt l "bolt_3" = routedFrom l "bolt_2" := by
      intro l
      induction l with
      | nil =>
          intro hvalid
          simp [arrivalsAt, routedFrom]
      | cons d rest ih =>
          intro hvalid
          have hd := hvalid d (by simp)
          have hrest : ∀ x ∈ rest,
              (x.1 = "sentences" ∧ x.2 = "bolt_2") ∨
              (x.1 = "bolt_2" ∧ x.2 = "bolt_3") := by
            intro x hx
            exact hvalid x (by simp [hx])
          have ih'' := ih hrest
          rcases d with ⟨src, tgt⟩
          rcases hd with hsen | hbol
          · rcases hsen with ⟨hs, ht⟩
            subst src
            subst tgt
            simp [arrivalsAt, routedFrom, ih''.1, ih''.2]
          · rcases hbol with ⟨hs, ht⟩
            subst src
            subst tgt
            simp [arrivalsAt, routedFrom, ih''.1, ih''.2]
    have hsplit := hsplit_aux ds hsrc
    have hmemBolts : ∀ rt ∈ before.bolts, rt.id ∈ ["bolt_2", "bolt_3"] := by
      intro rt hrt
      rw [hbolts] at hrt
      simp at hrt
      rcases hrt with rfl | rfl
      · simp [h2id]
      · simp [h3id]
    have houtSent : outputCount topo before "sentences" = if 100 ≤ c + 1 then 1 else 0 := by
      simpa using outputCount_lone_spout topo before { id := "sentences", interval := 100 } c
        ["bolt_2", "bolt_3"] (by simp [topo]) hsp (by decide) hmemBolts
    have hfireExpr : (if 100 ≤ c + 1 then 1 else 0) = if c = 99 then 1 else 0 := by
      by_cases hc99 : c = 99
      · simp [hc99]
      · have hn : ¬ 100 ≤ c + 1 := by omega
        simp [hc99, hn]
    have hrouteS : routedFrom ds "sentences" = outputCount topo before "sentences" := by
      simpa [topo] using route_counts "sentences" (by simp [topo])
    have harr2 : arrivalsAt ds "bolt_2" = if c = 99 then 1 else 0 := by
      rw [hsplit.1, hrouteS, houtSent, hfireExpr]
    have hfindNoSpB2 : topo.spouts.find? (fun sp => sp.id == "bolt_2") = none := by
      simp [topo]
    have hfindRtB2 : before.bolts.find? (fun rt => rt.id == "bolt_2") = some rt2 := by
      rw [hbolts]
      simp [h2id, h3id]
    have houtB2 : outputCount topo before "bolt_2" = completed rt2 := by
      simp [outputCount, hfindNoSpB2, hfindRtB2]
    have hcomp2 : completed rt2 = if (started = true ∧ c = 49) then 1 else 0 := by
      cases started with
      | false =>
          have hbusy : rt2.busy = [] := by simpa using hbusy2
          simp [completed, hbusy]
      | true =>
          by_cases hc49 : c = 49
          · subst c
            have hbusy : rt2.busy = [1] := by simpa using hbusy2
            simp [completed, hbusy]
          · by_cases hc_le : c ≤ 49
            · have hbusy : rt2.busy = [50 - c] := by simpa [hc_le] using hbusy2
              have hgt : 1 < 50 - c := by omega
              simp [completed, hbusy, hgt, hc49]
            · have hbusy : rt2.busy = [] := by simpa [hc_le] using hbusy2
              simp [completed, hbusy, hc49]
    have hrouteB2 : routedFrom ds "bolt_2" = outputCount topo before "bolt_2" := by
      simpa [topo] using route_counts "bolt_2" (by simp [topo])
    have harr3 : arrivalsAt ds "bolt_3" = if (started = true ∧ c = 49) then 1 else 0 := by
      rw [hsplit.2, hrouteB2, houtB2, hcomp2]
    by_cases hfire : c = 99
    · have ha2 : arrivalsAt ds "bolt_2" = 1 := by
        rw [har2]
        simp [hfire]
      have ha3 : arrivalsAt ds "bolt_3" = 0 := by
        rw [har3]
        simp [hfire]
      have hbusyOld2 : rt2.busy = [] := by
        cases started with
        | false =>
            simpa using hbusy2
        | true =>
            have hnle : ¬ c ≤ 49 := by omega
            simpa [hnle] using hbusy2
      let c'' := 0
      let d'' := d + 1
      let started'' := true
      let seen3'' := seen3
      let rt2'' := nextBoltRuntime { id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 } (arrivalsAt ds "bolt_2") rt2
      let rt3'' := nextBoltRuntime { id := "bolt_3", processingTime := 50, threads := 1, queueCapacity := 10 } (arrivalsAt ds "bolt_3") rt3
      have hsp'' : (topologyTick topo before ds).spouts = [{ id := "sentences", clock := c'' }] := by
        simp [topologyTick, topo, hsp, nextSpoutRuntime, c'', hfire]
      have hbolts'' : (topologyTick topo before ds).bolts = [rt2'', rt3''] := by
        simp [topologyTick, topo, hbolts, h2id, h3id, rt2'', rt3'']
      refine ⟨c'', d'', started'', seen3'', rt2'', rt3'', hsp'', hbolts'', ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
      · simp [rt2'', nextBoltRuntime, h2id]
      · simp [rt3'', nextBoltRuntime, h3id]
      · simp [c'']
      · simp [rt2'', nextBoltRuntime, boltStep, hq2, hbusyOld2, ha2]
      · simp [rt3'', nextBoltRuntime, boltStep, hq3, ha3]
      · have hb2next : rt2''.busy = [50] := by
          simp [rt2'', nextBoltRuntime, boltStep, hq2, hbusyOld2, ha2]
        simp [started'', c'', hb2next]
      · simp [seen3'', started'']
      · cases seen3 with
        | false =>
            have hd50 : 50 ≤ d := by simpa using hrel
            have : 50 ≤ d + 1 := by omega
            simpa [seen3'', d''] using this
        | true =>
            have hr : (c ≤ 49 ∧ d = c + 50) ∨ (50 ≤ c ∧ d = c - 50) := by
              simpa [seen3] using hrel
            have hd49 : d = 49 := by
              rcases hr with hleft | hright
              · omega
              · omega
            simp [seen3'', c'', d'', hd49]
      · cases seen3 with
        | false =>
            have hb3old : rt3.busy = [] := by simpa using hbusy3
            have hb3next : rt3''.busy = [] := by
              simp [rt3'', nextBoltRuntime, boltStep, hq3, ha3, hb3old]
            simpa [seen3'', hb3next]
        | true =>
            have hr : (c ≤ 49 ∧ d = c + 50) ∨ (50 ≤ c ∧ d = c - 50) := by
              simpa [seen3] using hrel
            have hd49 : d = 49 := by
              rcases hr with hleft | hright
              · omega
              · omega
            have hb3old : rt3.busy = [1] := by
              simpa [seen3, hd49] using hbusy3
            have hb3next : rt3''.busy = [] := by
              simp [rt3'', nextBoltRuntime, boltStep, hq3, ha3, hb3old, (age_singleton_le 1 (by omega))]
            have hnot : ¬ d + 1 ≤ 49 := by omega
            simpa [seen3'', d'', hnot, hb3next]
    · have ha2 : arrivalsAt ds "bolt_2" = 0 := by
        rw [har2]
        simp [hfire]
      have hnot100 : ¬ 100 ≤ c + 1 := by omega
      let c'' := c + 1
      let started'' := started
      let rt2'' := nextBoltRuntime { id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 } (arrivalsAt ds "bolt_2") rt2
      have hsp'' : (topologyTick topo before ds).spouts = [{ id := "sentences", clock := c'' }] := by
        simp [topologyTick, topo, hsp, nextSpoutRuntime, c'', hnot100]
      by_cases hdone : started = true ∧ c = 49
      · have hstartTrue : started = true := hdone.1
        have hc49 : c = 49 := hdone.2
        have ha3 : arrivalsAt ds "bolt_3" = 1 := by
          rw [har3]
          simp [hdone]
        let d'' := 0
        let seen3'' := true
        let rt3'' := nextBoltRuntime { id := "bolt_3", processingTime := 50, threads := 1, queueCapacity := 10 } (arrivalsAt ds "bolt_3") rt3
        have hbolts'' : (topologyTick topo before ds).bolts = [rt2'', rt3''] := by
          simp [topologyTick, topo, hbolts, h2id, h3id, rt2'', rt3'']
        have hb2old : rt2.busy = [1] := by
          simpa [hstartTrue, hc49] using hbusy2
        have hb3old : rt3.busy = [] := by
          cases seen3 with
          | false =>
              simpa using hbusy3
          | true =>
              have hr : (c ≤ 49 ∧ d = c + 50) ∨ (50 ≤ c ∧ d = c - 50) := by
                simpa [seen3] using hrel
              have hd99 : d = 99 := by
                rcases hr with hleft | hright
                · omega
                · omega
              have hnot : ¬ d ≤ 49 := by omega
              simpa [seen3, hnot] using hbusy3
        refine ⟨c'', d'', started'', seen3'', rt2'', rt3'', hsp'', hbolts'', ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
        · simp [rt2'', nextBoltRuntime, h2id]
        · simp [rt3'', nextBoltRuntime, h3id]
        · have : c + 1 ≤ 99 := by omega
          simpa [c''] using this
        · simp [rt2'', nextBoltRuntime, boltStep, hq2, ha2, hb2old, (age_singleton_le 1 (by omega))]
        · simp [rt3'', nextBoltRuntime, boltStep, hq3, ha3, hb3old]
        · have hb2next : rt2''.busy = [] := by
            simp [rt2'', nextBoltRuntime, boltStep, hq2, ha2, hb2old, (age_singleton_le 1 (by omega))]
          simp [started'', c'', hc49, hb2next]
        · simp [seen3'', started'', hstartTrue]
        · simp [seen3'', c'', d'', hc49]
        · have hb3next : rt3''.busy = [50] := by
            simp [rt3'', nextBoltRuntime, boltStep, hq3, ha3, hb3old]
          simpa [seen3'', d'', hb3next]
      · have ha3 : arrivalsAt ds "bolt_3" = 0 := by
          rw [har3]
          simp [hdone]
        let d'' := d + 1
        let seen3'' := seen3
        let rt3'' := nextBoltRuntime { id := "bolt_3", processingTime := 50, threads := 1, queueCapacity := 10 } (arrivalsAt ds "bolt_3") rt3
        have hbolts'' : (topologyTick topo before ds).bolts = [rt2'', rt3''] := by
          simp [topologyTick, topo, hbolts, h2id, h3id, rt2'', rt3'']
        refine ⟨c'', d'', started'', seen3'', rt2'', rt3'', hsp'', hbolts'', ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
        · simp [rt2'', nextBoltRuntime, h2id]
        · simp [rt3'', nextBoltRuntime, h3id]
        · have : c + 1 ≤ 99 := by omega
          simpa [c''] using this
        · simp [rt2'', nextBoltRuntime, boltStep, hq2, ha2]
        · simp [rt3'', nextBoltRuntime, boltStep, hq3, ha3]
        · cases started with
          | false =>
              have hb2old : rt2.busy = [] := by simpa using hbusy2
              have hb2next : rt2''.busy = [] := by
                simp [rt2'', nextBoltRuntime, boltStep, hq2, ha2, hb2old]
              simp [started'', hb2next]
          | true =>
              have hc_ne49 : c ≠ 49 := by
                intro hc49
                exact hdone ⟨rfl, hc49⟩
              by_cases hc_le : c ≤ 49
              · have hb2old : rt2.busy = [50 - c] := by simpa [hc_le] using hbusy2
                have hgt : 1 < 50 - c := by omega
                have hsub : (50 - c) - 1 = 50 - (c + 1) := by omega
                have hc_le'' : c + 1 ≤ 49 := by omega
                have hb2next : rt2''.busy = [50 - (c + 1)] := by
                  simpa [rt2'', nextBoltRuntime, boltStep, hq2, ha2, hb2old,
                    (age_singleton_gt (50 - c) hgt), hsub]
                simp [started'', c'', hc_le'', hb2next]
              · have hb2old : rt2.busy = [] := by simpa [hc_le] using hbusy2
                have hb2next : rt2''.busy = [] := by
                  simp [rt2'', nextBoltRuntime, boltStep, hq2, ha2, hb2old]
                have hc_le'' : ¬ c + 1 ≤ 49 := by omega
                simp [started'', c'', hc_le'', hb2next]
        · simpa [seen3'', started''] using hseen
        · cases seen3 with
          | false =>
              have hd50 : 50 ≤ d := by simpa using hrel
              have : 50 ≤ d + 1 := by omega
              simpa [seen3'', d''] using this
          | true =>
              have hstartTrue : started = true := hseen rfl
              have hr : (c ≤ 49 ∧ d = c + 50) ∨ (50 ≤ c ∧ d = c - 50) := by
                simpa [seen3] using hrel
              rcases hr with hleft | hright
              · have hc_ne49 : c ≠ 49 := by
                  intro hc49
                  exact hdone ⟨hstartTrue, hc49⟩
                have hc_le'' : c + 1 ≤ 49 := by omega
                have hdeq : d + 1 = c + 1 + 50 := by omega
                simp [seen3'', c'', d'', hc_le'', hdeq]
              · have hc_le98 : c ≤ 98 := by omega
                have hc_ge'' : 50 ≤ c + 1 := by omega
                have hdeq : d + 1 = c + 1 - 50 := by omega
                simp [seen3'', c'', d'', hc_ge'', hdeq]
        · cases seen3 with
          | false =>
              have hb3old : rt3.busy = [] := by simpa using hbusy3
              have hb3next : rt3''.busy = [] := by
                simp [rt3'', nextBoltRuntime, boltStep, hq3, ha3, hb3old]
              simpa [seen3'', hb3next]
          | true =>
              have hstartTrue : started = true := hseen rfl
              have hr : (c ≤ 49 ∧ d = c + 50) ∨ (50 ≤ c ∧ d = c - 50) := by
                simpa [seen3] using hrel
              rcases hr with hleft | hright
              · have hc_ne49 : c ≠ 49 := by
                  intro hc49
                  exact hdone ⟨hstartTrue, hc49⟩
                have hnotd : ¬ d ≤ 49 := by omega
                have hb3old : rt3.busy = [] := by
                  simpa [seen3, hnotd] using hbusy3
                have hb3next : rt3''.busy = [] := by
                  simp [rt3'', nextBoltRuntime, boltStep, hq3, ha3, hb3old]
                have hd''not : ¬ d + 1 ≤ 49 := by omega
                simpa [seen3'', d'', hd''not, hb3next]
              · have hc_le98 : c ≤ 98 := by omega
                by_cases hdle : d ≤ 49
                · have hdle48 : d ≤ 48 := by omega
                  have hgt : 1 < 50 - d := by omega
                  have hsub : (50 - d) - 1 = 50 - (d + 1) := by omega
                  have hb3old : rt3.busy = [50 - d] := by
                    simpa [seen3, hdle] using hbusy3
                  have hb3next : rt3''.busy = [50 - (d + 1)] := by
                    simpa [rt3'', nextBoltRuntime, boltStep, hq3, ha3, hb3old,
                      (age_singleton_gt (50 - d) hgt), hsub]
                  have hd''le : d + 1 ≤ 49 := by omega
                  simpa [seen3'', d'', hd''le, hb3next]
                · have hfalse : False := by omega
                  exact False.elim hfalse','import StormProof

open StormProof

def topo : StormProof.Topology := {
  spouts := [
    { id := "sentences", interval := 100 }
  ],
  bolts := [
    { id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 },
    { id := "bolt_3", processingTime := 50, threads := 1, queueCapacity := 10 }
  ],
  routing := [
    { source := "bolt_2", targets := ["bolt_3"] },
    { source := "sentences", targets := ["bolt_2"] }
  ]
}

theorem topo_safe : StormProof.topologySafetyGoal topo := by
  intro s hs
  let ChainInv : TopologyState → Prop := fun state =>
    ∃ c d : Nat, ∃ started seen3 : Bool, ∃ rt2 rt3 : BoltRuntime,
      state.spouts = [{ id := "sentences", clock := c }] ∧
      state.bolts = [rt2, rt3] ∧
      rt2.id = "bolt_2" ∧
      rt3.id = "bolt_3" ∧
      c ≤ 99 ∧
      rt2.queue = 0 ∧
      rt3.queue = 0 ∧
      (if started = true then
        if c ≤ 49 then rt2.busy = [50 - c] else rt2.busy = []
      else rt2.busy = []) ∧
      (seen3 = true → started = true) ∧
      (if seen3 = true then
        (c ≤ 49 ∧ d = c + 50) ∨ (50 ≤ c ∧ d = c - 50)
      else 50 ≤ d) ∧
      (if seen3 = true then
        if d ≤ 49 then rt3.busy = [50 - d] else rt3.busy = []
      else rt3.busy = [])
  suffices hchain : ChainInv s by
    dsimp [ChainInv] at hchain
    rcases hchain with ⟨c, d, started, seen3, rt2, rt3, hsp, hbolts, h2id, h3id, hc, hq2, hq3, hbusy2, hseen, hrel, hbusy3⟩
    intro rt hrt
    rw [hbolts] at hrt
    simp at hrt
    rcases hrt with rfl | rfl
    · refine ⟨{ id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 }, by simp [topo], ?_, ?_⟩
      · simpa [h2id]
      · simp [hq2]
    · refine ⟨{ id := "bolt_3", processingTime := 50, threads := 1, queueCapacity := 10 }, by simp [topo], ?_, ?_⟩
      · simpa [h3id]
      · simp [hq3]
  refine TopologyReachable.inductionOn (motive := ChainInv) hs ?_ ?_
  · dsimp [ChainInv]
    refine ⟨0, 50, false, false,
      { id := "bolt_2", queue := 0, busy := [] },
      { id := "bolt_3", queue := 0, busy := [] }, ?_⟩
    simp [initialTopologyState, topo]
  · intro before after hstep ih
    dsimp [ChainInv] at ih ⊢
    rcases ih with ⟨c, d, started, seen3, rt2, rt3, hsp, hbolts, h2id, h3id, hc, hq2, hq3, hbusy2, hseen, hrel, hbusy3⟩
    cases hstep with
    | tick ds routes_valid route_counts =>
      have hsrc : ∀ d ∈ ds,
          (d.1 = "sentences" ∧ d.2 = "bolt_2") ∨
          (d.1 = "bolt_2" ∧ d.2 = "bolt_3") := by
        intro d hd
        rcases routes_valid d hd with ⟨bundle, hbundle, hsource, htarget⟩
        simp [topo] at hbundle
        rcases hbundle with rfl | rfl
        · right
          constructor
          · simpa using hsource.symm
          · simpa using htarget
        · left
          constructor
          · simpa using hsource.symm
          · simpa using htarget
      have hsplit_aux : ∀ (l : List (String × String)),
          (∀ d ∈ l,
            (d.1 = "sentences" ∧ d.2 = "bolt_2") ∨
            (d.1 = "bolt_2" ∧ d.2 = "bolt_3")) →
          arrivalsAt l "bolt_2" = routedFrom l "sentences" ∧
          arrivalsAt l "bolt_3" = routedFrom l "bolt_2" := by
        intro l
        induction l with
        | nil =>
            intro hvalid
            simp [arrivalsAt, routedFrom]
        | cons d rest ih =>
            intro hvalid
            have hd := hvalid d (by simp)
            have hrest : ∀ x ∈ rest,
                (x.1 = "sentences" ∧ x.2 = "bolt_2") ∨
                (x.1 = "bolt_2" ∧ x.2 = "bolt_3") := by
              intro x hx
              exact hvalid x (by simp [hx])
            have ih'' := ih hrest
            rcases d with ⟨src, tgt⟩
            rcases hd with hsen | hbol
            · rcases hsen with ⟨hs, ht⟩
              subst src
              subst tgt
              simp [arrivalsAt, routedFrom, ih''.1, ih''.2]
            · rcases hbol with ⟨hs, ht⟩
              subst src
              subst tgt
              simp [arrivalsAt, routedFrom, ih''.1, ih''.2]
      have hsplit := hsplit_aux ds hsrc
      have hmemBolts : ∀ rt ∈ before.bolts, rt.id ∈ ["bolt_2", "bolt_3"] := by
        intro rt hrt
        rw [hbolts] at hrt
        simp at hrt
        rcases hrt with rfl | rfl
        · simp [h2id]
        · simp [h3id]
      have houtSent : outputCount topo before "sentences" = if 100 ≤ c + 1 then 1 else 0 := by
        simpa using outputCount_lone_spout topo before { id := "sentences", interval := 100 } c
          ["bolt_2", "bolt_3"] (by simp [topo]) hsp (by decide) hmemBolts
      have hfireExpr : (if 100 ≤ c + 1 then 1 else 0) = if c = 99 then 1 else 0 := by
        by_cases hc99 : c = 99
        · simp [hc99]
        · have hn : ¬ 100 ≤ c + 1 := by omega
          simp [hc99, hn]
      have hrouteS : routedFrom ds "sentences" = outputCount topo before "sentences" := by
        simpa [topo] using route_counts "sentences" (by simp [topo])
      have harr2 : arrivalsAt ds "bolt_2" = if c = 99 then 1 else 0 := by
        rw [hsplit.1, hrouteS, houtSent, hfireExpr]
      have hfindNoSpB2 : topo.spouts.find? (fun sp => sp.id == "bolt_2") = none := by
        simp [topo]
      have hfindRtB2 : before.bolts.find? (fun rt => rt.id == "bolt_2") = some rt2 := by
        rw [hbolts]
        simp [h2id, h3id]
      have houtB2 : outputCount topo before "bolt_2" = completed rt2 := by
        simp [outputCount, hfindNoSpB2, hfindRtB2]
      have hcomp2 : completed rt2 = if (started = true ∧ c = 49) then 1 else 0 := by
        cases started with
        | false =>
            have hbusy : rt2.busy = [] := by simpa using hbusy2
            simp [completed, hbusy]
        | true =>
            by_cases hc49 : c = 49
            · subst c
              have hbusy : rt2.busy = [1] := by simpa using hbusy2
              simp [completed, hbusy]
            · by_cases hc_le : c ≤ 49
              · have hbusy : rt2.busy = [50 - c] := by simpa [hc_le] using hbusy2
                have hgt : 1 < 50 - c := by omega
                simp [completed, hbusy, hgt, hc49]
              · have hbusy : rt2.busy = [] := by simpa [hc_le] using hbusy2
                simp [completed, hbusy, hc49]
      have hrouteB2 : routedFrom ds "bolt_2" = outputCount topo before "bolt_2" := by
        simpa [topo] using route_counts "bolt_2" (by simp [topo])
      have harr3 : arrivalsAt ds "bolt_3" = if (started = true ∧ c = 49) then 1 else 0 := by
        rw [hsplit.2, hrouteB2, houtB2, hcomp2]
      by_cases hfire : c = 99
      · have ha2 : arrivalsAt ds "bolt_2" = 1 := by
          rw [har2]
          simp [hfire]
        have ha3 : arrivalsAt ds "bolt_3" = 0 := by
          rw [har3]
          simp [hfire]
        have hbusyOld2 : rt2.busy = [] := by
          cases started with
          | false =>
              simpa using hbusy2
          | true =>
              have hnle : ¬ c ≤ 49 := by omega
              simpa [hnle] using hbusy2
        let c'' := 0
        let d'' := d + 1
        let started'' := true
        let seen3'' := seen3
        let rt2'' := nextBoltRuntime { id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 } (arrivalsAt ds "bolt_2") rt2
        let rt3'' := nextBoltRuntime { id := "bolt_3", processingTime := 50, threads := 1, queueCapacity := 10 } (arrivalsAt ds "bolt_3") rt3
        have hsp'' : (topologyTick topo before ds).spouts = [{ id := "sentences", clock := c'' }] := by
          simp [topologyTick, topo, hsp, nextSpoutRuntime, c'', hfire]
        have hbolts'' : (topologyTick topo before ds).bolts = [rt2'', rt3''] := by
          simp [topologyTick, topo, hbolts, h2id, h3id, rt2'', rt3'']
        refine ⟨c'', d'', started'', seen3'', rt2'', rt3'', hsp'', hbolts'', ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
        · simp [rt2'', nextBoltRuntime, h2id]
        · simp [rt3'', nextBoltRuntime, h3id]
        · simp [c'']
        · simp [rt2'', nextBoltRuntime, boltStep, hq2, hbusyOld2, ha2]
        · simp [rt3'', nextBoltRuntime, boltStep, hq3, ha3]
        · have hb2next : rt2''.busy = [50] := by
            simp [rt2'', nextBoltRuntime, boltStep, hq2, hbusyOld2, ha2]
          simp [started'', c'', hb2next]
        · simp [seen3'', started'']
        · cases seen3 with
          | false =>
              have hd50 : 50 ≤ d := by simpa using hrel
              have : 50 ≤ d + 1 := by omega
              simpa [seen3'', d''] using this
          | true =>
              have hr : (c ≤ 49 ∧ d = c + 50) ∨ (50 ≤ c ∧ d = c - 50) := by
                simpa [seen3] using hrel
              have hd49 : d = 49 := by
                rcases hr with hleft | hright
                · omega
                · omega
              simp [seen3'', c'', d'', hd49]
        · cases seen3 with
          | false =>
              have hb3old : rt3.busy = [] := by simpa using hbusy3
              have hb3next : rt3''.busy = [] := by
                simp [rt3'', nextBoltRuntime, boltStep, hq3, ha3, hb3old]
              simpa [seen3'', hb3next]
          | true =>
              have hr : (c ≤ 49 ∧ d = c + 50) ∨ (50 ≤ c ∧ d = c - 50) := by
                simpa [seen3] using hrel
              have hd49 : d = 49 := by
                rcases hr with hleft | hright
                · omega
                · omega
              have hb3old : rt3.busy = [1] := by
                simpa [seen3, hd49] using hbusy3
              have hb3next : rt3''.busy = [] := by
                simp [rt3'', nextBoltRuntime, boltStep, hq3, ha3, hb3old, (age_singleton_le 1 (by omega))]
              have hnot : ¬ d + 1 ≤ 49 := by omega
              simpa [seen3'', d'', hnot, hb3next]
      · have ha2 : arrivalsAt ds "bolt_2" = 0 := by
          rw [har2]
          simp [hfire]
        have hnot100 : ¬ 100 ≤ c + 1 := by omega
        let c'' := c + 1
        let started'' := started
        let rt2'' := nextBoltRuntime { id := "bolt_2", processingTime := 50, threads := 1, queueCapacity := 10 } (arrivalsAt ds "bolt_2") rt2
        have hsp'' : (topologyTick topo before ds).spouts = [{ id := "sentences", clock := c'' }] := by
          simp [topologyTick, topo, hsp, nextSpoutRuntime, c'', hnot100]
        by_cases hdone : started = true ∧ c = 49
        · have hstartTrue : started = true := hdone.1
          have hc49 : c = 49 := hdone.2
          have ha3 : arrivalsAt ds "bolt_3" = 1 := by
            rw [har3]
            simp [hdone]
          let d'' := 0
          let seen3'' := true
          let rt3'' := nextBoltRuntime { id := "bolt_3", processingTime := 50, threads := 1, queueCapacity := 10 } (arrivalsAt ds "bolt_3") rt3
          have hbolts'' : (topologyTick topo before ds).bolts = [rt2'', rt3''] := by
            simp [topologyTick, topo, hbolts, h2id, h3id, rt2'', rt3'']
          have hb2old : rt2.busy = [1] := by
            simpa [hstartTrue, hc49] using hbusy2
          have hb3old : rt3.busy = [] := by
            cases seen3 with
            | false =>
                simpa using hbusy3
            | true =>
                have hr : (c ≤ 49 ∧ d = c + 50) ∨ (50 ≤ c ∧ d = c - 50) := by
                  simpa [seen3] using hrel
                have hd99 : d = 99 := by
                  rcases hr with hleft | hright
                  · omega
                  · omega
                have hnot : ¬ d ≤ 49 := by omega
                simpa [seen3, hnot] using hbusy3
          refine ⟨c'', d'', started'', seen3'', rt2'', rt3'', hsp'', hbolts'', ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
          · simp [rt2'', nextBoltRuntime, h2id]
          · simp [rt3'', nextBoltRuntime, h3id]
          · have : c + 1 ≤ 99 := by omega
            simpa [c''] using this
          · simp [rt2'', nextBoltRuntime, boltStep, hq2, ha2, hb2old, (age_singleton_le 1 (by omega))]
          · simp [rt3'', nextBoltRuntime, boltStep, hq3, ha3, hb3old]
          · have hb2next : rt2''.busy = [] := by
              simp [rt2'', nextBoltRuntime, boltStep, hq2, ha2, hb2old, (age_singleton_le 1 (by omega))]
            simp [started'', c'', hc49, hb2next]
          · simp [seen3'', started'', hstartTrue]
          · simp [seen3'', c'', d'', hc49]
          · have hb3next : rt3''.busy = [50] := by
              simp [rt3'', nextBoltRuntime, boltStep, hq3, ha3, hb3old]
            simpa [seen3'', d'', hb3next]
        · have ha3 : arrivalsAt ds "bolt_3" = 0 := by
            rw [har3]
            simp [hdone]
          let d'' := d + 1
          let seen3'' := seen3
          let rt3'' := nextBoltRuntime { id := "bolt_3", processingTime := 50, threads := 1, queueCapacity := 10 } (arrivalsAt ds "bolt_3") rt3
          have hbolts'' : (topologyTick topo before ds).bolts = [rt2'', rt3''] := by
            simp [topologyTick, topo, hbolts, h2id, h3id, rt2'', rt3'']
          refine ⟨c'', d'', started'', seen3'', rt2'', rt3'', hsp'', hbolts'', ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
          · simp [rt2'', nextBoltRuntime, h2id]
          · simp [rt3'', nextBoltRuntime, h3id]
          · have : c + 1 ≤ 99 := by omega
            simpa [c''] using this
          · simp [rt2'', nextBoltRuntime, boltStep, hq2, ha2]
          · simp [rt3'', nextBoltRuntime, boltStep, hq3, ha3]
          · cases started with
            | false =>
                have hb2old : rt2.busy = [] := by simpa using hbusy2
                have hb2next : rt2''.busy = [] := by
                  simp [rt2'', nextBoltRuntime, boltStep, hq2, ha2, hb2old]
                simp [started'', hb2next]
            | true =>
                have hc_ne49 : c ≠ 49 := by
                  intro hc49
                  exact hdone ⟨rfl, hc49⟩
                by_cases hc_le : c ≤ 49
                · have hb2old : rt2.busy = [50 - c] := by simpa [hc_le] using hbusy2
                  have hgt : 1 < 50 - c := by omega
                  have hsub : (50 - c) - 1 = 50 - (c + 1) := by omega
                  have hc_le'' : c + 1 ≤ 49 := by omega
                  have hb2next : rt2''.busy = [50 - (c + 1)] := by
                    simpa [rt2'', nextBoltRuntime, boltStep, hq2, ha2, hb2old,
                      (age_singleton_gt (50 - c) hgt), hsub]
                  simp [started'', c'', hc_le'', hb2next]
                · have hb2old : rt2.busy = [] := by simpa [hc_le] using hbusy2
                  have hb2next : rt2''.busy = [] := by
                    simp [rt2'', nextBoltRuntime, boltStep, hq2, ha2, hb2old]
                  have hc_le'' : ¬ c + 1 ≤ 49 := by omega
                  simp [started'', c'', hc_le'', hb2next]
          · simpa [seen3'', started''] using hseen
          · cases seen3 with
            | false =>
                have hd50 : 50 ≤ d := by simpa using hrel
                have : 50 ≤ d + 1 := by omega
                simpa [seen3'', d''] using this
            | true =>
                have hstartTrue : started = true := hseen rfl
                have hr : (c ≤ 49 ∧ d = c + 50) ∨ (50 ≤ c ∧ d = c - 50) := by
                  simpa [seen3] using hrel
                rcases hr with hleft | hright
                · have hc_ne49 : c ≠ 49 := by
                    intro hc49
                    exact hdone ⟨hstartTrue, hc49⟩
                  have hc_le'' : c + 1 ≤ 49 := by omega
                  have hdeq : d + 1 = c + 1 + 50 := by omega
                  simp [seen3'', c'', d'', hc_le'', hdeq]
                · have hc_le98 : c ≤ 98 := by omega
                  have hc_ge'' : 50 ≤ c + 1 := by omega
                  have hdeq : d + 1 = c + 1 - 50 := by omega
                  simp [seen3'', c'', d'', hc_ge'', hdeq]
          · cases seen3 with
            | false =>
                have hb3old : rt3.busy = [] := by simpa using hbusy3
                have hb3next : rt3''.busy = [] := by
                  simp [rt3'', nextBoltRuntime, boltStep, hq3, ha3, hb3old]
                simpa [seen3'', hb3next]
            | true =>
                have hstartTrue : started = true := hseen rfl
                have hr : (c ≤ 49 ∧ d = c + 50) ∨ (50 ≤ c ∧ d = c - 50) := by
                  simpa [seen3] using hrel
                rcases hr with hleft | hright
                · have hc_ne49 : c ≠ 49 := by
                    intro hc49
                    exact hdone ⟨hstartTrue, hc49⟩
                  have hnotd : ¬ d ≤ 49 := by omega
                  have hb3old : rt3.busy = [] := by
                    simpa [seen3, hnotd] using hbusy3
                  have hb3next : rt3''.busy = [] := by
                    simp [rt3'', nextBoltRuntime, boltStep, hq3, ha3, hb3old]
                  have hd''not : ¬ d + 1 ≤ 49 := by omega
                  simpa [seen3'', d'', hd''not, hb3next]
                · have hc_le98 : c ≤ 98 := by omega
                  by_cases hdle : d ≤ 49
                  · have hdle48 : d ≤ 48 := by omega
                    have hgt : 1 < 50 - d := by omega
                    have hsub : (50 - d) - 1 = 50 - (d + 1) := by omega
                    have hb3old : rt3.busy = [50 - d] := by
                      simpa [seen3, hdle] using hbusy3
                    have hb3next : rt3''.busy = [50 - (d + 1)] := by
                      simpa [rt3'', nextBoltRuntime, boltStep, hq3, ha3, hb3old,
                        (age_singleton_gt (50 - d) hgt), hsub]
                    have hd''le : d + 1 ≤ 49 := by omega
                    simpa [seen3'', d'', hd''le, hb3next]
                  · have hfalse : False := by omega
                    exact False.elim hfalse

#print axioms topo_safe
','None Container stormproof-check-69b39653 Creating 
 Container stormproof-check-69b39653 Created',378105,2494,380599);
COMMIT;
