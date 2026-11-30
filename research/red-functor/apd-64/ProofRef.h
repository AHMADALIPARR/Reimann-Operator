#ifndef APD64_PROOFREF_H
#define APD64_PROOFREF_H

#include <stdint.h>
#include <stddef.h>

/* Canonical binary reference layout. No native padding.
 * All multi-byte fields little-endian.
 * artifact_id is SHA-256 of the immutable artifact bytes.
 * Git blob id is recorded separately.
 */
typedef struct __attribute__((packed)) {
    uint8_t  artifact_id[32];
    uint64_t offset;
    uint64_t length;
    uint32_t type_id;
    uint32_t schema_version;
} ProofRef;

typedef struct __attribute__((packed)) {
    ProofRef source;
    ProofRef proposition;
    ProofRef assumptions;
    ProofRef evidence;
    uint64_t dependency_offset;
    uint64_t dependency_count;
    uint32_t verifier_id;
    uint32_t obligation_id;
    uint32_t verdict;   /* computed, never supplied */
    uint32_t flags;
} Obligation;

/* Verdict / state codes */
#define APD_UNRESOLVED          0x00
#define APD_SOURCE_BOUND        0x01
#define APD_PROPOSITION_BOUND   0x02
#define APD_DEPENDENCIES_BOUND  0x03
#define APD_RUNTIME_CHECKED     0x04
#define APD_INSTANCE_PROVED     0x05
#define APD_GENERAL_PROVED      0x06
#define APD_REFINEMENT_PROVED   0x07
#define APD_COUNTEREXAMPLE      0x80
#define APD_INVALID_REFERENCE   0x81
#define APD_INVALID_PROPOSITION 0x82
#define APD_INVALID_EVIDENCE    0x83
#define APD_DEPENDENCY_FAILURE  0x84
#define APD_CIRCULAR_DEPENDENCY 0x85

#endif