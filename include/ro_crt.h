/* SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
 * Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
 */
/* Exact CRT arithmetic (ADR-008 Phase 2). Independent C23 implementation of
 * the ZM-02 Chinese Remainder Theorem substrate, following the UORW Janet
 * oracle (kernels/arithmetic/crt.janet) semantics: the CRT result is
 * COMPUTED, never hardcoded; every intermediate uses checked i64
 * arithmetic; reconstruction reduces mod M at each step so the accumulator
 * stays below M.
 *
 * Bounds (ZM-02 moduli 977, 983, 991, 997; M = 948892238557 < 2^40):
 *   residue * cofactor < 997 * 971230541 < 2^40 < 2^63
 *   term1 * inverse    < M * 997 < 2^50 < 2^63
 *   acc + term         < 2M < 2^41 < 2^63
 * so every intermediate fits in int64 for these moduli. The checked
 * operations below still error on overflow, so larger moduli fail loudly
 * instead of wrapping silently. Do not confuse arithmetic modulo 2^64
 * with arithmetic modulo M. */
#ifndef RO_CRT_H
#define RO_CRT_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

/* ZM-02 canonical fixture (UORW). a + b = 1111111110; M = 977*983*991*997. */
#define RO_CRT_NMOD 4
extern const int64_t ro_crt_zm02_moduli[RO_CRT_NMOD];
extern const int64_t ro_crt_zm02_a;        /* 123456789 */
extern const int64_t ro_crt_zm02_b;        /* 987654321 */
extern const int64_t ro_crt_zm02_m;        /* 948892238557 */
extern const int64_t ro_crt_zm02_expected; /* 1111111110 */

/* Checked i64 arithmetic: false on overflow (or division by zero), result in *out. */
bool ro_checked_add(int64_t a, int64_t b, int64_t *out);
bool ro_checked_sub(int64_t a, int64_t b, int64_t *out);
bool ro_checked_mul(int64_t a, int64_t b, int64_t *out);
bool ro_checked_div(int64_t a, int64_t b, int64_t *out);
bool ro_checked_neg(int64_t a, int64_t *out);

/* a mod m in [0, m). Requires m > 0. */
int64_t ro_mod_pos(int64_t a, int64_t m);

/* Euclidean GCD, non-negative result. */
int64_t ro_gcd(int64_t a, int64_t b);
/* Extended GCD: *g = gcd(a, b) and a*(*x) + b*(*y) = *g. False on overflow. */
bool ro_egcd(int64_t a, int64_t b, int64_t *g, int64_t *x, int64_t *y);
/* Modular inverse of a mod m, or -1 when none exists. Requires m > 0. */
int64_t ro_mod_inv(int64_t a, int64_t m);
/* Product of xs with overflow check. False on overflow. */
bool ro_product(const int64_t *xs, size_t n, int64_t *out);
/* True when every pair of moduli is coprime. */
bool ro_pairwise_coprime(const int64_t *ms, size_t n);
/* CRT reconstruction with per-step mod-M reduction. False on overflow,
 * a non-positive modulus, or a missing modular inverse. */
bool ro_crt_reconstruct(const int64_t *residues, const int64_t *ms, size_t n, int64_t *out);
/* ZM-02 check: reconstruct the residues of (a + b) and compare against
 * direct (a + b) mod M. False when moduli are not pairwise coprime.
 * *recon and *direct are set on success. */
bool ro_crt_check(int64_t a, int64_t b, const int64_t *ms, size_t n, int64_t *recon, int64_t *direct);
/* Residues of x mod each modulus. */
void ro_crt_decompose(int64_t x, const int64_t *ms, size_t n, int64_t *residues);
/* True when 0 <= x < m (canonical representative). */
bool ro_crt_is_canonical(int64_t x, int64_t m);
/* Component-wise addition / multiplication on residue vectors (mod each modulus). */
void ro_crt_add_vec(const int64_t *a, const int64_t *b, const int64_t *ms, size_t n, int64_t *out);
void ro_crt_mul_vec(const int64_t *a, const int64_t *b, const int64_t *ms, size_t n, int64_t *out);

#endif /* RO_CRT_H */
