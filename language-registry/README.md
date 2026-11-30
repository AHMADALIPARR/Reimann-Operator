# Sovereign Language Registry

The authoritative upstream for Ahmad Ali Parr's languages, terminology,
mathematical semantics and conformance standards. The formal specification
is the authority; GitHub recognition is distribution; cryptographic
provenance is the evidence.

## What is here

- `registry/languages.json` — the five proposed languages (ParrFolio `.pf`,
  HKDSL `.hkdsl`, QAL `.qal`, Sovereign Math `.svmath`, APD64 `.apd64`).
  Status: **proposed**. None is registered with GitHub Linguist yet.
  Linguist requires >= 2000 indexed source files and genuine usage across
  independent public repositories; a `.gitattributes` entry alone does not
  register a language.
- `registry/namespaces.json` — the 34 custom Lean namespaces in this repo,
  with field counts, files and kinds (from `audit/lean-namespace-provenance.jsonl`).
- `registry/terminology.json` — the Parr-Folio vocabulary: every `abbrev` /
  `axiom` term in `hkdsl/ParrFolioAlgebra.lean`, with a permanent URI, a
  notation, the Lean definition, the source line, and the definition hash.
- `ontology/semantics.ttl` — the same vocabulary as SKOS concepts (Turtle).
- `grammar/parrfolio.ebnf` — draft EBNF for the ParrFolio syntax, derived
  from the Lean formalisation. Number-free by design.
- `linguist/languages.yml` — draft Linguist entry (proposed, not submitted).
- `provenance/SHA256SUMS` — hashes of every file in this registry and of
  the Lean sources it is derived from.

## Canonical URI base

The Parr-Folio terms use `https://collectivekitty.com/ontology/parrfolio#`
as proposed. The repo's existing RH ontology (`owl/rh_ontology.ttl`) uses
`http://sovereign-rh-lock.org/ontology#`. Unifying the two bases is an open
decision for Ahmad; this registry does not silently pick one.

## Intellectual property

- All code and documentation here is AGPLv3-only (see `LICENSE`), matching
  the repo. AGPL permits copying and modification under its terms; previously
  granted AGPL rights cannot simply be withdrawn.
- A trademark, a GitHub organisation, and DOI registration are separate
  steps that need Ahmad's action; none is claimed here.
- Authorship is recorded by signed commits and by the provenance registry
  (`audit/lean-namespace-provenance.jsonl`): every field carries its
  introducing commit, author and date.

## Status

First version, generated 2026-11-30 from the Lean sources on main. The
terminology is derived from the code, not invented: every term's definition
is the Lean definition in `hkdsl/ParrFolioAlgebra.lean`.
