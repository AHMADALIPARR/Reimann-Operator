# Quantum walk BQN — CBQN verification record

Toolchain: CBQN (dzaima/CBQN), `~/workspace/.tools/bqn/bqn`,
commit `2bf102f5868aa8aebf5f6888b73e705cb50b0049`
(built with FFI, singeli X86_64, replxx). Verified 2026-11-29.

## Files

| File | CBQN run | Result |
| --- | --- | --- |
| `ctqw_torus.bqn` | exit 1 | FAILS — see defect 1 |
| `dtqw_cycle.bqn` | exit 0 | RUNS, wrong probabilities — see defect 2 |
| `dtqw_expanded.bqn` | exit 0 | RUNS, wrong probabilities — see defect 2 |
| `dtqw_interface.bqn` | exit 0 | RUNS (no example executed), same coin defect — see defect 2 |

## Minimal repairs applied (names only, no semantics changed)

CBQN enforces a naming rule: a name starting with an uppercase letter
must be assigned a function; a name starting with a lowercase letter
must be assigned a value. Assigning a value to an uppercase-initial
name fails with "Role of the two sides in assignment must match".
The pasted sources used uppercase value names, renamed:

- `Grover2` → `grover2`, `Fourier2` → `fourier2`
- `N` (side length / vertex count) → `n`
- `Idx` → `idx`, `V` → `v`, `M` → `m`, `WalkHamiltonian` → `walkHamiltonian`
- `ψ` (Greek letter) → `psi` — CBQN rejects `ψ` as an identifier
  ("Unknown characters: ψψ")
- Inner flattened index `n` in the torus `H` block → `k` (avoids
  shadowing the outer `n` after the rename)

## Defect 1 — `ctqw_torus.bqn` does not run (BLOCKED)

`{ m ↩ m + (v×k)⊸= 1 }¨ Adj k` — the `↩` (modify-assign) inside a
`¨`-mapped function fails:

```
Error: Assignment role mismatch or missing modified assignment target
./ctqw_torus.bqn:24:
      { m ↩ m + (v×k)⊸= 1 }¨ Adj k
```

Confirmed by a minimal case: `↩` inside a `¨`-mapped function cannot
modify the outer variable in this CBQN. The Hamiltonian is never built.
Fix requires restructuring the accumulation to a functional form
(e.g. summing one-hot contributions with `+˝`); not done here — the
file is recorded as source, not a runnable result.

## Defect 2 — discrete-time walks run but probabilities are wrong

`Probs Walk ⟨8, 3⟩` (cycle) returns a length-2 vector `⟨4 4⟩`
(shape `⟨2⟩`, sum 8) instead of a length-8 probability vector
summing to 1. Same shape fault in `dtqw_expanded.bqn`
(`exG` sum `⟨8 8⟩`, `exF` sum `⟨10.83 8⟩`).

Root causes (all in the pasted code, not the naming repairs):

1. Coin matrix is nested, not flat. `2‿2⥊⟨1‿¯1, ¯1‿1⟩÷√2`
   builds a 2×2 array of 2-vectors (rank 3), not a 2×2 matrix of
   scalars. A flat list is needed, e.g. `2‿2⥊⟨1,¯1,¯1,1⟩÷√2`.
2. `Probs ← { +˝ | 𝕩 }` sums `|amp|` (not `|amp|²`) along the
   vertex axis, not the coin axis. Per-vertex probabilities need a
   per-row sum of squared magnitudes.
3. Uniform start `(n‿2) ⥊ 1÷√n` has norm² = 2, not 1 (a ⟨N,2⟩
   state needs amplitude `1÷√(2×n)`).

`Shift` itself is correct (verified: ⟨8,2⟩ in → ⟨8,2⟩ out, uniform
state preserved). The faults are in the coin definition and the
measurement/normalisation. Not fixed here — recorded for the operator
to correct.

## Note

`research/red-functor/operators/red_functor.bqn` (pre-existing) also
fails in this CBQN: line 149 `⟨Vf, Hf, _⟩ ← ...` — "Words can't only
have underscores" (`_` is not a valid name). Unrelated to these files;
recorded, not changed.
