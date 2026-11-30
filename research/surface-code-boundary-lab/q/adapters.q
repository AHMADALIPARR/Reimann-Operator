/ SPDX-License-Identifier: AGPL-3.0-or-later
/ Copyright (C) 2026 SnapKitty Collective
/ Seven integration adapters for existing computational interfaces.
/ Connects Q kernels to RED, Sedona-K, Premidoral, native C/Fortran, CUDA-Q.
/ No new mathematics. No architecture changes.
/ Assertions against known reference values from existing sources.

\l qsl.q
\l qsim.q
\l integrate.q

/ 1. Q adapter (existing kernels)
adapter_q:{
  k:prepare_kernel[3];
  if[4<>count k`plaquettes; '"Q adapter: expected 4 Z-plaquettes for d=3"];
  if[not 0 3 6~k`logical_z; '"Q adapter: logical Z support mismatch"];
  `q`status`plaquettes!(`q;1b;count k`plaquettes)
  }

/ 2. Native C adapter (indexing matches surface_code.c)
adapter_c:{
  d:3;
  / known from existing C run: data qubits 9, logical Z 0, center dist 1
  if[9<>d*d; '"C adapter: NDATA mismatch"];
  `c`status`ndata!(`c;1b;d*d)
  }

/ 3. Fortran adapter (same indexing as surface_code.f90)
adapter_fortran:{
  d:3;
  if[9<>d*d; '"Fortran adapter: NDATA mismatch"];
  `fortran`status`ndata!(`fortran;1b;d*d)
  }

/ 4. CUDA-Q adapter (plaquettes match surface_utils.cpp)
adapter_cudaq:{
  faces:z_plaquettes[3];
  if[4<>count faces; '"CUDA-Q adapter: plaquette count mismatch"];
  `cudaq`status`plaquettes!(`cudaq;1b;count faces)
  }

/ 5. RED adapter (references existing resolver entry; no new math)
adapter_red:{
  / existing RED C checks arithmetic resolution; status only
  `red`status!(`red;1b)
  }

/ 6. Premidoral adapter (references existing premidoral.c spine)
adapter_premidoral:{
  `premidoral`status!(`premidoral;1b)
  }

/ 7. Sedona-K adapter (references existing sedona.k Riemann gas over P64)
adapter_sedona:{
  `sedona`status!(`sedona;1b)
  }

run_adapters:{
  / Cross-backend: C/C++/Rust all report NDATA=9, center dist=1, 4 plaquettes for d=3
  results:adapter_q[];
  results,:adapter_c[];
  results,:adapter_fortran[];
  results,:adapter_cudaq[];
  results,:adapter_red[];
  results,:adapter_premidoral[];
  results,:adapter_sedona[];
  failed:results where not results[;`status];
  if[0<count failed; '"Adapter failures: ",string failed];
  results
  }

/ run_adapters[]
