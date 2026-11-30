(* SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0 *)
(* Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab *)
(* Extracted verbatim from research/red-functor/RED-INVERSE-ENGINEERING.md *)
(* (q,i) inverse-engineering: Wolfram Language *)
(* Source as given, not kernel-verified. *)
cBase = 10^-12; lBase = 10^-9; c = 2 Pi E;
f[v_]  := Log[Abs[v]/c + 1];
g[v_]  := f[v] v;
gp[v_] := f[v] + Abs[v]/(Abs[v] + c);

(* Vectorized Listable inverse v(q) *)
vInv[q_?NumericQ] := Module[{y = q/cBase, v},
  If[y == 0, 0., v = Sign[y] Sqrt[c Abs[y]];
    Nest[# - (g[#] - y)/Max[gp[#], 10^-30] &, v, 30]]];
SetAttributes[vInv, Listable];

rhsQI[states_?MatrixQ] := Module[{q = states[[All, 1]], i = states[[All, 2]], v},
  v = vInv[q];
  Transpose[{i, v (1 - f[v])/lBase}]
];

vEq = {0, (E - 1) c, -(E - 1) c};
qEq = Transpose[{cBase g[vEq], ConstantArray[0., 3]}];

(* Batched 2x2x2 Jacobian & eigenvalues at regular equilibria *)
jReg = Function[gpv, {{0, 1/(cBase gpv)}, {(1 - gpv)/lBase, 0}}] /@ gp[vEq[[2 ;; 3]]];
eigs = Eigenvalues /@ N[jReg, 16]
