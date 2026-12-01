(* ForgeSupply.v — FORGE supply and reservation invariants.
   SPDX-License-Identifier: AGPL-3.0-only
   Copyright (C) 2026 AHMADALIPARR

   FRG-001 (supply): S_t = S_0 + M_t - B_t. Minting increases the
   supply by exactly the minted amount; burning decreases it by exactly
   the burned amount. Burning more than the supply is rejected.
   FRG-002 (reservation): 0 <= R_a <= B_a and A_a = B_a - R_a.
   Reserving increases the reserved amount and decreases the available
   amount by exactly the reserved amount; releasing does the reverse.
   Amounts are Z (exact integers, base units for FRG, minor units for
   fiat). No truncation: every operation checks its bounds.
*)
Require Import ZArith List Bool Lia.
Open Scope Z_scope.

(* --- supply --- *)
Record Supply : Type := mkSupply {
  s0 : Z;
  minted : Z;
  burned : Z
}.

Definition supply (s : Supply) : Z := s0 s + minted s - burned s.

Definition mint (x : Z) (s : Supply) : option Supply :=
  if Z.leb 0 x then Some (mkSupply (s0 s) (minted s + x) (burned s))
  else None.

Definition burn (x : Z) (s : Supply) : option Supply :=
  if Z.leb 0 x then
    if Z.leb x (supply s) then Some (mkSupply (s0 s) (minted s) (burned s + x))
    else None
  else None.

(* FRG-001: the supply identity holds by definition, and mint/burn move
   it by exactly the amount. *)
Theorem frg001_supply_identity : forall s,
  supply s = s0 s + minted s - burned s.
Proof. intros s. reflexivity. Qed.

Theorem frg001_mint : forall x s s',
  mint x s = Some s' -> supply s' = supply s + x.
Proof.
  intros x s s' H. unfold mint in H.
  destruct (Z.leb 0 x) eqn:E; [|discriminate].
  injection H as H. rewrite <- H. unfold supply. simpl. lia.
Qed.

Theorem frg001_burn : forall x s s',
  burn x s = Some s' -> supply s' = supply s - x.
Proof.
  intros x s s' H. unfold burn in H.
  destruct (Z.leb 0 x) eqn:E1; [|discriminate].
  destruct (Z.leb x (supply s)) eqn:E2; [|discriminate].
  injection H as H. rewrite <- H. unfold supply. simpl. lia.
Qed.

Theorem frg001_burn_rejected : forall x s,
  x > supply s -> burn x s = None.
Proof.
  intros x s H. unfold burn.
  destruct (Z.leb 0 x) eqn:E1.
  - destruct (Z.leb x (supply s)) eqn:E2.
    + apply Z.leb_le in E2. lia.
    + reflexivity.
  - reflexivity.
Qed.

(* --- reservation --- *)
Record Reservation : Type := mkReservation {
  bal : Z;
  reserved : Z
}.

Definition available (r : Reservation) : Z := bal r - reserved r.

Definition reserve (x : Z) (r : Reservation) : option Reservation :=
  if Z.leb 0 x then
    if Z.leb x (available r) then Some (mkReservation (bal r) (reserved r + x))
    else None
  else None.

Definition release (x : Z) (r : Reservation) : option Reservation :=
  if Z.leb 0 x then
    if Z.leb x (reserved r) then Some (mkReservation (bal r) (reserved r - x))
    else None
  else None.

(* FRG-002: the reservation invariant. *)
Theorem frg002_available : forall r,
  available r = bal r - reserved r.
Proof. intros r. reflexivity. Qed.

Theorem frg002_reserve : forall x r r',
  0 <= reserved r -> reserved r <= bal r ->
  reserve x r = Some r' ->
  0 <= reserved r' /\ reserved r' <= bal r' /\
  available r' = available r - x.
Proof.
  intros x r r' Hw1 Hw2 H. unfold reserve in H.
  destruct (Z.leb 0 x) eqn:E1; [|discriminate].
  destruct (Z.leb x (available r)) eqn:E2; [|discriminate].
  injection H as H. rewrite <- H. unfold available. simpl.
  apply Z.leb_le in E1. apply Z.leb_le in E2.
  unfold available in E2. split; [lia|]. split; [lia|]. lia.
Qed.

Theorem frg002_release : forall x r r',
  0 <= reserved r -> reserved r <= bal r ->
  release x r = Some r' ->
  0 <= reserved r' /\ reserved r' <= bal r' /\
  available r' = available r + x.
Proof.
  intros x r r' Hw1 Hw2 H. unfold release in H.
  destruct (Z.leb 0 x) eqn:E1; [|discriminate].
  destruct (Z.leb x (reserved r)) eqn:E2; [|discriminate].
  injection H as H. rewrite <- H. unfold available. simpl.
  apply Z.leb_le in E1. apply Z.leb_le in E2.
  split; [lia|]. split; [lia|]. lia.
Qed.

Theorem frg002_reserve_rejected : forall x r,
  x > available r -> reserve x r = None.
Proof.
  intros x r H. unfold reserve.
  destruct (Z.leb 0 x) eqn:E1.
  - destruct (Z.leb x (available r)) eqn:E2.
    + apply Z.leb_le in E2. lia.
    + reflexivity.
  - reflexivity.
Qed.
