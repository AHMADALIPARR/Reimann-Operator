#include <stdint.h>
#include <stddef.h>
#include <string.h>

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

/* ------------------------------------------------------------------ */
/* IEEE-754 quiet-NaN payload carrier                                  */
/*                                                                     */
/* A quiet NaN carries an arbitrary payload in its mantissa. The       */
/* payload is invisible to value semantics (the value is still NaN)    */
/* and survives bit-level transport, so it holds provenance / canary    */
/* bits alongside the LEB128 carrier above.                            */
/*                                                                     */
/* double (64-bit): exponent 0x7FF, quiet bit = mantissa bit 51,       */
/*   payload = mantissa bits 50..0 (51 bits).                          */
/* float  (32-bit): exponent 0xFF, quiet bit = mantissa bit 22,        */
/*   payload = mantissa bits 21..0 (22 bits).                          */
/*                                                                     */
/* Payloads survive memcpy / bit transport. IEEE-754 arithmetic on a   */
/* quiet NaN is NOT required to preserve the payload, so treat this    */
/* as a bit-level channel, not an arithmetic value.                    */
/* ------------------------------------------------------------------ */

#define CANARY_NAN64_PAYLOAD_MASK 0x0007FFFFFFFFFFFFULL /* 51 bits */
#define CANARY_NAN32_PAYLOAD_MASK 0x003FFFFFU          /* 22 bits */

/* Builds the 64-bit pattern of a positive quiet NaN (double) whose
   payload is the low 51 bits of `payload`. */
static inline uint64_t canary_nan64_encode(uint64_t payload) {
    return 0x7FF8000000000000ULL | (payload & CANARY_NAN64_PAYLOAD_MASK);
}

/* Returns 1 if `bits` is a quiet NaN (double): exponent all ones and
   the quiet bit set. The quiet bit being set excludes Inf, since Inf
   has a zero mantissa. */
static inline int canary_nan64_is_quiet(uint64_t bits) {
    return ((bits & 0x7FF0000000000000ULL) == 0x7FF0000000000000ULL) &&
           ((bits & 0x0008000000000000ULL) != 0);
}

/* Returns 1 and stores the 51-bit payload if `bits` is a quiet NaN
   (double); returns 0 and leaves *payload_out untouched otherwise. */
static inline int canary_nan64_decode(uint64_t bits, uint64_t *payload_out) {
    if (!canary_nan64_is_quiet(bits)) return 0;
    *payload_out = bits & CANARY_NAN64_PAYLOAD_MASK;
    return 1;
}

/* Bit-exact conversion between a double and its 64-bit pattern. */
static inline double canary_nan64_as_double(uint64_t bits) {
    double d;
    memcpy(&d, &bits, sizeof d);
    return d;
}

static inline uint64_t canary_nan64_as_bits(double d) {
    uint64_t bits;
    memcpy(&bits, &d, sizeof bits);
    return bits;
}

/* Builds a quiet NaN (double) whose payload is the low `nbits` of the
   canary stream for (seed, idx). nbits is clamped to 51. */
static inline uint64_t canary_nan64_from_stream(uint64_t seed, uint64_t idx, unsigned nbits) {
    uint64_t payload;
    if (nbits > 51u) nbits = 51u;
    payload = canary_stream(seed, idx);
    if (nbits < 64u) payload &= ((nbits == 0u) ? 0ULL : ((1ULL << nbits) - 1ULL));
    return canary_nan64_encode(payload);
}

/* Builds the 32-bit pattern of a positive quiet NaN (float) whose
   payload is the low 22 bits of `payload`. */
static inline uint32_t canary_nan32_encode(uint32_t payload) {
    return 0x7FC00000U | (payload & CANARY_NAN32_PAYLOAD_MASK);
}

/* Returns 1 if `bits` is a quiet NaN (float): exponent all ones and
   the quiet bit set. */
static inline int canary_nan32_is_quiet(uint32_t bits) {
    return ((bits & 0x7F800000U) == 0x7F800000U) &&
           ((bits & 0x00400000U) != 0);
}

/* Returns 1 and stores the 22-bit payload if `bits` is a quiet NaN
   (float); returns 0 and leaves *payload_out untouched otherwise. */
static inline int canary_nan32_decode(uint32_t bits, uint32_t *payload_out) {
    if (!canary_nan32_is_quiet(bits)) return 0;
    *payload_out = bits & CANARY_NAN32_PAYLOAD_MASK;
    return 1;
}

/* Bit-exact conversion between a float and its 32-bit pattern. */
static inline float canary_nan32_as_float(uint32_t bits) {
    float f;
    memcpy(&f, &bits, sizeof f);
    return f;
}

static inline uint32_t canary_nan32_as_bits(float f) {
    uint32_t bits;
    memcpy(&bits, &f, sizeof bits);
    return bits;
}

/* Builds a quiet NaN (float) whose payload is the low `nbits` of the
   canary stream for (seed, idx). nbits is clamped to 22. */
static inline uint32_t canary_nan32_from_stream(uint64_t seed, uint64_t idx, unsigned nbits) {
    uint64_t payload;
    if (nbits > 22u) nbits = 22u;
    payload = canary_stream(seed, idx);
    if (nbits < 64u) payload &= ((nbits == 0u) ? 0ULL : ((1ULL << nbits) - 1ULL));
    return canary_nan32_encode((uint32_t)payload);
}
