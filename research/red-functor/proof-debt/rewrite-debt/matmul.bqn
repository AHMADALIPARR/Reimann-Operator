# matmul.bqn — pure array matmul
# C ← A +×˘ B   (inner product of rows of A with columns of B)

MatMul ← +˝∘×⎉1‿∞

# Shape check
ShapeOK ← { (1⊑≢𝕨) ≡ ⊑≢𝕩 }

# Example
A ← 2‿3 ⥊ ↕6
B ← 3‿2 ⥊ ↕6
C ← A MatMul B
