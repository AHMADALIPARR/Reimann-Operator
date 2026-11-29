% SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
% Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
%
% Spectral operator axioms.
% ISO Prolog axioms replacing torch/spectral.py.
%
% The floating-point computation itself lives in the Fortran/C ports
% (kernels/ro_kernels.f90, src/ro_main.c). What is axiomatized here are the
% definitions, the construction rules, the validity conditions, and the
% inequalities the ports must satisfy.
%
% H_BK = -i (x d/dx + 1/2), the Berry-Keating operator.

% --- Hermitian residual ---
% hermitian_residual_is(Residual): Residual = ||D - D*||_F, the Frobenius
% norm of the operator minus its conjugate transpose. A Hermitian operator
% has residual 0. The residual is a non-negative real.
hermitian_residual_nonneg(Residual) :-
    number(Residual),
    Residual >= 0.0.

% hermitian_operator(Residual): the operator is Hermitian exactly when its
% residual is 0.
hermitian_operator(0.0).

% --- eigenvalues ---
% spectral_candidates are the real eigenvalues of a Hermitian operator,
% in ascending order. Eigenvalues of a Hermitian operator are real.
eigenvalues_real(Eigenvalues) :-
    is_list(Eigenvalues),
    forall_member_number(Eigenvalues),
    sorted_ascending(Eigenvalues).

forall_member_number([]).
forall_member_number([X|Xs]) :-
    number(X),
    forall_member_number(Xs).

sorted_ascending([]).
sorted_ascending([_]).
sorted_ascending([A, B|Rest]) :-
    A =< B,
    sorted_ascending([B|Rest]).

% --- Berry-Keating discretization ---
% build_berry_keating_discretization(N, A, B, Theta).
% Constructs the finite-difference Hermitian discretization of H_BK on [A, B]
% with twisted periodic boundary condition
%   B^(1/2) psi(B) = e^(i*Theta) A^(1/2) psi(A).
% Validity: N >= 4 and 0 < A < B.
berry_keating_valid(N, A, B) :-
    integer(N),
    N >= 4,
    number(A), number(B),
    A > 0.0,
    B > A.

% berry_keating_step(N, A, B, Du): Du = ln(B/A) / N, the grid spacing.
berry_keating_step(N, A, B, Du) :-
    berry_keating_valid(N, A, B),
    Du is log(B / A) / N.

% berry_keating_phase(J, N, Theta, PhaseFwd, PhaseBwd).
% The forward phase is exp(i*Theta) at the last index (J = N-1), else 1.
% The backward phase is exp(-i*Theta) at the first index (J = 0), else 1.
% Phases are represented as phase(Real, Imag) pairs.
berry_keating_phase(J, N, Theta, phase(CosT, SinT), phase(1.0, 0.0)) :-
    J =:= N - 1,
    CosT is cos(Theta),
    SinT is sin(Theta).
berry_keating_phase(0, _, Theta, phase(1.0, 0.0), phase(CosT, NegSinT)) :-
    CosT is cos(Theta),
    NegSinT is -sin(Theta).
berry_keating_phase(J, N, _, phase(1.0, 0.0), phase(1.0, 0.0)) :-
    J \= 0,
    J \= N - 1.

% The discretization is Hermitianized: the result is 0.5 * (M + M^H).
% hermitianized(Matrix): the Hermitian part of a matrix.
% (Stated as the defining identity; the ports compute it.)

% --- zeta residual ---
% zeta_residual(Sigma, T, Dps, Residual, Uncertainty).
% Residual = |zeta(Sigma + i*T)| at Dps decimal digits of precision.
% Uncertainty = 10^(-(Dps - 5)).
zeta_residual_uncertainty(Dps, Uncertainty) :-
    number(Dps),
    Uncertainty is 10.0 ** (-(Dps - 5)).

% zeta_residual_nonneg(Residual): a modulus is non-negative.
zeta_residual_nonneg(Residual) :-
    number(Residual),
    Residual >= 0.0.

% --- critical zero reference ---
% verify_critical_zero_reference(K, Dps).
% K is the index of a nontrivial zeta zero, K >= 1. The zero rho satisfies
% Re(rho) = 1/2 (critical line) and |zeta(rho)| = 0 (residual 0).
critical_zero_index_valid(K) :-
    integer(K),
    K >= 1.

% critical_zero_on_line(Real): the real part of a nontrivial zeta zero is 1/2.
critical_zero_on_line(0.5).

% --- spacing statistics ---
% spectral_spacing_statistics(Eigenvalues, Count, MeanSpacing, StdSpacing, MeanRatio).
% Eigenvalues are sorted ascending. Spacings are consecutive differences.
% MeanRatio is the mean of min(s_i, s_{i+1}) / max(s_i, s_{i+1}) over
% positive spacings. With fewer than 3 eigenvalues the spacings are 0 and
% the mean ratio is 0. With fewer than 2 positive spacings the mean ratio is 0.
spacing_degenerate(Count, MeanSpacing, StdSpacing, MeanRatio) :-
    Count < 3,
    MeanSpacing = 0.0,
    StdSpacing = 0.0,
    MeanRatio = 0.0.

% spacing_ratio(S1, S2, R): R = min(S1,S2) / max(S1,S2). In (0, 1].
spacing_ratio(S1, S2, R) :-
    number(S1), number(S2),
    S1 > 0.0, S2 > 0.0,
    R is min(S1, S2) / max(S1, S2),
    R > 0.0,
    R =< 1.0.

% --- Weyl perturbation (adversarial test) ---
% weyl_inequality(MaxShift, WeylBound, Satisfied).
% |lambda_k(D+E) - lambda_k(D)| <= ||E||_2. The bound is satisfied exactly
% when MaxShift =< WeylBound + 1e-12.
weyl_inequality(MaxShift, WeylBound, true) :-
    number(MaxShift), number(WeylBound),
    MaxShift =< WeylBound + 1.0e-12.
weyl_inequality(MaxShift, WeylBound, false) :-
    number(MaxShift), number(WeylBound),
    MaxShift > WeylBound + 1.0e-12.

% weyl_bound_nonneg(WeylBound): a norm is non-negative.
weyl_bound_nonneg(WeylBound) :-
    number(WeylBound),
    WeylBound >= 0.0.

% perturbation_epsilon_default(Epsilon): the default perturbation size.
perturbation_epsilon_default(1.0e-6).
% perturbation_seed_default(Seed): the default deterministic seed.
perturbation_seed_default(42).
