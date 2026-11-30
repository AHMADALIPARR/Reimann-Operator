#include "arena.h"
#include <stdio.h>
#include <stdlib.h>

static const uint64_t P[] = {
    1398, 2177, 2350, 2732, 3140, 3378, 3560, 3751, 4031
};
static const size_t NP = sizeof(P)/sizeof(P[0]);

int main(void) {
    /* Load pinned blob would occur here; for the kernel we only check arithmetic. */
    Arena arena = { .base = NULL, .size = 5384 };
    int valid = 0;
    for (size_t i = 0; i + 1 < NP; i++) {
        Span s;
        uint64_t off = P[i];
        uint64_t len = P[i+1] - P[i];
        if (arena_resolve(&arena, off, len, &s)) {
            printf("ROOT %zu: offset=%llu length=%llu VALID\n",
                   i, (unsigned long long)off, (unsigned long long)len);
            valid++;
        } else {
            printf("ROOT %zu: INVALID\n", i);
            return 1;
        }
    }
    printf("RESOLVED_ROOTS=%d\n", valid);
    return 0;
}