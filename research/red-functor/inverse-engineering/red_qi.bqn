# SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
# Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
# Extracted verbatim from research/red-functor/RED-INVERSE-ENGINEERING.md
# (q,i) inverse-engineering: BQN
# Source as given, not kernel-verified.
C ← 1e¯12 ⋄ L ← 1e¯9 ⋄ c ← 2×π×⋆1
F  ← {•math.Log 1+(|𝕩)÷c}
G  ← {𝕩×F 𝕩}
Gp ← {(F 𝕩)+(|𝕩)÷c+|𝕩}

# Branchless inverse v = g⁻¹(q/C) over arbitrary-rank array q
VInv ← {y←𝕩÷C ⋄ {(y≠0)×𝕩-((G 𝕩)-y)÷1e¯30⌈Gp 𝕩}⍟30 (×y)×√c×|y}

# State RHS on N×2 matrix [q, i]
RhsQI ← {q‿i←<˘⍉𝕩 ⋄ v←VInv q ⋄ ⍉i≍v×(1-F v)÷L}

vEq ← 0‿1‿¯1 × c×¯1+⋆1
qEq ← (C×G vEq) ≍ 0˙¨vEq   # 3×2 equilibria array
J   ← {gp←Gp 𝕩 ⋄ ⍉>⟨0‿((÷C×gp)), ((1-gp)÷L)‿0⟩}¨ 1↓vEq
