# sovereign-finance

Exact money, double-entry accounting, settlement conservation, and
no-arbitrage identities, proved before any stochastic calculus.

Lives at `research/red-functor/sovereign-finance/` in Reimann-Operator.
Its purpose is to introduce new mathematical concepts to
Reimann-Operator, using finance. The concepts here are cloned from
the sovereign-finance repository, which is kept at
https://github.com/AHMADALIPARR/sovereign-finance

## Order of work

1. Double-entry accounting, exact monetary arithmetic, settlement
   conservation, no-arbitrage identities. (This tranche.)
2. Compound interest, net present value, bond pricing, put-call parity,
   portfolio variance, Kelly criterion. (Open proof debt.)
3. Stochastic calculus: Black-Scholes, Ito calculus, martingales,
   convex portfolios, risk measures. (Open proof debt, last.)
4. HK-DSL: Ahmad's handwritten mathematics (T1–T8, validity, NAND
   kernel), core Lean only, closed. See HK-DSL below.

## Representations

Money is exact rational arithmetic (Q), never float.

- `k/` — KCL (ngn/k) semantics. `binary.k` is layer 0, the canonical
  big-endian binary contract, copied byte-identical as received.
  `money.k` is exact Q arithmetic on `(num;den)` pairs; `ledger.k` is
  double-entry and settlement on top of it; `holographic.k` is the
  holographic ledger (any sub-ledger of balanced transactions sums to
  zero; settled + outstanding = opened). KCL is the specification;
  there is no ngn/k binary on this host, so KCL is not executed here.
  The executable checks of the same statements are Coq, Haskell, Z3.
- `coq/` — Coq proofs. `LedgerConservation.v` is the transfer
  (Z and Q), `DoubleEntry.v` the ledger, `Settlement.v` the batch,
  `RoundingBounds.v` exactness, `NoArbitrage.v` the FX round-trip and
  put-call parity identities, `HolographicLedger.v` the holographic
  ledger: any sub-ledger of balanced transactions sums to zero,
  settled + outstanding = opened, seeded with the Reimann-Operator
  obligations (13 opened, 6 settled, 7 outstanding) plus an HK-DSL
  sub-ledger (17 opened, 17 settled, 0 outstanding).
- `lean/` — `Transfer.lean` proves transfer over `Int` with core Lean
  only (no Mathlib). `HKDSL.lean` is Ahmad's handwritten HK-DSL
  mathematics (T1–T8, validity, NAND kernel), also core Lean only:
  17 theorems + 1 helper, `lean` exit 0, no `sorryAx`. The stochastic
  Lean files are open.
- `haskell/` — `Currency.hs`, `Ledger.hs`, `Settlement.hs` are the
  executable `Rational` mirror; `HoloLedger.hs` is the holographic
  ledger mirror; `Check.hs` runs the checks.
- `smt/` — Z3 constraint checks (`QF_LRA` / `QF_NRA`). A Z3 unsat is a
  constraint-consistency check, not a formal proof; the proofs are Coq.
- `audit/` — theorem registry, assumptions, proof debt. Open items are
  listed there, not hidden.

## HK-DSL

Ahmad's handwritten HK-DSL mathematics (email 2026-11-29), integrated
as `lean/HKDSL.lean`: self-contained core Lean v4.19.0, no imports,
no Mathlib. Statements are his verbatim; proofs were repaired to
core-only tactics where the pasted proofs used Mathlib tactics
(`nlinarith`, `norm_num`, `ring`).

- T1: `x0^2 + x1^2 + x2^2 = 1` over Z has exactly 6 integer solutions
  (`qlg_canonical_solves`, `qlg_six_complete`).
- T2: SLA homomorphism `phi` and its diagonal kernel
  (`sla_homomorphism`, `sla_kernel_diagonal`).
- T3: QRA deterministic routing, zero entropy
  (`qra_is_deterministic`, `qra_zero_entropy`).
- T4: tripartite isomorphism (`tripartite_isomorphism`).
- T5: JWT witness evolution reaches absorbing in <= 36 steps
  (`jwt_bounded_lifetime`, witness n = 2).
- T6: Jordan contraction cross-reference
  (`jordan_contraction_rate_cross_ref`) — a proved `True` statement,
  a cross-reference placeholder, not a proved contraction rate.
- T7: scaling factor arithmetic (`scaling_factor_alt`).
- T8: 25-prime seal (`hkdsl_prime_seal_value`, `hkdsl_all_prime`).
- Validity decomposition (`validity_decomposition`), NAND kernel
  (`nand_not`, `nand_and`, `nand_or`), trust seal (`hkdsl_trust_seal`).

Two pasted numbers were incorrect and are corrected in the theorems
(the pasted values were refuted by `native_decide` / `decide` before
correction; see `audit/receipts/sf-023.json`): the 25-prime seal is
2305567963945518424753102147331756070 (not
6170769903263737367820073580), and the T7-alt remainder is 672 (not
512: 1024 * 97 + 512 = 99840). The T7 rational form
`(100000 : Rat) / 1024 = 97.65625` cannot be stated in core Lean
v4.19.0 (`Rat` does not exist there); its content is the proved Nat
identity. `Function.Injective` / `Surjective` / `Bijective`,
`Nat.Prime` and `ExistsUnique` likewise do not exist in core Lean
v4.19.0 and are carried in the file as local standard definitions.

The email's remaining namespaces (QAL, ParrPapers, Mythos,
SnapKittyProofs, BooleE7GKN) and its Prolog attestation are not in
this file: QAL and ParrPapers need Mathlib and contain `sorry`;
Mythos and BooleE7GKN carry Mathlib imports. They are registered as
open proof debt SF-024–SF-026.

## KCL exactness bound

The KCL Q operations are exact while every intermediate fits the host
`int64` and every quotient in `qnorm` is an exact integer below 2^53
(the host float step in the division). The Coq Q proofs are the
unbounded exact reference and carry no such bound.

## License

AGPL-3.0-only. See `LICENSE`.

## Verify

`./verify.sh` — Coq, Lean, Haskell, Z3, plus a sorry/admit and
zero-Python gate. No step is claimed green unless it ran.
