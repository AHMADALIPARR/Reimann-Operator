import Mathlib

namespace APD64

/-- Coefficient grading on finite vectors: Γ(a)_k = (-1)^k a_k. */
def grade {α : Type*} [Neg α] (a : Fin n → α) : Fin n → α :=
  fun k => if k.val % 2 = 0 then a k else - a k

theorem grade_involution {n : Nat} {α : Type*} [AddGroup α] (a : Fin n → α) :
    grade (grade a) = a := by
  funext k
  unfold grade
  split_ifs with h1 h2
  · simp [h1]
  · simp [h1, h2]
  · simp [h1]
  · simp [h1, h2]

theorem grade_add {n : Nat} {α : Type*} [AddGroup α] (a b : Fin n → α) :
    grade (a + b) = grade a + grade b := by
  funext k
  unfold grade
  split_ifs <;> simp [Pi.add_apply]

theorem grade_smul {n : Nat} {α : Type*} [AddGroup α] (c : α) (a : Fin n → α) :
    grade (c • a) = c • grade a := by
  funext k
  unfold grade
  split_ifs <;> simp [Pi.smul_apply]

end APD64