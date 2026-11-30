<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0 -->
<!-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->

# Gate 7 — Klong Runtime Validation

**Gate:** v1.1.0 Gate 7 — Klong runtime closure.
**Date:** 2026-11-29.

## Interpreter (obtained from upstream, verified)

| Field | Value |
|---|---|
| Source | https://t3x.org/klong/klong20221212.tgz |
| Version | 20221212 (latest on t3x.org) |
| Tarball SHA-256 | `5e1a4877228a3c643a99dbfd2d73e60bc3fa856e2615ac2fe78c80370e7f96b4` |
| Tarball size | 174,072 bytes |
| Author | Nils M Holm (t3x.org) |
| License | Public domain / CC0 (see LICENSE + CC0 in the tarball) |
| Build | `make` exit 0 (gcc, only -Wstringop-truncation / -Wrestrict warnings, no errors) |
| Binary | `kg` (742,896 bytes), `klong.image` (860,688 bytes) |
| Installed at | `~/workspace/.tools/klong/kg` (+ `klong.image`, + the tarball) |
| Built-in test | `./kg -n test.kg` exit 0, tail `ok!`, 0 `failed:` lines |

**Note:** Klong is a native C interpreter (S9 Scheme core). No Python,
no wrapper, no NumPy. The `-n` flag means "clean start, no image"; use
`-e expr` (evaluate, no interactive mode) or pass a script file.
Do NOT pipe stdin into the REPL — it does not exit on EOF cleanly
(it spewed bell characters in a loop when stdin was piped).

## Klong language facts (verified by running the interpreter)

- Functions take at most 3 arguments, bound to `x`, `y`, `z`. There is
  no 4th/5th argument; `w1`/`w2` do not exist.
- There is NO `>=` or `<=` operator. Only `>`, `<`, `=`, `~` (not).
  `>=` parses as `>` then `=` and produces `group: type error`.
- There is NO `abs` builtin. `abs(...)` errors `undefined: abs`.
  Absolute value of a number is `#x` (the magnitude/size operator):
  `#-0.5` → `0.5`.
- `|` is NOT absolute value for numbers (`|-0.5` → `-0.5`).
  `|` is reverse (lists) / OR (booleans).
- `{[a b c]; ...}` is NOT a named-parameter declaration. The `[a b c]`
  is a list expression. Parameters are `x`, `y`, `z`; give them local
  names with `::` (e.g. `lam::x`).
- `:` is the Shift dyad, not a statement separator. A stray `:` before
  an expression is a syntax error (`expected :), got: :;`).

## Validation of `klong/interchange.k` — FAILS (4 defects)

The file does NOT load. `./kg -q -l interchange.k` errors at line 28.
Each function was tested individually (definitions inlined, corrected
where noted) to isolate the defects.

| Function | As written | Result |
|---|---|---|
| `sinterval` | Uses `>=` and `<=` | FAILS: `group: type error: [10]`. Klong has no `>=`/`<=`. Correct form verified: `(~(lam<lo))&(~(lam>hi))` → `sinterval(5;1;10)` = 1, `sinterval(0;1;10)` = 0. |
| `rmask` | Stray `:` before the result; uses `<=` and `abs` | FAILS: syntax error at line 28 (`expected monad, got: ::(`), then `abs` is undefined and `<=` is invalid. Correct form verified (3 args, `ltol` hardcoded to 1, `#` for abs, `~(...)` for `<=`): `rmask(0.5;0.01;0.1)` = 1, `rmask(0.5;0.5;0.1)` = 0. |
| `jscore` | Takes 5 args (`ent nov prog res w`), references `w1`/`w2` | FAILS: Klong functions take at most 3 args (`x`,`y`,`z`). `w1`/`w2` do not exist. Needs restructuring (e.g. pass the weight vector as a single list argument). |
| `compact` | `compact::{[a m];a::x;m::y;a@&m}` | PASSES as written: `compact([10 20 30];[1 0 1])` → `[10 30]`. |
| `validsoa` | Takes 2 args but body only uses `x` (monad); `n` computed from `cols`, not passed in | FAILS: `wrong arity: :monad` when called with 2 args. `n` should come from `y`. |

**Net:** 1 of 5 functions (`compact`) works as written. The other 4
need correction. The corrected forms above were verified to produce
the right values; they are recorded here for reference, NOT applied
to `interchange.k` (that file is Ahmad's; no edit without his approval).

## Validation vs ngn/k and Fortran

- **ngn/k:** NOT installed (no `k` binary on PATH, no ngn/k in
  `~/workspace/.tools/`). Comparison against ngn/k is OPEN — it needs
  ngn/k to be obtained and installed first.
- **Fortran:** `kernels/ro_kernels.f90` exists, but there is no valid
  Klong output to compare against it until `interchange.k` is fixed
  (the Klong side does not execute). Comparison is OPEN pending the
  `interchange.k` corrections.

## Disposition

- The Klong runtime itself is CLOSED: official interpreter obtained,
  built, tested, installed, version/hash/license recorded.
- `interchange.k` is NOT validated: 4 defects recorded above, for
  Ahmad to fix (or to direct).
- ngn/k and Fortran comparisons are OPEN (blocked on the above).

**Recorded:** 2026-11-29.
