(* RED-MATMUL-GATE-001.v
   Rewrite invariants for pointer-addressed proof debt.
   Zero Admitted. Zero unapproved axioms. *)

From Coq Require Import Arith Lia List ZArith.
Import ListNotations.

Module RED_Matmul_Gate.

(* --- Debt accounting --- *)
Definition debt_unit : nat := 1.
Definition debt_before : nat := 8.
Definition debt_after  : nat := 8.

Lemma debt_non_decreasing :
  debt_after >= debt_before.
Proof. unfold debt_after, debt_before. lia. Qed.

(* --- Token involution (Fin 9) --- *)
Definition tokenInv (x : nat) : nat := 8 - x.

Lemma tokenInv_involutive (x : nat) :
  x < 9 -> tokenInv (tokenInv x) = x.
Proof. intros Hx. unfold tokenInv. lia. Qed.

Lemma tokenInv_injective (x y : nat) :
  x < 9 -> y < 9 -> tokenInv x = tokenInv y -> x = y.
Proof. intros Hx Hy H. unfold tokenInv in H. lia. Qed.

Lemma tokenInv_fixed (x : nat) :
  x < 9 -> tokenInv x = x <-> x = 4.
Proof. intros Hx. unfold tokenInv. lia. Qed.

(* --- Grade operator (parity) --- *)
Definition grade_sign (k : nat) : Z :=
  if Nat.even k then 1%Z else (-1)%Z.

Lemma grade_sign_involutive (k : nat) :
  (grade_sign k * grade_sign k = 1)%Z.
Proof.
  unfold grade_sign.
  destruct (Nat.even k); lia.
Qed.

(* --- Matmul shape invariant --- *)
Definition matmul_valid (M N K : nat) : Prop :=
  M > 0 /\ N > 0 /\ K > 0.

Lemma matmul_index_in_bounds (i j k M N K : nat) :
  matmul_valid M N K ->
  i < M -> j < N -> k < K ->
  i * K + k < M * K /\ k * N + j < K * N.
Proof.
  unfold matmul_valid. intros [HM [HN HK]] Hi Hj Hk. split; nia.
Qed.

(* --- Debt conservation under additive rewrite --- *)
Definition debt_after_add (d delta : nat) : nat := d + delta.

Lemma debt_add_increases (d delta : nat) :
  delta > 0 -> debt_after_add d delta > d.
Proof. unfold debt_after_add. lia. Qed.

Lemma debt_add_zero_preserves (d : nat) :
  debt_after_add d 0 = d.
Proof. unfold debt_after_add. lia. Qed.

(* --- Orbit representative --- *)
Definition orbitRep (x : nat) : nat :=
  if Nat.leb x (8 - x) then x else 8 - x.

Lemma orbitRep_involutive (x : nat) :
  x < 9 -> orbitRep (tokenInv x) = orbitRep x.
Proof.
  intros Hx. unfold orbitRep, tokenInv.
  destruct (Nat.leb (8 - x) (8 - (8 - x))) eqn:E1;
  destruct (Nat.leb x (8 - x)) eqn:E2.
  - apply Nat.leb_le in E1. apply Nat.leb_le in E2. lia.
  - apply Nat.leb_le in E1. apply Nat.leb_gt in E2. lia.
  - apply Nat.leb_gt in E1. apply Nat.leb_le in E2. lia.
  - apply Nat.leb_gt in E1. apply Nat.leb_gt in E2. lia.
Qed.

(* --- Gate closure --- *)
Theorem gate_closed :
  debt_after >= debt_before /\
  (forall x, x < 9 -> tokenInv (tokenInv x) = x) /\
  (forall M N K, matmul_valid M N K -> M * K > 0).
Proof.
  split; [apply debt_non_decreasing|].
  split.
  - intros x Hx. apply tokenInv_involutive. exact Hx.
  - intros M N K [HM [HN HK]]. nia.
Qed.

End RED_Matmul_Gate.
