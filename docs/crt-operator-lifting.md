<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
     Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->
# CRT Operator Lifting (ADR-008 Phase 3)

The residue-space isomorphism induced by the Chinese Remainder Theorem, its
unitary lift to the function space, and the CRT decomposition of an operator.
All numerical values are the ZM-02 fixture, independently verified in C
(`src/ro_crt.c`, `ro crt-check`) and in Lean (UORW `ZMCandidates.lean`).
Nothing here allocates the M x M matrix. M = 948892238557.

## 1. The classical CRT isomorphism

Let m_1, ..., m_n be pairwise coprime positive integers and M = m_1 * ... * m_n.
The CRT isomorphism is the ring isomorphism

    phi : Z/MZ -> prod_i Z/m_i Z
    phi(x) = (x mod m_1, ..., x mod m_n)

with inverse, for residues (r_1, ..., r_n),

    phi^{-1}(r_1, ..., r_n) = sum_i r_i * c_i * inv_i  (mod M)

where c_i = M / m_i (the cofactor) and inv_i = c_i^{-1} mod m_i (the modular
inverse, which exists because gcd(c_i, m_i) = 1 when the moduli are pairwise
coprime). The map is a bijection because the moduli are pairwise coprime; it
is a ring isomorphism because reduction mod m_i is a ring homomorphism in each
coordinate and the inverse is the CRT reconstruction.

ZM-02 instance (n = 4). Moduli, cofactors, inverses, residues of a + b:

    moduli    977        983        991        997
    cofactors 971230541  965302379  957509827  951747481
    inverses  353        806        379        435
    residues  274        652        919        472

for a = 123456789, b = 987654321, a + b = 1111111110. The reconstruction is
1111111110, which equals (a + b) mod M directly. Verified in C
(`ro crt-check`: reconstruction 1111111110, direct 1111111110, match true)
and in Lean (UORW `ZMCandidates.lean`: `zm02_M`, `zm02_pairwise_coprime`,
`zm02_reconstruction`, `zm02_congruences`, all `by decide`, zero axioms).

The classical isomorphism is a statement about rings (Z/MZ and the product
ring). It says nothing about Hilbert spaces or operators. The operator-theoretic
content is in section 2.

## 2. The unitary

Let H = C^(Z/MZ), the space of complex-valued functions on Z/MZ with the
standard inner product <f, g> = sum_x conj(f(x)) g(x). Its dimension is M.
Let K = C^(prod_i Z/m_i Z), the functions on the product set, also of dimension
M (since |prod_i Z/m_i Z| = prod_i m_i = M).

The CRT isomorphism phi induces a linear map U : H -> K by pullback along
phi^{-1}:

    (U f)(y) = f(phi^{-1}(y))   for y in prod_i Z/m_i Z.

In the standard bases (delta_x for x in Z/MZ, delta_y for y in the product),
the matrix elements are

    U_{y,x} = 1  if y = phi(x), else 0.

That is, U is the permutation matrix of the bijection phi. A permutation matrix
is unitary: U* U = I and U U* = I, because

    (U* U)_{x,x'} = sum_y conj(U_{y,x}) U_{y,x'}
                  = sum_y delta_{y, phi(x)} delta_{y, phi(x')}
                  = delta_{phi(x), phi(x')} = delta_{x,x'}

using that phi is injective, and similarly for U U*. No matrix is allocated:
the matrix elements are the symbolic formula U_{y,x} = delta_{y, phi(x)}.

The unitary is the operator-theoretic lift of the classical isomorphism. The
classical isomorphism is a bijection of sets (and a ring isomorphism); the
unitary is the induced isometry of Hilbert spaces. They are not the same object:
phi acts on residues, U acts on functions of residues. Conflating them is the
error this section exists to prevent.

## 3. The tensor-product structure

The function space on a product set is the tensor product of the function
spaces on the factors:

    C^(prod_i Z/m_i Z) ~= tensor_i C^(Z/m_i Z)

via (f_1 (x) ... (x) f_n)(r_1, ..., r_n) = f_1(r_1) * ... * f_n(r_n), and on
basis vectors delta_{(r_1,...,r_n)} = delta_{r_1} (x) ... (x) delta_{r_n}.
So the unitary is

    U : C^(Z/MZ) -> tensor_i C^(Z/m_i Z).

The tensor factors are the spaces C^(Z/m_i Z), one per modulus, of dimensions
977, 983, 991, 997. Their product is M = 948892238557, the dimension of both
sides. This tensor-product decomposition is the CRT decomposition of the
Hilbert space. It is distinct from ADR-007's MTC carrier (V_T (x) V_O, 24
dimensions, q = 4 / T = 3 / O = 8 = 96 classes): no mathematical relation
between the CRT tensor factors and the MTC carrier is claimed here, and none
is used. The two structures stay separate unless an explicit relation is
established.

## 4. The CRT decomposition of an operator

Let D be an operator on H = C^(Z/MZ). Its CRT decomposition is the conjugated
operator on the tensor-product space:

    D_CRT = U D U^{-1} : tensor_i C^(Z/m_i Z) -> tensor_i C^(Z/m_i Z).

Its matrix elements in the residue basis are symbolic:

    (D_CRT)_{y,y'} = D_{phi^{-1}(y), phi^{-1}(y')}.

For the ZM-02 moduli the matrix would be 948892238557 x 948892238557. It is
never constructed, stored, or iterated over. Every computation uses the
symbolic formula, which needs only phi and phi^{-1} (both O(n) modular
operations, implemented in `src/ro_crt.c` as `ro_crt_decompose` and
`ro_crt_reconstruct`).

Unitarity of the decomposition follows from unitarity of U: conjugation by a
unitary preserves self-adjointness, spectrum, and norm. If D is self-adjoint
on H, then D_CRT is self-adjoint on the tensor-product space, with the same
spectrum. The CRT decomposition changes the basis, not the operator.

## 5. What this does not claim

- The spectral correspondence of `RiemannDiracOperator` is a hypothesis (a
  field of the structure), not a proven theorem. Nothing here admits RH.
  The CRT decomposition is a change of basis for a finite-dimensional operator;
  it does not construct the Dirac operator, prove self-adjointness, or prove
  the spectral correspondence.
- The prime-mode Hamiltonian (Phase 4) and the thermodynamic identities
  (Phase 5) are separate phases. The CRT decomposition applies to operators on
  the finite residue space; the Hamiltonian is unbounded and needs its own
  treatment.
- No relation to ADR-007's MTC is claimed (section 3).

## 6. Lean formalization target (Phase 8)

The definitions above are to be formalized in Lean under `lean-checked/`
as `Arithmetic/CRT.lean`, using Mathlib's `ZMod` and the CRT API. The UORW
Lean statements to cite (from `ZMCandidates.lean`, all `by decide`):

    theorem zm02_M : 977 * 983 * 991 * 997 = 948892238557
    theorem zm02_pairwise_coprime : (all six gcd pairs = 1)
    theorem zm02_reconstruction :
      (123456789 + 987654321) % 948892238557 = 1111111110
    theorem zm02_congruences :
      1111111110 % 977 = (123456789 + 987654321) % 977 ∧ ...

Status: the Lean formalization is NOT done in this document. The lean-checked
project has never been built in this environment (no `.lake/`, Mathlib not
built, and the pinned toolchain `leanprover/lean4:v4.34.0-rc1` differs from the
installed v4.34.1). Building Mathlib from scratch is hours of work and is
deferred to Phase 8. This document is the definition Phase 8 formalizes; it
does not claim Lean verification.
