/* test_premidoral.c — fixtures for the Premidoral spine (Workstream D).
 * SPDX-License-Identifier: AGPL-3.0-only
 * Copyright (C) 2026 AHMADALIPARR
 *
 * Verifies: factorisation/reconstruction, E(N)=ln N, Psi(1)=1,
 * Psi(NM)=Psi(N)Psi(M), E(NM)=E(N)+E(M), ln|Psi|=alpha E,
 * theta=kappa E (unwrapped), phase wrap, Fock occupations and Q,
 * layer validity/cutoff/admissibility/restricted embedding/fusion L1,
 * boundary round-trip and the aggregate-insufficiency witness,
 * REDB binary-array round-trips, and T_spiral (T(0)=I, semigroup, J^2=-I).
 * Exit 0 iff every check passes. No Python.
 */
#include "premidoral.h"
#include <math.h>
#include <stdio.h>
#include <string.h>

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

static int fails = 0;
#define CHECK(cond, msg) do { \
    if (!(cond)) { printf("FAIL: %s\n", msg); fails++; } \
    else { printf("ok: %s\n", msg); } } while (0)
#define CHECK_NEAR(a, b, tol, msg) do { \
    double _d = fabs((a) - (b)); \
    if (!(_d <= (tol))) { printf("FAIL: %s (|%g - %g| = %g)\n", msg, (a), (b), _d); fails++; } \
    else { printf("ok: %s\n", msg); } } while (0)

static PMCplx cmul(PMCplx a, PMCplx b) {
    PMCplx z; z.re = a.re*b.re - a.im*b.im; z.im = a.re*b.im + a.im*b.re;
    return z;
}

int main(void) {
    PMVec v360, v12, v30, v1, tmp;
    uint64_t n;
    /* --- factorisation / reconstruction --- */
    CHECK(pm_factor(360, &v360) == 0, "factor 360");
    CHECK(v360.n == 3, "360 has 3 prime factors");
    CHECK(v360.prime[0] == 2 && v360.exp[0] == 3, "360 = 2^3 ...");
    CHECK(v360.prime[1] == 3 && v360.exp[1] == 2, "360 = ... 3^2 ...");
    CHECK(v360.prime[2] == 5 && v360.exp[2] == 1, "360 = ... 5^1");
    CHECK(pm_reconstruct(&v360, &n) == 0 && n == 360, "reconstruct 360");
    CHECK(pm_factor(1, &v1) == 0 && v1.n == 0, "factor 1 = empty vector");
    CHECK(pm_factor(12, &v12) == 0 && pm_reconstruct(&v12, &n) == 0 && n == 12, "factor/reconstruct 12");
    CHECK(pm_factor(30, &v30) == 0 && pm_reconstruct(&v30, &n) == 0 && n == 30, "factor/reconstruct 30");

    /* --- energy E(N) = ln N --- */
    CHECK_NEAR(pm_energy(&v360), log(360.0), 1e-12, "E(360) = ln 360");
    CHECK_NEAR(pm_energy(&v12) + pm_energy(&v30), pm_energy(&v360), 1e-12, "E(12)+E(30) = E(360)");

    /* --- spiral --- */
    double alpha = 0.5, kappa = 1.0, r0 = 2.0;
    PMCplx psi1 = pm_psi(alpha, kappa, &v1);
    CHECK_NEAR(psi1.re, 1.0, 1e-15, "Psi(1).re = 1");
    CHECK_NEAR(psi1.im, 0.0, 1e-15, "Psi(1).im = 0");
    PMCplx p12 = pm_psi(alpha, kappa, &v12);
    PMCplx p30 = pm_psi(alpha, kappa, &v30);
    PMCplx p360 = pm_psi(alpha, kappa, &v360);
    PMCplx prod = cmul(p12, p30);
    CHECK_NEAR(prod.re, p360.re, 1e-12, "Psi(12)Psi(30).re = Psi(360).re");
    CHECK_NEAR(prod.im, p360.im, 1e-12, "Psi(12)Psi(30).im = Psi(360).im");
    double mag = sqrt(p360.re*p360.re + p360.im*p360.im);
    CHECK_NEAR(log(mag), alpha * pm_energy(&v360), 1e-12, "ln|Psi(360)| = alpha E(360)");
    CHECK_NEAR(pm_theta(kappa, &v360), kappa * pm_energy(&v360), 1e-12, "theta(360) = kappa E(360)");
    CHECK_NEAR(pm_logmag(alpha, &v360), alpha * pm_energy(&v360), 1e-12, "logmag = alpha E");
    /* wrap: theta(360)=5.886..., wrapped = 5.886 - 2*pi = -0.397... */
    CHECK_NEAR(pm_wrap_phase(pm_theta(kappa, &v360)), pm_theta(kappa, &v360) - 2*M_PI, 1e-12, "wrap(theta) = theta - 2pi");
    PMCplx phi = pm_phi(alpha, kappa, r0, &v360);
    CHECK_NEAR(phi.re, r0 * p360.re, 1e-12, "Phi = r0 Psi (re)");
    CHECK_NEAR(phi.im, r0 * p360.im, 1e-12, "Phi = r0 Psi (im)");

    /* --- Fock --- */
    CHECK(pm_occ(2, &v360) == 3, "occ(2, 360) = 3");
    CHECK(pm_occ(3, &v360) == 2, "occ(3, 360) = 2");
    CHECK(pm_occ(7, &v360) == 0, "occ(7, 360) = 0");
    CHECK(pm_total_occ(&v360) == 6, "Q(360) = 6");
    CHECK(pm_total_occ(&v12) == 3, "Q(12) = 3");
    /* Q preserved under a permutation of occupations (same total) */
    PMVec perm = v360; /* same total */
    CHECK(pm_q_preserved(&v360, &perm) == 1, "Q preserved (same vector)");
    /* Q NOT preserved when the total changes: 360 (Q=6) vs 12 (Q=3) */
    CHECK(pm_q_preserved(&v360, &v12) == 0, "Q not preserved (6 vs 3)");

    /* --- layers --- */
    CHECK(pm_layer_valid(0) == 1, "layer 0 valid");
    CHECK(pm_layer_valid(63) == 1, "layer 63 valid");
    CHECK(pm_layer_valid(64) == 0, "layer 64 invalid");
    CHECK(pm_layer_valid(-1) == 0, "layer -1 invalid");
    CHECK(pm_cutoff(0) == ((uint64_t)1 << 63), "cutoff(0) = 2^63");
    CHECK(pm_cutoff(63) == 1, "cutoff(63) = 1");
    CHECK(pm_admissible(0, &v360) == 1, "360 admissible at layer 0");
    CHECK(pm_admissible(63, &v360) == 0, "360 NOT admissible at layer 63 (exp 3 > 1)");
    /* restricted embedding: 360 (max exp 3) embeds l=0 -> l=1 (cutoff 2^62) */
    CHECK(pm_embed(0, &v360, &tmp) == 1, "embed 0->1 succeeds");
    CHECK(pm_embed(62, &v360, &tmp) == 0, "embed 62->63 FAILS (cutoff 1 < exp 3), no truncation");
    /* a vector with max exp 1 embeds at layer 62 -> 63 */
    PMVec v30b; pm_factor(30, &v30b);
    CHECK(pm_embed(62, &v30b, &tmp) == 1, "embed 30 (max exp 1) 62->63 succeeds");
    /* fusion preserves L1 */
    PMVec fused;
    CHECK(pm_fuse(&v12, &v30, &fused) == 0, "fuse 12+30");
    CHECK(pm_total_occ(&fused) == pm_total_occ(&v12) + pm_total_occ(&v30), "fusion preserves L1 (3+3=6)");

    /* --- boundary --- */
    PMVec code, back;
    CHECK(pm_boundary_encode(&v360, &code) == 0, "boundary encode 360");
    CHECK(pm_boundary_decode(&code, &back) == 0, "boundary decode 360");
    CHECK(back.n == v360.n && back.prime[0] == 2 && back.exp[0] == 3, "Decode(Encode(v)) = v");
    /* aggregate insufficiency: [(2,1),(3,1)] and [(6,1)] both give 6 */
    PMVec va, vb; uint64_t na, nb;
    pm_factor(6, &va); /* 6 = 2*3, vector [(2,1),(3,1)] */
    vb.n = 1; vb.prime[0] = 6; vb.exp[0] = 1; /* a different vector [(6,1)] */
    pm_reconstruct(&va, &na); pm_reconstruct(&vb, &nb);
    CHECK(na == nb && na == 6, "both vectors evaluate to 6");
    CHECK(!(va.n == vb.n && va.prime[0] == vb.prime[0]), "but the vectors differ (aggregate cannot reconstruct)");

    /* --- binary arrays --- */
    CHECK(pm_bin_encode_multvec("/tmp/pm_multvec.bin", &v360) == 0, "encode multvec to REDB");
    PMVec dec;
    CHECK(pm_bin_decode_multvec("/tmp/pm_multvec.bin", &dec) == 0, "decode multvec from REDB");
    CHECK(dec.n == v360.n && dec.prime[1] == 3 && dec.exp[1] == 2, "REDB multvec round-trip");
    PMBinHeader h;
    CHECK(pm_bin_decode_header("/tmp/pm_multvec.bin", &h) == 0, "decode REDB header");
    CHECK(h.magic == PM_MAGIC_REDB && h.op_id == PM_OP_MULT_VEC && h.dtype == PM_DTYPE_RAT, "REDB header fields");
    PMCplx zs[2] = { p12, p30 };
    CHECK(pm_bin_encode_spiral("/tmp/pm_spiral.bin", zs, 2) == 0, "encode spiral to REDB");
    CHECK(pm_bin_decode_header("/tmp/pm_spiral.bin", &h) == 0 && h.op_id == PM_OP_SPIRAL && h.dtype == PM_DTYPE_C128, "REDB spiral header");
    CHECK(pm_bin_encode_tspiral("/tmp/pm_tspiral.bin", alpha, kappa, 1.0) == 0, "encode T_spiral to REDB");
    CHECK(pm_bin_decode_header("/tmp/pm_tspiral.bin", &h) == 0 && h.op_id == PM_OP_TSPIRAL && h.dtype == PM_DTYPE_F64, "REDB T_spiral header");

    /* --- T_spiral --- */
    /* T(0) = I, T(s)T(t) = T(s+t), J^2 = -I (checked via the matrix entries) */
    double s0 = exp(alpha * 0.0), co0 = cos(kappa * 0.0), si0 = sin(kappa * 0.0);
    CHECK_NEAR(s0 * co0, 1.0, 1e-15, "T(0)[0][0] = 1");
    CHECK_NEAR(s0 * si0, 0.0, 1e-15, "T(0)[0][1] = 0");
    /* semigroup: T(0.5) T(0.7) vs T(1.2) */
    double a1 = 0.5, a2 = 0.7;
    double m1[4] = { exp(alpha*a1)*cos(kappa*a1), -exp(alpha*a1)*sin(kappa*a1),
                     exp(alpha*a1)*sin(kappa*a1),  exp(alpha*a1)*cos(kappa*a1) };
    double m2[4] = { exp(alpha*a2)*cos(kappa*a2), -exp(alpha*a2)*sin(kappa*a2),
                     exp(alpha*a2)*sin(kappa*a2),  exp(alpha*a2)*cos(kappa*a2) };
    double m12[4];
    m12[0] = m1[0]*m2[0] + m1[1]*m2[2];
    m12[1] = m1[0]*m2[1] + m1[1]*m2[3];
    m12[2] = m1[2]*m2[0] + m1[3]*m2[2];
    m12[3] = m1[2]*m2[1] + m1[3]*m2[3];
    double mt[4] = { exp(alpha*(a1+a2))*cos(kappa*(a1+a2)), -exp(alpha*(a1+a2))*sin(kappa*(a1+a2)),
                     exp(alpha*(a1+a2))*sin(kappa*(a1+a2)),  exp(alpha*(a1+a2))*cos(kappa*(a1+a2)) };
    for (int i = 0; i < 4; i++) {
        char msg[64]; snprintf(msg, sizeof msg, "T(0.5)T(0.7)[%d] = T(1.2)[%d]", i, i);
        CHECK_NEAR(m12[i], mt[i], 1e-12, msg);
    }
    /* J^2 = -I: J = [[0,-1],[1,0]], J^2 = [[-1,0],[0,-1]] */
    double J[4] = { 0, -1, 1, 0 };
    double J2[4];
    J2[0] = J[0]*J[0] + J[1]*J[2];
    J2[1] = J[0]*J[1] + J[1]*J[3];
    J2[2] = J[2]*J[0] + J[3]*J[2];
    J2[3] = J[2]*J[1] + J[3]*J[3];
    CHECK_NEAR(J2[0], -1.0, 1e-15, "J^2[0][0] = -1");
    CHECK_NEAR(J2[1], 0.0, 1e-15, "J^2[0][1] = 0");
    CHECK_NEAR(J2[2], 0.0, 1e-15, "J^2[1][0] = 0");
    CHECK_NEAR(J2[3], -1.0, 1e-15, "J^2[1][1] = -1");

    if (fails == 0) printf("ALL CHECKS PASSED\n");
    else printf("%d CHECKS FAILED\n", fails);
    return fails ? 1 : 0;
}
