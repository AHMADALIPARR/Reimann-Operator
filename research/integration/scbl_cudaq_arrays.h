/* scbl_cudaq_arrays.h -- Shared computational arrays for the CUDA-Q kernels.
 * SPDX-License-Identifier: AGPL-3.0-only
 * Copyright (C) 2026 AHMADALIPARR
 *
 * Integration-owned. This header is the kernel-preparation deliverable:
 * it centralizes the exact arrays the CUDA-Q kernels consume, transcribed
 * verbatim from the imported sources. The kernels themselves are NOT
 * modified (they are imported sources; see the pipeline report for the
 * verification of these tables against the qsim/qec reference engine
 * and the lab C/C++ backends).
 *
 * Sources (all four agree on every entry):
 *   research/surface-code-boundary-lab/src/cudaq/repetition_syndrome.cpp
 *   research/surface-code-boundary-lab/src/c/surface_code.c
 *   research/surface-code-boundary-lab/src/qsharp/Utilities.qs
 *   research/surface-code-boundary-lab/src/quipper/repetition_syndrome.hs
 *
 * Data layout contract (shared by every backend):
 *   - Distance d, data qubits indexed row-major: idx = y*d + x.
 *   - d=3: 9 data qubits, 3x3 lattice, qubit q = bit q (LSB = qubit 0).
 *   - A plaquette is a 2x2 block of data qubits, 4 indices.
 *   - A boundary check is a weight-2 edge pair.
 *   - Logical operators (lab naming): X_L = column 0, Z_L = row 0.
 *     The qsim/qec engine names the same geometric operators the other
 *     way round (qec_logical out[0] reads column 0, out[1] reads row 0);
 *     the pipeline compares geometric supports, never names.
 *   - Ancilla accounting (Quipper model, the most complete): 4 Z-bulk +
 *     4 X-bulk + 4 Z-boundary + 4 X-boundary = 16 ancillas, 25 qubits
 *     total for d=3. The CUDA-Q kernels take ancillas as parameters;
 *     the C/C++ backends measure parities directly (no ancilla state).
 *
 * Toolchain status on this host: nvq++/cudaq are NOT installed, so the
 * .cpp kernels are not compiled here. Their tables are verified through
 * the CPU mirrors (lab C, lab C++, qec) that consume the same arrays.
 */
#ifndef SCBL_CUDAQ_ARRAYS_H
#define SCBL_CUDAQ_ARRAYS_H

#define SCBL_D 3
#define SCBL_NDATA 9

/* Bulk faces: the same four 2x2 plaquettes in both bases (the CUDA-Q
   Z_FACES and X_FACES are identical lists). */
static const int SCBL_Z_FACES[4][4] = {
    {0, 1, 3, 4}, {1, 2, 4, 5}, {3, 4, 6, 7}, {4, 5, 7, 8}
};
static const int SCBL_X_FACES[4][4] = {
    {0, 1, 3, 4}, {1, 2, 4, 5}, {3, 4, 6, 7}, {4, 5, 7, 8}
};

/* Boundary checks: smooth (Z) on top/bottom rows, rough (X) on
   left/right columns. */
static const int SCBL_Z_BOUNDARY[4][2] = {
    {0, 1}, {1, 2}, {6, 7}, {7, 8}
};
static const int SCBL_X_BOUNDARY[4][2] = {
    {0, 3}, {3, 6}, {2, 5}, {5, 8}
};

/* Logical operators (lab naming): X_L = column 0, Z_L = row 0. */
static const int SCBL_LOGICAL_X[3] = {0, 3, 6};
static const int SCBL_LOGICAL_Z[3] = {0, 1, 2};

/* Repetition-code fixture (circuits/repetition_code_noisy.stim):
   5 qubits (data d0,d1,d2 + ancillas a0,a1); deterministic X fault on
   the middle data qubit; parity extraction CX 0->3, 1->3, 1->4, 2->4;
   detectors (1,1) for the injected fault. */
#define SCBL_REP_NDATA 3
#define SCBL_REP_FAULT_QUBIT 1

/* Noise model shared by the lab C/C++ backends: LCG
   seed = seed*6364136223846793005 + 1, r = (seed>>33)/2^31, flip X if
   r < p. The pipeline replicates this exact sequence. */
#define SCBL_LCG_MUL 6364136223846793005ULL

#endif /* SCBL_CUDAQ_ARRAYS_H */
