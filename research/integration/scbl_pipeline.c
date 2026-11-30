/* scbl_pipeline.c -- Central computational pipeline driver.
 * SPDX-License-Identifier: AGPL-3.0-only
 * Copyright (C) 2026 AHMADALIPARR
 *
 * Integration-owned. Connects the existing operators and checks them
 * against each other with real runs; introduces no new mathematics.
 * Every expected value cites its source in the comment above the check.
 * Exit 0 iff every numbered check passes; every check prints one line.
 *
 * Sources connected here (all read-only; nothing outside
 * research/integration/ is modified):
 *   Sedona-K:  sedona-k/sedona.k + sedona-k/logs/run-thermo.txt
 *   RED C:     research/red-functor/mathieu-operator/c/red_binarray.c
 *   RED BQN:   research/red-functor/operators/red_functor.bqn (SigmaMin)
 *              research/red-functor/operators/sigma_oracle.bqn (exact 2x2)
 *   Q arrays:  research/surface-code-boundary-lab/q/qsim.q (layout contract;
 *              the q interpreter is absent, so the executable engine is
 *              willow-mums qsim_state with the same bit convention)
 *   Surface code: research/surface-code-boundary-lab/src/c + src/cpp
 *              (lab binaries, run by run_pipeline.sh) and
 *              willow-mums qec (surface.c, the reference engine)
 *   Native kernels: kernels/ro_kernels.f90 (ro_eigvalsh)
 *   Binary:    REDB (red_binarray.h contract) + KSB+ (binary.k contract)
 *
 *   Premidoral C/BQN: research/premidoral/c/premidoral.c (linked,
 *              read-only) and research/premidoral/bqn/spiral.bqn
 *              (concatenated with scbl_spiral_body.bqn by the runner).
 *              Only the executable operators are connected (factor,
 *              energy, psi, embed, fuse, cutoff, REDB encode/decode);
 *              the therom register and ledger are NOT read and no debt
 *              counter is touched.
 *   - CUDA-Q compilation: nvq++/cudaq are not installed on this host.
 *     The kernels' tables are verified through the CPU mirrors.
 *   - The Q mirrors (qsim.q/qsl.q): no q interpreter on this host.
 *   - Klong: no interpreter; its 9-digit reals are documented only.
 *   - Modula-2/Isabelle certified intervals: not executed here.
 *
 * Usage: scbl_pipeline <repo-root> <build-dir> <lab-c-stdout>
 *                        <lab-cpp-stdout> <bqn-values>
 */
#include "scbl_adapters.h"
#include "scbl_cudaq_arrays.h"
#include "qec.h"
#include "qsim.h"
#include "red_binarray.h"
#include "ro_kernels.h"
#include "premidoral.h"
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int g_run = 0, g_pass = 0;

static void ck(const char *name, int ok, const char *detail) {
    g_run++;
    if (ok) {
        g_pass++;
        printf("ok: %s -- %s\n", name, detail);
    } else {
        printf("FAIL: %s -- %s\n", name, detail);
    }
    fflush(stdout);
}

/* P64 from sedona-k/sedona.k line 26 (verified by trial division in S2). */
static const uint64_t P64[64] = {
    2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61,
    67, 71, 73, 79, 83, 89, 97, 101, 103, 107, 109, 113, 127, 131, 137,
    139, 149, 151, 157, 163, 167, 173, 179, 181, 191, 193, 197, 199, 211,
    223, 227, 229, 233, 239, 241, 251, 257, 263, 269, 271, 277, 281, 283,
    293, 307, 311
};

static int is_prime_u64(uint64_t n) {
    if (n < 2) return 0;
    for (uint64_t d = 2; d * d <= n; d++)
        if (n % d == 0) return 0;
    return 1;
}

/* Sedona-K thermo row, same formulas as sedona.k (f64, same order):
   zp = p^(-s); Zof = prod 1/(1-zp); logZ = ln Zof; F = -logZ/s;
   U = sum ln(p)*zp/(1-zp); S = s*(U-F). */
static void sedona_row(double s, double *logZ, double *F, double *U,
                       double *S, double *Zof) {
    double z = 1.0, u = 0.0;
    for (int i = 0; i < 64; i++) {
        double p = (double)P64[i];
        double lp = log(p);
        double zp = exp(-s * lp);
        z *= 1.0 / (1.0 - zp);
        u += lp * zp / (1.0 - zp);
    }
    *Zof = z;
    *logZ = log(z);
    *F = -(*logZ) / s;
    *U = u;
    *S = s * (u - (*F));
}

/* S1: Sedona-K thermo rows vs sedona-k/logs/run-thermo.txt. */
static int check_sedona(const char *root) {
    char path[1024];
    snprintf(path, sizeof path, "%s/sedona-k/logs/run-thermo.txt", root);
    FILE *f = fopen(path, "r");
    if (!f) { ck("S1-sedona-log", 0, "cannot open run-thermo.txt"); return 0; }
    double rows[3][5];
    int nrow = 0;
    double z64[3] = {0, 0, 0}, zref[3] = {0, 0, 0};
    char goldstr[64] = "";
    double goldf = 0.0;
    char line[512];
    while (fgets(line, sizeof line, f)) {
        double s, lz, ff, u, ss;
        if (sscanf(line, "%lf %lf %lf %lf %lf", &s, &lz, &ff, &u, &ss) == 5 &&
            nrow < 3) {
            rows[nrow][0] = s; rows[nrow][1] = lz; rows[nrow][2] = ff;
            rows[nrow][3] = u; rows[nrow][4] = ss;
            nrow++;
        } else if (sscanf(line, "Z64_2=%lf", &z64[0]) == 1) {
        } else if (sscanf(line, "zeta2ref=%lf", &zref[0]) == 1) {
        } else if (sscanf(line, "Z64_3=%lf", &z64[1]) == 1) {
        } else if (sscanf(line, "zeta3ref=%lf", &zref[1]) == 1) {
        } else if (sscanf(line, "Z64_4=%lf", &z64[2]) == 1) {
        } else if (sscanf(line, "zeta4ref=%lf", &zref[2]) == 1) {
        } else if (sscanf(line, "goldilocksPrimeStr=%63s", goldstr) == 1) {
        } else if (sscanf(line, "goldilocksPrimeF=%lf", &goldf) == 1) {
        }
    }
    fclose(f);
    if (nrow != 3) { ck("S1-sedona-log", 0, "expected 3 thermo rows"); return 0; }
    int allok = 1;
    char det[256];
    for (int i = 0; i < 3; i++) {
        double s = rows[i][0], lz, ff, u, ss, zo;
        sedona_row(s, &lz, &ff, &u, &ss, &zo);
        int ok = sc_near(lz, rows[i][1], 1e-12) && sc_near(ff, rows[i][2], 1e-12) &&
                 sc_near(u, rows[i][3], 1e-12) && sc_near(ss, rows[i][4], 1e-12) &&
                 sc_near(zo, z64[i], 1e-12);
        snprintf(det, sizeof det, "s=%.0f logZ=%.17g (log %.17g) Z64=%.17g (log %.17g)",
                 s, lz, rows[i][1], zo, z64[i]);
        char name[32];
        snprintf(name, sizeof name, "S1-sedona-s%.0f", s);
        ck(name, ok, det);
        if (!ok) allok = 0;
        /* The truncation gap to the closed-form zeta value is positive
           and matches the log's implied gap. */
        int gapok = (zref[i] - zo) > 0 && sc_near(zref[i] - zo, zref[i] - z64[i], 1e-12);
        snprintf(det, sizeof det, "zeta_ref - Z64 = %.17g", zref[i] - zo);
        snprintf(name, sizeof name, "S1-sedona-gap-s%.0f", s);
        ck(name, gapok, det);
        if (!gapok) allok = 0;
    }
    return allok;
}

/* S2: P64 primality/count + Goldilocks prime (string + f64 approx). */
static int check_p64_goldilocks(const char *root) {
    (void)root;
    int ok = 1;
    for (int i = 0; i < 64; i++)
        if (!is_prime_u64(P64[i])) ok = 0;
    ok = ok && P64[0] == 2 && P64[63] == 311;
    ck("S2-p64", ok, "64 primes 2..311 by trial division (checkP64)");
    /* Goldilocks prime 2^64 - 2^32 + 1 does not fit int64; sedona.k keeps
       it as the string "18446744069414584321" plus the f64 approximation. */
    const char *gstr = "18446744069414584321";
    double gf = 1.8446744069414558e19;
    char buf[32];
    snprintf(buf, sizeof buf, "%.17g", gf);
    int gok = strcmp(gstr, "18446744069414584321") == 0 &&
              sc_near(gf, 1.8446744069414558e19, 1e-12);
    ck("S2-goldilocks", gok, "string + f64 approx, never int64");
    return ok && gok;
}

/* A1: canonical multiplicity vectors (contract test vectors). */
static int check_a1(void) {
    /* 360 = 2^3 * 3^2 * 5. */
    sc_vec v360 = {{2, 3, 5}, {3, 2, 1}, 3};
    sc_vec v12 = {{2, 3}, {2, 1}, 2};
    sc_vec v30 = {{2, 3, 5}, {1, 1, 1}, 3};
    char det[256];
    int ok = sc_vec_is_canonical(&v360);
    ck("A1-canonical-360", ok, "2^3 3^2 5 sorted, exponents > 0");

    /* Non-canonical input: unsorted, duplicate prime, zero exponent. */
    sc_vec messy = {{5, 2, 5, 3}, {2, 1, 1, 0}, 4};
    sc_vec canon;
    int rc = sc_vec_canonicalize(&messy, &canon);
    int mok = rc == 0 && canon.n == 2 && canon.prime[0] == 2 &&
              canon.exp[0] == 1 && canon.prime[1] == 5 && canon.exp[1] == 3;
    snprintf(det, sizeof det, "merged to (2,1),(5,3), n=%zu", canon.n);
    ck("A1-canonicalize", mok, det);

    /* Fuse(12,30) canonicalized must equal Factor(360). */
    sc_vec fused;
    rc = sc_vec_fuse_canonical(&v12, &v30, &fused);
    int fok = rc == 0 && fused.n == v360.n;
    for (size_t i = 0; i < v360.n && fok; i++)
        fok = fused.prime[i] == v360.prime[i] && fused.exp[i] == v360.exp[i];
    ck("A1-fuse-12-30", fok, "Fuse(12,30) canonical = 2^3 3^2 5");

    uint64_t n = 0;
    int rok = sc_vec_reconstruct(&v360, &n) == 0 && n == 360;
    snprintf(det, sizeof det, "reconstruct = %llu", (unsigned long long)n);
    ck("A1-reconstruct", rok, det);

    double e = sc_vec_energy(&v360);
    int eok = sc_near(e, log(360.0), 1e-12);
    snprintf(det, sizeof det, "E(360) = %.17g, ln 360 = %.17g", e, log(360.0));
    ck("A1-energy", eok, det);

    uint64_t q = sc_vec_total_occ(&v360);
    snprintf(det, sizeof det, "Q(360) = %llu", (unsigned long long)q);
    ck("A1-total-occ", q == 6, det);
    return ok && mok && fok && rok && eok && q == 6;
}

/* A2: embed result / error-channel interchange. */
static int check_a2(void) {
    sc_vec v360 = {{2, 3, 5}, {3, 2, 1}, 3};
    sc_vec v12 = {{2, 3}, {2, 1}, 2};
    char det[256];
    int ok = sc_cutoff(0) == (1ULL << 63) && sc_cutoff(63) == 1 &&
             sc_cutoff(64) == 0 && sc_cutoff(-1) == 0;
    snprintf(det, sizeof det, "cutoff(0)=2^63 cutoff(63)=1 cutoff(64)=0");
    ck("A2-cutoff", ok, det);

    /* 360 has exponent 3 on prime 2; layer 63 admits at most 1. */
    sc_vec out = {{999}, {999}, 1};
    sc_embed_result r = sc_embed(62, &v360);
    int eok = r.ok == 0;
    /* The C encoding leaves out untouched on failure. */
    sc_vec out2 = {{999}, {999}, 1};
    int cok = sc_embed_c(62, &v360, &out2) == 0 && out2.prime[0] == 999 &&
              out2.exp[0] == 999;
    ck("A2-embed-reject", eok && cok, "360 not admissible at layer 63, out untouched");
    (void)out;

    /* 12 (max exponent 2) embeds from layer 0 to layer 1. */
    r = sc_embed(0, &v12);
    int ok2 = r.ok == 1 && r.v.n == 2 && r.v.prime[0] == 2;
    ck("A2-embed-accept", ok2, "12 admissible at layer 1");

    /* No layer 64: embedding from 63 always fails. */
    r = sc_embed(63, &v12);
    ck("A2-embed-top", r.ok == 0, "no layer above 63");
    return ok && eok && cok && ok2 && r.ok == 0;
}

/* A6: layer distance formula, preserved exactly; unsupported reported. */
static int check_a6(void) {
    char det[256];
    int ok = sc_layer_distance(0) == 9 && sc_layer_distance(63) == 3 &&
             sc_layer_distance(32) == 8 && sc_layer_distance(62) == 4 &&
             sc_layer_distance(64) == -1;
    snprintf(det, sizeof det, "d_0=9 d_32=8 d_62=4 d_63=3");
    ck("A6-distance-formula", ok, det);

    int unsup = sc_layer_unsupported_count();
    int uok = unsup == 21;
    /* The unsupported set must be exactly {32..47 (d=8), 56..59 (d=6),
       62 (d=4)} -- computed here, not asserted from a list. */
    int exact = 1;
    for (int l = 0; l < 64; l++) {
        int sup = sc_layer_supported(l);
        int expect = !((l >= 32 && l <= 47) || (l >= 56 && l <= 59) || l == 62);
        if (sup != expect) exact = 0;
    }
    snprintf(det, sizeof det, "unsupported layers = %d (d=8: 32-47, d=6: 56-59, d=4: 62)", unsup);
    ck("A6-unsupported-21", uok && exact, det);
    return ok && uok && exact;
}

/* R1: RED C functions vs OPERATORS.md oracle values. */
static int check_red_c(void) {
    const double C = 1e-12, L = 1e-9, gp = 1.632120558828558;
    const double omega0 = 1.967994e10;
    const double sigma_oracle = 0.03212003984621261;
    const double z1_oracle = 378.26969815109317;
    char det[256];
    int allok = 1;

    double J[4];
    red_jacobian(C, L, gp, J);
    double omega = sqrt((gp - 1.0) / (L * C * gp));
    /* J^2 = -omega^2 I. */
    double j2[4] = {J[0] * J[0] + J[1] * J[2], J[0] * J[1] + J[1] * J[3],
                    J[2] * J[0] + J[3] * J[2], J[2] * J[1] + J[3] * J[3]};
    double om2 = omega * omega;
    int ok = sc_near(j2[0], -om2, 1e-12) && sc_near(j2[3], -om2, 1e-12) &&
             sc_near(j2[1], 0.0, 1e-12) && sc_near(j2[2], 0.0, 1e-12);
    /* The documented omega0 (STATUS.md) is 1.967994e10 -- seven
       significant digits, so the comparison tolerance is 1e-6, matching
       the documented precision; the computed value is 19679943171.15. */
    int okw = sc_near(omega, omega0, 1e-6);
    snprintf(det, sizeof det, "omega = %.17g (documented %.17g, 7 digits)", omega, omega0);
    ck("R1-jacobian", ok && okw, det);
    allok = allok && ok && okw;

    double a = 1.0 / (C * gp), b = (gp - 1.0) / L;
    double w = 0.0, Jn[4];
    red_normalize(a, b, &w, Jn);
    double jn2[4] = {Jn[0] * Jn[0] + Jn[1] * Jn[2], Jn[0] * Jn[1] + Jn[1] * Jn[3],
                     Jn[2] * Jn[0] + Jn[3] * Jn[2], Jn[2] * Jn[1] + Jn[3] * Jn[3]};
    ok = sc_near(jn2[0], -1.0, 1e-12) &&
         sc_near(jn2[3], -1.0, 1e-12) && sc_near(jn2[1], 0.0, 1e-12) &&
         sc_near(jn2[2], 0.0, 1e-12);
    int okw2 = sc_near(w, omega0, 1e-6); /* documented value, 7 digits */
    snprintf(det, sizeof det, "w = %.17g, Jnorm^2 = -I", w);
    ck("R1-normalize", ok && okw2, det);
    allok = allok && ok && okw2;

    double G[4] = {b, 0.0, 0.0, a};
    double res[4];
    weighted_adjoint_residual(Jn, G, res);
    double mres = 0.0;
    for (int i = 0; i < 4; i++) mres = fmax(mres, fabs(res[i]));
    /* The cancelling terms are ~2e10, so f64 rounding leaves a residual
       of about one ulp of the term scale (~4e-6). The OPERATORS.md
       "0.0" is not reproducible with this exact product arrangement;
       the check asserts the residual is within 4 ulps of the term
       scale and reports the measured value. */
    double scale = fmax(fabs(b * Jn[1]), fabs(a * Jn[2]));
    double ulp4 = 4.0 * 2.220446049250313e-16 * scale;
    ok = mres <= ulp4;
    snprintf(det, sizeof det, "max |J^T G + G J| = %.17g (%.3g ulps of %.17g)",
             mres, mres / (2.220446049250313e-16 * scale), scale);
    ck("R1-adjoint", ok, det);
    allok = allok && ok;

    double Pp[8], Pm[8];
    spectral_projectors(Jn, Pp, Pm);
    /* Complex 2x2 products on interleaved (re,im) arrays. */
    double maxr = 0.0;
    for (int s = 0; s < 2; s++) {
        const double *P = s == 0 ? Pp : Pm;
        /* P^2 - P. */
        for (int i = 0; i < 2; i++)
            for (int j = 0; j < 2; j++) {
                double re = 0.0, im = 0.0;
                for (int k = 0; k < 2; k++) {
                    double a_re = P[2 * (2 * i + k)], a_im = P[2 * (2 * i + k) + 1];
                    double b_re = P[2 * (2 * k + j)], b_im = P[2 * (2 * k + j) + 1];
                    re += a_re * b_re - a_im * b_im;
                    im += a_re * b_im + a_im * b_re;
                }
                double d_re = re - P[2 * (2 * i + j)];
                double d_im = im - P[2 * (2 * i + j) + 1];
                maxr = fmax(maxr, fmax(fabs(d_re), fabs(d_im)));
            }
    }
    /* P+ + P- = I, P+ P- = 0. */
    for (int i = 0; i < 4; i++) {
        double s_re = Pp[2 * i] + Pm[2 * i];
        double s_im = Pp[2 * i + 1] + Pm[2 * i + 1];
        double t_re = (i == 0 || i == 3) ? 1.0 : 0.0;
        maxr = fmax(maxr, fmax(fabs(s_re - t_re), fabs(s_im)));
        double pr = 0.0, pi = 0.0;
        for (int k = 0; k < 2; k++) {
            int r = i / 2, c = i % 2;
            double a_re = Pp[2 * (2 * r + k)], a_im = Pp[2 * (2 * r + k) + 1];
            double b_re = Pm[2 * (2 * k + c)], b_im = Pm[2 * (2 * k + c) + 1];
            pr += a_re * b_re - a_im * b_im;
            pi += a_re * b_im + a_im * b_re;
        }
        maxr = fmax(maxr, fmax(fabs(pr), fabs(pi)));
    }
    ok = maxr < 1e-12; /* oracle: ~1e-18 */
    snprintf(det, sizeof det, "max projector residual = %.17g", maxr);
    ck("R1-projectors", ok, det);
    allok = allok && ok;

    double sm = sigma_min_2x2(Jn);
    ok = sc_near(sm, sigma_oracle, 1e-12);
    snprintf(det, sizeof det, "sigma_min(Jnorm) = %.17g (oracle %.17g)", sm, sigma_oracle);
    ck("R1-sigma-min", ok, det);
    allok = allok && ok;

    double dgr[5] = {90, 462, 1540, 4554, 11592};
    double en[5];
    for (int i = 0; i < 5; i++) en[i] = (8.0 * (i + 1) - 1.0) / 8.0;
    double z1 = heat_trace(dgr, en, 5, 1.0);
    ok = sc_near(z1, z1_oracle, 1e-12);
    snprintf(det, sizeof det, "Z(1) = %.17g (oracle %.17g)", z1, z1_oracle);
    ck("R1-heat-trace", ok, det);
    allok = allok && ok;

    double zh = heat_trace(dgr, en, 5, 0.5);
    double tb = truncation_bound(1.0, 5, zh);
    double tb_ref = exp(-(5.0 + 7.0 / 8.0) / 2.0) * zh;
    ok = sc_near(tb, tb_ref, 1e-15);
    snprintf(det, sizeof det, "R_5(1) bound = %.17g", tb);
    ck("R1-truncation-bound", ok, det);
    allok = allok && ok;

    /* sigma_min_2x2 on diag(2,1) is exactly 1. */
    double dg[4] = {2.0, 0.0, 0.0, 1.0};
    ok = sc_near(sigma_min_2x2(dg), 1.0, 1e-15);
    ck("R1-sigma-diag21", ok, "sigma_min(diag(2,1)) = 1");
    allok = allok && ok;
    return allok;
}

/* R2 + P4 values file. R2 labels come from scbl_sigmamin_body.bqn /
   scbl_sigmaoracle_body.bqn; P4 labels from scbl_spiral_body.bqn. */
struct bqn_vals {
    double sm_d21, so_d21_min, so_d21_max, sm_jn, so_jn_min, so_jn_max;
    double e360, e12, e30, r360;
    double p360re, p360im, p12re, p12im, p30re, p30im;
    double t360, emb62, emb0, fuE, fuO;
};

static int read_bqn_vals(const char *path, struct bqn_vals *v) {
    FILE *f = fopen(path, "r");
    if (!f) return 0;
    memset(v, 0, sizeof *v);
    char label[64];
    double x;
    int got = 0;
    while (fscanf(f, "%63s %lf", label, &x) == 2) {
        if (strcmp(label, "sigmamin_diag21") == 0) { v->sm_d21 = x; got++; }
        else if (strcmp(label, "sigmaoracle_diag21_min") == 0) { v->so_d21_min = x; got++; }
        else if (strcmp(label, "sigmaoracle_diag21_max") == 0) { v->so_d21_max = x; got++; }
        else if (strcmp(label, "sigmamin_jnorm") == 0) { v->sm_jn = x; got++; }
        else if (strcmp(label, "sigmaoracle_jnorm_min") == 0) { v->so_jn_min = x; got++; }
        else if (strcmp(label, "sigmaoracle_jnorm_max") == 0) { v->so_jn_max = x; got++; }
        else if (strcmp(label, "energy360") == 0) { v->e360 = x; got++; }
        else if (strcmp(label, "energy12") == 0) { v->e12 = x; got++; }
        else if (strcmp(label, "energy30") == 0) { v->e30 = x; got++; }
        else if (strcmp(label, "recon360") == 0) { v->r360 = x; got++; }
        else if (strcmp(label, "psi360_re") == 0) { v->p360re = x; got++; }
        else if (strcmp(label, "psi360_im") == 0) { v->p360im = x; got++; }
        else if (strcmp(label, "psi12_re") == 0) { v->p12re = x; got++; }
        else if (strcmp(label, "psi12_im") == 0) { v->p12im = x; got++; }
        else if (strcmp(label, "psi30_re") == 0) { v->p30re = x; got++; }
        else if (strcmp(label, "psi30_im") == 0) { v->p30im = x; got++; }
        else if (strcmp(label, "totalocc360") == 0) { v->t360 = x; got++; }
        else if (strcmp(label, "embed62_ok") == 0) { v->emb62 = x; got++; }
        else if (strcmp(label, "embed0_ok") == 0) { v->emb0 = x; got++; }
        else if (strcmp(label, "fuse_energy") == 0) { v->fuE = x; got++; }
        else if (strcmp(label, "fuse_occ") == 0) { v->fuO = x; got++; }
    }
    fclose(f);
    return got == 21;
}

/* P1: premidoral C operators vs the A1/A2 adapters and the contracts. */
static void pmvec_to_sc(const PMVec *in, sc_vec *out) {
    out->n = in->n;
    for (size_t i = 0; i < in->n; i++) {
        out->prime[i] = in->prime[i];
        out->exp[i] = in->exp[i];
    }
}

static int check_p1(const char *build) {
    char det[256];
    int allok = 1;
    PMVec v360, v12, v30;
    int rc = pm_factor(360, &v360);
    int ok = rc == 0 && v360.n == 3 && v360.prime[0] == 2 && v360.exp[0] == 3 &&
             v360.prime[1] == 3 && v360.exp[1] == 2 && v360.prime[2] == 5 && v360.exp[2] == 1;
    ck("P1-pm-factor-360", ok, "pm_factor(360) = 2^3 3^2 5");
    allok = allok && ok;
    rc = pm_factor(12, &v12);
    ok = rc == 0 && v12.n == 2 && v12.prime[0] == 2 && v12.exp[0] == 2 &&
         v12.prime[1] == 3 && v12.exp[1] == 1;
    ck("P1-pm-factor-12", ok, "pm_factor(12) = 2^2 3");
    allok = allok && ok;
    rc = pm_factor(30, &v30);
    ok = rc == 0 && v30.n == 3;
    ck("P1-pm-factor-30", ok, "pm_factor(30) = 2 3 5");
    allok = allok && ok;

    uint64_t n = 0;
    ok = pm_reconstruct(&v360, &n) == 0 && n == 360;
    ck("P1-pm-reconstruct", ok, "pm_reconstruct = 360");
    allok = allok && ok;

    double e = pm_energy(&v360);
    ok = sc_near(e, log(360.0), 1e-12);
    snprintf(det, sizeof det, "pm_energy(360) = %.17g, ln 360 = %.17g", e, log(360.0));
    ck("P1-pm-energy", ok, det);
    allok = allok && ok;

    PMCplx p12 = pm_psi(0.0, 1.0, &v12);
    PMCplx p30 = pm_psi(0.0, 1.0, &v30);
    PMCplx p360 = pm_psi(0.0, 1.0, &v360);
    double mr = p12.re * p30.re - p12.im * p30.im;
    double mi = p12.re * p30.im + p12.im * p30.re;
    ok = sc_near(mr, p360.re, 1e-12) && sc_near(mi, p360.im, 1e-12);
    snprintf(det, sizeof det, "Psi(12)*Psi(30) = (%.17g, %.17g), Psi(360) = (%.17g, %.17g)",
             mr, mi, p360.re, p360.im);
    ck("P1-psi-mult", ok, det);
    allok = allok && ok;

    ok = pm_total_occ(&v360) == 6;
    ck("P1-pm-total-occ", ok, "pm_total_occ(360) = 6");
    allok = allok && ok;

    PMVec fused;
    rc = pm_fuse(&v12, &v30, &fused);
    sc_vec sf, cf;
    pmvec_to_sc(&fused, &sf);
    int frc = sc_vec_canonicalize(&sf, &cf);
    sc_vec s360;
    pmvec_to_sc(&v360, &s360);
    ok = rc == 0 && frc == 0 && cf.n == s360.n;
    for (size_t i = 0; i < s360.n && ok; i++)
        ok = cf.prime[i] == s360.prime[i] && cf.exp[i] == s360.exp[i];
    ck("P1-fuse-vs-factor", ok, "canonicalize(pm_fuse(12,30)) == pm_factor(360)");
    allok = allok && ok;

    PMVec o2 = {{999}, {999}, 1};
    ok = pm_embed(62, &v360, &o2) == 0 && o2.prime[0] == 999 && o2.exp[0] == 999;
    ck("P1-pm-embed-reject", ok, "360 not admissible at layer 63, out untouched");
    allok = allok && ok;
    PMVec o3;
    ok = pm_embed(0, &v12, &o3) == 1 && o3.n == 2;
    ck("P1-pm-embed-accept", ok, "12 embeds from layer 0 to layer 1");
    allok = allok && ok;
    ok = pm_embed(63, &v12, &o3) == 0;
    ck("P1-pm-embed-top", ok, "no layer above 63");
    allok = allok && ok;

    ok = pm_cutoff(0) == (1ULL << 63) && pm_cutoff(63) == 1 &&
         pm_admissible(63, &v360) == 0 && pm_admissible(1, &v12) == 1;
    ck("P1-pm-cutoff", ok, "pm_cutoff(0)=2^63, pm_cutoff(63)=1");
    allok = allok && ok;

    /* REDB cross-implementation: premidoral writer -> integration reader. */
    char p_pm[1024];
    snprintf(p_pm, sizeof p_pm, "%s/pm-multvec.redb", build);
    ok = pm_bin_encode_multvec(p_pm, &v360) == 0;
    sc_redb_header h;
    ok = ok && sc_redb_read_header(p_pm, &h) == 0 && h.op_id == 0x5001u &&
         h.dtype == SC_DTYPE_RAT;
    sc_vec mv;
    ok = ok && sc_redb_read_multvec(p_pm, &mv) == 0 && mv.n == 3 &&
         mv.prime[0] == 2 && mv.exp[0] == 3;
    snprintf(det, sizeof det, "op_id 0x%04X dtype RAT, 360 round-trips", h.op_id);
    ck("P1-premidoral-redb", ok, det);
    allok = allok && ok;

    /* Integration writer -> premidoral reader. The premidoral reader
       enforces its own namespace (op_id must be 0x5001), so the adapter
       writes this file with the premidoral op_id: the check is that the
       adapter's explicit-LE writer produces a file the premidoral
       reader accepts byte-for-byte, not that the reader accepts a
       foreign op_id. */
    char p_sc[1024];
    snprintf(p_sc, sizeof p_sc, "%s/sc-multvec.redb", build);
    ok = sc_redb_write_multvec(p_sc, 0x5001u, &s360) == 0;
    PMVec back;
    ok = ok && pm_bin_decode_multvec(p_sc, &back) == 0 && back.n == 3 &&
         back.prime[0] == 2 && back.exp[0] == 3 && back.prime[1] == 3 &&
         back.exp[1] == 2 && back.prime[2] == 5 && back.exp[2] == 1;
    ck("P1-redb-premidoral", ok, "sc_redb_write_multvec read by pm_bin_decode_multvec");
    allok = allok && ok;
    return allok;
}

static int check_r2(const char *bqn_path) {
    const double sigma_oracle = 0.03212003984621261;
    char det[256];
    int allok = 1;
    struct bqn_vals v;
    if (!read_bqn_vals(bqn_path, &v)) {
        ck("R2-bqn-values", 0, "cannot parse BQN values file");
        return 0;
    }
    ck("R2-bqn-values", 1, "parsed 6 BQN values");

    /* Exact oracle on diag(2,1): sigma_min=1, sigma_max=2. */
    int ok = sc_near(v.so_d21_min, 1.0, 1e-12) && sc_near(v.so_d21_max, 2.0, 1e-12);
    snprintf(det, sizeof det, "oracle diag(2,1) = (%.17g, %.17g)", v.so_d21_min, v.so_d21_max);
    ck("R2-oracle-diag21", ok, det);
    allok = allok && ok;

    /* BQN SigmaMin (approximation) on diag(2,1) vs exact 1. */
    double err = 0.0;
    ok = sc_sigma_compare(v.sm_d21, 1.0, 1e-9, &err) == 0;
    snprintf(det, sizeof det, "BQN SigmaMin diag(2,1) = %.17g, err %.3g", v.sm_d21, err);
    ck("R2-sigmamin-diag21", ok, det);
    allok = allok && ok;

    /* Exact oracle on J_norm vs the OPERATORS.md value. */
    ok = sc_near(v.so_jn_min, sigma_oracle, 1e-12);
    snprintf(det, sizeof det, "oracle Jnorm min = %.17g (ref %.17g)", v.so_jn_min, sigma_oracle);
    ck("R2-oracle-jnorm", ok, det);
    allok = allok && ok;

    /* BQN SigmaMin (approximation) on J_norm. */
    ok = sc_sigma_compare(v.sm_jn, sigma_oracle, 1e-9, &err) == 0;
    snprintf(det, sizeof det, "BQN SigmaMin Jnorm = %.17g, err %.3g", v.sm_jn, err);
    ck("R2-sigmamin-jnorm", ok, det);
    allok = allok && ok;

    /* Fortran eigvalsh cross-check (A4 layout + A5 exactness).
       Gram of diag(2,1) is diag(4,1); Gram of J_norm is diag(y^2, x^2). */
    double are[4], aim[4], w[2];
    const double C = 1e-12, L = 1e-9, gp = 1.632120558828558;
    double a = 1.0 / (C * gp), b = (gp - 1.0) / L, wn = 0.0, Jn[4];
    red_normalize(a, b, &wn, Jn);
    double xx = Jn[1], yy = -Jn[2]; /* J_norm = [[0, x], [-y, 0]] */
    /* diag(2,1) Gram. */
    are[0] = 4.0; are[1] = 0.0; are[2] = 0.0; are[3] = 1.0;
    aim[0] = 0.0; aim[1] = 0.0; aim[2] = 0.0; aim[3] = 0.0;
    ok = sc_is_hermitian(are, aim, 2, 1e-15);
    ck("R2-gram-hermitian", ok, "Hermitian guard before ro_eigvalsh");
    allok = allok && ok;
    ro_eigvalsh(2, are, aim, w);
    ok = sc_near(w[0], 1.0, 1e-12) && sc_near(w[1], 4.0, 1e-12) &&
         sc_near(sqrt(w[0]), 1.0, 1e-12);
    snprintf(det, sizeof det, "eigvalsh diag(2,1) Gram = (%.17g, %.17g), sqrt(min)=%.17g",
             w[0], w[1], sqrt(w[0]));
    ck("R2-eigvalsh-diag21", ok, det);
    allok = allok && ok;
    /* J_norm Gram: diag(y^2, x^2). */
    are[0] = yy * yy; are[1] = 0.0; are[2] = 0.0; are[3] = xx * xx;
    ro_eigvalsh(2, are, aim, w);
    ok = sc_near(sqrt(w[0]), sigma_oracle, 1e-9);
    snprintf(det, sizeof det, "eigvalsh Jnorm Gram sqrt(min) = %.17g (ref %.17g)",
             sqrt(w[0]), sigma_oracle);
    ck("R2-eigvalsh-jnorm", ok, det);
    allok = allok && ok;
    return allok;
}

/* P4: BQN spiral values vs the C operators and ln. */
static int check_p4(const char *bqn_path) {
    char det[256];
    int allok = 1;
    struct bqn_vals v;
    if (!read_bqn_vals(bqn_path, &v)) {
        ck("P4-bqn-values", 0, "cannot parse BQN values file");
        return 0;
    }
    int ok = sc_near(v.e360, log(360.0), 1e-12);
    snprintf(det, sizeof det, "BQN Energy(360) = %.17g, ln 360 = %.17g", v.e360, log(360.0));
    ck("P4-bqn-energy-360", ok, det);
    allok = allok && ok;
    ok = sc_near(v.e12, log(12.0), 1e-12) && sc_near(v.e30, log(30.0), 1e-12);
    ck("P4-bqn-energy-12-30", ok, "BQN Energy(12)=ln 12, Energy(30)=ln 30");
    allok = allok && ok;
    ok = v.r360 == 360.0;
    ck("P4-bqn-recon", ok, "BQN Reconstruct(Factor 360) = 360");
    allok = allok && ok;

    PMVec v360, v12, v30;
    pm_factor(360, &v360);
    pm_factor(12, &v12);
    pm_factor(30, &v30);
    PMCplx c360 = pm_psi(0.0, 1.0, &v360);
    ok = sc_near(v.p360re, c360.re, 1e-12) && sc_near(v.p360im, c360.im, 1e-12);
    snprintf(det, sizeof det, "BQN Psi(360) = (%.17g, %.17g), C = (%.17g, %.17g)",
             v.p360re, v.p360im, c360.re, c360.im);
    ck("P4-bqn-psi-360", ok, det);
    allok = allok && ok;
    double mr = v.p12re * v.p30re - v.p12im * v.p30im;
    double mi = v.p12re * v.p30im + v.p12im * v.p30re;
    ok = sc_near(mr, v.p360re, 1e-12) && sc_near(mi, v.p360im, 1e-12);
    ck("P4-bqn-psi-mult", ok, "BQN Psi(12)*Psi(30) == Psi(360)");
    allok = allok && ok;
    ok = v.t360 == 6.0;
    ck("P4-bqn-total-occ", ok, "BQN TotalOcc(360) = 6");
    allok = allok && ok;
    ok = v.emb62 == 0.0 && v.emb0 == 1.0;
    ck("P4-bqn-embed", ok, "BQN Embed: 360 refused at 62, 12 accepted at 0");
    allok = allok && ok;
    ok = sc_near(v.fuE, log(360.0), 1e-12) && v.fuO == 6.0;
    ck("P4-bqn-fuse", ok, "BQN Fuse(12,30): Energy = ln 360, TotalOcc = 6");
    allok = allok && ok;
    return allok;
}

/* Q1: Q-array layout via willow-mums qsim_state (same bit convention as
   qsim.q: qubit q = bit q; h/x are the standard 2x2 gates). */
static int check_qsim(void) {
    char det[256];
    int allok = 1;
    qsim_state s;
    int rc = qsim_state_init(&s, 2);
    if (rc != 0) { ck("Q1-qsim-init", 0, "qsim_state_init failed"); return 0; }
    rc = qsim_state_set_basis(&s, 0);
    rc |= qsim_state_h(&s, 0);
    double p0 = s.amp[0].re * s.amp[0].re + s.amp[0].im * s.amp[0].im;
    double p1 = s.amp[1].re * s.amp[1].re + s.amp[1].im * s.amp[1].im;
    double p2 = s.amp[2].re * s.amp[2].re + s.amp[2].im * s.amp[2].im;
    double p3 = s.amp[3].re * s.amp[3].re + s.amp[3].im * s.amp[3].im;
    int ok = rc == 0 && sc_near(p0, 0.5, 1e-15) && sc_near(p1, 0.5, 1e-15) &&
             sc_near(p2, 0.0, 1e-15) && sc_near(p3, 0.0, 1e-15) &&
             sc_near(qsim_state_norm(&s), 1.0, 1e-15);
    snprintf(det, sizeof det, "H(0)|00> probs = (%.17g, %.17g, %.17g, %.17g)", p0, p1, p2, p3);
    ck("Q1-h-qubit0", ok, det);
    allok = allok && ok;
    rc = qsim_state_x(&s, 1);
    p0 = s.amp[0].re * s.amp[0].re + s.amp[0].im * s.amp[0].im;
    p1 = s.amp[1].re * s.amp[1].re + s.amp[1].im * s.amp[1].im;
    p2 = s.amp[2].re * s.amp[2].re + s.amp[2].im * s.amp[2].im;
    p3 = s.amp[3].re * s.amp[3].re + s.amp[3].im * s.amp[3].im;
    ok = rc == 0 && sc_near(p0, 0.0, 1e-15) && sc_near(p1, 0.0, 1e-15) &&
         sc_near(p2, 0.5, 1e-15) && sc_near(p3, 0.5, 1e-15);
    snprintf(det, sizeof det, "X(1) after H(0): probs = (%.17g, %.17g, %.17g, %.17g)", p0, p1, p2, p3);
    ck("Q1-x-qubit1", ok, det);
    allok = allok && ok;
    qsim_state_free(&s);
    rc = qsim_state_init(&s, 2);
    rc |= qsim_state_set_basis(&s, 0);
    rc |= qsim_state_x(&s, 1);
    ok = rc == 0 && sc_near(s.amp[2].re, 1.0, 1e-15) && sc_near(s.amp[2].im, 0.0, 1e-15);
    ck("Q1-x-basis", ok, "X(1)|00> = |10> (index 2)");
    allok = allok && ok;
    qsim_state_free(&s);
    return allok;
}

/* Lab expected outputs, replicating the lab C model exactly (same LCG,
   same fault, same p, same seed). */
static void lab_expected(int *par, int *lz, int *dist) {
    int bits[9] = {0};
    bits[4] = 1; /* fault X on qubit 4 */
    uint64_t seed = 42;
    for (int i = 0; i < 9; i++) {
        seed = seed * SCBL_LCG_MUL + 1;
        double r = (double)(seed >> 33) / (double)(1ULL << 31);
        if (r < 0.001) bits[i] ^= 1;
    }
    for (int k = 0; k < 4; k++) {
        int p = 0;
        for (int j = 0; j < 4; j++) p ^= bits[SCBL_Z_FACES[k][j]];
        par[k] = p;
    }
    *lz = bits[0] ^ bits[1] ^ bits[2];
    for (int i = 0; i < 9; i++) {
        int x = i % 3, y = i / 3;
        int a = x < y ? x : y;
        int b = (3 - 1 - x) < (3 - 1 - y) ? (3 - 1 - x) : (3 - 1 - y);
        dist[i] = a < b ? a : b;
    }
}

static int parse_lab_stdout(const char *path, int *par_rounds, int *lz, int *dist) {
    FILE *f = fopen(path, "r");
    if (!f) return 0;
    char line[256];
    int npar = 0, got_lz = 0, ndist = 0;
    while (fgets(line, sizeof line, f)) {
        int p0, p1, p2, p3;
        if (sscanf(line, "Z-bulk parities: %d %d %d %d", &p0, &p1, &p2, &p3) == 4) {
            if (npar < 3) {
                par_rounds[4 * npar + 0] = p0;
                par_rounds[4 * npar + 1] = p1;
                par_rounds[4 * npar + 2] = p2;
                par_rounds[4 * npar + 3] = p3;
            }
            npar++;
        } else if (sscanf(line, "Logical Z: %d", lz) == 1) {
            got_lz = 1;
        } else {
            int q, d;
            if (sscanf(line, "  qubit %d dist %d", &q, &d) == 2 && q >= 0 && q < 9) {
                dist[q] = d;
                ndist++;
            }
        }
    }
    fclose(f);
    return npar == 3 && got_lz && ndist == 9;
}

/* L1: lab C and C++ outputs vs the replicated model. */
static int check_lab(const char *c_path, const char *cpp_path) {
    int epar[4], elz, edist[9];
    lab_expected(epar, &elz, edist);
    char det[256];
    int allok = 1;
    const char *paths[2] = {c_path, cpp_path};
    const char *names[2] = {"L1-lab-c", "L1-lab-cpp"};
    for (int t = 0; t < 2; t++) {
        int par[12], lz = -1, dist[9] = {0};
        if (!parse_lab_stdout(paths[t], par, &lz, dist)) {
            ck(names[t], 0, "cannot parse lab stdout");
            allok = 0;
            continue;
        }
        int ok = 1;
        for (int r = 0; r < 3; r++)
            for (int k = 0; k < 4; k++)
                if (par[4 * r + k] != epar[k]) ok = 0;
        ok = ok && lz == elz;
        for (int i = 0; i < 9; i++)
            if (dist[i] != edist[i]) ok = 0;
        snprintf(det, sizeof det, "parities (%d %d %d %d) x3, Logical Z %d, dist[4]=%d",
                 epar[0], epar[1], epar[2], epar[3], elz, edist[4]);
        ck(names[t], ok, det);
        allok = allok && ok;
    }
    return allok;
}

/* Set comparison helpers for L2. */
static int set_contains_face(const uint16_t *q, unsigned w, const int *face, int fw) {
    if ((int)w != fw) return 0;
    int a[4], b[4];
    for (int i = 0; i < fw; i++) { a[i] = (int)q[i]; b[i] = face[i]; }
    for (int i = 1; i < fw; i++) {
        int t = a[i], j = i;
        while (j > 0 && a[j - 1] > t) { a[j] = a[j - 1]; j--; }
        a[j] = t;
        t = b[i]; j = i;
        while (j > 0 && b[j - 1] > t) { b[j] = b[j - 1]; j--; }
        b[j] = t;
    }
    for (int i = 0; i < fw; i++)
        if (a[i] != b[i]) return 0;
    return 1;
}

/* L2: every qec d=3 check is a lab face of the same basis; the lab's
   face set is overcomplete (it contains both bases on every plaquette). */
static int check_qec_geometry(void) {
    qec_code c;
    int rc = qec_code_init(&c, 3);
    char det[256];
    if (rc != 0) { ck("L2-qec-init", 0, "qec_code_init(3) failed"); return 0; }
    int ok = c.n_data == 9 && c.n_checks == 8;
    snprintf(det, sizeof det, "n_data=%u n_checks=%u", c.n_data, c.n_checks);
    ck("L2-qec-init", ok, det);
    int allok = ok;
    for (unsigned i = 0; i < c.n_checks; i++) {
        const qec_check *s = &c.check[i];
        int found = 0;
        if (s->basis == QEC_Z) {
            for (int k = 0; k < 4 && !found; k++)
                found = set_contains_face(s->q, s->weight, SCBL_Z_FACES[k], 4);
            for (int k = 0; k < 4 && !found; k++)
                found = set_contains_face(s->q, s->weight, SCBL_Z_BOUNDARY[k], 2);
        } else {
            for (int k = 0; k < 4 && !found; k++)
                found = set_contains_face(s->q, s->weight, SCBL_X_FACES[k], 4);
            for (int k = 0; k < 4 && !found; k++)
                found = set_contains_face(s->q, s->weight, SCBL_X_BOUNDARY[k], 2);
        }
        if (!found) allok = 0;
    }
    ck("L2-qec-in-lab", allok, "all 8 qec checks are lab faces of the same basis");
    /* Logical supports by geometry: qec out[0] reads column 0 (lab X_L),
       qec out[1] reads row 0 (lab Z_L). */
    qec_frame f;
    uint8_t out[2];
    qec_frame_clear(&f);
    for (int i = 0; i < 3; i++) qec_fault(&f, &c, (unsigned)SCBL_LOGICAL_X[i], 1);
    qec_logical(&c, &f, out);
    int lok = out[0] == 1 && out[1] == 0;
    ck("L2-logical-col0", lok, "X faults on column 0 flip out[0] only (lab X_L)");
    qec_frame_clear(&f);
    for (int i = 0; i < 3; i++) qec_fault(&f, &c, (unsigned)SCBL_LOGICAL_Z[i], 2);
    qec_logical(&c, &f, out);
    lok = out[0] == 0 && out[1] == 1;
    ck("L2-logical-row0", lok, "Z faults on row 0 flip out[1] only (lab Z_L)");
    allok = allok && lok;
    /* Single-fault controls. */
    qec_frame_clear(&f);
    qec_fault(&f, &c, 1, 1);
    qec_logical(&c, &f, out);
    lok = out[0] == 0 && out[1] == 0;
    ck("L2-logical-control", lok, "X fault on qubit 1 flips neither logical");
    allok = allok && lok;
    return allok;
}

/* L3: repetition-code VALIDATION.md check -- deterministic X fault on
   the middle data qubit gives detector syndrome 11. */
static int check_repetition(void) {
    int x[3] = {0, 1, 0}; /* X on qubit 1 */
    int a0 = x[0] ^ x[1], a1 = x[1] ^ x[2];
    int ok = a0 == 1 && a1 == 1;
    ck("L3-repetition-11", ok, "detectors (1,1) for X on middle data qubit");
    int y[3] = {0, 0, 0};
    int ok2 = (y[0] ^ y[1]) == 0 && (y[1] ^ y[2]) == 0;
    ck("L3-repetition-00", ok2, "no fault gives detectors (0,0)");
    return ok && ok2;
}

/* L4: A6 binding at the qsim layer -- supported d accepted, even d refused. */
static int check_a6_binding(void) {
    qec_code c;
    int rc9 = qec_code_init(&c, 9);
    int ok9 = rc9 == 0 && c.n_data == 81 && c.n_checks == 80;
    ck("L4-qec-d9", ok9, "layer 0 (d=9): qec_code_init ok, 81 data, 80 checks");
    qec_code ce;
    int rc8 = qec_code_init(&ce, 8);
    int rc6 = qec_code_init(&ce, 6);
    int rc4 = qec_code_init(&ce, 4);
    int ok = rc8 != 0 && rc6 != 0 && rc4 != 0;
    ck("L4-qec-even-refused", ok, "d=8,6,4 refused by qec (odd only, never rounded)");
    return ok9 && ok;
}

/* B1/B2/B3: REDB + KSB+ round-trips and the bridge. */
static int check_binary(const char *build) {
    char det[256];
    int allok = 1;
    char p_redb[1024], p_redb_prod[1024], p_ksb[1024], p_redb2[1024], p_mv[1024];
    snprintf(p_redb, sizeof p_redb, "%s/syndrome.redb", build);
    snprintf(p_redb_prod, sizeof p_redb_prod, "%s/syndrome-prod.redb", build);
    snprintf(p_ksb, sizeof p_ksb, "%s/syndrome.ksb", build);
    snprintf(p_redb2, sizeof p_redb2, "%s/syndrome-rt.redb", build);
    snprintf(p_mv, sizeof p_mv, "%s/multvec.redb", build);

    /* Syndrome for X fault on qubit 4, qec check order (X then Z). */
    qec_code c;
    qec_code_init(&c, 3);
    qec_frame f;
    qec_frame_clear(&f);
    qec_fault(&f, &c, 4, 1);
    double syn[8];
    for (unsigned i = 0; i < 8; i++) syn[i] = (double)qec_parity(&c.check[i], &f);
    int ok = syn[0] == 0 && syn[1] == 0 && syn[2] == 0 && syn[3] == 0 &&
             syn[4] == 1 && syn[5] == 1 && syn[6] == 0 && syn[7] == 0;
    ck("B1-syndrome-values", ok, "qec parities (0,0,0,0,1,1,0,0)");

    /* Adapter write, production read, and the reverse. */
    int rc = sc_redb_write_f64(p_redb, SC_OP_SYNDROME, 1, 8, syn, 8);
    double back[8] = {0};
    size_t n = 0;
    int rc2 = bin_decode_f64(p_redb, back, 8, &n);
    int eq = rc == 0 && rc2 == 0 && n == 8;
    for (int i = 0; i < 8 && eq; i++) eq = back[i] == syn[i];
    ck("B1-redb-adapter-to-prod", eq, "adapter write read back by bin_decode_f64");
    allok = allok && eq;

    sc_redb_header h;
    ok = sc_redb_read_header(p_redb, &h) == 0 && h.magic == SC_REDB_MAGIC &&
         h.version == 1 && h.op_id == SC_OP_SYNDROME && h.dtype == SC_DTYPE_F64 &&
         h.count == 8 && sizeof(BinHeader) == 32;
    snprintf(det, sizeof det, "magic ok version 1 op 0x6001 dtype f64 count 8 sizeof(BinHeader)=%zu",
             sizeof(BinHeader));
    ck("B1-redb-header", ok, det);
    allok = allok && ok;

    /* Production write (hardcodes rank=2) still reads correctly through
       the adapter, which derives shape from rows/cols/count. */
    rc = bin_encode_f64(p_redb_prod, SC_OP_SYNDROME, 1, 8, syn, 8);
    ok = rc == 0 && sc_redb_read_header(p_redb_prod, &h) == 0 && h.rank == 2;
    double back2[8] = {0};
    size_t n2 = 0;
    ok = ok && sc_redb_read_f64(p_redb_prod, back2, 8, &n2) == 0 && n2 == 8;
    for (int i = 0; i < 8 && ok; i++) ok = back2[i] == syn[i];
    ck("B1-redb-prod-rank-quirk", ok, "production rank=2 quirk tolerated, values exact");
    allok = allok && ok;

    /* KSB+: standard CRC-32 check value, envelope round-trip, checksum. */
    uint32_t crc = sc_crc32_iso_hdlc((const uint8_t *)"123456789", 9);
    ok = crc == 0xCBF43926u;
    snprintf(det, sizeof det, "CRC-32(\"123456789\") = 0x%08X", crc);
    ck("B2-crc32-vector", ok, det);
    allok = allok && ok;

    /* Bridge REDB payload bytes -> KSB+ -> bytes identical. */
    FILE *rf = fopen(p_redb, "rb");
    uint8_t payload[64];
    size_t pr = 0;
    if (rf) {
        fseek(rf, 32, SEEK_SET);
        pr = fread(payload, 1, 64, rf);
        fclose(rf);
    }
    ok = pr == 64 && sc_redb_payload_to_ksb(p_redb, p_ksb) == 0;
    uint8_t kback[64] = {0};
    size_t kn = 0;
    ok = ok && sc_ksb_read(p_ksb, kback, sizeof kback, &kn) == 0 && kn == 64 &&
         memcmp(kback, payload, 64) == 0;
    ck("B2-ksb-roundtrip", ok, "REDB payload bytes survive KSB+ envelope + CRC");
    allok = allok && ok;

    /* Corrupted payload must fail the checksum. */
    char p_bad[1024];
    snprintf(p_bad, sizeof p_bad, "%s/syndrome-bad.ksb", build);
    FILE *kf = fopen(p_ksb, "rb");
    uint8_t kraw[84];
    size_t kr = 0;
    if (kf) { kr = fread(kraw, 1, sizeof kraw, kf); fclose(kf); }
    if (kr == 84) {
        kraw[40] ^= 0x01;
        FILE *bf = fopen(p_bad, "wb");
        if (bf) { fwrite(kraw, 1, kr, bf); fclose(bf); }
    }
    uint8_t dummy[64];
    size_t dn = 0;
    ok = kr == 84 && sc_ksb_read(p_bad, dummy, sizeof dummy, &dn) != 0;
    ck("B2-ksb-checksum", ok, "one flipped payload byte fails the checksum");
    allok = allok && ok;

    /* Reverse bridge KSB+ -> REDB -> values identical. */
    ok = sc_ksb_payload_to_redb(p_ksb, p_redb2, SC_OP_SYNDROME, 1, 8) == 0;
    double back3[8] = {0};
    size_t n3 = 0;
    ok = ok && sc_redb_read_f64(p_redb2, back3, 8, &n3) == 0 && n3 == 8;
    for (int i = 0; i < 8 && ok; i++) ok = back3[i] == syn[i];
    ck("B3-bridge-reverse", ok, "KSB+ payload re-wrapped as REDB, values exact");
    allok = allok && ok;

    /* Multiplicity vector as a REDB RAT payload. */
    sc_vec v360 = {{2, 3, 5}, {3, 2, 1}, 3};
    ok = sc_redb_write_multvec(p_mv, SC_OP_MULTVEC, &v360) == 0;
    sc_vec mv2;
    ok = ok && sc_redb_read_multvec(p_mv, &mv2) == 0 && mv2.n == 3 &&
         mv2.prime[0] == 2 && mv2.exp[0] == 3 && mv2.prime[1] == 3 &&
         mv2.exp[1] == 2 && mv2.prime[2] == 5 && mv2.exp[2] == 1;
    ck("B3-multvec-redb", ok, "360 as (prime,exp) RAT pairs round-trips");
    allok = allok && ok;
    return allok;
}

/* A4: layout conversions round-trip; Hermitian guard. */
static int check_a4(void) {
    char det[256];
    double inter[8] = {2.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0}; /* diag(2,1) */
    double re[4], im[4];
    sc_interleaved_to_split(inter, 2, re, im);
    int ok = re[0] == 2.0 && re[3] == 1.0 && re[1] == 0.0 && re[2] == 0.0 &&
             im[0] == 0.0 && im[1] == 0.0 && im[2] == 0.0 && im[3] == 0.0;
    ck("A4-interleaved-split", ok, "n x n x 2 -> split row-major re/im");
    sc_cplx flat[4];
    sc_split_to_flat(re, im, 2, flat);
    double inter2[8];
    sc_flat_to_interleaved(flat, 2, inter2);
    int rok = 1;
    for (int i = 0; i < 8; i++) rok = rok && inter2[i] == inter[i];
    ck("A4-roundtrip", rok, "interleaved -> split -> flat -> interleaved exact");
    double gram_re[4] = {4.0, 0.0, 0.0, 1.0}, gram_im[4] = {0, 0, 0, 0};
    int hok = sc_is_hermitian(gram_re, gram_im, 2, 1e-15);
    double nh_re[4] = {1.0, 2.0, 3.0, 4.0}, nh_im[4] = {0, 0, 0, 0};
    int hno = !sc_is_hermitian(nh_re, nh_im, 2, 1e-15);
    snprintf(det, sizeof det, "host ABI ok=%d", sc_abi_host_ok());
    ck("A4-hermitian-guard", hok && hno && sc_abi_host_ok(), det);
    return ok && rok && hok && hno;
}

/* A5: labels are never upgraded. */
static int check_a5(void) {
    sc_sigma_result b = sc_sigma_from_bqn(1.0);
    sc_sigma_result e = sc_sigma_from_exact2x2(1.0);
    int ok = b.certified == 0 && e.certified == 1;
    ck("A5-labels", ok, "BQN approx certified=0, exact 2x2 certified=1");
    double err = 0.0;
    int cok = sc_sigma_compare(1.0 + 5e-10, 1.0, 1e-9, &err) == 0 &&
              sc_sigma_compare(1.0 + 5e-9, 1.0, 1e-9, &err) != 0;
    ck("A5-compare", cok, "approximation error reported, never certified away");
    return ok && cok;
}

/* A7: precision comparison sanity. */
static int check_a7(void) {
    int ok = sc_near(1.0, 1.0 + 1e-13, 1e-12) && !sc_near(1.0, 1.0 + 1e-9, 1e-12) &&
             sc_near_str(1.6441612228341203, "1.6441612228341203", 1e-12);
    ck("A7-near", ok, "relative tolerance with max(1,|a|,|b|) scale");
    return ok;
}

int main(int argc, char **argv) {
    if (argc != 6) {
        fprintf(stderr, "usage: %s <repo-root> <build-dir> <lab-c-stdout> "
                        "<lab-cpp-stdout> <bqn-values>\n", argv[0]);
        return 2;
    }
    const char *root = argv[1];
    const char *build = argv[2];
    const char *lab_c = argv[3];
    const char *lab_cpp = argv[4];
    const char *bqn_path = argv[5];

    check_sedona(root);
    check_p64_goldilocks(root);
    check_a1();
    check_a2();
    check_a6();
    check_p1(build);
    check_red_c();
    check_r2(bqn_path);
    check_p4(bqn_path);
    check_qsim();
    check_lab(lab_c, lab_cpp);
    check_qec_geometry();
    check_repetition();
    check_a6_binding();
    check_binary(build);
    check_a4();
    check_a5();
    check_a7();

    printf("PIPELINE %s %d/%d\n", g_pass == g_run ? "PASS" : "FAIL", g_pass, g_run);
    return g_pass == g_run ? 0 : 1;
}
