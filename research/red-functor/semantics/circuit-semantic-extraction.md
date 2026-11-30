<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0 -->
<!-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->

# Circuit Semantic Extraction — `zeta_unfold_node` (ADR-RED-Functor §2)

Canonical source: `research/red-functor/source/zeta_unfold_node.va`
(SHA-256 `285d47e712631df999ee86906092a4efcf01690878c6a3d6bee63acdbeb51ad0`).
This document extracts the semantics of that source. It does not repair it.

## 1. Canonical circuit graph

G = (V, E, P, S)

- **V (electrical nodes):** `{in, out}`. Two terminals. No explicit ground
  reference appears in the module; the branch is floating between `in` and
  `out`.
- **E (branches):** a single branch `b1 = (in, out)`. Both the current
  contribution and the voltage contribution are made on this same branch.
- **P (parameters):** `C_base = 1e-12` (farads), `L_base = 1e-9` (henrys).
  Both are `parameter real` constants.
- **S (variables):**
  - State variable: `V_state`, defined as the branch voltage `V(in, out)`.
  - Auxiliary variable: `freq_shift`, defined algebraically from `V_state`.

## 2. Extracted equations (independent of Verilog-A syntax)

Let `v` denote the branch voltage `V(in, out)` and `i` denote the branch
current `I(in, out)`. Let `f` denote `freq_shift`. The module's analog
block is the following system:

- **(E1)** `V_state = v` (definition of the state variable).
- **(E2)** `f = ln(|v| / (2πe) + 1)` (auxiliary, nonlinear algebraic).
- **(E3)** `i = d/dt (C_base · f · v)` (current contribution).
- **(E4)** `v = L_base · di/dt + f · v` (voltage contribution).

No other nodes, branches, parameters, or contributions exist in the module.

## 3. Simultaneous current and voltage contributions on one branch

Both (E3) and (E4) are contributions on the single branch `b1`. This is
legal Verilog-A syntax, and it has a definite circuit meaning: the branch
carries a voltage source in series and a current source in parallel. In
modified nodal analysis the voltage contribution adds one equation and one
unknown (the current through the voltage source), while the current
contribution adds a term to KCL. The branch is therefore not
overconstrained by syntax alone.

The coupling is what makes it non-trivial. The voltage contribution (E4)
depends on `ddt(I(in, out))` — the time derivative of the branch current
itself — while the current contribution (E3) depends on the branch voltage
through `f(v)`. So (E3) and (E4) are two coupled relations on the same pair
`(v, i)`, not two independent specifications. They are consistent: together
with (E2) they reduce to a single second-order nonlinear ODE for `v`
(see §4), with `i` recovered from (E3). The branch is not overconstrained,
but it is not a simple algebraic constitutive relation either.

## 4. ODE, DAE, implicit relation, or overconstrained?

The branch alone, with `v` and `i` as unknowns and `f` algebraic in `v`,
is a coupled differential system:

- (E3) expresses `i` as a time derivative of a function of `v`.
- (E4) expresses `v` in terms of `di/dt`.

Eliminate `i`. From (E3), `i = C_base · d/dt (f(v)·v)`, so
`di/dt = C_base · d²/dt² (f(v)·v)`, which involves `v''` and `v'`.
From (E4), `L_base · di/dt = v·(1 − f(v))`. Hence the branch imposes

  `C_base · d²/dt² (f(v)·v) = v·(1 − f(v)) / L_base`,

a second-order nonlinear ODE for the branch voltage `v`, with `i`
recovered from (E3). So the branch constitutive relation is an implicit
differential relation (a second-order ODE), not an algebraic law.

Embedded in a circuit, the full system is a DAE: the branch contributes
differential equations (the two `ddt` operators) and algebraic relations
((E1), (E2)), and the external circuit supplies the remaining KCL/KVL
equations that determine `v` and `i`. The DAE index and well-posedness
depend on that external circuit; they cannot be settled from the branch
alone. Verdict: a DAE whose branch core is a second-order nonlinear ODE,
not overconstrained, not a plain ODE in the branch variables alone.

## 5. Dimensional consistency

- (E3): `C_base · f · v` has units F·V = C (charge) if `f` is
  dimensionless, and `ddt` of charge is current (A). The current
  contribution is dimensionally consistent, conditional on `f` being
  dimensionless.
- (E4): `L_base · di/dt` has units H·A/s = V, and `f · v` has units V if
  `f` is dimensionless. The voltage contribution is dimensionally
  consistent, conditional on `f` being dimensionless.
- (E2): **dimensionally inconsistent as written.** `|v|` has units of
  volts; `2πe` is a dimensionless pure number. So `|v| / (2πe)` has units
  of volts, and adding the dimensionless `1.0` to it mixes volts with a
  pure number. The argument of `ln` must be dimensionless; here it is not.
  The logarithm therefore has no defined physical meaning in the source
  as written.

**Corrected model (separately identified, not a repair of the source).**
Introduce an explicit reference voltage `V_ref` (e.g. 1 V) and define

  `f = ln(|v| / (V_ref · 2πe) + 1)`,

so the argument of `ln` is dimensionless. This corrected model lives in
`research/red-functor/semantics/zeta_unfold_node_corrected.va` (to be
written as a separate derivative artifact) and does not replace the
canonical source.

## 6. `freq_shift` is not a frequency

`freq_shift` is the output of `ln`, hence dimensionless (once (E2) is
dimensionally normalized). It has no units of frequency (Hz) and no
interpretation as a physical frequency shift is established by the source.
The name is a label only. It is a dimensionless logarithmic factor that
modulates both the effective capacitance (`C_base · f` in (E3)) and the
effective voltage (`f · v` in (E4)). No physical frequency is inferred
from the name.

## 7. Summary table

| Item | Value |
|---|---|
| Nodes | `in`, `out` |
| Branches | `b1 = (in, out)` (one branch, both contributions) |
| Parameters | `C_base = 1e-12 F`, `L_base = 1e-9 H` |
| State variable | `V_state = v` |
| Auxiliary variable | `freq_shift = f = ln(\|v\|/(2πe) + 1)` |
| Current law | `i = d/dt (C_base · f · v)` |
| Voltage law | `v = L_base · di/dt + f · v` |
| System class | DAE; branch core is a second-order nonlinear ODE for `v` |
| Overconstrained? | No — the two contributions are consistent, defining one ODE |
| Dimensional consistency | (E3), (E4) consistent if `f` dimensionless; (E2) inconsistent as written (ln of a volts quantity) |
| `freq_shift` units | Dimensionless (log factor), not a frequency |
