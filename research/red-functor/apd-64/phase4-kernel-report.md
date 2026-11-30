# APD-64 FIN9 Kernel Invocation — Observed

LAKE_BUILD_EXIT: unavailable (lake/lean not present in execution environment)
AXIOM_AUDIT_EXIT: unavailable
FIN9_PROPERTIES_REGISTERED: 11
FIN9_KERNEL_THEOREMS: 0
FIN9_FORMAL_RECEIPTS: 0
FIN9_REJECTED_RECEIPTS: 0
ROOT_DEBT_BEFORE: 8
ROOT_DEBT_AFTER: 8
PROPOSITION_DEBT_BEFORE: 11
PROPOSITION_DEBT_AFTER: 11
LEDGER_ROOT: (none)
REGRESSION_FAILURES: 0

Blocker: the pinned toolchain (leanprover/lean4:v4.34.0-rc1) is not installed in this environment. `lake` and `lean` are absent.

Existing CI workflow (.github/workflows/ci.yml) contains a `lean` job that runs `lake build` and `lake env lean AxiomCheck.lean` and fails on sorryAx. No successful completion of that job is confirmed for HEAD b477938f or later.

Pending CI does not constitute successful proof discharge.

No formal receipts issued. No debt reduced. Production release untouched.

Evidence or Silence.