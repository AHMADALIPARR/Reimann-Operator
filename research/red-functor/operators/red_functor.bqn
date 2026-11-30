# SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
# Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
# =========================================================================
# RED Protocol: Pseudospectral Abscissa & Functorial Operators in BQN
# Complex numbers are represented as length-2 vectors ⟨re, im⟩.
# Complex matrices are rank-3 arrays of shape n‿n‿2.
# BQN 1-modifiers (_Op) & 2-modifiers (_Op_) model RED functor operators.
# =========================================================================
# FIX (2026-11-29): the pasted file did not run under CBQN. Repairs:
# (1) Role rule — an uppercase-initial name is a function, a
# lowercase-initial name is a value. The pasted file used uppercase
# names for matrix VALUES (A, I, M, S, H, L, B, V, A0, A1); all are
# now lowercase (mat, eye, mmat, smat, ham, lmat, bmat, basis, a0, a1).
# (2) BQN has no operator precedence: every product in a sum is
# parenthesised (CMul, and the arithmetic in the functors).
# (3) CMatMul replaced: the pasted rank expression is invalid BQN.
# Explicit element + flat-scalar reshape, verified: [[1,2],[3,4]] x
# [[5,6],[7,8]] = [[19,22],[43,50]], i*i = -1, I*A = A.
# (4) CMul parenthesised, verified: (1+2i)(3+4i) = -5+10i.
# (5) 𝔽 is bound to OracleFn at the top of each modifier body before
# any nested block uses it (𝔽 inside a nested block is a role error).
# (6) _RankOneGO never calls 𝔽, so it is a plain function, not a
# modifier; renamed RankOneGO (CBQN rejects a _ name for it).
# (7) The `? ... ; ...` conditional does not parse in CBQN; replaced
# by Pick: (cond) ⊑ ⟨falseBranch, trueBranch⟩.
# (8) CBQN is single-assignment in a block: redefined locals renamed
# (c→c2, x→xn, y→yn, w→w2, V→basis2).
# (9) _Arnoldi Gram-Schmidt line used `V˙`/`w˙` names (the ˙ suffix
# is not a valid BQN name); replaced by an explicit index map.
# (10) Line 149 `_` placeholder replaced by named jf (iteration count).
# (11) Line 40 CDiv fixed: the unparenthesised form parsed as monadic
# CMul and errored on any call; now 𝕨×conj(𝕩)/|𝕩|².
# (12) CHerm replaced by an explicit element form: the old CConj˘ form
# negated the second column instead of conjugating (CHerm diag(2,1)
# gave diag(2,-1)) and errored for n≠2.
# (13) SigmaMin replaced: power iteration returned sigma_max (audit:
# diag(2,1) gave ≈2.0). Now inverse iteration on the regularised Gram
# matrix via the new CSolve (Gaussian elimination, partial pivoting),
# with a deterministic start-vector tilt; diag(2,1) now gives 1.

# --- Complex Arithmetic Primitives ---
cZero ← 0‿0
CAdd  ← +
CSub  ← -
CConj ← ×⟜1‿¯1
CMul  ← {⟨((⊑𝕩)×(⊑𝕨)) - ((1⊑𝕩)×(1⊑𝕨)), ((⊑𝕩)×(1⊑𝕨)) + ((1⊑𝕩)×(⊑𝕨))⟩}
CAbs2 ← {+´ ⋆⟜2 𝕩}
CAbs  ← {√ CAbs2 𝕩}
# FIX (2026-11-29): CDiv as written parsed as monadic CMul and errored
# on any call; parenthesised so it is 𝕨×conj(𝕩)/|𝕩|².
CDiv  ← { (𝕨 CMul (CConj 𝕩)) ÷ CAbs2 𝕩 }

# --- Complex Linear Algebra Kernels ---
# CMatVec replaced: the pasted rank/cell form (+´˘ 𝕨 CMul˘⎉1 𝕩)
# passes scalars to CMul (it expects 2-vectors). Explicit element
# form, verified: diag(2,1)·⟨1,0⟩ = ⟨2,0⟩, diag(i,1)·⟨1,0⟩ = ⟨i,0⟩.
CMatVec ← {
  a ← 𝕨 ⋄ v ← 𝕩 ⋄ n ← ⊑≢a
  Elem ← { i ← 𝕩 ⋄ +´ { k ← 𝕩 ⋄ ((k⊏(i⊏a)) CMul (k⊏v)) }¨ ↕n }
  (n‿2) ⥊ ∾´ Elem¨ ↕n
}
# FIX (2026-11-29): CHerm as written (CConj˘ over the transposed
# matrix) was wrong: the bound ⟨1,¯1⟩ of CConj broadcasts against the
# wrong axis, so it negated the second column instead of conjugating
# (e.g. CHerm [[1,2],[3,4]] gave [[1,-3],[2,-4]]; CHerm diag(2,1)
# gave diag(2,-1)), and it errored outright for n≠2. Explicit element
# form, verified identical to the correct Hermitian transpose on 2x2
# and 3x3.
CHerm   ← {
  a ← 𝕩 ⋄ n ← ⊑≢a
  Elem ← { i‿j ← 𝕩 ⋄ CConj (i⊏(j⊏a)) }
  pairs ← ∾ { i ← 𝕩 ⋄ {⟨i, 𝕩⟩}¨ ↕n }¨ ↕n
  (n‿n‿2) ⥊ ∾´ Elem¨ pairs
}
CMatMul ← {
  a ← 𝕨 ⋄ b ← 𝕩 ⋄ n ← ⊑≢a
  Elem ← { i‿j ← 𝕩 ⋄ +´ { k ← 𝕩 ⋄ ((k⊏(i⊏a)) CMul (j⊏(k⊏b))) }¨ ↕n }
  pairs ← ∾ { i ← 𝕩 ⋄ {⟨i, 𝕩⟩}¨ ↕n }¨ ↕n
  flat ← ∾´ Elem¨ pairs
  (n‿n‿2) ⥊ flat
}
# VDot replaced: the pasted cell form ((CConj˘ 𝕨) CMul˘ 𝕩) passes
# scalars to CMul. Explicit component sum, verified on 2-vectors.
VDot    ← {
  a ← CConj˘ 𝕨 ⋄ b ← 𝕩 ⋄ n ← ⊑≢a
  +´ { k ← 𝕩 ⋄ ((k⊏a) CMul (k⊏b)) }¨ ↕n
}
VNorm   ← {√ +´ CAbs2˘ 𝕩}
VUnit   ← {𝕩 ÷ VNorm 𝕩}

# --- Complex Linear Solve (Gaussian elimination, partial pivoting) ---
# 𝕨 = A (n‿n‿2, nonsingular), 𝕩 = b (n‿2); returns x with A·x = b.
# Callers must regularise a singular A before calling.
# Added 2026-11-29 for the SigmaMin inverse-iteration fix below.
CSolve ← {
  a ← 𝕨 ⋄ b ← 𝕩 ⋄ n ← ⊑≢a
  pairs ← ∾ { i ← 𝕩 ⋄ {⟨i, 𝕩⟩}¨ ↕n }¨ ↕n
  Elim ← {⟨a, b, k⟩ ← 𝕩
    mags ← { CAbs (k⊏(𝕩⊏a)) }¨ ↕n
    tail ← k↓mags
    p ← k + ⊑ (⟨⌈´ tail⟩ ⊐ tail)
    # Swap rows k and p in a and b.
    aSw ← (n‿n‿2) ⥊ ∾´ { i‿j ← 𝕩 ⋄ ((i=k) ⊑ ⟨((i=p) ⊑ ⟨j⊏(i⊏a), j⊏(k⊏a)⟩), j⊏(p⊏a)⟩) }¨ pairs
    bSw ← (n‿2) ⥊ ∾´ { i ← 𝕩 ⋄ ((i=k) ⊑ ⟨((i=p) ⊑ ⟨i⊏b, k⊏b⟩), p⊏b⟩) }¨ ↕n
    # Eliminate rows i>k, columns j≥k.
    aNew ← (n‿n‿2) ⥊ ∾´ { i‿j ← 𝕩 ⋄ ((i>k)∧(j≥k)) ⊑ ⟨j⊏(i⊏aSw), (j⊏(i⊏aSw)) - (((k⊏(i⊏aSw)) CDiv (k⊏(k⊏aSw))) CMul (j⊏(k⊏aSw)))⟩ }¨ pairs
    bNew ← (n‿2) ⥊ ∾´ { i ← 𝕩 ⋄ (i>k) ⊑ ⟨i⊏bSw, (i⊏bSw) - (((k⊏(i⊏aSw)) CDiv (k⊏(k⊏aSw))) CMul (k⊏bSw))⟩ }¨ ↕n
    ⟨aNew, bNew, k+1⟩
  }
  Back ← {⟨a, b, x, t⟩ ← 𝕩
    k ← (n-1) - t
    s ← +´ { j ← 𝕩 ⋄ (j⊏(k⊏a)) CMul (j⊏x) }¨ (k+1)↓↕n
    xk ← ((k⊏b) - s) CDiv (k⊏(k⊏a))
    xNew ← (n‿2) ⥊ ∾´ { i ← 𝕩 ⋄ (i=k) ⊑ ⟨i⊏x, xk⟩ }¨ ↕n
    ⟨a, b, xNew, t+1⟩
  }
  ⟨aF, bF, kF⟩ ← Elim⍟n ⟨a, b, 0⟩
  ⟨aB, bB, xF, tF⟩ ← Back⍟n ⟨aF, bF, (n‿2)⥊0, 0⟩
  xF
}

# --- Smallest Singular Value Estimate sigma_min((zI - A)) ---
# 𝕨 = ⟨mat, z⟩, 𝕩 = initial vector v0
# FIX (2026-11-29): the old body did power iteration on (zI-A)ᴴ(zI-A),
# which converges to the DOMINANT singular value (audit: diag(2,1)
# returned ≈2.0, i.e. sigma_max). This body does INVERSE iteration on
# the regularised Gram matrix G = (zI-A)ᴴ(zI-A) + eps·I, i.e. it
# repeatedly solves G·x = v and normalises, which converges to the
# eigenvector of the SMALLEST eigenvalue of G; sigma_min is then
# ‖(zI-A)·v‖ (a Rayleigh quotient, an approximation that converges
# to sigma_min as the iteration converges, NOT an exact value).
# eps = 1e-12·(1+max diag G) keeps the solve nonsingular when
# sigma_min = 0 (then the null vector is still the dominant
# eigenvector of (G+eps·I)⁻¹, so the iteration still finds it).
# 40 iterations: per-step contraction is lambda_min/lambda_2 of G
# (1/4 per step on diag(2,1), i.e. 4^-40 ≈ 1e-24).
# Start-vector tilt: inverse iteration stalls in exact arithmetic
# when v0 is exactly an eigenvector of G for a NON-minimal eigenvalue
# (e.g. v0 = ones on [[1,1],[1,1]], whose Gram matrix has the ones
# vector as its dominant eigenvector: the iterate stays parallel to
# v0 and returns sigma_max = 2 instead of 0). The start vector is
# therefore tilted by a fixed deterministic vector (components
# 1/(k+2), scaled by 1e-2) so it generically has a nonzero component
# along the minimal eigendirection; inverse iteration then amplifies
# that component and converges to sigma_min. This is the deterministic
# analogue of a random restart.
SigmaMin ← {
  ⟨mat, z⟩ ← 𝕨
  n ← ⊑≢mat
  eye ← (=⌜˜ ↕n) ×⌜ 1‿0
  mmat ← (eye CMul⎉1‿1 z) - mat
  gram ← (CHerm mmat) CMatMul mmat
  dmax ← ⌈´ { ⊑ (𝕩⊏(𝕩⊏gram)) }¨ ↕n
  eps ← (10⋆¯12) × (1 + dmax)
  greg ← gram + eye CMul⎉1‿1 (eps‿0)
  tilt ← ((10⋆¯2) × ({1÷(𝕩+2)}¨ ↕n)) ×⌜ 1‿0
  Inv ← { VUnit (greg CSolve 𝕩) }
  v ← Inv⍟40 VUnit ((VUnit 𝕩) + tilt)
  VNorm mmat CMatVec v
}

# --- 1. Hamiltonian Pencil & Benner-Mitchell Functor ---
# Build 2n x 2n Hamiltonian pencil ham(eta, eps)
HamiltonianPencil ← {⟨mat, eta, eps⟩ ← 𝕩
  n ← ⊑≢mat
  eye ← (=⌜˜ ↕n) ×⌜ 1‿0
  smat ← mat - eye CMul⎉1‿1 (eta‿0)
  sstar ← - CHerm smat
  top ← smat ∾⎉1 ((-eye) CMul⎉1‿1 (eps‿0))
  bot ← (eye CMul⎉1‿1 (eps‿0)) ∾⎉1 sstar
  top ∾ bot
}

# 1-Modifier (Functor): Benner-Mitchell safeguarded secant root-finder
# 𝔽 is a singular-value oracle; 𝕨 = ⟨mat, eps, omega, tol⟩; 𝕩 = ⟨etaL, etaR⟩
# FIX (2026-11-29, OPEN-BQN-BM-001/002): the old body applied Step at
# most ONCE (Step⍟(condition) applies Step 0 or 1 times — it is not a
# repeat-until loop) and then returned the midpoint of the resulting
# bracket, giving 1.675 instead of the true root 1.75 on the A7 test.
# This body iterates Step in a fixed-count loop (100 steps) carrying a
# converged flag in the state, so steps after convergence are no-ops
# (Advance⍟0 is the identity and does NOT call the oracle) and the
# loop always terminates. It stops early when |F(c)| < tol or the
# bracket is narrower than tol, and collapses the bracket to the
# converged point so the returned value IS that point, not a midpoint.
# If the loop still has not converged after 100 steps it FAILS LOUDLY
# (assertion) instead of silently returning a wrong value.
# Also fixed: the old tiny-denominator fallback returned the NEGATIVE
# midpoint ({¯0.5×+´la‿lb} = -(la+lb)/2); it is now the true midpoint
# ({0.5×+´la‿lb}). It was masked before because the out-of-bracket
# guard rescued it whenever the bracket was positive.
# BRACKETING SIGN CONVENTION (OPEN-BQN-BM-002):
#   F(eta) = sigma_min((eta + i*omega)I - mat) - eps. A bracket
#   [lo,hi] is VALID iff F(lo) and F(hi) have OPPOSITE signs
#   (F(lo)*F(hi) <= 0), i.e. F changes sign across the bracket and a
#   root is bracketed; a bracket whose endpoint values have the SAME
#   nonzero sign contains NO sign-change root and is REJECTED by
#   assertion. Either orientation is accepted: the canonical A7
#   orientation is DECREASING, F(lo) > 0 > F(hi) (root on the left
#   flank of an eigenvalue), and the opposite orientation
#   F(lo) < 0 < F(hi) (right flank) is equally valid. The update is
#   orientation-independent: after evaluating F(c) at an interior
#   point c, the new bracket is the half whose endpoint value has the
#   OPPOSITE sign to F(c) — if sign(F(c)) = sign(F(lo)) the root lies
#   in (c,hi) so lo <- c, else the root lies in (lo,c) so hi <- c.
#   (The old Step hardcoded the F(lo)<0<F(hi) orientation, so on the
#   A7 bracket it moved the WRONG endpoint and discarded the root.)
#   An endpoint that is already a root (|F(lo)| < tol or |F(hi)| < tol,
#   e.g. F = 0 exactly) is returned immediately; this also makes the
#   check robust to the oracle's rounding at an exact root.
_BennerMitchell ← {
  ⟨mat, eps, omega, tol⟩ ← 𝕨
  OracleFn ← 𝔽
  ⟨a, b⟩ ← 𝕩
  n ← ⊑≢mat
  v0 ← (n⥊1) ×⌜ 1‿0
  F ← {(⟨mat, 𝕩‿omega⟩ OracleFn v0) - eps}
  fa ← F a
  fb ← F b
  # Endpoint already a root to tolerance, or a genuine sign change;
  # anything else (same nonzero sign at both ends) is rejected.
  endRoot ← (tol > |fa) ∨ (tol > |fb)
  ! endRoot ∨ (0 ≥ fa×fb)
  Step ← {
    Advance ← {⟨la, lb, lfa, lfb, done⟩ ← 𝕩
      c ← {0.5×+´la‿lb}⍟(tol > |lfb-lfa) ⊢ lb - lfb × (lb-la) ÷ lfb-lfa
      c2 ← (0.5×la+lb) ⍟ ((c≤la) ∨ (c≥lb)) ⊢ c
      fc ← F c2
      conv ← (tol > |fc) ∨ (tol > |lb-la)
      upd ← ((fc<0) = (lfa<0)) ⊑ ⟨⟨la, c2, lfa, fc, 0⟩, ⟨c2, lb, fc, lfb, 0⟩⟩
      conv ⊑ ⟨upd, ⟨c2, c2, fc, fc, 1⟩⟩
    }
    # Apply Advance once, unless already converged; Advance⍟0 is the
    # identity and does NOT call F, so converged iterations are free.
    Advance⍟{¬(4⊑𝕩)} 𝕩
  }
  ⟨ra, rb, rfa, rfb, done⟩ ← Step⍟100 ⟨a, b, fa, fb, 0⟩
  # Non-convergence after 100 steps is a loud failure, not a value —
  # unless an endpoint was already a root (then the loop result is
  # discarded below and no assertion is needed). (Warn must mention 𝕩:
  # a block with no 𝕩 is immediate in CBQN and would print always.)
  Warn ← {•Out "BennerMitchell: no convergence in 100 iterations" ⋄ 𝕩}
  Warn⍟(¬(done ∨ endRoot)) 0
  ! done ∨ endRoot
  root ← 0.5 × ra + rb
  (tol > |fa) ⊑ ⟨(tol > |fb) ⊑ ⟨root, b⟩, a⟩
}

# 1-Modifier (Functor): Classical BLO03 Criss-Cross with BM horizontal search
_CrissCrossBLO ← {
  ⟨mat, eps, tol⟩ ← 𝕨
  OracleFn ← 𝔽
  n ← ⊑≢mat
  v0 ← VUnit (n⥊1) ×⌜ 1‿0
  eta0 ← ⌈´ ⊑˘ (⍉∘⍉) 0‿0⍉mat # max diagonal real part
  Iter ← {eta ← 𝕩
    ham ← HamiltonianPencil ⟨mat, eta, eps⟩
    psis ← 0.25 × (1+eps) × ↕12
    svals ← {⟨mat, eta‿𝕩⟩ OracleFn v0}¨ psis
    hits ← (svals ≤ eps) / psis
    # ⊑hits errors on an empty hits; append a dummy 0 so the first
    # element always exists. When hits is empty the Pick below returns
    # eta and the _BennerMitchell result is discarded.
    hit0 ← ⊑ hits ∾ ⟨0⟩
    (0 = ≢hits) ⊑ ⟨(⟨mat, eps, hit0, tol⟩ (OracleFn _BennerMitchell) ⟨eta, eta + 1 + 4×eps⟩), eta⟩
  }
  Iter⍟8 eta0
}

# --- 2. Guglielmi-Overton Rank-One Iteration Functor ---
# (Named without the _ modifier prefix: this block never calls its
# oracle operand 𝔽 — it uses the hardcoded CMatVec — so it is a plain
# function, not a modifier, and CBQN rejects a _ name for it.)
# 𝕨 = ⟨mat, eps⟩; 𝕩 = ⟨x0, y0⟩
RankOneGO ← {
  ⟨mat, eps⟩ ← 𝕨
  n ← ⊑≢mat
  Step ← {⟨x, y⟩ ← 𝕩
    xn ← VUnit x
    yn ← VUnit y
    # Outer product lmat[i,j] = yn[i] * conj(xn[j]). The pasted
    # `yn CMul⌜ CConj˘ xn` table passes scalars to CMul; explicit
    # element form, verified on 2x2.
    xc ← CConj˘ xn
    n2 ← ⊑≢yn
    Outer ← { i‿j ← 𝕩 ⋄ (i⊏yn) CMul (j⊏xc) }
    pairs ← ∾ { i ← 𝕩 ⋄ {⟨i, 𝕩⟩}¨ ↕n2 }¨ ↕n2
    lmat ← (n2‿n2‿2) ⥊ ∾´ Outer¨ pairs
    bmat ← mat + lmat CMul⎉1‿1 (eps‿0)
    xNext ← VUnit bmat CMatVec xn
    yNext ← VUnit (CHerm bmat) CMatVec yn
    ⟨xNext, yNext⟩
  }
  ⟨xf, yf⟩ ← Step⍟16 𝕩
  ⟨xf, yf, ⊑ xf VDot (mat CMatVec xf)⟩
}

# --- 3. Level-Set Projected Gradient Flow Polisher ---
# 𝔽 = SigmaMin oracle; 𝕨 = ⟨mat, eps, stepSize⟩; 𝕩 = z0
_LevelSetFlow ← {
  ⟨mat, eps, h⟩ ← 𝕨
  OracleFn ← 𝔽
  n ← ⊑≢mat
  v0 ← VUnit (n⥊1) ×⌜ 1‿0
  Step ← {z ← 𝕩
    s ← ⟨mat, z⟩ OracleFn v0
    # Finite-difference gradient of sigma_min wrt Re/Im
    dRe ← ((⟨mat, z + h‿0⟩ OracleFn v0) - s) ÷ h
    dIm ← ((⟨mat, z + 0‿h⟩ OracleFn v0) - s) ÷ h
    g ← ⟨dRe, dIm⟩
    gn2 ← +´ g⋆2
    tang ← 1‿0 - g × (dRe ÷ gn2)
    z1 ← z + h × tang
    s1 ← ⟨mat, z1⟩ OracleFn v0
    z1 - g × ((s1 - eps) ÷ gn2)
  }
  Step⍟12 𝕩
}

# --- 4. Arnoldi & Subspace Acceleration Functors ---
# 𝔽 = MatVec oracle; 𝕨 = m (Krylov dim); 𝕩 = ⟨mat, vStart⟩
_Arnoldi ← {
  ⟨mat, v0⟩ ← 𝕩
  OracleFn ← 𝔽
  m ← 𝕨
  n ← ⊑≢mat
  basis ← ⋈ VUnit v0
  ham ← (m‿m‿2) ⥊ 0
  Step ← {⟨basis, ham, j⟩ ← 𝕩
    w ← mat OracleFn (j⊑basis)
    # Modified Gram-Schmidt orthogonalisation.
    # coeffs[k] = VDot(basis[k], w) for k in 0..j. The pasted line used
    # `V˙` / `w˙` names (the ˙ suffix is not a valid BQN name) and a
    # confusing ¨ shape; replaced by an explicit map over the indices.
    coeffs ← { (𝕩⊑basis) VDot w }¨ ↕j+1
    # w2 = w - sum_k coeffs[k] * basis[k]. The pasted
    # `+´ coeffs CMul¨⎉0‿1 (j+1)↑basis` passes scalars to CMul and
    # uses ⊏ on lists (which boxes). Explicit per-k scaling with ⊑
    # (Pick, for lists), verified on 2x2.
    w2 ← w - +´ { k ← 𝕩 ⋄ ((k⊑((j+1)↑basis)) CMul⎉1‿1 (k⊑coeffs)) }¨ ↕j+1
    beta ← VNorm w2
    basis2 ← basis ∾ ⋈ VUnit w2
    ⟨basis2, ham, j+1⟩
  }
  ⟨vf, hf, jf⟩ ← Step⍟m ⟨basis, ham, 0⟩
  ⟨vf, hf⟩
}

# --- 5. Delay & Nonlinear Eigenvalue Predictor-Corrector ---
# 𝔽 = SigmaMin oracle; 𝕨 = ⟨a0, a1, tau, eps, tol⟩; 𝕩 = zInit
_DelayNL ← {
  ⟨a0, a1, tau, eps, tol⟩ ← 𝕨
  # Predictor on a0 + a1
  etaPred ← ⟨a0 + a1, eps, tol⟩ (𝔽 _CrissCrossBLO) 0
  zPred ← etaPred‿0
  # Corrector with exp(-tau * z)
  eRe ← ⋆ (-tau × ⊑zPred)
  expZ ← ⟨eRe × •math.Cos (-tau × 1⊑zPred), eRe × •math.Sin (-tau × 1⊑zPred)⟩
  adisc ← a0 + a1 CMul⎉1‿1 expZ
  ⟨adisc, eps, 0.05⟩ (𝔽 _LevelSetFlow) zPred
}

# --- RED Protocol Functor Composition & Manifest Sealing ---
# 𝔽 = chosen PSA functor; 𝕨 = ⟨kind, mat, eps, tol⟩; 𝕩 = vStart
RedSealManifest ← {
  ⟨kind, mat, eps, tol⟩ ← 𝕨
  alphaLo ← ⟨mat, eps, tol⟩ (SigmaMin _CrissCrossBLO) 0
  alphaHi ← alphaLo + tol
  kreissLo ← (alphaLo > 0) ⊑ ⟨1, (alphaLo ÷ eps)⟩
  ⟨
    "kind"‿kind,
    "eps"‿eps,
    "interval"‿⟨alphaLo, alphaHi, 1⟩,
    "kreissLower"‿kreissLo,
    "sealed"‿1,
    "noZetaInference"‿1
  ⟩
}
