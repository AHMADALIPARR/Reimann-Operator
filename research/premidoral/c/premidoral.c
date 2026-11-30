/* premidoral.c — Multiplicity Functor Spine (Workstream D).
 * SPDX-License-Identifier: AGPL-3.0-only
 * Copyright (C) 2026 AHMADALIPARR
 *
 * Implements: prime factorisation (multiplicity functor), logarithmic
 * energy and spiral (Part II), prime Fock operators (Part V), the
 * 64-layer spine with restricted embeddings (Part IV), the boundary
 * encoder/decoder (Part VII), and canonical REDB binary-array
 * serialisation (Part VIII). No Python anywhere in this file.
 */
#include "premidoral.h"
#include <math.h>
#include <stdio.h>
#include <string.h>

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

/* ---------- helpers ---------- */
static int is_prime_u64(uint64_t n) {
    if (n < 2) return 0;
    if (n == 2) return 1;
    if ((n & 1u) == 0) return 0;
    for (uint64_t d = 3; d * d <= n; d += 2) {
        if (n % d == 0) return 0;
    }
    return 1;
}

/* ---------- factorisation / reconstruction ---------- */
int pm_factor(uint64_t n, PMVec *out) {
    if (!out) return 1;
    out->n = 0;
    if (n == 0) return 1;
    if (n == 1) return 0; /* empty vector */
    uint64_t m = n;
    for (uint64_t p = 2; p * p <= m; p++) {
        if (!is_prime_u64(p)) continue;
        if (m % p != 0) continue;
        uint64_t e = 0;
        while (m % p == 0) { m /= p; e++; }
        if (out->n >= PM_MAX_FACTORS) return 1;
        out->prime[out->n] = p;
        out->exp[out->n] = e;
        out->n++;
    }
    if (m > 1) {
        if (out->n >= PM_MAX_FACTORS) return 1;
        out->prime[out->n] = m;
        out->exp[out->n] = 1;
        out->n++;
    }
    return 0;
}

int pm_reconstruct(const PMVec *v, uint64_t *out) {
    if (!v || !out) return 1;
    __uint128_t acc = 1;
    for (size_t i = 0; i < v->n; i++) {
        __uint128_t pw = 1;
        for (uint64_t k = 0; k < v->exp[i]; k++) {
            pw *= v->prime[i];
            if (pw > ( (__uint128_t)UINT64_MAX)) return 1;
        }
        acc *= pw;
        if (acc > (__uint128_t)UINT64_MAX) return 1;
    }
    *out = (uint64_t)acc;
    return 0;
}

double pm_energy(const PMVec *v) {
    double s = 0.0;
    for (size_t i = 0; i < v->n; i++) {
        s += (double)v->exp[i] * log((double)v->prime[i]);
    }
    return s;
}

PMCplx pm_psi(double alpha, double kappa, const PMVec *v) {
    double e = pm_energy(v);
    double m = exp(alpha * e);
    double th = kappa * e;
    PMCplx z; z.re = m * cos(th); z.im = m * sin(th);
    return z;
}

PMCplx pm_phi(double alpha, double kappa, double r0, const PMVec *v) {
    PMCplx z = pm_psi(alpha, kappa, v);
    z.re *= r0; z.im *= r0;
    return z;
}

double pm_theta(double kappa, const PMVec *v) {
    return kappa * pm_energy(v);
}

double pm_logmag(double alpha, const PMVec *v) {
    return alpha * pm_energy(v);
}

double pm_wrap_phase(double theta) {
    double two_pi = 2.0 * M_PI;
    double w = fmod(theta + M_PI, two_pi);
    if (w < 0) w += two_pi;
    return w - M_PI;
}

/* ---------- Fock operators ---------- */
uint64_t pm_occ(uint64_t p, const PMVec *v) {
    for (size_t i = 0; i < v->n; i++) {
        if (v->prime[i] == p) return v->exp[i];
    }
    return 0;
}

uint64_t pm_total_occ(const PMVec *v) {
    uint64_t s = 0;
    for (size_t i = 0; i < v->n; i++) s += v->exp[i];
    return s;
}

int pm_q_preserved(const PMVec *before, const PMVec *after) {
    return pm_total_occ(before) == pm_total_occ(after);
}

/* ---------- 64-layer spine ---------- */
int pm_layer_valid(int l) {
    return (l >= 0) && (l < 64);
}

uint64_t pm_cutoff(int l) {
    if (l < 0 || l >= 64) return 0;
    return (uint64_t)1 << (63 - l);
}

int pm_admissible(int l, const PMVec *v) {
    if (!pm_layer_valid(l)) return 0;
    uint64_t c = pm_cutoff(l);
    for (size_t i = 0; i < v->n; i++) {
        if (v->exp[i] > c) return 0;
    }
    return 1;
}

int pm_embed(int l, const PMVec *v, PMVec *out) {
    if (!pm_layer_valid(l) || !pm_layer_valid(l + 1)) return 0;
    if (!pm_admissible(l + 1, v)) return 0; /* restricted: do not truncate */
    *out = *v;
    return 1;
}

int pm_fuse(const PMVec *a, const PMVec *b, PMVec *out) {
    if (a->n + b->n > PM_MAX_FACTORS) return 1;
    *out = *a;
    for (size_t i = 0; i < b->n; i++) {
        out->prime[out->n] = b->prime[i];
        out->exp[out->n] = b->exp[i];
        out->n++;
    }
    return 0;
}

/* ---------- boundary encode/decode ---------- */
int pm_boundary_encode(const PMVec *v, PMVec *out) {
    if (!v || !out) return 1;
    *out = *v; /* lossless sparse code: the vector itself */
    return 0;
}

int pm_boundary_decode(const PMVec *c, PMVec *out) {
    if (!c || !out) return 1;
    *out = *c;
    return 0;
}

/* ---------- binary arrays (REDB, little-endian, no padding) ---------- */
static void put_u32le(uint8_t *p, uint32_t x) {
    p[0] = (uint8_t)(x & 0xff);
    p[1] = (uint8_t)((x >> 8) & 0xff);
    p[2] = (uint8_t)((x >> 16) & 0xff);
    p[3] = (uint8_t)((x >> 24) & 0xff);
}
static uint32_t get_u32le(const uint8_t *p) {
    return (uint32_t)p[0] | ((uint32_t)p[1] << 8) |
           ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
}

static int write_header(FILE *f, uint32_t op_id, uint32_t rank,
                        uint32_t rows, uint32_t cols, uint32_t dtype,
                        uint32_t count) {
    uint8_t h[32];
    put_u32le(h + 0, PM_MAGIC_REDB);
    put_u32le(h + 4, 1u);
    put_u32le(h + 8, op_id);
    put_u32le(h + 12, rank);
    put_u32le(h + 16, rows);
    put_u32le(h + 20, cols);
    put_u32le(h + 24, dtype);
    put_u32le(h + 28, count);
    return fwrite(h, 1, 32, f) == 32 ? 0 : 1;
}

static int read_header(FILE *f, PMBinHeader *h) {
    uint8_t b[32];
    if (fread(b, 1, 32, f) != 32) return 1;
    h->magic   = get_u32le(b + 0);
    h->version = get_u32le(b + 4);
    h->op_id   = get_u32le(b + 8);
    h->rank    = get_u32le(b + 12);
    h->rows    = get_u32le(b + 16);
    h->cols    = get_u32le(b + 20);
    h->dtype   = get_u32le(b + 24);
    h->count   = get_u32le(b + 28);
    if (h->magic != PM_MAGIC_REDB) return 1;
    return 0;
}

int pm_bin_decode_header(const char *path, PMBinHeader *h) {
    FILE *f = fopen(path, "rb");
    if (!f) return 1;
    int rc = read_header(f, h);
    fclose(f);
    return rc;
}

/* Multiplicity vector as rational pairs (prime, exp), dtype RAT.
   Stored as 2*n uint64 little-endian values after the header. */
int pm_bin_encode_multvec(const char *path, const PMVec *v) {
    FILE *f = fopen(path, "wb");
    if (!f) return 1;
    int rc = write_header(f, PM_OP_MULT_VEC, 1, (uint32_t)v->n, 2,
                          PM_DTYPE_RAT, (uint32_t)(2 * v->n));
    if (rc) { fclose(f); return 1; }
    for (size_t i = 0; i < v->n; i++) {
        uint64_t pair[2] = { v->prime[i], v->exp[i] };
        if (fwrite(pair, sizeof(uint64_t), 2, f) != 2) { fclose(f); return 1; }
    }
    fclose(f);
    return 0;
}

int pm_bin_decode_multvec(const char *path, PMVec *out) {
    FILE *f = fopen(path, "rb");
    if (!f) return 1;
    PMBinHeader h;
    if (read_header(f, &h)) { fclose(f); return 1; }
    if (h.op_id != PM_OP_MULT_VEC || h.dtype != PM_DTYPE_RAT) { fclose(f); return 1; }
    if (h.rows > PM_MAX_FACTORS) { fclose(f); return 1; }
    out->n = h.rows;
    for (size_t i = 0; i < out->n; i++) {
        uint64_t pair[2];
        if (fread(pair, sizeof(uint64_t), 2, f) != 2) { fclose(f); return 1; }
        out->prime[i] = pair[0];
        out->exp[i] = pair[1];
    }
    fclose(f);
    return 0;
}

/* Spiral coordinates as c128 (re, im) doubles, dtype C128. */
int pm_bin_encode_spiral(const char *path, const PMCplx *z, size_t n) {
    FILE *f = fopen(path, "wb");
    if (!f) return 1;
    int rc = write_header(f, PM_OP_SPIRAL, 1, (uint32_t)n, 2,
                          PM_DTYPE_C128, (uint32_t)(2 * n));
    if (rc) { fclose(f); return 1; }
    for (size_t i = 0; i < n; i++) {
        double pair[2] = { z[i].re, z[i].im };
        if (fwrite(pair, sizeof(double), 2, f) != 2) { fclose(f); return 1; }
    }
    fclose(f);
    return 0;
}

/* T_spiral(t) 2x2 as f64, dtype F64. */
int pm_bin_encode_tspiral(const char *path, double alpha, double kappa, double t) {
    double s = exp(alpha * t);
    double co = cos(kappa * t), si = sin(kappa * t);
    double m[4] = { s * co, -(s * si), s * si, s * co };
    FILE *f = fopen(path, "wb");
    if (!f) return 1;
    int rc = write_header(f, PM_OP_TSPIRAL, 2, 2, 2, PM_DTYPE_F64, 4);
    if (rc) { fclose(f); return 1; }
    if (fwrite(m, sizeof(double), 4, f) != 4) { fclose(f); return 1; }
    fclose(f);
    return 0;
}
