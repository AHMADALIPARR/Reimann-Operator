# Quantum walk BQN — CBQN verification record

Toolchain: CBQN (dzaima/CBQN), `~/workspace/.tools/bqn/bqn`,
commit `2bf102f5868aa8aebf5f6888b73e705cb50b0049`
(built with FFI, singeli X86_64, replxx). Verified 2026-11-29.

## Status: FIXED — all four files run and verify

| File | CBQN run | Verified result |
| --- | --- | --- |
| `ctqw_torus.bqn` | exit 0 | H is a correct 64×64 symmetric torus adjacency (256 ones) |
| `dtqw_cycle.bqn` | exit 0 | `ex` is a length-8 probability vector, sum = 1 |
| `dtqw_expanded.bqn` | exit 0 | `exF` sum = 1, `p7` in [0,1], `searchEx` sum = 1 |
| `dtqw_interface.bqn` | exit 0 | `RunFourier ⟨8,3⟩` is a length-8 probability vector, sum = 1 |

All results measured by running the files in CBQN (exit 0) and
checking the outputs (shapes, sums, symmetry, counts).

## Fixes applied (Ahmad: "Tweak all bqn until it runs", 2026-11-29)

### 1. Names (CBQN role rule)

CBQN enforces: a name starting with an uppercase letter must be a
function; a name starting with a lowercase letter must be a value.
The pasted sources used uppercase value names, renamed:

- `Grover2` → `grover2`, `Fourier2` → `fourier2`
- `N` (side length / vertex count) → `n`
- `Idx` → `idx`, `V` → `v`, `M` → `m`, `WalkHamiltonian` → `walkHamiltonian`
- `ψ` (Greek letter) → `psi` — CBQN rejects `ψ` as an identifier
  ("Unknown characters: ψψ")
- Inner flattened index `n` in the torus `H` block → `k` (avoids
  shadowing the outer `n` after the rename)

### 2. Coin matrix is nested, not flat

`2‿2⥊⟨1‿¯1, ¯1‿1⟩÷√2` builds a 2×2 array of 2-vectors (rank 3),
not a 2×2 matrix of scalars. Fixed to a flat list:
`2‿2⥊⟨1,¯1,¯1,1⟩÷√2` (and `2‿2⥊⟨1,1,1,¯1⟩÷√2` for Fourier2).

### 3. BQN has no operator precedence — arithmetic must be parenthesised

`a×b + c×d` in BQN parses as `a×(b + (c×d))` (strictly
right-to-left), NOT `(a×b) + (c×d)`. The coin application
`n0 ← (⟨0,0⟩⊑c)×c0 + (⟨0,1⟩⊑c)×c1` therefore computed the wrong
values (norm² dropped to 0.75 after one step). Fixed with explicit
parentheses: `n0 ← ((⟨0,0⟩⊑c)×c0) + ((⟨0,1⟩⊑c)×c1)`.
The original `+˝ ×⌜` coin application was also not a matrix product
(it built a table), so the coin is now applied by an explicit
`ApplyCoin` helper (2×2 times each row).

### 4. `Probs` / `Measure`: wrong axis, wrong power

`Probs ← { +˝ | 𝕩 }` summed `|amp|` (not `|amp|²`) along the
vertex axis, giving a length-2 result. Fixed to a per-row sum of
squared magnitudes: `Probs ← { +˝˘ 𝕩×𝕩 }`.

### 5. Uniform start normalisation

`(n‿2) ⥊ 1÷√n` has norm² = 2, not 1 (a ⟨N,2⟩ state needs
amplitude `1÷√(2×n)`). Fixed to `(n‿2) ⥊ 1÷√(2×n)`.

### 6. Torus Hamiltonian: `↩` inside `¨` cannot run

`{ m ↩ m + (v×k)⊸= 1 }¨ Adj k` fails: `↩` inside a `¨`-mapped
function cannot modify the outer variable in this CBQN. The
Hamiltonian is now built functionally: for each flattened vertex
`k`, `Neighbours` computes the four neighbour indices
(`i ← ⌊k÷n`, `j ← n|k`; `÷` is floating-point division in BQN, so
`⌊` is required for the integer row), `Row` builds the row by
membership (`(↕v) ∊ Neighbours 𝕩`), and `H ← > Row¨ ↕v` stacks
the rows. Verified: 64×64, symmetric, 256 ones, row 0 has 1s at
vertices 1, 7, 8, 56.

### 7. Interface `Evolve` call

`Measure Evolve ⟨coin, t⟩ Uniform n` parsed `Measure Evolve` as a
train, calling `Evolve` monadically ("This block cannot be called
monadically"). Fixed with parentheses:
`Measure (⟨coin, t⟩ Evolve (Uniform n))`.

### 8. Oracle phase factor

The original `(target = ↕≠psi) ¯1⊸+ 1` did not produce the
±1 phase factor. Fixed to an explicit factor that broadcasts
across the coin axis: `factor ← 1 - 2×(target = ↕≠psi)` then
`psi × factor`.

## Open: `grover2` as written is singular, not unitary

`grover2 = [[1,-1],[-1,1]]/√2` is rank 1 (rows are linearly
dependent), so `C†C ≠ I` and a walk with it loses norm
(verified: norm² drops). `fourier2` (Hadamard) is unitary and is
the coin used in the verified examples. The `grover2` definition
is kept as given; the correct Grover diffusion for degree 2 is
`[[0,1],[1,0]]` (the swap), which is the operator's call to change.

## Note

`research/red-functor/operators/red_functor.bqn` (pre-existing) also
fails in this CBQN: line 149 `⟨Vf, Hf, _⟩ ← ...` — "Words can't only
have underscores" (`_` is not a valid name). Unrelated to these files;
recorded, not changed.
