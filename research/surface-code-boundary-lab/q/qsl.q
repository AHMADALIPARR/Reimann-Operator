/ SPDX-License-Identifier: AGPL-3.0-or-later
/ Copyright (C) 2026 Bel esprit D'accord Trust / SnapKitty Collective
/ QSL kernel mirrored from Python qsl.py
/ Quantum Separation Logic (heap isolation) and Quantum Speed Limit

HBAR:1.0
PLANCK_TIME:1e-6

/ Ultrametric distance p^{-v_p(a-b)} for p=2 (trailing zeros of XOR)
padic_distance:{[a;b;p]
  p:2^p;  / default p=2
  d:a xor b;
  $[d=0;0.0;
    v:(d and neg d) ?[bit_length]-1;
    p xexp neg v]
  }

heap_isolated:{[a;b;eps]
  eps:0.1^eps;
  padic_distance[a;b]>eps
  }

mandelstam_tamm:{[dh]
  $[dh<=0;0w;
    (acos -1)*HBAR%(2.0*dh)]
  }

margolus_levitin:{[mh]
  $[mh<=0;0w;
    (acos -1)*HBAR%(2.0*mh)]
  }

qsl_time:{[dh;mh]
  max(mandelstam_tamm[dh];margolus_levitin[mh];PLANCK_TIME)
  }

verify_speed_limit:{[elapsed;dh;mh]
  elapsed>=qsl_time[dh;mh]
  }

verify_separation:{[pairs;eps]
  eps:0.1^eps;
  all heap_isolated[;eps] each pairs
  }

demo:{
  -1"QSL demo";
  -1"  padic(1,3)=",string padic_distance[1;3];
  -1"  isolated(0,1)=",string heap_isolated[0;1];
  -1"  tau_MT(1.0)=",string mandelstam_tamm[1.0];
  -1"  tau_QSL(1,1)=",string qsl_time[1.0;1.0];
  -1"  speed ok=",string verify_speed_limit[2.0;1.0;1.0];
  -1"  sep ok=",string verify_separation[(0;8);(1;4)];
  }

/ demo[]
