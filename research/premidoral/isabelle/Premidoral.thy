(* Premidoral.thy — Multiplicity Functor Spine (Workstream D).
   SPDX-License-Identifier: AGPL-3.0-only
   Copyright (C) 2026 AHMADALIPARR

   The multiplicity functor M : C_N -> Vec_N (PM-002/PM-003/PM-004/
   PM-005/PM-006) as a multiset of primes: multiset addition is the
   monoidal product, the empty multiset is the identity object.
   The computational core (vectors, evaluation, Fock, layers,
   boundary, ledger) is in coq/Premidoral.v; the Lean counterpart
   is in lean/Premidoral.lean. *)

theory Premidoral
  imports "HOL-Computational_Algebra.Primes"
begin

(* The multiplicity functor: n maps to its prime-factor multiset.
   The multiplicity of p in n is count (mult_vec n) p. *)
definition mult_vec :: "nat \<Rightarrow> nat multiset" where
  "mult_vec n = prime_factorization n"

(* PM-006: the identity object 1 maps to the zero vector. *)
theorem mult_one: "mult_vec 1 = {#}"
  by (simp add: mult_vec_def)

(* PM-002/PM-004: the multiplicity functor preserves multiplication
   (monoidal structure): M(N*M) = M(N) + M(M). *)
theorem mult_add: "n \<noteq> 0 \<Longrightarrow> m \<noteq> 0 \<Longrightarrow>
    mult_vec (n * m) = mult_vec n + mult_vec m"
  by (simp add: mult_vec_def prime_factorization_mult)

(* PM-002: exact integer reconstruction from the multiplicity vector. *)
theorem mult_reconstruct: "n > 0 \<Longrightarrow> prod_mset (mult_vec n) = n"
  by (simp add: mult_vec_def prod_mset_prime_factorization_nat)

(* PM-003: divisibility is exactly the multiset inclusion of
   multiplicities (the morphism condition of C_N). *)
theorem div_iff_subset: "n \<noteq> 0 \<Longrightarrow> m \<noteq> 0 \<Longrightarrow>
    (mult_vec n \<subseteq># mult_vec m \<longleftrightarrow> n dvd m)"
  by (simp add: mult_vec_def prime_factorization_subset_iff_dvd)

(* PM-004: a prime power maps to a replicated singleton. *)
theorem mult_pow: "prime p \<Longrightarrow> mult_vec (p ^ k) = replicate_mset k p"
  by (simp add: mult_vec_def prime_factorization_prime_power)

(* PM-001: a prime object maps to a singleton vector. *)
theorem mult_prime: "prime p \<Longrightarrow> mult_vec p = {#p#}"
  by (simp add: mult_vec_def prime_factorization_prime)

(* Note: PM-005 (coprime integers have disjoint prime support) is
   proved in lean/Premidoral.lean (coprime_disjoint), where the
   Finsupp API makes it direct. The multiset form here is the
   same statement via count (mult_vec n) p. *)

end
