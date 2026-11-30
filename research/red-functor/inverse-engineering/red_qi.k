/ SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
/ Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
/ Extracted verbatim from research/red-functor/RED-INVERSE-ENGINEERING.md
/ (q,i) inverse-engineering: K (ngn/k) & KCL Array Incidence Operator
/ In circuit form, KCL at the single node is the incidence-sum
/ A\, i_branch = i_C - i_L = 0, which reduces directly to the
/ rank-1/rank-2 array law in K.
/ Source as given, not kernel-verified.
C:1e-12; L:1e-9; c:2*3.141592653589793*%1
f:{log 1+(abs x)%c}
g:{x*f x}
gp:{(f x)+(abs x)%c+abs x}

/ Vectorized Newton inverse v = g^-1(q/C)
vinv:{[q] y:q%C; v:(sign y)*sqrt c*abs y; 30{[y;v] (y~0){$[x;0;y]}'v-((g v)-y)%1e-30|gp v}[y]/v}

/ Pure-array RHS on state matrix X: (q_vec; i_vec)
rhsqi:{[x] v:vinv x 0; (x 1; v*(1-f v)%L)}

veq:(0;1;-1)*c*(exp 1)-1
jreg:{[v] p:gp v; ((0;1%C*p);((1-p)%L;0))}'1_veq
