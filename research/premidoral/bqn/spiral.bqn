# spiral.bqn — Premidoral logarithmic spiral (Workstream D, Part II)
# Complex numbers as ⟨re, im⟩. Exact integers and multiplicity vectors
# are retained alongside floating-point spiral coordinates.
# SPDX-License-Identifier: AGPL-3.0-only
# Copyright (C) 2026 AHMADALIPARR

# --- transcendental helpers (CBQN •math is lowercase; no log/exp/pi) ---
ln2 ← 0.6931471805599453
pi ← 4 × •math.Atan 1
Ln ← { (•math.Log2 𝕩) × ln2 }
Exp ← { 1 + •math.Expm1 𝕩 }
Sqrt ← { 𝕩 ⋆ 0.5 }

# --- complex arithmetic (⟨re, im⟩) ---
CAdd ← { ⟨(⊑𝕨)+(⊑𝕩), (1⊑𝕨)+(1⊑𝕩)⟩ }
CMul ← { ⟨((⊑𝕨)×(⊑𝕩)) - ((1⊑𝕨)×(1⊑𝕩)), ((⊑𝕨)×(1⊑𝕩)) + ((1⊑𝕨)×(⊑𝕩))⟩ }
CExp ← { m ← Exp ⊑𝕩 ⋄ ⟨m × •math.Cos 1⊑𝕩, m × •math.Sin 1⊑𝕩⟩ }
CAbs ← { Sqrt (+´ 𝕩×𝕩) }
CArg ← { (⊑𝕩) •math.Atan2 (1⊑𝕩) }

# --- prime factorisation -> multiplicity vector (list of ⟨p, e⟩) ---
IsPrime ← { (𝕩≥2) × (2 = +´ (0 = (1+↕𝕩) | 𝕩)) }
PrimesUpTo ← { (2+↕(𝕩-1)) /˜ (IsPrime¨ 2+↕(𝕩-1)) }
ExpOf ← {
  n ← 𝕨 ⋄ p ← 𝕩
  k ← 1+↕((⌊(•math.Log2 n))+1)
  +´ (0 = (p⋆k) | n)
}
# Factor n >= 1. 1 -> ⟨⟩ (empty vector).
Factor ← {
  n ← 𝕩
  ps ← PrimesUpTo n
  es ← n ExpOf¨ ps
  # keep only primes with exponent > 0, as ⟨p, e⟩ pairs
  keep ← es > 0
  (ps /˜ keep) ⋈ (es /˜ keep)
}
# Reconstruct the integer from a multiplicity vector (exact).
Reconstruct ← { ×´ (⊑𝕩) ⋆ (1⊑𝕩) }

# --- logarithmic energy E(N) = sum e_p ln(p) = ln(N) ---
Energy ← { +´ (Ln¨ ⊑𝕩) × (1⊑𝕩) }

# --- spiral map ---
# Spiral parameters: ⟨alpha, kappa, r0⟩.
# Phi(N) = r0 * exp[(alpha + i*kappa) * E(N)]
# Psi(N) = Phi(N) / r0  (normalised spiral map)
Phi ← {
  params ← 𝕨 ⋄ n ← 𝕩
  alpha ← ⊑params ⋄ kappa ← 1⊑params ⋄ r0 ← 2⊑params
  e ← Energy (Factor n)
  z ← ⟨alpha × e, kappa × e⟩
  w ← CExp z
  ⟨r0 × ⊑w, r0 × 1⊑w⟩
}
Psi ← {
  params ← 𝕨 ⋄ n ← 𝕩
  alpha ← ⊑params ⋄ kappa ← 1⊑params
  e ← Energy (Factor n)
  CExp ⟨alpha × e, kappa × e⟩
}
# Unwrapped phase theta(N) = kappa * E(N) (no 2*pi wrap).
Theta ← {
  params ← 𝕨 ⋄ n ← 𝕩
  kappa ← 1⊑params
  kappa × Energy (Factor n)
}
# Wrapped phase in (-pi, pi].
WrapPhase ← { ((𝕩 + pi) - (2 × pi) × ⌊((𝕩 + pi) ÷ (2 × pi))) - pi }
# Radial log-magnitude ln|Psi(N)| = alpha * E(N).
LogMag ← {
  params ← 𝕨 ⋄ n ← 𝕩
  alpha ← ⊑params
  alpha × Energy (Factor n)
}

# --- 64-layer spine (Part IV) ---
# Layer index validation: l in {0..63}.
LayerValid ← { (𝕩≥0) × (𝕩<64) }
# Prime cutoff: layer l hosts primes p <= p_{2^l}. We use the count
# 2^l symbolically; the explicit prime list is computed only for
# small l (never enumerate 2^63 indices).
LayerPrimeCount ← { 2⋆𝕩 }
# Occupation cutoff at layer l: e_i <= 2^(63-l).
Cutoff ← { 2⋆(63-𝕩) }
# Admissibility: every exponent in the vector <= cutoff l.
# Vector is ⟨primes, exps⟩ (parallel lists, as returned by Factor).
Admissible ← {
  l ← 𝕨 ⋄ v ← 𝕩
  c ← Cutoff l
  (0 = ≢⊑v) ⊑ ⟨1, (c ≥ ⌈´ (1⊑v))⟩
}
# Zero-padding embedding l -> l+1: returns ⟨admissible?, vector⟩.
# The vector is unchanged when admissible; otherwise the flag is 0
# and the vector is returned unmodified (never silently truncated).
Embed ← {
  l ← 𝕨 ⋄ v ← 𝕩
  ok ← l Admissible v
  ⟨ok, v⟩
}
# Layer fusion: concatenate multiplicity vectors (L1 norm preserved).
Fuse ← {
  v ← 𝕨 ⋄ w ← 𝕩
  ⟨(⊑v) ∾ (⊑w), (1⊑v) ∾ (1⊑w)⟩
}
# Total occupation (L1 norm) of a vector.
TotalOcc ← { +´ (1⊑𝕩) }
# Layer-local spiral: same Psi but with layer-tagged parameters.
# (The spiral is layer-local; the global spiral sums layer energies.)

# --- RED spiral generator (Part III) ---
# 2x2 real matrices as flat ⟨a,b,c,d⟩ (row-major).
# J = [[0,-1],[1,0]], J^2 = -I.
jmat ← ⟨0, ¯1, 1, 0⟩
# A_spiral = alpha*I + kappa*J = [[alpha,-kappa],[kappa,alpha]].
# Params ⟨alpha, kappa⟩.
ASpiral ← { ⟨⊑𝕩, -(1⊑𝕩), 1⊑𝕩, ⊑𝕩⟩ }
# T_spiral(t) = exp(alpha*t) * [I*cos(kappa*t) + J*sin(kappa*t)]
# Params ⟨alpha, kappa⟩, t is the argument.
TSpiral ← {
  params ← 𝕨 ⋄ t ← 𝕩
  alpha ← ⊑params ⋄ kappa ← 1⊑params
  s ← Exp (alpha × t)
  co ← •math.Cos (kappa × t) ⋄ si ← •math.Sin (kappa × t)
  ⟨s×co, -(s×si), s×si, s×co⟩
}
# Matrix multiplication for flat 2x2.
MatMul2 ← {
  a ← ⊑𝕨 ⋄ b ← 1⊑𝕨 ⋄ c ← 2⊑𝕨 ⋄ d ← 3⊑𝕨
  e ← ⊑𝕩 ⋄ f ← 1⊑𝕩 ⋄ g ← 2⊑𝕩 ⋄ h ← 3⊑𝕩
  ⟨((a×e)+(b×g)), ((a×f)+(b×h)), ((c×e)+(d×g)), ((c×f)+(d×h))⟩
}
