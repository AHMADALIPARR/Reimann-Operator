# scbl_sigmaoracle_body.bqn -- BQN side of the R2 SigmaOracle check (tail).
# SPDX-License-Identifier: AGPL-3.0-only
# Copyright (C) 2026 AHMADALIPARR
#
# This file is NOT runnable standalone. The runner concatenates
# research/red-functor/operators/sigma_oracle.bqn + this file and runs
# the result, so SigmaOracle is in scope. (This CBQN's •Import returns
# the file's value, not its namespace, so concatenation is the import.)
# Prints label/value lines for the pipeline driver. The matrices are
# the documented fixtures: diag(2,1) and the normalized RED Jacobian
# from OPERATORS.md (C=1e-12 F, L=1e-9 H, g'(v0)=1.632120558828558).
# SigmaOracle is the exact 2x2 closed form (certified=1 for 2x2).

# diag(2,1) as a 2x2x2 complex array (real entries, im=0).
d21 ← 2‿2‿2 ⥊ ⟨2,0, 0,0, 0,0, 1,0⟩

ord21 ← SigmaOracle d21

# Normalized RED Jacobian: a = 1/(C*gp), b = (gp-1)/L, w = sqrt(a*b),
# J_norm = [[0, a/w], [-b/w, 0]].
cc ← 1e¯12 ⋄ ll ← 1e¯9 ⋄ gp ← 1.632120558828558
aa ← 1÷(cc×gp) ⋄ bb ← (gp-1)÷ll ⋄ ww ← √(aa×bb)
jn ← 2‿2‿2 ⥊ ⟨0,0, aa÷ww,0, -bb÷ww,0, 0,0⟩
orjn ← SigmaOracle jn

•Out "sigmaoracle_diag21_min " ∾ •Fmt (0⊑ord21)
•Out "sigmaoracle_diag21_max " ∾ •Fmt (1⊑ord21)
•Out "sigmaoracle_jnorm_min " ∾ •Fmt (0⊑orjn)
•Out "sigmaoracle_jnorm_max " ∾ •Fmt (1⊑orjn)
