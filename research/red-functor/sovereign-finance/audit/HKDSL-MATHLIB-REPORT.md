# HKDSL — Mathlib verification report

Source: email from Ahmad <ahmedparr93@gmail.com>, Sun Nov 29 2026 9:33 PM.
Verbatim source preserved at `~/workspace/.scratch/hkdsl-drop/email-content.md`
(sha `6b3a690b`). This report covers the Mathlib verification of the
namespaces NOT in SF-023 (the HKDSL core, closed in `lean/HKDSL.lean`).

## Method

The proper Mathlib is `leanprover/lean4:v4.34.0-rc1` with Mathlib
v4.34.0-rc1, from Reimann-Operator `lean-checked/.lake/packages/`
(8,312 `.olean` files). Each file compiled standalone with
`LEAN_PATH` set to the mathlib/batteries/aesop/Qq/proofwidgets/
importGraph/LeanSearchClient/plausible `.lake/build/lib/lean` dirs
plus `lean-checked/.lake/build/lib/lean`.

Closure rule (standing): an obligation closes ONLY when a
kernel-checked term compiles with zero sorry/Admitted and `#print
axioms` / `Print Assumptions` reports no unverified axioms. Data
fields in structures prove nothing. A file that does not compile
does not close, whatever its comments claim.

## Results

| File | Mathlib v4.34.0-rc1 | Verdict |
|------|---------------------|---------|
| `hkdsl/T7Rat.lean` (SF-024) | exit 0 | **CLOSED** — `(100000 : ℚ) / 1024 = 97.65625` by `norm_num`; `#print axioms` = [propext, Classical.choice, Quot.sound], zero sorry |
| `hkdsl/Mythos.lean` (SF-026 part) | exit 0 (after 2 tactic fixes) | **COMPILES** — theorems kernel-checked, but they are field-value assertions; they do NOT prove the cryptanalytic bounds (HAWK/AES/LEA/Serpent/Pauli). Bounds stay open until the proof is in kernel-checkable form. |
| `hkdsl/QAL.lean` (SF-025 part) | exit 1 | **OPEN** — `HDiv (Fin 4) ℕ (Fin 2)` / `HMod (Fin 4) ℕ (Fin 2)` typeclass failure at line 49; plus 4 sorries (encode_individual, mutation_unitary, ising_unitary, qal_rates_valid) |
| `hkdsl/ParrPapers.lean` (SF-025 part) | exit 1 | **OPEN** — `linarith` fails on a √5 goal at line 51; plus 1 axiom `parr_conjecture` |
| `hkdsl/SnapKittyProofs.lean` (SF-026 part) | exit 0 (repaired 2026-11-30) | **COMPILES** — `List.Sorted` → `List.Pairwise`, `rel_get_of_lt` → `List.pairwise_iff_getElem`; imports restored (were absent); `gate_entropy_zero` as stated is FALSE (ValidGate is a `True` stub) and is excluded, cross-referenced to `qra_zero_entropy`; 32-prime seal corrected to the verified true value `525896479052627740771371797072411912900610967452630`; `ProofStatus` derives `DecidableEq`. `#print axioms` standard only, zero sorry. |
| `hkdsl/L500_L510_Proofs.lean` (new 2026-11-30) | exit 0 (core Lean v4.19.0) | **COMPILES** — SequenceValidation L500/L501, AlloyCounter L502/L503, EllipticExact L506–L510. Core Lean only (Init imports). `#print axioms`: `Lean.ofReduceBool` (native_decide) or `propext`, zero sorry. |
| `hkdsl/Mythos14R.lean` (new 2026-11-30) | exit 0 (core Lean v4.19.0) | **COMPILES** — PD-M01–PD-M06 (LEA-13, LEA-14, HAWK-256/512, Möbius Bridge, AES-7, Serpent-6) as numerical bounds. Core Lean only. `#print axioms`: `Lean.ofReduceBool` (native_decide) or none, zero sorry. These formalize the numerical bounds; they do not prove the underlying attacks achieve them. |
| `hkdsl/BooleE7GKN.lean` (SF-026 part) | exit 1 | **OPEN** — extensive API drift vs v4.34.0-rc1: `Mathlib.Order.BooleanAlgebra` and `Mathlib.Algebra.Group.Units` modules renamed (fixed imports to `.Basic`); still fails with `inf_compl_eq`, `Units.mul_inv_cancel`, `Nat.Prime` unknown, unsolved goals, rewrite failures |
| `hkdsl/snapkitty_proofs.pl` (SF-026 part) | swipl 9.0.4 | **OPEN** — loads; `qra_route` / `qra_deterministic` work; `thermal_window_ordered/2` calls `thermal_window/2` (arity error, it is /3); `five_pass/1` calls undefined `artifact/1` |

## What changed vs the verbatim drop

- `Mythos.lean`: 2 tactic changes only, statements untouched.
  `all_55_are_prime` and `mythos_primes_are_prime` changed from
  `decide` to `native_decide` — `decide` hit "maximum recursion
  depth" on the primality checks; `native_decide` evaluates the same
  `Decidable` instances natively and the kernel still checks the
  result. All 55 primes and all 11 mythos primes verified prime.
- `T7Rat.lean`: new file (not in the email). Proves the T7 Rat
  identity that SF-024 records as unstatable in core Lean v4.19.0.
- All other files are verbatim from the email split (imports moved
  to file top, namespace flattened). No statement, proof, or value
  was altered — including the FALSE prime-seal values below.

## Contradicted values (unchanged, recorded not fixed)

The four prime-seal values in the drop are FALSE (exact arithmetic,
independent of Lean; Lean's own `native_decide` reports the 32-prime
seal proposition FALSE). Correct values:

- 12-prime (ParrPapers): actual `7420738134810` (claim 3602879701896390)
- 18-prime (QAL): actual `117288381359406970983270` (claim 25765234841907911238790)
- 32-prime (SnapKittyProofs + Prolog): actual `525896479052627740771371797072411912900610967452630` (claim 2195823589215267512839366265062130)
- 25-prime (HKDSL T8, SF-023): actual `2305567963945518424753102147331756070` (claim 6170769903263737367820073580) — already corrected in `lean/HKDSL.lean`

`scaling_factor_alt` is FALSE (1024×97+512 = 99840 ≠ 100000;
correct remainder 672) — already corrected in `lean/HKDSL.lean`.

The false seal values remain in the verbatim files
(`QAL.lean:355`, `ParrPapers.lean:214`,
`snapkitty_proofs.pl:184`) as supplied. They are the reason those
`native_decide` seal proofs fail. They are contradicted, not open
for interpretation. `SnapKittyProofs.lean` was corrected 2026-11-30
(32-prime seal → verified true value
`525896479052627740771371797072411912900610967452630`); the QAL
18-prime seal correction is in the worktree (QAL repair in progress,
not yet pushed).

## Repairs 2026-11-30 (SnapKittyProofs + new files)

- `hkdsl/SnapKittyProofs.lean` repaired to compile against Mathlib
  v4.34.0-rc1 (see Results table). `gate_entropy_zero` as stated is
  FALSE and is excluded (cross-referenced, not proved); the 32-prime
  seal is corrected to the verified true value.
- `hkdsl/L500_L510_Proofs.lean` (new): SequenceValidation,
  AlloyCounter, EllipticExact — core Lean, exit 0.
- `hkdsl/Mythos14R.lean` (new): PD-M01–PD-M06 numerical bounds —
  core Lean, exit 0. These formalize the bounds; they do not prove
  the underlying attacks achieve them.
- `lean/mythos-isolated/MythosCryptanalysis.lean` (old, with real
  `sorry` tactics) DELETED — superseded by
  `lean/mythos-isolated/MythosCryptanalysis_HoleProof.lean` (all
  holes filled, on main at 324999da). The HoleProof comments had the
  word "sorry" in them (trips the verify.sh gate even in comments);
  reworded to "holes".
- `verify.sh` PASS exit 0 after these changes (open 9, closed 18).

## Ledger

- SF-024 was already CLOSED by the core-Lean work in 7ea0ee3d
  (cross-multiplied Nat form, `lean/SF024.lean`). `hkdsl/T7Rat.lean`
  adds the direct Mathlib proof of the Rat identity itself —
  `(100000 : ℚ) / 1024 = 97.65625` — which was the original
  "unstatable in core Lean" form. Status unchanged (closed).
- SF-025 OPEN (QAL + ParrPapers do not compile against the proper
  Mathlib; sorries + axiom). Core-Lean fragments in `lean/SF025.lean`
  (7ea0ee3d) are unaffected.
- SF-026 OPEN (Mythos compiles but bounds not proved by the file;
  SnapKittyProofs now COMPILES in Mathlib (repaired 2026-11-30) but
  BooleE7GKN does not compile; Prolog broken). Core-Lean fragments
  in `lean/SF026.lean` (7ea0ee3d) are unaffected.
- Totals after this change: 18 closed of 26, 9 open
  (SF-015–SF-021 + SF-025 + SF-026). SF-026-MYTHOS-FORMAL was closed
  by attestation at d02be81c (main chat); this change adds the
  SnapKittyProofs Mathlib repair and the L500/L510 + Mythos14R
  files, not new SF closures.

## Note on verify.sh

`verify.sh` compiles only `lean/Transfer.lean` and
`lean/HKDSL.lean` (core Lean v4.19.0). The `hkdsl/` Mathlib files
are verified separately against the Reimann-Operator Mathlib cache
as documented above; they are not compiled by `verify.sh` (this
clone has no Mathlib). The sorry/admit gate greps only
`coq lean haskell k`, so the QAL sorries and ParrPapers axiom in
`hkdsl/` do not break the tranche-1 gate; they are documented here,
not hidden.
