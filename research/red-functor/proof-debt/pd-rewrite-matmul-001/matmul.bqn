# Pure matmul, 500-line window start
# Rank-2 matrices, no side effects

Dot ← +´∘×
MatMul ← { ⍵ (Dot˘)˘ ⌽ ⍉ ⍺ }

# Index offset
Idx ← { 𝕨 × 𝕩 + 𝕘 }

# Shape check
ShapeOk ← { (≢⍵) ≡ ⟨m,n⟩ }

# Associativity probe (not discharged)
AssocProbe ← { (⍺ MatMul ⍵) MatMul 𝕘  ≡  ⍺ MatMul (⍵ MatMul 𝕘) }

# Debt marker
DebtAfter ← 9
