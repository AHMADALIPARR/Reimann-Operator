/* Pure matmul, C11/C21, no external libraries */
#include <stdint.h>
#include <stddef.h>


#define N 4
_Static_assert(N > 0, "dimension");

static inline size_t idx(size_t i, size_t j, size_t K) {
    return i * K + j;
}

void matmul(const int32_t *A, const int32_t *B, int32_t *C,
            size_t M, size_t K, size_t P) {
    for (size_t i = 0; i < M; ++i)
        for (size_t j = 0; j < P; ++j) {
            int32_t s = 0;
            for (size_t k = 0; k < K; ++k)
                s += A[idx(i,k,K)] * B[idx(k,j,P)];
            C[idx(i,j,P)] = s;
        }
}

#define TYPE_NAME(x) _Generic((x), int32_t: "i32", default: "other")
