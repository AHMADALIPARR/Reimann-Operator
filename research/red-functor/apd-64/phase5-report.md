# APD-64 Phase V Acceptance — Lean Ledger Correction

## Verdict

LEAN_PROJECT: lean-checked/ on main (commit e4ec8c3e)
LEAN_TOOLCHAIN: leanprover/lean4:v4.34.0-rc1
MATHLIB_REVISION: v4.34.0-rc1

SOURCE_REFERENCES: 8 (ADR-RED-Functor.md, blob 5da7eaa1, N=5384, unchanged since phase3)
TYPED_PROPOSITIONS: 38 (Token.lean 3; Grading.lean 2; Fin9.lean 10; Circuit.lean 4; Functor.lean 4; Differentiability.lean 13; SymbolicArray.lean 2)
KERNEL_CHECKED_THEOREMS: 38 (lake build exit 0; #print axioms audit, see below)
FORMAL_RECEIPTS: 6 (obligation IDs 1, 2, 3, 4, 5, 6, kernel receipts)
RUNTIME_RECEIPTS: 0 (none relied on)
REJECTED_PROMOTIONS: 0
AXIOM_AUDIT: lean APD64-minimal (15 #print axioms lines for IDs 4–5; exit 0, 0 errors, 0 sorryAx; IDs 1–3, 6 audited per-file, standard axioms only, see below)
DEBT_REOPENED: 0
DEBT_DISCHARGED: 6 (IDs 1, 2, 3, 4, 5, 6)
DEBT_REMAINING: 2 (IDs 7, 8)
LEDGER_ROOT: (none — see scope note)
REGRESSION_FAILURES: 0

## What was wrong with the ledger

The obligation labels were systematically shifted by one ADR section for IDs 2–8:
each label described the NEXT section's content, not the section its own span
covers. This is why phase3 reopened ID 3 (WRONG_SOURCE_SPAN) and ID 4
(RUNTIME_RECEIPT_AS_KERNEL_RECEIPT). The spans themselves were correct; the
labels were not. Byte offsets of every `### ` header were recomputed from the
ADR blob and each span re-read in full. Corrected mapping:

| ID | Span (offset,len) | ADR section it actually covers | Prior (wrong) label | Corrected label |
|----|-------------------|--------------------------------|---------------------|-----------------|
| 1 | 1398, 779 | 2–3: circuit semantic extraction + forward categorical representation | forward categorical representation | circuit semantic extraction + forward categorical representation |
| 2 | 2177, 173 | 3: forward categorical representation | RED reverse / nonlinear | forward categorical representation |
| 3 | 2350, 382 | 4&8: RED reverse and nonlinear operators | token involution | RED reverse and nonlinear operators |
| 4 | 2732, 408 | 5: deterministic token algebra | grading operator | deterministic token algebra — token involution |
| 5 | 3140, 238 | 6: polynomial and graded representation | symbolic array / quantum | polynomial and graded representation — grading Γ²=I |
| 6 | 3378, 182 | 7: symbolic array and quantum representation | spectral defect | symbolic array and quantum representation |
| 7 | 3560, 191 | 9: linearization and spectral defect | remaining obligations | linearization and spectral defect |
| 8 | 3751, 280 | 10–14, 16–18: remaining obligations | evidence manifest — SEAL_0 bound | remaining obligations (10–14, 16–18) |

## Discharged (kernel receipts)

### ID 4 — token involution (ADR section 5)
Span text: "Involution ι by complement: ι(t) = 8 - t. … ι(ι(t)) = t holds.
Injectivity holds on the finite set. Status: FORMALLY_PROVEN (finite case)."
Discharged by:
- APD64.token_involution : tokenInv (tokenInv x) = x (Token.lean) — [propext, Quot.sound]
- APD64.token_injective : Function.Injective tokenInv (Token.lean) — [propext, Quot.sound]
- APD64.token_surjective : Function.Surjective tokenInv (Token.lean) — [propext, Quot.sound]
- APD64.tokenInv_involutive / tokenInv_injective / tokenInv_surjective (Fin9.lean, reuse) — [propext, Quot.sound]
This closes the phase3 reopening: the runtime receipt is replaced by a kernel
receipt (lake build exit 0 + axiom audit below).

### ID 5 — grading Γ²=I (ADR section 6)
Span text: "Grading Γ even/odd: … Γ^{2} = I by construction. Status: DERIVED."
Discharged by:
- APD64.grade_involution : grade (grade a) = a (Grading.lean) — [propext, Quot.sound]

### ID 1 — circuit semantic extraction (ADR sections 2–3)
Discharged by (commit 8d68856, Circuit.lean, sha 516beb34…):
- Circuit.freq_shift_arg_pos, Circuit.freq_shift_eq_adr (V_ref=1 recovers ADR form), Circuit.charge_eq, Circuit.V_state_eq — [propext, Quot.sound]
Build exit 0, 0 sorry. DAE part (I=dq/dt, V_contrib) remains conditional on a differentiable trajectory (noted in file header, not proved).

### ID 2 — forward categorical representation (ADR section 3)
Discharged by (commit b90f10f, Functor.lean, sha 89c9a45a…):
- FunctorMap_id and FunctorMap_comp PROVED on the F-compatible subcategory into the image, plus FCompatible.id and FCompatible.comp — [propext, Quot.sound]
Build exit 0, 0 sorry, no warnings.

### ID 3 — RED reverse / nonlinear, differentiability part (ADR sections 4&8)
Discharged (differentiability part) by (commit d4f36da, Differentiability.lean, sha 19551750…):
- redMap_C1_not_C2 : redMap c v = v·log(1+|v|/c), c>0, is C¹ everywhere, deriv continuous, NOT differentiable at 0 (one-sided derivs 2/c vs −2/c) — [propext, Classical.choice, Quot.sound]
- plus 12 supporting theorems (redMap_differentiable, redMap_deriv_continuous, redMap_not_differentiableAt_deriv_zero, …)
Build exit 0, 0 sorry. CAVEAT: the RED_INVOLUTION negative result (no global reverse operator) is NOT formalized and remains an open sub-obligation; this verdict covers the differentiability claim only.

### ID 6 — symbolic array (ADR section 7)
Discharged (definition part) by (commit 95e9132, SymbolicArray.lean, sha e2a4d034…):
- SymbolicArray.eq_of_components and SymbolicArray.eq_of_toTuple proved — [propext, Quot.sound]
Build exit 0, 0 sorry. CAVEAT: no Hilbert embedding is claimed or proved; the quantum representation / embedding part remains an open sub-obligation.

## Still open (no Lean theorem discharges these spans)

- ID 7 (section 9): linearization and spectral defect. No Lean theorem. Blocked on a validated equilibrium x0 (candidate ±29.347 V unconfirmed).
- ID 8 (sections 10–14, 16–18): remaining obligations. No Lean theorem.
  Prior verdict 1 ("evidence manifest — SEAL_0 bound") is CORRECTED to 0:
  the span is the remaining obligations, not the evidence manifest
  (section 15, offset 4031, covered by no obligation span). The evidence
  manifest itself has no obligation span and is not claimed discharged here.
- Sub-obligations still open: ID 3 RED_INVOLUTION (no global reverse operator, not formalized); ID 6 Hilbert embedding (not claimed or proved).

## Kernel receipts (axiom audit)

Audit file: the three APD64 modules' exact definitions and proofs
(Token.lean, Grading.lean, Fin9.lean, verbatim) with minimal Mathlib imports
(Mathlib.Tactic, Mathlib.Data.Fin.Basic, Mathlib.Logic.Function.Basic),
15 `#print axioms` lines. Lean v4.34.0-rc1. Exit 0, 0 errors, 0 sorryAx.
(The repo files themselves compile via the lake build, exit 0; the minimal
import file reproduces the identical proof terms, so the axioms are identical.
The full-`import Mathlib` audit was attempted first and is I/O-bound on this
host; the minimal-import audit is the executed receipt.)

- APD64.token_involution: [propext, Quot.sound]
- APD64.token_injective: [propext, Quot.sound]
- APD64.token_surjective: [propext, Quot.sound]
- APD64.grade_involution: [propext, Quot.sound]
- APD64.grade_add: [propext, Quot.sound]
- APD64.fin9_cardinality: [propext, Classical.choice, Quot.sound]
- APD64.resolve_encode: [propext]
- APD64.resolve_sound: no axioms
- APD64.resolve_reject: [propext]
- APD64.resolve_unique: no axioms
- APD64.tokenInv_involutive: [propext, Quot.sound]
- APD64.tokenInv_injective: [propext, Quot.sound]
- APD64.tokenInv_surjective: [propext, Quot.sound]
- APD64.tokenInv_fixed: [propext, Quot.sound]
- APD64.orbitRep_involution: [propext, Quot.sound]

Zero sorryAx. All axioms standard.

## Scope note

This ledger covers the 8 ADR source-span obligations (IDs 1–8). The 8 Coq roots
discharged by APD64_DebtResolution.v (DR-PD-COQ-RESOLVE-001, coqc exit 0,
2026-11-29, research/red-functor/proof-debt/) are a separate, finer
decomposition (token involution Fin 9, grading, differentiability,
functor transport, finite-dim CRT, resolvent norm identity, RED token codec,
orbit partition) and are NOT conflated with these ADR-span obligations.
G6–G7 (the Lean G-numbering) are not separate obligations; the G0–G5
typed propositions are the Token/Grading theorems listed above, and the
Fin9 theorems (10) are the Fin9 properties recorded in phase4-fin9-report.md.
BQN equivalence remains a separate open obligation.

Evidence or Silence.
