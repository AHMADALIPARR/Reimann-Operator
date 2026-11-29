<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
     Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->
# Spectral Correspondence Boundary (ADR-008 Phase 9)

The boundary between what this repo proves, what it assumes, and what it
does not claim. The spectral correspondence is a hypothesis. The Riemann
Hypothesis is not admitted anywhere in this repo.

## 1. The correspondence is a hypothesis, not a theorem

`spectral_correspondence` is a field of the `RiemannDiracOperator` structure,
not a proven statement. In `lean/RiemannDiracOperator.lean` (line 80) and in
the checked copy `lean-checked/ReimannOperatorChecked/RiemannDiracOperator_checked.lean`
(line 59):

    spectral_correspondence : ∀ s : ℂ,
      (RiemannZeta.nonTrivialZero s) ↔
      (∃ λ ∈ Spectrum operator, λ = s - 1/2)

It is packaged as an assumption: to exhibit a `RiemannDiracOperator` you must
supply the correspondence. Nothing in the repo constructs such an operator
from first principles, and nothing proves the correspondence. Any theorem that
takes a `D : RiemannDiracOperator H` as an argument is conditional on it.

## 2. The critical-line theorem is conditional

`critical_line_of_dirac_operator` (checked, no sorry) says: given a
`RiemannDiracOperator` — which includes the correspondence as a field — every
non-trivial zero has `s.re = 1/2`. The proof is the standard chain: the
correspondence gives λ = s − 1/2 as an eigenvalue; self-adjointness makes λ
real; a real λ = s − 1/2 forces `s.re = 1/2`. The checked version proves the
self-adjointness step (`eigenvalue_im_eq_zero`) without sorry, and CI rejects
any `sorryAx` in the axioms.

What that theorem does NOT say: it does not say such an operator exists, it
does not say the correspondence holds, and it does not say the Riemann
Hypothesis is true. The existence of a Dirac operator with the spectral
correspondence is the open content. Stating the conditional theorem is honest;
dropping the condition would be admitting RH, and this repo does not do that.

## 3. The original file is a draft; the checked file is the gate

`lean/RiemannDiracOperator.lean` (the original) carries two sorries:

- `self_adjoint_spectrum_is_real` (line 99) — "follows from functional
  analysis (in Mathlib via `eigenvalue_eq_conj_eigenvalue`)".
- `riemann_hypothesis_via_dirac_operator` (line 151) — "requires the full
  Trace Formula (Connes)".

The original is a draft and is not what CI builds. `lean-checked/` is a
separate Lake project whose checked operator copy has zero `sorry` and zero
`admit` (verified by grep; CI also fails the build if `sorryAx` appears in
the axioms). The checked theorems are real; they are conditional on the
structure, as §2 says. Do not cite the original file's sorried theorems as
proofs, and do not cite the checked file's conditional theorems as
unconditional ones.

## 4. The prime-mode Hamiltonian does not imply a spectral proof

The Hamiltonian H from `docs/prime-mode-hamiltonian.md` (Phase 4) and the
Dirac operator D are different operators with different spectra:

| | Prime-mode Hamiltonian H | Dirac operator D |
|---|---|---|
| Spectrum | {k·ln p} over primes p and occupations k ≥ 0 — known, discrete per mode, positive real | {λ = s − 1/2} for non-trivial zeros s — the conjecture |
| What the trace gives | Tr(exp(−sH)) = ζ(s) for Re(s) > 1 | nothing yet — D is not constructed |
| Bounded? | No — unbounded in k per mode | The `→L[ℂ]` model in the original file is a bounded approximation, not D itself |
| Zeros? | H says nothing about the zeros. Its eigenvalues are log-prime energies, not zero imaginary parts. | D's eigenvalues would be the zeros' shifts — if D existed with the correspondence |

The trace identity is a statement about ζ(s) for Re(s) > 1, where the Euler
product converges. It does not extend to the critical line, it does not
locate a single zero, and it does not construct D. H and D are not the same
object, and no step in Phases 4–7 bridges them. The Hamiltonian is a glass-box
reference for the Euler product and the thermodynamics; it is not a spectral
proof of RH, and it is not presented as one.

## 5. What is proven, assumed, and not claimed

| Claim | Status | Where |
|---|---|---|
| A self-adjoint operator has real eigenvalues | Proven (checked, no sorry) | `lean-checked/`, `eigenvalue_im_eq_zero` |
| IF a Dirac operator with the correspondence exists, THEN every non-trivial zero is on the line | Proven, conditional (checked, no sorry) | `lean-checked/`, `critical_line_of_dirac_operator` |
| The spectral correspondence holds | Assumed (hypothesis, structure field) | `lean/RiemannDiracOperator.lean:80`, checked copy `:59` |
| Such a Dirac operator exists | Not proven, not claimed | — |
| The Riemann Hypothesis | Not admitted, not claimed | — |
| Tr(exp(−sH)) = ζ(s) for Re(s) > 1 | Proven by the Euler product (Phase 4) | `docs/prime-mode-hamiltonian.md` |
| H's spectrum locates the zeros | False — H's eigenvalues are k·ln p, not zero imaginary parts | `docs/prime-mode-hamiltonian.md` §4 |
| The F2 / Weil-bound lemmas prove anything about ζ(s) zeros | No — they are about function fields, an analogy, not a proof | `lean/RiemannGas/WeilBound.lean`, `riemann-gas/` |
| Z64(s) approximates ζ(s) with an explicit error | Proven, certified (Phase 6) | `docs/truncation-certificates.md` |

## 6. The rule

Any claim in this repo that would imply RH must name the assumption it
depends on. The assumption is the spectral correspondence (and, behind it,
the existence of the operator). A document, a Lean theorem, or a README line
that states a critical-line conclusion without naming the correspondence is
wrong, and it is fixed by adding the condition, not by strengthening the
claim. Evidence or silence.
