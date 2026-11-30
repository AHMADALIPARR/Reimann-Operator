<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0 -->
<!-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->

# RED Equilibrium Investigation

**Date:** 2026-11-29.
**Source:** the validated governing equations from the §2 circuit
semantic extraction (`research/red-functor/semantics/circuit-semantic-extraction.md`).

## Governing equations (validated, with Vref)

Constants: C_base = 1e-12 F, L_base = 1e-9 H, Vref = 1 V,
c = Vref * 2 * pi * e = 17.079468445347132 (volts).

```
(E1) V_state = v
(E2) f(v) = ln(|v| / c + 1)                (freq_shift, dimensionless)
(E3) i = d/dt (C_base * f(v) * v)
(E4) v = L_base * di/dt + f(v) * v
```

Define g(v) = f(v) * v (so (E3) is i = C_base * d/dt g(v)).
The system reduces to a single second-order nonlinear ODE for v:

```
C_base * d^2/dt^2 g(v) = v * (1 - f(v)) / L_base
```

State form (x = (v, i)), valid where g'(v) != 0:

```
dv/dt = i / (C_base * g'(v))
di/dt = v * (1 - f(v)) / L_base
```

where g'(v) = f(v) + v*f'(v). Note g is C^1 but not C^2 at 0
(established in the ADR); f itself is not differentiable at 0
(|v| kink), but g'(v) = ln(|v|/c+1) + |v|/(|v|+c) is continuous
with g'(0) = 0.

## Equilibrium condition (residual = 0)

An equilibrium requires dx/dt = 0, i.e. dv/dt = 0 and di/dt = 0:

```
dv/dt = 0  ⟺  i = 0            (provided g'(v) != 0)
di/dt = 0  ⟺  v * (1 - f(v)) = 0  ⟺  v = 0  or  f(v) = 1
```

f(v) = 1 ⟺ ln(|v|/c + 1) = 1 ⟺ |v|/c + 1 = e ⟺ |v| = (e-1)*c.

**Equilibria (derived, not requested):**

| Equilibrium | v0 | i0 | f(v0) | g'(v0) |
|---|---|---|---|---|
| Zero state | 0 | 0 | 0 | 0 |
| Positive | +(e-1)*c = +29.347340269379632 V | 0 | 1 | 1.632120558828558 |
| Negative | -(e-1)*c = -29.347340269379632 V | 0 | 1 | 1.632120558828558 |

f(v0) = 1.000000000000000 confirmed numerically (independent C check).

## Regularity and the zero-state obstruction

**Zero state (0, 0): NONREGULAR — obstruction registered.**

g'(0) = 0, so the denominator C_base*g'(v) in dv/dt vanishes at
v = 0. The state-form ODE is SINGULAR at the zero state: dv/dt =
i / (C_base * g'(v)) blows up (division by zero) there. The vector
field is not defined (let alone differentiable) at (0,0) in the
(v,i) state. **Ordinary linearization is NOT applicable at the zero
state. No Jacobian is manufactured for it.** The zero state is a
candidate equilibrium by the residual condition, but it is NOT
admitted as a physically valid (regular) equilibrium without
further analysis of the singular DAE structure. The obstruction is
the vanishing of g'(v) at v = 0 (equivalently, the C^1-not-C^2
kink of g at 0 propagating into the state-form denominator).

**Nonzero equilibria (±29.347 V, 0): REGULAR.**

g'(v0) = (2e-1)/e = 1.632120558828558 ≠ 0, and f is smooth at
v0 ≠ 0 (|v| is smooth away from 0). The vector field is
differentiable there, so ordinary linearization IS applicable.
These are the equilibria to use for the spectral-defect
computation (the ADR §9 Jacobian A = DT(x0)).

## Linearization at a regular nonzero equilibrium (derived, not manufactured)

At a nonzero equilibrium (v0, 0), the Jacobian of the (v,i) system is:

```
J = [ 0            1/(C_base * g'(v0)) ]
    [ (1-g'(v0))/L_base   0             ]
```

Numerically (C_base = 1e-12, L_base = 1e-9, g'(v0) = 1.632120558828558):

```
J12 = 1/(C*g') = 6.126998e+11
J21 = (1-g')/L = -6.321206e+08
lambda^2 = (1-g')/(L*C*g') = -3.873002e+20
lambda = ± i * 1.967994e+10  rad/s   (purely imaginary)
```

The eigenvalues are purely imaginary: the nonzero equilibria are
CENTERS (marginally stable, oscillatory at ω ≈ 1.968e10 rad/s),
not saddles or nodes. This is a derived property of the regular
equilibria, not an assumption.

**No Jacobian is claimed for the zero state.** The Jacobian above
applies ONLY at the regular nonzero equilibria.

## Existence, uniqueness, initialization, differentiability

- **Existence:** Three equilibria exist (derived above): (0,0),
  (+29.347 V, 0), (-29.347 V, 0). Existence is established by
  solving the residual equations, not assumed.
- **Uniqueness:** The equilibria are NOT unique — there are three.
  The zero state and the two nonzero states are distinct. Any
  spectral-defect computation must specify WHICH equilibrium it
  linearizes about (the regular nonzero ones are the candidates).
- **Consistent initialization:** An initial condition must satisfy
  the DAE constraints (E3)/(E4) at t = 0. At a nonzero equilibrium,
  (v0, 0) is consistent (i = 0, di/dt = 0). At the zero state,
  (0,0) satisfies the residual equations but the state-form ODE is
  singular there, so consistent initialization in the (v,i) state
  form is obstructed (the denominator vanishes).
- **Differentiability:** The vector field is differentiable at the
  nonzero equilibria (f smooth for v ≠ 0, g'(v0) ≠ 0) but NOT at
  the zero state (g'(0) = 0, and g is only C^1 not C^2 at 0).
  Hence linearization is applicable at ±29.347 V and NOT at 0.

## Disposition

- Equilibria DERIVED from the governing equations (residual = 0):
  (0,0), (+29.347340269379632 V, 0), (-29.347340269379632 V, 0).
- Zero state: NONREGULAR equilibrium, obstruction registered
  (g'(0) = 0, state-form ODE singular, linearization NOT applicable).
  NOT admitted as a physically valid regular equilibrium.
- Nonzero equilibria: REGULAR, linearization applicable, centers
  (purely imaginary eigenvalues, ω ≈ 1.968e10 rad/s). These are the
  candidates for the ADR §9 spectral-defect computation.
- No Jacobian was manufactured for the zero state. The Jacobian
  above is derived ONLY at the regular nonzero equilibria.
- The ADR §9 computation (Jacobian A = DT(x0), Krylov) should use
  x0 = (+29.347340269379632 V, 0) or (-29.347340269379632 V, 0),
  NOT the zero state, unless the singular DAE structure at 0 is
  separately resolved.

## Related work

- [sovereign-finance](https://github.com/AHMADALIPARR/sovereign-finance) —
  exact monetary arithmetic (Q), double-entry accounting, settlement
  conservation, and no-arbitrage identities (Coq, KCL, Haskell, Z3).
  The mathematical concepts are cloned into this repository at
  `research/red-functor/sovereign-finance/`.

**Recorded:** 2026-11-29.
