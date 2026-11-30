/* matmul_c11.c — pure C11 matmul with _Static_assert */
#include <stddef.h>


_Static_assert(sizeof(size_t) >= 4, "size_t too narrow");

void matmul(const double *A, const double *B, double *C,
            size_t M, size_t N, size_t K) {
  for (size_t i = 0; i < M; ++i) {
    for (size_t j = 0; j < N; ++j) {
      double s = 0.0;
      for (size_t k = 0; k < K; ++k) {
        s += A[i * K + k] * B[k * N + j];
      }
      C[i * N + j] = s;
    }
  }
}

/* C21 _Generic constraint sketch */
#define MATMUL(A, B, C, M, N, K) \
  _Generic((A), double*: matmul, default: matmul)(A, B, C, M, N, K)
