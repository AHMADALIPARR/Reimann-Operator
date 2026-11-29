-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
-- ADR-008 Phase 8: Word semantics — agreement between bounded machine
-- arithmetic and mathematical integers for the ZM-02 instance.
-- The content is a set of bounds: every ZM-02 value and every
-- intermediate of the CRT reconstruction fits in signed 64-bit, so a
-- checked Int64 implementation (which fails loudly on overflow rather
-- than wrapping) computes the same values as the mathematical integers.
-- No sorry, no admit, no True-theorems.

import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Tactic

namespace ReimannOperatorChecked.Arithmetic

/-- The ZM-02 product fits in signed 64-bit. -/
theorem zm02_product_fits_int64 : 948892238557 < 2 ^ 63 := by decide

/-- Every ZM-02 residue fits in signed 64-bit. -/
theorem zm02_residues_fit_int64 :
    274 < 2 ^ 63 ∧ 652 < 2 ^ 63 ∧ 919 < 2 ^ 63 ∧ 472 < 2 ^ 63 := by decide

/-- Every ZM-02 cofactor fits in signed 64-bit. -/
theorem zm02_cofactors_fit_int64 :
    971230541 < 2 ^ 63 ∧ 965302379 < 2 ^ 63 ∧
    957509827 < 2 ^ 63 ∧ 951747481 < 2 ^ 63 := by decide

/-- Every ZM-02 inverse fits in signed 64-bit. -/
theorem zm02_inverses_fit_int64 :
    353 < 2 ^ 63 ∧ 806 < 2 ^ 63 ∧ 379 < 2 ^ 63 ∧ 435 < 2 ^ 63 := by decide

/-- The unreduced CRT reconstruction sum fits in signed 64-bit, so the
    sum itself cannot overflow even before the mod-M reduction. -/
theorem zm02_crt_sum_fits_int64 :
    274 * 971230541 * 353 + 652 * 965302379 * 806 +
    919 * 957509827 * 379 + 472 * 951747481 * 435 < 2 ^ 63 := by decide

/-- The operands of the ZM-02 addition fit in signed 64-bit, and so does
    their sum. -/
theorem zm02_operands_fit_int64 :
    123456789 < 2 ^ 63 ∧ 987654321 < 2 ^ 63 ∧
    123456789 + 987654321 < 2 ^ 63 := by decide

/-- The mathematical (integer) computation of (a + b) mod M agrees with
    the natural-number computation: both are 1111111110. This is the
    agreement the C substrate's checked arithmetic relies on. -/
theorem zm02_int_nat_agreement :
    ((123456789 : ℤ) + 987654321) % 948892238557 = 1111111110 ∧
    (123456789 + 987654321) % 948892238557 = 1111111110 := by
  constructor <;> decide

/-- Arithmetic modulo 2^64 is not arithmetic modulo M: 2^64 mod M is
    not 0, and M does not divide 2^64. -/
theorem zm02_mod_2pow64_ne_mod_M :
    (2 ^ 64 : ℕ) % 948892238557 ≠ 0 ∧ ¬ (948892238557 ∣ 2 ^ 64) := by
  decide

end ReimannOperatorChecked.Arithmetic
