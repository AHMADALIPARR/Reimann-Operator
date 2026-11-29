/* SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
 * Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
 */
/* Exact CRT arithmetic (ADR-008 Phase 2). See include/ro_crt.h for the
 * bounds argument. Checked arithmetic mirrors the UORW Janet oracle
 * (kernels/arithmetic/crt.janet): int64 addition/subtraction overflow is
 * detected by sign, multiplication by the division check, and the only
 * division-by-zero / INT64_MIN cases error instead of wrapping. */
#include "ro_crt.h"

const int64_t ro_crt_zm02_moduli[RO_CRT_NMOD] = {977, 983, 991, 997};
const int64_t ro_crt_zm02_a = 123456789;
const int64_t ro_crt_zm02_b = 987654321;
const int64_t ro_crt_zm02_m = 948892238557;
const int64_t ro_crt_zm02_expected = 1111111110;

bool ro_checked_add(int64_t a, int64_t b, int64_t *out) {
    int64_t r = a + b;
    if ((a > 0 && b > 0 && r < 0) || (a < 0 && b < 0 && r > 0)) return false;
    *out = r;
    return true;
}
bool ro_checked_sub(int64_t a, int64_t b, int64_t *out) {
    int64_t r = a - b;
    if ((a > 0 && b < 0 && r < 0) || (a < 0 && b > 0 && r > 0)) return false;
    *out = r;
    return true;
}
bool ro_checked_mul(int64_t a, int64_t b, int64_t *out) {
    if ((a == INT64_MIN && b == -1) || (b == INT64_MIN && a == -1)) return false;
    if (a == 0 || b == 0) { *out = 0; return true; }
    int64_t r = a * b;
    if (r / a != b) return false;
    *out = r;
    return true;
}
bool ro_checked_div(int64_t a, int64_t b, int64_t *out) {
    if (b == 0) return false;
    if (a == INT64_MIN && b == -1) return false;
    *out = a / b;
    return true;
}
bool ro_checked_neg(int64_t a, int64_t *out) {
    if (a == INT64_MIN) return false;
    *out = -a;
    return true;
}

int64_t ro_mod_pos(int64_t a, int64_t m) {
    int64_t r = a % m;
    return r < 0 ? r + m : r;
}

int64_t ro_gcd(int64_t a, int64_t b) {
    int64_t x = a < 0 ? -a : a, y = b < 0 ? -b : b;
    while (y != 0) {
        int64_t t = x % y;
        x = y;
        y = t;
    }
    return x;
}

bool ro_egcd(int64_t a, int64_t b, int64_t *g, int64_t *x, int64_t *y) {
    if (b == 0) { *g = a; *x = 1; *y = 0; return true; }
    int64_t g1, x1, y1;
    if (!ro_egcd(b, a % b, &g1, &x1, &y1)) return false;
    int64_t q, prod, yy;
    if (!ro_checked_div(a, b, &q)) return false;
    if (!ro_checked_mul(q, y1, &prod)) return false;
    if (!ro_checked_sub(x1, prod, &yy)) return false;
    *g = g1;
    *x = y1;
    *y = yy;
    return true;
}

int64_t ro_mod_inv(int64_t a, int64_t m) {
    int64_t g, x, y;
    if (!ro_egcd(a, m, &g, &x, &y)) return -1;
    if (g != 1) return -1;
    return ro_mod_pos(x, m);
}

bool ro_product(const int64_t *xs, size_t n, int64_t *out) {
    int64_t p = 1;
    for (size_t i = 0; i < n; ++i)
        if (!ro_checked_mul(p, xs[i], &p)) return false;
    *out = p;
    return true;
}

bool ro_pairwise_coprime(const int64_t *ms, size_t n) {
    for (size_t i = 0; i < n; ++i)
        for (size_t j = i + 1; j < n; ++j)
            if (ro_gcd(ms[i], ms[j]) != 1) return false;
    return true;
}

bool ro_crt_reconstruct(const int64_t *residues, const int64_t *ms, size_t n, int64_t *out) {
    int64_t m;
    if (!ro_product(ms, n, &m)) return false;
    int64_t acc = 0;
    for (size_t i = 0; i < n; ++i) {
        if (ms[i] <= 0) return false;
        int64_t mi_bar, t1, inv, term, s;
        if (!ro_checked_div(m, ms[i], &mi_bar)) return false;
        if (!ro_checked_mul(ro_mod_pos(residues[i], m), mi_bar, &t1)) return false;
        t1 = ro_mod_pos(t1, m);
        inv = ro_mod_inv(ro_mod_pos(mi_bar, ms[i]), ms[i]);
        if (inv < 0) return false;
        if (!ro_checked_mul(t1, inv, &term)) return false;
        term = ro_mod_pos(term, m);
        if (!ro_checked_add(acc, term, &s)) return false;
        acc = ro_mod_pos(s, m);
    }
    *out = ro_mod_pos(acc, m);
    return true;
}

bool ro_crt_check(int64_t a, int64_t b, const int64_t *ms, size_t n, int64_t *recon, int64_t *direct) {
    for (size_t i = 0; i < n; ++i)
        if (ms[i] <= 0) return false;
    if (!ro_pairwise_coprime(ms, n)) return false;
    int64_t m, sum;
    if (!ro_product(ms, n, &m)) return false;
    if (!ro_checked_add(a, b, &sum)) return false;
    int64_t residues[RO_CRT_NMOD] = {0};
    if (n > RO_CRT_NMOD) return false;
    for (size_t i = 0; i < n; ++i) residues[i] = ro_mod_pos(sum, ms[i]);
    if (!ro_crt_reconstruct(residues, ms, n, recon)) return false;
    *direct = ro_mod_pos(sum, m);
    return true;
}

void ro_crt_decompose(int64_t x, const int64_t *ms, size_t n, int64_t *residues) {
    for (size_t i = 0; i < n; ++i) residues[i] = ro_mod_pos(x, ms[i]);
}

bool ro_crt_is_canonical(int64_t x, int64_t m) {
    return 0 <= x && x < m;
}

void ro_crt_add_vec(const int64_t *a, const int64_t *b, const int64_t *ms, size_t n, int64_t *out) {
    for (size_t i = 0; i < n; ++i) out[i] = ro_mod_pos(a[i] + b[i], ms[i]);
}

void ro_crt_mul_vec(const int64_t *a, const int64_t *b, const int64_t *ms, size_t n, int64_t *out) {
    for (size_t i = 0; i < n; ++i) out[i] = ro_mod_pos(a[i] * b[i], ms[i]);
}
