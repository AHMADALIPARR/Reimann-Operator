# Sovereign Treasury Kernel v0.2

Formally verified financial state transitions with an operational ledger.
The first workstream of the sovereign treasury: money accounted for
correctly under realistic operational conditions, before the continuous
stochastic mathematics (Black-Scholes, Ito) is the blocker.

v0.2 (SOVEREIGN-TREASURY v0.2 — Verified Multi-Asset Settlement Kernel)
fixes the eight v0.1 review findings and adds the FORGE asset model:
fiat money and digital assets distinguished at the type level, with the
supply invariant S_t = S_0 + M_t - B_t and the reservation invariant
0 <= R_a <= B_a, A_a = B_a - R_a.

## v0.2 fixes (v0.1 review findings)

1. `convert` enforces a strictly positive FX rate (returns Maybe;
   a non-positive rate is rejected, not silently applied).
2. Nominal role annotations on Money, Account, Instruction and
   TreasuryState, so cross-currency coercion is a type error.
   KnownCurrency singletons link the type-level currency to the
   value-level Currency, so the journal's asset label is real.
3. Account uniqueness: addAccount rejects a duplicate id.
4. TreasuryState and Account constructors are hidden; state is built
   only through emptyState/addAccount and mutated only through
   applyInstruction. Read-only accessors (stateAccounts, statePosted,
   stateJournal, accountIdOf, ownerOf, balanceOf).
5. Authorization is bound to authenticated principals: a Principal is
   minted only by the treasury (at account creation) or by
   authenticate (which checks the credential stored on the account).
   An Instruction carries a Principal, not a raw string. The credential
   is a plain string here; production must store a hash.
6. Refinement: Haskell replaceFirst updates only the FIRST matching
   account, exactly like Coq/Lean upd_bal. With uniqueness, first-match
   and replace-all coincide on every reachable state.
7. Durable transaction atomicity (TR-014) is NOT claimed here; it needs
   the persistent journal, which is open in the registry.
8. The journal carries transaction-level metadata: instruction id,
   account, asset, signed amount, timestamp and provenance.

## FORGE asset model (FRG-001..FRG-003 closed)

`haskell/ForgeAsset.hs` introduces the universal asset type:
Fiat (USD/EUR/GBP/JPY/CHF), Token (FRG), Asset (FiatAsset Fiat |
DigitalAsset Token), and Quantity (a :: Asset) with a nominal role.
FRG uses exact integer base units at 18 decimals (1 FRG = 10^18);
fiat uses minor units (USD/EUR/GBP/CHF = 100, JPY = 1). Internal
valuation continues in exact rationals.

- FRG-001: S_t = S_0 + M_t - B_t (Coq frg001_*, Lean frg001_*,
  Haskell ForgeCheck 5/5).
- FRG-002: 0 <= R_a <= B_a, A_a = B_a - R_a (Coq frg002_*, Lean
  frg002_*, Haskell ForgeCheck 5/5).
- FRG-003: the universal asset type and precision rules (Haskell
  ForgeCheck 6/6).

FRG-004..FRG-015 are open in `audit/forge-registry.jsonl` (issuance
authorization, burn-to-account binding, FRG transfer, Base Sepolia
reconciliation, resource consumption, fiat/token separation, issuance
cap, audit trail, concurrency, crash recovery, valuation, production
readiness).

## TR-006: concurrency (solvency under interleaved execution)

A concurrent execution is an interleaved sequence of instructions.
A failed instruction is a no-op (the state is unchanged), so a
rejected transfer can never break solvency. By induction, any
interleaved sequence preserves the total and keeps every balance
nonnegative.

- Coq: `tr006_solvency` in `treasury/coq/TreasuryKernel.v`
  (`seq_preserves_total` + `seq_preserves_nonneg`, via
  `apply_preserves_nonneg`). coqc exit 0, no Axiom/Admitted.
- Lean: `tr006_solvency` in `treasury/lean/TreasuryKernel.lean`
  (`seq_preserves_total` by induction on the instruction list).
  Nonnegativity is automatic because balances are Nat. Exit 0,
  [propext, Quot.sound].
- Haskell STM: `treasury/haskell/Concurrency.hs` holds the state in
  a TVar; every transfer runs inside `atomically`, so concurrent
  transfers are serialized by STM. `ConcurrencyCheck.hs`: 8 threads
  x 50 transfers = 400/400 succeeded, total conserved, no negative
  balance, posted count equals successful transfers.
- TLA+: `treasury/tla/Concurrency.tla` models N accounts and
  concurrent transfers; TLC reports "No error has been found"
  (209 distinct states). The deadlock check is off (CHECK_DEADLOCK
  FALSE) because the finite instruction-id set is exhausted by design.

TR-013 (reservations prevent double spending) is the next workstream
in the v0.2 plan, grouped with TR-006 as the concurrency kernel.
TR-007..TR-009/TR-014 (persistent journal) remain open.

## What it fixes (v0.1)

`haskell/Currency.hs` defined `type Money = Rational` and
`transfer a b x = (a - x, b + x)`. Exact, but it enforced nothing:
no currency compatibility, no authorization, no nonnegative amounts,
no account ownership, no available funds. `Ledger.hs` (26 lines) and
`Settlement.hs` (16 lines) are mathematical references, not an
operational layer.

This kernel fixes that:

- `haskell/TreasuryKernel.hs` — `Money` is indexed by currency
  (`Money (c :: Currency)`), so a USD amount cannot be added to a EUR
  amount (a type error). The constructor is hidden; `mkMoney` rejects
  negatives; FX conversion is explicit (`convert`, with a rate).
  `applyInstruction` checks authorization (authorizer owns the source),
  sufficient funds, idempotency (instruction id not already posted),
  and no self-transfer. A successful transfer posts exactly one
  balanced journal entry (debit -x, credit +x).
- `coq/TreasuryKernel.v` — the same state machine over Q, with
  TR-001..TR-005 proved (coqc exit 0, no Axiom commands, no Admitted).
  Conservation is stated with Qeq (==), the canonical rational
  equality, because Qplus's lemmas are stated for Qeq.
- `lean/TreasuryKernel.lean` — the same state machine over Nat
  (core Lean v4.19.0, no Rat), with TR-001..TR-005 proved (exit 0,
  `#print axioms` = [propext, Quot.sound] for all five, zero sorry).
  The journal amounts are Int (debit -amount, credit +amount).

## Production theorem registry

`audit/treasury-registry.jsonl` is the production registry, kept
SEPARATE from the 470 Parr-Folio research statements in
`audit/proof-debt.jsonl`. TR-001..TR-005 are closed by this kernel;
TR-006..TR-015 are open (concurrency, immutability, compensating
entries, replay, reconciliation, consolidation, FX rounding bounds,
reservation, crash recovery, portfolio policy).

## Verification

`verify.sh` runs the treasury step (Coq + Lean + Haskell) and counts
the treasury registry. `make treasury` runs it alone.
`make verify` includes it.
