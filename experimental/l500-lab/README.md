# Experimental Recursive Proof Laboratory — L500+

Independent worktree against `AHMADALIPARR/Reimann-Operator`.

## Status (2026-11-30)

This laboratory implements independently constructible skeletons for the L500+ mandate.
It does **not** claim:

- Discharge of the two open `sorry`s in `lean/RiemannDiracOperator.lean` (self-adjoint spectrum reality and spectral correspondence).
- Production cryptographic authentication (trusted key enrollment, real ELF/VM receipts). The PQ twin harness (`c/pq-twin/`) did run on a later host: OpenSSL 3.5.9, gcc 14.2.0, build exit 0, `./pq_twin` exit 0, output matches `receipt.txt`. Transcript: `c/pq-twin/transcript-ossl-3.5.9-2026-11-30.txt`. That run is a local defensive reference (ephemeral keys, synthetic artifact), not production authentication and not discharge of the L500 Lean crypto premise.
- Working Lean 4.14.0 + Mathlib check (Lean/lake not present in this sandbox).
- Actual ELF/VM certificate verification against the vanishing-calculator pipeline.
- Zero-sorry, zero-axiom, or zero-placeholder closure of any production obligation.

## Implemented components

| Component | Path | Notes |
|-----------|------|-------|
| Recursive Lean foundation L500–L506 | `lean/RecursiveClosure.lean` | Generic induction; concrete preservation premises undischarged |
| Temporally indexed linear quantum λ-calculus | `lean/QuantumLambda.lean` | Types and terms; preservation theorems open |
| Native C fixed-point ML scheduler | `c/ml_scheduler.c` | Integer features, perceptron updates, ranking; no Python |
| Canonical 145-byte binary record | `c/binary_record.c` | Big-endian encode; decode rejects truncation/bad magic |
| Verilog-A behavioral monitor | `verilog/l500_behavioral_monitor.va` | Voltage thresholds, clock sampling |
| SystemVerilog reference monitor | `verilog/l500_sv_monitor.sv` | Clocked admission logic |
| PQ twin dual-signature harness | `c/pq-twin/` | ML-DSA-65 + SLH-DSA-SHA2-192s, 48 Boolean cases, replay rejection; reproduced 2026-11-30 on OpenSSL 3.5.9 (see `transcript-ossl-3.5.9-2026-11-30.txt`) |

## Outstanding (require pinned toolchain or external backends)

- Concrete instantiation of L500–L506 against QRA/Boolean/temporal/crypto state machines.
- Round-trip Lean ↔ C binary record proofs.
- SMT-LIB transition-system encoding and counterexample fixtures.
- OpenSSL dual-signature path: reproduced 2026-11-30 on OpenSSL 3.5.9; `./pq_twin` exit 0, output matches `receipt.txt`. SMT checks in `admission.smt2`: z3 5.3.3 and cvc5 1.3.1 (`--incremental`) both UNSAT ×3, exit 0. Still a reference harness (synthetic artifact, ephemeral keys); does not discharge the L500 Lean crypto premise.
- Independent ELF/VM receipt verification.
- Exhaustive 48-case Boolean differential testing against existing corpus.
- Mutation, concurrency, and fresh-clone verification receipts.
- Hardware-monitor vs software-reference correspondence measurements.

## Anti-fabrication

No hardcoded field values are treated as empirical verification.
No empty functions are counted as implementations.
No library detection is counted as authentication.
Compiler success is not mathematical correctness.
Missing dependencies are not successful tests.

Original research claims and outstanding mathematical dependencies are preserved.

## Next steps

1. Install Lean 4.14.0 + Mathlib in a capable environment and check the Lean files.
2. PQ twin host run and `admission.smt2` UNSAT ×3 are recorded in `c/pq-twin/transcript-ossl-3.5.9-2026-11-30.txt`. Remaining work is integration: trusted verification keys, real ELF/VM receipts, and formal discharge of the L500 crypto premise against that concrete state.
3. Wire the binary record encoder/decoder to the existing C sources under `src/`.
4. Add SMT-LIB models for the temporal and admission transitions.
5. Produce actual verification receipts only after successful tool runs.
