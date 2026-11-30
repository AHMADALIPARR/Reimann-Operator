/ SPDX-License-Identifier: AGPL-3.0-or-later
/ Copyright (C) 2026 Bel esprit D'accord Trust / SnapKitty Collective
/ Statevector simulator mirrored from src/sim/qsim.py
/ Complex represented as (real;imag) float pairs where needed

/ Note: Q native complex is available in recent kdb+ as 1 2f form;
/ here we use explicit pairs for portability.

Statevector:{[n]
  amp:((1<<n)#0 0f);   / list of (re;im)
  amp[0]:1 0f;
  `n`amp!(n;amp)
  }

apply_1q:{[sv;gate;q]
  / gate is 2x2 of (re;im) pairs
  n:sv`n;
  amp:sv`amp;
  new:(1<<n)#0 0f;
  do[1<<n; i;
    if[0=(i bitand 1<<q);   / process each basis pair once
      i0:i; i1:i bitxor 1<<q;
      a0:amp[i0]; a1:amp[i1];
      / matrix-vector on complex pairs (simplified mul)
      new[i0]: (gate[0;0][0]*a0[0] - gate[0;0][1]*a0[1] + gate[0;1][0]*a1[0] - gate[0;1][1]*a1[1];
                gate[0;0][0]*a0[1] + gate[0;0][1]*a0[0] + gate[0;1][0]*a1[1] + gate[0;1][1]*a1[0]);
      new[i1]: (gate[1;0][0]*a0[0] - gate[1;0][1]*a0[1] + gate[1;1][0]*a1[0] - gate[1;1][1]*a1[1];
                gate[1;0][0]*a0[1] + gate[1;0][1]*a0[0] + gate[1;1][0]*a1[1] + gate[1;1][1]*a1[0]);
      ];
    ];
  sv[`amp]:new;
  sv
  }

h:{[sv;q]
  s:1%sqrt 2;
  g:((s 0f;s 0f);(s 0f;neg s 0f));
  apply_1q[sv;g;q]
  }

x:{[sv;q]
  g:((0 0f;1 0f);(1 0f;0 0f));
  apply_1q[sv;g;q]
  }

z:{[sv;q]
  g:((1 0f;0 0f);(0 0f;neg 1 0f));
  apply_1q[sv;g;q]
  }

cnot:{[sv;c;t]
  amp:sv`amp;
  n:sv`n;
  do[1<<n; i;
    if[0<>(i bitand 1<<c);
      j:i bitxor 1<<t;
      if[i<j;
        tmp:amp[i]; amp[i]:amp[j]; amp[j]:tmp;
        ];
      ];
    ];
  sv[`amp]:amp;
  sv
  }

probs:{[sv] {x[0]*x[0]+x[1]*x[1]} each sv`amp}

/ Circuit is a list of ops; run builds statevector and applies
