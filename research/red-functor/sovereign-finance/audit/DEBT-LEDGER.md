# SF Debt Ledger — sovereign-finance

Source of truth for statuses: `audit/proof-debt.jsonl`.
Toolchain for every Coq verification below: Coq 8.18.0 (OCaml 4.14.1),
`coqc -Q coq SovereignFinance coq/<File>.v` from the clone root.
Hashes are `php -r 'echo hash_file("sha256", "<path>"), PHP_EOL;'`.

## Count

- Initial open: 15 (SF-004, SF-006, SF-009–SF-021)
- Closed by Workstream B (2026-11-29): 8 (SF-004, SF-006, SF-009–SF-014)
- Open now: 7 (SF-015–SF-021) — target ≤ 7 **met**
- Closed total: 15 of 22

## Closed by Workstream B

| SF | Obligation | File + theorem | Receipt | Negative test |
|----|------------|----------------|---------|---------------|
| SF-004 | Rational settlement batch conservation (Q) | `coq/Settlement.v` — `qsettle_batch_conservation` (line 56) | `audit/receipts/sf-004.json` | `qsettle_batch_not_always_zero` (line 80): a nonzero batch does not conserve to zero |
| SF-006 | Cents-floor rounding bounds, incl. negative amounts | `coq/RoundingBounds.v` — `cents_floor_error_nonneg` (90), `cents_floor_error_lt` (98) | `audit/receipts/sf-006.json` | `cents_floor_bound_tight` (130): the 1/200 bound is false, witnessed at x = 1/150 |
| SF-009 | Discounted put-call parity | `coq/PutCallParity.v` — `discounted_put_call_parity` (75), `put_call_parity_from_payoffs` (106) | `audit/receipts/sf-009.json` | `discounted_parity_not_undiscounted` (132): undiscounted parity fails for discounted payoffs |
| SF-010 | Compound-interest recurrence and closed form | `coq/CompoundInterest.v` — `compound_recurrence` (67), `compound_closed_form` (72) | `audit/receipts/sf-010.json` | `compound_not_simple_interest` (122): closed form is not simple interest |
| SF-011 | Net present value, finite discounted sums | `coq/NetPresentValue.v` — `npv_app` (44), `npv_scale` (55), `npv_qsum` (67) | `audit/receipts/sf-011.json` | `npv_not_undiscounted` (97): NPV is not the undiscounted sum at nonzero rate |
| SF-012 | Coupon-bond pricing, zero-rate boundary | `coq/BondPricing.v` — `bond_price_closed` (109), `bond_price_zero_rate` (123) | `audit/receipts/sf-012.json` | `bond_price_zero_rate_needs_principal` (155): at rate 0 the price is not the coupon sum alone |
| SF-013 | Covariance expansion, portfolio variance | `coq/PortfolioVariance.v` — `portfolio_variance_formula` (419) | `audit/receipts/sf-013.json` | `port_var_cross_terms_matter` (587): diagonal-only sum (1/2) is not the variance (1) for two identical unit-weight assets over states [0;1] |
| SF-014 | Kelly objective, concavity, optimum, boundaries | `coq/KellyCriterion.v` — `kelly_marginal_zero` (106), `kelly_optimal_interior` (434), `kelly_boundary_zero` (525), `kelly_boundary_one_increasing` (562) | `audit/receipts/sf-014.json` | `kelly_fraction_outside_not_optimal` (299): f* = -1/2 for b=1, p=1/4, q=3/4 is not >= 0; plus `Fail Check` that f* is not 0, and `Fail Check` that g(0) is not g(1/2) |

## Print Assumptions

- SF-004, SF-006, SF-009–SF-013: **Closed under the global context** for every
  theorem/lemma/example in the file.
- SF-014: Q part (6 theorems) **Closed under the global context**. R part
  (9 theorems/lemmas/examples) is **NOT closed**: each depends on exactly the
  four standard Coq.Reals axioms — `ClassicalDedekindReals.sig_not_dec`,
  `ClassicalDedekindReals.sig_forall_dec`,
  `FunctionalExtensionality.functional_extensionality_dep`,
  `Classical_Prop.classic` — and nothing else. No ad-hoc axioms anywhere.
  See `audit/receipts/sf-014.json`.

## Helper: qsum_app (already registered)

`qsum_app` was proved earlier in `coq/DoubleEntry.v` (line 15, induction + ring)
and was already the last line (22) of `audit/theorem-registry.jsonl` before this
workstream. No duplicate entry was added. Re-verified this session:
`coqc -Q coq SovereignFinance coq/DoubleEntry.v`, exit 0,
Print Assumptions: Closed under the global context.
Receipt: `audit/receipts/qsum_app.json`.

## Still open (out of scope for Workstream B)

| SF | Obligation | File |
|----|------------|------|
| SF-015 | Black-Scholes | `lean/BlackScholes.lean` |
| SF-016 | Ito calculus | `lean/ItoCalculus.lean` |
| SF-017 | Martingales | `lean/Martingale.lean` |
| SF-018 | Convex portfolios | `lean/ConvexPortfolio.lean` |
| SF-019 | Risk measures | `lean/RiskMeasures.lean` |
| SF-020 | KCL execution on ngn/k (no binary on this host) | `k/money.k, k/ledger.k, k/holographic.k` |
| SF-021 | Contracts (Haskell) | `haskell/Contracts.hs` |

## Notes

- SF-009 correction: the first draft of `put_call_parity_from_payoffs` was
  algebraically wrong — (S−K)·d is not S − K·d. The proved version states parity
  via an explicit present-value operator `pv` with named model hypotheses about
  pv/S/K, not about C−P, so the conclusion is not smuggled. The bare identity in
  `coq/NoArbitrage.v` is untouched.
- PortfolioVariance.v carries one benign Ltac warning (bound-variable collision
  on a `change` in `qsum_dsum_swap`); compilation still exits 0.
- No file outside the sovereign-finance clone was modified. Nothing was pushed.
