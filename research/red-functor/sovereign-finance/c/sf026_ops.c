/* sf026_ops.c — SF-026 state transitions and Boolean verification.
 * Mirrors prolog/snapkitty_proofs.pl, lean/SF026.lean BooleE7GKN,
 * and lean/HKDSL.lean NAND operators.
 * SPDX-License-Identifier: AGPL-3.0-only
 * Copyright (C) 2026 AHMADALIPARR
 * No new mathematics.
 */
#include <stdio.h>
#include <stdint.h>

static int qra_route(int s) {
    switch (s) {
        case 0: return 2;
        case 1: return 3;
        case 2: return 4;
        case 3: return 5;
        case 4: return 1;
        case 5: return 5;
        default: return -1;
    }
}

static int band(int a, int b) { return a && b; }
static int bor(int a, int b) { return a || b; }
static int bnot(int a) { return !a; }
static int bnand(int a, int b) { return !(a && b); }

static int fail(const char *m) { fprintf(stderr, "FAIL: %s\n", m); return 1; }

int main(void) {
    /* --- Complete trajectories from every initial state --- */
    printf("TRAJECTORIES:\n");
    int reachable[6] = {0};
    int total_transitions = 0;
    for (int start = 0; start < 6; start++) {
        printf("  FROM_%d:", start);
        int s = start;
        reachable[s] = 1;
        for (int step = 0; step < 8; step++) {
            int next = qra_route(s);
            printf(" %d->%d", s, next);
            if (next < 0 || next > 5) return fail("range");
            reachable[next] = 1;
            total_transitions++;
            if (s == 5 && next == 5) break;
            s = next;
        }
        printf("\n");
    }
    printf("TOTAL_TRANSITIONS=%d\n", total_transitions);

    /* Determinism: one output per input */
    for (int s = 0; s < 6; s++) {
        int r1 = qra_route(s), r2 = qra_route(s);
        if (r1 != r2) return fail("determinism");
    }
    printf("DETERMINISM=1\n");

    /* Valid range */
    for (int s = 0; s < 6; s++) {
        int r = qra_route(s);
        if (r < 0 || r > 5) return fail("range");
    }
    printf("VALID_RANGE=1\n");

    /* Absorbing fixed point */
    if (qra_route(5) != 5) return fail("absorbing");
    printf("ABSORBING_FIXED=1\n");

    /* Reachability: all states reachable from some start */
    int all_reachable = 1;
    for (int s = 0; s < 6; s++) if (!reachable[s]) all_reachable = 0;
    printf("ALL_REACHABLE=%d\n", all_reachable);

    /* Invalid state rejection */
    if (qra_route(-1) != -1 || qra_route(6) != -1 || qra_route(100) != -1)
        return fail("invalid rejection");
    printf("INVALID_REJECTED=1\n");

    /* --- Exhaustive Boolean truth tables --- */
    printf("TRUTH_TABLES:\n");
    int idem_ok = 1, abs_ok = 1, comp_ok = 1, dm_ok = 1, nand_ok = 1;
    for (int a = 0; a <= 1; a++) {
        for (int b = 0; b <= 1; b++) {
            printf("  a=%d b=%d AND=%d OR=%d NAND=%d\n",
                   a, b, band(a,b), bor(a,b), bnand(a,b));
            /* Idempotence */
            if (band(a,a) != a || bor(a,a) != a) idem_ok = 0;
            /* Absorption */
            if (band(a, bor(a,b)) != a || bor(a, band(a,b)) != a) abs_ok = 0;
            /* De Morgan */
            if (bnot(band(a,b)) != bor(bnot(a), bnot(b))) dm_ok = 0;
            if (bnot(bor(a,b)) != band(bnot(a), bnot(b))) dm_ok = 0;
            /* NAND reconstruction: NOT a = a NAND a */
            if (bnot(a) != bnand(a, a)) nand_ok = 0;
            /* AND via NAND: a AND b = (a NAND b) NAND (a NAND b) */
            if (band(a,b) != bnand(bnand(a,b), bnand(a,b))) nand_ok = 0;
            /* OR via NAND: a OR b = (a NAND a) NAND (b NAND b) */
            if (bor(a,b) != bnand(bnand(a,a), bnand(b,b))) nand_ok = 0;
        }
        /* Complement uniqueness */
        int c = bnot(a);
        if (band(a, c) != 0 || bor(a, c) != 1) comp_ok = 0;
    }
    if (!idem_ok) return fail("idempotence");
    if (!abs_ok) return fail("absorption");
    if (!comp_ok) return fail("complement");
    if (!dm_ok) return fail("de morgan");
    if (!nand_ok) return fail("nand");
    printf("BOOL_IDEMPOTENT=1\n");
    printf("BOOL_ABSORPTION=1\n");
    printf("BOOL_COMPLEMENT=1\n");
    printf("BOOL_DEMORGAN=1\n");
    printf("BOOL_NAND_RECON=1\n");

    /* Dual forms: AND/OR swap under complement */
    int dual_ok = 1;
    for (int a = 0; a <= 1; a++) {
        for (int b = 0; b <= 1; b++) {
            if (bnot(band(a,b)) != bor(bnot(a), bnot(b))) dual_ok = 0;
            if (bnot(bor(a,b)) != band(bnot(a), bnot(b))) dual_ok = 0;
        }
    }
    if (!dual_ok) return fail("dual");
    printf("BOOL_DUAL=1\n");

    /* --- Boolean residual for vanishing calculator --- */
    /* Residual of idempotence: a AND a - a = 0 for a in {0,1} */
    for (int a = 0; a <= 1; a++) {
        int residual = band(a, a) - a;
        printf("IDEMPOTENCE_RESIDUAL_%d=%d\n", a, residual);
        if (residual != 0) return fail("residual");
    }
    printf("BOOL_RESIDUAL_ZERO=1\n");

    /* Negative: corrupted Boolean input */
    int bad_and = 1; /* claim 0 AND 0 = 1 */
    int actual = band(0, 0);
    if (actual == bad_and) {
        printf("ADMIT\n");
        return fail("corruption admitted");
    }
    printf("DENY\n");
    printf("CORRUPT_BOOL_REJECTED=1\n");

    printf("SF026_FULL_OK=1\n");
    return 0;
}
