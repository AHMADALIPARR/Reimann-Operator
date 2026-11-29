% SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
% Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
%
% ADR-007 relational invariants and audit predicates.
%
% Pure ISO Prolog only: no modules, no library imports, no
% implementation-specific builtins. Only ISO arithmetic (is/2,
% =:=/2, mod, //), negation-as-failure (\+/1), and the ISO
% control/database predicates (assertz/1, retract/1, findall/3,
% halt/1) are used, so this file runs under any ISO-conformant
% Prolog, not just SWI-Prolog.
%
% What lives here (relational / finite-domain / symbolic):
%   * Dimension and cardinality: T * O =:= 24, Q * T * O =:= 96,
%     the carrier quotient 96 / 4 =:= 24, context a power of two,
%     central charge c =:= 5 (mod 8).
%   * Status-tier discipline and honesty: every claim has a known
%     tier; an open claim is never asserted as proven.
%   * Content-addressing / embedding: the map is injective
%     (distinct content -> distinct kappa), pi . iota = id, and
%     the embedding is non-empty.
%   * Agreement: independently computed state counts and local
%     subalgebra sizes must agree.
%
% What does NOT live here:
%   * The matrix identity (ST)^3 = p+ S^2, unitarity, spectra,
%     and density. Those are numerical / kernel work, verified in
%     haskell/ (MTC.Verifier). Here we check only the symbolic
%     parameter constraint that makes the anomaly phase
%     well-defined (c = 5 mod 8).
%   * TeX / prose. The paper stays the human-readable
%     specification; this file is the executable oracle.
%
% Each invariant is a predicate that succeeds exactly when the
% witness facts satisfy it. The runner (adr007_check.pl) also
% exercises negative controls: mutated facts that MUST fail the
% corresponding invariant, so the checker is proven to reject
% invalid witnesses rather than vacuously accept them.

% ---- helpers ----

% power_of_two(N): N is a power of two (N >= 1).
power_of_two(1).
power_of_two(N) :-
    N > 1,
    0 is N mod 2,
    M is N // 2,
    power_of_two(M).

% ---- dimension / cardinality ----

% carrier_dim = T * O.
carrier_dim_ok :-
    adr007_param(modality, T),
    adr007_param(context, O),
    adr007_param(carrier_dim, D),
    D is T * O.

% class_count = Q * T * O.
class_count_ok :-
    adr007_param(scope, Q),
    adr007_param(modality, T),
    adr007_param(context, O),
    adr007_param(class_count, N),
    N is Q * T * O.

% carrier quotient: class_count / scope = carrier_dim, exact.
carrier_quotient_ok :-
    adr007_param(class_count, N),
    adr007_param(scope, Q),
    adr007_param(carrier_dim, D),
    0 is N mod Q,
    D is N // Q.

% context O is a power of two (the Z_2^k quotient exists).
context_two_group_ok :-
    adr007_param(context, O),
    power_of_two(O).

% ---- modular relation (symbolic parameter constraint) ----

% Central charge c = 5 (mod 8). The matrix identity
% (ST)^3 = p+ S^2 with p+ = e^{2 pi i c / 8} is verified
% numerically in haskell/; this is the symbolic constraint that
% the anomaly phase is well-defined.
central_charge_ok :-
    adr007_param(central_charge_mod8, C),
    C =:= 5.

% ---- status-tier discipline / honesty ----

% Every claim's status is a known tier.
status_ok :-
    \+ (claim_status(_, S), \+ status_tier(S)).

% Honesty: an open claim is never asserted as proven.
honesty_ok :-
    \+ (claim_status(Claim, open), claim_proven(Claim)).

% ---- content-addressing / embedding ----

% The embedding is non-empty (a vacuous embedding is rejected).
embedding_nonempty_ok :-
    embed(_, _).

% Injectivity: distinct contents map to distinct codes (kappa).
% Equivalently: distinct content -> distinct kappa.
injective_ok :-
    \+ (embed(X, C), embed(Y, C), X \= Y).

% pi . iota = id: projecting an embedded content returns it.
pi_iota_id_ok :-
    \+ (embed(X, C), project(C, Y), Y \= X).

% ---- agreement of independent computations ----

% Independently computed state counts agree.
state_count_ok :-
    state_count(reported, A),
    state_count(recomputed, B),
    A =:= B.

% Independently computed local subalgebra sizes agree.
subalgebra_ok :-
    subalgebra_size(reported, A),
    subalgebra_size(recomputed, B),
    A =:= B.
