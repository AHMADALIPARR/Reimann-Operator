-- | Dense complex matrices and the linear-algebra helpers the MTC
-- verifier needs. Ported from @tqc-mtc/src/lib.rs@ (Rust).
-- Matrices are row-major lists of lists.
module MTC.Matrix
  ( C
  , Matrix
  , tol
  , cClose
  , zeros
  , identity
  , matMul
  , matPow
  , closeMat
  , conjTranspose
  , isSymmetric
  , isUnitary
  ) where

import Data.Complex (Complex ((:+)), conjugate)

-- | A complex number (double precision).
type C = Complex Double

-- | A dense complex matrix (row-major).
type Matrix = [[C]]

-- | The default numerical tolerance for axiom checks.
tol :: Double
tol = 1e-9

-- | Approximate equality of two complex numbers within a tolerance.
cClose :: C -> C -> Double -> Bool
cClose (a :+ b) (c :+ d) t = abs (a - c) <= t && abs (b - d) <= t

-- | The n-by-n zero matrix.
zeros :: Int -> Matrix
zeros n = replicate n (replicate n 0)

-- | The n-by-n identity matrix.
identity :: Int -> Matrix
identity n =
  [ [ if i == j then 1 else 0 | j <- [0 .. n - 1] ] | i <- [0 .. n - 1] ]

-- | Matrix multiplication (skips zero entries in the left factor).
matMul :: Matrix -> Matrix -> Matrix
matMul a b =
  let n = length a
   in [ [ sum [ a !! i !! k * b !! k !! j | k <- [0 .. n - 1], a !! i !! k /= 0 ]
        | j <- [0 .. n - 1] ]
      | i <- [0 .. n - 1] ]

-- | Matrix power by repeated multiplication.
matPow :: Matrix -> Int -> Matrix
matPow a e = foldl matMul (identity (length a)) (replicate e a)

-- | Approximate equality of two matrices within a tolerance.
closeMat :: Matrix -> Matrix -> Double -> Bool
closeMat a b t =
  and [ cClose x y t | (ra, rb) <- zip a b, (x, y) <- zip ra rb ]

-- | The conjugate transpose.
conjTranspose :: Matrix -> Matrix
conjTranspose a =
  let n = length a
   in [ [ conjugate (a !! j !! i) | j <- [0 .. n - 1] ] | i <- [0 .. n - 1] ]

-- | Symmetry within a tolerance.
isSymmetric :: Matrix -> Double -> Bool
isSymmetric a t =
  let n = length a
   in and [ cClose (a !! i !! j) (a !! j !! i) t | i <- [0 .. n - 1], j <- [0 .. n - 1] ]

-- | Unitarity within a tolerance: A . A^dagger = I.
isUnitary :: Matrix -> Double -> Bool
isUnitary a t = closeMat (matMul a (conjTranspose a)) (identity (length a)) t
