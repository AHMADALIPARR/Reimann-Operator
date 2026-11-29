# ADR-007 pure ISO Prolog checker

A symbolic constraint and counterexample checker for a subset of
the ADR-007 invariants ([`../docs/adr/ADR-007.md`](../docs/adr/ADR-007.md)),
written in pure ISO Prolog — no modules, no library imports, no
implementation-specific builtins. It runs under any ISO-conformant
Prolog (SWI-Prolog is used here and in CI).

## What it checks (and what it does not)

**In Prolog** — finite-domain and relational invariants, as
declarative clauses and exact arithmetic:

- Dimension / cardinality: `T * O =:= 24`, `Q * T * O =:= 96`,
  carrier quotient `96 / 4 =:= 24`, context a power of two.
- Modular relation, symbolic parameter only: central charge
  `c =:= 5 (mod 8)`, which makes the anomaly phase
  `p+ = e^{2 pi i c / 8}` well-defined.
- Status-tier discipline and honesty: every claim has a known tier
  (`open`, `some_true`, `build`); an `open` claim is never asserted
  as proven.
- Content-addressing / embedding: the map is injective (distinct
  content -> distinct kappa), `pi . iota = id`, and the embedding
  is non-empty.
- Agreement: independently computed state counts and local
  subalgebra sizes must agree.

**Not in Prolog** — continuous / high-dimensional linear algebra
and spectral checks (unitarity, eigenvalue signatures, density),
and the matrix identity `(ST)^3 = p+ S^2`. Those are numerical /
kernel work, verified in [`haskell/`](../haskell/) (`MTC.Verifier`).
TeX stays the human-readable specification; this module is the
executable invariant and counterexample oracle.

## Files

- `adr007_facts.pl` — ground facts / witnesses, emitted by the
  verifier / test harness. This is the data the checker verifies.
- `adr007_invariants.pl` — the invariant predicates (pure ISO).
  Each succeeds exactly when the witness facts satisfy it.
- `adr007_check.pl` — the runner. Loads the facts and invariants,
  runs every positive check, then runs the negative controls.
- `run_adr007_checks.sh` — shell wrapper (repo root).

## Negative controls

The runner also exercises mutations that MUST be rejected, proving
the checker rejects invalid witnesses instead of vacuously
accepting them:

- Non-injective embed (two contents, one code) — rejected by
  injectivity and by `pi . iota = id`.
- Constant embed (three contents, one code) — rejected.
- Vacuous embed (no content at all) — rejected.
- Open claim asserted as proven — rejected (honesty).
- Wrong carrier dimension (`11` instead of `24`) — rejected.
- Wrong class count (`88` instead of `96`) — rejected.
- State-count mismatch (`26` vs `32`) — rejected.
- Subalgebra-size mismatch (`1151` vs `976`) — rejected.

## Run

```sh
./prolog/run_adr007_checks.sh
# or directly (from the repo root):
swipl prolog/adr007_check.pl
```

Exit code 0 only when every positive check passes and every
negative control is rejected. Output is one `[PASS]` / `[FAIL]`
line per check plus a summary line.
