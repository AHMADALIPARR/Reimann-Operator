# RED–Mathieu Imaginary-Time Circuit Operator — Status

**Date:** 2026-11-30  
**Status:** Proposed — source artifacts created, verification pending  

## Extracted RED parameters (from RED-EQUILIBRIUM-INVESTIGATION.md)

- C_base = 1e-12 F
- L_base = 1e-9 H
- Vref = 1 V
- c = 17.079468445347132 V
- Regular equilibria: ±29.347340269379632 V
- g'(v0) = 1.632120558828558
- ω0 ≈ 1.967994e10 rad/s
- Zero state: nonregular (g'(0) = 0), excluded from Jacobian analysis

## Artifacts created

- manifests/mathieu_grades.tsv — first five Mathieu grades with multiplicities and energies n-1/8
- awk/compile_mathieu.awk — deterministic RC netlist generator
- why/red_complex_structure.mlw — WhyML skeleton for normalized complex structure
- php/evidence_ledger.php — native PHP SHA-256 append-only ledger

## Debt posture

Initial debt (from PROOF-DEBT-LEDGER.md and APD-64 roots): 8  
Target residual: 4  
Current: 8 (OPEN)  

No obligations have been discharged. Numerical simulation, Why3 discharge, and negative regressions remain pending. No production release altered.

## Next required steps

1. Complete remaining AWK compilers (compile_red.awk, compile_linear.awk, extract_transient.awk).
2. Generate and run ngspice netlists for Models A/B and the RC network.
3. Expand WhyML modules and run Why3.
4. Execute negative regression fixtures.
5. Seal evidence chain and push to remote research branch.
