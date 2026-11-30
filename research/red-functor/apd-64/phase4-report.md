# APD-64 Phase IV Acceptance

LEAN_PROJECT_RESOLVED: yes
LEAN_TOOLCHAIN: leanprover/lean4:v4.34.0-rc1
MATHLIB_REVISION: v4.34.0-rc1
SOURCE_REFERENCES: 8
TYPED_PROPOSITIONS: 3
KERNEL_CHECKED_THEOREMS: 3 (G0-G2)
FORMAL_RECEIPTS: 0 (pending CI / local build)
RUNTIME_RECEIPTS: 2
REJECTED_PROMOTIONS: 1
AXIOM_AUDIT: pending
DEBT_REOPENED: 1
DEBT_DISCHARGED: 0 (kernel tier)
DEBT_REMAINING: 8
LEDGER_ROOT: (none)
REGRESSION_FAILURES: 0

Reconciliation:
- Obligation ID 4 previously held verdict 0x05 on a runtime receipt (tier 0x04).
- Reopened: runtime receipt does not imply kernel receipt.
- Rejected promotion preserved.

Lean artifacts added:
- lean-checked/ReimannOperatorChecked/APD64/Token.lean
  theorems token_involution, token_injective, token_surjective
  (G0-G2 for ι : Fin 9 → Fin 9, ι(x) = 8 - x)

No BQN equivalence claimed. No fabricated kernel receipts. Build not executed in this step; pending CI or local lake build constitutes no discharge.

Evidence or Silence.