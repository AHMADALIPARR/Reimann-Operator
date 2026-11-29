% SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
% Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
%
% Candidate ranking, lineage, and Klong 64-bit SoA binary interchange axioms.
% ISO Prolog axioms replacing torch/candidates.py.
%
% A numeric candidate is the term
%   numeric_candidate(CandidateId, ParentId, Generation,
%                     ZeroReal, ZeroImag, EigenvalueReal,
%                     Entropy, Residual, Status,
%                     InfoGain, Novelty, ObligationProgress)
% Status is 1 (active), 2 (pruned) or -1 (invalid).
% InfoGain, Novelty and ObligationProgress default to 0.0.
%
% The priority score is a search heuristic only; never a mathematical invariant.

% --- Klong SoA binary layout ---
% klong_magic(Magic): the 8-byte magic header, "SRHLK64" followed by a NUL.
klong_magic('SRHLK64\x00\').
% klong_version(Version): the contract version.
klong_version(1).
% klong_n_cols(NCols): the column count.
klong_n_cols(9).
% klong_header_bytes(Bytes): the header is 32 bytes.
klong_header_bytes(32).
% klong_column_bytes(Bytes): each column entry is 8 bytes (64-bit).
klong_column_bytes(8).

% soa_columns(Columns): the 9 columns in order, with their element type.
% i8 = signed 64-bit integer, f8 = 64-bit float, both little-endian.
soa_columns([candidate_id-i8, parent_id-i8, generation-i8,
             zero_real-f8, zero_imag-f8, eigenvalue_real-f8,
             entropy-f8, residual-f8, status-i8]).

% soa_binary_length(N, Length): total byte length for N candidates.
% Length = 32 + N * 9 * 8.
soa_binary_length(N, Length) :-
    integer(N),
    N >= 0,
    Length is 32 + N * 9 * 8.

% soa_abi_valid(Magic, Version, NCols, Length, N).
% Strict ABI checks on unpack: magic matches, version is 1, column count is 9,
% and the buffer length is exactly 32 + N*9*8.
soa_abi_valid(Magic, Version, NCols, Length, N) :-
    klong_magic(Magic),
    klong_version(Version),
    klong_n_cols(NCols),
    Length >= 32,
    soa_binary_length(N, Length).

% --- candidate status ---
candidate_status(1, active).
candidate_status(2, pruned).
candidate_status(-1, invalid).

% status_recorded(Status): pruned candidates (status 2) stay recorded in the
% ledger; only invalid (-1) is excluded from search.
status_recorded(1).
status_recorded(2).

% --- priority score (search heuristic only) ---
% priority_score_weights(W1, W2, W3, W4).
priority_score_weights(1.0, 0.5, 2.0, 1.5).

% priority_score(Candidate, Score).
% J(C) = w1*I + w2*N + w3*D - w4*R, where I is entropy, N is novelty,
% D is obligation progress and R is residual. If any of I, N, D, R is not
% finite, the score is -inf (represented here by the atom -inf).
priority_score(Candidate, Score) :-
    Candidate = numeric_candidate(_, _, _, _, _, _, Entropy, Residual, _, _, Novelty, ObligationProgress),
    priority_score_weights(W1, W2, W3, W4),
    ( ( number(Entropy), number(Novelty), number(ObligationProgress), number(Residual) )
    -> Score is W1 * Entropy + W2 * Novelty + W3 * ObligationProgress - W4 * Residual
    ;  Score = -inf ).

% priority_score_is_heuristic: the score is a search heuristic only;
% never a mathematical invariant. (Stated as the axiom.)

% --- deterministic ranking ---
% rank_candidates(Candidates, Ranked).
% Ranked by priority score descending, ties broken by candidate id ascending.
rank_candidates(Candidates, Ranked) :-
    findall(NegScore-Id-C,
            ( member(C, Candidates),
              C = numeric_candidate(Id, _, _, _, _, _, _, _, _, _, _, _),
              priority_score(C, Score),
              score_key(Score, NegScore) ),
            Keyed),
    keysort(Keyed, Sorted),
    strip_keys(Sorted, Ranked).

% score_key(Score, Key): -inf sorts last (lowest); otherwise the key is -Score.
score_key(-inf, 1.0e308).
score_key(Score, NegScore) :-
    number(Score),
    NegScore is -Score.

strip_keys([], []).
strip_keys([_-_-C|Rest], [C|Cs]) :-
    strip_keys(Rest, Cs).

% --- provenance ledger ---
% The ledger is append-only and SHA-256 chained. A record is the term
%   ledger_entry(PrevHash, CandidateId, ParentId, Generation,
%                ZeroReal, ZeroImag, EigenvalueReal, Entropy, Residual,
%                Status, Note, EntryHash)
% PrevHash is the previous entry's EntryHash, or 64 zeros for the first entry.
% EntryHash is the SHA-256 of the canonical JSON of the entry without the hash.
% It is an opaque 64-hex-character atom here; the C port computes it.

% ledger_genesis_prev_hash(Hash): the first entry's previous hash is 64 zeros.
ledger_genesis_prev_hash('0000000000000000000000000000000000000000000000000000000000000000').

% ledger_entry_valid_hash(EntryHash): an entry hash is 64 hex characters.
ledger_entry_valid_hash(EntryHash) :-
    atom(EntryHash),
    atom_length(EntryHash, 64).

% ledger_chain_valid(Entries): every entry's PrevHash equals the previous
% entry's EntryHash, starting from the genesis hash.
ledger_chain_valid(Entries) :-
    ledger_genesis_prev_hash(Genesis),
    ledger_chain_from(Genesis, Entries).

ledger_chain_from(_, []).
ledger_chain_from(Prev, [Entry|Rest]) :-
    Entry = ledger_entry(Prev, _, _, _, _, _, _, _, _, _, _, EntryHash),
    ledger_chain_from(EntryHash, Rest).

% ledger_append(Entries, Entry, Entries2): append-only; the new entry's
% PrevHash must be the last entry's EntryHash (or the genesis hash).
ledger_append([], Entry, [Entry]) :-
    Entry = ledger_entry(Prev, _, _, _, _, _, _, _, _, _, _, _),
    ledger_genesis_prev_hash(Prev).
ledger_append([Last|Rest], Entry, [Last|Rest2]) :-
    ledger_append(Rest, Entry, Rest2).
ledger_append([Entry0], Entry, [Entry0, Entry]) :-
    Entry0 = ledger_entry(_, _, _, _, _, _, _, _, _, _, _, Hash0),
    Entry = ledger_entry(Hash0, _, _, _, _, _, _, _, _, _, _, _).
