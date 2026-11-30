import Mathlib

namespace APD64

def tokenInv (x : Fin 9) : Fin 9 :=
  ⟨8 - x.val, by omega⟩

theorem token_involution (x : Fin 9) :
    tokenInv (tokenInv x) = x := by
  apply Fin.ext
  change 8 - (8 - x.val) = x.val
  omega

theorem token_injective :
    Function.Injective tokenInv := by
  intro x y h
  have h' := congrArg tokenInv h
  simpa only [token_involution] using h'

theorem token_surjective :
    Function.Surjective tokenInv := by
  intro y
  exact ⟨tokenInv y, token_involution y⟩

end APD64