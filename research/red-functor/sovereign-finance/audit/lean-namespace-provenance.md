# Lean custom namespaces and field provenance (2026-11-30)

Every field in every `.lean` file in the repo: its namespace, its kind,
and its provenance (the `git blame` commit, author and date of the line
that declares it). Machine-readable registry:
`audit/lean-namespace-provenance.jsonl` (one JSON object per field).

- **Files:** 81 `.lean` files, 15851 lines
- **Fields:** 3256 total
- **Custom namespaces:** 34 distinct (plus 318 fields at top level, outside any namespace)

## Fields by kind

- `def`: 1235
- `axiom`: 798
- `theorem`: 705
- `structure_field`: 396
- `structure`: 76
- `inductive`: 37
- `abbrev`: 9

## Fields by namespace

- `ParrFolio`: 1768
- `(top level)`: 318
- `Mythos`: 296
- `ReimannOperatorChecked.PrimeGas`: 123
- `SnapKittyProofs`: 92
- `Vanish`: 66
- `APD64`: 60
- `SovereignRHLock`: 54
- `QAL`: 52
- `HKDSL`: 45
- `ParrPapers`: 41
- `MythosCryptanalysis`: 38
- `BooleE7GKN`: 34
- `ProofDebtAudit`: 30
- `ExperimentalL500`: 27
- `ReimannOperatorChecked.PrimeGas.Gate3B`: 27
- `ReimannOperatorChecked.Arithmetic`: 24
- `MythosDebtRecovery`: 23
- `ReimannOperatorChecked.Operator`: 17
- `RiemannDiracOperatorChecked`: 17
- `ReimannOperatorChecked.PrimeGas.RedReferenceFunctor`: 16
- `ReimannOperatorChecked.PrimeGas.ResolventBoundedBelow`: 13
- `RiemannDiracOperator`: 12
- `AlloyCounter`: 10
- `ReimannOperatorChecked.PrimeGas.FiniteDimensionalCRT`: 8
- `SequenceValidation`: 8
- `Premidoral`: 7
- `Mythos14R`: 6
- `EllipticExact`: 5
- `FinPartition`: 4
- `FinAlgebra`: 4
- `ExperimentalQuantumLambda`: 3
- `VanishExamples`: 3
- `VanishTests`: 3
- `APD64.FailureMode`: 2

## Provenance by author (git blame)

- AHMAD ALI PARR: 2508
- Ahmad Ali Parr: 748

(The two spellings are the same person — the commit identity varies by
case across commits; every field in the registry is Ahmad's.)

## Provenance by month

- 2026-11: 3256

## Notes

- Provenance is `git blame` on the declaring line: the commit that last
  touched that line, its author and its date. A field moved or re-indented
  by a later commit takes that commit as its provenance; the original
  author is in the file history, not in this registry.
- `structure_field` entries are the named fields inside `structure ... where`
  blocks; `field_of` names the structure.
- Namespaces are the `namespace ... / end ...` blocks in each file;
  `(top level)` means the field is declared outside any namespace.
- The Parr-Folio algebra (`ParrFolio`) and the HKDSL namespaces
  (`HKDSL`, `Mythos`, `SnapKittyProofs`, `QAL`, `BooleE7GKN`, `ParrPapers`)
  are the sovereign-finance custom namespaces; the rest are the
  Reimann-Operator checked track, APD-64, and experimental namespaces.
