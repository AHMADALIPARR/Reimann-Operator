-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
-- ADR-008 Phase 8: Prime spectrum — the P64 list (the first 64 primes,
-- 2..311) and the fact that there are exactly 64 primes at or below 311.
-- No sorry, no admit, no True-theorems.

import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.PrimeFin
import Mathlib.Tactic

set_option maxRecDepth 100000

namespace ReimannOperatorChecked.PrimeGas

/-- The first 64 primes, 2 through 311. -/
def P64 : List ℕ :=
  [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61,
   67, 71, 73, 79, 83, 89, 97, 101, 103, 107, 109, 113, 127, 131, 137,
   139, 149, 151, 157, 163, 167, 173, 179, 181, 191, 193, 197, 199, 211,
   223, 227, 229, 233, 239, 241, 251, 257, 263, 269, 271, 277, 281, 283,
   293, 307, 311]

/-- P64 has 64 elements. -/
theorem P64_length : P64.length = 64 := by decide

/-- Every element of P64 is prime. -/
theorem P64_all_prime : P64.all Nat.Prime = true := by decide

/-- P64 is strictly increasing (pairwise). -/
theorem P64_pairwise : List.Pairwise (· < ·) P64 := by decide

/-- The largest element of P64 is 311. -/
theorem P64_max : P64.getLast! = 311 := by decide

/-- There are exactly 64 primes at or below 311. -/
theorem primes_below_312_card :
    (Finset.filter Nat.Prime (Finset.range 312)).card = 64 := by decide

end ReimannOperatorChecked.PrimeGas
