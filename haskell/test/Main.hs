-- | Test suite for the ADR-007 glass-box MTC. Mirrors the Rust
-- tests in @tqc-mtc/src/lib.rs@ and @tqc-mtc/src/verifier.rs@.
-- Each check prints PASS/FAIL; the program exits nonzero if any
-- check fails. No test framework dependency (base only).
module Main (main) where

import Data.Complex (Complex ((:+)))
import Data.IORef (IORef, modifyIORef', newIORef, readIORef)
import Data.List (nub)
import MTC.AtlasNative (AtlasNative (..), constructAtlasNative)
import MTC.DoubleZn (DoubleZn (..), addObjD, dimD, rD)
import MTC.Matrix (C, tol)
import MTC.Verifier
  ( ModularData (..)
  , verifyBraidingDoubleZn
  , verifyModularDoubleZn
  , verifyMtcAxioms
  , verifyVerlindeDoubleZn
  )
import System.Exit (exitFailure, exitSuccess)

-- | A mutant of D(Z_2) whose R-symbol carries a wrong sign on one
-- non-identity channel. The magnitude of every symbol is unchanged,
-- so a magnitude-only checker would accept it; the phase-exact
-- checker must reject it.
newtype WrongSign = WrongSign DoubleZn

instance ModularData WrongSign where
  dimM (WrongSign d) = dimM d
  sMatrixM (WrongSign d) = sMatrixM d
  tDiagM (WrongSign d) = tDiagM d
  chargeConjugationM (WrongSign d) = chargeConjugationM d
  nIjkM (WrongSign d) = nIjkM d
  fSymbolM (WrongSign d) = fSymbolM d
  rSymbolM (WrongSign d) i j k =
    let r = rSymbolM d i j k
     in if i == 1 && j == 1 then r * ((-1) :+ 0) else r

-- | The number of distinct braiding phases R_{x,y} = omega^{a'b}
-- for D(Z_n). A measurement only; universality is neither asserted
-- nor denied.
generatedPhaseOrder :: Int -> Int
generatedPhaseOrder n
  | n < 1 = 0
  | otherwise =
      let d = DoubleZn n
          dim = dimD d
          residues =
            nub
              [ (a2 * b) `mod` n
              | x <- [0 .. dim - 1]
              , let (_, b) = (x `div` n, x `mod` n)
              , y <- [0 .. dim - 1]
              , let (a2, _) = (y `div` n, y `mod` n)
              ]
       in length residues

-- | Run one named check, recording the result.
check :: IORef Int -> IORef Int -> String -> Either String () -> IO ()
check passed failed name result = do
  case result of
    Right () -> do
      modifyIORef' passed (+ 1)
      putStrLn $ "[PASS] " ++ name
    Left err -> do
      modifyIORef' failed (+ 1)
      putStrLn $ "[FAIL] " ++ name ++ ": " ++ err

-- | Expect a check to FAIL (the verifier must reject it).
checkReject :: IORef Int -> IORef Int -> String -> Either String () -> IO ()
checkReject passed failed name result = do
  case result of
    Left _ -> do
      modifyIORef' passed (+ 1)
      putStrLn $ "[PASS] " ++ name ++ " (correctly rejected)"
    Right () -> do
      modifyIORef' failed (+ 1)
      putStrLn $ "[FAIL] " ++ name ++ ": expected rejection, got accept"

main :: IO ()
main = do
  passed <- newIORef (0 :: Int)
  failed <- newIORef (0 :: Int)
  let chk = check passed failed
      rej = checkReject passed failed
  putStrLn "ADR-007 glass-box MTC tests (tolerance 1e-9)"
  -- DoubleZn: modular relations for small doubles.
  mapM_
    ( \n ->
        chk ("D(Z_" ++ show n ++ ") modular relations") $
          verifyModularDoubleZn n tol
    )
    [2, 3, 4, 5, 8]
  -- DoubleZn: Verlinde for small doubles.
  mapM_
    ( \n ->
        chk ("D(Z_" ++ show n ++ ") Verlinde") $
          verifyVerlindeDoubleZn n tol
    )
    [2, 3, 4, 5, 8]
  -- DoubleZn: braiding axioms for small doubles.
  mapM_
    ( \n ->
        chk ("D(Z_" ++ show n ++ ") braiding") $
          verifyBraidingDoubleZn n tol
    )
    [2, 3, 4, 8]
  -- DoubleZn: full axiom verification.
  mapM_
    ( \n ->
        chk ("D(Z_" ++ show n ++ ") full MTC axioms") $
          verifyMtcAxioms (DoubleZn n) tol
    )
    [2, 3]
  -- AtlasNative: full phase-exact axioms for each instance.
  -- (4,3,8) is the canonical Atlas instance (96 classes, carrier 24).
  -- (2,4,4) exercises an even modality >= 4, where the S-matrix
  -- bicharacter level differs from the naive exponent.
  -- classCount = scope * modality * context; carrierDim = modality * context.
  mapM_
    ( \(scope, md, ctx) -> do
        let label =
              "AtlasNative (" ++ show scope ++ "," ++ show md ++ "," ++ show ctx ++ ") axioms"
            classCount = scope * md * ctx
            carrier = md * ctx
        case constructAtlasNative scope md ctx classCount carrier of
          Left err -> chk label (Left (show err))
          Right native -> chk label (verifyMtcAxioms native tol)
    )
    [(4, 3, 8), (2, 2, 4), (2, 4, 4), (3, 5, 2)]
  -- The carrier-dimension quotient: 96 classes / scope 4 = 24.
  chk "AtlasNative carrier quotient 96/4 = 24" $
    case constructAtlasNative 4 3 8 96 24 of
      Right native ->
        if carrierDim native == 24 then Right () else Left "carrierDim /= 24"
      Left err -> Left (show err)
  -- A dimension mismatch must be rejected at construction.
  rej "AtlasNative rejects bad quotient (96/3 /= 24)" $
    case constructAtlasNative 3 3 8 96 24 of
      Left _ -> Left "rejected"
      Right _ -> Right ()
  -- A non-power-of-two context must be rejected at construction.
  rej "AtlasNative rejects non-2-group context (6)" $
    case constructAtlasNative 4 3 6 96 24 of
      Left _ -> Left "rejected"
      Right _ -> Right ()
  -- Phase-blind data is rejected: the WrongSign mutant must fail.
  rej "WrongSign mutant of D(Z_2) is rejected" $
    verifyMtcAxioms (WrongSign (DoubleZn 2)) tol
  -- Generated phase order is finite (a measurement, not a claim).
  chk "generated phase order D(Z_8) >= 1" $
    if generatedPhaseOrder 8 >= 1 then Right () else Left "order < 1"
  chk "generated phase order D(Z_4) >= 1" $
    if generatedPhaseOrder 4 >= 1 then Right () else Left "order < 1"
  p <- readIORef passed
  f <- readIORef failed
  putStrLn $ "mtc-tests: " ++ show p ++ " passed, " ++ show f ++ " failed"
  if f == 0 then exitSuccess else exitFailure
