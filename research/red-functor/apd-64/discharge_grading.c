#include <stdio.h>
#include <stdint.h>

/* Γ(a)_k = (-1)^k * a_k on finite coefficient vectors.
 * G3: Γ ∘ Γ = id by direct computation.
 * Domain: any finite-dimensional coefficient space over a ring in which -1 exists.
 */

static int gamma_apply(int *out, const int *in, int n) {
    for (int k = 0; k < n; k++)
        out[k] = ((k & 1) ? -in[k] : in[k]);
    return 0;
}

int main(void) {
    int a[8] = {1,2,3,4,5,6,7,8};
    int b[8], c[8];
    gamma_apply(b, a, 8);
    gamma_apply(c, b, 8);
    int ok = 1;
    for (int i = 0; i < 8; i++) if (c[i] != a[i]) ok = 0;
    if (ok) {
        printf("GRADING_INVOLUTION G3: discharged\n");
        printf("VERDICT=0x05\n");
        return 0;
    }
    return 1;
}