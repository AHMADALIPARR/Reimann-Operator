<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0 -->
<!-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->

# Gate 8 — Legacy Proof Cleanup: Open Obligations (preserved explicitly)

**Gate:** v1.1.0 Gate 8 — Legacy proof cleanup.
**File:** `lean/RiemannDiracOperator.lean` (the original `lean/` track, NOT `lean-checked/`).
**Instruction:** "Attempt legitimate proof; if unproved/conjectural preserve
explicitly as open obligation. Do NOT delete merely to get zero-sorry."

**Verdict:** Both sorries are preserved explicitly as open obligations.
Neither was deleted, and neither was faked. The file still contains 2 sorries,
by design, with their status recorded here.

## Sorry 1 — `self_adjoint_spectrum_is_real` (line 99)

**Statement:** For a bounded self-adjoint operator `D : H →L[ℂ] H`
(⟨D u, v⟩ = ⟨u, D v⟩), every λ in the (custom) spectrum has λ.im = 0.

**Status:** TRUE theorem, but NOT proved. Open obligation with a documented
proof strategy (below).

**Why it is true:** For a self-adjoint operator, the whole spectrum is real.
This is standard functional analysis.

**Proof strategy (documented, not yet formalized):**
Let λ = a + bi with b = Im λ ≠ 0, and set A = D − aI (self-adjoint).
Then for every u:
  ‖(D − λI)u‖² = ‖Au‖² + b²‖u‖²  ≥  b²‖u‖².
The cross terms cancel because A is self-adjoint (⟨Au, u⟩ is real).
Hence D − λI is bounded below by |b|, so it is injective with closed range.
Its range has orthogonal complement ker((D − λI)*) = ker(D − λ̄I) = {0}
(since λ̄ is also non-real, D − λ̄I is bounded below, hence injective).
A closed subspace with trivial orthogonal complement is the whole space,
so D − λI is surjective. Hence bijective, so λ ∉ Spectrum D.
Contrapositive: λ ∈ Spectrum D ⟹ Im λ = 0.

**Why Mathlib's eigenvalue lemma does not suffice:** Mathlib has
`LinearMap.IsSymmetric.conj_eigenvalue_eq_self` (eigenvalues are real,
`Mathlib/Analysis/InnerProductSpace/Spectrum.lean`), but that is about
EIGENVALUES of a finite-dimensional symmetric linear map. The `Spectrum`
here is the full spectrum (non-bijectivity of D − λI), which includes the
continuous spectrum. The eigenvalue result does not prove the full-spectrum
claim. The bounded-below + closed-range + orthogonal-complement argument
above is required, and it is not a one-liner in Mathlib.

**What would be needed:** The norm identity above, bounded-below ⟹ closed
range, orthogonal-complement / adjoint for `ContinuousLinearMap`, and the
bounded inverse theorem (or the C*-algebra spectrum route, connecting the
custom `Spectrum` to Mathlib's `spectrum` for `H →L[ℂ] H`).

## Sorry 2 — `riemann_hypothesis_via_dirac_operator` (line 151)

**Statement:** Given the Dirac operator D with spectral correspondence,
every non-trivial zero s of ζ satisfies s.re = 1/2. (The Riemann Hypothesis.)

**Status:** CONJECTURAL. Open obligation. NOT provable from the hypotheses
as stated. This is the content of the Riemann Hypothesis itself.

**Why it is not provable here:** The proof reaches λ = s − 1/2 real
(λ.im = 0, from Sorry 1). But λ real only gives (s − 1/2).im = 0, i.e.
s.im = 0. It does NOT give s.re = 1/2. The step from "λ is real" to
"s.re = 1/2" requires the Connes trace formula (the distribution of
eigenvalues of D encoding the distribution of zeros, forcing all zeros
onto the critical line), which is NOT formalized and is essentially the
mathematical content of RH. The file's own comment admits this
("This final rewrite requires the full Trace Formula (Connes)").

**What would be needed:** A formalization of the Connes trace formula
for the adelic Dirac operator, and the positivity argument that forces
zeros onto the critical line. This is a research-level undertaking and is
the substance of the Riemann Hypothesis, not a gap that can be closed
by a local lemma.

## Disposition

- Both sorries remain in `lean/RiemannDiracOperator.lean`, explicitly
  preserved as open obligations. They were NOT deleted to manufacture
  a zero-sorry count.
- `lean-checked/` (the v1.1.0 checked track) is unaffected: it has
  0 sorry, and these two sorries live only in the legacy `lean/` track.
- Gate 8 is complete in the sense that both sorries were inspected and
  their dispositions are recorded here. The obligations themselves
  remain open.

**Recorded:** 2026-11-29. Pinned Mathlib v4.34.0-rc1.
