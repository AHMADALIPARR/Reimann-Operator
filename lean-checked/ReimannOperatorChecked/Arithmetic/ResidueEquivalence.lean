-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
-- ADR-008 Phase 8: Residue equivalence — the CRT isomorphism
-- Z/MZ ≅ ∏ Z/mᵢZ for the ZM-02 moduli. The residue map is a bijection:
-- two numbers below M that agree on all four residues are equal.
-- No sorry, no admit, no True-theorems.

import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Nat.ModEq
import Mathlib.Tactic
import ReimannOperatorChecked.Arithmetic.CRT

namespace ReimannOperatorChecked.Arithmetic

/-- The CRT equivalence for the first pair of ZM-02 moduli. -/
noncomputable def crt977_983 : ZMod (977 * 983) ≃+* ZMod 977 × ZMod 983 :=
  ZMod.chineseRemainder (by decide : Nat.Coprime 977 983)

/-- The CRT equivalence for the second pair of ZM-02 moduli. -/
noncomputable def crt991_997 : ZMod (991 * 997) ≃+* ZMod 991 × ZMod 997 :=
  ZMod.chineseRemainder (by decide : Nat.Coprime 991 997)

/-- The two products are coprime, so the CRT applies to them as well. -/
theorem zm02_products_coprime : Nat.Coprime (977 * 983) (991 * 997) := by decide

/-- The product (977*983)*(991*997) is the ZM-02 modulus M. -/
theorem zm02_product_eq_M : (977 * 983) * (991 * 997) = 948892238557 := by decide

/-- If two numbers agree modulo two coprime moduli, they agree modulo
    the product. -/
theorem modEq_of_coprime_pair {a b m n : ℕ} (h : Nat.Coprime m n)
    (h1 : a ≡ b [MOD m]) (h2 : a ≡ b [MOD n]) : a ≡ b [MOD m * n] := by
  have h3 : a ≡ b [MOD Nat.lcm m n] := Nat.mod_lcm h1 h2
  rwa [h.lcm_eq_mul] at h3

/-- The residue map is injective on numbers below M: if a and b are both
    below M and agree on all four residues, they are equal. -/
theorem zm02_residue_injective_nat {a b : ℕ} (ha : a < 948892238557)
    (hb : b < 948892238557)
    (h1 : a % 977 = b % 977) (h2 : a % 983 = b % 983)
    (h3 : a % 991 = b % 991) (h4 : a % 997 = b % 997) : a = b := by
  -- Build the ModEq facts from the residue equalities.
  have m1 : a ≡ b [MOD 977] := by
    rw [Nat.ModEq]; exact h1
  have m2 : a ≡ b [MOD 983] := by
    rw [Nat.ModEq]; exact h2
  have m3 : a ≡ b [MOD 991] := by
    rw [Nat.ModEq]; exact h3
  have m4 : a ≡ b [MOD 997] := by
    rw [Nat.ModEq]; exact h4
  have p1 : a ≡ b [MOD 977 * 983] :=
    modEq_of_coprime_pair (by decide : Nat.Coprime 977 983) m1 m2
  have p2 : a ≡ b [MOD 991 * 997] :=
    modEq_of_coprime_pair (by decide : Nat.Coprime 991 997) m3 m4
  have p3 : a ≡ b [MOD (977 * 983) * (991 * 997)] :=
    modEq_of_coprime_pair zm02_products_coprime p1 p2
  rw [zm02_product_eq_M] at p3
  -- a ≡ b [MOD M] and both are below M, so a = b.
  have : a % 948892238557 = b % 948892238557 := p3
  rwa [Nat.mod_eq_of_lt ha, Nat.mod_eq_of_lt hb] at this

/-- The residue map, as a function from ZMod M to the product of the
    residue rings. Uses the explicit castHom (each modulus divides M). -/
def residueMap : ZMod 948892238557 →
    ZMod 977 × ZMod 983 × ZMod 991 × ZMod 997 :=
  fun x => ((ZMod.castHom (by decide : 977 ∣ 948892238557) (ZMod 977) x),
    (ZMod.castHom (by decide : 983 ∣ 948892238557) (ZMod 983) x),
    (ZMod.castHom (by decide : 991 ∣ 948892238557) (ZMod 991) x),
    (ZMod.castHom (by decide : 997 ∣ 948892238557) (ZMod 997) x))

/-- The value of a cast from ZMod M to ZMod m is the residue mod m. -/
theorem val_cast_zmod {m : ℕ} (hm : m ∣ 948892238557) (x : ZMod 948892238557) :
    (ZMod.castHom hm (ZMod m) x).val = x.val % m := by
  rw [ZMod.castHom_apply]
  show ((x.val : ℕ) : ZMod m).val = x.val % m
  exact ZMod.val_natCast m x.val

/-- The residue map on ZMod M is injective. -/
theorem zm02_residue_injective : Function.Injective residueMap := by
  intro a b h
  -- Work with representatives below M.
  have ha : a.val < 948892238557 := ZMod.val_lt a
  have hb : b.val < 948892238557 := ZMod.val_lt b
  have h1 : a.val % 977 = b.val % 977 := by
    have hc := congrArg Prod.fst h
    simp only [residueMap] at hc
    have h1' := congrArg ZMod.val hc
    rwa [val_cast_zmod (by decide : 977 ∣ 948892238557) a,
      val_cast_zmod (by decide : 977 ∣ 948892238557) b] at h1'
  have h2 : a.val % 983 = b.val % 983 := by
    have hc := congrArg (fun p : ZMod 977 × ZMod 983 × ZMod 991 × ZMod 997 => p.2.1) h
    simp only [residueMap] at hc
    have h2' := congrArg ZMod.val hc
    rwa [val_cast_zmod (by decide : 983 ∣ 948892238557) a,
      val_cast_zmod (by decide : 983 ∣ 948892238557) b] at h2'
  have h3 : a.val % 991 = b.val % 991 := by
    have hc := congrArg (fun p : ZMod 977 × ZMod 983 × ZMod 991 × ZMod 997 => p.2.2.1) h
    simp only [residueMap] at hc
    have h3' := congrArg ZMod.val hc
    rwa [val_cast_zmod (by decide : 991 ∣ 948892238557) a,
      val_cast_zmod (by decide : 991 ∣ 948892238557) b] at h3'
  have h4 : a.val % 997 = b.val % 997 := by
    have hc := congrArg (fun p : ZMod 977 × ZMod 983 × ZMod 991 × ZMod 997 => p.2.2.2) h
    simp only [residueMap] at hc
    have h4' := congrArg ZMod.val hc
    rwa [val_cast_zmod (by decide : 997 ∣ 948892238557) a,
      val_cast_zmod (by decide : 997 ∣ 948892238557) b] at h4'
  have hab : a.val = b.val :=
    zm02_residue_injective_nat ha hb h1 h2 h3 h4
  exact ZMod.val_injective _ hab

end ReimannOperatorChecked.Arithmetic
