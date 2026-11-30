# SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
# Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
# =========================================================================
# Exact 2x2 singular-value oracle (independent of red_functor.bqn).
# SigmaOracle computes BOTH singular values of a 2x2 complex matrix
# EXACTLY (up to floating-point rounding) via the closed-form
# eigenvalues of AᴴA. It shares no code path with SigmaMin: no power
# iteration, no inverse iteration, no linear solve — closed form only.
# Complex numbers are length-2 ⟨re, im⟩ pairs; matrices are rank-3
# arrays of shape 2‿2‿2, as in operators/red_functor.bqn.
# =========================================================================

# --- Minimal complex primitives (local copies; independent code path) ---
CConj ← ×⟜1‿¯1
CMul  ← {⟨((⊑𝕩)×(⊑𝕨)) - ((1⊑𝕩)×(1⊑𝕨)), ((⊑𝕩)×(1⊑𝕨)) + ((1⊑𝕩)×(⊑𝕨))⟩}
CAbs2 ← {+´ ⋆⟜2 𝕩}

# --- Exact singular values of a 2x2 complex matrix ---
# 𝕩 = mat (2‿2‿2, complex entries as ⟨re, im⟩ pairs).
# Returns ⟨σ_min, σ_max⟩ (plain reals).
# Closed form: G = AᴴA is Hermitian 2x2 with real diagonal
#   g00 = |a00|² + |a10|²,  g11 = |a01|² + |a11|²,
#   g01 = conj(a00)·a01 + conj(a10)·a11.
# The eigenvalues of G are the roots of λ² − tr(G)·λ + det(G) = 0:
#   λ = (tr ± √((g00−g11)² + 4·|g01|²)) / 2,  σ = √λ.
# Tiny negative radicands / eigenvalues from floating-point roundoff
# are clamped to 0. These are TEST values on concrete matrices, not
# a proof of any general statement.
SigmaOracle ← {
  mat ← 𝕩
  a00 ← 0⊏(0⊏mat) ⋄ a10 ← 0⊏(1⊏mat) ⋄ a01 ← 1⊏(0⊏mat) ⋄ a11 ← 1⊏(1⊏mat)
  g00 ← (CAbs2 a00) + (CAbs2 a10)
  g11 ← (CAbs2 a01) + (CAbs2 a11)
  g01 ← ((CConj a00) CMul a01) + ((CConj a10) CMul a11)
  tr ← g00 + g11
  disc ← √ (0⌈ ((g00-g11)⋆2) + (4 × CAbs2 g01))
  lamMax ← (tr + disc) ÷ 2
  lamMin ← 0⌈ (tr - disc) ÷ 2
  ⟨√lamMin, √lamMax⟩
}
