<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
     Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->
# Thermodynamic Identities (ADR-008 Phase 5)

The second-order thermodynamic identities of the Riemann gas: the variance
of the Hamiltonian and the heat capacity, as exact trace formulas. All
quantities here are derivatives of one intermediate, log Z. Agreement between
them is consistency, not independent verification.

## 1. The identities

Let Z(s) = Tr(exp(-sH)) be the partition function (Phase 4), with s the
inverse temperature (s > 1) and H the prime-mode Hamiltonian. Then:

    U = <H> = -d/ds log Z = sum_p (ln p) / (p^s - 1),
    Var(H) = <H^2> - <H>^2 = d^2/ds^2 log Z
           = sum_p (ln p)^2 * p^s / (p^s - 1)^2,
    C = dU/dT = s^2 * Var(H),

where T = 1/s is the temperature. The heat-capacity formula follows from
C = dU/dT with ds/dT = -s^2 and dU/ds = -Var(H), so C = (-Var(H)) * (-s^2)
= s^2 Var(H). The free energy is F = -ln Z / s and the entropy is
S = s(U - F), as in Phase 4.

Derivation of Var(H): d/ds log Z = -U (Phase 4). Differentiating once more,
d/ds [(ln p)/(p^s - 1)] = -(ln p)^2 p^s / (p^s - 1)^2, so
d^2/ds^2 log Z = sum_p (ln p)^2 p^s / (p^s - 1)^2. The identity
d^2/ds^2 log Z = <H^2> - <H>^2 is the standard fluctuation-dissipation
relation: the second derivative of log Z with respect to the inverse
temperature is the variance of the energy.

## 2. Verified numbers (P64)

Computed independently in C from the P64 prime list (the same 64 primes as
`sedona-k`), and checked against `sedona-k/logs/run-thermo.txt` for logZ, U,
and S (agreement to 1e-12; differences are floating-point summation order):

    s    logZ                U                   S                   Var(H)               C = s^2 Var(H)
    2.0  0.49723035924304143  0.5668427810743075  1.6309159213916564  0.86341498131000516  3.4536599252400206
    3.0  0.18403337990634724  0.16481773695138102  0.6784865907604902  0.17224979442088817  1.5502481497879934
    4.0  0.07910987134000454  0.06366975447524818  0.33378888924099726  0.056055830980761785  0.89689329569218856

Var(H) and C are new here (not in the sedona-k log, which reports logZ, F, U,
S only). They are computed from the same P64 sum as U, by the formulas of
section 1. The heat capacity decreases with s (3.45 at s=2, 1.55 at s=3, 0.90
at s=4): at higher s (lower temperature) the gas freezes out, fluctuations
shrink, and C falls. Var(H) is positive at every s, as a variance must be.

## 3. Same-intermediate agreement is not independent verification

U, Var(H), C, S, and F are all computed from one intermediate, log Z(s)
(or equivalently Z(s)). They are the first and second derivatives of log Z
and combinations thereof. So:

- Computing U from logZ and Var(H) from logZ and finding they satisfy
  C = s^2 Var(H) is a consistency check on the arithmetic. It confirms the
  derivatives were taken correctly. It does not independently verify U, Var(H),
  or C, because all three come from the same logZ.
- Computing S = s(U - F) from U and F and finding it matches the log is the
  same: S is defined from U and F, so agreement is definitional.
- Independent verification means a different method producing the same
  quantity: the exact CRT arithmetic of Phase 2 (a different computation of
  the same integers), the Lean formalization of Phase 8 (a proof, not a
  computation), or a direct trace over occupation states (summing
  exp(-s * sum_p k_p ln p) explicitly, rather than using the closed-form
  geometric series). None of those is done here; this document states the
  identities and the numbers, and marks the verification status honestly.

The K code (`sedona-k/sedona.k`) computes logZ, F, U, S from the same P64
sums. The numbers in section 2 were recomputed in C from the prime list
(a second implementation of the same formulas), which catches transcription
errors but is still the same method. A genuinely independent check (e.g.,
direct occupation-state summation) is future work, not claimed here.

## 4. What this does not claim

- No statement about zeros, the critical line, or analytic continuation.
  Var(H) and C are properties of the gas for Re(s) > 1.
- No finite-size scaling claim. The P64 values are for 64 modes; the
  infinite-prime values differ by the tail (Phase 4, section 3). Var(H) and
  C here are P64 values, not infinite-prime values.
- The heat capacity is the heat capacity at constant volume (the mode
  spectrum is fixed); no pressure-volume work is defined for the Riemann gas.
