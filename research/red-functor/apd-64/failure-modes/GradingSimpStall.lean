-- Failure-mode model (NOT imported into ReimannOperatorChecked).
-- Demonstrates residual goals when [AddGroup α] lacks commutativity.
-- Do not promote; this file is excluded from the checked build.

import Mathlib

namespace APD64.FailureMode

def grade {n : Nat} {α : Type*} [Neg α] (a : Fin n → α) : Fin n → α :=
  fun k => if k.val % 2 = 0 then a k else - a k

-- Deliberate stall: AddGroup only (no AddCommGroup).
-- Odd case leaves -b + -a = -a + -b unresolved without add_comm.
theorem grade_add_stall {n : Nat} {α : Type*} [AddGroup α] (a b : Fin n → α) :
    grade (a + b) = grade a + grade b := by
  funext k
  unfold grade
  by_cases h : k.val % 2 = 0
  · simp [h, Pi.add_apply]
  · simp [h, Pi.add_apply]
    -- residual: -b k + -a k = -a k + -b k
    -- exact add_comm _ _   -- withheld to model the stall
    sorry

end APD64.FailureMode