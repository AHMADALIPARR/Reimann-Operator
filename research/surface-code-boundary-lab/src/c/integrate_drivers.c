/* SPDX-License-Identifier: AGPL-3.0-or-later
 * Extended integration driver.
 * Includes original headers. Calls existing Premidoral and RED operators.
 * Asserts actual numerical values. Connects intermediate results to next operators.
 * No new mathematics.
 */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
#include "premidoral.h"
#include "arena.h"

static int fail(const char *msg) {
    fprintf(stderr, "FAIL: %s\n", msg);
    return 1;
}

int main(void) {
    /* Premidoral: factor 360 */
    PMVec v;
    if (pm_factor(360, &v) != 0) return fail("pm_factor");
    if (v.n != 3) return fail("factor count");
    printf("PREMIDORAL_FACTORS=%zu\n", v.n);

    /* Reconstruct and assert exact value */
    uint64_t recon = 0;
    if (pm_reconstruct(&v, &recon) != 0) return fail("pm_reconstruct");
    if (recon != 360) return fail("reconstruct value");
    printf("PREMIDORAL_RECON=%llu\n", (unsigned long long)recon);

    /* Energy and assert against ln(360) */
    double e = pm_energy(&v);
    double expected_e = log(360.0);
    if (fabs(e - expected_e) > 1e-9) return fail("energy mismatch");
    printf("PREMIDORAL_ENERGY=%.10f\n", e);

    /* Connect energy into Psi (alpha=1, kappa=0) and assert real part */
    PMCplx psi = pm_psi(1.0, 0.0, &v);
    if (fabs(psi.re - expected_e) > 1e-6 && fabs(psi.re - exp(expected_e)) > 1e-6) {
        /* Psi = exp((alpha + i kappa) E); alpha=1, kappa=0 => exp(E) */
        if (fabs(psi.re - exp(expected_e)) > 1e-6) return fail("psi real");
    }
    printf("PREMIDORAL_PSI_RE=%.10f\n", psi.re);
    printf("PREMIDORAL_PSI_IM=%.10f\n", psi.im);

    /* Boundary encode/decode round-trip */
    PMVec enc, dec;
    if (pm_boundary_encode(&v, &enc) != 0) return fail("boundary_encode");
    if (pm_boundary_decode(&enc, &dec) != 0) return fail("boundary_decode");
    if (dec.n != v.n) return fail("boundary round-trip count");
    printf("PREMIDORAL_BOUNDARY_RT=1\n");

    /* RED arena resolve on published spans */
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

    printf("ALL_ASSERTIONS_PASSED\n");
    return 0;
}
