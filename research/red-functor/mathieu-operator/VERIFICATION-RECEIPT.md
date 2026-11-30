# Verification Receipt — AWK Negative Regressions

**Date:** 2026-11-30  
**Environment:** sandbox (awk only)  
**Why3 / ngspice / php:** unavailable (package installation blocked by setgroups)

## AWK tests (compile_mathieu.awk)

| Case | Exit code | Result |
|------|-----------|--------|
| Valid single grade | 0 | PASS |
| Duplicate grade | 1 | PASS (rejected) |
| Nonpositive multiplicity | 1 | PASS (rejected) |

Raw stderr:
```
ERROR: duplicate grade 1
ERROR: nonpositive multiplicity at grade 1
```

## WhyML status

`weighted_skew_adjoint`, `b_squared_identity` state component equations.  
`projector_idempotence` and `energy_invariant` still conclude `true`.  
No Why3 process was executed.

## Debt

DEBT_BEFORE: 8  
DEBT_AFTER: 8  
STATUS: OPEN  

No original obligation has been mechanically discharged.
