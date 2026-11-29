# reimann-mtc — ADR-007 glass-box MTC in Haskell

The modular tensor category (MTC) of [ADR-007](../docs/adr/ADR-007.md),
ported from the `afflom/UOR-Atlas-UTQC` Rust crate `tqc-mtc` into
Haskell. Zero dependencies beyond `base`.

## Layout

- `reimann-mtc.cabal` — the Cabal package (library + test suite).
- `src/MTC/Matrix.hs` — dense complex matrices (row-major).
- `src/MTC/DoubleZn.hs` — the quantum double D(Z_n): S matrix, T
  diagonal, R braiding, group-law fusion. Anomaly-free (c = 0);
  (ST)^3 = S^2 exactly.
- `src/MTC/AtlasNative.hs` — the Atlas-native pointed category
  C(Z_3 x Z_2^3, q), carrier dimension 24 (96 classes / scope 4),
  quadratic form q(m, c) = zeta_3^{m^2} . i^{|c|}, Eilenberg-MacLane
  abelian 3-cocycle F/R data, central charge c = 5 mod 8, so
  (ST)^3 = p+ S^2 with p+ derived from the Gauss sum.
- `src/MTC/Verifier.hs` — the `ModularData` interface and the
  universal axiom verifier: S symmetric and unitary, S^4 = I,
  S^2 = charge conjugation, twists of finite order (Vafa), fusion
  non-negative integers with a unique identity, (ST)^3 = p+ S^2,
  Verlinde, R unit phases, balancing, monodromy-S, pentagon, and
  both hexagons. All comparisons phase-exact at tolerance 1e-9.
- `test/Main.hs` — the test suite (base only, no framework).

## Build and test

```sh
cabal build
cabal test
```

Requires GHC 9.4.7 and cabal 3.16 (see `.github/workflows/ci.yml`,
job `haskell`). GHC needs `libgmp-dev` to link.

## Tests (26 checks)

- D(Z_n) modular relations, Verlinde, and braiding for n = 2, 3, 4, 5, 8.
- D(Z_2), D(Z_3) full MTC axioms.
- AtlasNative full phase-exact axioms for (scope, modality, context)
  = (4, 3, 8) [canonical Atlas instance], (2, 2, 4), (2, 4, 4),
  (3, 5, 2).
- Carrier quotient 96/4 = 24; rejection of a bad quotient and of a
  non-power-of-two context at construction.
- A WrongSign mutant of D(Z_2) is rejected (phase-exactness).
- Generated braiding-phase order is finite (a measurement).
