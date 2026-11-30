/* SPDX-License-Identifier: AGPL-3.0-or-later
 * Integration driver: actual calls to existing Premidoral and RED operators.
 * No new mathematics. Prints numerical results from published implementations.
 */
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>

/* Premidoral (from research/premidoral/c/premidoral.h) */
typedef struct {
    uint64_t prime[64];
    uint64_t exp[64];
    size_t n;
} PMVec;
int pm_factor(uint64_t n, PMVec *out);
int pm_reconstruct(const PMVec *v, uint64_t *out);
double pm_energy(const PMVec *v);

/* RED arena (from research/red-functor/apd-64/arena.h) */
typedef struct { void *base; size_t size; } Arena;
typedef struct { void *ptr; size_t len; } Span;
int arena_resolve(const Arena *a, uint64_t off, uint64_t len, Span *out);

int main(void) {
    /* Premidoral: factor 360 and compute energy */
    PMVec v;
    if (pm_factor(360, &v) != 0) {
        fprintf(stderr, "pm_factor failed\n");
        return 1;
    }
    uint64_t recon = 0;
    if (pm_reconstruct(&v, &recon) != 0 || recon != 360) {
        fprintf(stderr, "pm_reconstruct failed: %llu\n", (unsigned long long)recon);
        return 1;
    }
    double e = pm_energy(&v);
    printf("PREMIDORAL_FACTORS=%zu\n", v.n);
    printf("PREMIDORAL_RECON=%llu\n", (unsigned long long)recon);
    printf("PREMIDORAL_ENERGY=%.10f\n", e);

    /* RED: resolve the published root spans */
    static const uint64_t P[] = {1398,2177,2350,2732,3140,3378,3560,3751,4031};
    Arena arena = {.base = NULL, .size = 5384};
    int valid = 0;
    for (size_t i = 0; i + 1 < sizeof(P)/sizeof(P[0]); i++) {
        Span s;
        if (arena_resolve(&arena, P[i], P[i+1]-P[i], &s)) valid++;
        else { fprintf(stderr, "RED root %zu invalid\n", i); return 1; }
    }
    printf("RED_RESOLVED_ROOTS=%d\n", valid);
    return 0;
}
