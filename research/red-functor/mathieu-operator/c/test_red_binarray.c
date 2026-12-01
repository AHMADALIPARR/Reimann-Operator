/* test_red_binarray.c — driver for red_binarray.c
 * SPDX-License-Identifier: AGPL-3.0-only
 * Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
 *
 * Asserts encode/decode header+payload bytes and the operator
 * identities with expected values computed independently of the
 * functions under test. Exit 0 iff every check passes. No Python.
 */
#include "red_binarray.h"

#include <math.h>
#include <stdio.h>
#include <stdint.h>
#include <string.h>

static int fails = 0;

#define CHECK(cond, msg) do { \
    if (!(cond)) { printf("FAIL: %s\n", msg); fails++; } \
    else { printf("ok: %s\n", msg); } \
} while (0)

#define CHECK_NEAR(a, b, tol, msg) do { \
    double _d = fabs((double)(a) - (double)(b)); \
    if (!(_d <= (tol))) { \
        printf("FAIL: %s (|%g - %g| = %g)\n", msg, (double)(a), (double)(b), _d); \
        fails++; \
    } else { \
        printf("ok: %s\n", msg); \
    } \
} while (0)

static uint32_t u32le(const unsigned char *p) {
    return (uint32_t)p[0]
         | ((uint32_t)p[1] << 8)
         | ((uint32_t)p[2] << 16)
         | ((uint32_t)p[3] << 24);
}

static void put_u32le(unsigned char *p, uint32_t x) {
    p[0] = (unsigned char)(x & 0xffu);
    p[1] = (unsigned char)((x >> 8) & 0xffu);
    p[2] = (unsigned char)((x >> 16) & 0xffu);
    p[3] = (unsigned char)((x >> 24) & 0xffu);
}

/* Independent 2x2 row-major product, used only in the driver. */
static void mul2(const double A[4], const double B[4], double C[4]) {
    C[0] = A[0]*B[0] + A[1]*B[2];
    C[1] = A[0]*B[1] + A[1]*B[3];
    C[2] = A[2]*B[0] + A[3]*B[2];
    C[3] = A[2]*B[1] + A[3]*B[3];
}

static const char *kPath = "/tmp/ro-test-red-binarray.bin";
static const char *kPathHand = "/tmp/ro-test-red-binarray-hand.bin";
static const char *kPathBad = "/tmp/ro-test-red-binarray-bad.bin";

static void test_bin_roundtrip(void) {
    const uint32_t op_id = 0x11u;
    const uint32_t rows = 2, cols = 2;
    const double data[4] = {1.0, -2.5, 0.0, 4.0};
    const size_t n = 4;

    CHECK(bin_encode_f64(kPath, op_id, rows, cols, data, n) == 0,
          "bin_encode_f64 writes the file");

    /* Read raw bytes and check the header without calling decode. */
    FILE *f = fopen(kPath, "rb");
    CHECK(f != NULL, "encoded file is readable");
    unsigned char raw[32 + 4 * sizeof(double)];
    size_t got = f ? fread(raw, 1, sizeof raw, f) : 0;
    if (f) fclose(f);
    CHECK(got == sizeof raw, "encoded file is header + 4 f64");
    CHECK(u32le(raw + 0) == MAGIC_REDB, "magic is 0x52454442 REDB");
    CHECK(u32le(raw + 4) == 1u, "version is 1");
    CHECK(u32le(raw + 8) == op_id, "op_id is the value passed in");
    CHECK(u32le(raw + 12) == 2u, "rank is 2 (encode always writes rank 2)");
    CHECK(u32le(raw + 16) == rows, "rows match");
    CHECK(u32le(raw + 20) == cols, "cols match");
    CHECK(u32le(raw + 24) == DTYPE_F64, "dtype is F64");
    CHECK(u32le(raw + 28) == (uint32_t)n, "count is 4");
    CHECK(memcmp(raw + 32, data, sizeof data) == 0,
          "payload bytes equal the input doubles");

    BinHeader h;
    memset(&h, 0, sizeof h);
    CHECK(bin_decode_header(kPath, &h) == 0, "bin_decode_header returns 0");
    CHECK(h.magic == MAGIC_REDB && h.version == 1 && h.op_id == op_id
          && h.rank == 2 && h.rows == rows && h.cols == cols
          && h.dtype == DTYPE_F64 && h.count == n,
          "bin_decode_header fields");

    double out[4] = {0, 0, 0, 0};
    size_t nout = 0;
    CHECK(bin_decode_f64(kPath, out, 4, &nout) == 0, "bin_decode_f64 returns 0");
    CHECK(nout == 4, "bin_decode_f64 count is 4");
    CHECK(memcmp(out, data, sizeof data) == 0, "decoded payload equals input");

    /* Tight maxn < count: the library reports failure (got != h.count). */
    double small[2];
    size_t nsmall = 0;
    CHECK(bin_decode_f64(kPath, small, 2, &nsmall) == -1,
          "bin_decode_f64 with maxn < count returns -1");

    /* Independently written file, then decoded. */
    unsigned char hand[32 + sizeof data];
    put_u32le(hand + 0, MAGIC_REDB);
    put_u32le(hand + 4, 1u);
    put_u32le(hand + 8, 0x22u);
    put_u32le(hand + 12, 2u);
    put_u32le(hand + 16, 1u);
    put_u32le(hand + 20, 4u);
    put_u32le(hand + 24, DTYPE_F64);
    put_u32le(hand + 28, 4u);
    memcpy(hand + 32, data, sizeof data);
    FILE *hf = fopen(kPathHand, "wb");
    CHECK(hf != NULL && fwrite(hand, 1, sizeof hand, hf) == sizeof hand,
          "hand-written REDB file");
    if (hf) fclose(hf);
    BinHeader hh;
    CHECK(bin_decode_header(kPathHand, &hh) == 0
          && hh.op_id == 0x22u && hh.rows == 1 && hh.cols == 4 && hh.count == 4,
          "decode header of hand-written file");
    double hout[4];
    size_t hn = 0;
    CHECK(bin_decode_f64(kPathHand, hout, 4, &hn) == 0 && hn == 4
          && memcmp(hout, data, sizeof data) == 0,
          "decode payload of hand-written file");

    /* Bad magic must fail. */
    memcpy(hand, "XXXX", 4);
    FILE *bf = fopen(kPathBad, "wb");
    CHECK(bf != NULL && fwrite(hand, 1, sizeof hand, bf) == sizeof hand,
          "bad-magic file written");
    if (bf) fclose(bf);
    BinHeader bh;
    CHECK(bin_decode_header(kPathBad, &bh) == -1,
          "bin_decode_header rejects bad magic");
    CHECK(bin_decode_f64(kPathBad, hout, 4, &hn) == -1,
          "bin_decode_f64 rejects bad magic");

    CHECK(bin_decode_header("/no/such/red_binarray_path.bin", &h) == -1,
          "bin_decode_header rejects a missing path");

    remove(kPath);
    remove(kPathHand);
    remove(kPathBad);
}

static void test_red_jacobian(void) {
    const double C = 1e-12, L = 1e-9, gp = 1.6321205588285577;
    const double expect_j1 = 1.0 / (C * gp);
    const double expect_j2 = (1.0 - gp) / L;
    double J[4] = {NAN, NAN, NAN, NAN};
    red_jacobian(C, L, gp, J);
    CHECK_NEAR(J[0], 0.0, 0.0, "J00 is 0");
    CHECK_NEAR(J[1], expect_j1, 0.0, "J01 is 1/(C gp)");
    CHECK_NEAR(J[2], expect_j2, 0.0, "J10 is (1-gp)/L");
    CHECK_NEAR(J[3], 0.0, 0.0, "J11 is 0");

    /* Invariant: J^2 = -ω^2 I with ω = sqrt((gp-1)/(L C gp)). */
    const double omega = sqrt((gp - 1.0) / (L * C * gp));
    const double w2 = omega * omega;
    double J2[4];
    mul2(J, J, J2);
    CHECK_NEAR(J2[0], -w2, 1e-6, "J^2 00 = -ω^2");
    CHECK_NEAR(J2[1], 0.0, 1e-6, "J^2 01 = 0");
    CHECK_NEAR(J2[2], 0.0, 1e-6, "J^2 10 = 0");
    CHECK_NEAR(J2[3], -w2, 1e-6, "J^2 11 = -ω^2");
}

static void test_red_normalize(void) {
    const double a = 16.0, b = 1.0;
    const double w_expect = 4.0; /* sqrt(16*1) */
    double w = 0.0, Jn[4] = {NAN, NAN, NAN, NAN};
    red_normalize(a, b, &w, Jn);
    CHECK_NEAR(w, w_expect, 0.0, "w = sqrt(a b) = 4");
    CHECK_NEAR(Jn[0], 0.0, 0.0, "Jnorm00 is 0");
    CHECK_NEAR(Jn[1], a / w_expect, 0.0, "Jnorm01 = a/w = 4");
    CHECK_NEAR(Jn[2], -b / w_expect, 0.0, "Jnorm10 = -b/w = -0.25");
    CHECK_NEAR(Jn[3], 0.0, 0.0, "Jnorm11 is 0");

    /* J_norm^2 = -I */
    double Jn2[4];
    mul2(Jn, Jn, Jn2);
    CHECK_NEAR(Jn2[0], -1.0, 1e-15, "Jnorm^2 00 = -1");
    CHECK_NEAR(Jn2[1], 0.0, 1e-15, "Jnorm^2 01 = 0");
    CHECK_NEAR(Jn2[2], 0.0, 1e-15, "Jnorm^2 10 = 0");
    CHECK_NEAR(Jn2[3], -1.0, 1e-15, "Jnorm^2 11 = -1");
}

static void test_weighted_adjoint(void) {
    /* General case, expected residual computed here, not from the library.
     * J = [[0,2],[3,0]], G = diag(5,7).
     * J^T = [[0,3],[2,0]]
     * J^T G = [[0,21],[10,0]], G J = [[0,10],[21,0]]
     * residual = [[0,31],[31,0]]
     */
    const double J[4] = {0.0, 2.0, 3.0, 0.0};
    const double G[4] = {5.0, 0.0, 0.0, 7.0};
    double res[4] = {NAN, NAN, NAN, NAN};
    weighted_adjoint_residual(J, G, res);
    CHECK_NEAR(res[0], 0.0, 0.0, "residual 00 = 0");
    CHECK_NEAR(res[1], 31.0, 0.0, "residual 01 = 31");
    CHECK_NEAR(res[2], 31.0, 0.0, "residual 10 = 31");
    CHECK_NEAR(res[3], 0.0, 0.0, "residual 11 = 0");

    /* Contract case: J = Jnorm(a,b), G = diag(b,a) ⇒ residual is 0. */
    const double a = 16.0, b = 1.0, w = 4.0;
    const double Jn[4] = {0.0, a / w, -b / w, 0.0};
    const double Gsk[4] = {b, 0.0, 0.0, a};
    double r0[4];
    weighted_adjoint_residual(Jn, Gsk, r0);
    CHECK_NEAR(r0[0], 0.0, 1e-15, "skew residual 00 = 0");
    CHECK_NEAR(r0[1], 0.0, 1e-15, "skew residual 01 = 0");
    CHECK_NEAR(r0[2], 0.0, 1e-15, "skew residual 10 = 0");
    CHECK_NEAR(r0[3], 0.0, 1e-15, "skew residual 11 = 0");
}

static void test_spectral_projectors(void) {
    /* Jnorm for a=1,b=1: [[0,1],[-1,0]].
     * B = i Jnorm = [[0, i], [-i, 0]]
     * P+ = (I+B)/2 = [[1/2, i/2], [-i/2, 1/2]]
     * P- = (I-B)/2 = [[1/2, -i/2], [i/2, 1/2]]
     * Stored as interleaved re,im per matrix entry.
     */
    const double Jn[4] = {0.0, 1.0, -1.0, 0.0};
    double Pp[8], Pm[8];
    for (int i = 0; i < 8; i++) { Pp[i] = NAN; Pm[i] = NAN; }
    spectral_projectors(Jn, Pp, Pm);
    const double pplus_expect[8]  = {0.5, 0.0,  0.0, 0.5,  0.0, -0.5,  0.5, 0.0};
    const double pminus_expect[8] = {0.5, 0.0,  0.0, -0.5, 0.0,  0.5,  0.5, 0.0};
    int pp_ok = 1, pm_ok = 1;
    for (int i = 0; i < 8; i++) {
        if (fabs(Pp[i] - pplus_expect[i]) > 1e-15) pp_ok = 0;
        if (fabs(Pm[i] - pminus_expect[i]) > 1e-15) pm_ok = 0;
    }
    CHECK(pp_ok, "P+ = (I + i Jnorm)/2");
    CHECK(pm_ok, "P- = (I - i Jnorm)/2");
}

static void test_sigma_min(void) {
    const double diag[4] = {3.0, 0.0, 0.0, 4.0};
    CHECK_NEAR(sigma_min_2x2(diag), 3.0, 1e-15, "σ_min(diag(3,4)) = 3");

    const double ident[4] = {1.0, 0.0, 0.0, 1.0};
    CHECK_NEAR(sigma_min_2x2(ident), 1.0, 1e-15, "σ_min(I) = 1");

    const double nil[4] = {0.0, 2.0, 0.0, 0.0};
    CHECK_NEAR(sigma_min_2x2(nil), 0.0, 1e-15, "σ_min([[0,2],[0,0]]) = 0");

    /* Jnorm(a=16,b=1): σ_min = sqrt(min(a,b)/max(a,b)) = 1/4 */
    const double jn[4] = {0.0, 4.0, -0.25, 0.0};
    CHECK_NEAR(sigma_min_2x2(jn), 0.25, 1e-15, "σ_min(Jnorm(16,1)) = 1/4");
}

static void test_heat_and_trunc(void) {
    /* d=[1,2], E=[0,0], β=1 → 1+2=3, exact. */
    const double d0[2] = {1.0, 2.0};
    const double e0[2] = {0.0, 0.0};
    CHECK_NEAR(heat_trace(d0, e0, 2, 1.0), 3.0, 0.0, "heat_trace E=0 is sum d");

    /* d=[2,3], E=[0, log(2)], β=2 → 2 + 3*exp(-2 log 2) = 2 + 3/4 = 2.75 */
    const double d1[2] = {2.0, 3.0};
    const double e1[2] = {0.0, log(2.0)};
    CHECK_NEAR(heat_trace(d1, e1, 2, 2.0), 2.75, 1e-15,
               "heat_trace = 2 + 3/4");

    /* β=0 → exp(0)*Z_half = Z_half, exact. */
    CHECK_NEAR(truncation_bound(0.0, 10, 5.0), 5.0, 0.0,
               "truncation_bound(β=0) = Z_half");

    /* Independent formula: exp(-β (N+7/8)/2) * Z_half */
    const double beta = 2.0;
    const int N = 1;
    const double Z_half = 1.0;
    const double expect = exp(-beta * (N + 7.0 / 8.0) / 2.0) * Z_half;
    CHECK_NEAR(truncation_bound(beta, N, Z_half), expect, 0.0,
               "truncation_bound matches exp(-β(N+7/8)/2) Z_half");
}

int main(void) {
    CHECK(sizeof(BinHeader) == 32, "BinHeader is 8×u32 = 32 bytes");
    test_bin_roundtrip();
    test_red_jacobian();
    test_red_normalize();
    test_weighted_adjoint();
    test_spectral_projectors();
    test_sigma_min();
    test_heat_and_trunc();
    if (fails) {
        printf("FAILED: %d check(s)\n", fails);
        return 1;
    }
    printf("ALL CHECKS PASSED\n");
    return 0;
}
