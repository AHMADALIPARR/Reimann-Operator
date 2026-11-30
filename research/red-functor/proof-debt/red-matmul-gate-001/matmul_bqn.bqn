# matmul_bqn.bqn — pure array matmul, rank/cell
Matmul ← {
  A ← ⊑𝕩
  B ← 1⊑𝕩
  # A: M×K, B: K×N → C: M×N
  +˝˘ A ×⎉1 ⍉ B
}
# Index bound check (structural)
BoundOk ← {
  ⟨M,K⟩ ← ≢⊑𝕩
  ⟨K2,N⟩ ← ≢1⊑𝕩
  K=K2
}
