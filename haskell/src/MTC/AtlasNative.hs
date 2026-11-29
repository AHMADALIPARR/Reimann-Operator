-- | The Atlas-native modular tensor category construction.
--
-- The pointed modular category C(A, q) of the abelian group
-- A = Z_modality x Z_2^3 with the quadratic form
-- q(m, c) = zeta_modality^{m^2} . i^{|c|}.
-- For the Atlas instance: A = Z_3 x Z_2^3, 24 simple objects
-- (three semion factors times a Z_3 anyon).
--
-- * Class-space quotient: the Atlas class count (96) is a Z_scope
--   extension of the carrier dimension (24); construction checks
--   @classCount / scope == carrierDim@ and rejects any parameter
--   tuple where the quotient does not close.
-- * Fusion ring: group-law fusion on A.
-- * Braiding and associator: the R- and F-symbols are the
--   Eilenberg-MacLane abelian 3-cocycle of the quadratic form.
--   Per semion factor omega(a,b,c) = (-1)^{abc}, R(a,b) = i^{ab};
--   the Z_modality factor is bilinear.
--
-- The category has nonzero central charge (for the Atlas instance
-- c = 5 mod 8), so (ST)^3 = p+ S^2 with a non-trivial anomaly
-- p+ = e^{2 pi i c / 8}; the verifier derives p+ from the Gauss
-- sum rather than assuming (ST)^3 = S^2.
--
-- Ported from @tqc-mtc/src/native.rs@ (Rust). This is a
-- build-level construction validated against the universal MTC
-- axioms; it is not claimed as an F1-sourced fact.
module MTC.AtlasNative
  ( AtlasNative (..)
  , ConstructionObstruction (..)
  , constructAtlasNative
  , sMatrixA
  , tDiagA
  , chargeConjugationA
  , nIjkA
  , fSymbolA
  , rSymbolA
  ) where

import Data.Bits (popCount, xor, (.&.))
import Data.Complex (Complex ((:+)), cis)
import MTC.Matrix (C, Matrix)

-- | The Atlas-native pointed category C(Z_modality x Z_2^3, q).
data AtlasNative = AtlasNative
  { carrierDim :: Int -- ^ The condensed carrier dimension (24).
  , modality :: Int -- ^ The use-case modality parameter.
  , context :: Int -- ^ The use-case context parameter.
  }
  deriving (Show, Eq)

-- | Failure to construct an Atlas-native MTC.
data ConstructionObstruction
  = DimensionMismatch Int Int
    -- ^ Dimension mismatch between generated class space and
    -- parameter bounds (class count, carrier dimension).
  | ContextNotTwoGroup Int
    -- ^ The context is not a power of two, so the Z_2^k
    -- composition quotient does not exist.
  deriving (Show, Eq)

-- | The level k of the quadratic form: k = 2 for odd modality,
-- k = 1 for even modality.
kMod :: AtlasNative -> Double
kMod a = if modality a `mod` 2 == 0 then 1 else 2

-- | The modality coordinate of the object at index x.
mOf :: AtlasNative -> Int -> Int
mOf a x = x `div` context a

-- | The context coordinate of the object at index x.
cOf :: AtlasNative -> Int -> Int
cOf a x = x `mod` context a

-- | The modular S matrix.
sMatrixA :: AtlasNative -> Matrix
sMatrixA a =
  let n = carrierDim a
      root = sqrt (fromIntegral n :: Double)
   in [ [ sEntry x y / (root :+ 0) | y <- [0 .. n - 1] ] | x <- [0 .. n - 1] ]
  where
    sEntry x y =
      let m1 = mOf a x
          c1 = cOf a x
          m2 = mOf a y
          c2 = cOf a y
          -- Modality Z_modality: S carries the INVERSE monodromy
          -- bicharacter at the same level k as the twist.
          theta =
            (-2) * pi * kMod a * fromIntegral (m1 * m2)
              / fromIntegral (modality a)
          phase3 = cis theta
          -- Context Z_2^k: the semion bicharacter is real, hence
          -- self-inverse.
          dot = popCount (c1 .&. c2)
          phase2 = if dot `mod` 2 == 1 then (-1) :+ 0 else 1 :+ 0
       in phase3 * phase2

-- | The diagonal topological spins T.
tDiagA :: AtlasNative -> [C]
tDiagA a =
  [ tEntry x | x <- [0 .. carrierDim a - 1] ]
  where
    tEntry x =
      let m = mOf a x
          c = cOf a x
          -- Modality Z_modality pseudo-metric.
          theta =
            pi * kMod a * fromIntegral (m * m)
              / fromIntegral (modality a)
          phase3 = cis theta
          -- Context Z_2^3 pseudo-metric: q(c) = i^{c_0 + c_1 + c_2}.
          phase2 = case popCount c `mod` 4 of
            0 -> 1 :+ 0
            1 -> 0 :+ 1
            2 -> (-1) :+ 0
            _ -> 0 :+ (-1)
       in phase3 * phase2

-- | The charge-conjugation permutation matrix.
chargeConjugationA :: AtlasNative -> Matrix
chargeConjugationA a =
  let n = carrierDim a
   in [ [ if j == inv x then 1 else 0 | j <- [0 .. n - 1] ]
      | x <- [0 .. n - 1]
      ]
  where
    inv x =
      let m = mOf a x
          c = cOf a x
          mInv = (modality a - m `mod` modality a) `mod` modality a
       in mInv * context a + c

-- | Fusion coefficient N_{ij}^k (group-law fusion on A).
nIjkA :: AtlasNative -> Int -> Int -> Int -> Double
nIjkA a i j k =
  let m1 = mOf a i
      c1 = cOf a i
      m2 = mOf a j
      c2 = cOf a j
      m3 = mOf a k
      c3 = cOf a k
      mAdd = (m1 + m2) `mod` modality a
      cAdd = c1 `xor` c2
   in if mAdd == m3 && cAdd == c3 then 1 else 0

-- | The F-symbol (associator): the Eilenberg-MacLane abelian
-- 3-cocycle of the quadratic form.
fSymbolA :: AtlasNative -> Int -> Int -> Int -> Int -> Int -> Int -> C
fSymbolA a i j k l m n =
  let m1 = mOf a i
      c1 = cOf a i
      m2 = mOf a j
      c2 = cOf a j
      m3 = mOf a k
      c3 = cOf a k
      mM = mOf a m
      cM = cOf a m
      mN = mOf a n
      cN = cOf a n
      mL = mOf a l
      cL = cOf a l
      md = modality a
      -- Channel conditions: (i*j) = m, (m*k) = l, (j*k) = n, (i*n) = l.
      ok =
        (m1 + m2) `mod` md == mM
          && c1 `xor` c2 == cM
          && (mM + m3) `mod` md == mL
          && cM `xor` c3 == cL
          && (m2 + m3) `mod` md == mN
          && c2 `xor` c3 == cN
          && (m1 + mN) `mod` md == mL
          && c1 `xor` cN == cL
   in if not ok
        then 0
        else
          -- Z_2^k 3-cocycle associator (per semion factor):
          -- F(c1, c2, c3) = (-1)^{sum (c1_i * c2_i * c3_i)}.
          let dot3 = popCount (c1 .&. c2 .&. c3)
              phase0 = if dot3 `mod` 2 == 1 then -1 else 1 :: Double
              -- Z_modality Eilenberg-MacLane cocycle: trivial for
              -- odd n, and omega(m1,m2,m3) = (-1)^{m1 * floor((m2+m3)/n)}
              -- for even n.
              phase =
                if md `mod` 2 == 0 && (m1 * ((m2 + m3) `div` md)) `mod` 2 == 1
                  then -phase0
                  else phase0
           in phase :+ 0

-- | The R-symbol (braiding).
rSymbolA :: AtlasNative -> Int -> Int -> Int -> C
rSymbolA a x y k =
  let m1 = mOf a x
      c1 = cOf a x
      m2 = mOf a y
      c2 = cOf a y
      m3 = mOf a k
      c3 = cOf a k
      md = modality a
   in if (m1 + m2) `mod` md == m3 && c1 `xor` c2 == c3
        then
          -- Z_modality R-matrix phase e^{pi i k m1 m2 / n}.
          let theta =
                pi * kMod a * fromIntegral (m1 * m2)
                  / fromIntegral md
              phase3 = cis theta
              -- Z_2^3 R-matrix phase: i^{c1 . c2}.
              dot = popCount (c1 .&. c2)
              phase2 = case dot `mod` 4 of
                0 -> 1 :+ 0
                1 -> 0 :+ 1
                2 -> (-1) :+ 0
                _ -> 0 :+ (-1)
           in phase3 * phase2
        else 0

-- | Attempt to construct an Atlas-native MTC from parameters.
-- The class count must quotient to the carrier dimension
-- (classCount / scope == carrierDim) and the context must be a
-- power of two.
constructAtlasNative
  :: Int -- ^ scope (q)
  -> Int -- ^ modality (T)
  -> Int -- ^ context (O)
  -> Int -- ^ class count (96 for the Atlas instance)
  -> Int -- ^ carrier dimension (24 for the Atlas instance)
  -> Either ConstructionObstruction AtlasNative
constructAtlasNative scope md ctx classCount carrier
  | classCount `div` scope /= carrier =
      Left (DimensionMismatch classCount carrier)
  | not (isPowerOfTwo ctx) =
      Left (ContextNotTwoGroup ctx)
  | otherwise =
      Right (AtlasNative carrier md ctx)
  where
    isPowerOfTwo x = x > 0 && (x .&. (x - 1)) == 0
