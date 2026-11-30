# Experimental Recursive Proof Laboratory — L500+

Independent worktree against `AHMADALIPARR/Reimann-Operator`.

## Status (2026-11-30)

This laboratory implements independently constructible skeletons for the L500+ mandate.
It does **not** claim:

- Discharge of the two open `sorry`s in `lean/RiemannDiracOperator.lean` (self-adjoint spectrum reality and spectral correspondence).
- Full cryptographic authentication with ML-DSA/SLH-DSA (environment OpenSSL is 3.0.x; algorithms require 3.5+).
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

## Outstanding (require pinned toolchain or external backends)

- Concrete instantiation of L500–L506 against QRA/Boolean/temporal/crypto state machines.
- Round-trip Lean ↔ C binary record proofs.
- SMT-LIB transition-system encoding and counterexample fixtures.
- OpenSSL dual-signature path (blocked on library version).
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
2. Obtain OpenSSL 3.5+ with ML-DSA-65 / SLH-DSA-SHA2-192s for the PQ twin harness.
3. Wire the binary record encoder/decoder to the existing C sources under `src/`.
4. Add SMT-LIB models for the temporal and admission transitions.
5. Produce actual verification receipts only after successful tool runs.
