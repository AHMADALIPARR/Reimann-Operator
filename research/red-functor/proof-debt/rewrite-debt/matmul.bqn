# matmul.bqn — pure array matmul
# C ← A +×˘ B   (inner product of rows of A with columns of B)

MatMul ← +˝∘×⎉1‿∞

# Shape check
ShapeOK ← { (1⊑≢𝕨) ≡ ⊑≢𝕩 }

# Example
a ← 2‿3 ⥊ ↕6
b ← 3‿2 ⥊ ↕6
c ← a MatMul b
