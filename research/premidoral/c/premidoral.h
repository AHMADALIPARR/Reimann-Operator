/* premidoral.h — Multiplicity Functor Spine (Workstream D, Part VIII).
 * SPDX-License-Identifier: AGPL-3.0-only
 * Copyright (C) 2026 AHMADALIPARR
 *
 * Semantic binary arrays reuse the production REDB format from
 * research/red-functor/mathieu-operator/c/red_binarray.h:
 * little-endian header (magic 0x52454442 'REDB', version, op_id,
 * rank, rows, cols, dtype, count). Premidoral op_ids live in the
 * 0x5000 range so they never collide with the RED operator ids.
 * Exact integers and rationals are stored exactly (dtype RAT);
 * logarithms / exponentials / trig use explicit float error bounds.
 */
#ifndef PREMIDORAL_H
#define PREMIDORAL_H
#include <stdint.h>
#include <stddef.h>

/* --- REDB header (same layout as red_binarray.h) --- */
typedef struct {
    uint32_t magic;      /* 0x52454442 'REDB' */
    uint32_t version;    /* 1 */
    uint32_t op_id;      /* operator identifier */
    uint32_t rank;       /* 0=scalar, 1=vector, 2=matrix */
    uint32_t rows;
    uint32_t cols;
    uint32_t dtype;      /* 1=f64, 2=c128, 3=rational pair */
    uint32_t count;      /* number of elements */
} PMBinHeader;

#define PM_MAGIC_REDB 0x52454442u
#define PM_DTYPE_F64  1u
#define PM_DTYPE_C128 2u
#define PM_DTYPE_RAT  3u

/* --- Premidoral op_ids (0x5000 range) --- */
#define PM_OP_MULT_VEC   0x5001u  /* multiplicity vector (rational pairs) */
#define PM_OP_SPIRAL     0x5002u  /* spiral coordinates (c128) */
#define PM_OP_FOCK       0x5003u  /* Fock occupations (rational pairs) */
#define PM_OP_LAYER      0x5004u  /* layer-tagged vector */
#define PM_OP_BOUNDARY   0x5005u  /* boundary code (rational pairs) */
#define PM_OP_TSPIRAL    0x5006u  /* T_spiral(t) 2x2 (f64) */

/* --- Multiplicity vector: sparse list of (prime, exponent) --- */
#define PM_MAX_FACTORS 64
typedef struct {
    uint64_t prime[PM_MAX_FACTORS];
    uint64_t exp[PM_MAX_FACTORS];
    size_t n;              /* number of factors */
} PMVec;

/* --- Complex number (c128) --- */
typedef struct { double re, im; } PMCplx;

/* Factorisation: n >= 1 -> multiplicity vector. Returns 0 on success. */
int pm_factor(uint64_t n, PMVec *out);
/* Exact reconstruction: product p^e. Returns 0 on success, 1 on overflow. */
int pm_reconstruct(const PMVec *v, uint64_t *out);
/* Logarithmic energy E(N) = sum e_p ln(p). */
double pm_energy(const PMVec *v);
/* Spiral: Psi(N) = exp[(alpha + i kappa) E(N)]. */
PMCplx pm_psi(double alpha, double kappa, const PMVec *v);
/* Phi(N) = r0 * Psi(N). */
PMCplx pm_phi(double alpha, double kappa, double r0, const PMVec *v);
/* Unwrapped phase theta(N) = kappa * E(N). */
double pm_theta(double kappa, const PMVec *v);
/* Log magnitude ln|Psi(N)| = alpha * E(N). */
double pm_logmag(double alpha, const PMVec *v);
/* Wrap a phase to (-pi, pi]. */
double pm_wrap_phase(double theta);

/* --- Fock operators (Part V) --- */
/* Occupation of prime p in v. */
uint64_t pm_occ(uint64_t p, const PMVec *v);
/* Total occupation Q = sum e_p. */
uint64_t pm_total_occ(const PMVec *v);
/* Energy from the Hamiltonian H = sum ln(p) n_p (same as pm_energy). */
/* Multiplicity conservation: U preserves Q iff [U,Q]=0. This function
   checks whether a permutation of occupations preserves Q (it does
   iff the total is unchanged). Returns 1 if Q is preserved. */
int pm_q_preserved(const PMVec *before, const PMVec *after);

/* --- 64-layer spine (Part IV) --- */
/* Layer index valid iff 0 <= l < 64. */
int pm_layer_valid(int l);
/* Occupation cutoff at layer l: 2^(63-l). Returns 0 on overflow (l<0). */
uint64_t pm_cutoff(int l);
/* Admissible at layer l iff every exponent <= cutoff(l). */
int pm_admissible(int l, const PMVec *v);
/* Restricted embedding l -> l+1. Returns 1 and copies v to out iff
   v is admissible at l+1; returns 0 and leaves out untouched
   otherwise (never silently truncates). */
int pm_embed(int l, const PMVec *v, PMVec *out);
/* Layer fusion: concatenate (L1 norm preserved). Returns 0 on success. */
int pm_fuse(const PMVec *a, const PMVec *b, PMVec *out);

/* --- Boundary encode/decode (Part VII) --- */
/* Lossless sparse boundary code: the vector itself, canonically
   serialised. Encode writes the code into out; decode inverts it. */
int pm_boundary_encode(const PMVec *v, PMVec *out);
int pm_boundary_decode(const PMVec *c, PMVec *out);

/* --- Semantic binary arrays (Part VIII) --- */
/* Canonical serialisation: header + payload, little-endian, no padding.
   Rational pairs are stored as (numerator, denominator) uint64 pairs. */
int pm_bin_encode_multvec(const char *path, const PMVec *v);
int pm_bin_decode_multvec(const char *path, PMVec *out);
int pm_bin_encode_spiral(const char *path, const PMCplx *z, size_t n);
int pm_bin_encode_tspiral(const char *path, double alpha, double kappa, double t);
int pm_bin_decode_header(const char *path, PMBinHeader *h);

#endif /* PREMIDORAL_H */
