/* SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0 */
/* Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab */
/* Experimental Recursive Proof Laboratory — L500+ */
/* Canonical 145-byte binary proof-obligation record (big-endian). */
/* Fixed header only; payload follows. No native padding. */

#include <stdint.h>
#include <string.h>
#include <stdio.h>

#define RECORD_MAGIC 0x4C353030u  /* 'L500' */
#define RECORD_VERSION 1u
#define HEADER_SIZE 145u

typedef struct {
    uint32_t magic;
    uint16_t version;
    uint16_t record_type;
    uint64_t lemma_id;
    uint64_t parent_id;
    uint64_t temporal_epoch;
    uint64_t sequence;
    uint32_t recursion_depth;
    uint8_t status;
    uint32_t payload_length;
    uint8_t proposition_digest[32];
    uint8_t dependency_digest[32];
    uint8_t previous_receipt_digest[32];
} ProofObligationRecord;

static void be16(uint8_t *p, uint16_t v) {
    p[0] = (uint8_t)(v >> 8);
    p[1] = (uint8_t)(v);
}
static void be32(uint8_t *p, uint32_t v) {
    p[0] = (uint8_t)(v >> 24);
    p[1] = (uint8_t)(v >> 16);
    p[2] = (uint8_t)(v >> 8);
    p[3] = (uint8_t)(v);
}
static void be64(uint8_t *p, uint64_t v) {
    for (int i = 7; i >= 0; --i) {
        p[i] = (uint8_t)v;
        v >>= 8;
    }
}

int encode_record(const ProofObligationRecord *r, uint8_t *out, size_t outlen) {
    if (outlen < HEADER_SIZE) return -1;
    memset(out, 0, HEADER_SIZE);
    be32(out + 0, r->magic);
    be16(out + 4, r->version);
    be16(out + 6, r->record_type);
    be64(out + 8, r->lemma_id);
    be64(out + 16, r->parent_id);
    be64(out + 24, r->temporal_epoch);
    be64(out + 32, r->sequence);
    be32(out + 40, r->recursion_depth);
    out[44] = r->status;
    be32(out + 45, r->payload_length);
    memcpy(out + 49, r->proposition_digest, 32);
    memcpy(out + 81, r->dependency_digest, 32);
    memcpy(out + 113, r->previous_receipt_digest, 32);
    return 0;
}

/* Decoder skeleton — rejects truncation and bad magic. */
int decode_record(const uint8_t *in, size_t inlen, ProofObligationRecord *out) {
    if (inlen < HEADER_SIZE) return -1;
    uint32_t mag = ((uint32_t)in[0] << 24) | ((uint32_t)in[1] << 16) |
                   ((uint32_t)in[2] << 8) | in[3];
    if (mag != RECORD_MAGIC) return -2;
    /* Remaining fields left as exercise for full round-trip tests. */
    return 0;
}
