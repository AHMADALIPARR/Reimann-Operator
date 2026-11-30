#include <stdio.h>
#include <stdint.h>

/* Finite token involution ι(t) = 8 - t on {0..8}.
 * Independent of any BQN encoding.
 * Proves ι(ι(t)) = t and injectivity by exhaustive check.
 */

static int involution(int t) { return 8 - t; }

int main(void) {
    int ok = 1;
    for (int t = 0; t <= 8; t++) {
        int t2 = involution(involution(t));
        if (t2 != t) { ok = 0; break; }
    }
    /* Injectivity: distinct inputs map to distinct outputs */
    for (int a = 0; a <= 8 && ok; a++)
        for (int b = a+1; b <= 8; b++)
            if (involution(a) == involution(b)) ok = 0;

    if (ok) {
        printf("TOKEN_INVOLUTION: discharged (finite exhaustive)\n");
        printf("VERDICT=0x05\n"); /* INSTANCE_PROVED */
        return 0;
    }
    printf("TOKEN_INVOLUTION: failed\n");
    return 1;
}