# SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
# Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
# Discrete-time quantum walk interface (pure BQN pattern)
# State is always rank-2: ⟨vertices, coin⟩
# NOTE (CBQN naming): CBQN requires lowercase-initial names for values
# and uppercase-initial names for functions. The pasted source used
# uppercase value names (Grover2, Fourier2) and the Greek letter psi;
# renamed to grover2, fourier2, psi (minimal repair, no semantics changed).

# Interface contract
#   Coin     : coin×coin matrix (or higher for degree > 2)
#   Shift    : function that moves amplitude according to coin
#   Step     : Coin Step State → State
#   Evolve   : ⟨Coin, steps⟩ Evolve State → State
#   Measure  : State → vertex probabilities

# --- Generic step (any coin) ---
Step ← {
  c ← 𝕨
  psi ← 𝕩
  # Apply coin then conditional shift
  # (caller supplies the Shift that matches the graph)
  Shift (c +˝ ×⌜ psi)
}

# Generic evolution
Evolve ← {
  c‿t ← 𝕨
  {c Step 𝕩}⍟t 𝕩
}

# Vertex probabilities
Measure ← { +˝ | 𝕩 }

# --- Cycle shift (degree 2) ---
CycleShift ← {
  left  ← ¯1⌽ 0⊏˘ 𝕩
  right ←  1⌽ 1⊏˘ 𝕩
  ⍉>⟨left, right⟩
}

# Bind the interface to the cycle
Shift ← CycleShift

# --- Standard coins ---
grover2   ← 2‿2⥊⟨1‿¯1, ¯1‿1⟩÷√2
fourier2  ← 2‿2⥊⟨1‿1, 1‿¯1⟩÷√2

# Uniform start
Uniform ← { n ← 𝕩 ⋄ (n‿2) ⥊ 1÷√n }

# Ready-to-run runners
RunGrover   ← { n‿t ← 𝕩 ⋄ Measure Evolve ⟨grover2,   t⟩ Uniform n }
RunFourier  ← { n‿t ← 𝕩 ⋄ Measure Evolve ⟨fourier2,  t⟩ Uniform n }