% SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
% Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
%
% Candidate verification metric and ranking axioms.
% ISO Prolog axioms replacing dspy/candidate_optimizer.py.
%
% Policy: no majority-vote promotion of a conjecture into a theorem;
% no use of agent confidence as proof.
%
% A candidate is the term
%   candidate(HypothesisId, Statement, Assumptions, ProvenanceHash,
%             CounterexampleResult, FormalStatus)
% Statement and CounterexampleResult are atoms. Assumptions is a list.
% ProvenanceHash is an atom (64 hex characters when present).
% FormalStatus is one of:
%   unresolved_conjecture, numerically_supported, verified_lemma, refuted.

% --- text helpers (ISO) ---

% nonempty_text(Atom): Atom has at least one character that is not a space.
nonempty_text(Atom) :-
    atom_chars(Atom, Chars),
    member(C, Chars),
    C \= ' '.

% contains_refuted(Atom): Atom contains "REFUTED" in any letter case.
contains_refuted(Atom) :-
    atom_codes(Atom, Codes),
    downcase_codes(Codes, Lower),
    append(_, Suffix, Lower),
    append([114, 101, 102, 117, 116, 101, 100], _, Suffix).

downcase_codes([], []).
downcase_codes([C|Cs], [L|Ls]) :-
    ( C >= 65, C =< 90 -> L is C + 32 ; L = C ),
    downcase_codes(Cs, Ls).

% --- metric components (each at most once) ---

% +0.15  mathematical statement non-empty.
component(candidate(_, Statement, _, _, _, _), 0.15) :-
    nonempty_text(Statement).
% +0.15  assumptions non-empty.
component(candidate(_, _, Assumptions, _, _, _), 0.15) :-
    Assumptions \= [].
% +0.10  provenance hash is 64 characters.
component(candidate(_, _, _, Hash, _, _), 0.10) :-
    atom(Hash),
    atom_length(Hash, 64).
% +0.20  counterexample search result non-empty (and not a refutation).
component(candidate(_, _, _, _, Counter, _), 0.20) :-
    nonempty_text(Counter),
    \+ contains_refuted(Counter).
% +0.40  formal status verified_lemma.
component(candidate(_, _, _, _, _, verified_lemma), 0.40).
% +0.15  formal status numerically_supported.
component(candidate(_, _, _, _, _, numerically_supported), 0.15).

% --- metric ---

% verification_metric(Candidate, Score).
% A refutation scores 0.0. Otherwise Score is the sum of the components,
% capped at 1.0 and rounded to 6 decimal places.
verification_metric(Candidate, 0.0) :-
    Candidate = candidate(_, _, _, _, Counter, _),
    contains_refuted(Counter), !.
verification_metric(Candidate, Score) :-
    findall(W, component(Candidate, W), Weights),
    sum_list(Weights, Sum),
    Capped is min(Sum, 1.0),
    Score is round(Capped * 1000000) / 1000000.

sum_list([], 0.0).
sum_list([W|Ws], S) :-
    sum_list(Ws, S0),
    S is S0 + W.

% --- ranking ---

% select_best(Candidates, TopK, Selected).
% Deterministic ranking by verification metric (descending), ties broken by
% hypothesis id (ascending). Never by agent confidence.
select_best(Candidates, TopK, Selected) :-
    findall(NegScore-Id-C,
            ( member(C, Candidates),
              C = candidate(Id, _, _, _, _, _),
              verification_metric(C, Score),
              NegScore is -Score ),
            Keyed),
    keysort(Keyed, Sorted),
    strip_keys(Sorted, Ranked),
    take(TopK, Ranked, Selected).

strip_keys([], []).
strip_keys([_-_-C|Rest], [C|Cs]) :-
    strip_keys(Rest, Cs).

take(0, _, []) :- !.
take(_, [], []) :- !.
take(N, [X|Xs], [X|Ys]) :-
    N > 0,
    N1 is N - 1,
    take(N1, Xs, Ys).
