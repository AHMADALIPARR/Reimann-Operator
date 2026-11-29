<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
     Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->
# Klong Array Contract (ADR-008, Blocker 2)

The language semantics in this contract are taken from the authoritative
Klong documentation (Nils M Holm, version 2022-12-12):

- https://www.t3x.org/klong/klong-ref.txt.html (Reference Manual)
- https://t3x.org/klong/klong-qref.txt.html (Quick Reference)
- https://t3x.org/klong/klong-intro.txt.html (Introduction)
- https://t3x.org/klong/ (index)

ngn/k remains the primary formula-first mathematical reference
(`sedona-k/sedona.k`). This contract states what a Klong port must
satisfy; it does not replace the ngn/k reference.

Status: **documentation-complete, runtime-unverified.** No compatible
Klong interpreter is available in this environment (`klong`/`kg` not
installed, none on PATH), so no Klong code in this repo has been executed.
The optional Klong thermodynamic port is NOT a blocking dependency of
ADR-008.

## 1. Right-to-left evaluation

Klong has no precedence rules. Dyadic verbs associate to the right.

- EBNF (Reference Manual, SYNTAX): `e := x | x d e` — "a factor or a
  dyadic operation applied to a factor and an expression. I.e. dyads
  associate to the right."
- `1-2-3` means `1-(2-3)`, not `(1-2)-3`.
- Introduction: "They have no precedence rules and evaluate from the
  right to the left, i.e. 1-2-3 means 1-(2-3) but, as usual, parentheses
  can be used to regroup operations."

## 2. Explicit parenthesization

Parentheses `(...)` group an expression and override the right-to-left
default. Any expression whose intended grouping differs from
right-to-left association must be parenthesized explicitly. There is no
operator precedence to fall back on.

## 3. Native exponentiation

- `a^b` (Power) is a native dyadic operator: "Compute 'a' to the power
  of 'b' and return the result. Both 'a' and 'b' must be numbers. The
  result of a^b cannot be a complex number." (Reference Manual, OPERATORS)
- Examples: `2^0 --> 1`, `2^8 --> 256`, `2^-5 --> 0.03125`,
  `2^0.5 --> 1.41421356237309504`.
- `.fastpow` (a variable): when true, `x^y` compiles to `.pow(x;y)`,
  "which makes computations involving powers of real numbers much faster
  (about eight times on the author's hardware)."
- There is no built-in `exp` function. `exp(x)` must be written as
  `E^x` for a constant `E`, or computed by a series.

## 4. Implicit function arguments

- A function is a program in braces: `{...}`. There are no argument
  lists.
- The symbols `x`, `y`, `z` are the (read-only) implicit arguments:
  `{x}` is a monad, `{x+y}` a dyad, `{x+y+z}` a triad. A function
  containing `x` is automatically monadic; containing `x` and `y`,
  dyadic; containing all three, triadic. A function takes at most
  three arguments.
- Local variables are declared in a bracketed list at the start of the
  function and are dynamically scoped: `{[variables];program}`.
  Example: `sqr::{[a];a::x;{(x+a%x)%2}:~a}`.
- Assignment is `::` (Define), e.g. `inc::{x+1}`, `a::1`. This differs
  from ngn/k, where `:` assigns.
- Comments are shifted strings: `:"..."`. This differs from ngn/k,
  where `/` starts a comment.
- `:` (Shift) before a symbol quotes it (`:foo` is the literal symbol
  `foo`); before an operator it forms a two-character operator (`:^`,
  `:$`, `:=`); shifting a number or character has no effect.

## 5. Each and reduction semantics

- Each `f'a`: apply `f` to each element: `f(a1),...,f(aN)`.
- Each2 `a f'b`: `f(a1;b1),...,f(aN;bN)`.
- Each-Left `a f:\b`: `f(a;b1),...,f(a;bN)`.
- Each-Right `a f:/b`: `f(b1;a),...,f(bN;a)`.
- Each-Pair `f:'b`: `f(a1;a2),...,f(aN-1;aN)`.
- Over `f/a`: left fold, `f(...f(f(a1;a2);a3)...;aN)`.
- Over-Neutral `a f/b`: `f(...f(f(a;b1);b2)...;bN)`.
- Converge `f:~a`: apply `f` repeatedly until a fixpoint.
- While `a f:~b`: while `a(b)`, apply `f` to `b`.
- Iterate `a f:*b`: apply `f` to `b`, `a` times.
- Scan-* (`f\a`, `a f\b`, `f\~a`, `a f\~a`, `f\*a`) are the Scan
  counterparts: they collect intermediate results in a list.
- Atomic operators traverse lists automatically, e.g.
  `a-[b c d] = (a-b),(a-c),(a-d)` and `[a b c]-[d e f] = (a-d),(b-e),(c-f)`.
- Klong does not overload operators by operand type the way K does.
  In K, `f/x` may be Over or a fixpoint and `x f/y` may be fold, while,
  or iterate depending on the type of `x`. Klong uses distinct operators
  (`f/x`, `f:~x`, `x f:~y`, `x f:*y`).

## 6. Integer representation

- Integers are `-?[0-9]+`. "There is no limit on the values of integers."
  (Reference Manual, LEXEMES.) Integers are arbitrary-precision.
- Binary `0b[01]+`, octal `0o[0-7]+`, hexadecimal `0x[0-9a-fA-F]+`.
- The minus sign is only recognized where a constant is expected (list
  and dictionary literals). In expression contexts, `-1` parses as the
  `-` operator applied to `1`. `[-1]` parses as `[-1]`.

## 7. Real-number precision

- Reals are `-?[0-9]+\.[0-9]*`, with an optional exponent part
  (`-?[0-9]+e[+-]?[0-9]+` or with a fractional part). `1.` is a valid
  real number; `.1` is not (it is a symbol).
- `.e` (Epsilon): "the smallest value by which two real numbers
  0.1 <= x < 1 can differ... the actual value of .e is
  implementation-dependent. On a 9-digit implementation, it would be
  0.000000001 (1e-9)." Real precision is implementation-dependent;
  the reference implementation is 9-digit.
- `~` (Match) compares real numbers with a relative-epsilon algorithm:
  two reals match if they are "sufficiently similar". Example:
  `sq2~sq2+10*.e` is true even though the operands differ by 10 times
  Epsilon.
- `_` (Floor): "loss of precision is predicted by comparing real number
  precision to the exponent, which is a conservative guess."

## 8. Logarithm and exponential library availability

- **Klong has no built-in `ln` or `exp` operator.** The operator table
  in the Reference Manual lists no `ln` or `exp`. The system functions
  (names starting with `.`) include no logarithm or exponential.
- The only `ln` in the Reference Manual is in the `.e` (Epsilon)
  section: "The logarithm to base 10 of %.e (ln(%.e)%ln(10)) equals the
  number of digits in the mantissa of a real number." It is used there
  as a function call, i.e. `ln` is a library or user-defined function,
  not a built-in.
- Consequence for a port of the sedona-k thermo primitives: the ngn/k
  forms `` `exp@`` and `` `ln@`` have no direct Klong built-in
  equivalent. A Klong port must define `exp` and `ln` itself (for
  example `exp(x)` as `E^x` with a constant `E`, and `ln` by a series
  or Newton iteration), or load a library that provides them. Do not
  assume they exist.
- `a^b` (Power, section 3) is the native exponentiation and is the
  building block for `exp`.

## 9. Interchange format invariants

The SoA (structure-of-arrays) interchange adapter is
`klong/interchange.k`. Its invariants:

- Columns are flat lists; every column has the same length `N`.
  `validsoa` checks this: `n::#(*cols)` (length of the first column),
  then `&/{(#x)=n}'cols` (every column has length `n`, reduced by
  Min-Over/And-Over).
- Status constants are integers via `::` (Define): `ACTIVE::1`,
  `PRUNED::2`, `INVALID::-1`.
- `sinterval` returns 1 if `lo <= lam <= hi`, else 0:
  `(lam>=lo)&(lam<=hi)`.
- `rmask` returns `(res <= tol) & (|zr - 0.5| <= ltol)`.
- `jscore` returns `J = w1*ent + w2*nov + w3*prog - w4*res` for a
  weight vector `w` of length 4.
- `compact` selects elements where the mask is 1: `a@&m` (`&m` is
  Expand/Where, the indices of the non-zero mask entries).
- Arrays are row-major; `^a` (Shape) gives dimensions, `a:^b`
  (Reshape) reshapes. A list of equal-length sublists is an N-array;
  a list of unequal-length sublists is a vector.
- Modules are opened with `.module(:name)` and closed with
  `.module(0)`; external files load with `.l("file")`.

### Adapter conformance (observed, not asserted)

- `sinterval`, `compact`, `validsoa` use only documented operators and
  the implicit arguments `x`, `y`, `z`. They conform to this contract.
- `rmask` references `abs`, which is not a built-in operator or system
  function in the documented language. The magnitude must be defined
  (or replaced by an explicit computation) before `rmask` can run.
- `jscore` references `w1` and `w2`, which are not among the implicit
  arguments (`x`, `y`, `z`). A Klong function takes at most three
  arguments, so the weight vector `w` cannot be passed as a fourth
  argument; it must be bound another way (a module variable, or the
  weights passed as a single list argument and indexed). `rmask`
  declares four locals but only three arguments exist; `ltol::1`
  hardcodes the tolerance to 1.
- These are adapter gaps, recorded here. They are not fixed in this
  contract; the contract states what the adapter must satisfy.

## 10. What a Klong port of the thermo primitives must do

- Preserve ngn/k as the primary reference. The Klong port is an
  optional second implementation, not a replacement.
- Re-express each primitive with explicit parenthesization (section 2),
  because Klong has no precedence rules.
- Replace `` `exp@`` and `` `ln@`` with defined functions (section 8);
  do not assume built-ins exist.
- Use `a^b` for exponentiation (section 3), `f'a` (Each) and `f/a`
  (Over) for the reductions over the prime list (section 5).
- Keep exact integer arithmetic (section 6) separate from real
  arithmetic (section 7). Never use a floating representation of the
  Goldilocks prime as an exact field modulus.
- The port is documentation-complete and runtime-unverified until a
  compatible interpreter executes it and its output is compared against
  the ngn/k log (`sedona-k/logs/run-thermo.txt`) and the C/Fortran
  cross-checks.
