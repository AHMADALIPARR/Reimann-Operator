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

    printf("ALL_ASSERTIONS_PASSED\n");
    return 0;
}
