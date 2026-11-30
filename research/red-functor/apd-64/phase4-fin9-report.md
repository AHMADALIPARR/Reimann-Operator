# APD-64 Phase IV Extension — Fin9 Acceptance

FIN9_DOMAIN_CARDINALITY: 9
FIN9_TYPED_PROPERTIES: 11   (resolution + involution + fixed-point + orbitRep)
FIN9_RESOLUTION_CASES: 9
FIN9_INVERSE_CASES: 9
FIN9_PAIR_CASES: 81
FIN9_FIXED_POINTS: 1
FIN9_ORBITS: 5
FIN9_POINTER_REFERENCES: 0
FIN9_KERNEL_THEOREMS: 0   (pending lake build on pinned toolchain)
FIN9_FORMAL_RECEIPTS: 0
FIN9_RUNTIME_RECEIPTS: 2
FIN9_INVOCATIONS: 0
FIN9_REJECTED_INVOCATIONS: 0
FIN9_REFINEMENT_STATUS: open
AXIOM_AUDIT: pending
DEBT_DISCHARGED: 0
DEBT_REMAINING: 8
LEDGER_ROOT: (none)

Artifacts:
- lean-checked/ReimannOperatorChecked/APD64/Fin9.lean
  Token := Fin 9
  resolveToken / encodeToken
  theorems: fin9_cardinality, resolve_encode, resolve_sound,
            resolve_reject, resolve_unique,
            tokenInv_involutive, tokenInv_injective,
            tokenInv_surjective, tokenInv_fixed,
            orbitRep_involution
- Incomplete orbit-equivalence theorem removed (contained sorry).
- Module imported into the checked project.

No kernel receipt issued. Lake build + AxiomCheck extension remain pending.
BQN and native C refinement remain separate open obligations.

Evidence or Silence.