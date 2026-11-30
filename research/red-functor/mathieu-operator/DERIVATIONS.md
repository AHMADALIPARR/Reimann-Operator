# RED–Mathieu Mathematical Derivations

## 1. Weighted skew-adjoint identity

Let \( a > 0 \), \( b > 0 \), \( w = \sqrt{ab} > 0 \).

\[
J = \begin{pmatrix} 0 & a/w \\ -b/w & 0 \end{pmatrix}, \quad
G = \begin{pmatrix} b & 0 \\ 0 & a \end{pmatrix}.
\]

Direct multiplication yields
\[
J^\dagger G + G J = 0.
\]

## 2. Operator \( B = i J \)

\[
B^2 = (i J)^2 = -J^2 = I,
\]
since \( J^2 = -I \). The weighted relation \( B^\dagger G = G B \) follows from the skew-adjoint identity and the factor of \( i \).

## 3. Spectral projectors

\[
P_\pm = \frac{I \pm B}{2}.
\]

- Idempotence: \( P_\pm^2 = P_\pm \) (from \( B^2 = I \)).
- Weighted self-adjointness: \( P_\pm^\dagger G = G P_\pm \).
- Orthogonality: \( P_+ P_- = 0 \).
- Completeness: \( P_+ + P_- = I \).

## 4. Imaginary-time exponential

On the spectral decomposition of a nonnegative generator \( A \) with \( A P_+ = \lambda_+ P_+ \), \( \lambda_+ \ge 0 \),

\[
e^{-u A} = e^{-u\lambda_+} P_+ + e^{-u\lambda_-} P_-.
\]

## 5. Positive contraction semigroup

If the spectrum of \( A \) is nonnegative, then \( T(u) = e^{-u A} \) is a strongly continuous contraction semigroup of positive operators on the weighted space.

## 6. Analytic Mathieu truncation

Let \( Z(\beta) = \sum_{n=1}^\infty d_n e^{-\beta(n-1/8)} \).

The remainder after grade \( N \) satisfies
\[
R_N(\beta) \le e^{-\beta(N+7/8)/2} \, Z(\beta/2)
\]
by termwise comparison of the tail against a shifted copy of the full series (using the known growth of Mathieu coefficients from the mock modular form).

These identities are mathematical derivations. They are not Why3 receipts.
