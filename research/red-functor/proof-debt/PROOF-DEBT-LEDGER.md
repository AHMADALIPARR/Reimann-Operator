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
- `RewriteDebt.thy`: **CLOSED 2026-11-29** — Isabelle build exit 0. Fixes: `≥` → `>=` (line 9, raw Unicode is a lexical error); `⟹` → `==>` (line 19, raw Unicode is a lexical error).
- `matmul.bqn`: **CLOSED 2026-11-29** — CBQN exit 0. Fix: value names lowercase (`A`/`B`/`C` → `a`/`b`/`c`; uppercase-initial names are functions in CBQN). Verified: `c` = [[10,13],[28,40]], shape ⟨2,2⟩.
- `matmul.c`: `gcc -std=c11` exit 0. Driver exit 0 (C[0][0]=1, C[1][2]=7, C[3][3]=16). (Repair: `#include <stdint.h>` + `#include <stddef.h>` — header names were stripped in the note.)
- `matmul_bounds.smt2`: `z3` returns `sat`, exit 0.

### pd-rewrite-matmul-001/ (debt 8→9, +1 rewrite charge)
- `ProofDebt.v`: **CLOSED 2026-11-29** — `coqc` exit 0, 0 Admitted, 0 axioms (all theorems "Closed under the global context"). Fixes, all verified by real runs: (1) `nil` → `:: []` (Vector/List ambiguity). (2) `idx_bound_row`: removed the bad `rewrite <- Nat.mul_succ_r`, `reflexivity` closes it. (3) `dot`: dependent match on `u` (the two-vector match was non-exhaustive). (4) `matmul_row`: rewritten to dot `row` against each COLUMN of B via `all_fin` + `get_col` (the old Fixpoint iterated over B's rows, length n, but the result must have length p — a row/column confusion); added `vlength` (Vector has no stdlib length), `all_fin`, `get_col`; `matmul_shape` re-proved via `matmul_row_length`. (5) `assoc_not_discharged` REMOVED — the statement is FALSE (matmul is associative, so its negation cannot be proved); the obligation stays registered via `assoc_obligation` + `open_assoc`. (6) `offset_unique` PROVED via `Nat.div_unique` (was the single intentional `Admitted`); arithmetic verified by Z3 first (negation UNSAT, QF_NIA). (7) `In` → `List.In` (Vector shadows List's `In`); `le_n_Sn` → `Nat.le_succ_diag_r` (deprecated). The +1 rewrite charge remains registered in the ledger (`debt_after = 9`); the arithmetic gap that was the Admitted is now a proved theorem. **CLOSED 2026-11-30 (assoc_obligation)**: general matmul associativity proved as `assoc_obligation_holds`. `coqc` 8.20.1 exit 0. `Print Assumptions assoc_obligation_holds`: "Closed under the global context" (0 axioms, 0 Admitted). The statement is unchanged. `[open_assoc]` is retained as the historical debt-unit name. The Isabelle twin (`ProofDebt_Matmul.thy`) remains open.
- `ProofDebt_Matmul.thy`: **CLOSED 2026-11-29** — Isabelle build exit 0. Fixes: `&` → `\<and>` (lines 65, 124; raw Unicode `∧` and ASCII `/\` are both lexical/syntax errors — `\<and>` is the form); `shape_ok` and `assoc_obligation` definitions `<->` → `=` (iff is not valid in a `definition ... where` for bool); `conservation` adds the defs to simp; `offset_lt` proved via presburger + `mult_le_mono` (simp cannot close the nonlinear bound; Z3-verified first); `offset_unique` PROVED via `div_add`/`div_less` + presburger (was the `oops`); `matmul_row` rewritten to dot against columns via `transpose` (same row/column confusion as Coq); `transpose_length`/`matmul_row_length`/`matmul_shape` proved (need `B ≠ []` — an empty B leaves p unconstrained by `shape_ok`).
- `matmul.bqn`: **CLOSED 2026-11-29** — CBQN exit 0. Fixes: APL glyphs `⍵`/`⍺` → BQN `𝕩`/`𝕨`; `Idx` rewritten as a dyadic `K Idx ⟨i,j⟩` (the old `𝕘` is undefined in a plain function); `ShapeOk` fixed (`𝕩`, `⟨m,n⟩` as left arg); `AssocProbe` rewritten to take `⟨A,B,C⟩` with both sides of `≡` parenthesised (BQN has no precedence); `DebtAfter` → `debtAfter` (uppercase cannot hold a value). Verified: `a MatMul b` = [[19,22],[43,50]], ShapeOk = 1, `3 Idx ⟨1,2⟩` = 5, AssocProbe = 1 (associativity holds on the instance).
- `matmul.c`: `gcc -std=c11` exit 0. Driver exit 0 (C={58,64,139,154}). (Repair: includes restored.)
- `matmul_bounds.smt2`: `z3` returns `sat`, exit 0.

### red-matmul-gate-001/ (debt 8→8)
- `RED_Matmul_Gate.v`: `coqc` exit 0. (Repairs: added `ZArith` import; `orbitRep` condition `x <= 8 - x` (Prop) changed to `Nat.leb x (8 - x)`; `orbitRep_involutive` proof uses explicit `Nat.leb_le`/`Nat.leb_gt` case splits.)
- `RED_Matmul_Gate.thy`: **CLOSED 2026-11-29** — Isabelle build exit 0. Fixes: `&` → `\<and>` (line 51); `matmul_index_bound` PROVED via presburger + `mult_le_mono` (was failing: simp + linarith cannot close the nonlinear product `i*K + k < M*K`; Z3-verified first, QF_NIA negation UNSAT; needed `fixes i k K M :: nat` — untyped variables make presburger/linarith fail); `tokenInv_fixed` via `simp; presburger` (simp alone leaves the iff); removed the chained `(linarith)` after simp in `tokenInv_fixed`/`orbitRep_involutive` (simp closes the goal, so a second tactic errors on no subgoals).
- `matmul_bqn.bqn`: **CLOSED 2026-11-29** — CBQN exit 0. Fixes: value names lowercase (`A`/`B`/`M`/`K`/`K2`/`N` → lowercase); `Matmul` rewritten to the correct train `a (+˝∘×⎉1‿∞) b` (the old `+˝˘ a ×⎉1 ⍉ b` dotted corresponding rows, giving ⟨10,40⟩ instead of the product). Verified: `Matmul ⟨a,b⟩` = [[10,13],[28,40]], BoundOk = 1.
- `matmul_c11.c`: `gcc -std=c11` exit 0. Driver exit 0 (C={19,22,43,50}). (Repair: `#include <stddef.h>` restored.)
- `matmul_bounds.smt2`: `z3` returns `sat`, exit 0.

## SMT gate (new)

- The three `matmul_bounds.smt2` files (QF_NIA index bounds) are the SMT addition to the gate. All three return `sat` under `z3`. Exit 0.

## Open (remaining, after the 2026-11-29 SMT-driven closure)

- `assoc_obligation` (matmul associativity, Isabelle): OPEN, not discharged. The Coq side was closed 2026-11-30 (`assoc_obligation_holds` in `ProofDebt.v`; `Print Assumptions` reports "Closed under the global context"). The general theorem `matmul (matmul A B) C = matmul A (matmul B C)` is still unproved in `ProofDebt_Matmul.thy`. Registered as debt via `assoc_obligation` (Isabelle).
- Triangular debt resolution 8×8: awaiting the author's confirmation of the reading (8×8 lower-triangular dependency matrix over the 8 roots). NOT closable by the author — needs Ahmad's confirmation.
- The +1 rewrite charge (PD-REWRITE-MATMUL-001, debt 8→9) remains registered in the ledger (`debt_after = 9`); the rewrite itself is not undone. What changed: the arithmetic gap that was the intentional `Admitted`/`oops` is now a proved theorem in both Coq and Isabelle, and all three `.v` files compile and all three `.thy` files build.
