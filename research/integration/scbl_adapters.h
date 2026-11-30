/* scbl_adapters.h -- Central integration adapters A1-A7.
 * SPDX-License-Identifier: AGPL-3.0-only
 * Copyright (C) 2026 AHMADALIPARR
 *
 * Integration-owned. No mathematical definitions are introduced here:
 * every rule below is transcribed from an existing implementation
 * (cited per function). No file outside research/integration/ is
 * modified by this code. No Python, no HTML.
 *
 * A1  Canonical multiplicity-vector interchange.
 * A2  Embed result and error-channel interchange.
 * A3  REDB / KSB+ binary representation compatibility.
 * A4  Matrix layout, complex representation and native ABI compatibility.
 * A5  Numerical approximation and certified-result interchange.
 * A6  Premidoral / surface-code interface binding.
 * A7  Backend-specific numerical precision handling.
 */
#ifndef SCBL_ADAPTERS_H
#define SCBL_ADAPTERS_H

#include <stddef.h>
#include <stdint.h>

/* ------------------------------------------------------------------ */
/* A1 -- Canonical multiplicity vector.                               */
/* Source: research/premidoral/coq/Premidoral.v (vec = sorted list of  */
/* (prime, exponent) pairs, exponents > 0, primes strictly increasing) */
/* and research/premidoral/c/premidoral.h (PMVec, 64 factors max).     */
/* The integration type has the same layout as PMVec; conversion is a */
/* field copy, never a reinterpretation of an unowned struct.          */
/* ------------------------------------------------------------------ */
#define SC_MAX_FACTORS 64
typedef struct {
    uint64_t prime[SC_MAX_FACTORS];
    uint64_t exp[SC_MAX_FACTORS];
    size_t n;
} sc_vec;

/* 1 iff sorted strictly increasing primes, all exponents > 0. */
int sc_vec_is_canonical(const sc_vec *v);
/* Sort by prime, merge equal primes (exponents add), drop exp == 0.
   Returns 0 on success, 1 if the merged vector would exceed 64 factors. */
int sc_vec_canonicalize(const sc_vec *in, sc_vec *out);
/* Concatenation (the C/BQN Fuse semantics) followed by canonicalize. */
int sc_vec_fuse_canonical(const sc_vec *a, const sc_vec *b, sc_vec *out);
/* Exact reconstruction product p^e; 0 ok, 1 on overflow (u64). */
int sc_vec_reconstruct(const sc_vec *v, uint64_t *out);
/* E(v) = sum e_p ln(p), f64. Same sum, same order as pm_energy. */
double sc_vec_energy(const sc_vec *v);
/* Total occupation Q = sum e_p. */
uint64_t sc_vec_total_occ(const sc_vec *v);

/* ------------------------------------------------------------------ */
/* A2 -- Embed result and error-channel interchange.                  */
/* Source rule (premidoral C/Coq/BQN, all three): a vector at layer l */
/* embeds into layer l+1 unchanged IFF every exponent <= 2^(63-(l+1)); */
/* otherwise the embedding fails and nothing is truncated or copied.  */
/* Encodings normalized here: Coq option (Some/None), C int (1/0 with */
/* out untouched on failure), BQN pair <ok, v>.                        */
/* ------------------------------------------------------------------ */
typedef struct { int ok; sc_vec v; } sc_embed_result;
/* Cutoff at layer l: 2^(63-l). Returns 0 for l outside [0,63]. */
uint64_t sc_cutoff(int l);
/* Admissible at layer l iff every exponent <= cutoff(l). */
int sc_admissible(int l, const sc_vec *v);
/* Embed l -> l+1. ok=1 and out=v iff admissible at l+1; ok=0 and out */
/* left untouched otherwise. */
sc_embed_result sc_embed(int l, const sc_vec *v);
/* C-encoding view of the same result: 1/0, out written only on success. */
int sc_embed_c(int l, const sc_vec *v, sc_vec *out);

/* ------------------------------------------------------------------ */
/* A3 -- REDB / KSB+ binary representation compatibility.             */
/* REDB source: research/red-functor/mathieu-operator/c/red_binarray.h */
/* (BinHeader: 8x uint32, magic 0x52454442, version 1, op_id, rank,   */
/* rows, cols, dtype 1=f64 2=c128 3=RAT, count). The production writer */
/* writes the struct and payload native-endian and hardcodes rank=2;  */
/* this adapter writes explicit little-endian header AND payload, and */
/* its reader validates magic/version/dtype/count and derives shape   */
/* from rows/cols/count, never trusting rank alone.                    */
/* KSB+ source: research/red-functor/sovereign-finance/k/binary.k     */
/* (envenc/envdec): 20-byte big-endian header "KSB+", u16 version=1,  */
/* u16 header length=20, u16 flags=0, u16 reserved=0, u32 payload     */
/* length, u32 CRC-32/ISO-HDLC, then payload. u64 values are (hi;lo)  */
/* u32 pairs. MAXPAY 16777216.                                        */
/* Op_id namespaces (no registry exists in-tree for RED ids):         */
/*   0x5000 range: premidoral (existing, untouched here).              */
/*   0x6000 range: integration / surface-code-boundary-lab payloads.  */
/* ------------------------------------------------------------------ */
#define SC_REDB_MAGIC 0x52454442u
#define SC_REDB_VERSION 1u
#define SC_DTYPE_F64 1u
#define SC_DTYPE_C128 2u
#define SC_DTYPE_RAT 3u
#define SC_OP_SYNDROME 0x6001u  /* syndrome vector, f64 0.0/1.0 */
#define SC_OP_BOUNDARY 0x6002u  /* boundary distances, f64 */
#define SC_OP_MATRIX_F64 0x6003u /* row-major f64 matrix */
#define SC_OP_MATRIX_C128 0x6004u /* interleaved (re,im) f64 pairs */
#define SC_OP_MULTVEC 0x6005u   /* multiplicity vector (prime,exp) u64 pairs */

typedef struct {
    uint32_t magic, version, op_id, rank, rows, cols, dtype, count;
} sc_redb_header;

/* Write a REDB file: explicit little-endian header + payload.
   rank is derived from the shape (0 scalar, 1 vector, 2 matrix).
   Returns 0 on success, -1 on I/O error. */
int sc_redb_write_f64(const char *path, uint32_t op_id,
                      uint32_t rows, uint32_t cols,
                      const double *data, size_t n);
/* Write a REDB file holding (prime,exp) u64 pairs, dtype RAT. */
int sc_redb_write_multvec(const char *path, uint32_t op_id, const sc_vec *v);
int sc_redb_read_header(const char *path, sc_redb_header *h);
int sc_redb_read_f64(const char *path, double *out, size_t maxn, size_t *n);
int sc_redb_read_multvec(const char *path, sc_vec *out);

/* KSB+ envelope. Returns 0 on success, -1 on error (magic, version,
   header length, flags, reserved, limit, truncated, trailing, checksum). */
uint32_t sc_crc32_iso_hdlc(const uint8_t *data, size_t n);
int sc_ksb_write(const char *path, const uint8_t *payload, size_t n);
int sc_ksb_read(const char *path, uint8_t *out, size_t maxn, size_t *n);
/* Bridge: re-wrap payload bytes between envelopes, preserving bytes. */
int sc_redb_payload_to_ksb(const char *redb_path, const char *ksb_path);
int sc_ksb_payload_to_redb(const char *ksb_path, const char *redb_path,
                           uint32_t op_id, uint32_t rows, uint32_t cols);

/* ------------------------------------------------------------------ */
/* A4 -- Matrix layout, complex representation, native ABI.           */
/* Sources: red_functor.bqn (n x n x 2 interleaved), ro_kernels.h     */
/* (row-major split re/im), qsim.h (flat row-major complex gates),    */
/* RedFunctorOps.def (Matrix [0..255],[0..255], LONGREAL width is     */
/* implementation-defined and is NOT assumed to be f64).              */
/* Fortran note: ro_eigvalsh's Fortran side sees a column-major view  */
/* of row-major data (the matrix is transposed); the pipeline calls   */
/* it only on Hermitian matrices, whose eigenvalues are transpose-    */
/* invariant.                                                          */
/* ------------------------------------------------------------------ */
typedef struct { double re, im; } sc_cplx;
/* BQN n x n x 2 interleaved (flat 2*n*n doubles, [i][j][k]) ->
   split row-major re/im (two n*n arrays). */
void sc_interleaved_to_split(const double *inter, size_t n,
                             double *re, double *im);
/* Split row-major re/im -> flat row-major complex ([row*n+col] pairs). */
void sc_split_to_flat(const double *re, const double *im, size_t n,
                      sc_cplx *flat);
/* Flat row-major complex -> interleaved. */
void sc_flat_to_interleaved(const sc_cplx *flat, size_t n, double *inter);
/* Host ABI guard: 1 iff 64-bit little-endian (the format's assumption). */
int sc_abi_host_ok(void);
/* 1 iff the n x n complex matrix (split re/im) is Hermitian within tol. */
int sc_is_hermitian(const double *re, const double *im, size_t n, double tol);

/* ------------------------------------------------------------------ */
/* A5 -- Approximation vs certified-result interchange.               */
/* The BQN SigmaMin is an approximation (inverse iteration + Rayleigh  */
/* quotient); it is NEVER upgraded to certified. The exact 2x2 closed  */
/* form (red_binarray.c sigma_min_2x2, sigma_oracle.bqn) is exact     */
/* evaluation for 2x2 only, labelled as such -- never as a proof       */
/* certificate. A certified interval exists only in the Modula-2 /    */
/* Isabelle path (CertifiedInterval), which is not executed here.      */
/* ------------------------------------------------------------------ */
typedef struct {
    double value;
    int certified;      /* 1 only for exact closed-form 2x2 evaluation */
    const char *method; /* which path produced the value */
} sc_sigma_result;
sc_sigma_result sc_sigma_from_bqn(double v);
sc_sigma_result sc_sigma_from_exact2x2(double v);
/* Compare an approximate value against the exact value; returns 0 if
   |approx - exact| <= tol, else 1. The approximation error is reported,
   never certified away. */
int sc_sigma_compare(double approx, double exact, double tol, double *err_out);

/* ------------------------------------------------------------------ */
/* A6 -- Premidoral / surface-code interface binding.                 */
/* Distance formula (REGISTER.md Therom 42, preserved exactly, never  */
/* altered to force compatibility): d_l = ceil(log2(64 - l)) + 3.    */
/* qsim supports odd d in {3,5,...,15} (qsim.h / qec.h QEC_MAX_D 15). */
/* Unsupported distances are REPORTED, never silently rounded.        */
/* ------------------------------------------------------------------ */
/* d_l for layer l in [0,63]; -1 for l outside range. */
int sc_layer_distance(int l);
/* 1 iff d_l is odd and 3 <= d_l <= 15 (callable into qsim). */
int sc_layer_supported(int l);
/* Count of unsupported layers in [0,63]. */
int sc_layer_unsupported_count(void);

/* ------------------------------------------------------------------ */
/* A7 -- Backend-specific numerical precision handling.               */
/* f64: C / Fortran real(kind=8) / BQN / qsim / ro kernels.            */
/* REAL(16): ro_zeta_q internal parse only (not used by the pipeline). */
/* Klong reals: 9-digit (documented; Klong is not executed here).      */
/* Coq/Lean nat: exact unbounded integers (canonical vectors only).    */
/* Modula-2 LONGREAL: implementation-defined width, never assumed f64. */
/* ngn/k int64: signed; the Goldilocks prime does not fit (kept as     */
/* string + f64 approximation, as in sedona.k).                        */
/* ------------------------------------------------------------------ */
/* 1 iff |a-b| <= tol * max(1, |a|, |b|). */
int sc_near(double a, double b, double tol);
/* f64 comparison against a decimal string (strtod), same rule. */
int sc_near_str(double a, const char *s, double tol);

#endif /* SCBL_ADAPTERS_H */
