# debt_fanout.bqn - Inverted proof debt across 64 primes fanning to null point

# First 64 primes via trial division filter
IsPrime = {0 < (0 = x | 2 + iota floor sqrt x) / 1}
Primes64 = 64 take (IsPrime each 2 + iota 500) / 2 + iota 500

# Inverted prime ladder (64 primes down -> 0 at null sink)
InvLadder = (reverse Primes64) join 0

# Geometric / structural BQN symbol operators:
#   OpFlip  : invert sign/parity weight on odd vs even index
#   OpFan   : fan a prime node into [prime, parity_sign, debt_weight, null_dist]
#   OpAudit : inverted proof debt (positive = unclosed debt; 0 = discharged; -1 = null sink)
OpFlip = {((1 - 2 * 2|x) * 1 + iota 3) reverse (1 + iota 3)}
OpFan  = {
  p = x
  s = -1 * 2|p
  w = + reduce OpFlip p
  d = (0=p) ? -1 ; (w - |p)
  (p, s, w, d)
}

# Fan out across all 64 inverted primes + null point (65 rows x 4 cols)
FanMatrix = > OpFan each InvLadder

# Extract columns
PrimesCol = 0 select FanMatrix
SignsCol  = 1 select FanMatrix
WeightCol = 2 select FanMatrix
DebtCol   = 3 select FanMatrix

# Broken inversion check
OpenDebtMask = 0 < DebtCol
TotalInvertedDebt = + reduce OpenDebtMask / DebtCol
NullPointReached = 0 = first reverse PrimesCol

# Summary vector
DebtSummary = (count Primes64, + reduce OpenDebtMask, TotalInvertedDebt, NullPointReached)
