# Quantum walk BQN — CBQN verification record

Toolchain: CBQN (dzaima/CBQN), `~/workspace/.tools/bqn/bqn`,
commit `2bf102f5868aa8aebf5f6888b73e705cb50b0049`
(built with FFI, singeli X86_64, replxx). Verified 2026-11-29.

## Status: FIXED — all four quantum-walk files run and verify, and `operators/red_functor.bqn` now loads and runs

| File | CBQN run | Verified result |
| --- | --- | --- |
| `ctqw_torus.bqn` | exit 0 | H is a correct 64×64 symmetric torus adjacency (256 ones) |
| `dtqw_cycle.bqn` | exit 0 | `ex` is a length-8 probability vector, sum = 1 |
| `dtqw_expanded.bqn` | exit 0 | `exF` sum = 1, `p7` in [0,1], `searchEx` sum = 1 |
| `dtqw_interface.bqn` | exit 0 | `RunFourier ⟨8,3⟩` is a length-8 probability vector, sum = 1 |
| `../operators/red_functor.bqn` | exit 0 | Loads clean; all functors run (see below) |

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

## `grover2`: fixed to the Grover diffusion (2026-11-29, Ahmad: "Yea change it")

`grover2` was `[[1,-1],[-1,1]]/√2`, which is rank 1 (rows linearly
dependent), so `C†C ≠ I` and a walk with it lost norm. It is now
the Grover diffusion for degree 2, `D = 2|s⟩⟨s| - I = [[0,1],[1,0]]`
(the swap), which is unitary. Verified: a Grover walk now preserves
norm — `dtqw_cycle` Grover (8,3) is 8× 0.125, sum = 1;
`dtqw_expanded` Grover exG sum = 1; `dtqw_interface` RunGrover (8,3)
is 8× 0.125, sum = 1. `fourier2` (Hadamard) is unitary and remains
the other verified coin.

## `operators/red_functor.bqn` — FIXED (2026-11-29)

The pre-existing RED operator library did not load in CBQN. Fixed
until it loads (exit 0) and every functor runs on a 2×2 test matrix
`mat = diag(2,1)`:

| Check | Result |
| --- | --- |
| `CMul` | (1+2i)(3+4i) = −5+10i; i·i = −1 |
| `CMatMul` | [[1,2],[3,4]]·[[5,6],[7,8]] = [[19,22],[43,50]]; I·A = A |
| `CMatVec` | diag(2,1)·⟨1,0⟩ = ⟨2,0⟩; diag(i,1)·⟨1,0⟩ = ⟨i,0⟩ |
| `SigmaMin` | runs, returns ~2.0 on diag(2,1) at z=0 (see flag below) |
| `_CrissCrossBLO` (oracle `SigmaMin`) | returns 2 |
| `RankOneGO` | returns 3 elements, 3rd ≈ 2.0 |
| `_Arnoldi` (oracle `CMatVec`, m=2) | returns ⟨vf, hf⟩, vf has 3 vectors |
| `_LevelSetFlow` (oracle `SigmaMin`) | returns a complex z ≈ ⟨1.099, −0.025⟩ |
| `_DelayNL` (oracle `SigmaMin`) | returns z ≈ ⟨2.171, −0.025⟩ |
| `RedSealManifest` | returns the manifest (kind 1, eps 0.1, interval ⟨2, 2.01, 1⟩, kreissLower 20, sealed 1) |

Fixes: (1) role rule — uppercase matrix values renamed to
lowercase (`A`→`mat`, `I`→`eye`, `M`→`mmat`, `S`→`smat`,
`H`→`ham`, `L`→`lmat`, `B`→`bmat`, `V`→`basis`, `A0`/`A1`→`a0`/`a1`,
`CZero`→`cZero`); (2) `CMul` parenthesised (no precedence);
(3) `CMatMul` replaced — the pasted rank expression is invalid
BQN — with an explicit element + flat-scalar reshape;
(4) `CMatVec` replaced — the pasted `+´˘ 𝕨 CMul˘⎉1 𝕩` passes
scalars to `CMul` — with an explicit element form;
(5) `VDot` replaced the same way; (6) `𝔽` bound to `OracleFn` at
the top of each modifier body before any nested block uses it
(`𝔽` inside a nested block is a role error);
(7) `_RankOneGO` never calls `𝔽`, so it is a plain function,
renamed `RankOneGO`; (8) the `? ... ; ...` conditional does not
parse in CBQN, replaced by Pick `(cond) ⊑ ⟨false, true⟩`;
(9) single-assignment: redefined locals renamed (`c`→`c2`,
`x`→`xn`, `w`→`w2`, `V`→`basis2`); (10) `_Arnoldi` Gram-Schmidt
line used `V˙`/`w˙` names (invalid) and a `CMul¨⎉0‿1` table that
passes scalars — replaced by an explicit index map and per-k
`CMul⎉1‿1` scaling; (11) `×⌜` scalings (`eye ×⌜ eta‿0`, etc.)
build a rank-4 outer product, not a scaled matrix — replaced by
`CMul⎉1‿1`; (12) line 149 `_` placeholder replaced by named `jf`;
(13) manifest labels (`interval`, `kreissLower`, …) were bare
undefined names — now strings; (14) `_CrissCrossBLO` `⊑hits`
errors when `hits` is empty (Pick evaluates both branches) —
a dummy 0 is appended so the first element always exists.

### Flag: `SigmaMin` returns the LARGEST singular value, not the smallest

`SigmaMin` is named "smallest singular value" but its power
iteration (`Step⍟10` applying `M` then `M*`) converges to the
dominant singular vector, so it returns σ_max (≈ 2.0 on
diag(2,1), where σ_min = 1). Computing σ_min needs inverse
iteration (or a shift). The name/algorithm is the operator's
call — left as written, flagged here.
