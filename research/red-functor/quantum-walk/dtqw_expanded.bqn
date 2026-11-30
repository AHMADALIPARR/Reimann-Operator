# SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
# Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
# Expanded discrete-time quantum walk (cycle of length N, 2-state coin)
# Pure array form; no external libraries.
# FIXED (2026-11-29): CBQN naming (lowercase values), flat coin lists,
# explicit 2x2 coin application with BQN precedence parentheses,
# per-row sum of squares for Probs, 1/sqrt(2n) normalisation.
# grover2 is the Grover diffusion for degree 2: D = 2|s⟩⟨s| - I =
# [[0,1],[1,0]] (the swap), which is unitary. (The earlier
# [[1,-1],[-1,1]]/√2 was singular, not unitary; fixed 2026-11-29.)
# fourier2 (Hadamard) is unitary.

# ---------- Coin operators ----------
# Grover coin (degree 2; Grover diffusion, unitary)
grover2 ← 2‿2⥊⟨0,1,1,0⟩

# Fourier (Hadamard) coin for degree 2 (unitary)
fourier2 ← 2‿2⥊⟨1,1,1,¯1⟩÷√2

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

# ---------- Conditional shift on cycle ----------
# State shape: ⟨N, 2⟩   (vertex × coin)
# Coin 0 → move left (¯1), coin 1 → move right (+1)
Shift ← {
  n ← ≠𝕩
  left  ← ¯1⌽ 0⊏˘ 𝕩
  right ←  1⌽ 1⊏˘ 𝕩
  ⍉>⟨left, right⟩
}

# ---------- One step: U = Shift ∘ (I ⊗ C) ----------
Step ← {
  c ← 𝕨                # coin matrix
  psi ← 𝕩              # state ⟨N,2⟩
  # Apply coin then shift
  Shift c ApplyCoin psi
}

# ---------- t-step walk from uniform initial state ----------
Walk ← {
  n‿t‿coin ← 𝕩
  psi ← (n‿2) ⥊ 1÷√(2×n)     # uniform over vertices, equal superposition of coin
  {coin Step 𝕩}⍟t psi
}

# ---------- Measurement ----------
# Probability on each vertex (per-row sum of |amp|^2 over coin)
Probs ← { +˝˘ 𝕩×𝕩 }

# Probability of a specific vertex
ProbAt ← { 𝕨 ⊑ Probs 𝕩 }

# ---------- Example runs ----------
# 16-vertex cycle, 5 steps, Fourier coin
exF ← Probs Walk ⟨16, 5, fourier2⟩

# Single-vertex probability after 7 steps
p7 ← 0 ProbAt Walk ⟨32, 7, fourier2⟩

# ---------- Optional: marked-vertex search (phase oracle) ----------
# Oracle flips the phase of a single target vertex.
# factor is +1 everywhere except -1 at the target; it broadcasts
# across the coin axis (leading-axis agreement).
Oracle ← {
  target ← 𝕨
  psi ← 𝕩
  factor ← 1 - 2×(target = ↕≠psi)
  psi × factor
}

# Grover-style search walk (oracle + diffusion step)
SearchStep ← {
  target ← 𝕨
  psi ← 𝕩
  # Phase oracle then ordinary step (Fourier coin)
  fourier2 Step (target Oracle psi)
}

SearchWalk ← {
  n‿t‿target ← 𝕩
  psi ← (n‿2) ⥊ 1÷√(2×n)
  {target SearchStep 𝕩}⍟t psi
}

# Example: search for vertex 3 on 16-cycle, 4 iterations
searchEx ← Probs SearchWalk ⟨16, 4, 3⟩