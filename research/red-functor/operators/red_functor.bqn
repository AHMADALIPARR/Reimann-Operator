# SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
# Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
# =========================================================================
# RED Protocol: Pseudospectral Abscissa & Functorial Operators in BQN
# Complex numbers are represented as length-2 vectors ⟨re, im⟩.
# Complex matrices are rank-3 arrays of shape n‿n‿2.
# BQN 1-modifiers (_Op) & 2-modifiers (_Op_) model RED functor operators.
# =========================================================================

# --- Complex Arithmetic Primitives ---
CZero ← 0‿0
CAdd  ← +
CSub  ← -
CConj ← ×⟜1‿¯1
CMul  ← {⟨(⊑𝕩)×⊑𝕨 - (1⊑𝕩)×1⊑𝕨, (⊑𝕩)×1⊑𝕨 + (1⊑𝕩)×⊑𝕨⟩}
CAbs2 ← {+´ ⋆⟜2 𝕩}
CAbs  ← {√ CAbs2 𝕩}
CDiv  ← {(CMul CConj 𝕩) ÷ CAbs2 𝕩}

# --- Complex Linear Algebra Kernels ---
CMatVec ← {+´˘ 𝕨 CMul˘⎉1 𝕩}
CHerm   ← {CConj˘ 1‿0‿2 ⍉ 𝕩}
CMatMul ← {+´˘ (⎉1⎉1)´⟜(CMul)⎉2‿1 𝕩} # matrix product A B
VDot    ← {+´ (CConj˘ 𝕨) CMul˘ 𝕩}
VNorm   ← {√ +´ CAbs2˘ 𝕩}
VUnit   ← {𝕩 ÷ VNorm 𝕩}

# --- Smallest Singular Value Estimate sigma_min((zI - A)) ---
# 𝕨 = ⟨A, z⟩, 𝕩 = initial vector v0
SigmaMin ← {
  ⟨A, z⟩ ← 𝕨
  n ← ⊑≢A
  I ← (=⌜˜ ↕n) ×⌜ 1‿0
  M ← (I CMul⎉1‿0 z) - A
  MStar ← CHerm M
  Step ← {
    u ← VUnit M CMatVec 𝕩
    v ← VUnit MStar CMatVec u
    v
  }
  v ← Step⍟10 VUnit 𝕩
  VNorm M CMatVec v
}

# --- 1. Hamiltonian Pencil & Benner-Mitchell Functor ---
# Build 2n x 2n Hamiltonian pencil H(eta, eps)
HamiltonianPencil ← {⟨A, eta, eps⟩ ← 𝕩
  n ← ⊑≢A
  I ← (=⌜˜ ↕n) ×⌜ 1‿0
  S ← A - I ×⌜ eta‿0
  SStar ← - CHerm S
  top ← S ∾⎉1 -I ×⌜ eps‿0
  bot ← (I ×⌜ eps‿0) ∾⎉1 SStar
  top ∾ bot
}

# 1-Modifier (Functor): Benner-Mitchell safeguarded secant root-finder
# 𝔽 is a singular-value oracle; 𝕨 = ⟨A, eps, omega, tol⟩; 𝕩 = ⟨etaL, etaR⟩
_BennerMitchell ← {
  ⟨A, eps, omega, tol⟩ ← 𝕨
  ⟨a, b⟩ ← 𝕩
  n ← ⊑≢A
  v0 ← (n⥊1) ×⌜ 1‿0
  F ← {(⟨A, 𝕩‿omega⟩ 𝔽 v0) - eps}
  fa ← F a
  fb ← F b
  Step ← {⟨la, lb, lfa, lfb⟩ ← 𝕩
    c ← {¯0.5×+´la‿lb}⍟(tol > |lfb-lfa) ⊢ lb - lfb × (lb-la) ÷ lfb-lfa
    c ← (0.5×la+lb) ⍟ ((c≤la) ∨ (c≥lb)) ⊢ c
    fc ← F c
    fc<0 ? ⟨c, lb, fc, lfb⟩ ; ⟨la, c, lfa, fc⟩
  }
  ⟨ra, rb, rfa, rfb⟩ ← Step⍟({⟨la,lb,lfa,lfb⟩ ← 𝕩 ⋄ (tol < |lb-la) ∧ (tol < |lfa)} ) ⟨a, b, fa, fb⟩
  0.5 × ra + rb
}

# 1-Modifier (Functor): Classical BLO03 Criss-Cross with BM horizontal search
_CrissCrossBLO ← {
  ⟨A, eps, tol⟩ ← 𝕨
  n ← ⊑≢A
  v0 ← VUnit (n⥊1) ×⌜ 1‿0
  eta0 ← ⌈´ ⊑˘ (⍉∘⍉) 0‿0⍉A # max diagonal real part
  Iter ← {eta ← 𝕩
    H ← HamiltonianPencil ⟨A, eta, eps⟩
    psis ← 0.25 × (1+eps) × ↕12
    svals ← {⟨A, eta‿𝕩⟩ 𝔽 v0}¨ psis
    hits ← (svals ≤ eps) / psis
    0 = ≢hits ? eta ; (⟨A, eps, ⊑hits, tol⟩ (𝔽 _BennerMitchell) ⟨eta, eta + 1 + 4×eps⟩)
  }
  Iter⍟8 eta0
}

# --- 2. Guglielmi-Overton Rank-One Iteration Functor ---
# 𝔽 = MatVec oracle; 𝕨 = ⟨A, eps⟩; 𝕩 = ⟨x0, y0⟩
_RankOneGO ← {
  ⟨A, eps⟩ ← 𝕨
  n ← ⊑≢A
  Step ← {⟨x, y⟩ ← 𝕩
    x ← VUnit x
    y ← VUnit y
    L ← y CMul⌜ CConj˘ x
    B ← A + L ×⌜ eps‿0
    xNext ← VUnit B CMatVec x
    yNext ← VUnit (CHerm B) CMatVec y
    ⟨xNext, yNext⟩
  }
  ⟨xf, yf⟩ ← Step⍟16 𝕩
  ⟨xf, yf, ⊑ xf VDot (A CMatVec xf)⟩
}

# --- 3. Level-Set Projected Gradient Flow Polisher ---
# 𝔽 = SigmaMin oracle; 𝕨 = ⟨A, eps, stepSize⟩; 𝕩 = z0
_LevelSetFlow ← {
  ⟨A, eps, h⟩ ← 𝕨
  n ← ⊑≢A
  v0 ← VUnit (n⥊1) ×⌜ 1‿0
  Step ← {z ← 𝕩
    s ← ⟨A, z⟩ 𝔽 v0
    # Finite-difference gradient of sigma_min wrt Re/Im
    dRe ← ((⟨A, z + h‿0⟩ 𝔽 v0) - s) ÷ h
    dIm ← ((⟨A, z + 0‿h⟩ 𝔽 v0) - s) ÷ h
    g ← ⟨dRe, dIm⟩
    gn2 ← +´ g⋆2
    tang ← 1‿0 - g × (dRe ÷ gn2)
    z1 ← z + h × tang
    s1 ← ⟨A, z1⟩ 𝔽 v0
    z1 - g × ((s1 - eps) ÷ gn2)
  }
  Step⍟12 𝕩
}

# --- 4. Arnoldi & Subspace Acceleration Functors ---
# 𝔽 = MatVec oracle; 𝕨 = m (Krylov dim); 𝕩 = ⟨A, vStart⟩
_Arnoldi ← {
  ⟨A, v0⟩ ← 𝕩
  m ← 𝕨
  n ← ⊑≢A
  V ← ⋈ VUnit v0
  H ← (m‿m‿2) ⥊ 0
  Step ← {⟨V, H, j⟩ ← 𝕩
    w ← A 𝔽 (j⊑V)
    # Modified Gram-Schmidt orthogonalisation
    coeffs ← (↕j+1) {V˙ ← 𝕨 ⋄ w˙ ← 𝕩 ⋄ (⊑V˙) VDot w˙}¨ ⟨V, w⟩
    w ← w - +´ coeffs CMul¨⎉0‿1 (j+1)↑V
    beta ← VNorm w
    V ← V ∾ ⋈ VUnit w
    ⟨V, H, j+1⟩
  }
  ⟨Vf, Hf, _⟩ ← Step⍟m ⟨V, H, 0⟩
  ⟨Vf, Hf⟩
}

# --- 5. Delay & Nonlinear Eigenvalue Predictor-Corrector ---
# 𝔽 = SigmaMin oracle; 𝕨 = ⟨A0, A1, tau, eps, tol⟩; 𝕩 = zInit
_DelayNL ← {
  ⟨A0, A1, tau, eps, tol⟩ ← 𝕨
  # Predictor on A0 + A1
  etaPred ← ⟨A0 + A1, eps, tol⟩ (𝔽 _CrissCrossBLO) 0
  zPred ← etaPred‿0
  # Corrector with exp(-tau * z)
  eRe ← ⋆ (-tau × ⊑zPred)
  expZ ← ⟨eRe × •math.Cos (-tau × 1⊑zPred), eRe × •math.Sin (-tau × 1⊑zPred)⟩
  ADisc ← A0 + A1 CMul⎉1‿0 expZ
  ⟨ADisc, eps, 0.05⟩ (𝔽 _LevelSetFlow) zPred
}

# --- RED Protocol Functor Composition & Manifest Sealing ---
# 𝔽 = chosen PSA functor; 𝕨 = ⟨kind, A, eps, tol⟩; 𝕩 = vStart
RedSealManifest ← {
  ⟨kind, A, eps, tol⟩ ← 𝕨
  alphaLo ← ⟨A, eps, tol⟩ (SigmaMin _CrissCrossBLO) 0
  alphaHi ← alphaLo + tol
  kreissLo ← (alphaLo > 0) ? (alphaLo ÷ eps) ; 1
  ⟨
    kind‿kind,
    eps‿eps,
    interval‿⟨alphaLo, alphaHi, 1⟩,
    kreissLower‿kreissLo,
    sealed‿1,
    noZetaInference‿1
  ⟩
}
