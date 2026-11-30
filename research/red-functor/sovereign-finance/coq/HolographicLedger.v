(* HolographicLedger.v — a double-entry ledger for Reimann-Operator *)
(* proof debt, built on the sovereign-finance Q machinery. *)
(* SPDX-License-Identifier: AGPL-3.0-only *)
(* Copyright (C) 2026 AHMADALIPARR *)
(*
  Holographic property: every transaction is balanced, so ANY sub-ledger
  (any subset of transactions — one gate, one RED item, the whole book)
  satisfies the same conservation law as the whole. The part mirrors
  the whole; that is the holography.
  Accounts: one proof obligation = 1 unit of debt. Opening = +1 debit
  to the obligation; settling = -1 credit, to "settled" if discharged,
  to "outstanding" if still open. Settled + outstanding = opened.
  Seed statuses are as attested in the 2026-11-29 audit (main chat) and
  the RED record in this repo; nothing else is claimed.
  HK-DSL sub-ledger (2026-11-29): Ahmad's handwritten HK-DSL theorems,
  proved in lean/HKDSL.lean (core Lean v4.19.0, no Mathlib, exit 0,
  no sorryAx). They form their own sub-ledger — 17 opened, 17 settled,
  0 outstanding — and by debt_conservation satisfy the same law as the
  Reimann seed, without touching it. One entry (T6, the Jordan
  contraction cross-reference) is a proved `True` statement, a
  cross-reference placeholder, not a proved contraction rate; it is
  listed as settled because its Lean statement is proved, and the
  caveat is recorded in lean/HKDSL.lean and audit/proof-debt.jsonl.
*)

From Coq Require Import QArith Qring List String.
Import ListNotations.
From SovereignFinance Require Import LedgerConservation DoubleEntry.
Open Scope Q_scope.
Open Scope string_scope.

Definition obligation := (string * bool)%type.

Definition debt_opened (os : list obligation) : Q :=
  qsum (map (fun _ => 1%Q) os).

Definition debt_settled (os : list obligation) : Q :=
  qsum (map (fun o : obligation => if snd o then 1%Q else 0%Q) os).

Definition debt_outstanding (os : list obligation) : Q :=
  qsum (map (fun o : obligation => if snd o then 0%Q else 1%Q) os).

Lemma qsum_map_add :
  forall (f g : obligation -> Q) (os : list obligation),
    (qsum (map (fun o => f o + g o) os)
     == qsum (map f os) + qsum (map g os))%Q.
Proof.
  intros f g os. induction os as [|o os IH]; simpl.
  - ring.
  - rewrite IH. ring.
Qed.

Lemma qsum_map_ext :
  forall (f g : obligation -> Q) (os : list obligation),
    (forall o, In o os -> (f o == g o)%Q) ->
    (qsum (map f os) == qsum (map g os))%Q.
Proof.
  intros f g os H. induction os as [|o os IH]; simpl.
  - ring.
  - rewrite (H o (or_introl eq_refl)). rewrite IH.
    + ring.
    + intros x Hx. apply H. right. exact Hx.
Qed.

Theorem debt_conservation :
  forall os : list obligation,
    (debt_settled os + debt_outstanding os == debt_opened os)%Q.
Proof.
  intros os.
  rewrite <- (qsum_map_add
    (fun o : obligation => if snd o then 1%Q else 0%Q)
    (fun o : obligation => if snd o then 0%Q else 1%Q) os).
  apply (qsum_map_ext
    (fun o : obligation => (if snd o then 1%Q else 0%Q) + (if snd o then 0%Q else 1%Q))
    (fun _ => 1%Q)).
  intros [n d] _. destruct d; simpl; ring.
Qed.

Theorem holographic_subledger :
  forall txs sub : list (list Q),
    incl sub txs ->
    (forall tx, In tx txs -> balanced tx) ->
    (qsum (List.concat sub) == 0)%Q.
Proof.
  intros txs sub Hincl Hbal.
  apply ledger_conservation.
  intros tx Hin. apply Hbal. apply Hincl. exact Hin.
Qed.

Definition reimann_obligations : list obligation :=
  [ ("Gate 1 thermodynamic differentiation", true)
  ; ("Gate 2 truncation bounds", true)
  ; ("Gate 3 H1-H4 trace identity steps", true)
  ; ("Gate 3 H5 density", false)
  ; ("Gate 3 H6 symmetry", false)
  ; ("Gate 6 operator equivalence", false)
  ; ("Gate 7 Klong runtime", false)
  ; ("Gate 8 resolvent chain", true)
  ; ("APD64 proof debt", true)
  ; ("crt_fun_unique", true)
  ; ("RED O_log glyph", false)
  ; ("RED section 9 equilibrium x0", false)
  ; ("RED section 3 forward functor", false)
  ].

Theorem seed_opened :
  (debt_opened reimann_obligations == 13)%Q.
Proof. vm_compute. reflexivity. Qed.

Theorem seed_settled :
  (debt_settled reimann_obligations == 6)%Q.
Proof. vm_compute. reflexivity. Qed.

Theorem seed_outstanding :
  (debt_outstanding reimann_obligations == 7)%Q.
Proof. vm_compute. reflexivity. Qed.

Definition hkdsl_obligations : list obligation :=
  [ ("T1a qlg_canonical_solves", true)
  ; ("T1b qlg_six_complete", true)
  ; ("T2 sla_homomorphism", true)
  ; ("T2b sla_kernel_diagonal", true)
  ; ("QRA qra_is_deterministic", true)
  ; ("T3 qra_zero_entropy", true)
  ; ("T4 tripartite_isomorphism", true)
  ; ("T5 jwt_bounded_lifetime", true)
  ; ("T6 jordan_contraction_rate_cross_ref", true)
  ; ("T7 scaling_factor_alt", true)
  ; ("T8 hkdsl_prime_seal_value", true)
  ; ("T8 hkdsl_all_prime", true)
  ; ("validity_decomposition", true)
  ; ("NAND nand_not", true)
  ; ("NAND nand_and", true)
  ; ("NAND nand_or", true)
  ; ("hkdsl_trust_seal", true)
  ].

Theorem hkdsl_seed_opened :
  (debt_opened hkdsl_obligations == 17)%Q.
Proof. vm_compute. reflexivity. Qed.

Theorem hkdsl_seed_settled :
  (debt_settled hkdsl_obligations == 17)%Q.
Proof. vm_compute. reflexivity. Qed.

Theorem hkdsl_seed_outstanding :
  (debt_outstanding hkdsl_obligations == 0)%Q.
Proof. vm_compute. reflexivity. Qed.

Print Assumptions debt_conservation.
Print Assumptions holographic_subledger.
Print Assumptions seed_outstanding.
Print Assumptions hkdsl_seed_outstanding.
