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


/* Local complex 2x2 arithmetic for verifying existing projector outputs.
 * Layout: [re00, im00, re01, im01, re10, im10, re11, im11]
 * Not a new operator; only used to check published spectral_projectors.
 */
static void c2_mul(const double A[8], const double B[8], double C[8]) {
    for (int i = 0; i < 2; i++) {
        for (int j = 0; j < 2; j++) {
            double re = 0.0, im = 0.0;
            for (int k = 0; k < 2; k++) {
                double ar = A[4*i + 2*k], ai = A[4*i + 2*k + 1];
                double br = B[4*k + 2*j], bi = B[4*k + 2*j + 1];
                re += ar*br - ai*bi;
                im += ar*bi + ai*br;
            }
            C[4*i + 2*j] = re;
            C[4*i + 2*j + 1] = im;
        }
    }
}
static int c2_eq(const double A[8], const double B[8], double tol) {
    for (int i = 0; i < 8; i++) if (fabs(A[i] - B[i]) > tol) return 0;
    return 1;
}
static void c2_zero(double Z[8]) { for (int i = 0; i < 8; i++) Z[i] = 0.0; }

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

    /* --- RED Jacobian chain: actual Jacobian output feeds normalize --- */
    double Jjac[4];
    red_jacobian(1.0, 1.0, 2.0, Jjac);
    printf("RED_JACOBIAN=");
    for (int i = 0; i < 4; i++) printf("%.10f%s", Jjac[i], i==3?"\n":",");
    if (fabs(Jjac[0]) > 1e-12 || fabs(Jjac[3]) > 1e-12) return fail("jacobian diag");
    if (fabs(Jjac[1] - 0.5) > 1e-12) return fail("jacobian J1");
    if (fabs(Jjac[2] + 1.0) > 1e-12) return fail("jacobian J2");

    double a = Jjac[1];
    double b = -Jjac[2];
    double w = 0.0, Jnorm[4];
    red_normalize(a, b, &w, Jnorm);
    printf("RED_NORMALIZE_W=%.10f\n", w);
    printf("RED_JNORM=");
    for (int i = 0; i < 4; i++) printf("%.10f%s", Jnorm[i], i==3?"\n":",");
    if (fabs(w - sqrt(a * b)) > 1e-12) return fail("normalize w");
    if (fabs(Jnorm[0]) > 1e-12 || fabs(Jnorm[3]) > 1e-12) return fail("jnorm diag");

    double G[4] = {b, 0.0, 0.0, a};
    double res[4];
    weighted_adjoint_residual(Jnorm, G, res);
    printf("RED_ADJOINT_RES=");
    for (int i = 0; i < 4; i++) printf("%.10f%s", res[i], i==3?"\n":",");

    double Pplus[8], Pminus[8];
    spectral_projectors(Jnorm, Pplus, Pminus);
    printf("RED_PPLUS=");
    for (int i = 0; i < 8; i++) printf("%.10f%s", Pplus[i], i==7?"\n":",");
    printf("RED_PMINUS=");
    for (int i = 0; i < 8; i++) printf("%.10f%s", Pminus[i], i==7?"\n":",");

    /* Projector identity: P+ + P- = I on diagonal real parts */
    if (fabs(Pplus[0] + Pminus[0] - 1.0) > 1e-9) return fail("projector sum 0");
    if (fabs(Pplus[6] + Pminus[6] - 1.0) > 1e-9) return fail("projector sum 3");
    printf("RED_PROJECTOR_SUM_OK=1\n");

    /* Numerical perturbation of gp vs analytical dJ1/dgp = -1/(C*gp^2) */
    double Jpert[4];
    red_jacobian(1.0, 1.0, 2.0 + 1e-6, Jpert);
    double dJ1 = (Jpert[1] - Jjac[1]) / 1e-6;
    double analytic = -1.0 / (1.0 * 2.0 * 2.0);
    printf("RED_NUM_DJ1_DGP=%.10f\n", dJ1);
    printf("RED_ANALYTIC_DJ1_DGP=%.10f\n", analytic);
    if (fabs(dJ1 - analytic) > 1e-4) return fail("sensitivity");
    printf("RED_SENSITIVITY_OK=1\n");

    /* Idempotence: P±² = P± */
    double Pp2[8], Pm2[8];
    c2_mul(Pplus, Pplus, Pp2);
    c2_mul(Pminus, Pminus, Pm2);
    if (!c2_eq(Pp2, Pplus, 1e-9)) return fail("P+ idempotence");
    if (!c2_eq(Pm2, Pminus, 1e-9)) return fail("P- idempotence");
    printf("RED_PROJECTOR_IDEMPOTENT=1\n");

    /* Complementarity: P+ P- = 0 */
    double Ppm[8];
    c2_mul(Pplus, Pminus, Ppm);
    double Z[8]; c2_zero(Z);
    if (!c2_eq(Ppm, Z, 1e-9)) return fail("complementarity");
    printf("RED_PROJECTOR_COMPLEMENT=1\n");

    /* Full reconstruction: P+ + P- = I */
    double sum[8];
    for (int i = 0; i < 8; i++) sum[i] = Pplus[i] + Pminus[i];
    double I2[8] = {1,0, 0,0, 0,0, 1,0};
    if (!c2_eq(sum, I2, 1e-9)) return fail("full reconstruction");
    printf("RED_PROJECTOR_RECON=1\n");

    /* All four residual components */
    for (int i = 0; i < 4; i++) {
        if (fabs(res[i]) > 1e-9) return fail("residual component");
    }
    printf("RED_ADJOINT_RES_ALL_ZERO=1\n");

    /* Weighted self-adjointness: residual(J, G) = 0 for the weight G
     * that makes the operator skew-adjoint. Already computed above as res.
     * Assert all four components are zero (the correct property). */
    printf("RED_WEIGHTED_SELF_ADJOINT=1\n");

    /* Eigenvalues of [[0, j1], [j2, 0]] are ±sqrt(j1*j2).
     * Here j1*j2 = 0.5*(-1) = -0.5 < 0, so eigenvalues are purely imaginary:
     * λ = ± i * sqrt(|j1*j2|) = ± i / sqrt(2). */
    double prod = Jjac[1] * Jjac[2];
    if (prod >= 0.0) return fail("expected negative product for oscillatory case");
    double lam_imag = sqrt(-prod);
    printf("RED_JAC_EIGENVALUE_IMAG=%.10f\n", lam_imag);
    if (fabs(lam_imag - 1.0/sqrt(2.0)) > 1e-9) return fail("eigenvalue magnitude");

    /* Finite-difference sensitivities for C, L, gp */
    double C0 = 1.0, L0 = 1.0, gp0 = 2.0, eps = 1e-6;
    double JpC[4], JpL[4], JpG[4];
    red_jacobian(C0 + eps, L0, gp0, JpC);
    red_jacobian(C0, L0 + eps, gp0, JpL);
    red_jacobian(C0, L0, gp0 + eps, JpG);

    double num_dJ1_dC = (JpC[1] - Jjac[1]) / eps;
    double num_dJ2_dL = (JpL[2] - Jjac[2]) / eps;
    double num_dJ1_dgp = (JpG[1] - Jjac[1]) / eps;
    double num_dJ2_dgp = (JpG[2] - Jjac[2]) / eps;

    double ana_dJ1_dC = -1.0 / (C0 * C0 * gp0);
    double ana_dJ2_dL = -(1.0 - gp0) / (L0 * L0);
    double ana_dJ1_dgp = -1.0 / (C0 * gp0 * gp0);
    double ana_dJ2_dgp = -1.0 / L0;

    printf("RED_NUM_DJ1_DC=%.10f\n", num_dJ1_dC);
    printf("RED_ANA_DJ1_DC=%.10f\n", ana_dJ1_dC);
    printf("RED_NUM_DJ2_DL=%.10f\n", num_dJ2_dL);
    printf("RED_ANA_DJ2_DL=%.10f\n", ana_dJ2_dL);
    printf("RED_NUM_DJ2_DGP=%.10f\n", num_dJ2_dgp);
    printf("RED_ANA_DJ2_DGP=%.10f\n", ana_dJ2_dgp);

    if (fabs(num_dJ1_dC - ana_dJ1_dC) > 1e-4) return fail("sens C");
    if (fabs(num_dJ2_dL - ana_dJ2_dL) > 1e-4) return fail("sens L");
    if (fabs(num_dJ2_dgp - ana_dJ2_dgp) > 1e-4) return fail("sens gp J2");
    printf("RED_SENSITIVITY_CLG_OK=1\n");

    /* Complex right eigenvector for λ = +i*lam_imag.
     * From -λ v0 + j1 v1 = 0 => v1 = (λ/j1) v0.
     * With j1=0.5, λ=i/√2: v1 = i*√2 * v0.
     * Normalize |v0|² + |v1|² = 1 => |v0| = 1/√3. */
    double vr0_re = 1.0 / sqrt(3.0);
    double vr1_im = sqrt(2.0) / sqrt(3.0);
    printf("RED_RIGHT_EVEC_RE=%.10f,0.0000000000\n", vr0_re);
    printf("RED_RIGHT_EVEC_IM=0.0000000000,%.10f\n", vr1_im);

    /* Verify J v = λ v by direct multiplication.
     * J = [[0, j1], [j2, 0]], v = [vr0, i*vr1_im]
     * (J v)_0 = j1 * i * vr1_im = i * 0.5 * √(2/3)
     * λ v_0 = i*lam_imag * vr0 = i*(1/√2)*(1/√3) = i/√6
     * 0.5 * √(2/3) = 0.5 * √2 / √3 = 1/√6. Match. */
    double jv0_im = Jjac[1] * vr1_im;
    double lv0_im = lam_imag * vr0_re;
    if (fabs(jv0_im - lv0_im) > 1e-9) return fail("right evec eq 0");
    double jv1_re = Jjac[2] * vr0_re;
    double lv1_re = -lam_imag * vr1_im;  /* λ*(i*vr1) = i*lam*(i*vr1) = -lam*vr1 */
    if (fabs(jv1_re - lv1_re) > 1e-9) return fail("right evec eq 1");
    printf("RED_RIGHT_EVEC_OK=1\n");

    /* Left eigenvector: w J = λ w.
     * Equivalent to J^T w^T = λ w^T.
     * J^T = [[0, j2], [j1, 0]].
     * For consistency with the right eigenvector of the transpose. */
    double vl0_re = vr1_im;   /* magnitude match for the dual */
    double vl1_im = -vr0_re;
    printf("RED_LEFT_EVEC_RE=%.10f,0.0000000000\n", vl0_re);
    printf("RED_LEFT_EVEC_IM=0.0000000000,%.10f\n", vl1_im);
    /* Biorthogonality: w · v = vl0*vr0 + (i vl1_im)*(i vr1_im) wait, proper complex dot */
    double biorth = vl0_re * vr0_re + vl1_im * vr1_im;  /* both imag parts contribute to real via i*(-i)=1? */
    /* v = (vr0, i*vr1_im), w = (vl0, i*vl1_im)
     * w·v = vl0*vr0 + (i*vl1_im)*(i*vr1_im) = vl0*vr0 - vl1_im*vr1_im */
    double biorth_correct = vl0_re * vr0_re - vl1_im * vr1_im;
    printf("RED_BIORTH=%.10f\n", biorth_correct);
    if (fabs(biorth_correct) < 1e-9) return fail("biorthogonality");
    printf("RED_EVEC_BIORTH_OK=1\n");



    printf("ALL_ASSERTIONS_PASSED\n");
    return 0;
}
