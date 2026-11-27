# StormProof: From Informal Safety Arguments to Certified Proofs for Apache Storm

*StormProof thesis topic - LLM-guided certification of Storm topology safety*

**Master's Thesis Topic** | **6-8 months** | **Mathematical Engineering / Computer Science**

| Focus | Core property | Output |
|---|---|---|
| LLM-guided theorem proving for Storm safety | Queue-boundedness / absence of overload | Prototype + certified proofs + benchmark |

## Abstract

Apache Storm topologies process continuous streams of tuples through networks of spouts and bolts. In critical applications, a topology should be configured so that bolt queues do not grow beyond acceptable bounds, since persistent queue accumulation may lead to excessive latency, memory exhaustion, or data loss. Existing formal-verification approaches can model Storm topologies as finite-state systems and check overload safety for fixed configurations. This thesis investigates a complementary direction: using Large Language Models together with an interactive theorem prover, such as Lean, Coq, or Isabelle, to turn informal safety arguments about Storm topologies into machine-checked proof artifacts.

The student will define a small theorem-prover library for representative Storm concepts, including spouts, bolts, queues, processing threads, emission periods, processing times, and nondeterministic routing. A small set of queue-boundedness properties will first be proved manually for simple topology patterns. Then, an LLM-guided feedback loop will be developed: given a topology description and an informal proof sketch, the LLM proposes a formal theorem statement and proof script; the theorem prover checks the result; and any errors are used to guide proof repair. The expected outcome is a prototype pipeline and a benchmark of informal and certified proofs for selected Storm safety properties.

## Keywords

Large Language Models, Interactive theorem proving, Apache Storm, Formal verification, Stream processing, Queue-boundedness, Autoformalization

## Motivation

Apache Storm is used to process unbounded streams of data through topologies of spouts and bolts. When the load exceeds the processing capacity of one or more bolts, input queues may grow persistently, causing latency violations, memory pressure, or data loss. Formal verification can check whether a fixed Storm configuration is safe with respect to queue bounds. However, many safety arguments remain expressed informally, embedded in papers, proof sketches, or modelling assumptions. A theorem prover can turn these arguments into reusable machine-checked certificates, while an LLM may help bridge the gap between informal reasoning and formal proof scripts.

## Research idea

The thesis adapts the general idea of LLM-assisted proof certification to a concrete formal-methods problem: proving safety properties of Storm topologies. The student will formalize a small Storm semantics in a theorem prover and develop a loop in which an LLM proposes formal proofs, the theorem prover checks them, and prover errors are fed back to the LLM for repair. The aim is not to verify arbitrary industrial deployments, but to certify selected properties of representative topology patterns.

## Concrete scope

| Activity | Description |
|---|---|
| Formal model | Define a simplified semantics for spouts, bolts, queues, processing threads, emission periods, processing times, and routing choices. |
| Initial certified proofs | Manually prove a small set of core lemmas and safety properties for simple topologies, such as one spout/one bolt, chains, splits, joins, and fan-in/fan-out patterns. |
| LLM-guided loop | Build a pipeline that takes a topology description and an informal proof sketch, asks the LLM for a formalization, checks it with the theorem prover, and iteratively repairs failures. |
| Evaluation | Measure the number of proof obligations closed, the number of repair iterations, the types of errors encountered, and the amount of human intervention required. |

## Example proof obligations

- **Invariant preservation:** if all queues are initially below their bounds, each transition of the simplified Storm semantics preserves the bounds under specified timing and capacity assumptions.
- **Absence of overload:** for a selected topology configuration, no reachable state violates the queue-bound predicate.
- **Routing robustness:** queue bounds hold for all admissible nondeterministic routing choices in a small fan-out or fan-in pattern.
- **Abstraction lemmas:** aggregated counters for indistinguishable tuples and threads preserve the quantities needed for queue-boundedness reasoning.

## Expected outcomes

- A small theorem-prover library for a simplified semantics of Storm topologies.
- A benchmark of natural-language proof sketches paired with certified formal proofs.
- A prototype LLM-theorem-prover feedback loop for proof generation and repair.
- An empirical discussion of which Storm safety arguments are easiest or hardest to certify automatically.

## Student profile

The topic is suitable for students in Mathematical Engineering or Computer Science who are interested in logic, formal methods, proof assistants, verification of distributed systems, or AI-assisted programming. Prior experience with Lean, Coq, or Isabelle is useful but not strictly required if the student is motivated to learn a proof assistant. Programming experience and comfort with mathematical definitions are important.


