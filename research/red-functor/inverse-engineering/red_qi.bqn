# SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
# Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
# Extracted verbatim from research/red-functor/RED-INVERSE-ENGINEERING.md
# (q,i) inverse-engineering: BQN
# Source as given, not kernel-verified.
# CBQN fixes (2026-11-30): value names must be lowercase (C,L,J → c_base,l_base,jreg);
# parenthesise (⋆1) so the scale constant is a value; this CBQN has no •math.Log
# (use •math.Log1p, i.e. log(1+x)); drop the extra ⍉ on jreg so it matches
# [[0, 1/(C gp)], [(1-gp)/L, 0]]; transpose qEq to the 3×2 shape the comment
# and RhsQI require.
c_base ← 1e¯12 ⋄ l_base ← 1e¯9 ⋄ c ← 2×π×(⋆1)
F  ← {•math.Log1p (|𝕩)÷c}
G  ← {𝕩×F 𝕩}
Gp ← {(F 𝕩)+(|𝕩)÷c+|𝕩}

# Branchless inverse v = g⁻¹(q/C) over arbitrary-rank array q
VInv ← {y←𝕩÷c_base ⋄ {(y≠0)×𝕩-((G 𝕩)-y)÷1e¯30⌈Gp 𝕩}⍟30 (×y)×√c×|y}

# State RHS on N×2 matrix [q, i]
RhsQI ← {q‿i←<˘⍉𝕩 ⋄ v←VInv q ⋄ ⍉i≍v×(1-F v)÷l_base}

vEq ← 0‿1‿¯1 × c×¯1+⋆1
qEq ← ⍉ (c_base×G vEq) ≍ 0˙¨vEq   # 3×2 equilibria array
jreg ← {gp←Gp 𝕩 ⋄ >⟨0‿((÷c_base×gp)), ((1-gp)÷l_base)‿0⟩}¨ 1↓vEq
