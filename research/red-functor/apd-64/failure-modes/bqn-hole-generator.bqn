# BQN hole generator: 64 primes inverted down to null point 0
# Produces indexed holes H_0 .. H_63 + H_null where inverted debt is positive.

IsPrime ← {0 < ⊢ (0 = 𝕏 | 2 + ↗⌊√𝕏) / 1}
Primes64 ← 64 ↑ (IsPrime¨ 2 + ↗500) / 2 + ↗500
InvLadder ← (⌽ Primes64) ∼ ⟨0⟩

OpFlip ← {((1 - 2×2|𝕏) × 1 + ↗3) ⌽ (1 + ↗3)}
OpFan  ← {
  p ← 𝕏
  s ← ¯1⋆2|p
  w ← +´ OpFlip p
  d ← (0=p) ? ¯1 ; (w - |p)
  ⟨p, s, w, d⟩
}

FanRows ← OpFan¨ InvLadder
# FanRows is the list of ⟨prime, parity_sign, weight_delta, inverted_debt⟩
# Positive inverted_debt marks an open hole H_i.
