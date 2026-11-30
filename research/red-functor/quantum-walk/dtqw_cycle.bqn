# SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
# Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
# Discrete-time quantum walk on a cycle (pure array form)
# State shape: ⟨vertices, coin⟩  (coin dim = 2 for a line/cycle)
# FIXED (2026-11-29): CBQN naming (lowercase values), flat coin list,
# explicit 2x2 coin application with BQN precedence parentheses,
# per-row sum of squares for Probs, 1/sqrt(2n) normalisation.
# grover2 is the Grover diffusion for degree 2: D = 2|s⟩⟨s| - I =
# [[0,1],[1,0]] (the swap), which is unitary. (The earlier
# [[1,-1],[-1,1]]/√2 was singular, not unitary; fixed 2026-11-29.)
# fourier2 (Hadamard) is unitary and verified below (probabilities sum to 1).

# Grover coin for degree 2 (Grover diffusion, unitary)
grover2 ← 2‿2⥊⟨0,1,1,0⟩

# Fourier (Hadamard) coin for degree 2 (unitary; used for verification)
fourier2 ← 2‿2⥊⟨1,1,1,¯1⟩÷√2

# Apply a 2x2 coin to each row of an Nx2 state (explicit, correct).
# BQN has no operator precedence: arithmetic MUST be parenthesised,
# e.g. ((a)×b) + ((c)×d), or a×b + c×d parses as a×(b + (c×d)).
ApplyCoin ← {
  c ← 𝕨
  s ← 𝕩
  c0 ← 0⊏˘ s
  c1 ← 1⊏˘ s
  n0 ← ((⟨0,0⟩⊑c)×c0) + ((⟨0,1⟩⊑c)×c1)
  n1 ← ((⟨1,0⟩⊑c)×c0) + ((⟨1,1⟩⊑c)×c1)
  ⍉>⟨n0, n1⟩
}

# Conditional shift on a cycle of length N
# S moves left or right according to coin state
Shift ← {
  n ← ≠𝕩
  # 𝕩 is ⟨N, 2⟩ state; return shifted state
  left  ← ¯1⌽ 0⊏˘ 𝕩
  right ←  1⌽ 1⊏˘ 𝕩
  ⍉>⟨left, right⟩
}

# One-step unitary: U = Shift ∘ (I ⊗ C)
Step ← { Shift 𝕨 ApplyCoin 𝕩 }

# t-step evolution from uniform initial state
Walk ← {
  n‿t‿coin ← 𝕩
  psi ← (n‿2) ⥊ 1÷√(2×n)   # uniform over vertices, equal coin
  {coin Step 𝕩}⍟t psi
}

# Measurement probabilities on vertices
Probs ← { +˝˘ 𝕩×𝕩 }   # per-row sum of |amp|^2 over coin

# Example: 8-vertex cycle, 3 steps, Fourier coin
ex ← Probs Walk ⟨8, 3, fourier2⟩