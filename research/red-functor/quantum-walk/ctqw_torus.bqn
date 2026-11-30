# SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
# Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
# Continuous-time quantum walk skeleton on a 2-torus (pure array form)
# Hamiltonian = adjacency of the grid graph; evolution e^{-i H t}
# No Monster-prime interlocking, no zeta embedding, no functor is defined.
# NOTE (CBQN naming): CBQN requires lowercase-initial names for values
# and uppercase-initial names for functions. The pasted source used
# uppercase value names (N, Idx, V, M, WalkHamiltonian); renamed to
# n, idx, v, m, walkHamiltonian (minimal repair, no semantics changed).

n ← 8          # side length of the torus
t ← 1.0        # evolution time

# Grid adjacency (4-regular torus)
idx ← ⥊↕n‿n
Adj ← {
  i‿j ← 𝕩
  neigh ← ⟨
    ⟨i-1,j⟩, ⟨i+1,j⟩, ⟨i,j-1⟩, ⟨i,j+1⟩
  ⟩
  (n|⊑¨neigh)≍(n|1⊑¨neigh)
}

# Flattened Hamiltonian (real symmetric adjacency)
H ← {
  v ← n×n
  m ← v‿v⥊0
  { i‿j ← 𝕩
    k ← n|i‿j
    { m ↩ m + (v×k)⊸= 1 }¨ Adj k
  }¨ idx
  m
}

# Fourier coin is not required for continuous-time; coin appears only in discrete-time.
# Continuous evolution is generated directly by H.
# (A discrete Fourier coin would be the DFT matrix on the local degree.)

# Placeholder: unitary evolution is not computed here (requires complex expm).
# The object remains the Hamiltonian array above.

walkHamiltonian ← H