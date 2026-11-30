# RED–Mathieu semantic operator contracts
# Extracted from NumPy float64/complex128 oracle computations
# Production languages: BQN, AWK, C. Python is oracle only.

## RED_JACOBIAN
input: C, L, g_prime (positive reals)
output: 2×2 real matrix
signature: (C, L, gp) → J
expression: J = [[0, 1/(C*gp)], [(1-gp)/L, 0]]
invariant: J² = -ω² I with ω = sqrt( (gp-1)/(L C gp) )

## RED_NORMALIZE
input: a>0, b>0
output: w = sqrt(a*b), J_norm with J_norm² = -I
expression: j12 = a/w, j21 = -b/w

## WEIGHTED_ADJOINT
input: J_norm, G = diag(b, a)
contract: Jᵀ G + G J = 0 (residual max abs = 0.0 in float64 oracle)

## SPECTRAL_PROJECTOR
input: B = i J_norm
output: P± = (I ± B)/2
contracts: P±² = P±, P+ + P- = I, P+ P- = 0 (max residual ~1e-18)

## SIGMA_MIN
input: 2×2 matrix
output: smallest singular value
reference: for normalized J, σ_min ≈ 0.03212003984621261

## MATHIEU_GRADE
compressed record: grade n, energy = (8n-1)/8, multiplicity d_n
grades 1..5: 90, 462, 1540, 4554, 11592

## HEAT_TRACE
Z(β) = Σ d_n exp(-β E_n)
oracle Z(1) ≈ 378.26969815109317

## TRUNCATION_BOUND
R_N(β) ≤ exp(-β(N+7/8)/2) Z(β/2)
proved termwise by ordering of energies
