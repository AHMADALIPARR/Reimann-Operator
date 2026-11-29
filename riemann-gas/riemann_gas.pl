% SPDX-License-Identifier: AGPL-3.0-only
% Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
%
% Riemann gas axioms (bosonic primon model, from sedona-k).
% ISO Prolog axioms replacing riemann-gas/riemann_gas.py.
%
%   E(p) = ln p,  beta = s > 1
%   z_p(s) = 1 / (1 - p^{-s})          Euler factor
%   Z_64(s) = prod_{p in P64} z_p(s)   truncated partition function
%   F = -ln(Z)/s
%   U = sum (ln p) / (p^s - 1)
%   S = s (U - F)
%   n_p = 1 / (p^s - 1)
%
% Z_64 is not zeta. The gas is the model; zeta is the reference.
% The floating-point computation itself lives in the Fortran/C ports.
% What is axiomatized here are the definitions, the constants, the
% validity conditions, and the identities the ports must satisfy.

% --- constants ---
% goldilocks_prime(Prime): the Goldilocks prime, as a decimal atom.
goldilocks_prime('18446744069414584321').
% epsilon_fold(Fold): the epsilon fold constant.
epsilon_fold(4294967295).

% --- the 64 primes ---
% p64(Primes): the first 64 primes, 2 through 311, in order.
p64([2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67,
     71, 73, 79, 83, 89, 97, 101, 103, 107, 109, 113, 127, 131, 137, 139, 149,
     151, 157, 163, 167, 173, 179, 181, 191, 193, 197, 199, 211, 223, 227, 229,
     233, 239, 241, 251, 257, 263, 269, 271, 277, 281, 283, 293, 307, 311]).

% p64_count(Count): there are 64 primes.
p64_count(64).
% p64_first(First): the first prime is 2.
p64_first(2).
% p64_last(Last): the last prime is 311.
p64_last(311).

% p64_member(P): P is one of the 64 primes.
p64_member(P) :-
    p64(Primes),
    member(P, Primes).

% --- Euler factor ---
% euler_factor(P, S, Z): Z = z_p(s) = 1 / (1 - p^{-s}).
% P is a prime, S is a real with S > 1 (or a complex with Re(S) > 1).
euler_factor(P, S, Z) :-
    number(P), number(S),
    S > 1.0,
    Z is 1.0 / (1.0 - P ** (-S)).

% euler_factor_gt_one(P, S, Z): every Euler factor exceeds 1 for s > 1.
euler_factor_gt_one(P, S, Z) :-
    euler_factor(P, S, Z),
    Z > 1.0.

% --- partition function ---
% partition_valid(S): the Riemann gas partition requires s > 1.
partition_valid(S) :-
    number(S),
    S > 1.0.

% partition_factor(P, S, F): the factor contributed by prime P at s.
partition_factor(P, S, F) :-
    euler_factor(P, S, F).

% log_z_is(LogZ): LogZ = ln Z(s), the log partition function.
% (Stated as the defining identity; the ports compute it.)

% --- thermodynamics ---
% free_energy(LogZ, S, F): F = -ln(Z)/s.
free_energy(LogZ, S, F) :-
    number(LogZ), number(S),
    S > 1.0,
    F is -LogZ / S.

% mean_energy_term(P, S, Term): the term (ln p) / (p^s - 1) for prime P.
mean_energy_term(P, S, Term) :-
    number(P), number(S),
    S > 1.0,
    Term is log(P) / (P ** S - 1.0).

% entropy(FreeEnergy, MeanEnergy, S, Entropy): S = s (U - F).
entropy_value(FreeEnergy, MeanEnergy, S, Entropy) :-
    number(FreeEnergy), number(MeanEnergy), number(S),
    S > 1.0,
    Entropy is S * (MeanEnergy - FreeEnergy).

% occupation(P, S, N): n_p = 1 / (p^s - 1), the mean occupation of mode p.
occupation(P, S, N) :-
    number(P), number(S),
    S > 1.0,
    N is 1.0 / (P ** S - 1.0).

% occupation_positive(P, S, N): occupations are positive for s > 1.
occupation_positive(P, S, N) :-
    occupation(P, S, N),
    N > 0.0.

% row(S, LogZ, FreeEnergy, MeanEnergy, Entropy): the thermodynamic row.
% Entropy = S * (MeanEnergy - FreeEnergy).
row(S, LogZ, FreeEnergy, MeanEnergy, Entropy) :-
    number(S), number(LogZ), number(FreeEnergy), number(MeanEnergy),
    S > 1.0,
    Entropy is S * (MeanEnergy - FreeEnergy).

% --- zeta (reference, not the gas) ---
% zeta_series_valid(S): the Dirichlet series requires Re(s) > 1.
% zeta_euler_valid(S): the Euler product requires Re(s) > 1.
zeta_series_valid(S) :-
    number(S),
    S > 1.0.
zeta_euler_valid(S) :-
    number(S),
    S > 1.0.

% z64_is_not_zeta: Z_64 is the truncated product over P64, not zeta.
% The gap zeta(s) - Z_64(s) is positive and is reported, never hidden.
% (Stated as the axiom; the ports print both and the gap.)

% --- zeta reference values ---
% zeta_reference(S, Value): stored reference values for the gap comparison.
% zeta(2) = pi^2/6, zeta(4) = pi^4/90 (closed forms).
% zeta(3) = 1.202056903159594 is a STORED reference, not a closed form.
zeta_reference(2, Value) :-
    Value is 3.141592653589793 ** 2 / 6.0.
zeta_reference(3, 1.202056903159594).
zeta_reference(4, Value) :-
    Value is 3.141592653589793 ** 4 / 90.0.

% gap_positive(S, Z64, ZetaRef, Gap): the gap zeta(s) - Z_64(s) is positive.
gap_positive(S, Z64, ZetaRef, Gap) :-
    zeta_reference(S, ZetaRef),
    number(Z64),
    Gap is ZetaRef - Z64,
    Gap > 0.0.
