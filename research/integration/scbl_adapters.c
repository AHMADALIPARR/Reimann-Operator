/* scbl_adapters.c -- Integration adapters A1-A7 (implementation).
 * SPDX-License-Identifier: AGPL-3.0-only
 * Copyright (C) 2026 AHMADALIPARR
 *
 * Every rule here is transcribed from an existing implementation;
 * see scbl_adapters.h for the source citation of each adapter.
 */
#include "scbl_adapters.h"
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* ------------------------------------------------------------------ */
/* A1 -- Canonical multiplicity vector.                                */
/* ------------------------------------------------------------------ */
int sc_vec_is_canonical(const sc_vec *v) {
    if (!v || v->n > SC_MAX_FACTORS) return 0;
    for (size_t i = 0; i < v->n; i++) {
        if (v->exp[i] == 0) return 0;
        if (i > 0 && v->prime[i] <= v->prime[i - 1]) return 0;
    }
    return 1;
}

static void sc_vec_sort_by_prime(sc_vec *v) {
    for (size_t i = 1; i < v->n; i++) {
        uint64_t p = v->prime[i], e = v->exp[i];
        size_t j = i;
        while (j > 0 && v->prime[j - 1] > p) {
            v->prime[j] = v->prime[j - 1];
            v->exp[j] = v->exp[j - 1];
            j--;
        }
        v->prime[j] = p;
        v->exp[j] = e;
    }
}

int sc_vec_canonicalize(const sc_vec *in, sc_vec *out) {
    if (!in || !out || in->n > SC_MAX_FACTORS) return 1;
    sc_vec t = *in;
    sc_vec_sort_by_prime(&t);
    size_t w = 0;
    for (size_t i = 0; i < t.n; i++) {
        if (t.exp[i] == 0) continue;
        if (w > 0 && t.prime[i] == out->prime[w - 1]) {
            uint64_t s = out->exp[w - 1] + t.exp[i];
            if (s < out->exp[w - 1]) return 1; /* u64 overflow */
            out->exp[w - 1] = s;
        } else {
            if (w >= SC_MAX_FACTORS) return 1;
            out->prime[w] = t.prime[i];
            out->exp[w] = t.exp[i];
            w++;
        }
    }
    out->n = w;
    return 0;
}

int sc_vec_fuse_canonical(const sc_vec *a, const sc_vec *b, sc_vec *out) {
    if (!a || !b || !out) return 1;
    if (a->n > SC_MAX_FACTORS || b->n > SC_MAX_FACTORS) return 1;
    /* Concatenate into scratch arrays (Fuse semantics: raw concat),
       then sort, merge equal primes and drop zero exponents. The
       scratch holds up to 128 entries; the merged form must fit 64. */
    uint64_t primes[SC_MAX_FACTORS * 2];
    uint64_t exps[SC_MAX_FACTORS * 2];
    size_t n = 0;
    for (size_t i = 0; i < a->n; i++) { primes[n] = a->prime[i]; exps[n] = a->exp[i]; n++; }
    for (size_t i = 0; i < b->n; i++) { primes[n] = b->prime[i]; exps[n] = b->exp[i]; n++; }
    for (size_t i = 1; i < n; i++) {
        uint64_t p = primes[i], e = exps[i];
        size_t j = i;
        while (j > 0 && primes[j - 1] > p) {
            primes[j] = primes[j - 1];
            exps[j] = exps[j - 1];
            j--;
        }
        primes[j] = p;
        exps[j] = e;
    }
    size_t w = 0;
    for (size_t i = 0; i < n; i++) {
        if (exps[i] == 0) continue;
        if (w > 0 && primes[i] == primes[w - 1]) {
            uint64_t s = exps[w - 1] + exps[i];
            if (s < exps[w - 1]) return 1; /* u64 overflow */
            exps[w - 1] = s;
        } else {
            if (w >= SC_MAX_FACTORS) return 1;
            primes[w] = primes[i];
            exps[w] = exps[i];
            w++;
        }
    }
    out->n = w;
    for (size_t i = 0; i < w; i++) {
        out->prime[i] = primes[i];
        out->exp[i] = exps[i];
    }
    return 0;
}

int sc_vec_reconstruct(const sc_vec *v, uint64_t *out) {
    if (!v || !out) return 1;
    uint64_t acc = 1;
    for (size_t i = 0; i < v->n; i++) {
        uint64_t base = v->prime[i];
        for (uint64_t k = 0; k < v->exp[i]; k++) {
            if (acc > UINT64_MAX / base) return 1;
            acc *= base;
        }
    }
    *out = acc;
    return 0;
}

double sc_vec_energy(const sc_vec *v) {
    double s = 0.0;
    if (!v) return 0.0;
    for (size_t i = 0; i < v->n; i++)
        s += (double)v->exp[i] * log((double)v->prime[i]);
    return s;
}

uint64_t sc_vec_total_occ(const sc_vec *v) {
    uint64_t s = 0;
    if (!v) return 0;
    for (size_t i = 0; i < v->n; i++) s += v->exp[i];
    return s;
}

/* ------------------------------------------------------------------ */
/* A2 -- Embed result and error-channel interchange.                  */
/* ------------------------------------------------------------------ */
uint64_t sc_cutoff(int l) {
    if (l < 0 || l > 63) return 0;
    return 1ULL << (63 - l);
}

int sc_admissible(int l, const sc_vec *v) {
    if (!v || l < 0 || l > 63) return 0;
    uint64_t c = sc_cutoff(l);
    for (size_t i = 0; i < v->n; i++)
        if (v->exp[i] > c) return 0;
    return 1;
}

sc_embed_result sc_embed(int l, const sc_vec *v) {
    sc_embed_result r;
    r.ok = 0;
    memset(&r.v, 0, sizeof r.v);
    if (!v || l < 0 || l >= 63) return r; /* no layer l+1 exists at 63 */
    if (sc_admissible(l + 1, v)) {
        r.ok = 1;
        r.v = *v;
    }
    return r;
}

int sc_embed_c(int l, const sc_vec *v, sc_vec *out) {
    sc_embed_result r = sc_embed(l, v);
    if (r.ok && out) *out = r.v;
    return r.ok;
}

/* ------------------------------------------------------------------ */
/* A3 -- REDB / KSB+ binary representation compatibility.             */
/* ------------------------------------------------------------------ */
static void put_u32le(uint8_t *b, uint32_t v) {
    b[0] = (uint8_t)(v & 0xFFu);
    b[1] = (uint8_t)((v >> 8) & 0xFFu);
    b[2] = (uint8_t)((v >> 16) & 0xFFu);
    b[3] = (uint8_t)((v >> 24) & 0xFFu);
}

static uint32_t get_u32le(const uint8_t *b) {
    return (uint32_t)b[0] | ((uint32_t)b[1] << 8) |
           ((uint32_t)b[2] << 16) | ((uint32_t)b[3] << 24);
}

static void put_u64le(uint8_t *b, uint64_t v) {
    for (int i = 0; i < 8; i++) b[i] = (uint8_t)((v >> (8 * i)) & 0xFFu);
}

static uint64_t get_u64le(const uint8_t *b) {
    uint64_t v = 0;
    for (int i = 0; i < 8; i++) v |= (uint64_t)b[i] << (8 * i);
    return v;
}

static void put_f64le(uint8_t *b, double d) {
    uint64_t u;
    memcpy(&u, &d, sizeof u);
    put_u64le(b, u);
}

static double get_f64le(const uint8_t *b) {
    uint64_t u = get_u64le(b);
    double d;
    memcpy(&d, &u, sizeof d);
    return d;
}

static uint32_t sc_redb_rank(uint32_t rows, uint32_t cols) {
    if (rows == 1 && cols == 1) return 0;
    if (rows == 1 || cols == 1) return 1;
    return 2;
}

int sc_redb_write_f64(const char *path, uint32_t op_id,
                      uint32_t rows, uint32_t cols,
                      const double *data, size_t n) {
    FILE *f = fopen(path, "wb");
    if (!f) return -1;
    uint8_t h[32];
    put_u32le(h + 0, SC_REDB_MAGIC);
    put_u32le(h + 4, SC_REDB_VERSION);
    put_u32le(h + 8, op_id);
    put_u32le(h + 12, sc_redb_rank(rows, cols));
    put_u32le(h + 16, rows);
    put_u32le(h + 20, cols);
    put_u32le(h + 24, SC_DTYPE_F64);
    put_u32le(h + 28, (uint32_t)n);
    if (fwrite(h, 1, 32, f) != 32) { fclose(f); return -1; }
    for (size_t i = 0; i < n; i++) {
        uint8_t b[8];
        put_f64le(b, data[i]);
        if (fwrite(b, 1, 8, f) != 8) { fclose(f); return -1; }
    }
    fclose(f);
    return 0;
}

int sc_redb_write_multvec(const char *path, uint32_t op_id, const sc_vec *v) {
    if (!v) return -1;
    FILE *f = fopen(path, "wb");
    if (!f) return -1;
    uint8_t h[32];
    put_u32le(h + 0, SC_REDB_MAGIC);
    put_u32le(h + 4, SC_REDB_VERSION);
    put_u32le(h + 8, op_id);
    put_u32le(h + 12, 2);
    put_u32le(h + 16, (uint32_t)v->n);
    put_u32le(h + 20, 2);
    put_u32le(h + 24, SC_DTYPE_RAT);
    put_u32le(h + 28, (uint32_t)(2 * v->n));
    if (fwrite(h, 1, 32, f) != 32) { fclose(f); return -1; }
    for (size_t i = 0; i < v->n; i++) {
        uint8_t b[16];
        put_u64le(b + 0, v->prime[i]);
        put_u64le(b + 8, v->exp[i]);
        if (fwrite(b, 1, 16, f) != 16) { fclose(f); return -1; }
    }
    fclose(f);
    return 0;
}

int sc_redb_read_header(const char *path, sc_redb_header *h) {
    if (!h) return -1;
    FILE *f = fopen(path, "rb");
    if (!f) return -1;
    uint8_t b[32];
    if (fread(b, 1, 32, f) != 32) { fclose(f); return -1; }
    fclose(f);
    h->magic = get_u32le(b + 0);
    h->version = get_u32le(b + 4);
    h->op_id = get_u32le(b + 8);
    h->rank = get_u32le(b + 12);
    h->rows = get_u32le(b + 16);
    h->cols = get_u32le(b + 20);
    h->dtype = get_u32le(b + 24);
    h->count = get_u32le(b + 28);
    if (h->magic != SC_REDB_MAGIC || h->version != SC_REDB_VERSION) return -1;
    return 0;
}

int sc_redb_read_f64(const char *path, double *out, size_t maxn, size_t *n) {
    sc_redb_header h;
    if (sc_redb_read_header(path, &h) != 0) return -1;
    if (h.dtype != SC_DTYPE_F64) return -1;
    /* Shape is derived from rows/cols/count, never from rank alone
       (the production writer hardcodes rank=2). */
    size_t expect;
    if (h.rank == 0) expect = 1;
    else if (h.rank == 1) expect = h.rows == 1 ? h.cols : h.rows;
    else expect = (size_t)h.rows * (size_t)h.cols;
    if (h.count != expect) return -1;
    if (h.count > maxn) return -1;
    FILE *f = fopen(path, "rb");
    if (!f) return -1;
    if (fseek(f, 32, SEEK_SET) != 0) { fclose(f); return -1; }
    size_t got = 0;
    for (size_t i = 0; i < h.count; i++) {
        uint8_t b[8];
        if (fread(b, 1, 8, f) != 8) break;
        out[i] = get_f64le(b);
        got++;
    }
    fclose(f);
    if (n) *n = got;
    return (got == h.count) ? 0 : -1;
}

int sc_redb_read_multvec(const char *path, sc_vec *out) {
    sc_redb_header h;
    if (!out) return -1;
    if (sc_redb_read_header(path, &h) != 0) return -1;
    if (h.dtype != SC_DTYPE_RAT || h.cols != 2 || h.count != 2 * h.rows) return -1;
    if (h.rows > SC_MAX_FACTORS) return -1;
    FILE *f = fopen(path, "rb");
    if (!f) return -1;
    if (fseek(f, 32, SEEK_SET) != 0) { fclose(f); return -1; }
    out->n = h.rows;
    for (size_t i = 0; i < h.rows; i++) {
        uint8_t b[16];
        if (fread(b, 1, 16, f) != 16) { fclose(f); return -1; }
        out->prime[i] = get_u64le(b + 0);
        out->exp[i] = get_u64le(b + 8);
    }
    fclose(f);
    return 0;
}

/* CRC-32/ISO-HDLC: poly 0xEDB88320, reflected, init/final 0xFFFFFFFF.
   Same recurrence as binary.k crcbyte/CRCT/crc32. */
static uint32_t sc_crc_table[256];
static int sc_crc_table_ready = 0;

static void sc_crc_table_init(void) {
    const uint32_t poly = 3988292384u; /* 0xEDB88320 */
    for (uint32_t i = 0; i < 256; i++) {
        uint32_t c = i;
        for (int k = 0; k < 8; k++)
            c = (c & 1u) ? (c >> 1) ^ poly : (c >> 1);
        sc_crc_table[i] = c;
    }
    sc_crc_table_ready = 1;
}

uint32_t sc_crc32_iso_hdlc(const uint8_t *data, size_t n) {
    if (!sc_crc_table_ready) sc_crc_table_init();
    uint32_t c = 0xFFFFFFFFu;
    for (size_t i = 0; i < n; i++)
        c = (c >> 8) ^ sc_crc_table[(c ^ data[i]) & 0xFFu];
    return c ^ 0xFFFFFFFFu;
}

#define SC_KSB_MAXPAY 16777216u
#define SC_KSB_HLEN 20u

static void put_u16be(uint8_t *b, uint16_t v) {
    b[0] = (uint8_t)((v >> 8) & 0xFFu);
    b[1] = (uint8_t)(v & 0xFFu);
}

static uint16_t get_u16be(const uint8_t *b) {
    return (uint16_t)(((uint16_t)b[0] << 8) | (uint16_t)b[1]);
}

static void put_u32be(uint8_t *b, uint32_t v) {
    b[0] = (uint8_t)((v >> 24) & 0xFFu);
    b[1] = (uint8_t)((v >> 16) & 0xFFu);
    b[2] = (uint8_t)((v >> 8) & 0xFFu);
    b[3] = (uint8_t)(v & 0xFFu);
}

static uint32_t get_u32be(const uint8_t *b) {
    return ((uint32_t)b[0] << 24) | ((uint32_t)b[1] << 16) |
           ((uint32_t)b[2] << 8) | (uint32_t)b[3];
}

int sc_ksb_write(const char *path, const uint8_t *payload, size_t n) {
    if (n > SC_KSB_MAXPAY) return -1;
    FILE *f = fopen(path, "wb");
    if (!f) return -1;
    uint8_t h[20];
    memcpy(h + 0, "KSB+", 4);
    put_u16be(h + 4, 1);
    put_u16be(h + 6, 20);
    put_u16be(h + 8, 0);
    put_u16be(h + 10, 0);
    put_u32be(h + 12, (uint32_t)n);
    put_u32be(h + 16, sc_crc32_iso_hdlc(payload, n));
    if (fwrite(h, 1, 20, f) != 20) { fclose(f); return -1; }
    if (n > 0 && fwrite(payload, 1, n, f) != n) { fclose(f); return -1; }
    fclose(f);
    return 0;
}

int sc_ksb_read(const char *path, uint8_t *out, size_t maxn, size_t *n) {
    FILE *f = fopen(path, "rb");
    if (!f) return -1;
    if (fseek(f, 0, SEEK_END) != 0) { fclose(f); return -1; }
    long sz = ftell(f);
    if (sz < 20) { fclose(f); return -1; }
    if (fseek(f, 0, SEEK_SET) != 0) { fclose(f); return -1; }
    uint8_t h[20];
    if (fread(h, 1, 20, f) != 20) { fclose(f); return -1; }
    if (memcmp(h, "KSB+", 4) != 0) { fclose(f); return -1; }
    uint16_t ver = get_u16be(h + 4);
    uint16_t hln = get_u16be(h + 6);
    uint16_t fl = get_u16be(h + 8);
    uint16_t rs = get_u16be(h + 10);
    uint32_t plen = get_u32be(h + 12);
    uint32_t crc = get_u32be(h + 16);
    if (ver != 1 || hln != 20 || fl != 0 || rs != 0) { fclose(f); return -1; }
    if (plen > SC_KSB_MAXPAY) { fclose(f); return -1; }
    if ((long)(20u + plen) > sz) { fclose(f); return -1; } /* truncated */
    if ((long)(20u + plen) < sz) { fclose(f); return -1; } /* trailing */
    if (plen > maxn) { fclose(f); return -1; }
    if (plen > 0 && fread(out, 1, plen, f) != plen) { fclose(f); return -1; }
    fclose(f);
    if (sc_crc32_iso_hdlc(out, plen) != crc) return -1; /* checksum */
    if (n) *n = plen;
    return 0;
}

int sc_redb_payload_to_ksb(const char *redb_path, const char *ksb_path) {
    sc_redb_header h;
    if (sc_redb_read_header(redb_path, &h) != 0) return -1;
    /* f64: 8 bytes/element. c128: 16 bytes/complex element (re,im).
       RAT: 16 bytes/(prime,exp) pair. Count is element count. */
    size_t elem = (h.dtype == SC_DTYPE_F64) ? 8u : 16u;
    size_t bytes = (size_t)h.count * elem;
    if (bytes > SC_KSB_MAXPAY) return -1;
    FILE *f = fopen(redb_path, "rb");
    if (!f) return -1;
    if (fseek(f, 32, SEEK_SET) != 0) { fclose(f); return -1; }
    uint8_t *buf = (uint8_t *)malloc(bytes ? bytes : 1);
    if (!buf) { fclose(f); return -1; }
    int rc = -1;
    if (fread(buf, 1, bytes, f) == bytes) rc = sc_ksb_write(ksb_path, buf, bytes);
    free(buf);
    fclose(f);
    return rc;
}

int sc_ksb_payload_to_redb(const char *ksb_path, const char *redb_path,
                           uint32_t op_id, uint32_t rows, uint32_t cols) {
    size_t maxn = (size_t)rows * (size_t)cols;
    double *buf = (double *)malloc(sizeof(double) * (maxn ? maxn : 1));
    if (!buf) return -1;
    uint8_t *raw = (uint8_t *)malloc(sizeof(double) * (maxn ? maxn : 1));
    if (!raw) { free(buf); return -1; }
    size_t n = 0;
    int rc = sc_ksb_read(ksb_path, raw, sizeof(double) * maxn, &n);
    if (rc == 0) {
        if (n != sizeof(double) * maxn) rc = -1;
        else {
            for (size_t i = 0; i < maxn; i++) buf[i] = get_f64le(raw + 8 * i);
            rc = sc_redb_write_f64(redb_path, op_id, rows, cols, buf, maxn);
        }
    }
    free(buf);
    free(raw);
    return rc;
}

/* ------------------------------------------------------------------ */
/* A4 -- Matrix layout, complex representation, native ABI.           */
/* ------------------------------------------------------------------ */
void sc_interleaved_to_split(const double *inter, size_t n,
                             double *re, double *im) {
    for (size_t i = 0; i < n; i++)
        for (size_t j = 0; j < n; j++) {
            size_t k = 2 * (i * n + j);
            re[i * n + j] = inter[k];
            im[i * n + j] = inter[k + 1];
        }
}

void sc_split_to_flat(const double *re, const double *im, size_t n,
                      sc_cplx *flat) {
    for (size_t i = 0; i < n * n; i++) {
        flat[i].re = re[i];
        flat[i].im = im[i];
    }
}

void sc_flat_to_interleaved(const sc_cplx *flat, size_t n, double *inter) {
    for (size_t i = 0; i < n * n; i++) {
        inter[2 * i] = flat[i].re;
        inter[2 * i + 1] = flat[i].im;
    }
}

int sc_abi_host_ok(void) {
    if (sizeof(void *) != 8 || sizeof(double) != 8) return 0;
    uint32_t probe = 1;
    return (*(uint8_t *)&probe) == 1; /* little-endian */
}

int sc_is_hermitian(const double *re, const double *im, size_t n, double tol) {
    for (size_t i = 0; i < n; i++)
        for (size_t j = 0; j < n; j++) {
            double dr = re[i * n + j] - re[j * n + i];
            double di = im[i * n + j] + im[j * n + i];
            double m = fmax(1.0, fmax(fabs(re[i * n + j]), fabs(im[i * n + j])));
            if (fabs(dr) > tol * m || fabs(di) > tol * m) return 0;
            if (i == j && fabs(im[i * n + i]) > tol * m) return 0;
        }
    return 1;
}

/* ------------------------------------------------------------------ */
/* A5 -- Approximation vs certified-result interchange.               */
/* ------------------------------------------------------------------ */
sc_sigma_result sc_sigma_from_bqn(double v) {
    sc_sigma_result r;
    r.value = v;
    r.certified = 0;
    r.method = "BQN-inverse-iteration-approx";
    return r;
}

sc_sigma_result sc_sigma_from_exact2x2(double v) {
    sc_sigma_result r;
    r.value = v;
    r.certified = 1;
    r.method = "closed-form-2x2-exact";
    return r;
}

int sc_sigma_compare(double approx, double exact, double tol, double *err_out) {
    double e = fabs(approx - exact);
    if (err_out) *err_out = e;
    return (e <= tol) ? 0 : 1;
}

/* ------------------------------------------------------------------ */
/* A6 -- Premidoral / surface-code interface binding.                 */
/* d_l = ceil(log2(64 - l)) + 3, preserved exactly. Integer form:     */
/* for m = 64 - l in [1,64], ceil_log2(m) = 0 if m==1 else the        */
/* position of the highest set bit (m-1), i.e. 64 - clz(m-1) - 1.     */
/* ------------------------------------------------------------------ */
static int sc_ceil_log2_u64(uint64_t m) {
    if (m <= 1) return 0;
    uint64_t t = m - 1;
    int c = 0;
    while (t > 0) { t >>= 1; c++; }
    return c;
}

int sc_layer_distance(int l) {
    if (l < 0 || l > 63) return -1;
    return sc_ceil_log2_u64((uint64_t)(64 - l)) + 3;
}

int sc_layer_supported(int l) {
    int d = sc_layer_distance(l);
    if (d < 0) return 0;
    return (d % 2 == 1) && d >= 3 && d <= 15;
}

int sc_layer_unsupported_count(void) {
    int c = 0;
    for (int l = 0; l < 64; l++)
        if (!sc_layer_supported(l)) c++;
    return c;
}

/* ------------------------------------------------------------------ */
/* A7 -- Backend-specific numerical precision handling.               */
/* ------------------------------------------------------------------ */
int sc_near(double a, double b, double tol) {
    double m = fmax(1.0, fmax(fabs(a), fabs(b)));
    return fabs(a - b) <= tol * m;
}

int sc_near_str(double a, const char *s, double tol) {
    if (!s) return 0;
    char *end = NULL;
    double b = strtod(s, &end);
    if (end == s || *end != '\0') return 0;
    return sc_near(a, b, tol);
}
