(* TreasuryKernel.v — Sovereign Treasury Kernel v0.1.
   Formally verified financial state transitions with an operational ledger.
   SPDX-License-Identifier: AGPL-3.0-only
   Copyright (C) 2026 AHMADALIPARR

   Model: one currency per state. An account is (id, balance) with balance
   in Q (exact rationals). An instruction carries an id, a source, a
   destination, an amount, an authorizer, and a currency. A transfer is
   applied only when every check passes; otherwise the state is unchanged
   (the instruction is rejected, not partially applied).

   Checks (all must pass):
     (1) amount >= 0
     (2) source and destination exist, and share the state's currency
     (3) the authorizer owns the source account
     (4) the source has sufficient funds (balance >= amount)
     (5) the instruction id has not already been posted (idempotency)
     (6) source and destination differ (no self-transfer)

   Theorems (the production registry TR-001..TR-005):
     TR-001 conservation: a successful transfer preserves the total.
     TR-002 unauthorized: a transfer whose authorizer does not own the
            source is rejected (state unchanged).
     TR-003 insufficient funds: a transfer exceeding the source balance
            is rejected (state unchanged).
     TR-004 idempotency: applying the same instruction twice is the same
            as applying it once.
     TR-005 atomic journal posting: a successful transfer appends exactly
            one balanced journal entry (debit + credit = 0).

   Note on equality: Q's arithmetic is reasoned about with Qeq (==), the
   canonical rational equality, because Qplus's associativity and
   commutativity lemmas are stated for Qeq. The totals compared in TR-001
   are Q values; == is the right equality for rationals.
*)
Require Import QArith List Bool.
Import ListNotations.
Open Scope Q_scope.

Inductive Currency : Type := USD | EUR | GBP | JPY | CHF.

Definition Account : Type := (nat * Q)%type.

Record State : Type := mkState {
  currency : Currency;
  accounts : list Account;
  posted   : list nat;
  journal  : list (nat * Q)
}.

Fixpoint sum_accs (accs : list Account) : Q :=
  match accs with
  | [] => 0
  | (_, b) :: rest => b + sum_accs rest
  end.

Definition total (st : State) : Q := sum_accs (accounts st).

Fixpoint find_bal (id : nat) (accs : list Account) : option Q :=
  match accs with
  | [] => None
  | (i, b) :: rest => if Nat.eq_dec i id then Some b else find_bal id rest
  end.

Fixpoint upd_bal (id : nat) (delta : Q) (accs : list Account) : list Account :=
  match accs with
  | [] => []
  | (i, b) :: rest =>
      if Nat.eq_dec i id then (i, b + delta) :: rest
      else (i, b) :: upd_bal id delta rest
  end.

Record Instruction : Type := mkInstr {
  instr_id : nat;
  src : nat;
  dst : nat;
  amount : Q;
  authorizer : nat;
  instr_currency : Currency
}.

(* The owner of an account is its id's owner map; here the owner is the
   account id itself for the kernel (the operational layer maps ids to
   owners). Authorization means authorizer = src. *)
Definition authorized (i : Instruction) : bool :=
  Nat.eqb (authorizer i) (src i).

Definition same_currency (c1 c2 : Currency) : bool :=
  match c1, c2 with
  | USD, USD => true | EUR, EUR => true
  | GBP, GBP => true | JPY, JPY => true
  | CHF, CHF => true | _, _ => false
  end.

Definition apply (st : State) (i : Instruction) : option State :=
  match find_bal (src i) (accounts st), find_bal (dst i) (accounts st) with
  | Some bs, Some _ =>
      if negb (authorized i) then None
      else if negb (Qle_bool 0 (amount i)) then None
      else if negb (Qle_bool (amount i) bs) then None
      else if in_dec Nat.eq_dec (instr_id i) (posted st) then None
      else if negb (same_currency (instr_currency i) (currency st)) then None
      else if Nat.eq_dec (src i) (dst i) then None
      else Some (mkState (currency st)
                    (upd_bal (dst i) (amount i)
                       (upd_bal (src i) (- amount i) (accounts st)))
                    (instr_id i :: posted st)
                    ((src i, - amount i) :: (dst i, amount i) :: journal st))
  | _, _ => None
  end.

(* --- helpers --- *)
Lemma find_bal_upd_neq : forall id1 id2 delta accs,
  id1 <> id2 -> find_bal id1 (upd_bal id2 delta accs) = find_bal id1 accs.
Proof.
  intros id1 id2 delta accs H. induction accs as [| [i b] rest IH].
  - reflexivity.
  - simpl. destruct (Nat.eq_dec i id2) as [Heq2|Hne2].
    + subst i. simpl. destruct (Nat.eq_dec id2 id1) as [Heq1|Hne1].
      * exfalso. apply H. symmetry. exact Heq1.
      * reflexivity.
    + simpl. destruct (Nat.eq_dec i id1) as [Heq1|Hne1].
      * reflexivity.
      * simpl. rewrite IH. reflexivity.
Qed.

Lemma sum_upd : forall id delta accs b,
  find_bal id accs = Some b ->
  sum_accs (upd_bal id delta accs) == sum_accs accs + delta.
Proof.
  intros id delta accs b H. induction accs as [| [i b0] rest IH]; cbn [find_bal] in H.
  - discriminate.
  - destruct (Nat.eq_dec i id) as [Heq|Hne].
    + subst i. cbn [upd_bal]. destruct (Nat.eq_dec id id) as [_|Hne2].
      * cbn [sum_accs]. ring.
      * exfalso. apply Hne2. reflexivity.
    + cbn [find_bal] in H. cbn [upd_bal]. destruct (Nat.eq_dec i id) as [Heq2|Hne2].
      * exfalso. apply Hne. exact Heq2.
      * cbn [sum_accs]. rewrite (IH H). ring.
Qed.

(* --- TR-001: conservation --- *)
Theorem tr001_conservation : forall st i st',
  apply st i = Some st' -> total st' == total st.
Proof.
  intros st i st' H. unfold apply in H.
  destruct (find_bal (src i) (accounts st)) as [bs|] eqn:E1; [|discriminate].
  destruct (find_bal (dst i) (accounts st)) as [bd|] eqn:E2; [|discriminate].
  destruct (negb (authorized i)) eqn:A; [discriminate|].
  destruct (negb (Qle_bool 0 (amount i))) eqn:B; [discriminate|].
  destruct (negb (Qle_bool (amount i) bs)) eqn:C; [discriminate|].
  destruct (in_dec Nat.eq_dec (instr_id i) (posted st)) as [D|D]; [discriminate|].
  destruct (negb (same_currency (instr_currency i) (currency st))) eqn:E; [discriminate|].
  destruct (Nat.eq_dec (src i) (dst i)) as [Hsd|Hsd]; [discriminate|].
  injection H as H. rewrite <- H. unfold total. simpl.
  rewrite (sum_upd (dst i) (amount i)
            (upd_bal (src i) (- amount i) (accounts st)) bd).
  - rewrite (sum_upd (src i) (- amount i) (accounts st) bs) by exact E1.
    ring.
  - rewrite (find_bal_upd_neq (dst i) (src i) (- amount i) (accounts st)).
    + exact E2.
    + intros Heq. apply Hsd. symmetry. exact Heq.
Qed.

(* --- TR-002: unauthorized transfers are rejected --- *)
Theorem tr002_unauthorized : forall st i,
  authorized i = false -> apply st i = None.
Proof.
  intros st i H. unfold apply, authorized in *.
  destruct (find_bal (src i) (accounts st)) as [bs|]; [|reflexivity].
  destruct (find_bal (dst i) (accounts st)) as [bd|]; [|reflexivity].
  rewrite H. simpl. reflexivity.
Qed.

(* --- TR-003: insufficient funds are rejected --- *)
Theorem tr003_insufficient : forall st i bs,
  find_bal (src i) (accounts st) = Some bs ->
  Qlt bs (amount i) -> apply st i = None.
Proof.
  intros st i bs E H. unfold apply.
  rewrite E.
  destruct (find_bal (dst i) (accounts st)) as [bd|]; [|reflexivity].
  destruct (authorized i) eqn:A; [|reflexivity].
  destruct (Qle_bool 0 (amount i)) eqn:B; [|reflexivity].
  assert (Qle_bool (amount i) bs = false) as C.
  { destruct (Qle_bool (amount i) bs) eqn:C; [|reflexivity].
    apply Qle_bool_iff in C. apply Qlt_not_le in H. contradiction. }
  rewrite C. simpl. reflexivity.
Qed.

(* --- TR-004: idempotency --- *)
Theorem tr004_idempotent : forall st i st',
  apply st i = Some st' -> apply st' i = None.
Proof.
  intros st i st' H. unfold apply in H.
  destruct (find_bal (src i) (accounts st)) as [bs|] eqn:E1; [|discriminate].
  destruct (find_bal (dst i) (accounts st)) as [bd|] eqn:E2; [|discriminate].
  destruct (negb (authorized i)) eqn:A; [discriminate|].
  destruct (negb (Qle_bool 0 (amount i))) eqn:B; [discriminate|].
  destruct (negb (Qle_bool (amount i) bs)) eqn:C; [discriminate|].
  destruct (in_dec Nat.eq_dec (instr_id i) (posted st)) as [D|D]; [discriminate|].
  destruct (negb (same_currency (instr_currency i) (currency st))) eqn:E; [discriminate|].
  destruct (Nat.eq_dec (src i) (dst i)) as [Hsd|Hsd]; [discriminate|].
  injection H as H. rewrite <- H. unfold apply. cbn [accounts posted currency journal].
  destruct (find_bal (src i)
              (upd_bal (dst i) (amount i)
                 (upd_bal (src i) (- amount i) (accounts st)))) as [bs'|];
    [|reflexivity].
  destruct (find_bal (dst i)
              (upd_bal (dst i) (amount i)
                 (upd_bal (src i) (- amount i) (accounts st)))) as [bd'|];
    [|reflexivity].
  destruct (authorized i) eqn:A2; [|reflexivity].
  destruct (Qle_bool 0 (amount i)) eqn:B2; [|reflexivity].
  destruct (Qle_bool (amount i) bs') eqn:C2; [|reflexivity].
  destruct (in_dec Nat.eq_dec (instr_id i) (instr_id i :: posted st)) as [D2|D2].
  - reflexivity.
  - exfalso. apply D2. left. reflexivity.
Qed.

(* --- TR-005: atomic journal posting --- *)
Fixpoint journal_sum (j : list (nat * Q)) : Q :=
  match j with
  | [] => 0
  | (_, q) :: rest => q + journal_sum rest
  end.

Theorem tr005_atomic_journal : forall st i st',
  apply st i = Some st' ->
  journal st' = (src i, - amount i) :: (dst i, amount i) :: journal st /\
  journal_sum ((src i, - amount i) :: (dst i, amount i) :: nil) == 0.
Proof.
  intros st i st' H. unfold apply in H.
  destruct (find_bal (src i) (accounts st)) as [bs|] eqn:E1; [|discriminate].
  destruct (find_bal (dst i) (accounts st)) as [bd|] eqn:E2; [|discriminate].
  destruct (negb (authorized i)) eqn:A; [discriminate|].
  destruct (negb (Qle_bool 0 (amount i))) eqn:B; [discriminate|].
  destruct (negb (Qle_bool (amount i) bs)) eqn:C; [discriminate|].
  destruct (in_dec Nat.eq_dec (instr_id i) (posted st)) as [D|D]; [discriminate|].
  destruct (negb (same_currency (instr_currency i) (currency st))) eqn:E; [discriminate|].
  destruct (Nat.eq_dec (src i) (dst i)) as [Hsd|Hsd]; [discriminate|].
  injection H as H. rewrite <- H. split; [reflexivity|].
  unfold journal_sum. simpl. ring.
Qed.

(* --- TR-006: concurrency (solvency under interleaved execution) --- *)
(* A concurrent execution is an interleaved sequence of instructions.
   A failed instruction is a no-op (the state is unchanged), so a
   rejected transfer can never break solvency. By induction, any
   interleaved sequence preserves the total and keeps every balance
   nonnegative. The operational STM implementation is
   treasury/haskell/Concurrency.hs; the TLA+ model is
   treasury/tla/Concurrency.tla (checked by TLC). *)

(* Q helpers for the nonnegativity argument. *)
Lemma Qle_sub_nonneg : forall a b : Q, Qle a b -> Qle 0 (b - a).
Proof.
  intros a b H.
  assert (H2 : Qle (a + - a) (b + - a)).
  { apply Qplus_le_compat; [exact H | apply Qle_refl]. }
  rewrite Qplus_opp_r in H2.
  exact H2.
Qed.

Lemma Qle_add_nonneg : forall a b : Q, Qle 0 a -> Qle 0 b -> Qle 0 (a + b).
Proof.
  intros a b Ha Hb.
  assert (H2 : Qle (0 + 0) (a + b)).
  { apply Qplus_le_compat; assumption. }
  rewrite Qplus_0_l in H2.
  exact H2.
Qed.

(* The = case for find_bal over upd_bal. *)
Lemma find_bal_upd_eq : forall id delta accs b,
  find_bal id accs = Some b ->
  find_bal id (upd_bal id delta accs) = Some (b + delta).
Proof.
  intros id delta accs b H. induction accs as [| [i b0] rest IH]; cbn [find_bal] in H.
  - discriminate.
  - destruct (Nat.eq_dec i id) as [Heq|Hne].
    + subst i. cbn [upd_bal]. destruct (Nat.eq_dec id id) as [_|Hne2].
      * cbn [find_bal]. destruct (Nat.eq_dec id id) as [_|Hne3].
        -- injection H as Hb. rewrite Hb. reflexivity.
        -- exfalso. apply Hne3. reflexivity.
      * exfalso. apply Hne2. reflexivity.
    + cbn [find_bal] in H. cbn [upd_bal]. destruct (Nat.eq_dec i id) as [Heq2|Hne2].
      * exfalso. apply Hne. exact Heq2.
      * cbn [find_bal]. destruct (Nat.eq_dec i id) as [Heq3|Hne3].
        -- exfalso. apply Hne. exact Heq3.
        -- apply IH. exact H.
Qed.

(* Every balance in the list is nonnegative. *)
Definition AllNonneg (accs : list Account) : Prop :=
  forall id b, find_bal id accs = Some b -> Qle 0 b.

(* A single successful apply preserves nonnegativity. *)
Lemma apply_preserves_nonneg : forall st i st',
  AllNonneg (accounts st) ->
  apply st i = Some st' ->
  AllNonneg (accounts st').
Proof.
  intros st i st' Hnn H. unfold apply in H.
  destruct (find_bal (src i) (accounts st)) as [bs|] eqn:E1; [|discriminate].
  destruct (find_bal (dst i) (accounts st)) as [bd|] eqn:E2; [|discriminate].
  destruct (negb (authorized i)) eqn:A; [discriminate|].
  destruct (negb (Qle_bool 0 (amount i))) eqn:B; [discriminate|].
  destruct (negb (Qle_bool (amount i) bs)) eqn:C; [discriminate|].
  destruct (in_dec Nat.eq_dec (instr_id i) (posted st)) as [D|D]; [discriminate|].
  destruct (negb (same_currency (instr_currency i) (currency st))) eqn:E; [discriminate|].
  destruct (Nat.eq_dec (src i) (dst i)) as [Hsd|Hsd]; [discriminate|].
  injection H as H. rewrite <- H. cbn [accounts].
  (* The checks give: 0 <= amount and amount <= bs. *)
  assert (Hamt : Qle 0 (amount i)).
  { apply Qle_bool_iff. destruct (Qle_bool 0 (amount i)) eqn:B2; [reflexivity|discriminate]. }
  assert (Hle : Qle (amount i) bs).
  { apply Qle_bool_iff. destruct (Qle_bool (amount i) bs) eqn:C2; [reflexivity|discriminate]. }
  assert (Hbs : Qle 0 bs) by (exact (Hnn (src i) bs E1)).
  assert (Hbd : Qle 0 bd) by (exact (Hnn (dst i) bd E2)).
  (* The dst balance after the src update is unchanged (src <> dst). *)
  assert (Hbd' : find_bal (dst i) (upd_bal (src i) (- amount i) (accounts st)) = Some bd).
  { rewrite (find_bal_upd_neq (dst i) (src i) (- amount i) (accounts st)).
    - exact E2.
    - intros Heq. apply Hsd. symmetry. exact Heq. }
  intros id b Hb.
  (* The new balance of id is one of: the old balance (unchanged),
     bs - amount (if id = src), or bd + amount (if id = dst). *)
  destruct (Nat.eq_dec id (dst i)) as [Hdst|Hndst].
  - subst id.
    rewrite (find_bal_upd_eq (dst i) (amount i)
               (upd_bal (src i) (- amount i) (accounts st)) bd) in Hb by exact Hbd'.
    injection Hb as Hb. rewrite <- Hb.
    apply Qle_add_nonneg; assumption.
  - rewrite (find_bal_upd_neq id (dst i) (amount i)
               (upd_bal (src i) (- amount i) (accounts st)) Hndst) in Hb.
    destruct (Nat.eq_dec id (src i)) as [Hsrc|Hnsrc].
    + subst id.
      rewrite (find_bal_upd_eq (src i) (- amount i) (accounts st) bs) in Hb by exact E1.
      injection Hb as Hb. rewrite <- Hb.
      apply Qle_sub_nonneg. exact Hle.
    + rewrite (find_bal_upd_neq id (src i) (- amount i) (accounts st) Hnsrc) in Hb.
      exact (Hnn id b Hb).
Qed.

(* A concurrent execution is an interleaved sequence of instructions.
   A failed instruction leaves the state unchanged. *)
Fixpoint apply_seq (is : list Instruction) (st : State) : State :=
  match is with
  | [] => st
  | i :: rest =>
      match apply st i with
      | Some st' => apply_seq rest st'
      | None => apply_seq rest st
      end
  end.

Theorem seq_preserves_total : forall is st,
  total (apply_seq is st) == total st.
Proof.
  intros is. induction is as [| i rest IH]; intros st; cbn [apply_seq].
  - apply Qeq_refl.
  - destruct (apply st i) as [st'|] eqn:E.
    + eapply Qeq_trans.
      * apply IH.
      * exact (tr001_conservation st i st' E).
    + apply IH.
Qed.

Theorem seq_preserves_nonneg : forall is st,
  AllNonneg (accounts st) -> AllNonneg (accounts (apply_seq is st)).
Proof.
  intros is. induction is as [| i rest IH]; intros st Hnn; cbn [apply_seq].
  - exact Hnn.
  - destruct (apply st i) as [st'|] eqn:E.
    + apply IH. apply (apply_preserves_nonneg st i st' Hnn E).
    + apply IH. exact Hnn.
Qed.

(* TR-006: solvency under any interleaved (concurrent) execution. *)
Theorem tr006_solvency : forall is st,
  AllNonneg (accounts st) ->
  total (apply_seq is st) == total st /\
  AllNonneg (accounts (apply_seq is st)).
Proof.
  intros is st Hnn. split.
  - apply seq_preserves_total.
  - apply seq_preserves_nonneg. exact Hnn.
Qed.
