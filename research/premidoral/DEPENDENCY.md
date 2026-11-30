# Multiplicity Functor Spine — Mathematical Dependency Graph

Bel esprit D'accord Trust / SnapKitty Research Lab
Copyright (C) 2026 Bel esprit D'accord Trust / SnapKitty Collective.
License: GNU Affero General Public License v3 or later.

## Roots (no dependencies inside the spine)

- FTA — the fundamental theorem of arithmetic (classical). Every
  ESTABLISHED therom in Part I depends on it.
- PM-001 (prime object), PM-033 (layer indexing) — architectural
  definitions; they are roots.
- Classical knot theory: Schubert prime decomposition (PM-009),
  Jones polynomial multiplicativity (PM-012), Reidemeister theorem
  (PM-013), Shor's algorithm (PM-019), CRT (PM-017/PM-018).

## Dependency edges (A -> B means B depends on A)

```
FTA -> PM-002 -> PM-003, PM-004, PM-005, PM-006, PM-017, PM-021, PM-024
PM-002 -> PM-008, PM-028, PM-034, PM-041, PM-061, PM-064
PM-001 -> PM-007, PM-009, PM-025
PM-009 -> PM-010, PM-011, PM-013, PM-046
PM-010 -> PM-012
PM-017 -> PM-018, PM-020
PM-025 -> PM-026 -> PM-027, PM-029, PM-030, PM-031, PM-032
PM-026 -> PM-032 -> PM-016, PM-062
PM-027 -> PM-047, PM-059
PM-033 -> PM-034, PM-035, PM-036, PM-037, PM-040, PM-042, PM-043,
          PM-045, PM-047, PM-051, PM-052, PM-054, PM-055, PM-056,
          PM-057, PM-061, PM-064
PM-036 -> PM-034 (admissibility cutoff)
PM-037 -> PM-048, PM-063
PM-041 -> PM-050 (PM-050 contradicts PM-041's plain-sum invariance
          when the alternating sign is imposed)
PM-043 -> PM-053, PM-060
PM-024 -> PM-044
PM-034 -> PM-058
PM-032 -> PM-062 (corrected form only)
```

## Contradiction propagation

A contradicted therom poisons everything that depends on it as stated:

- PM-008 (contradicted) — no dependents; isolated.
- PM-015 (contradicted) — no dependents; isolated.
- PM-020 (contradicted) — no dependents; isolated.
- PM-032 (contradicted) — poisons PM-016 and PM-062 AS STATED. Both
  are CONDITIONAL on the corrected form ([U,Q]=0). The corrected form
  is implemented (c/premidoral.c) but the general proof is outstanding.
- PM-038 (contradicted) — no dependents; isolated.
- PM-039 (contradicted) — no dependents; isolated.
- PM-049 (contradicted) — no dependents; isolated.
- PM-050 (contradicted) — depends on PM-041 (established) but the
  alternating-sign claim is false; PM-041 itself is unaffected.
- PM-063 (contradicted) — depends on PM-037 (conjectural); the
  boundary-unitarity claim is false as stated regardless.

## What the established core supports

The firmly established core is: PM-002, PM-003, PM-004, PM-005, PM-006,
PM-012, PM-013, PM-017, PM-018, PM-027, PM-041, PM-047, PM-055, plus
the 14 architectural definitions. Everything the implementation builds
on (the multiplicity functor, the spiral E(N)=ln N, the Fock
identification, layer fusion, energy additivity, spectrum completeness)
is inside this core. Nothing in the implementation depends on a
contradicted or conjectural therom.
