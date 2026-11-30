# scbl_sigmamin_body.bqn -- BQN side of the R2 SigmaMin check (tail).
# SPDX-License-Identifier: AGPL-3.0-only
# Copyright (C) 2026 AHMADALIPARR
#
# This file is NOT runnable standalone. The runner concatenates
# research/red-functor/operators/red_functor.bqn + this file and runs
# the result, so SigmaMin is in scope. (This CBQN's •Import returns the
# file's value, not its namespace, so concatenation is the import.)
# Prints label/value lines for the pipeline driver. The matrices are
# the documented fixtures: diag(2,1) and the normalized RED Jacobian
# from OPERATORS.md (C=1e-12 F, L=1e-9 H, g'(v0)=1.632120558828558).
# SigmaMin is the BQN approximation (inverse iteration, certified=0).

# diag(2,1) as a 2x2x2 complex array (real entries, im=0).
d21 ← 2‿2‿2 ⥊ ⟨2,0, 0,0, 0,0, 1,0⟩
z0 ← ⟨0,0⟩
v0 ← 2‿2 ⥊ ⟨1,0, 1,0⟩

smd21 ← ⟨d21, z0⟩ SigmaMin v0

# Normalized RED Jacobian: a = 1/(C*gp), b = (gp-1)/L, w = sqrt(a*b),
# J_norm = [[0, a/w], [-b/w, 0]].
cc ← 1e¯12 ⋄ ll ← 1e¯9 ⋄ gp ← 1.632120558828558
aa ← 1÷(cc×gp) ⋄ bb ← (gp-1)÷ll ⋄ ww ← √(aa×bb)
jn ← 2‿2‿2 ⥊ ⟨0,0, aa÷ww,0, -bb÷ww,0, 0,0⟩
smjn ← ⟨jn, z0⟩ SigmaMin v0

•Out "sigmamin_diag21 " ∾ •Fmt smd21
•Out "sigmamin_jnorm " ∾ •Fmt smjn
