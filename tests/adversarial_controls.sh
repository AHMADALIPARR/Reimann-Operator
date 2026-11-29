#!/bin/bash
# SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
# Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
# Adversarial negative controls (ADR-008 Phase 11).
# Each control feeds BAD input to the CLI or the CRT substrate and asserts
# it is REJECTED (or produces a detectably wrong result). A control passes
# only when the bad input is caught — a check that accepts everything is
# not a check. Run from the repo root: bash tests/adversarial_controls.sh <ro-binary>
# Exits 0 only when every control fails as expected.
set -u
RO="${1:-./build/ro}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FAIL=0

note() { echo "  $1"; }

# N1: Corrupted P64 — one prime replaced by a composite (311 -> 312).
# The comparison must detect it: `ro cmp` exits 1 on a mismatch.
# The canonical vector is hardcoded here (it is a fixed constant, the
# first 64 primes); the control tests the comparison, not the generator.
note "N1 corrupted P64 (311 -> 312, composite)"
echo '{"count": 64, "match": true, "primes": [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67, 71, 73, 79, 83, 89, 97, 101, 103, 107, 109, 113, 127, 131, 137, 139, 149, 151, 157, 163, 167, 173, 179, 181, 191, 193, 197, 199, 211, 223, 227, 229, 233, 239, 241, 251, 257, 263, 269, 271, 277, 281, 283, 293, 307, 311]}' > "$TMP/p64_canonical.json"
sed 's/307, 311/307, 312/' "$TMP/p64_canonical.json" > "$TMP/p64_corrupted.json"
# 312 is composite (312 = 2 x 156); a prime list containing it is corrupt.
if [ $((312 % 2)) -ne 0 ]; then echo "N1 SETUP FAIL: 312 is not even"; FAIL=1; fi
if "$RO" cmp "$TMP/p64_canonical.json" "$TMP/p64_corrupted.json" 2>/dev/null; then
  echo "N1 FAIL: corrupted P64 accepted (cmp exit 0)"; FAIL=1
else
  echo "N1 PASS: corrupted P64 rejected (cmp mismatch)"
fi

# N2: Non-coprime moduli — [6, 10, 15, 21] share factors (gcd 2, 3, 5).
# ro_pairwise_coprime and ro_crt_check must both return false.
note "N2 non-coprime moduli [6, 10, 15, 21]"
cat > "$TMP/noncoprime.c" <<'EOF'
#include "ro_crt.h"
#include <stdio.h>
#include <stdint.h>
int main(void) {
    int64_t ms[4] = {6, 10, 15, 21};
    if (ro_pairwise_coprime(ms, 4)) {
        printf("FAIL: non-coprime set reported coprime\n");
        return 1;
    }
    int64_t recon, direct;
    if (ro_crt_check(123456789, 987654321, ms, 4, &recon, &direct)) {
        printf("FAIL: crt-check accepted non-coprime moduli\n");
        return 1;
    }
    printf("PASS: non-coprime moduli rejected\n");
    return 0;
}
EOF
if ! cc -I "$ROOT/include" "$TMP/noncoprime.c" "$ROOT/src/ro_crt.c" -o "$TMP/noncoprime" 2>"$TMP/noncoprime.err"; then
  echo "N2 SETUP FAIL: could not compile non-coprime test"; cat "$TMP/noncoprime.err"; FAIL=1
elif ! "$TMP/noncoprime"; then
  echo "N2 FAIL: non-coprime moduli accepted"; FAIL=1
else
  echo "N2 PASS: non-coprime moduli rejected"
fi

# N3: Wrong residue vector — last residue off by one ([274, 652, 919, 473]).
# The reconstruction must NOT be 1111111110 (sensitivity to the residues).
note "N3 wrong residue vector [274, 652, 919, 473]"
echo '[274, 652, 919, 473]' > "$TMP/wrong_residues.json"
RECON="$("$RO" crt-reconstruct "$TMP/wrong_residues.json" | sed -n 's/.*"reconstruction": \([0-9]*\).*/\1/p')"
if [ -z "$RECON" ]; then echo "N3 SETUP FAIL: could not parse reconstruction"; FAIL=1
elif [ "$RECON" = "1111111110" ]; then
  echo "N3 FAIL: wrong residues reconstructed the right answer ($RECON)"; FAIL=1
else
  echo "N3 PASS: wrong residues reconstructed $RECON (not 1111111110)"
fi

# N4: Tampered ledger — one candidate's entropy changed (0.69 -> 0.70).
# The SHA-256 chained ledger must produce different hashes.
note "N4 tampered ledger (entropy 0.69 -> 0.70)"
"$RO" ledger "$ROOT/tests/fixtures/cands.json" > "$TMP/ledger_orig.txt"
sed 's/"entropy": 0.69/"entropy": 0.70/' "$ROOT/tests/fixtures/cands.json" > "$TMP/cands_tampered.json"
"$RO" ledger "$TMP/cands_tampered.json" > "$TMP/ledger_tampered.txt"
if cmp -s "$TMP/ledger_orig.txt" "$TMP/ledger_tampered.txt"; then
  echo "N4 FAIL: tampered ledger produced identical hashes"; FAIL=1
else
  echo "N4 PASS: tampered ledger produced different hashes"
fi

if [ "$FAIL" -ne 0 ]; then echo "adversarial controls: FAILURES"; exit 1; fi
echo "adversarial controls: 4/4 PASS"
exit 0
