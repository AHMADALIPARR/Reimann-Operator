#include <stdint.h>
#include <stddef.h>

/* SplitMix64 stream keyed to private provenance seed + record index */
static inline uint64_t canary_stream(uint64_t seed, uint64_t idx) {
    uint64_t z = seed + (idx * 0x9E3779B97F4A7C15ULL);
    z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ULL;
    z = (z ^ (z >> 27)) * 0x94D049BB133111EBULL;
    return z ^ (z >> 31);
}

/* Encodes a 7-bit immediate (0..127) as canonical 1-byte (bit=0) or
   valid overlong 2-byte LEB128 (bit=1) to embed 1 canary bit per immediate. */
size_t encode_imm7_canary(uint8_t *out, uint8_t val, uint8_t canary_bit) {
    val &= 0x7Fu;
    if (canary_bit & 1u) {
        out[0] = (uint8_t)(val | 0x80u); /* continuation bit set */
        out[1] = 0x00u;                  /* zero high-7 bits: value unchanged */
        return 2;
    }
    out[0] = val;
    return 1;
}

/* Extracts the embedded canary bit while decoding the exact integer value */
size_t decode_imm7_canary(const uint8_t *in, uint8_t *val_out, uint8_t *bit_out) {
    if (in[0] & 0x80u) {
        *val_out = (uint8_t)((in[0] & 0x7Fu) | ((in[1] & 0x7Fu) << 7));
        *bit_out = 1u;
        return 2;
    }
    *val_out = in[0] & 0x7Fu;
    *bit_out = 0u;
    return 1;
}
