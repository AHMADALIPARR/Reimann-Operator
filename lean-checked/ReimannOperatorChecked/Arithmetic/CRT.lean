-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
-- ADR-008 Phase 8: Exact CRT substrate (ZM-02), formalized.
-- Every theorem is a concrete arithmetic proposition, proved by
-- computation (decide). No sorry, no admit, no True-theorems.

import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Tactic

namespace ReimannOperatorChecked.Arithmetic

/-- The ZM-02 moduli. -/
def zm02Moduli : List ℕ := [977, 983, 991, 997]

/-- The ZM-02 product M = 977 * 983 * 991 * 997. -/
theorem zm02_M : 977 * 983 * 991 * 997 = 948892238557 := by decide

/-- The ZM-02 moduli are pairwise coprime (all six gcd pairs are 1). -/
theorem zm02_pairwise_coprime :
    Nat.Coprime 977 983 ∧ Nat.Coprime 977 991 ∧ Nat.Coprime 977 997 ∧
    Nat.Coprime 983 991 ∧ Nat.Coprime 983 997 ∧ Nat.Coprime 991 997 := by
  decide

/-- The ZM-02 reconstruction: (a + b) mod M = 1111111110,
    where a = 123456789 and b = 987654321. -/
theorem zm02_reconstruction :
    (123456789 + 987654321) % 948892238557 = 1111111110 := by decide

/-- The reconstruction is congruent to a + b modulo each modulus. -/
theorem zm02_congruences :
    1111111110 % 977 = (123456789 + 987654321) % 977 ∧
    1111111110 % 983 = (123456789 + 987654321) % 983 ∧
    1111111110 % 991 = (123456789 + 987654321) % 991 ∧
    1111111110 % 997 = (123456789 + 987654321) % 997 := by
  decide

/-- The residues of a + b modulo each modulus. -/
theorem zm02_residues :
    (123456789 + 987654321) % 977 = 274 ∧
    (123456789 + 987654321) % 983 = 652 ∧
    (123456789 + 987654321) % 991 = 919 ∧
    (123456789 + 987654321) % 997 = 472 := by
  decide

/-- The explicit CRT reconstruction via cofactors and inverses:
    x = sum_i r_i * (M / m_i) * inv_i mod M. -/
theorem zm02_crt_reconstruction :
    (274 * 971230541 * 353 + 652 * 965302379 * 806 +
     919 * 957509827 * 379 + 472 * 951747481 * 435) % 948892238557
      = 1111111110 := by decide

/-- Each cofactor times its inverse is 1 modulo the corresponding modulus. -/
theorem zm02_inverse_checks :
    (971230541 * 353) % 977 = 1 ∧
    (965302379 * 806) % 983 = 1 ∧
    (957509827 * 379) % 991 = 1 ∧
    (951747481 * 435) % 997 = 1 := by
  decide

/-- Non-coprime moduli collapse the CRT map: lcm 6 10 = 30 < 60,
    so the residue map on Z/60 is not injective. -/
theorem zm02_nonCoprime_collapse :
    Nat.lcm 6 10 = 30 ∧ 30 < 6 * 10 := by decide

end ReimannOperatorChecked.Arithmetic
