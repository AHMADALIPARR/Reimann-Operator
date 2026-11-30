# Verification Receipt — RED–Mathieu Implementation Lock

**Date:** 2026-11-30  
**Environment:** sandbox (awk only; Why3, ngspice, PHP absent)

## AWK negative regressions (executed)

Command: `awk -f compile_mathieu.awk`

| Fixture                  | Expected exit | Observed exit |
|--------------------------|---------------|---------------|
| duplicate grade          | 1             | 1             |
| nonpositive multiplicity | 1             | 1             |
| valid two-grade input    | 0             | 0             |

## WhyML / Why3

Source updated (commit dd7d85dc) with explicit weighted skew-adjoint matrix entries, B² identity, and energy invariant algebraic cancellation:
```
(L * i * ((v - q/C) / L)) + ((q/C) - v) * i = 0
```
Why3 not present; no prover results obtained.  
Lemma `projector_idempotence` remains a placeholder.

## SPICE / ngspice

Not executed (ngspice absent).

## PHP evidence chain

Source implements full chain validation under exclusive lock before append.  
PHP not present; no runtime test performed.

## Debt

DEBT_BEFORE: 8  
DEBT_AFTER: 8  
STATUS: OPEN  

No original obligation has met its discharge criteria.  
No fabricated prover or simulator receipts.

## Authorized external environment (pinned)

- Why3: version-pinned Docker image (e.g. why3org/why3:1.7.2).  
- ngspice: pinned Debian package.  
- PHP: php8.2-cli.

Verification receipts from those environments are required before any debt reduction.
