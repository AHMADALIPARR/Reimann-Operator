# SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
# Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
# Continuous-time quantum walk skeleton on a 2-torus (pure array form)
# Hamiltonian = adjacency of the grid graph; evolution e^{-i H t}
# No Monster-prime interlocking, no zeta embedding, no functor is defined.
# FIXED (2026-11-29): CBQN naming (lowercase values), Hamiltonian built
# functionally (no ↩ modify inside a ¨ block — CBQN cannot modify an
# outer variable from a ¨-mapped function). Row k of H has 1s at the
# four neighbour indices of vertex k; built by membership, stacked.

n ← 8          # side length of the torus
t ← 1.0        # evolution time

# Flattened vertex count
v ← n×n

# Neighbour indices of flattened vertex k (i = k÷n row, j = n|k column).
# Torus wraps: (i±1) and (j±1) are taken mod n.
Neighbours ← {
  k ← 𝕩
  i ← ⌊k÷n
  j ← n|k
  ⟨((n|(i-1))×n)+j, ((n|(i+1))×n)+j, (i×n)+(n|(j-1)), (i×n)+(n|(j+1))⟩
}

# One row of H: 1 where the column index is a neighbour of k, else 0.
Row ← { (↕v) ∊ Neighbours 𝕩 }

# Flattened Hamiltonian (real symmetric adjacency), VxV.
# BQN's | is modulo with non-negative result for positive modulus,
# so (i-1) mod n wraps correctly at the boundary.
> h ← > Row¨ ↕v

# Fourier coin is not required for continuous-time; coin appears only in discrete-time.
# Continuous evolution is generated directly by H.
# (A discrete Fourier coin would be the DFT matrix on the local degree.)

# Placeholder: unitary evolution is not computed here (requires complex expm).
# The object remains the Hamiltonian array above.

walkHamiltonian ← h