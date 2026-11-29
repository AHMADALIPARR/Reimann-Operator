<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
     Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->
# Ontology Evidence Classes (ADR-008 Phase 10)

Every claim in ADR-008 carries exactly one evidence class. The class names
the strength of the evidence, not the importance of the claim. A claim is
assigned the strongest class its evidence actually supports — no higher.
When the evidence changes, the class changes with it.

## 1. The eight classes

| Class | Criterion | What counts as evidence |
|---|---|---|
| EXACT_INTEGER | A finite integer computation, done in exact arithmetic (no floating point, no approximation), independently reproducible. | The integer result, plus a second independent computation that agrees (different language or method). |
| FORMALLY_PROVEN | The statement is proven, and the complete proof is recorded in the repo. | Either machine-checked in Lean/Coq/Isabelle with no `sorry`/`admit` (marked **machine-checked**), or written out step-by-step in the phase document with no gaps (marked **doc-proved**). Machine-checking is stronger; doc-proved is not machine-checked and must say so. |
| CONDITIONAL_THEOREM | Proven, but conditional on a stated hypothesis. | The proof (machine-checked or doc-proved) plus the hypothesis it depends on, named explicitly. |
| NUMERICALLY_VERIFIED | A numerical value verified by an independent computation to a stated tolerance. | The value, the independent computation, and the tolerance. A value checked only against itself is consistency, not verification, and is labeled as such. |
| APPROXIMATION | A numerical approximation with a certified rigorous error bound. | The approximation, the bound, and the proof of the bound. The bound is FORMALLY_PROVEN; the approximation is APPROXIMATION. |
| CONJECTURAL_BRIDGE | A claimed connection between two domains, stated as a hypothesis or an analogy, not proven. | The statement of the connection and the reason it is believed, with the missing step named. |
| UNRESOLVED | The status is not yet determined. | The question, and what would resolve it. |
| REJECTED | Tested and refuted, or corrected by the decider. | The refutation or the correction, and where the claim was withdrawn. |

## 2. Assignment of ADR-008 claims

| Claim | Class | Evidence |
|---|---|---|
| P64 is the first 64 primes, 2..311 | EXACT_INTEGER | `sedona-k/sedona.k` (genP64/checkP64); `kernels/ro_kernels.f90` (`ro_gen_p64`); `ro prime-check`; `tests/golden/ro_golden.txt` (`prime_check`) |
| ZM-02: M = 948892238557, residues [274, 652, 919, 472], cofactors, inverses [353, 806, 379, 435] | EXACT_INTEGER | `include/ro_crt.h`, `src/ro_crt.c`; `tests/fixtures/zm02_residues.json`; UORW `kernels/arithmetic/crt.janet`; UORW Modula-2 backend; UORW `proofs/formal/lean/ZMCandidates.lean` (`by decide`) |
| (a + b) mod M = 1111111110, by CRT and directly | EXACT_INTEGER | Same as above; `ro crt-check` |
| Goldilocks prime p = 2^64 − 2^32 + 1, fold 2^32 − 1 | EXACT_INTEGER | `sedona-k/sedona.k` |
| CRT isomorphism φ is a bijection; U is unitary (permutation matrix); tensor-product decomposition; D_CRT = U D U⁻¹ matrix elements | FORMALLY_PROVEN (doc-proved) | `docs/crt-operator-lifting.md` (proof written out; Lean formalization is Phase 8, blocked) |
| A self-adjoint operator has real eigenvalues | FORMALLY_PROVEN (machine-checked) | `lean-checked/`, `eigenvalue_im_eq_zero`; CI rejects `sorryAx` |
| Tr(exp(−sH_p)) = 1/(1−p^{−s}); Tr(exp(−sH)) = ζ(s) for Re(s) > 1 | FORMALLY_PROVEN (doc-proved) | `docs/prime-mode-hamiltonian.md` |
| U = −d/ds logZ; Var(H) = d²/ds² logZ; C = s²·Var(H) | FORMALLY_PROVEN (doc-proved) | `docs/thermodynamic-identities.md` (derivations shown) |
| Truncation bound: T(s) ≤ 1.00047925665 (s=2), ≤ 1.00000079553 (s=3), ≤ 1.00000000173 (s=4) | FORMALLY_PROVEN (doc-proved) | `docs/truncation-certificates.md` (Taylor inequality + explicit prime sum + integral bound, no PNT) |
| IF a Dirac operator with the correspondence exists, THEN every non-trivial zero is on the line | CONDITIONAL_THEOREM | `lean-checked/`, `critical_line_of_dirac_operator` (machine-checked, no sorry); hypothesis is the spectral correspondence |
| All non-trivial zeros are on the line, given such an operator | CONDITIONAL_THEOREM | `lean-checked/`, `all_nontrivial_zeros_on_line` (machine-checked, no sorry) |
| Z64(s) values at s = 2, 3, 4 (logZ, F, U, S) | NUMERICALLY_VERIFIED | `sedona-k/logs/run-thermo.txt`; independently recomputed in C, checked to 1e-12 (`docs/thermodynamic-identities.md`) |
| Var(H) and C at s = 2, 3, 4 | NUMERICALLY_VERIFIED | Computed independently in C from the P64 list (`docs/thermodynamic-identities.md`). Note: they derive from logZ, so agreement with U/S is consistency, not independent verification — the doc states this. |
| The 511 oracle zeros recomputed by the Fortran kernel | NUMERICALLY_VERIFIED | `ro oracle-check`; `data/zeta_zeros_oracle.txt` |
| Measured tail ratios at s = 2, 3, 4 | NUMERICALLY_VERIFIED | `docs/prime-mode-hamiltonian.md` (measured ratios, not bounds) |
| Z64(s) as an approximation of ζ(s), with certified error | APPROXIMATION | `docs/truncation-certificates.md` (the bound is FORMALLY_PROVEN; the approximation is certified by it) |
| ζ(3) = 1.202056903159594 as a stored numerical reference | APPROXIMATION | `docs/prime-mode-hamiltonian.md` (a reference, not a closed form) |
| The spectral correspondence (zeros ↔ eigenvalues of D) | CONJECTURAL_BRIDGE | `lean/RiemannDiracOperator.lean:80` (structure field); `docs/spectral-correspondence-boundary.md` §1 |
| The F2 / Weil-bound lemmas as an analogy for ζ(s) | CONJECTURAL_BRIDGE | `lean/RiemannGas/WeilBound.lean`; `riemann-gas/` (function fields, not ζ(s)) |
| Such a Dirac operator exists | CONJECTURAL_BRIDGE | Not constructed anywhere; the open content (`docs/spectral-correspondence-boundary.md` §2) |
| Lean formalization of CRT / PrimeGas / Operator (Phase 8) | UNRESOLVED | Blocked on the toolchain (`lean-checked/` never built here); needs a decision |
| Klong port feasibility (Phase 1 remaining) | UNRESOLVED | No Klong docs or interpreter in the repo; needs documentation |
| Whether the spectral correspondence can be proven | UNRESOLVED | The open content of the whole programme |
| Modula-2 belongs in Reimann-Operator | REJECTED | PR #7 closed unmerged on Ahmad's correction (UORW is Modula-2, Reimann-Operator is KCL); `docs/adr/ADR-008.md` |
| The prime-mode Hamiltonian H proves RH / locates the zeros | REJECTED | H's eigenvalues are k·ln p, not zero imaginary parts (`docs/spectral-correspondence-boundary.md` §4) |
| ζ(3) has a proven closed form, or is proven to lack one | REJECTED | A statement about current knowledge, not a theorem (`docs/truncation-certificates.md` §4) |

## 3. Rules for using the classes

- **One class per claim.** A claim does not carry two classes. If a claim has
  both a bound and a measurement, the bound is FORMALLY_PROVEN and the
  measurement is NUMERICALLY_VERIFIED, and they are listed as separate rows.
- **Doc-proved is not machine-checked.** A FORMALLY_PROVEN (doc-proved) claim
  must say so in the table. When Phase 8 machine-checks it, the class stays
  FORMALLY_PROVEN and the marker changes to machine-checked. The marker is
  the difference; the class is the same.
- **Consistency is not verification.** When two quantities derive from one
  intermediate (U, Var(H), C, S, F all derive from logZ), their agreement is
  consistency, and the table says so. A genuinely independent check is a
  different method, and it is future work until it exists.
- **A bound is not a ratio.** The truncation bound (FORMALLY_PROVEN) and the
  measured tail ratio (NUMERICALLY_VERIFIED) are separate rows. The ratio
  confirms the bound is tight; it is not the certificate.
- **REJECTED stays on the table.** A rejected claim is not deleted. It stays
  listed as REJECTED with its refutation, so nobody re-proposes it.
- **ADR-007 has its own REJECTED items** (the SU(2) density chain, the direct
  sum ⊕ carrier), recorded in `docs/adr/ADR-007.md`. They are not repeated
  here; this table is ADR-008.
