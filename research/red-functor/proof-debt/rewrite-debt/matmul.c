#include <stdint.h>
#include <stddef.h>


#define N 4
_Static_assert(N > 0, "N must be positive");

void matmul(const int32_t A[N][N],
            const int32_t B[N][N],
            int32_t C[N][N]) {
  for (size_t i = 0; i < N; i++)
    for (size_t j = 0; j < N; j++) {
      int32_t acc = 0;
      for (size_t k = 0; k < N; k++)
        acc += A[i][k] * B[k][j];
      C[i][j] = acc;
    }
}

/* C21 _Generic dispatch on scalar type */
#define SCALE(x) _Generic((x), \
  int32_t: (x) * 1,           \
  int64_t: (x) * 1LL,         \
  default: (x))
