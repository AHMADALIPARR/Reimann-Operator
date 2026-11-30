import Mathlib

namespace APD64

def grade {n : Nat} {α : Type*} [Neg α] (a : Fin n → α) : Fin n → α :=
  fun k => if k.val % 2 = 0 then a k else - a k

theorem grade_involution {n : Nat} {α : Type*} [AddGroup α] (a : Fin n → α) :
    grade (grade a) = a := by
  funext k
  unfold grade
  by_cases h : k.val % 2 = 0
  · simp [h]
  · simp [h]

theorem grade_add {n : Nat} {α : Type*} [AddGroup α] (a b : Fin n → α) :
    grade (a + b) = grade a + grade b := by
  funext k
  unfold grade
  by_cases h : k.val % 2 = 0
  · -- even case: grade (a+b) k = (a+b) k = a k + b k = grade a k + grade b k
    simp [h, Pi.add_apply]
  · -- odd case: grade (a+b) k = -(a+b) k = -a k + -b k = grade a k + grade b k
    simp [h, Pi.add_apply, neg_add]

end APD64