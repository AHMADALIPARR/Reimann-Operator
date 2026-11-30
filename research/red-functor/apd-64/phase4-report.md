# APD-64 Phase IV Acceptance

LEAN_PROJECT_RESOLVED: yes (lean-checked/ on main)
LEAN_TOOLCHAIN: leanprover/lean4:v4.34.0-rc1
MATHLIB_REVISION: v4.34.0-rc1

SOURCE_REFERENCES: 8
TYPED_PROPOSITIONS: 5   (G0–G2 Token.lean; G3–G5 Grading.lean)
KERNEL_CHECKED_THEOREMS: 0   (lake build not executed; pending CI)
FORMAL_RECEIPTS: 0
RUNTIME_RECEIPTS: 2
REJECTED_PROMOTIONS: 1
AXIOM_AUDIT: pending lake env lean AxiomCheck.lean
DEBT_REOPENED: 1
DEBT_DISCHARGED: 0
DEBT_REMAINING: 8
LEDGER_ROOT: (none)
REGRESSION_FAILURES: 0

Reconciliation:
- Obligation ID=4 (span 2732,408) previously marked 0x05 on a runtime receipt only.
- Reopened: runtime_receipt ⇒ valid_kernel_receipt.
- Rejected transaction preserved.

Lean artifacts:
- ReimannOperatorChecked/APD64/Token.lean (G0–G2 already present; now imported into the checked project)
- ReimannOperatorChecked/APD64/Grading.lean (G3–G5)
- Main module updated to import both.

G6–G7 not yet formalized.
BQN equivalence remains a separate open obligation.
No kernel receipt issued until lake build + axiom audit succeed on the pinned toolchain.

Evidence or Silence.