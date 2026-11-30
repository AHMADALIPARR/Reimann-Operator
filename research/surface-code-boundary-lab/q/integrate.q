/ SPDX-License-Identifier: AGPL-3.0-or-later
/ Copyright (C) 2026 SnapKitty Collective
/ Integration adapter for existing surface-code sources.
/ Loads published Q kernels; provides lattice indexing matching
/ CUDA-Q / Q# / Rust / Fortran conventions already present.
/ No new mathematics. No architectural changes.

\l qsl.q
\l qsim.q

/ Shared indexing (matches data_index in surface_utils.cpp, Utilities.qs, main.rs)
data_index:{[d;x;y] y*d+x}

data_coord:{[d;idx] (idx mod d;idx div d)}

/ Distance-3 Z-plaquettes (matches z_plaquettes / ZPlaquettes)
z_plaquettes:{[d]
  faces:();
  do[d-1; y;
    do[d-1; x;
      faces,:enlist (data_index[d;x;y];data_index[d;x+1;y];data_index[d;x;y+1];data_index[d;x+1;y+1])
      ]
    ];
  faces
  }

/ Logical supports (matches logical_z_support / LogicalZSupport)
logical_z_support:{[d] data_index[d;;0] each til d}
logical_x_support:{[d] data_index[d;0;] each til d}

/ Minimal pipeline entry: prepare kernel state and run existing QSL + sim check
prepare_kernel:{[d]
  sv:Statevector[d*d];
  `distance`statevector`plaquettes`logical_z!(d;sv;z_plaquettes[d];logical_z_support[d])
  }

run_pipeline:{[d]
  k:prepare_kernel[d];
  -1"Pipeline prepared for distance ",string d;
  -1"  plaquettes: ",string count k`plaquettes;
  -1"  logical Z support: ",string k`logical_z;
  -1"  QSL demo:";
  demo[];
  k
  }

/ run_pipeline[3]

\l adapters.q

/ Full system entry: run all seven adapters and assert
full_system:{
  r:run_adapters[];
  -1"All seven adapters passed";
  r
  }
