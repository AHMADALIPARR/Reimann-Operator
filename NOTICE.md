<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0 -->
<!-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->

# NOTICE — provenance watermark and attribution

## Origin

This repository (`Reimann-Operator`) is the work of **Ahmad Ali Parr**
(AHMADALIPARR). Every commit on `main` is authored and committed by him
(under the spellings "AHMAD ALI PARR" and "Ahmad Ali Parr").

## License

Dual-licensed: **AGPL-3.0-only OR SnapKitty-Opaque-1.0**. The full AGPLv3
text is in `LICENSE` at the repo root, and every source file that can take
one carries the `SPDX-License-Identifier: AGPL-3.0-only OR
LicenseRef-SnapKitty-Opaque-1.0` header. No other license applies to this
tree. Any copy, fork, or derivative must remain under the same dual
license, must preserve this NOTICE and all copyright headers, and must
state its changes. Relicensing, stripping attribution, or presenting this
work under another name is a license violation.

## Provenance (holographic, content-addressed, tamper-evident)

Provenance here is not a claim in a README. It is a hash chain, visible
from several independent angles at once — git history, frozen reference
output, and an external citable record. A copy that cannot reproduce all
of these is not this tree.

- **Git** (`main`): HEAD
  `542235edb3955de9686479d4f76b02527eaec25a` ("Remove Python sources;
  replace with ISO Prolog axioms (#23)"), tree
  `0144424f1a755005daa680b239bb945e8d83d96c`.
- **Frozen reference output** (`tests/golden/`): the golden files are the
  frozen reference output every test case is compared against.
  - `ro_golden.txt` (66 lines), SHA-256
    `084637224ca5573e93e45591d53979e08dbfbbd06ffbf355eed0ed4a746cab06`
  - `prolog_golden.txt` (98 lines), SHA-256
    `eb586b0483768bd6c3b196d6d57ef33d5d9c9b2b8b3312eecbcb87d66e8a8084`
- **Citable record (DOI)**: `10.57967/hf/11918` —
  <https://doi.org/10.57967/hf/11918> — the Weyl exceptional zeta
  certificate, published as the Hugging Face dataset
  `Snapkitty/weyl-exceptional-zeta`
  (<https://huggingface.co/datasets/Snapkitty/weyl-exceptional-zeta>).
  It is the external, immutable anchor for the spectral certificate this
  work stands on.

A copy of this tree that cannot reproduce these hashes and this DOI is
not this tree. A claim about this work that cannot point to a commit in
this history, a golden-file hash, a CI run, or the DOI is unverified
prose, not evidence.

## What is verified, and what is not

- Verified means a check actually ran and passed: the native CTest suite
  (78 cases at the ADR-008 mission end), the 13 Prolog golden cases
  byte-identical, the Lean `lake build` with 0 `sorryAx`, and the CI jobs
  on `main`.
- The spectral correspondence and the Riemann Hypothesis remain
  hypotheses, not theorems. `lean/RiemannDiracOperator.lean` carries
  exactly 2 `sorry`s, labelled as such; `lean-checked/` carries zero.
  `docs/adr-008-final-acceptance.md` records the final verdict as
  PARTIAL, with the remaining obligations listed there. Nothing in this
  tree claims a proof of RH.

## Boundaries

This repo is one system. It does not contain, import, or mirror any other
project's code. Work from other repos lives in its own repo and its own
chat. The K reference implementation (`sedona-k/`) is pulled in verbatim
from its upstream; the Prolog axioms (`torch/`, `dspy/`, `owl/`,
`riemann-gas/`) are the declarative specification for the Fortran/C
ports, which are what CI tests.
