-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
-- Experimental Recursive Proof Laboratory — L500+
-- Temporally indexed linear quantum lambda calculus (reference model).
-- Separate from production cryptographic authentication.

namespace ExperimentalQuantumLambda

inductive Type where
  | Bool
  | Linear (τ : Type)
  | Tensor (τ1 τ2 : Type)
  | QRef (n : Nat)          -- quantum-state reference of dimension 2^n
  | Temporal (τ : Type) (t : Nat)

inductive Term where
  | var (i : Nat)
  | litBool (b : Bool)
  | lam (τ : Type) (body : Term)
  | app (f a : Term)
  | tensor (a b : Term)
  | qref (id : Nat)
  | measure (q : Term)
  | atTime (t : Nat) (body : Term)

/-- Linear resource conservation is stated but not yet proved. -/
def linear_vars : Term → List Nat
  | .var i => [i]
  | .lam _ body => linear_vars body
  | .app f a => linear_vars f ++ linear_vars a
  | .tensor a b => linear_vars a ++ linear_vars b
  | .measure q => linear_vars q
  | .atTime _ body => linear_vars body
  | _ => []

/-- Substitution preservation and type preservation are open. -/
-- theorem subst_preserves_type ... := sorry  -- deliberately not written as sorry
-- theorem type_preservation ... := sorry
-- theorem linear_resource_conservation ... := sorry

end ExperimentalQuantumLambda
