# Analytic Kernel & Formal Boundary Synthesis

## 1. Analytic Reference Kernel (K / Primon Gas — `main` @ `37d0de6`, PR #5)
- **Zero-dependency executable math:** The 98-line K implementation expresses the truncated Euler product and thermodynamic observables directly without external libraries or build scaffolding:
  - Local factor: `zp:{[p;s]1%(1-powf[p;-s])}` $\equiv z_p(s) = (1 - p^{-s})^{-1}$
  - Partition function & energy: `Zof:{[P;s]*/zp[;s]'P}` ($\prod_p z_p(s)$) and `Uof` ($\sum$)
  - Derived state: `row` computes `logZ` once and derives $F = -\ln Z / s$ and $S = s(U - F)$ from it, preventing column drift by construction.
- **Self-verifying inputs & computed references:**
  - `genP64` regenerates the 64-prime table via trial division (`ispr`), and `checkP64` asserts parity against hardcoded `P64` (logging `1`).
  - `zeta2ref` ($\pi^2/6$) and `zeta4ref` ($\pi^4/90$) are computed from $\pi$; only `zeta3ref` (Apéry's constant) is stored.
- **Hand-verified benchmark ($s = 2$):**
  - `Z64 = 1.6441612228341203`, `logZ = 0.49723035924304143`, `F = -0.24861517962152072`, `S = 1.6309159213916564`, with bosonic occupations $n_2 = 1/3$ and $n_3 = 1/8$.
- **Known arithmetic subtlety:** K's right-to-left evaluation causes `goldilocksPrimeF` to compute $2^{64} - (2^{32} + 1)$ rather than $2^{64} - 2^{32} + 1$; at IEEE-754 double precision the offset of $2$ is below resolution, leaving logged values unaffected.

## 2. Formal / CRT Boundary (`UORW`, `lean2m2`, `willow-mums`)
- **No Modula-2 or CRT in `lean2m2`:** `lean2m2` (`~/workspace/Lean2M2` $\equiv$ `lean-formalization/lean2m2/`) contains no `.m2` files and no Chinese Remainder Theorem proofs. References to "modula" and "remainder" are fixed-width two's-complement `BitVec` arithmetic (`formal/WordDialect/Word.lean`) and Forth division operators (`MOD`, `UM/MOD`, `FM/MOD`). `willow-mums` likewise contains no CRT.
- **CRT is already closed in `UORW` (`ZM-02`):** Kernel-verified across Lean (`ProofCertificateFixed.lean` / `zm02_reconstruction`, axiom-free), Coq (`KernelCheckNew.v`), and Isabelle (`UORW_Oracle.thy`) for:
  $$M = 948{,}892{,}238{,}557 = 977 \times 983 \times 991 \times 997, \quad (a+b)\bmod M = 1{,}111{,}111{,}110$$
  with CRT inverses `353, 806, 379, 435`.
- **Integration constraint for word-level proofs:** Because $M \approx 2^{40}$, `ZM-02` cannot fit in a 32-bit word. Any future bridge expressing `UORW`'s CRT witness inside `lean2m2`'s `WordDialect` must target 64-bit words and be checked directly against `formal/WordDialect/Word.lean`.
