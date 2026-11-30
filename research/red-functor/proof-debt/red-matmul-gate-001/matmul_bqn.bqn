# matmul_bqn.bqn — pure array matmul, rank/cell
Matmul ← {
  a ← ⊑𝕩
  b ← 1⊑𝕩
  # A: M×K, B: K×N → C: M×N
  a (+˝∘×⎉1‿∞) b
}
# Index bound check (structural)
BoundOk ← {
  ⟨m,k⟩ ← ≢⊑𝕩
  ⟨k2,n⟩ ← ≢1⊑𝕩
  k=k2
}
