# SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
# Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
# Discrete-time quantum walk on a cycle (pure array form)
# State shape: ⟨vertices, coin⟩  (coin dim = 2 for a line/cycle)
# NOTE (CBQN naming): CBQN requires lowercase-initial names for values
# and uppercase-initial names for functions. The pasted source used
# uppercase value names (Grover2, N); renamed to grover2, n (minimal
# repair, no semantics changed). psi was the Greek letter in the paste;
# CBQN rejects it as an identifier, renamed to psi.

# Grover coin for degree 2
grover2 ← 2‿2⥊⟨1‿¯1, ¯1‿1⟩÷√2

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
Step ← { Shift grover2 +˝ ×⌜ 𝕩 }

# t-step evolution from uniform initial state
Walk ← {
  n‿t ← 𝕩
  psi ← (n‿2) ⥊ 1÷√n   # uniform over vertices, equal coin
  {Step 𝕩}⍟t psi
}

# Measurement probabilities on vertices
Probs ← { +˝ | 𝕩 }   # sum |amp|² over coin

# Example: 8-vertex cycle, 3 steps
ex ← Probs Walk ⟨8, 3⟩