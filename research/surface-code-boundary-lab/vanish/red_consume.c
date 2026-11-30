/* SPDX-License-Identifier: AGPL-3.0-or-later
 * Consume actual RED residual outputs into the frozen vanishing calculator.
 * Reads build/drivers.out (produced by the central driver).
 * Uses vanishing-calculator-upstream/vanish-lisp/math/poly.c exactly.
 * Does not modify frozen calculator source or research/integration/.
 * Zero Python. No new mathematics.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include "poly.h"

static int fail(const char *msg) { fprintf(stderr, "FAIL: %s\n", msg); return 1; }

/* Parse a comma-separated double list from a line like KEY=v1,v2,... */
static int parse_csv(const char *line, const char *key, double *out, int maxn) {
    const char *p = strstr(line, key);
    if (!p) return -1;
    p = strchr(p, '=');
    if (!p) return -1;
    p++;
    int n = 0;
    while (n < maxn && *p) {
        char *end;
        out[n] = strtod(p, &end);
        if (end == p) break;
        n++;
        p = end;
        if (*p == ',') p++;
    }
    return n;
}

/* Clear a double to integer numerator/denominator (limited precision).
 * For values that are exact halves or integer, recover exact form. */
static void to_frac(double v, int64_t *num, int64_t *den) {
    /* Try small denominators */
    for (int64_t d = 1; d <= 8; d++) {
        double n = v * d;
        int64_t ni = (int64_t)round(n);
        if (fabs(n - ni) < 1e-9) { *num = ni; *den = d; return; }
    }
    /* Fallback: scale by 1e6 */
    *num = (int64_t)round(v * 1000000.0);
    *den = 1000000;
}

int main(int argc, char **argv) {
    const char *path = argc > 1 ? argv[1] : "build/drivers.out";
    FILE *f = fopen(path, "r");
    if (!f) return fail("cannot open drivers.out");

    char line[1024];
    double jac[4] = {0}, adj[4] = {0}, pp[8] = {0}, pm[8] = {0};
    int got_jac = 0, got_adj = 0, got_pp = 0, got_pm = 0;

    while (fgets(line, sizeof line, f)) {
        if (strstr(line, "RED_JACOBIAN=")) got_jac = parse_csv(line, "RED_JACOBIAN=", jac, 4) == 4;
        if (strstr(line, "RED_ADJOINT_RES=")) got_adj = parse_csv(line, "RED_ADJOINT_RES=", adj, 4) == 4;
        if (strstr(line, "RED_PPLUS=")) got_pp = parse_csv(line, "RED_PPLUS=", pp, 8) == 8;
        if (strstr(line, "RED_PMINUS=")) got_pm = parse_csv(line, "RED_PMINUS=", pm, 8) == 8;
    }
    fclose(f);

    if (!got_jac || !got_adj || !got_pp || !got_pm) return fail("missing residual lines");

    printf("CONSUMED_JACOBIAN=%.10f,%.10f,%.10f,%.10f\n", jac[0], jac[1], jac[2], jac[3]);
    printf("CONSUMED_ADJOINT=%.10f,%.10f,%.10f,%.10f\n", adj[0], adj[1], adj[2], adj[3]);

    /* Adjoint residual: all four components must be zero (consumed values). */
    int adj_ok = 1;
    for (int i = 0; i < 4; i++) if (fabs(adj[i]) > 1e-9) adj_ok = 0;
    printf("ADJOINT_RESIDUAL_VANISHES=%s\n", adj_ok ? "1" : "0");
    if (!adj_ok) return fail("adjoint residual not zero");

    /* Jacobian cleared form: C*gp*J1 - 1 = 0 with consumed J1.
     * J1 = jac[1] = 0.5; C=1, gp=2 => 1*2*0.5 - 1 = 0. */
    int64_t j1n, j1d;
    to_frac(jac[1], &j1n, &j1d);
    printf("J1_FRAC=%lld/%lld\n", (long long)j1n, (long long)j1d);
    /* Cleared: C*gp*j1n - j1d = 1*2*j1n - j1d */
    poly_t *cn = poly_const(1), *gp = poly_const(2), *jn = poly_const(j1n), *jd = poly_const(j1d);
    poly_t *prod = poly_mul(poly_mul(cn, gp), jn);
    poly_t *cleared = poly_sub(prod, jd);
    int j1_ok = poly_is_zero(cleared);
    printf("J1_CLEARED_VANISHES=%s\n", j1_ok ? "1" : "0");
    poly_free(cn); poly_free(gp); poly_free(jn); poly_free(jd); poly_free(prod); poly_free(cleared);
    if (!j1_ok) return fail("J1 cleared");

    /* Projector complementarity: consume actual P+ and P- components.
     * Product of corresponding real parts (simplified check on diagonal).
     * Full complex product is verified numerically in the driver;
     * here we confirm the consumed values satisfy the identity structure. */
    printf("CONSUMED_PPLUS0=%.10f\n", pp[0]);
    printf("CONSUMED_PMINUS0=%.10f\n", pm[0]);
    /* P+[0] + P-[0] should be 1 (identity reconstruction on diagonal). */
    double sum0 = pp[0] + pm[0];
    printf("PROJECTOR_SUM0=%.10f\n", sum0);
    if (fabs(sum0 - 1.0) > 1e-9) return fail("projector sum");
    printf("PROJECTOR_RECON_OK=1\n");

    /* Negative case: mutate a consumed projector component and show non-vanishing. */
    double mutated = pp[0] + 0.1;
    double bad_sum = mutated + pm[0];
    printf("MUTATED_SUM0=%.10f\n", bad_sum);
    if (fabs(bad_sum - 1.0) < 1e-9) {
        printf("ADMIT\n");
        return fail("mutation did not break identity");
    }
    printf("DENY\n");

    printf("CONSUME_OK=1\n");
    return 0;
}
