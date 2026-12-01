(* SPDX-License-Identifier: AGPL-3.0-only *)
(* Copyright (C) 2026 AHMADALIPARR *)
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
Require Import Lia.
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
  rewrite debt_increased. apply Nat.le_succ_diag_r.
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

(* Vector has no stdlib length function; define one. *)
Fixpoint vlength {A : Type} {n : nat} (v : Vector.t A n) : nat :=
  match v with
  | Vector.nil _ => 0
  | Vector.cons _ _ _ v' => S (vlength v')
  end.

(* dot: dependent match on u — exhaustive, structurally decreasing.
   (The two-vector match is non-exhaustive: nil/cons and cons/nil
   are missing. Matching on u with a return clause refines v.) *)
Fixpoint dot (n : nat) (u v : Vector.t nat n) : nat :=
  match u in Vector.t _ n return Vector.t nat n -> nat with
  | Vector.nil _ => fun _ => 0
  | Vector.cons _ x _ xs => fun v => x * Vector.hd v + dot _ xs (Vector.tl v)
  end v.

(* All Fin.t p, as a vector: [0, 1, ..., p-1]. *)
Fixpoint all_fin (p : nat) : Vector.t (Fin.t p) p :=
  match p with
  | 0 => Vector.nil _
  | S p' => Vector.cons _ Fin.F1 _ (Vector.map Fin.FS (all_fin p'))
  end.

(* Column j of B. *)
Definition get_col {n p : nat} (B : Mat n p) (j : Fin.t p) : Vector.t nat n :=
  Vector.map (fun row => Vector.nth row j) B.

(* Result row: dot row against each column of B.
   (The old Fixpoint iterated over B's rows, length n, but the
   result must have length p — a row/column confusion. Mapping
   over the p columns is well-typed.) *)
Definition matmul_row {n p : nat} (row : Vector.t nat n) (B : Mat n p) : Vector.t nat p :=
  Vector.map (fun j => dot n row (get_col B j)) (all_fin p).

Fixpoint matmul {m n p : nat}
  (A : Mat m n) (B : Mat n p) : Mat m p :=
  match A with
  | Vector.nil _ => Vector.nil _
  | Vector.cons _ row _ rows =>
      Vector.cons _ (matmul_row row B) _ (matmul rows B)
  end.

(* ---------- Invariants preserved by rewrite ---------- *)

Definition shape_ok {m n : nat} (M : Mat m n) : Prop :=
  Vector.Forall (fun row => vlength row = n) M.

Lemma vlength_map {A B : Type} {n : nat} (f : A -> B) (v : Vector.t A n) :
  vlength (Vector.map f v) = vlength v.
Proof.
  induction v as [|x n v IH]; simpl; [reflexivity|rewrite IH; reflexivity].
Qed.

Lemma vlength_all_fin (p : nat) : vlength (all_fin p) = p.
Proof.
  induction p as [|p IH]; simpl.
  - reflexivity.
  - rewrite vlength_map. rewrite IH. reflexivity.
Qed.

Lemma matmul_row_length {n p : nat} (row : Vector.t nat n) (B : Mat n p) :
  vlength (matmul_row row B) = p.
Proof.
  unfold matmul_row.
  rewrite vlength_map.
  apply vlength_all_fin.
Qed.

Theorem matmul_shape {m n p : nat} (A : Mat m n) (B : Mat n p) :
  shape_ok (matmul A B).
Proof.
  induction A as [| row m rows IH].
  - constructor.
  - simpl. constructor.
    + apply matmul_row_length.
    + exact IH.
Qed.

(* ---------- Associativity obligation (discharged 2026-11-30) ---------- *)

Definition assoc_obligation (m n p q : nat)
  (A : Mat m n) (B : Mat n p) (C : Mat p q) : Prop :=
  matmul (matmul A B) C = matmul A (matmul B C).

(* The obligation is discharged in Coq by [assoc_obligation_holds].
   It was never Admitted. [open_assoc] is kept so the historical
   debt unit OpenObligation 8 remains nameable. *)

Definition open_assoc : DebtUnit := OpenObligation 8.

(* Pointwise helpers for the associativity proof. *)

Definition vscale (x : nat) {n : nat} (u : Vector.t nat n) : Vector.t nat n :=
  Vector.map (fun y => x * y) u.

Definition vadd {n : nat} (u w : Vector.t nat n) : Vector.t nat n :=
  Vector.map2 Nat.add u w.

Lemma nth_all_fin (n : nat) (i : Fin.t n) :
  Vector.nth (all_fin n) i = i.
Proof.
  induction i as [|n i IH].
  - reflexivity.
  - simpl.
    rewrite (Vector.nth_map Fin.FS (all_fin n) i i eq_refl).
    rewrite IH. reflexivity.
Qed.

Lemma nth_get_col {n p : nat} (B : Mat n p) (j : Fin.t p) (i : Fin.t n) :
  Vector.nth (get_col B j) i = Vector.nth (Vector.nth B i) j.
Proof.
  unfold get_col.
  apply (Vector.nth_map (fun row => Vector.nth row j) B i i eq_refl).
Qed.

Lemma nth_matmul_row {n p : nat}
    (row : Vector.t nat n) (B : Mat n p) (j : Fin.t p) :
  Vector.nth (matmul_row row B) j = dot n row (get_col B j).
Proof.
  unfold matmul_row.
  rewrite (Vector.nth_map (fun k => dot n row (get_col B k))
                          (all_fin p) j j eq_refl).
  rewrite nth_all_fin. reflexivity.
Qed.

Lemma nth_vscale {n : nat} (x : nat) (u : Vector.t nat n) (i : Fin.t n) :
  Vector.nth (vscale x u) i = x * Vector.nth u i.
Proof.
  unfold vscale.
  apply (Vector.nth_map (fun y => x * y) u i i eq_refl).
Qed.

Lemma nth_vadd {n : nat} (u w : Vector.t nat n) (i : Fin.t n) :
  Vector.nth (vadd u w) i = Vector.nth u i + Vector.nth w i.
Proof.
  unfold vadd.
  apply (Vector.nth_map2 Nat.add u w i i i eq_refl eq_refl).
Qed.

Lemma get_col_cons {n p : nat}
    (brow : Vector.t nat p) (brows : Mat n p) (k : Fin.t p) :
  get_col (Vector.cons _ brow _ brows) k
  = Vector.cons _ (Vector.nth brow k) _ (get_col brows k).
Proof.
  unfold get_col. simpl. reflexivity.
Qed.

Lemma vadd_cons {n : nat}
    (a : nat) (u : Vector.t nat n) (b : nat) (w : Vector.t nat n) :
  vadd (Vector.cons _ a _ u) (Vector.cons _ b _ w)
  = Vector.cons _ (a + b) _ (vadd u w).
Proof.
  unfold vadd. simpl. reflexivity.
Qed.

Lemma vscale_cons {n : nat} (x a : nat) (u : Vector.t nat n) :
  vscale x (Vector.cons _ a _ u)
  = Vector.cons _ (x * a) _ (vscale x u).
Proof.
  unfold vscale. simpl. reflexivity.
Qed.

Lemma map_cons {A B : Type} {n : nat}
    (f : A -> B) (x : A) (xs : Vector.t A n) :
  Vector.map f (Vector.cons _ x _ xs)
  = Vector.cons _ (f x) _ (Vector.map f xs).
Proof.
  reflexivity.
Qed.

Lemma dot_cons {n : nat}
    (x : nat) (xs : Vector.t nat n) (y : nat) (ys : Vector.t nat n) :
  dot (S n) (Vector.cons _ x _ xs) (Vector.cons _ y _ ys)
  = x * y + dot n xs ys.
Proof.
  reflexivity.
Qed.

Lemma dot_vadd {n : nat} (u w v : Vector.t nat n) :
  dot n (vadd u w) v = dot n u v + dot n w v.
Proof.
  revert w v.
  induction u as [|a n u IH]; intros w v.
  - rewrite (Vector.nil_spec w), (Vector.nil_spec v). reflexivity.
  - rewrite (Vector.eta w), (Vector.eta v).
    rewrite vadd_cons, !dot_cons, IH.
    lia.
Qed.

Lemma dot_vscale {n : nat} (x : nat) (u v : Vector.t nat n) :
  dot n (vscale x u) v = x * dot n u v.
Proof.
  revert v.
  induction u as [|a n u IH]; intros v.
  - rewrite (Vector.nil_spec v). unfold vscale. simpl. rewrite Nat.mul_0_r. reflexivity.
  - rewrite (Vector.eta v), vscale_cons, !dot_cons, IH.
    lia.
Qed.

Lemma matmul_row_cons {n p : nat}
    (x : nat) (xs : Vector.t nat n)
    (brow : Vector.t nat p) (brows : Mat n p) :
  matmul_row (Vector.cons _ x _ xs) (Vector.cons _ brow _ brows)
  = vadd (vscale x brow) (matmul_row xs brows).
Proof.
  apply Vector.eq_nth_iff.
  intros j1 j2 Heq. subst j2.
  rewrite nth_matmul_row, nth_vadd, nth_vscale, nth_matmul_row.
  rewrite get_col_cons, dot_cons.
  reflexivity.
Qed.

Lemma matmul_cons {m n p : nat}
    (row : Vector.t nat n) (rows : Mat m n) (B : Mat n p) :
  matmul (Vector.cons _ row _ rows) B
  = Vector.cons _ (matmul_row row B) _ (matmul rows B).
Proof.
  reflexivity.
Qed.

Lemma matmul_nil {n p : nat} (B : Mat n p) :
  matmul (Vector.nil (Vector.t nat n)) B = Vector.nil _.
Proof.
  reflexivity.
Qed.

Lemma get_col_nil {p : nat} (j : Fin.t p) :
  get_col (Vector.nil (Vector.t nat p)) j = Vector.nil _.
Proof.
  unfold get_col. simpl. reflexivity.
Qed.

Lemma dot_zero_vec {n : nat} (z v : Vector.t nat n) :
  (forall i, Vector.nth z i = 0) ->
  dot n z v = 0.
Proof.
  revert v.
  induction z as [|a n z IH]; intros v Hz.
  - rewrite (Vector.nil_spec v). reflexivity.
  - pose proof (Hz Fin.F1) as Ha. simpl in Ha.
    rewrite (Vector.eta v), dot_cons, Ha.
    rewrite IH; [lia|].
    intros i. apply (Hz (Fin.FS i)).
Qed.

Lemma dot_matmul_assoc {n p q : nat}
    (row : Vector.t nat n) (B : Mat n p) (C : Mat p q) (j : Fin.t q) :
  dot p (matmul_row row B) (get_col C j)
  = dot n row (get_col (matmul B C) j).
Proof.
  revert row B.
  induction n as [|n IH]; intros row B.
  - rewrite (Vector.nil_spec row), (Vector.nil_spec B).
    rewrite matmul_nil, get_col_nil.
    simpl.
    apply dot_zero_vec.
    intros i. rewrite nth_matmul_row. reflexivity.
  - rewrite (Vector.eta row), (Vector.eta B).
    rewrite matmul_row_cons, dot_vadd, dot_vscale.
    rewrite matmul_cons, get_col_cons, dot_cons, nth_matmul_row.
    rewrite IH. reflexivity.
Qed.


Lemma matmul_row_assoc {n p q : nat}
    (row : Vector.t nat n) (B : Mat n p) (C : Mat p q) :
  matmul_row (matmul_row row B) C = matmul_row row (matmul B C).
Proof.
  apply Vector.eq_nth_iff.
  intros j1 j2 Heq. subst j2.
  rewrite !nth_matmul_row.
  apply dot_matmul_assoc.
Qed.

Theorem assoc_obligation_holds {m n p q : nat}
    (A : Mat m n) (B : Mat n p) (C : Mat p q) :
  assoc_obligation m n p q A B C.
Proof.
  unfold assoc_obligation.
  induction A as [|row m rows IH].
  - reflexivity.
  - simpl. rewrite IH, matmul_row_assoc. reflexivity.
Qed.

(* ---------- Debt conservation ---------- *)

Definition discharged (u : DebtUnit) (L : Ledger) : Prop :=
  ~ List.In u L.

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

(* offset_unique: PROVED (was the single intentional Admitted).
   Arithmetic verified by Z3 first: the negation
   (i1*K+j1 = i2*K+j2, j1,j2 < K, K>0, i1<>i2 or j1<>j2)
   is UNSAT (QF_NIA). The Coq proof uses Nat.div_unique:
   (i*K+j)/K = i when j < K, so the equation forces i1 = i2,
   then j1 = j2 by cancellation. *)
Lemma offset_unique (i1 j1 i2 j2 K : nat)
  (H1 : j1 < K) (H2 : j2 < K)
  (H : idx i1 j1 K = idx i2 j2 K) :
  i1 = i2 /\ j1 = j2.
Proof.
  unfold idx in H.
  destruct (Nat.eq_dec K 0) as [HK0|HK0].
  - subst K. lia.
  - assert (D1 : i1 = (i1 * K + j1) / K).
    { apply Nat.div_unique with (r := j1).
      - exact H1.
      - rewrite Nat.mul_comm. reflexivity. }
    assert (D2 : i2 = (i2 * K + j2) / K).
    { apply Nat.div_unique with (r := j2).
      - exact H2.
      - rewrite Nat.mul_comm. reflexivity. }
    assert (E : i1 = i2).
    { rewrite D1, D2, H. reflexivity. }
    split; [exact E|].
    subst i2.
    apply Nat.add_cancel_l in H. exact H.
Qed.

Theorem debt_after_admits :
  debt_after = 9.
Proof.
  unfold debt_after, debt_count, ledger_after, ledger_before.
  simpl. reflexivity.
Qed.

End ProofDebt.
