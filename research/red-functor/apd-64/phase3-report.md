# APD-64 Phase III Acceptance

SOURCE_BLOB: 5da7eaa1e6a77412d5375f69dc0808af76139ee4
SOURCE_BYTES: 5384

RESOLVED_ROOTS: 8
TYPED_PROPOSITIONS: 2
DEPENDENCY_EDGES: 0
RUNTIME_RECEIPTS: 2
KERNEL_RECEIPTS: 0
REJECTED_RECEIPTS: 1
REOPENED_DEBT: 1
DISCOVERED_DEBT: 0
DISCHARGED_DEBT: 1
FINAL_DEBT: 7
LEDGER_ROOT: (none)
AXIOM_AUDIT: n/a
REGRESSION_FAILURES: 0

Reconciliation:
- Prior receipt incorrectly bound to (2350,382) reopened (WRONG_SOURCE_SPAN).
- Receipt rebound to (2732,408) with tier 0x04.
- Rejected transaction preserved in phase3-obligations.json.

Discharged (runtime exhaustive arithmetic only):
- G0–G2: ι : Fin 9 → Fin 9, ι(x) = 8 − x (identity, injectivity, surjectivity).
- G3: Γ ∘ Γ = id on finite coefficient vectors.

Open:
- G4–G5 (grading linearity) not yet discharged.
- G6–G7 (differentiability of f(v) = v log(1 + |v|/c)) not kernel-checked.
- BQN encoding equivalence remains a separate unresolved obligation.
- No existing checked Lean project in the repository; kernel receipts remain 0.

Evidence or Silence.