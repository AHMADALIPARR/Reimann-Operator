<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
     Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->
# Truncation Certificates (ADR-008 Phase 6)

Rigorous bounds on the P64 truncation tail, so Z64(s) is a certified
approximation of zeta(s) with an explicit error. The bounds use only
elementary estimates: a Taylor inequality, an explicit finite prime sum, and
an integral bound. No Prime Number Theorem approximation is used anywhere.
A bound is not a measurement; the measured tail ratio is reported separately
and the bound is checked against it.

## 1. The tail

Z64(s) = prod_{p <= 311} 1/(1 - p^{-s}) is the P64 truncation of
zeta(s) = prod_{p} 1/(1 - p^{-s}) for Re(s) > 1. The tail factor is

    T(s) = zeta(s) / Z64(s) = prod_{p > 311} 1/(1 - p^{-s}).

Taking logarithms,

    ln T(s) = -sum_{p > 311} ln(1 - p^{-s}).

## 2. The bound (rigorous, no PNT)

For 0 <= x <= 1/2, -ln(1 - x) <= x + x^2. (Proof: -ln(1-x) = x + x^2/2 +
x^3/3 + ... <= x + (x^2/2)(1 + x + x^2 + ...) = x + x^2/(2(1-x)) <= x + x^2
when x <= 1/2.) For s >= 2 and p >= 313, p^{-s} <= 313^{-2} < 1/2, so

    ln T(s) <= sum_{p > 311} p^{-s} + sum_{p > 311} p^{-2s}.

Each sum is split at a cutoff N = 100000: the primes 311 < p <= N are summed
explicitly (a finite computation), and the remainder is bounded by the
integral, using that the prime sum is at most the sum over all integers:

    sum_{p > N} p^{-s} <= sum_{n > N} n^{-s} <= int_N^inf x^{-s} dx
                       = N^{1-s} / (s - 1).

No estimate of the prime distribution is used. The Prime Number Theorem is
not invoked, and no PNT-based approximation (such as pi(x) ~ x/ln x or a
Chebyshev bound) appears. The only inputs are the Taylor inequality, the
explicit prime list up to 100000, and the integral bound.

## 3. Certified values

Computed with N = 100000. T_measured = zeta(s)/Z64(s) from the sedona-k log
and the closed forms zeta(2) = pi^2/6, zeta(4) = pi^4/90 (zeta(3) is the
stored numerical reference 1.202056903159594). The bound holds at every s
(T_bound >= T_measured), and it is tight: the explicit prime sum captures
almost all of the tail, and the integral remainder beyond 100000 is tiny.

    s    ln T(s) <=      T(s) <=          T(s) measured     |zeta(s) - Z64(s)| <=
    2.0  0.000479141842  1.00047925665    1.00047005367     0.000787975
    3.0  0.000000795531  1.00000079553    1.00000079549     0.000000956273
    4.0  0.000000001727  1.00000000173    1.00000000173     0.00000000186953

The absolute error bound is Z64(s) * (T_bound - 1). At s = 2 the certified
error is under 0.0008 (the measured error is 0.000772844); at s = 4 it is
under 2e-9. The bound is a certificate: Z64(s) approximates zeta(s) to within
the stated error, proved from the definitions, not from the measured ratio.
The measured ratio is shown only to confirm the bound is tight and correct,
not as the certificate itself.

## 4. What the certificate does and does not do

- It certifies Z64(s) as an approximation of zeta(s) for Re(s) > 1, with an
  explicit rigorous error. It does not certify anything about zeta(s) for
  Re(s) <= 1, where the Euler product does not converge.
- It does not use the Prime Number Theorem, a zero-density estimate, or any
  asymptotic for pi(x). The bound is elementary and unconditional.
- It does not claim zeta(3) has no closed form. zeta(3) is Apéry's constant;
  the statement that it has no known closed form in elementary constants is a
  statement about the current state of knowledge, not a theorem proved here.
  The certificate uses the stored numerical reference for zeta(3) only to
  check tightness, not as an input to the bound.
- The cutoff N = 100000 is a computational choice, not a mathematical one.
  A larger N tightens the bound slightly (the integral remainder shrinks);
  the bound is valid for any N. The primes up to 100000 were enumerated by
  sieve; the sum is a finite exact computation up to floating-point rounding,
  which is far below the bound's slack (the bound exceeds the measured value
  by ~9e-6 at s = 2, against rounding errors of ~1e-15).
