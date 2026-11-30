import Mathlib
import ReimannOperatorChecked.APD64.Token

namespace APD64

abbrev Token := Fin 9

-- Canonical tokenInv is defined in APD64.Token.
-- This module reuses it; the prior local definition has been quarantined.

def resolveToken (n : Nat) : Option Token :=
  if h : n < 9 then some ⟨n, h⟩ else none

def encodeToken (x : Token) : Nat :=
  x.val

theorem fin9_cardinality : Fintype.card Token = 9 := by
  simp [Token]

theorem resolve_encode (x : Token) :
    resolveToken (encodeToken x) = some x := by
  simp [resolveToken, encodeToken, x.isLt]

theorem resolve_sound (n : Nat) (x : Token)
    (h : resolveToken n = some x) :
    encodeToken x = n := by
  unfold resolveToken at h
  split at h
  · next hn =>
      have he := Option.some.inj h
      simpa [encodeToken] using (congrArg Fin.val he).symm
  · contradiction

theorem resolve_reject (n : Nat) (h : 9 ≤ n) :
    resolveToken n = none := by
  simp [resolveToken, Nat.not_lt.mpr h]

theorem resolve_unique (n : Nat) (x y : Token)
    (hx : resolveToken n = some x)
    (hy : resolveToken n = some y) :
    x = y := by
  exact Option.some.inj (hx.symm.trans hy)

-- Reuse the canonical involution theorem
theorem tokenInv_involutive (x : Token) :
    tokenInv (tokenInv x) = x := token_involution x

theorem tokenInv_injective : Function.Injective tokenInv := token_injective

theorem tokenInv_surjective : Function.Surjective tokenInv := token_surjective

theorem tokenInv_fixed (x : Token) :
    tokenInv x = x ↔ x.val = 4 := by
  constructor
  · intro h
    have hv := congrArg Fin.val h
    change 8 - x.val = x.val at hv
    omega
  · intro h
    apply Fin.ext
    change 8 - x.val = x.val
    omega

def orbitRep (x : Token) : Fin 5 :=
  ⟨min x.val (8 - x.val), by omega⟩

theorem orbitRep_involution (x : Token) :
    orbitRep (tokenInv x) = orbitRep x := by
  apply Fin.ext
  simp [orbitRep, tokenInv]
  omega

end APD64