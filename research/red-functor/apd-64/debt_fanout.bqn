# debt_fanout.bqn - Inverted proof debt across 64 primes fanning to null point
#
# Translated from the original APL/J-style pseudocode (IsPrime = {...},
# words like each/take/select/join/reduce) into valid CBQN. The behaviour
# is that of the pseudocode: trial-division first 64 primes, invert the
# ladder down to a 0 null sink, fan each node into
# ⟨prime, parity_sign, debt_weight, null_dist⟩, then summarise open debt.

# First 64 primes via trial division filter
# Original: IsPrime = {0 < (0 = x | 2 + iota floor sqrt x) / 1}
# Residue argument order and `0 < mask / 1` were pseudocode; this is the
# same trial-division filter (divisors 2..⌊√n⌋; 2 is prime by empty trials).
IsPrime ← {(𝕩>1) ∧ ∧´ 0 ≠ 𝕩 |˜ 2 ↓ ↕ 1 + ⌊√𝕩}
primes64 ← 64 ↑ (IsPrime¨ 2 + ↕500) / 2 + ↕500

# Inverted prime ladder (64 primes down -> 0 at null sink)
inv_ladder ← (⌽ primes64) ∾ 0

# Geometric / structural BQN symbol operators:
#   OpFlip  : invert sign/parity weight on odd vs even index
#   OpFan   : fan a prime node into [prime, parity_sign, debt_weight, null_dist]
#   OpAudit : inverted proof debt (positive = unclosed debt; 0 = discharged; -1 = null sink)
# Original: OpFlip = {((1 - 2 * 2|x) * 1 + iota 3) reverse (1 + iota 3)}
# Dyadic ⌽ with a vector left argument is invalid in CBQN (length > rank);
# monadic reverse of the signed weights (1-2×2|x) × ⟨1,2,3⟩ is the reading
# that runs and matches "invert sign/parity weight".
OpFlip ← {⌽ (1 - 2 × 2|𝕩) × 1 + ↕3}
OpFan  ← {
  p ← 𝕩
  s ← ¯1 × 2|p
  w ← +´ OpFlip p
  d ← (0=p) ⊑ ⟨w - |p, ¯1⟩
  ⟨p, s, w, d⟩
}

# Fan out across all 64 inverted primes + null point (65 rows x 4 cols)
fan_matrix ← > OpFan¨ inv_ladder

# Extract columns
primes_col ← 0 ⊏ ⍉ fan_matrix
signs_col  ← 1 ⊏ ⍉ fan_matrix
weight_col ← 2 ⊏ ⍉ fan_matrix
debt_col   ← 3 ⊏ ⍉ fan_matrix

# Broken inversion check
open_debt_mask ← 0 < debt_col
total_inverted_debt ← +´ open_debt_mask / debt_col
null_point_reached ← 0 = ⊑ ⌽ primes_col

# Summary vector
debt_summary ← ⟨≠primes64, +´open_debt_mask, total_inverted_debt, null_point_reached⟩
•Show debt_summary
