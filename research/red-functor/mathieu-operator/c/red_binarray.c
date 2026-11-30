#include "red_binarray.h"
#include <stdio.h>
#include <string.h>
#include <math.h>
#include <complex.h>

int bin_encode_f64(const char *path, uint32_t op_id,
                   uint32_t rows, uint32_t cols,
                   const double *data, size_t n) {
    FILE *f = fopen(path, "wb");
    if (!f) return -1;
    BinHeader h = { MAGIC_REDB, 1, op_id, 2, rows, cols, DTYPE_F64, (uint32_t)n };
    if (fwrite(&h, sizeof(h), 1, f) != 1) { fclose(f); return -1; }
    if (fwrite(data, sizeof(double), n, f) != n) { fclose(f); return -1; }
    fclose(f);
    return 0;
}

int bin_decode_header(const char *path, BinHeader *h) {
    FILE *f = fopen(path, "rb");
    if (!f) return -1;
    if (fread(h, sizeof(*h), 1, f) != 1) { fclose(f); return -1; }
    fclose(f);
    return (h->magic == MAGIC_REDB) ? 0 : -1;
}

int bin_decode_f64(const char *path, double *out, size_t maxn, size_t *n) {
    FILE *f = fopen(path, "rb");
    if (!f) return -1;
    BinHeader h;
    if (fread(&h, sizeof(h), 1, f) != 1) { fclose(f); return -1; }
    if (h.magic != MAGIC_REDB || h.dtype != DTYPE_F64) { fclose(f); return -1; }
    size_t cnt = h.count;
    if (cnt > maxn) cnt = maxn;
    size_t got = fread(out, sizeof(double), cnt, f);
    fclose(f);
    if (n) *n = got;
    return (got == h.count) ? 0 : -1;
}

void red_jacobian(double C, double L, double gp, double J[4]) {
    /* Precondition: gp > 1 for oscillatory centers */
    J[0] = 0.0;
    J[1] = 1.0 / (C * gp);
    J[2] = (1.0 - gp) / L;
    J[3] = 0.0;
}

void red_normalize(double a, double b, double *w, double Jnorm[4]) {
    *w = sqrt(a * b);
    Jnorm[0] = 0.0;
    Jnorm[1] = a / *w;
    Jnorm[2] = -b / *w;
    Jnorm[3] = 0.0;
}

void weighted_adjoint_residual(const double J[4], const double G[4], double res[4]) {
    double JT[4] = { J[0], J[2], J[1], J[3] };
    double JTG[4], GJ[4];
    JTG[0] = JT[0]*G[0] + JT[1]*G[2];
    JTG[1] = JT[0]*G[1] + JT[1]*G[3];
    JTG[2] = JT[2]*G[0] + JT[3]*G[2];
    JTG[3] = JT[2]*G[1] + JT[3]*G[3];
    GJ[0] = G[0]*J[0] + G[1]*J[2];
    GJ[1] = G[0]*J[1] + G[1]*J[3];
    GJ[2] = G[2]*J[0] + G[3]*J[2];
    GJ[3] = G[2]*J[1] + G[3]*J[3];
    for (int i = 0; i < 4; i++) res[i] = JTG[i] + GJ[i];
}

void spectral_projectors(const double Jnorm[4], double Pplus[8], double Pminus[8]) {
    double complex B[4];
    B[0] = I * Jnorm[0];
    B[1] = I * Jnorm[1];
    B[2] = I * Jnorm[2];
    B[3] = I * Jnorm[3];
    double complex I2[4] = {1,0, 0,1};
    for (int i = 0; i < 4; i++) {
        double complex pp = (I2[i] + B[i]) / 2.0;
        double complex pm = (I2[i] - B[i]) / 2.0;
        Pplus[2*i]   = creal(pp);
        Pplus[2*i+1] = cimag(pp);
        Pminus[2*i]   = creal(pm);
        Pminus[2*i+1] = cimag(pm);
    }
}

double sigma_min_2x2(const double M[4]) {
    double a=M[0], b=M[1], c=M[2], d=M[3];
    double s1 = a*a + b*b + c*c + d*d;
    double s2 = (a*d - b*c)*(a*d - b*c);
    double disc = sqrt(fmax(0.0, s1*s1 - 4.0*s2));
    double lam1 = (s1 + disc)/2.0;
    double lam2 = (s1 - disc)/2.0;
    return sqrt(fmin(lam1, lam2));
}

double heat_trace(const double *d, const double *E, size_t n, double beta) {
    double z = 0.0;
    for (size_t i = 0; i < n; i++) z += d[i] * exp(-beta * E[i]);
    return z;
}

double truncation_bound(double beta, int N, double Z_half) {
    return exp(-beta * (N + 7.0/8.0) / 2.0) * Z_half;
}
