# APD-64 Phase V Acceptance — Lean Ledger Correction

## Verdict

LEAN_PROJECT: lean-checked/ on main (commit e4ec8c3e)
LEAN_TOOLCHAIN: leanprover/lean4:v4.34.0-rc1
MATHLIB_REVISION: v4.34.0-rc1

SOURCE_REFERENCES: 8 (ADR-RED-Functor.md, blob 5da7eaa1, N=5384, unchanged since phase3)
TYPED_PROPOSITIONS: 15 (Token.lean 3; Grading.lean 2; Fin9.lean 10)
KERNEL_CHECKED_THEOREMS: 15 (lake build exit 0; #print axioms audit, see below)
FORMAL_RECEIPTS: 2 (obligation IDs 4 and 5, kernel receipts)
RUNTIME_RECEIPTS: 0 (none relied on)
REJECTED_PROMOTIONS: 0
AXIOM_AUDIT: lean APD64-minimal (15 #print axioms lines; exit 0, 0 errors, 0 sorryAx)
DEBT_REOPENED: 0
DEBT_DISCHARGED: 2 (IDs 4, 5)
DEBT_REMAINING: 6 (IDs 1, 2, 3, 6, 7, 8)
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

## Still open (no Lean theorem discharges these spans)

- ID 1 (sections 2–3): forward/categorical representation. No Lean theorem.
- ID 2 (section 3): forward categorical representation. No Lean theorem.
- ID 3 (section 4&8): RED reverse / nonlinear. ADR states
  "RED_INVOLUTION: NOT_ESTABLISHED" and "No global reverse operator."
  No Lean theorem proves a RED reverse involution.
- ID 6 (section 7): symbolic array / quantum representation. No Lean theorem.
- ID 7 (section 9): linearization and spectral defect. No Lean theorem.
- ID 8 (sections 10–14, 16–18): remaining obligations. No Lean theorem.
  Prior verdict 1 ("evidence manifest — SEAL_0 bound") is CORRECTED to 0:
  the span is the remaining obligations, not the evidence manifest
  (section 15, offset 4031, covered by no obligation span). The evidence
  manifest itself has no obligation span and is not claimed discharged here.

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
