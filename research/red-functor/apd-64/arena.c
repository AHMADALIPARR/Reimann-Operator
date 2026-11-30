#include "arena.h"

int arena_resolve(const Arena *a, uint64_t offset, uint64_t length, Span *out) {
    if (!a || !out) return 0;
    if (offset > a->size) return 0;
    if (length > a->size - offset) return 0;
    out->offset = offset;
    out->length = length;
    return 1;
}