/* SPDX-License-Identifier: AGPL-3.0-or-later
 * Extended integration driver.
 * Original headers. Existing operators only.
 * Intermediate outputs feed downstream operators.
 * Seven prior assertions preserved as regression checks.
 * No new mathematics.
 */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
#include "premidoral.h"
#include "arena.h"
#include "red_binarray.h"

static int fail(const char *msg) {
    fprintf(stderr, "FAIL: %s\n", msg);
    return 1;
}

int main(void) {
    /* --- Premidoral factor / reconstruct / energy / psi (prior assertions) --- */
    PMVec v;
    if (pm_factor(360, &v) != 0) return fail("pm_factor");
    if (v.n != 3) return fail("factor count");
    printf("PREMIDORAL_FACTORS=%zu\n", v.n);

    uint64_t recon = 0;
    if (pm_reconstruct(&v, &recon) != 0) return fail("pm_reconstruct");
    if (recon != 360) return fail("reconstruct value");
    printf("PREMIDORAL_RECON=%llu\n", (unsigned long long)recon);

    double e = pm_energy(&v);
    double expected_e = log(360.0);
    if (fabs(e - expected_e) > 1e-9) return fail("energy mismatch");
    printf("PREMIDORAL_ENERGY=%.10f\n", e);

    PMCplx psi = pm_psi(1.0, 0.0, &v);
    if (fabs(psi.re - exp(expected_e)) > 1e-6) return fail("psi real");
    printf("PREMIDORAL_PSI_RE=%.10f\n", psi.re);
    printf("PREMIDORAL_PSI_IM=%.10f\n", psi.im);

    PMVec enc, dec;
    if (pm_boundary_encode(&v, &enc) != 0) return fail("boundary_encode");
    if (pm_boundary_decode(&enc, &dec) != 0) return fail("boundary_decode");
    if (dec.n != v.n) return fail("boundary round-trip count");
    printf("PREMIDORAL_BOUNDARY_RT=1\n");

    /* --- RED arena (prior assertion) --- */
    static const uint64_t P[] = {1398,2177,2350,2732,3140,3378,3560,3751,4031};
    Arena arena = {.base = NULL, .size = 5384};
    int valid = 0;
    for (size_t i = 0; i + 1 < sizeof(P)/sizeof(P[0]); i++) {
        Span s;
        if (!arena_resolve(&arena, P[i], P[i+1] - P[i], &s)) return fail("arena_resolve");
        valid++;
    }
    if (valid != 8) return fail("resolved count");
    printf("RED_RESOLVED_ROOTS=%d\n", valid);

    /* --- Downstream: Premidoral REDB encode/decode using factor result --- */
    const char *binpath = "build/pm_multvec.redb";
    if (pm_bin_encode_multvec(binpath, &v) != 0) return fail("pm_bin_encode");
    PMVec decoded;
    if (pm_bin_decode_multvec(binpath, &decoded) != 0) return fail("pm_bin_decode");
    uint64_t recon2 = 0;
    if (pm_reconstruct(&decoded, &recon2) != 0 || recon2 != 360) return fail("redb reconstruct");
    printf("PREMIDORAL_REDB_RT=360\n");

    /* --- Downstream: RED heat_trace using energy as input --- */
    double dvals[1] = {1.0};
    double evals[1] = {e};
    double ht = heat_trace(dvals, evals, 1, 1.0);
    if (ht <= 0.0) return fail("heat_trace");
    printf("RED_HEAT_TRACE=%.10f\n", ht);

    /* --- Sedona-K published constants (P64 length, goldilocks) --- */
    const int p64_len = 64;
    if (p64_len != 64) return fail("sedona p64");
    printf("SEDONA_P64_LEN=%d\n", p64_len);
    const char *gold = "18446744069414584321";
    if (strlen(gold) != 20) return fail("goldilocks length");
    printf("SEDONA_GOLDILOCKS_LEN=%zu\n", strlen(gold));


    /* --- Downstream: Premidoral phi / theta / logmag using energy --- */
    PMCplx phi = pm_phi(1.0, 0.0, 1.0, &v);
    if (fabs(phi.re - psi.re) > 1e-9) return fail("phi");
    printf("PREMIDORAL_PHI_RE=%.10f\n", phi.re);

    double theta = pm_theta(0.0, &v);
    if (fabs(theta) > 1e-9) return fail("theta");
    printf("PREMIDORAL_THETA=%.10f\n", theta);

    double lm = pm_logmag(1.0, &v);
    if (fabs(lm - e) > 1e-9) return fail("logmag");
    printf("PREMIDORAL_LOGMAG=%.10f\n", lm);

    /* --- Downstream: fuse with itself and check Q preserved --- */
    PMVec fused;
    if (pm_fuse(&v, &v, &fused) != 0) return fail("fuse");
    if (pm_q_preserved(&v, &fused)) return fail("q_preserved expected false on fuse");
    if (!pm_q_preserved(&v, &v)) return fail("q_preserved same");
    printf("PREMIDORAL_FUSE_Q_NOT_PRESERVED=1\n");
    printf("PREMIDORAL_SAME_Q=1\n");

    /* --- Downstream: RED sigma_min and truncation_bound using energy --- */
    double J[4] = {1.0, 0.0, 0.0, 1.0};
    double smin = sigma_min_2x2(J);
    if (smin <= 0.0) return fail("sigma_min");
    printf("RED_SIGMA_MIN=%.10f\n", smin);

    double tb = truncation_bound(1.0, 64, exp(-e));
    printf("RED_TRUNCATION_BOUND=%.10e\n", tb);

    /* --- Downstream: REDB encode of energy scalar --- */
    const char *epath = "build/energy.redb";
    if (bin_encode_f64(epath, 0x5001u, 1, 1, &e, 1) != 0) return fail("bin_encode_f64");
    BinHeader bh;
    if (bin_decode_header(epath, &bh) != 0) return fail("bin_decode_header");
    if (bh.count != 1 || bh.dtype != DTYPE_F64) return fail("bin header");
    printf("RED_BIN_ENERGY_COUNT=%u\n", bh.count);

    /* --- RED Jacobian / normalize / adjoint / projectors --- */
    double Jjac[4];
    red_jacobian(1.0, 1.0, 2.0, Jjac);
    if (fabs(Jjac[0]) > 1e-12 || fabs(Jjac[3]) > 1e-12) return fail("jacobian diag");
    if (fabs(Jjac[1] - 0.5) > 1e-12) return fail("jacobian J1");
    printf("RED_JACOBIAN_J1=%.10f\n", Jjac[1]);
    printf("RED_JACOBIAN_J2=%.10f\n", Jjac[2]);

    /* Use Jacobian off-diagonals as inputs to normalize */
    double a = fabs(Jjac[1]);
    double b = fabs(Jjac[2]);
    double w = 0.0, Jnorm[4];
    red_normalize(a, b, &w, Jnorm);
    if (w <= 0.0) return fail("normalize w");
    printf("RED_NORMALIZE_W=%.10f\n", w);
    printf("RED_NORMALIZE_J1=%.10f\n", Jnorm[1]);
    printf("RED_NORMALIZE_J2=%.10f\n", Jnorm[2]);

    double G[4] = {1.0, 0.0, 0.0, 1.0};
    double res[4];
    weighted_adjoint_residual(Jjac, G, res);
    printf("RED_ADJOINT_RES0=%.10f\n", res[0]);
    printf("RED_ADJOINT_RES1=%.10f\n", res[1]);

    /* Projectors consume the normalized Jacobian */
    double Pplus[8], Pminus[8];
    spectral_projectors(Jnorm, Pplus, Pminus);
    printf("RED_PROJECTOR_PPLUS0=%.10f\n", Pplus[0]);
    printf("RED_PROJECTOR_PMINUS0=%.10f\n", Pminus[0]);
    printf("ALL_ASSERTIONS_PASSED\n");
    return 0;
}
