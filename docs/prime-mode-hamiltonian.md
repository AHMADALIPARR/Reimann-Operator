<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
     Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->
# Prime-Mode Hamiltonian (ADR-008 Phase 4)

The Hamiltonian of the Riemann gas: one bosonic mode per prime, with energy
levels k * ln p. Its partition function is the Euler product. Finite (P64),
infinite (all primes), and truncated objects are distinguished throughout.
The Hamiltonian is unbounded; bounded-operator proofs do not apply to it.

## 1. Single mode

For a prime p, the mode is a bosonic oscillator with energy levels

    E_{p,k} = k * ln p,   k = 0, 1, 2, ...

The single-mode Hamiltonian H_p is diagonal in the occupation-number basis
|k>, with H_p |k> = k * ln p |k>. Its partition function at inverse
temperature s (the K code calls s the inverse temperature; s > 1) is

    Tr(exp(-s H_p)) = sum_{k>=0} exp(-s k ln p)
                    = sum_{k>=0} p^{-k s}
                    = 1 / (1 - p^{-s})
                    = z_p(s).

This is the K function `zp:{[p;s]1%(1-powf[p;-s])}` in `sedona-k/sedona.k`.
The mean occupation is the Bose-Einstein number

    n_p = 1 / (p^s - 1),

the K function `nof`. The mode's mean energy is (ln p) * n_p.

## 2. The full Hamiltonian

The full Hamiltonian is the sum over primes of the single-mode Hamiltonians,
acting on the tensor product of the single-mode Fock spaces:

    H = sum_p H_p.

Its partition function is the product of the single-mode partition functions:

    Tr(exp(-s H)) = prod_p Tr(exp(-s H_p))
                  = prod_p 1 / (1 - p^{-s})
                  = zeta(s),   for Re(s) > 1.

The trace is over the Fock space: a basis state is an occupation vector
(k_p)_p with finitely many k_p nonzero, of energy sum_p k_p * ln p, and
exp(-sH) has trace sum over all such vectors of exp(-s * sum_p k_p ln p),
which factors as the Euler product. The identity Tr(exp(-sH)) = zeta(s) holds
for Re(s) > 1, where the product converges absolutely. It does not define
zeta(s) for Re(s) <= 1; analytic continuation is a separate object and is not
constructed here.

## 3. Finite, infinite, truncated

Three distinct objects. Do not conflate them.

**Finite (P64).** The truncated Hamiltonian over the first 64 primes,

    H_64 = sum_{p <= 311} H_p,

with partition function Z64(s) = prod_{p <= 311} 1 / (1 - p^{-s}). This is the
K function `Zof` applied to P64, and it is what `sedona-k` computes. Its
thermodynamics (from `sedona-k/logs/run-thermo.txt`, ngn/k):

    s    logZ                F                    U                   S
    2.0  0.49723035924304143  -0.24861517962152072  0.5668427810743075  1.6309159213916564
    3.0  0.18403337990634724  -0.06134445996878241  0.16481773695138102  0.6784865907604902
    4.0  0.07910987134000454  -0.019777467835001134  0.06366975447524818  0.33378888924099726

with Z64(2) = 1.6441612228341203, Z64(3) = 1.2020559469415657,
Z64(4) = 1.0823232318416076.

**Infinite (all primes).** H = sum over all p, Tr(exp(-sH)) = zeta(s) for
Re(s) > 1. This is the mathematical object the finite truncation approximates.
It is not computed by `sedona-k` (which is finite by construction).

**Truncated (the tail).** Z64(s) is a truncation of zeta(s). The tail is

    zeta(s) / Z64(s) = prod_{p > 311} 1 / (1 - p^{-s}).

Numerically: zeta(2) = pi^2/6 = 1.6449340668482264 against Z64(2) =
1.6441612228341203, so the tail factor at s = 2 is 1.000470...; zeta(4) =
pi^4/90 = 1.0823232337111381 against Z64(4) = 1.0823232318416076, tail factor
1.0000000017.... The tail shrinks as s grows (higher s suppresses large
primes). Z64(3) = 1.2020559469415657 against the stored zeta(3) reference
1.202056903159594. The stored zeta(3) is a numerical reference, not a closed
form: zeta(3) has no known closed form in elementary constants, and none is
claimed here. The closed forms used are zeta(2) = pi^2/6 and zeta(4) =
pi^4/90, both computed in-code in `sedona.k` (`zeta2ref`, `zeta4ref`).

A truncation certificate (Phase 6) bounds the tail rigorously; the numbers
above are the measured values, not bounds.

## 4. Thermodynamic identities (as traces)

With Z(s) = Tr(exp(-sH)) and F = -ln Z / s, U = -d/ds ln Z, S = s(U - F):

    U = sum_p (ln p) / (p^s - 1),
    S = s * (U - F),
    n_p = 1 / (p^s - 1).

These are the K functions `Uof`, `Sof`, `nof`, `Fof`. They are identities
about the same trace, not independent verifications of each other: U, S, and
n_p are all computed from Z(s), so agreement between them is agreement
between different views of one object, not cross-validation. Independent
verification means a different method (e.g., the exact CRT arithmetic of
Phase 2, or the Lean formalization of Phase 8), not a different formula for
the same trace.

## 5. Unboundedness: bounded-operator proofs do not apply

H is unbounded. Its eigenvalues sum_p k_p * ln p grow without bound: for a
fixed prime p, k * ln p -> infinity as k -> infinity, and ln p -> infinity
as p -> infinity. There is no finite bound on the spectrum.

Consequences:

- H is not a bounded linear map. It cannot be represented as `H : H ->L[C] H`
  (the bounded-operator type used for `RiemannDiracOperator.operator` in
  `lean/RiemannDiracOperator.lean`). That model is a bounded approximation,
  not H. Any proof that assumes boundedness (bounded spectral theorem,
  norm estimates, `||D||` bounds) does not apply to H.
- H is essentially self-adjoint on the dense domain of finite-occupation
  vectors (finite linear combinations of number states), with the number
  operator as its natural domain. Self-adjointness for H must be established
  on that domain, not by a bounded-operator argument.
- The truncated H_64 is bounded (finite sum of finite-mode operators, each
  truncated to the P64 modes but still with unbounded k per mode -- note:
  H_64 is still unbounded in k for each of the 64 modes; the truncation is
  in the number of primes, not in the occupation number). A bound on H_64
  requires also a cutoff on k, which `sedona-k` does not impose because the
  partition function sums k to infinity analytically (the geometric series).
  Do not claim H_64 is bounded without stating the k-cutoff.

The Dirac operator in `lean/RiemannDiracOperator.lean` is likewise unbounded
in the Connes-Berry-Keating framework; the `->L[C]` model there is a formal
placeholder, and the `spectral_correspondence` field is a hypothesis. Phase 4
does not change that status.

## 6. What this does not claim

- No statement about zeros of zeta(s) or the critical line. The Hamiltonian
  gives zeta(s) for Re(s) > 1 via the Euler product; the zeros lie in
  0 < Re(s) < 1, outside this construction. The spectral correspondence
  (zeros as eigenvalues) is a hypothesis, not a consequence of H.
- No analytic continuation. zeta(s) for Re(s) <= 1 is not constructed here.
- The CRT decomposition (Phase 3) applies to operators on the finite residue
  space Z/MZ. H acts on the infinite Fock space. The two are different
  operators on different spaces; the CRT decomposition of H is not defined
  here and would need the infinite tensor product (Phase 3 is finite).
