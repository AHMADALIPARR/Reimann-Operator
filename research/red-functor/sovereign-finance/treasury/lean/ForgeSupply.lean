-- ForgeSupply.lean — FORGE supply and reservation invariants (Lean mirror).
-- SPDX-License-Identifier: AGPL-3.0-only
-- Copyright (C) 2026 AHMADALIPARR
--
-- Core Lean v4.19.0 mirror of treasury/coq/ForgeSupply.v. Amounts are
-- Nat (base units for FRG, minor units for fiat). Nat subtraction is
-- truncated, so every theorem carries the bound that makes the
-- subtraction exact (burned <= initial + minted, reserved <= balance).
-- FRG-001 (supply): S_t = S_0 + M_t - B_t.
-- FRG-002 (reservation): 0 <= R_a <= B_a, A_a = B_a - R_a.

structure Supply where
  s0 : Nat
  minted : Nat
  burned : Nat

def supply (s : Supply) : Nat := s.s0 + s.minted - s.burned

def mint (x : Nat) (s : Supply) : Option Supply :=
  some { s0 := s.s0, minted := s.minted + x, burned := s.burned }

def burn (x : Nat) (s : Supply) : Option Supply :=
  if x ≤ supply s then
    some { s0 := s.s0, minted := s.minted, burned := s.burned + x }
  else none

theorem frg001_supply_identity (s : Supply) :
    supply s = s.s0 + s.minted - s.burned := rfl

theorem frg001_mint (x : Nat) (s : Supply) (s' : Supply)
    (hb : s.burned ≤ s.s0 + s.minted)
    (h : mint x s = some s') : supply s' = supply s + x := by
  unfold mint at h
  have h' := Option.some.inj h
  rw [← h']; simp [supply]; omega

theorem frg001_burn (x : Nat) (s : Supply) (s' : Supply)
    (h : burn x s = some s') (hb : s.burned ≤ s.s0 + s.minted) :
    supply s' = supply s - x := by
  unfold burn at h
  by_cases hx : x ≤ supply s
  · simp [hx] at h
    rw [← h]; simp [supply]; omega
  · simp [hx] at h

theorem frg001_burn_rejected (x : Nat) (s : Supply)
    (h : x > supply s) : burn x s = none := by
  unfold burn
  simp [show ¬ (x ≤ supply s) by omega]

structure Reservation where
  bal : Nat
  reserved : Nat

def available (r : Reservation) : Nat := r.bal - r.reserved

def reserve (x : Nat) (r : Reservation) : Option Reservation :=
  if x ≤ available r then
    some { bal := r.bal, reserved := r.reserved + x }
  else none

def release (x : Nat) (r : Reservation) : Option Reservation :=
  if x ≤ r.reserved then
    some { bal := r.bal, reserved := r.reserved - x }
  else none

theorem frg002_available (r : Reservation) :
    available r = r.bal - r.reserved := rfl

theorem frg002_reserve (x : Nat) (r : Reservation) (r' : Reservation)
    (hw1 : 0 ≤ r.reserved) (hw2 : r.reserved ≤ r.bal)
    (h : reserve x r = some r') :
    0 ≤ r'.reserved ∧ r'.reserved ≤ r'.bal ∧
    available r' = available r - x := by
  unfold reserve at h
  by_cases hx : x ≤ available r
  · simp [hx] at h
    rw [← h]; simp [available] at hx ⊢; omega
  · simp [hx] at h

theorem frg002_release (x : Nat) (r : Reservation) (r' : Reservation)
    (hw1 : 0 ≤ r.reserved) (hw2 : r.reserved ≤ r.bal)
    (h : release x r = some r') :
    0 ≤ r'.reserved ∧ r'.reserved ≤ r'.bal ∧
    available r' = available r + x := by
  unfold release at h
  by_cases hx : x ≤ r.reserved
  · simp [hx] at h
    rw [← h]; simp [available] at hx ⊢; omega
  · simp [hx] at h

theorem frg002_reserve_rejected (x : Nat) (r : Reservation)
    (h : x > available r) : reserve x r = none := by
  unfold reserve
  simp [show ¬ (x ≤ available r) by omega]
