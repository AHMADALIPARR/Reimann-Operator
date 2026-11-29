-- | The quantum double D(Z_n): objects (a, b) in Z_n x Z_n.
-- A genuine anomaly-free (c = 0) pointed modular tensor category
-- with trivial associator, bicharacter braiding, and
-- (ST)^3 = S^2 exactly. Ported from @tqc-mtc/src/lib.rs@ (Rust).
module MTC.DoubleZn
  ( DoubleZn (..)
  , dimD
  , tDiagD
  , sMatrixD
  , stMatrixD
  , chargeConjugationD
  , rD
  , addObjD
  ) where

import Data.Complex (cis)
import MTC.Matrix (C, Matrix)

-- | The quantum double D(Z_n).
newtype DoubleZn = DoubleZn
  { nD :: Int -- ^ The modulus.
  }
  deriving (Show, Eq)

-- | Number of simple objects, n^2.
dimD :: DoubleZn -> Int
dimD d = nD d * nD d

-- | Index of the object (a, b).
idxD :: DoubleZn -> Int -> Int -> Int
idxD d a b = a * nD d + b

-- | Coordinates of the object at index i.
coordsD :: DoubleZn -> Int -> (Int, Int)
coordsD d i = (i `div` nD d, i `mod` nD d)

-- | The root of unity omega^k = e^{2 pi i k / n}.
omegaD :: DoubleZn -> Int -> C
omegaD d k = cis (2 * pi * fromIntegral k / fromIntegral (nD d))

-- | The topological spins T_(a,b) = omega^{ab} (the diagonal of T).
tDiagD :: DoubleZn -> [C]
tDiagD d =
  [ omegaD d (a * b)
  | i <- [0 .. dimD d - 1]
  , let (a, b) = coordsD d i
  ]

-- | The modular S matrix S_{x,y} = (1/n) omega^{-(a b' + a' b)}.
sMatrixD :: DoubleZn -> Matrix
sMatrixD d =
  [ [ omegaD d (-(a * b2 + a2 * b)) / fromIntegral (nD d)
    | y <- [0 .. dimD d - 1]
    , let (a2, b2) = coordsD d y
    ]
  | x <- [0 .. dimD d - 1]
  , let (a, b) = coordsD d x
  ]

-- | ST = S . diag(T).
stMatrixD :: DoubleZn -> Matrix
stMatrixD d =
  let s = sMatrixD d
      t = tDiagD d
   in [ [ s !! i !! j * t !! j | j <- [0 .. dimD d - 1] ]
      | i <- [0 .. dimD d - 1]
      ]

-- | The charge-conjugation permutation matrix (a,b) -> (-a, -b).
chargeConjugationD :: DoubleZn -> Matrix
chargeConjugationD d =
  let n = nD d
      dim = dimD d
   in [ [ if j == idxD d ((n - a) `mod` n) ((n - b) `mod` n) then 1 else 0
        | j <- [0 .. dim - 1] ]
      | x <- [0 .. dim - 1]
      , let (a, b) = coordsD d x
      ]

-- | The bicharacter braiding R_{(a,b),(a',b')} = omega^{a' b}.
rD :: DoubleZn -> Int -> Int -> C
rD d x y =
  let (_, b) = coordsD d x
      (a2, _) = coordsD d y
   in omegaD d (a2 * b)

-- | Group-law fusion on objects.
addObjD :: DoubleZn -> Int -> Int -> Int
addObjD d x y =
  let (a, b) = coordsD d x
      (a2, b2) = coordsD d y
      n = nD d
   in idxD d ((a + a2) `mod` n) ((b + b2) `mod` n)
