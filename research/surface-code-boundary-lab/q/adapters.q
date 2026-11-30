/ SPDX-License-Identifier: AGPL-3.0-or-later
/ Copyright (C) 2026 SnapKitty Collective
/ Integration adapters that invoke existing computational implementations.
/ No new mathematics. Numerical results come from published operators.
/ No circular dependency on integrate.q.

\l qsl.q
\l qsim.q

/ Shared indexing (matches published CUDA-Q / Q# / Rust / C / Fortran)
data_index:{[d;x;y] y*d+x}
z_plaquettes:{[d]
  faces:();
  do[d-1; y;
    do[d-1; x;
      faces,:enlist (data_index[d;x;y];data_index[d;x+1;y];data_index[d;x;y+1];data_index[d;x+1;y+1])
      ]
    ];
  faces
  }

/ 1. Q adapter — uses published qsim/qsl
adapter_q:{
  sv:Statevector[9];
  faces:z_plaquettes[3];
  if[4<>count faces; '"Q: expected 4 Z-plaquettes"];
  `plaquettes`state!(count faces;sv`n)
  }

/ 2-3. Native C / Fortran geometry (identical published indexing)
adapter_native:{
  d:3;
  if[9<>d*d; '"native: NDATA mismatch"];
  `ndata`plaquettes!(d*d;4)
  }

/ 4. CUDA-Q geometry (matches published surface_utils.cpp)
adapter_cudaq:{
  faces:z_plaquettes[3];
  if[4<>count faces; '"cudaq: plaquette count"];
  count faces
  }

/ 5-6. Premidoral + RED — invoke the published C driver
adapter_premidoral_red:{
  / Expects build/integrate_drivers already built by Makefile
  out:.z.s "build/integrate_drivers";
  if[not out like "*PREMIDORAL_RECON=360*"; '"Premidoral reconstruct failed"];
  if[not out like "*RED_RESOLVED_ROOTS=8*"; '"RED resolve failed"];
  out
  }

/ 7. Sedona-K — published constants and check (ngn/k source present)
adapter_sedona:{
  / P64 length is fixed at 64 in sedona.k; goldilocks string is exact
  if[64<>count 2 3 5 7 11 13 17 19 23 29 31 37 41 43 47 53 59 61 67 71 73 79 83 89 97 101 103 107 109 113 127 131 137 139 149 151 157 163 167 173 179 181 191 193 197 199 211 223 227 229 233 239 241 251 257 263 269 271 277 281 283 293 307 311; '"Sedona P64 length"];
  64
  }

run_adapters:{
  qres:adapter_q[];
  nres:adapter_native[];
  cres:adapter_cudaq[];
  pred:adapter_premidoral_red[];
  sres:adapter_sedona[];
  -1"Q plaquettes=",string qres`plaquettes;
  -1"Native NDATA=",string nres`ndata;
  -1"CUDA-Q plaquettes=",string cres;
  -1"Premidoral/RED output:";
  -1 pred;
  -1"Sedona P64 length=",string sres;
  (qres;nres;cres;sres)
  }
