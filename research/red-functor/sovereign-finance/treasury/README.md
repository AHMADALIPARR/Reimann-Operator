# Sovereign Treasury Kernel v0.1

Formally verified financial state transitions with an operational ledger.
The first workstream of the sovereign treasury: money accounted for
correctly under realistic operational conditions, before the continuous
stochastic mathematics (Black-Scholes, Ito) is the blocker.

## What it fixes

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
