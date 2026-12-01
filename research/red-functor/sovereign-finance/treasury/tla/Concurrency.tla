---- MODULE Concurrency ----
(*
  Concurrency.tla — TLA+ model of the Sovereign Treasury Kernel
  concurrency (TR-006).
  SPDX-License-Identifier: AGPL-3.0-only
  Copyright (C) 2026 AHMADALIPARR

  Models N accounts and concurrent transfers. A transfer is enabled
  only when the source has sufficient funds, the source and destination
  differ, and the instruction id has not already been posted
  (idempotency). A transfer is atomic: the source is debited and the
  destination is credited in one step, so no interleaving can observe
  a half-applied transfer. The invariant Solvency states that the sum
  of all balances equals the initial total and no balance is negative,
  over every reachable state.

  Checked by TLC (see Concurrency.cfg). The Coq/Lean proofs are in
  treasury/coq/TreasuryKernel.v (tr006) and
  treasury/lean/TreasuryKernel.lean (tr006_solvency); the operational
  STM implementation is treasury/haskell/Concurrency.hs.
*)
EXTENDS Naturals, FiniteSets, TLC

CONSTANTS Accounts, InitBal, MaxAmt, IIds

VARIABLES bal, posted

TypeOK ==
  /\ bal \in [Accounts -> Nat]
  /\ posted \subseteq IIds

Init ==
  /\ bal = [a \in Accounts |-> InitBal]
  /\ posted = {}

Total == Cardinality(Accounts) * InitBal

RECURSIVE SumBal(_)
SumBal(S) == IF S = {} THEN 0
             ELSE LET a == CHOOSE x \in S : TRUE
                  IN  bal[a] + SumBal(S \ {a})

Solvency ==
  /\ \A a \in Accounts : bal[a] >= 0
  /\ SumBal(Accounts) = Total

Transfer(src, dst, amt, iid) ==
  /\ src \in Accounts
  /\ dst \in Accounts
  /\ src /= dst
  /\ amt \in 1..MaxAmt
  /\ amt <= bal[src]
  /\ iid \in IIds
  /\ iid \notin posted
  /\ bal' = [bal EXCEPT ![src] = bal[src] - amt,
                         ![dst] = bal[dst] + amt]
  /\ posted' = posted \cup {iid}

Next ==
  \E src, dst \in Accounts, amt \in 1..MaxAmt, iid \in IIds :
    Transfer(src, dst, amt, iid)

Spec == Init /\ [][Next]_<<bal, posted>>

Inv == TypeOK /\ Solvency

====
