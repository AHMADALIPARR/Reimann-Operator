#ifndef RED_BINARRAY_H
#define RED_BINARRAY_H
#include <stdint.h>
#include <stddef.h>

/* Little-endian semantic binary array header */
typedef struct {
    uint32_t magic;      /* 0x52454442 'REDB' */
    uint32_t version;    /* 1 */
    uint32_t op_id;      /* operator identifier */
    uint32_t rank;       /* 0=scalar, 1=vector, 2=matrix */
    uint32_t rows;
    uint32_t cols;
    uint32_t dtype;      /* 1=f64, 2=c128, 3=rational pair */
    uint32_t count;      /* number of elements */
} BinHeader;

#define MAGIC_REDB 0x52454442u
#define DTYPE_F64  1u
#define DTYPE_C128 2u
#define DTYPE_RAT  3u

int bin_encode_f64(const char *path, uint32_t op_id,
                   uint32_t rows, uint32_t cols,
                   const double *data, size_t n);
int bin_decode_header(const char *path, BinHeader *h);
int bin_decode_f64(const char *path, double *out, size_t maxn, size_t *n);

void red_jacobian(double C, double L, double gp, double J[4]);
void red_normalize(double a, double b, double *w, double Jnorm[4]);
void weighted_adjoint_residual(const double J[4], const double G[4], double res[4]);
void spectral_projectors(const double Jnorm[4], double Pplus[8], double Pminus[8]);
double sigma_min_2x2(const double M[4]);
double heat_trace(const double *d, const double *E, size_t n, double beta);
double truncation_bound(double beta, int N, double Z_half);

#endif
