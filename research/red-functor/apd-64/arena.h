#ifndef APD64_ARENA_H
#define APD64_ARENA_H

#include <stdint.h>
#include <stddef.h>

typedef struct {
    const uint8_t *base;
    uint64_t size;
} Arena;

typedef struct {
    uint64_t offset;
    uint64_t length;
} Span;

/* Resolution contract: checked bounds only. */
int arena_resolve(const Arena *a, uint64_t offset, uint64_t length, Span *out);

#endif