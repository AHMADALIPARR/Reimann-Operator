# SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
# Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
# Expanded discrete-time quantum walk (cycle of length N, 2-state coin)
# Pure array form; no external libraries.
# NOTE (CBQN naming): CBQN requires lowercase-initial names for values
# and uppercase-initial names for functions. The pasted source used
# uppercase value names (Grover2, Fourier2, N) and the Greek letter psi;
# renamed to grover2, fourier2, n, psi (minimal repair, no semantics
# changed).

# ---------- Coin operators ----------
# Grover coin (degree 2)
grover2 ← 2‿2⥊⟨1‿¯1, ¯1‿1⟩÷√2

# Fourier (Hadamard) coin for degree 2
fourier2 ← 2‿2⥊⟨1‿1, 1‿¯1⟩÷√2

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
  Shift c +˝ ×⌜ psi
}

# ---------- t-step walk from uniform initial state ----------
Walk ← {
  n‿t‿coin ← 𝕩
  psi ← (n‿2) ⥊ 1÷√n     # uniform over vertices, equal superposition of coin
  {coin Step 𝕩}⍟t psi
}

# ---------- Measurement ----------
# Probability on each vertex (sum |amp|² over coin)
Probs ← { +˝ | 𝕩 }

# Probability of a specific vertex
ProbAt ← { 𝕨 ⊑ Probs 𝕩 }

# ---------- Example runs ----------
# 16-vertex cycle, 5 steps, Grover coin
exG ← Probs Walk ⟨16, 5, grover2⟩

# Same with Fourier coin
exF ← Probs Walk ⟨16, 5, fourier2⟩

# Single-vertex probability after 7 steps
p7 ← 0 ProbAt Walk ⟨32, 7, grover2⟩

# ---------- Optional: marked-vertex search (phase oracle) ----------
# Oracle flips the phase of a single target vertex
Oracle ← {
  target ← 𝕨
  psi ← 𝕩
  psi × (target = ↕≠psi) ¯1⊸+ 1
}

# Grover-style search walk (oracle + diffusion step)
SearchStep ← {
  target ← 𝕨
  psi ← 𝕩
  # Phase oracle then ordinary step
  grover2 Step (target Oracle psi)
}

SearchWalk ← {
  n‿t‿target ← 𝕩
  psi ← (n‿2) ⥊ 1÷√n
  {target SearchStep 𝕩}⍟t psi
}

# Example: search for vertex 3 on 16-cycle, 4 iterations
searchEx ← Probs SearchWalk ⟨16, 4, 3⟩