-- TreasuryKernel.lean — Sovereign Treasury Kernel v0.1 (Lean mirror).
-- SPDX-License-Identifier: AGPL-3.0-only
-- Copyright (C) 2026 AHMADALIPARR
--
-- Core Lean v4.19.0 mirror of treasury/coq/TreasuryKernel.v. Balances and
-- amounts are Nat here (core Lean has no Rat); the Coq kernel uses Q and
-- the Haskell layer uses Rational. The journal amounts are Int (a debit
-- is -amount, a credit is +amount). The state-machine properties
-- (conservation, authorization, funds, idempotency, atomic journal) are
-- the same. TR-001..TR-005.
--
-- All five checks are combined into one Bool so the proofs case on a
-- single condition. Checks: source and destination exist and share the
-- state's currency, the authorizer owns the source, the source has
-- sufficient funds, the instruction id has not already been posted,
-- source and destination differ.

inductive Currency where
  | USD | EUR | GBP | JPY | CHF
deriving DecidableEq, Repr

abbrev Account := Nat × Nat

structure State where
  currency : Currency
  accounts : List Account
  posted : List Nat
  journal : List (Nat × Int)

def sumAccs : List Account → Nat
  | [] => 0
  | (_, b) :: rest => b + sumAccs rest

def total (st : State) : Nat := sumAccs st.accounts

def findBal : Nat → List Account → Option Nat
  | _, [] => none
  | id, (i, b) :: rest => if i = id then some b else findBal id rest

def updBal : Nat → (Nat → Nat) → List Account → List Account
  | _, _, [] => []
  | id, f, (i, b) :: rest =>
      if i = id then (i, f b) :: rest else (i, b) :: updBal id f rest

structure Instruction where
  instrId : Nat
  src : Nat
  dst : Nat
  amount : Nat
  authorizer : Nat
  instrCurrency : Currency

def authorized (i : Instruction) : Bool := i.authorizer == i.src

def sameCurrency : Currency → Currency → Bool
  | .USD, .USD => true | .EUR, .EUR => true
  | .GBP, .GBP => true | .JPY, .JPY => true
  | .CHF, .CHF => true | _, _ => false

def checksPass (st : State) (i : Instruction) (bs : Nat) : Bool :=
  authorized i && decide (i.amount ≤ bs) &&
  decide (i.instrId ∉ st.posted) &&
  sameCurrency i.instrCurrency st.currency && decide (i.src ≠ i.dst)

def applyInstr (st : State) (i : Instruction) : Option State :=
  match findBal i.src st.accounts, findBal i.dst st.accounts with
  | some bs, some _ =>
      if checksPass st i bs then
        some { currency := st.currency,
               accounts := updBal i.dst (· + i.amount)
                             (updBal i.src (· - i.amount) st.accounts),
               posted := i.instrId :: st.posted,
               journal := (i.src, - (i.amount : Int)) ::
                          (i.dst, (i.amount : Int)) :: st.journal }
      else none
  | _, _ => none

-- --- helpers ---
theorem findBal_le_sum {id : Nat} {accs : List Account} {b : Nat}
    (h : findBal id accs = some b) : b ≤ sumAccs accs := by
  induction accs with
  | nil => simp [findBal] at h
  | cons a rest ih =>
    obtain ⟨i, b0⟩ := a
    by_cases h2 : i = id
    · subst h2; simp [findBal] at h; simp [sumAccs, h]
    · simp [findBal, h2] at h
      have hle := ih h
      simp [sumAccs]; omega

theorem findBal_upd_neq {id1 id2 : Nat} {f : Nat → Nat} {accs : List Account}
    (h : id1 ≠ id2) : findBal id1 (updBal id2 f accs) = findBal id1 accs := by
  induction accs with
  | nil => rfl
  | cons a rest ih =>
    obtain ⟨i, b⟩ := a
    by_cases h2 : i = id2
    · subst h2
      by_cases h1 : i = id1
      · exact absurd h1.symm h
      · simp [updBal, findBal, h1]
    · simp [updBal, findBal, h2, ih]

theorem sum_upd {id : Nat} {f : Nat → Nat} {accs : List Account} {b : Nat}
    (h : findBal id accs = some b) :
    sumAccs (updBal id f accs) = sumAccs accs - b + f b := by
  induction accs with
  | nil => simp [findBal] at h
  | cons a rest ih =>
    obtain ⟨i, b0⟩ := a
    by_cases h2 : i = id
    · subst h2; simp [findBal] at h; simp [updBal, sumAccs, h]; omega
    · simp [findBal, h2] at h
      have hle := findBal_le_sum h
      have ih' := ih h
      simp [updBal, sumAccs, h2]; omega

-- A successful apply gives the new state explicitly.
theorem applyInstr_some {st : State} {i : Instruction} {st' : State}
    (h : applyInstr st i = some st') :
    ∃ bs bd, findBal i.src st.accounts = some bs ∧
             findBal i.dst st.accounts = some bd ∧
             checksPass st i bs = true ∧
             st' = { currency := st.currency,
                     accounts := updBal i.dst (· + i.amount)
                                   (updBal i.src (· - i.amount) st.accounts),
                     posted := i.instrId :: st.posted,
                     journal := (i.src, - (i.amount : Int)) ::
                                (i.dst, (i.amount : Int)) :: st.journal } := by
  unfold applyInstr at h
  cases hs : findBal i.src st.accounts with
  | none => simp [hs] at h
  | some bs =>
    cases hd : findBal i.dst st.accounts with
    | none => simp [hs, hd] at h
    | some bd =>
      by_cases hc : checksPass st i bs = true
      · simp only [hs, hd, hc, if_true] at h
        exact ⟨bs, bd, rfl, rfl, hc, (Option.some.inj h).symm⟩
      · simp only [hs, hd, hc, if_false] at h
        exact absurd h (by simp)

-- --- TR-001: conservation ---
theorem tr001_conservation {st : State} {i : Instruction} {st' : State}
    (h : applyInstr st i = some st') : total st' = total st := by
  obtain ⟨bs, bd, hs, hd, hc, hst⟩ := applyInstr_some h
  unfold checksPass at hc
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
  have hle : i.amount ≤ bs := hc.1.1.1.2
  have hne : i.src ≠ i.dst := hc.2
  have hdst : findBal i.dst (updBal i.src (· - i.amount) st.accounts) = some bd := by
    rw [findBal_upd_neq (h := fun heq => hne heq.symm)]; exact hd
  have hbs : bs ≤ sumAccs st.accounts := findBal_le_sum hs
  have hbd : bd ≤ sumAccs (updBal i.src (· - i.amount) st.accounts) :=
    findBal_le_sum hdst
  have h1 : sumAccs (updBal i.dst (· + i.amount)
                       (updBal i.src (· - i.amount) st.accounts))
          = sumAccs (updBal i.src (· - i.amount) st.accounts) - bd + (bd + i.amount) :=
    sum_upd hdst
  have h2 : sumAccs (updBal i.src (· - i.amount) st.accounts)
          = sumAccs st.accounts - bs + (bs - i.amount) :=
    sum_upd hs
  rw [hst]; simp only [total]
  omega

-- --- TR-002: unauthorized transfers are rejected ---
theorem tr002_unauthorized {st : State} {i : Instruction}
    (h : authorized i = false) : applyInstr st i = none := by
  unfold applyInstr
  cases hs : findBal i.src st.accounts with
  | none => simp [hs]
  | some bs =>
    cases hd : findBal i.dst st.accounts with
    | none => simp [hs, hd]
    | some bd =>
      have hc : checksPass st i bs = false := by
        unfold checksPass; simp [h]
      simp [hs, hd, hc]

-- --- TR-003: insufficient funds are rejected ---
theorem tr003_insufficient {st : State} {i : Instruction} {bs : Nat}
    (h : findBal i.src st.accounts = some bs) (hlt : bs < i.amount) :
    applyInstr st i = none := by
  unfold applyInstr
  rw [h]
  cases hd : findBal i.dst st.accounts with
  | none => simp [hd]
  | some bd =>
    have hc : checksPass st i bs = false := by
      unfold checksPass
      have hle : ¬ (i.amount ≤ bs) := by omega
      simp [hle]
    simp [hd, hc]

-- --- TR-004: idempotency ---
theorem tr004_idempotent {st : State} {i : Instruction} {st' : State}
    (h : applyInstr st i = some st') : applyInstr st' i = none := by
  obtain ⟨bs, bd, hs, hd, hc, hst⟩ := applyInstr_some h
  rw [hst]; unfold applyInstr
  simp only [State.accounts, State.posted, State.currency, State.journal]
  cases hs' : findBal i.src
      (updBal i.dst (· + i.amount)
        (updBal i.src (· - i.amount) st.accounts)) with
  | none => simp [hs']
  | some bs' =>
    cases hd' : findBal i.dst
        (updBal i.dst (· + i.amount)
          (updBal i.src (· - i.amount) st.accounts)) with
    | none => simp [hs', hd']
    | some bd' =>
      have hc' : checksPass
          { currency := st.currency,
            accounts := updBal i.dst (· + i.amount)
                          (updBal i.src (· - i.amount) st.accounts),
            posted := i.instrId :: st.posted,
            journal := (i.src, - (i.amount : Int)) ::
                       (i.dst, (i.amount : Int)) :: st.journal } i bs' = false := by
        unfold checksPass
        simp [List.mem_cons]
      simp [hs', hd', hc']

-- --- TR-005: atomic journal posting ---
def journalSum : List (Nat × Int) → Int
  | [] => 0
  | (_, q) :: rest => q + journalSum rest

theorem tr005_atomic_journal {st : State} {i : Instruction} {st' : State}
    (h : applyInstr st i = some st') :
    st'.journal = (i.src, - (i.amount : Int)) ::
                 (i.dst, (i.amount : Int)) :: st.journal ∧
    journalSum ((i.src, - (i.amount : Int)) ::
                (i.dst, (i.amount : Int)) :: []) = 0 := by
  obtain ⟨bs, bd, hs, hd, hc, hst⟩ := applyInstr_some h
  rw [hst]; constructor
  · rfl
  · simp [journalSum]; omega

-- --- TR-006: concurrency (solvency under interleaved execution) ---
-- A concurrent execution is an interleaved sequence of instructions.
-- A failed instruction is a no-op (the state is unchanged), so a
-- rejected transfer can never break solvency. By induction, any
-- interleaved sequence preserves the total. Nonnegativity is automatic
-- here because balances are Nat (a Nat is never negative); the
-- substantive invariant is the total, and the per-account bound (a
-- transfer never overdraws) is already enforced by the checksPass
-- amount <= bs condition in each step.
def applySeq : List Instruction → State → State
  | [], st => st
  | i :: rest, st =>
      match applyInstr st i with
      | some st' => applySeq rest st'
      | none => applySeq rest st

theorem seq_preserves_total : ∀ (is : List Instruction) (st : State),
    total (applySeq is st) = total st
  | [], st => rfl
  | i :: rest, st => by
      simp only [applySeq]
      cases h : applyInstr st i with
      | none =>
        simp [h]
        exact seq_preserves_total rest st
      | some st' =>
        simp [h]
        have h1 : total st' = total st := tr001_conservation h
        have h2 : total (applySeq rest st') = total st' :=
          seq_preserves_total rest st'
        omega

-- Solvency: the total is preserved AND every balance stays a Nat
-- (nonnegative by type). The total is the checkable part; the
-- per-account nonnegativity is the Nat type itself.
theorem tr006_solvency : ∀ (is : List Instruction) (st : State),
    total (applySeq is st) = total st ∧
    ∀ id b, findBal id (applySeq is st).accounts = some b → 0 ≤ b := by
  intro is st
  constructor
  · exact seq_preserves_total is st
  · intro id b _
    exact Nat.zero_le b
