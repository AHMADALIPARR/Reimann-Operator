% SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
% Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
%
% Entropy axioms.
% ISO Prolog axioms replacing torch/entropy.py.
%
% Strict separation (never interchange):
%   S(rho) = -Tr(rho log rho)   von Neumann entropy, density operators only.
%   H(p)   = -sum p_i log p_i   Shannon entropy, probability distributions only.
%   r(s)   = |zeta(s)|          zeta residual, a modulus, not an entropy.
%
% The floating-point computation itself lives in the Fortran/C ports
% (kernels/ro_kernels.f90, src/ro_main.c). What is axiomatized here are the
% definitions, the validity conditions, and the bounds.

% --- separation ---
% entropy_kind(S) is one of von_neumann, shannon. r(s) is not an entropy.
entropy_kind(von_neumann).
entropy_kind(shannon).

% never_interchange: S(rho), H(p) and r(s) are three distinct quantities.
% (Stated as the axiom; the ports keep them in separate commands.)

% --- Shannon entropy ---
% shannon_entropy(Probabilities, H).
% H(p) = -sum_i p_i log p_i, with p normalized to sum 1.
% Validity: Probabilities is a non-empty list of finite non-negative numbers
% whose sum is positive.
shannon_valid(Probabilities) :-
    is_list(Probabilities),
    Probabilities \= [],
    forall_finite_nonneg(Probabilities),
    sum_list(Probabilities, Total),
    Total > 0.0.

forall_finite_nonneg([]).
forall_finite_nonneg([X|Xs]) :-
    number(X),
    X >= 0.0,
    forall_finite_nonneg(Xs).

sum_list([], 0.0).
sum_list([X|Xs], S) :-
    sum_list(Xs, S0),
    S is S0 + X.

% shannon_entropy_is(H): Shannon entropy of a distribution is non-negative.
shannon_entropy_nonneg(H) :-
    number(H),
    H >= 0.0.

% shannon_entropy is an alias for spectral_entropy (same definition).
% shannon_entropy_alias(spectral_entropy).

% --- von Neumann entropy ---
% von_neumann_entropy(Rho, S, Tol).
% S(rho) = -Tr(rho log rho) = -sum of (positive eigenvalues * log eigenvalue).
% Default tolerance Tol = 1e-10. Validity of a density operator rho:
%   square, non-empty matrix;
%   Hermitian: ||rho - rho*||_F =< Tol;
%   normalized trace: |Tr(rho) - 1| =< Tol;
%   positive semidefinite: min eigenvalue >= -Tol.
% If there are no positive eigenvalues, S = 0.
von_neumann_default_tol(1.0e-10).

% density_operator_valid(HermResidual, Trace, MinEigenvalue, Tol).
% The four validity conditions, stated on the measured quantities.
density_operator_valid(HermResidual, Trace, MinEigenvalue, Tol) :-
    number(HermResidual), number(Trace), number(MinEigenvalue), number(Tol),
    HermResidual =< Tol,
    abs(Trace - 1.0) =< Tol,
    MinEigenvalue >= -Tol.

% von_neumann_entropy_zero: with no positive eigenvalue, S = 0.
von_neumann_entropy_no_positive(0.0).

% von_neumann_entropy_nonneg(S): von Neumann entropy is non-negative.
von_neumann_entropy_nonneg(S) :-
    number(S),
    S >= 0.0.

% --- entropy bounds ---
% entropy_bounds_check(Entropy, Dim).
% Succeeds exactly when 0 <= Entropy <= log(Dim), within 1e-12, and Dim > 0.
% Dim is the Hilbert-space dimension.
entropy_bounds_check(Entropy, Dim) :-
    integer(Dim),
    Dim > 0,
    number(Entropy),
    Entropy >= -1.0e-12,
    Entropy =< log(Dim) + 1.0e-12.

% entropy_bounds(Entropy, Dim): the same bound, stated directly.
entropy_bounds(Entropy, Dim) :-
    entropy_bounds_check(Entropy, Dim).

% entropy_max(Dim, Max): the maximum entropy of a Dim-dimensional system is log(Dim).
entropy_max(Dim, Max) :-
    integer(Dim),
    Dim > 0,
    Max is log(Dim).
