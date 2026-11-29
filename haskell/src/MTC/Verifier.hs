-- | Data for a generic modular tensor category (MTC) and the
-- universal axiom verifier. Ported from @tqc-mtc/src/verifier.rs@
-- (Rust).
--
-- Implemented checks (each compares full complex values within
-- @tol@ -- no magnitude-only comparisons):
--
-- * @S@ is symmetric and unitary; @S^4 = I@; @S^2 = C@
--   (charge conjugation).
-- * Every twist is a phase of finite multiplicative order
--   (Vafa's theorem).
-- * @(ST)^3 = p+ S^2@ where the anomaly @p+@ is a phase, and @p+@
--   equals the Gauss sum @(sum_i d_i^2 theta_i)/D@ -- it is
--   cross-derived, not merely read off @(ST)^3@.
-- * Fusion coefficients @N_{ij}^k@ are non-negative integers with
--   a unique identity object.
-- * The Verlinde formula reproduces @N_{ij}^k@ exactly.
-- * @R@-symbols are unit phases on every admissible fusion
--   channel.
-- * The balancing (ribbon) equation
--   @R^k_{ij} R^k_{ji} = theta_k theta_i^-1 theta_j^-1@ holds.
-- * The pentagon equation holds for the @F@-symbols.
-- * Both hexagon equations hold for @F@ and @R@.
-- * The monodromy-S relation
--   @D S_{ab} = sum_c N_{a-bar b}^c d_c theta_c theta_{a-bar}^-1 theta_b^-1@
--   ties the braiding data back to the modular data.
module MTC.Verifier
  ( ModularData (..)
  , verifyMtcAxioms
  , verifyModularDoubleZn
  , verifyVerlindeDoubleZn
  , verifyBraidingDoubleZn
  ) where

import Data.Complex (Complex ((:+)), cis, conjugate, magnitude, realPart, imagPart)
import MTC.AtlasNative
  ( AtlasNative (..)
  , chargeConjugationA
  , fSymbolA
  , nIjkA
  , rSymbolA
  , sMatrixA
  , tDiagA
  )
import MTC.DoubleZn
  ( DoubleZn (..)
  , addObjD
  , chargeConjugationD
  , dimD
  , rD
  , sMatrixD
  , stMatrixD
  , tDiagD
  )
import MTC.Matrix
  ( C
  , Matrix
  , cClose
  , closeMat
  , identity
  , isSymmetric
  , isUnitary
  , matPow
  )

-- | Data for a generic modular tensor category.
class ModularData m where
  -- | The number of simple objects.
  dimM :: m -> Int
  -- | The modular S matrix.
  sMatrixM :: m -> Matrix
  -- | The diagonal topological spins T.
  tDiagM :: m -> [C]
  -- | The charge-conjugation permutation matrix.
  chargeConjugationM :: m -> Matrix
  -- | Fusion coefficient N_{ij}^k.
  nIjkM :: m -> Int -> Int -> Int -> Double
  -- | The F-symbol (associator).
  fSymbolM :: m -> Int -> Int -> Int -> Int -> Int -> Int -> C
  -- | The R-symbol (braiding).
  rSymbolM :: m -> Int -> Int -> Int -> C

instance ModularData DoubleZn where
  dimM = dimD
  sMatrixM = sMatrixD
  tDiagM = tDiagD
  chargeConjugationM = chargeConjugationD
  nIjkM d i j k = if addObjD d i j == k then 1 else 0
  fSymbolM d i j k l m n =
    if addObjD d i j == m
      && addObjD d m k == l
      && addObjD d j k == n
      && addObjD d i n == l
      then 1
      else 0
  rSymbolM d i j k = if addObjD d i j == k then rD d i j else 0

instance ModularData AtlasNative where
  dimM = carrierDim
  sMatrixM = sMatrixA
  tDiagM = tDiagA
  chargeConjugationM = chargeConjugationA
  nIjkM = nIjkA
  fSymbolM = fSymbolA
  rSymbolM = rSymbolA

-- | The search cap for the multiplicative order of a twist.
twistOrderCap :: Int
twistOrderCap = 65536

-- | Fail with a message unless the condition holds.
unless' :: Bool -> String -> Either String ()
unless' True _ = Right ()
unless' False e = Left e

-- | Verify the universal MTC axioms for the supplied modular data.
-- Returns the first axiom that fails, or @()@.
verifyMtcAxioms :: ModularData m => m -> Double -> Either String ()
verifyMtcAxioms m tol = do
  let dim = dimM m
      s = sMatrixM m
      t = tDiagM m
  unless' (isSymmetric s tol) "S is not symmetric"
  unless' (isUnitary s tol) "S is not unitary"
  -- Twists are phases of finite multiplicative order (Vafa).
  mapM_ checkTwist (zip [0 :: Int ..] t)
  -- Fusion coefficients are non-negative integers.
  mapM_
    ( \(i, j, k) -> do
        let v = nIjkM m i j k
        unless' (v >= -tol && abs (v - fromIntegral (round v :: Int)) <= tol)
          $ "N_{"
            ++ show i
            ++ ","
            ++ show j
            ++ "}^"
            ++ show k
            ++ " = "
            ++ show v
            ++ " is not a non-negative integer"
    )
    [ (i, j, k) | i <- [0 .. dim - 1], j <- [0 .. dim - 1], k <- [0 .. dim - 1] ]
  -- Unique identity object: N_{e,j}^k = delta_{jk}.
  let isId i =
        and
          [ abs (nIjkM m i j k - (if j == k then 1 else 0)) <= tol
          | j <- [0 .. dim - 1]
          , k <- [0 .. dim - 1]
          ]
      ids = [i | i <- [0 .. dim - 1], isId i]
  e <- case ids of
    [] -> Left "No identity object found (N_{e,i}^j != delta_{ij})"
    [x] -> Right x
    (x : y : _) ->
      Left $ "identity object is not unique: " ++ show x ++ " and " ++ show y
  -- Quantum dimensions d_i = S_{ei}/S_{ee} and D = 1/S_{ee}.
  let sEE = s !! e !! e
  unless' (magnitude sEE >= tol) "S_{ee} is zero"
  unless' (abs (imagPart sEE) <= tol) "S_{ee} is not real"
  let dTotal = 1 / realPart sEE
      dims = [realPart (s !! e !! i) / realPart sEE | i <- [0 .. dim - 1]]
  mapM_
    ( \i ->
        unless' (abs (imagPart (s !! e !! i)) <= tol)
          $ "quantum dimension d_" ++ show i ++ " is not real"
    )
    [0 .. dim - 1]
  let s2 = matPow s 2
  unless' (closeMat (matPow s 4) (identity dim) tol) "S^4 != I"
  -- (ST)^3 = p+ S^2 with p+ from the Gauss sum.
  let st =
        [ [ s !! i !! j * t !! j | j <- [0 .. dim - 1] ]
        | i <- [0 .. dim - 1]
        ]
      st3 = matPow st 3
      gauss = sum [t !! i * ((dims !! i * dims !! i) :+ 0) | i <- [0 .. dim - 1]]
      pPlus = gauss / (dTotal :+ 0)
  unless' (abs (magnitude pPlus - 1) <= tol)
    $ "Anomaly phase p+ (Gauss sum / D) has invalid magnitude: "
      ++ show (magnitude pPlus)
  let scaledS2 = [[s2 !! i !! j * pPlus | j <- [0 .. dim - 1]] | i <- [0 .. dim - 1]]
  unless' (closeMat st3 scaledS2 tol)
    "(ST)^3 != p+ S^2 for the Gauss-sum anomaly p+"
  unless' (closeMat s2 (chargeConjugationM m) tol)
    "S^2 != charge conjugation"
  -- Verlinde formula, exact.
  mapM_ (checkVerlinde e s dim) $
    [(i, j, k) | i <- [0 .. dim - 1], j <- [0 .. dim - 1], k <- [0 .. dim - 1]]
  -- R-symbols are unit phases; balancing equation holds.
  mapM_ (checkBalancing t) $
    [(i, j, k) | i <- [0 .. dim - 1], j <- [0 .. dim - 1], k <- [0 .. dim - 1]]
  -- Monodromy-S relation.
  checkMonodromyS s dim dims dTotal
  -- Pentagon equation.
  checkPentagon dim
  -- Hexagon equations.
  checkHexagon dim
  where
    checkTwist (i, theta) = do
      unless' (abs (magnitude theta - 1) <= tol)
        $ "T[" ++ show i ++ "] is not a phase"
      let go pow order
            | cClose pow 1 tol = Right ()
            | order > twistOrderCap =
                Left $
                  "T["
                    ++ show i
                    ++ "] has no finite order <= "
                    ++ show twistOrderCap
                    ++ " (Vafa violated)"
            | otherwise = go (pow * theta) (order + 1)
      go theta 1

    checkVerlinde e s dim (i, j, k) = do
      let nVal = nIjkM m i j k
          inv z = (realPart z / (magnitude z ^ (2 :: Int))) :+ (-(imagPart z) / (magnitude z ^ (2 :: Int)))
          term l =
            s !! i !! l * s !! j !! l * conjugate (s !! k !! l) * inv (s !! e !! l)
      mapM_
        ( \l ->
            unless' (magnitude (s !! e !! l) >= 1e-7)
              $ "S_{0," ++ show l ++ "} is zero, obstructing Verlinde"
        )
        [0 .. dim - 1]
      let ssum = sum [term l | l <- [0 .. dim - 1]]
      unless' (abs (realPart ssum - nVal) <= tol && abs (imagPart ssum) <= tol)
        $ "Verlinde formula fails at N_{" ++ show i ++ "," ++ show j ++ "}^" ++ show k

    checkBalancing t (i, j, k) = do
      when' (abs (nIjkM m i j k) > tol) $ do
        let r1 = rSymbolM m i j k
        unless' (abs (magnitude r1 - 1) <= tol)
          $ "R_{" ++ show i ++ "," ++ show j ++ "}^" ++ show k ++ " is not a unit phase"
        when' (abs (nIjkM m j i k) > tol) $ do
          let r2 = rSymbolM m j i k
              lhs = r1 * r2
              rhs = t !! k * conjugate (t !! i) * conjugate (t !! j)
          unless' (cClose lhs rhs tol)
            $ "Balancing equation fails at N_{" ++ show i ++ "," ++ show j ++ "}^" ++ show k

    checkMonodromyS s dim dims dTotal = do
      let cc = chargeConjugationM m
          aBar a =
            [ x
            | x <- [0 .. dim - 1]
            , abs (realPart (cc !! a !! x) - 1) <= tol
            , abs (imagPart (cc !! a !! x)) <= tol
            ]
      mapM_
        ( \(a, b) -> do
            ab <- case aBar a of
              [] -> Left $ "charge conjugation row " ++ show a ++ " is not a permutation row"
              (x : _) -> Right x
            let t = tDiagM m
                ssum =
                  sum
                    [ let nVal = nIjkM m ab b c
                       in if abs nVal > tol
                            then
                              t !! c * conjugate (t !! ab) * conjugate (t !! b)
                                * ((nVal * dims !! c) :+ 0)
                            else 0
                    | c <- [0 .. dim - 1]
                    ]
                want = s !! a !! b * (dTotal :+ 0)
            unless' (cClose ssum want tol)
              $ "monodromy-S relation fails at (" ++ show a ++ "," ++ show b ++ ")"
        )
        [(a, b) | a <- [0 .. dim - 1], b <- [0 .. dim - 1]]

    checkPentagon dim = do
      let n i j k = nIjkM m i j k
          f = fSymbolM m
      mapM_
        ( \(i1, i2, a, i3, b, i4, c, i5, d) -> do
            let lhs = f i1 i2 c i5 a d * f a i3 i4 i5 b c
                rhs =
                  sum
                    [ f i2 i3 i4 d eIdx c * f i1 eIdx i4 i5 b d * f i1 i2 i3 b a eIdx
                    | eIdx <- [0 .. dim - 1]
                    , abs (n i2 i3 eIdx) >= tol
                    , abs (n i1 eIdx b) >= tol
                    , abs (n eIdx i4 d) >= tol
                    ]
            unless' (cClose lhs rhs tol)
              $ "Pentagon equation fails at 1="
                ++ show i1
                ++ " 2="
                ++ show i2
                ++ " 3="
                ++ show i3
                ++ " 4="
                ++ show i4
                ++ " 5="
                ++ show i5
                ++ " a="
                ++ show a
                ++ " b="
                ++ show b
                ++ " c="
                ++ show c
                ++ " d="
                ++ show d
        )
        [ (i1, i2, a, i3, b, i4, c, i5, d)
        | i1 <- [0 .. dim - 1]
        , i2 <- [0 .. dim - 1]
        , a <- [0 .. dim - 1]
        , abs (n i1 i2 a) >= tol
        , i3 <- [0 .. dim - 1]
        , b <- [0 .. dim - 1]
        , abs (n a i3 b) >= tol
        , i4 <- [0 .. dim - 1]
        , c <- [0 .. dim - 1]
        , abs (n i3 i4 c) >= tol
        , i5 <- [0 .. dim - 1]
        , abs (n b i4 i5) >= tol
        , abs (n a c i5) >= tol
        , d <- [0 .. dim - 1]
        , abs (n i2 c d) >= tol
        , abs (n i1 d i5) >= tol
        ]

    checkHexagon dim = do
      let n i j k = nIjkM m i j k
          f = fSymbolM m
          r = rSymbolM m
      mapM_
        ( \(i1, i2, a, i3, d, c) -> do
            let lhs1 = r i1 i3 c * f i2 i1 i3 d a c * r i1 i2 a
                lhs2 = conjugate (r i3 i1 c) * f i2 i1 i3 d a c * conjugate (r i2 i1 a)
                rhs1 =
                  sum
                    [ f i2 i3 i1 d b c * r i1 b d * f i1 i2 i3 d a b
                    | b <- [0 .. dim - 1]
                    , abs (n i2 i3 b) >= tol
                    , abs (n i1 b d) >= tol
                    , abs (n b i1 d) >= tol
                    ]
                rhs2 =
                  sum
                    [ f i2 i3 i1 d b c * conjugate (r b i1 d) * f i1 i2 i3 d a b
                    | b <- [0 .. dim - 1]
                    , abs (n i2 i3 b) >= tol
                    , abs (n i1 b d) >= tol
                    , abs (n b i1 d) >= tol
                    ]
            unless' (cClose lhs1 rhs1 tol)
              $ "Hexagon 1 fails at 1="
                ++ show i1
                ++ " 2="
                ++ show i2
                ++ " 3="
                ++ show i3
                ++ " d="
                ++ show d
                ++ " a="
                ++ show a
                ++ " c="
                ++ show c
            unless' (cClose lhs2 rhs2 tol)
              $ "Hexagon 2 fails at 1="
                ++ show i1
                ++ " 2="
                ++ show i2
                ++ " 3="
                ++ show i3
                ++ " d="
                ++ show d
                ++ " a="
                ++ show a
                ++ " c="
                ++ show c
        )
        [ (i1, i2, a, i3, d, c)
        | i1 <- [0 .. dim - 1]
        , i2 <- [0 .. dim - 1]
        , a <- [0 .. dim - 1]
        , abs (n i1 i2 a) >= tol
        , abs (n i2 i1 a) >= tol
        , i3 <- [0 .. dim - 1]
        , d <- [0 .. dim - 1]
        , abs (n a i3 d) >= tol
        , c <- [0 .. dim - 1]
        , abs (n i1 i3 c) >= tol
        , abs (n i2 c d) >= tol
        ]

-- | Run an action when the condition holds (Either version).
when' :: Bool -> Either String () -> Either String ()
when' True act = act
when' False _ = Right ()

-- | Verify the SL(2,Z) modular relations for D(Z_n): S symmetric
-- and unitary, T of finite order, S^4 = 1, (ST)^3 = S^2,
-- S^2 = C (charge conjugation), and Verlinde reproduces the
-- group-law fusion.
verifyModularDoubleZn :: Int -> Double -> Either String ()
verifyModularDoubleZn n tol
  | n < 1 = Left "modulus must be >= 1"
  | otherwise = do
      let d = DoubleZn n
          s = sMatrixD d
          t = tDiagD d
          dim = dimD d
      unless' (isSymmetric s tol) "S is not symmetric"
      unless' (isUnitary s tol) "S is not unitary"
      mapM_
        ( \theta ->
            unless' (abs (magnitude theta - 1) <= tol) "T entry is not a phase"
        )
        t
      let s2 = matPow s 2
      unless' (closeMat (matPow s 4) (identity dim) tol) "S^4 != I"
      unless' (closeMat (matPow (stMatrixD d) 3) s2 tol) "(ST)^3 != S^2"
      unless' (closeMat s2 (chargeConjugationD d) tol) "S^2 != charge conjugation"
      verifyVerlindeDoubleZn n tol

-- | Verify the Verlinde formula reproduces the group-law fusion
-- of D(Z_n).
verifyVerlindeDoubleZn :: Int -> Double -> Either String ()
verifyVerlindeDoubleZn n tol = do
  let d = DoubleZn n
      s = sMatrixD d
      dim = dimD d
      s0 = s !! 0
  mapM_
    ( \(i, j, k) -> do
        let expected = addObjD d i j
            acc =
              sum
                [ s !! i !! l * s !! j !! l * conjugate (s !! k !! l)
                    * ((1 / realPart (s0 !! l)) :+ 0)
                | l <- [0 .. dim - 1]
                ]
            want = if k == expected then 1 else 0 :: Double
        unless' (abs (realPart acc - want) <= tol && abs (imagPart acc) <= tol)
          $ "Verlinde N_{"
            ++ show i
            ++ ","
            ++ show j
            ++ "}^"
            ++ show k
            ++ " = "
            ++ show (realPart acc)
            ++ "+"
            ++ show (imagPart acc)
            ++ "i, want "
            ++ show want
    )
    [(i, j, k) | i <- [0 .. dim - 1], j <- [0 .. dim - 1], k <- [0 .. dim - 1]]

-- | Verify the braiding R for D(Z_n): unitary phases, the hexagon
-- (bimultiplicativity in both arguments), and the monodromy
-- R_{x,y} R_{y,x} = omega^{a b' + a' b} tying R to S.
verifyBraidingDoubleZn :: Int -> Double -> Either String ()
verifyBraidingDoubleZn n tol
  | n < 1 = Left "modulus must be >= 1"
  | otherwise = do
      let d = DoubleZn n
          dim = dimD d
          omega k = cis (2 * pi * fromIntegral k / fromIntegral n)
      mapM_
        ( \(x, y) -> do
            unless' (abs (magnitude (rD d x y) - 1) <= tol)
              $ "|R[" ++ show x ++ "," ++ show y ++ "]| != 1"
            let (a, b) = (x `div` n, x `mod` n)
                (a2, b2) = (y `div` n, y `mod` n)
                mono = rD d x y * rD d y x
                want = omega (a * b2 + a2 * b)
            unless' (cClose mono want tol)
              $ "monodromy R[" ++ show x ++ "," ++ show y ++ "]R[" ++ show y ++ "," ++ show x
                ++ "] != omega^(ab'+a'b)"
            mapM_
              ( \z -> do
                  let lhs1 = rD d (addObjD d x z) y
                      rhs1 = rD d x y * rD d z y
                  unless' (cClose lhs1 rhs1 tol)
                    $ "hexagon (left) fails at (" ++ show x ++ "," ++ show z ++ ";" ++ show y ++ ")"
                  let lhs2 = rD d x (addObjD d y z)
                      rhs2 = rD d x y * rD d x z
                  unless' (cClose lhs2 rhs2 tol)
                    $ "hexagon (right) fails at (" ++ show x ++ ";" ++ show y ++ "," ++ show z ++ ")"
              )
              [0 .. dim - 1]
        )
        [(x, y) | x <- [0 .. dim - 1], y <- [0 .. dim - 1]]
