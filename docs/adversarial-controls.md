<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
     Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->
# Adversarial Negative Controls (ADR-008 Phase 11)

A check that accepts everything is not a check. These controls feed bad
input to the CLI and the CRT substrate and assert it is rejected — or that
it produces a detectably wrong result. Each control was executed; the
results below are observed, not asserted. The controls live in
`tests/adversarial_controls.sh` and run in CTest as `adversarial_controls`
(`CMakeLists.txt`).

## 1. The controls

| ID | Bad input | What must happen | How it is checked |
|---|---|---|---|
| N1 | Corrupted P64: 311 replaced by 312 (composite) | The comparison must detect it | `ro cmp` of the canonical P64 JSON against the corrupted one must exit 1 (mismatch) |
| N2 | Non-coprime moduli [6, 10, 15, 21] (gcd 2, 3, 5 shared) | The substrate must refuse them | `ro_pairwise_coprime` and `ro_crt_check` must both return false |
| N3 | Wrong residue vector [274, 652, 919, 473] (last residue +1) | The reconstruction must not be the right answer | `ro crt-reconstruct` must produce a reconstruction ≠ 1111111110 |
| N4 | Tampered ledger: one candidate's entropy 0.69 → 0.70 | The chained hashes must change | `ro ledger` on the tampered file must produce different hashes than on the original |

## 2. Executed results

Run: `bash tests/adversarial_controls.sh ./build/ro` (exit 0, 4/4 PASS).

- **N1 PASS**: corrupted P64 rejected (`cmp` mismatch). 312 is composite
  (312 = 2 × 156), so a prime list containing it is corrupt, and the
  comparison catches it.
- **N2 PASS**: non-coprime moduli rejected. Both `ro_pairwise_coprime` and
  `ro_crt_check` return false for [6, 10, 15, 21]. The CRT check refuses to
  run on moduli that are not pairwise coprime — it does not silently
  produce a wrong answer.
- **N3 PASS**: wrong residues reconstructed **415121265345** (not
  1111111110). The reconstruction is sensitive to the residues: changing
  one residue by one changes the answer completely. A corrupted residue
  does not silently reproduce the right result.
- **N4 PASS**: tampered ledger produced different hashes. Changing one
  candidate's entropy from 0.69 to 0.70 changes the SHA-256 chained ledger
  output. The ledger detects tampering; it does not pass a modified
  candidate through unchanged.

## 3. What the controls do not cover

- **N1 does not test the generator.** The canonical P64 vector is
  hardcoded in the script (it is a fixed constant, the first 64 primes).
  N1 tests the comparison (via `ro cmp`), not the generator. The
  generator is covered by the positive `golden_prime_check` test (PR #15)
  and by the independent C regeneration in Phase 1.
- **N2 is a C-level test, not a CLI test.** The CLI does not accept moduli
  as input (the ZM-02 moduli are fixed in `src/ro_crt.c`), so the
  non-coprime rejection is tested by compiling a small C program against
  `src/ro_crt.c` and running it. The script does this.
- **N3 is a value check, not an exit-code check.** `ro crt-reconstruct`
  does not fail on a wrong residue vector — it reconstructs whatever number
  those residues correspond to, and exits 0. The control asserts the
  reconstructed value differs from 1111111110. A wrong residue is caught
  by the value, not by the exit code.
- **N5 (non-canonical residue) is not a control.** A residue ≥ its modulus
  (e.g. 997 for modulus 997) is reduced consistently by the reconstruction
  formula and does not produce a failure or a wrong answer — it is the same
  residue class. It is not bad input, so it is not tested as one.
