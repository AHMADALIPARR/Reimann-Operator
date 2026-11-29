% SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
% Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
%
% ADR-007 strict checker (pure ISO Prolog).
%
% Loads the witness facts (adr007_facts.pl) and the invariant
% predicates (adr007_invariants.pl), then:
%   * runs every positive invariant check (each must succeed), and
%   * runs every negative control: a mutated fact set that MUST
%     fail the corresponding invariant, proving the checker rejects
%     invalid witnesses instead of vacuously accepting them.
%
% Exits 0 only when every positive check passes and every negative
% control is rejected. Any other outcome exits 1.
%
% Usage (from the repo root):
%   swipl prolog/adr007_check.pl
%
% Pure ISO Prolog only; see adr007_invariants.pl for the rules.

:- consult('prolog/adr007_facts.pl').
:- consult('prolog/adr007_invariants.pl').
:- initialization(main).

:- dynamic failed/1.

% ---- entry point ----

main :-
    write('ADR-007 pure ISO Prolog checker'), nl,
    run_positive_checks,
    run_negative_controls,
    findall(N, failed(N), Fs),
    list_length(Fs, NF),
    (   NF =:= 0
    ->  write('adr007-check: all checks passed'), nl, halt(0)
    ;   write('adr007-check: '), write(NF), write(' check(s) failed'), nl,
        halt(1)
    ).

% list_length(List, N): N is the length of List (ISO helper).
list_length([], 0).
list_length([_|T], N) :- list_length(T, M), N is M + 1.

% ---- positive checks ----

% check(Name, Goal): run Goal, record PASS/FAIL.
check(Name, Goal) :-
    (   call(Goal)
    ->  write('[PASS] '), write(Name), nl
    ;   write('[FAIL] '), write(Name), nl,
        assertz(failed(Name))
    ).

run_positive_checks :-
    check('carrier_dim T*O =:= 24', carrier_dim_ok),
    check('class_count Q*T*O =:= 96', class_count_ok),
    check('carrier quotient 96/4 =:= 24', carrier_quotient_ok),
    check('context O is a power of two', context_two_group_ok),
    check('central charge c =:= 5 (mod 8)', central_charge_ok),
    check('status tiers known', status_ok),
    check('honesty: open never proven', honesty_ok),
    check('embedding non-empty', embedding_nonempty_ok),
    check('embedding injective (distinct content -> distinct kappa)', injective_ok),
    check('pi . iota = id', pi_iota_id_ok),
    check('state counts agree', state_count_ok),
    check('subalgebra sizes agree', subalgebra_ok).

% ---- negative controls (mutations that MUST be rejected) ----

% reject_check(Name, Setup, Cleanup, Goal): apply Setup (a mutation),
% then Goal must FAIL (the checker rejects the mutated witness).
% Cleanup always runs when Setup succeeded. The control passes iff
% Goal failed; a Setup failure is itself recorded as a FAIL so the
% run never aborts mid-way.
reject_check(Name, Setup, Cleanup, Goal) :-
    (   call(Setup)
    ->  (   call(Goal)
        ->  write('[FAIL] '), write(Name), write(' (mutation NOT rejected)'), nl,
            assertz(failed(Name))
        ;   write('[PASS] '), write(Name), write(' (mutation rejected)'), nl
        ),
        call(Cleanup)
    ;   write('[FAIL] '), write(Name), write(' (setup failed)'), nl,
        assertz(failed(Name))
    ).

run_negative_controls :-
    % A non-injective map: a second content sharing code 1.
    % pi . iota = id and injectivity must both fail.
    reject_check('reject non-injective embed (two contents, one code)',
                 assertz(embed(g, 1)),
                 retract(embed(g, 1)),
                 injective_ok),
    reject_check('reject non-injective embed via pi.iota',
                 assertz(embed(g, 1)),
                 retract(embed(g, 1)),
                 pi_iota_id_ok),
    % A constant map: three new contents all to code 1.
    reject_check('reject constant embed',
                 (assertz(embed(h, 1)), assertz(embed(i, 1)), assertz(embed(j, 1))),
                 (retract(embed(h, 1)), retract(embed(i, 1)), retract(embed(j, 1))),
                 injective_ok),
    % An open claim asserted as proven (honesty violation).
    reject_check('reject open claim asserted as proven',
                 assertz(claim_proven(universality_pu576)),
                 retract(claim_proven(universality_pu576)),
                 honesty_ok),
    % A wrong carrier dimension (T*O =/= 24).
    reject_check('reject wrong carrier dimension',
                 (retract(adr007_param(carrier_dim, 24)), assertz(adr007_param(carrier_dim, 11))),
                 (retract(adr007_param(carrier_dim, 11)), assertz(adr007_param(carrier_dim, 24))),
                 carrier_dim_ok),
    % A wrong class count (Q*T*O =/= 96).
    reject_check('reject wrong class count',
                 (retract(adr007_param(class_count, 96)), assertz(adr007_param(class_count, 88))),
                 (retract(adr007_param(class_count, 88)), assertz(adr007_param(class_count, 96))),
                 class_count_ok),
    % A state-count mismatch (26 vs 32).
    reject_check('reject state-count mismatch (26 vs 32)',
                 (retract(state_count(reported, 32)), assertz(state_count(reported, 26))),
                 (retract(state_count(reported, 26)), assertz(state_count(reported, 32))),
                 state_count_ok),
    % A subalgebra-size mismatch (1151 vs 976).
    reject_check('reject subalgebra mismatch (1151 vs 976)',
                 (retract(subalgebra_size(reported, 976)), assertz(subalgebra_size(reported, 1151))),
                 (retract(subalgebra_size(reported, 1151)), assertz(subalgebra_size(reported, 976))),
                 subalgebra_ok),
    % A vacuous embedding: no content at all.
    reject_check('reject vacuous embedding',
                 retract_all_embeds,
                 restore_all_embeds,
                 embedding_nonempty_ok).

% ---- vacuous-embedding control helpers ----

% Save every embed/2 fact, then retract them all.
:- dynamic saved_embed/2.

retract_all_embeds :-
    retract(embed(X, C)),
    assertz(saved_embed(X, C)),
    fail.
retract_all_embeds.

restore_all_embeds :-
    retract(saved_embed(X, C)),
    assertz(embed(X, C)),
    fail.
restore_all_embeds.
