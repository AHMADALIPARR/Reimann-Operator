# Pure matmul, 500-line window start
# Rank-2 matrices, no side effects

Dot ← +´∘×
MatMul ← +˝∘×⎉1‿∞

# Index offset: K Idx ⟨i,j⟩ = i*K + j
Idx ← { (⊑𝕩) × 𝕨 + (1⊑𝕩) }

# Shape check: ⟨m,n⟩ ShapeOk mat = 1 iff shape matches
ShapeOk ← { (≢𝕩) ≡ 𝕨 }

# Associativity probe: takes ⟨A,B,C⟩, checks (A·B)·C = A·(B·C)
# (parenthesise both sides of ≡ — BQN has no precedence)
AssocProbe ← { (((⊑𝕩) MatMul (1⊑𝕩)) MatMul (2⊑𝕩)) ≡ ((⊑𝕩) MatMul ((1⊑𝕩) MatMul (2⊑𝕩))) }

# Debt marker
debtAfter ← 9
