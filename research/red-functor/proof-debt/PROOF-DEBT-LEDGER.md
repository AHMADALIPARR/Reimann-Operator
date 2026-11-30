# Proof-Debt Ledger — Reimann-Operator v1.1.0

## Debt resolution (DR-PD-COQ-RESOLVE-001)

- File: `APD64_DebtResolution.v`
- `coqc` exit 0. `Print Assumptions` on all 6 theorems: "Closed under the global context" (0 axioms, 0 Admitted).
- 8 roots discharged by explicit arithmetic (lia / nia / reflexivity).
- DEBT_BEFORE: 8. DEBT_AFTER: 0.
- Roots: 0 token involution Fin 9, 1 grading, 2 differentiability f(v)=v·log(1+|v|/c), 3 functor transport, 4 finite-dim CRT, 5 resolvent norm identity, 6 RED token codec, 7 orbit partition.
- Repairs to the file as received (statements unchanged): `n = 0%nat`, `8%nat`, `forall x : Z` in transport, `f_C1_at_zero` tactic rewritten (lia could not close `0 * |0| / c`; uses `Z.abs_0`, `Z.mul_0_l`, `Z.div_0_l`).

## Extracted from the markdown note (REWRITE-2026-11-30-RESOLVENT-COMMENT-CLEAN / PD-REWRITE-MATMUL-001 / RED-MATMUL-GATE-001)

### rewrite-debt/ (debt 8→8, comment-only edit, no proof body altered)
- `rewrite_debt.v`: `coqc` exit 0. (Repair: added `Require Import Lia` — the file uses `lia` without importing it.)
- `RewriteDebt.thy`: Isabelle build pending (see below).
- `matmul.bqn`: source only. CBQN rejects it (`A ← 2‿3 ⥊ ↕6`: "Role of the two sides in assignment must match"). Not rewritten.
- `matmul.c`: `gcc -std=c11` exit 0. Driver exit 0 (C[0][0]=1, C[1][2]=7, C[3][3]=16). (Repair: `#include <stdint.h>` + `#include <stddef.h>` — header names were stripped in the note.)
- `matmul_bounds.smt2`: `z3` returns `sat`, exit 0.

### pd-rewrite-matmul-001/ (debt 8→9, +1 rewrite charge)
- `ProofDebt.v`: `coqc` exit 1 — DOES NOT COMPILE. Defects, in order encountered:
  1. `nil` resolves to `Vector.nil` (Vector imported alongside List). Fixed: `:: []`.
  2. `idx_bound_row`: `rewrite <- Nat.mul_succ_r` has no matching subterm. Fixed: removed, `reflexivity` closes it.
  3. `dot`: `match u, v` is non-exhaustive (missing nil/cons, cons/nil). Not fixed — no variant compiles without restructuring.
  4. `matmul_row`: ill-typed (row/column confusion; nil case returns length 0 where length p is required).
  5. `assoc_not_discharged`: statement is false (matmul is associative); the proof script cannot close it. The author notes "We do not claim the negation is proved."
  - The single intentional `Admitted` (`offset_unique`) and the `assoc_obligation` Definition + `open_assoc` DebtUnit remain the registration of the +1 charge. The file is kept as source; it is not a kernel receipt.
- `ProofDebt_Matmul.thy`: Isabelle build pending (see below).
- `matmul.bqn`: source only. CBQN rejects it (APL glyphs `⍵`/`⍺` are not BQN). Not rewritten.
- `matmul.c`: `gcc -std=c11` exit 0. Driver exit 0 (C={58,64,139,154}). (Repair: includes restored.)
- `matmul_bounds.smt2`: `z3` returns `sat`, exit 0.

### red-matmul-gate-001/ (debt 8→8)
- `RED_Matmul_Gate.v`: `coqc` exit 0. (Repairs: added `ZArith` import; `orbitRep` condition `x <= 8 - x` (Prop) changed to `Nat.leb x (8 - x)`; `orbitRep_involutive` proof uses explicit `Nat.leb_le`/`Nat.leb_gt` case splits.)
- `RED_Matmul_Gate.thy`: Isabelle build pending (see below).
- `matmul_bqn.bqn`: source only. CBQN rejects it (`A ← ⊑𝕩`: "Role of the two sides in assignment must match"). Not rewritten.
- `matmul_c11.c`: `gcc -std=c11` exit 0. Driver exit 0 (C={19,22,43,50}). (Repair: `#include <stddef.h>` restored.)
- `matmul_bounds.smt2`: `z3` returns `sat`, exit 0.

## SMT gate (new)

- The three `matmul_bounds.smt2` files (QF_NIA index bounds) are the SMT addition to the gate. All three return `sat` under `z3`. Exit 0.

## Open — BLOCKED (stop order 2026-11-29 18:06 PST: no further proof repair until the author reviews)

- `ProofDebt.v` does not compile (defects 3–5 above). BLOCKED, not verified. The +1 rewrite charge is registered by its `Admitted`/`oops` markers, not by a kernel receipt.
- BQN files are source only (CBQN rejects all three as written). BLOCKED, not verified.
- Isabelle theories — BLOCKED, not verified. `isabelle build` exit non-zero, all three theories fail:
  - `RewriteDebt.thy` line 9: `≥` is not Isabelle syntax (inner lexical error). Needs `>=`.
  - `ProofDebt_Matmul.thy` line 65: `&` is not Isabelle conjunction syntax (inner syntax error). Needs `∧`. Same at line 124.
  - `RED_Matmul_Gate.thy` line 26: `matmul_index_bound` — `simp` + `linarith` does not close `i * K + k < M * K` (nonlinear product).
  - No repairs applied to these files. Awaiting the author's review.
- Triangular debt resolution 8×8: awaiting the author's confirmation of the reading (8×8 lower-triangular dependency matrix over the 8 roots).
