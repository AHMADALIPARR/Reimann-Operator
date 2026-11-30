# RED–Mathieu Mathematical Derivations

**Status:** mathematical derivation (not a Why3 receipt, not a numerical simulation).  
Nine matrix identities below have been cross-checked by independent SymPy symbolic verification.  
Debt remains open until mechanically checked discharge of the original propositions.

## Setup

Let \( a > 0 \), \( b > 0 \), \( w = \sqrt{ab} > 0 \).  
Define the normalized Jacobian and the weighted metric:

\[
J = \begin{pmatrix} 0 & a/w \\ -b/w & 0 \end{pmatrix}, \qquad
G = \begin{pmatrix} b & 0 \\ 0 & a \end{pmatrix}.
\]

Direct computation yields \( J^2 = -I \).

## 1. Weighted skew-adjoint identity

Compute
\[
J^T = \begin{pmatrix} 0 & -b/w \\ a/w & 0 \end{pmatrix}.
\]

\[
J^T G = \begin{pmatrix} 0 & -ab/w \\ ab/w & 0 \end{pmatrix}, \qquad
G J = \begin{pmatrix} 0 & ab/w \\ -ab/w & 0 \end{pmatrix}.
\]

Hence
\[
J^T G + G J = 0.
\]
Equivalently, the \( G \)-adjoint satisfies \( J^{\dagger_G} + J = 0 \).  
(This corrects the earlier lemma that only asserted metric positivity.)

## 2. Operator \( B = i J \)

\[
B^2 = (i J)^2 = i^2 J^2 = (-1)(-I) = I.
\]

From the skew-adjoint relation,
\[
B^{\dagger_G} = (i J)^{\dagger_G} = -i J^{\dagger_G} = -i (-J) = i J = B,
\]
so \( B^{\dagger_G} = B \) (i.e., \( B^\dagger G = G B \)).

## 3. Spectral projectors

\[
P_\pm = \frac{I \pm B}{2}.
\]

- **Idempotence.**  
  \( P_+^2 = \frac14 (I + 2B + B^2) = \frac14 (I + 2B + I) = P_+ \).  
  Likewise \( P_-^2 = P_- \).

- **Completeness.**  
  \( P_+ + P_- = I \).

- **Orthogonality.**  
  \( P_+ P_- = \frac14 (I - B^2) = 0 \).

- **Weighted self-adjointness.**  
  Since \( B^{\dagger_G} = B \), we have \( P_\pm^{\dagger_G} = P_\pm \).

## 4. Imaginary-time exponential via spectral decomposition

On any finite-dimensional invariant subspace on which \( B \) acts as \( \operatorname{diag}(+1,-1) \), the spectral calculus gives
\[
e^{-u A} = e^{-u\lambda_+} P_+ + e^{-u\lambda_-} P_-
\]
whenever \( A \) is a polynomial in \( B \) (or more generally a function of the spectral projectors) with eigenvalues \( \lambda_\pm \).

## 5. Positive contraction semigroup

Let \( A \) be a nonnegative self-adjoint operator (with respect to the weighted inner product) whose spectrum lies in \( [0,\infty) \).  
Then \( T(u) = e^{-u A} \) for \( u \ge 0 \) is a strongly continuous contraction semigroup of positive operators:
\[
\|T(u)\| \le 1, \qquad T(u+v) = T(u)T(v), \qquad T(0) = I.
\]
(The finite-dimensional case follows at once from the spectral decomposition above.)

## 6. Analytic Mathieu truncation theorem

Let \( d_n = \dim K_n \) be the Mathieu graded multiplicities and define the heat trace
\[
Z(\beta) = \sum_{n=1}^\infty d_n \, e^{-\beta(n-1/8)}, \qquad \beta > 0.
\]
The remainder after grade \( N \) is
\[
R_N(\beta) = \sum_{n=N+1}^\infty d_n \, e^{-\beta(n-1/8)}.
\]

**Claim.**
\[
R_N(\beta) \le \exp\Bigl[-\frac{\beta(N+7/8)}{2}\Bigr] \, Z(\beta/2).
\]

**Proof (termwise).**  
For every \( n \ge N+1 \) we have \( n - 1/8 \ge N + 7/8 \).  
The elementary inequality
\[
\exp\bigl(-\beta(n-1/8)\bigr)
  \le \exp\Bigl[-\frac{\beta(N+7/8)}{2}\Bigr]
     \exp\bigl(-\tfrac{\beta}{2}(n-1/8)\bigr)
\]
holds precisely when
\[
n-1/8 \ge N + 7/8,
\]
which is true for all terms in the tail.  
Multiplying by the nonnegative coefficient \( d_n \) and summing therefore yields the stated bound.  

Convergence of \( Z(\beta) \) for every \( \beta > 0 \) follows from the exponential decay dominating the known polynomial (or sub-exponential) growth of the Mathieu Fourier coefficients of the mock modular form \( H(\tau) \).

## Cross-reference

The nine matrix identities (normalization, \( J^2 = -I \), skew-adjointness, \( B^2 = I \), \( B \) self-adjointness, and the four projector laws) have been independently verified by symbolic matrix arithmetic in SymPy.  
They are used here solely as cross-reference evidence; they are not Why3 receipts and do not discharge any registered obligation.

Debt remains 8 (OPEN).
