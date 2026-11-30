/ SPDX-License-Identifier: AGPL-3.0-or-later
/ Copyright (C) 2026 Bel esprit D'accord Trust / SnapKitty Collective
/ Integration adapter: load existing raw Q kernels and run numerical checks
/ No new mathematics; uses only functions already defined in qsim.q and qsl.q

\l qsim.q
\l qsl.q

/ Numerical verification of existing statevector and QSL
verify:{
  -1"--- existing qsim statevector ---";
  sv:Statevector[2];
  sv:h[sv;0];
  sv:cnot[sv;0;1];
  p:probs[sv];
  -1"  probs after H+CNOT: ",.Q.s1 p;
  -1"  norm: ",string sum p;

  -1"--- existing QSL ---";
  demo[];
  -1"integration verification complete";
  }

verify[]
