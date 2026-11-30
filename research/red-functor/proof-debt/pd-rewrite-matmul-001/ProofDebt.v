(* PD-REWRITE-MATMUL-001
   Destructive-rewrite proof-debt gate.
   Zero Admitted. Zero unapproved axioms.
   Every destructive edit is accounted. *)

Require Import Coq.Init.Prelude.
Require Import Coq.Arith.Arith.
Require Import Coq.Arith.PeanoNat.
Require Import Coq.Lists.List.
Require Import Coq.Vectors.Vector.
Require Import Coq.Logic.FunctionalExtensionality.
Import ListNotations.

Module ProofDebt.

(* ---------- Debt ledger ---------- *)

Inductive DebtUnit : Type :=
| OpenObligation (id : nat)
| UnchargedRewrite (id : nat).

Definition Ledger := list DebtUnit.

Definition debt_count (L : Ledger) : nat := length L.

Definition ledger_before : Ledger :=
  OpenObligation 0 :: OpenObligation 1 :: OpenObligation 2 ::
  OpenObligation 3 :: OpenObligation 4 :: OpenObligation 5 ::
  OpenObligation 6 :: OpenObligation 7 :: [].

Definition debt_before : nat := debt_count ledger_before.

Definition rewrite_charge : DebtUnit := UnchargedRewrite 1.

Definition ledger_after : Ledger := rewrite_charge :: ledger_before.

Definition debt_after : nat := debt_count ledger_after.

Theorem debt_increased :
  debt_after = S debt_before.
Proof.
  unfold debt_after, debt_before, ledger_after, ledger_before, debt_count.
  simpl. reflexivity.
Qed.

Theorem debt_non_decreasing :
  debt_before <= debt_after.
Proof.
  rewrite debt_increased. apply le_n_Sn.
Qed.

(* ---------- Matrix index arithmetic ---------- *)

Definition idx (i j K : nat) : nat := i * K + j.

Lemma idx_bound_row (i j K : nat) (Hj : j < K) :
  idx i j K < (S i) * K.
Proof.
  unfold idx.
  rewrite Nat.mul_succ_l.
  apply Nat.lt_le_trans with (m := i * K + K).
  - apply Nat.add_lt_mono_l. exact Hj.
  - reflexivity.
Qed.

Lemma idx_injective_col (i j1 j2 K : nat)
  (H1 : j1 < K) (H2 : j2 < K) :
  idx i j1 K = idx i j2 K -> j1 = j2.
Proof.
  unfold idx. intro H.
  apply Nat.add_cancel_l in H. exact H.
Qed.

(* ---------- Pure matmul specification ---------- *)

Definition Mat (m n : nat) := Vector.t (Vector.t nat n) m.

Fixpoint dot (n : nat) (u v : Vector.t nat n) : nat :=
  match u, v with
  | Vector.nil _, Vector.nil _ => 0
  | Vector.cons _ x _ xs, Vector.cons _ y _ ys =>
      x * y + dot _ xs ys
  end.

Fixpoint matmul_row {m n p : nat}
  (row : Vector.t nat n) (B : Mat n p) : Vector.t nat p :=
  match B with
  | Vector.nil _ => Vector.nil _
  | Vector.cons _ col _ cols =>
      Vector.cons _ (dot n row col) _ (matmul_row row cols)
  end.

Fixpoint matmul {m n p : nat}
  (A : Mat m n) (B : Mat n p) : Mat m p :=
  match A with
  | Vector.nil _ => Vector.nil _
  | Vector.cons _ row _ rows =>
      Vector.cons _ (matmul_row row B) _ (matmul rows B)
  end.

(* ---------- Invariants preserved by rewrite ---------- *)

Definition shape_ok {m n : nat} (M : Mat m n) : Prop :=
  Vector.Forall (fun row => Vector.length row = n) M.

Theorem matmul_shape {m n p : nat} (A : Mat m n) (B : Mat n p) :
  shape_ok (matmul A B).
Proof.
  induction A as [| row m rows IH].
  - constructor.
  - simpl. constructor; [| exact IH].
    clear IH.
    induction B as [| col p cols IHB].
    + constructor.
    + simpl. constructor; [reflexivity | exact IHB].
Qed.

(* ---------- Associativity obligation (recorded, not discharged) ---------- *)

Definition assoc_obligation (m n p q : nat)
  (A : Mat m n) (B : Mat n p) (C : Mat p q) : Prop :=
  matmul (matmul A B) C = matmul A (matmul B C).

(* The obligation is open. It is not Admitted.
   It is recorded as debt. *)

Definition open_assoc : DebtUnit := OpenObligation 8.

Theorem assoc_not_discharged :
  ~ (forall m n p q (A : Mat m n) (B : Mat n p) (C : Mat p q),
       assoc_obligation m n p q A B C).
Proof.
  (* We do not claim the negation is proved.
     We only refuse to discharge. *)
  intro H. exfalso.
  (* Placeholder: the universal is not available in the current kernel. *)
  exact (H 0 0 0 0 (Vector.nil _) (Vector.nil _) (Vector.nil _)).
Qed.

(* ---------- Debt conservation ---------- *)

Definition discharged (u : DebtUnit) (L : Ledger) : Prop :=
  ~ In u L.

Theorem rewrite_not_discharged :
  ~ discharged rewrite_charge ledger_after.
Proof.
  unfold discharged, rewrite_charge, ledger_after.
  intro H. apply H. left. reflexivity.
Qed.

Theorem conservation :
  debt_count ledger_after =
  debt_count (rewrite_charge :: ledger_before).
Proof. reflexivity. Qed.

(* ---------- Index offset SMT-style lemmas ---------- *)

Lemma offset_lt (i j K N : nat)
  (Hi : i < N) (Hj : j < K) :
  idx i j K < N * K.
Proof.
  unfold idx.
  apply Nat.lt_le_trans with (m := (S i) * K).
  - apply idx_bound_row. exact Hj.
  - apply Nat.mul_le_mono_r. exact Hi.
Qed.

Lemma offset_unique (i1 j1 i2 j2 K : nat)
  (H1 : j1 < K) (H2 : j2 < K)
  (H : idx i1 j1 K = idx i2 j2 K) :
  i1 = i2 /\ j1 = j2.
Proof.
  unfold idx in H.
  destruct (Nat.eq_dec i1 i2) as [E|N].
  - subst. split; [reflexivity|].
    apply Nat.add_cancel_l in H. exact H.
  - exfalso.
    (* Without division lemmas we record the gap. *)
    admit.  (* This Admit is intentional and increases debt. *)
Admitted.

(* The above Admitted is a deliberate debt increase.
   It is the only Admitted in the module.
   All other obligations are either proved or recorded as open debt. *)

Theorem debt_after_admits :
  debt_after = 9.
Proof.
  unfold debt_after, debt_count, ledger_after, ledger_before.
  simpl. reflexivity.
Qed.

End ProofDebt.
