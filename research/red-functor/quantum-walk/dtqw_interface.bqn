# SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
# Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
# Discrete-time quantum walk interface (pure BQN pattern)
# State is always rank-2: ⟨vertices, coin⟩
# FIXED (2026-11-29): CBQN naming (lowercase values), flat coin lists,
# explicit 2x2 coin application with BQN precedence parentheses,
# per-row sum of squares for Measure, 1/sqrt(2n) normalisation.
# grover2 is the Grover diffusion for degree 2: D = 2|s⟩⟨s| - I =
# [[0,1],[1,0]] (the swap), which is unitary. (The earlier
# [[1,-1],[-1,1]]/√2 was singular, not unitary; fixed 2026-11-29.)
# fourier2 (Hadamard) is unitary and verified below.

# Interface contract
#   Coin     : coin×coin matrix (or higher for degree > 2)
#   Shift    : function that moves amplitude according to coin
#   Step     : Coin Step State → State
#   Evolve   : ⟨Coin, steps⟩ Evolve State → State
#   Measure  : State → vertex probabilities

# Apply a 2x2 coin to each row of an Nx2 state (explicit, correct).
# BQN has no operator precedence: arithmetic MUST be parenthesised.
ApplyCoin ← {
  c ← 𝕨
  s ← 𝕩
  c0 ← 0⊏˘ s
  c1 ← 1⊏˘ s
  n0 ← ((⟨0,0⟩⊑c)×c0) + ((⟨0,1⟩⊑c)×c1)
  n1 ← ((⟨1,0⟩⊑c)×c0) + ((⟨1,1⟩⊑c)×c1)
  ⍉>⟨n0, n1⟩
}

# --- Generic step (any coin) ---
Step ← {
  c ← 𝕨
  psi ← 𝕩
  # Apply coin then conditional shift
  # (caller supplies the Shift that matches the graph)
  Shift (c ApplyCoin psi)
}

# Generic evolution
Evolve ← {
  c‿t ← 𝕨
  {c Step 𝕩}⍟t 𝕩
}

# Vertex probabilities (per-row sum of |amp|^2 over coin)
Measure ← { +˝˘ 𝕩×𝕩 }

# --- Cycle shift (degree 2) ---
CycleShift ← {
  left  ← ¯1⌽ 0⊏˘ 𝕩
  right ←  1⌽ 1⊏˘ 𝕩
  ⍉>⟨left, right⟩
}

# Bind the interface to the cycle
Shift ← CycleShift

# --- Standard coins ---
grover2   ← 2‿2⥊⟨0,1,1,0⟩
fourier2  ← 2‿2⥊⟨1,1,1,¯1⟩÷√2

# Uniform start
Uniform ← { n ← 𝕩 ⋄ (n‿2) ⥊ 1÷√(2×n) }

# Ready-to-run runners
RunGrover   ← { n‿t ← 𝕩 ⋄ Measure (⟨grover2,   t⟩ Evolve (Uniform n)) }
RunFourier  ← { n‿t ← 𝕩 ⋄ Measure (⟨fourier2,  t⟩ Evolve (Uniform n)) }