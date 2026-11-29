% SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
% Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
%
% Research-engine axioms: provider temperature limits, candidate records,
% and the bounded research DAG.
% ISO Prolog axioms replacing dspy/research_engine.py.
%
% A candidate record is the term
%   candidate_record(HypothesisId, ParentIds, Statement, Assumptions,
%                    ClaimedDerivation, SpectralEvidence, EntropyScore,
%                    CounterexampleResult, FormalStatus, ProvenanceHash)
% ParentIds and Assumptions are lists. SpectralEvidence is a list of
% Key-Value pairs. ProvenanceHash is an atom (64 hex characters when present).
% FormalStatus is one of:
%   unresolved_conjecture, numerically_supported, verified_lemma, refuted.
%
% The provenance hash is the SHA-256 of the canonical JSON of the record
% without the hash field. It is an opaque 64-hex-character atom here; the
% C port computes it. Only its length is axiomatized.

% --- provider temperature limits ---
% provider_max_temperature(Provider, MaxTemperature).
% Unsupported temperatures are REJECTED, never silently clamped.
provider_max_temperature(openai, 2.0).
provider_max_temperature(anthropic, 1.0).
provider_max_temperature(gemini, 2.0).
provider_max_temperature(vertex_ai, 2.0).
provider_max_temperature(mistral, 1.5).
provider_max_temperature(local, 2.0).

% --- provider detection ---

% detect_provider(ModelName, Provider).
% ModelName is an atom. The provider is the part before the first "/",
% lower-cased; a name with no "/" is an openai model. Unknown providers fail.
detect_provider(ModelName, Provider) :-
    atom_chars(ModelName, Chars),
    ( append(Prefix, ['/'|_], Chars) -> atom_chars(PrefixAtom, Prefix)
    ; PrefixAtom = ModelName ),
    downcase_atom(PrefixAtom, Lower),
    provider_max_temperature(Lower, _),
    Provider = Lower.

downcase_atom(Atom, Lower) :-
    atom_codes(Atom, Codes),
    downcase_codes(Codes, LowerCodes),
    atom_codes(Lower, LowerCodes).

downcase_codes([], []).
downcase_codes([C|Cs], [L|Ls]) :-
    ( C >= 65, C =< 90 -> L is C + 32 ; L = C ),
    downcase_codes(Cs, Ls).

% --- temperature validation ---

% validate_temperature(ModelName, Temperature).
% Succeeds only when Temperature >= 0.0 and Temperature =< provider maximum.
% Otherwise the temperature is rejected.
validate_temperature(ModelName, Temperature) :-
    number(Temperature),
    Temperature >= 0.0,
    detect_provider(ModelName, Provider),
    provider_max_temperature(Provider, Max),
    Temperature =< Max.

% --- formal verification statuses ---

formal_status(unresolved_conjecture).
formal_status(numerically_supported).
formal_status(verified_lemma).
formal_status(refuted).

% --- provenance hash ---

% valid_provenance_hash(Hash): Hash is a 64-character atom.
valid_provenance_hash(Hash) :-
    atom(Hash),
    atom_length(Hash, 64).

% --- canonical statement ---

% canonicalize_statement(Statement, Canonical).
% Lower-case, strip leading/trailing whitespace, collapse inner runs of
% whitespace to a single space.
canonicalize_statement(Statement, Canonical) :-
    atom_codes(Statement, Codes),
    downcase_codes(Codes, Lower),
    collapse_spaces_codes(Lower, Collapsed),
    trim_spaces_codes(Collapsed, Trimmed),
    atom_codes(Canonical, Trimmed).

collapse_spaces_codes([], []).
collapse_spaces_codes([32|Cs], [32|Rest]) :-
    !,
    skip_spaces_codes(Cs, Cs2),
    collapse_spaces_codes(Cs2, Rest).
collapse_spaces_codes([C|Cs], [C|Rest]) :-
    collapse_spaces_codes(Cs, Rest).

skip_spaces_codes([], []).
skip_spaces_codes([32|Cs], Rest) :-
    !,
    skip_spaces_codes(Cs, Rest).
skip_spaces_codes(Cs, Cs).

trim_spaces_codes(Codes, Trimmed) :-
    skip_spaces_codes(Codes, NoLead),
    reverse(NoLead, Rev),
    skip_spaces_codes(Rev, RevTrimmed),
    reverse(RevTrimmed, Trimmed).

% --- bounded research DAG ---

% dag_bounds(MaxDepth, MaxBranching, MaxTotalCandidates).
% The DAG is finite and provably terminating.
dag_bounds(4, 3, 64).

% A DAG is the term dag(Nodes, SeenStatements, ProcessedIds).
% Nodes is a list of HypothesisId-Record pairs.
% SeenStatements is a list of canonical statements (deduplication).
% ProcessedIds is a list of hypothesis ids in insertion order.

% dag_empty(DAG): the empty DAG.
dag_empty(dag([], [], [])).

% add_candidate_admissible(DAG, Record, Depth).
% Succeeds exactly when Record may be added to DAG at Depth:
%   Depth =< max_depth,
%   the node count is below max_total_candidates,
%   the canonical statement is not already seen (deduplication),
%   every parent hypothesis id already exists in the DAG (acyclicity).
add_candidate_admissible(dag(Nodes, Seen, _), Record, Depth) :-
    dag_bounds(MaxDepth, _, MaxTotal),
    Depth =< MaxDepth,
    length(Nodes, N),
    N < MaxTotal,
    Record = candidate_record(_, Parents, Statement, _, _, _, _, _, _, _),
    canonicalize_statement(Statement, Canon),
    \+ member(Canon, Seen),
    forall_parent_exists(Parents, Nodes).

forall_parent_exists([], _).
forall_parent_exists([P|Ps], Nodes) :-
    member(P-_, Nodes),
    forall_parent_exists(Ps, Nodes).

% add_candidate(DAG, Record, Depth, DAG2).
% Adds Record to DAG, computing its provenance hash (opaque here), recording
% the canonical statement and the hypothesis id. Fails when inadmissible.
add_candidate(DAG, Record, Depth, DAG2) :-
    add_candidate_admissible(DAG, Record, Depth),
    DAG = dag(Nodes, Seen, Processed),
    Record = candidate_record(Id, _, Statement, _, _, _, _, _, _, Hash),
    valid_provenance_hash(Hash),
    canonicalize_statement(Statement, Canon),
    DAG2 = dag([Id-Record|Nodes], [Canon|Seen], [Id|Processed]).

% dag_node(DAG, HypothesisId, Record): lookup of a node by id.
dag_node(dag(Nodes, _, _), Id, Record) :-
    member(Id-Record, Nodes).
