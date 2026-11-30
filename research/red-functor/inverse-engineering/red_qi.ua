# SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
# Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
# Extracted verbatim from research/red-functor/RED-INVERSE-ENGINEERING.md
# (q,i) inverse-engineering: Uiua
# Source as given, not kernel-verified.
C ← 1e-12
L ← 1e-9
c ← ×2×πₑ1
F  ← ₙ+1÷c⌵
G  ← ×F.
Gp ← +÷+c⌵⌵F.

# Branchless 30-step Newton inverse v = g⁻¹(q/C)
VInv ← (
  ÷C.          # y = q/C
  ×±⟜√×c⌵.     # v0 = sgn(y)*sqrt(c*|y|)
  ⍥(×≠0⟜(-÷↥1e-30Gp.⟜(-y G.)))30 # iterate over array
)

# Equilibria array and batched 2x2 Jacobians at ±(e-1)c
Veq ← ×0_1_¯1×c-1ₑ1
J   ← ≡(⊟⊟0÷×C Gp.⊟÷L-1 Gp.0) ↘1 Veq
