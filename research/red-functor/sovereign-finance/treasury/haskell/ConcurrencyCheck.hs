{-# LANGUAGE DataKinds #-}
-- ConcurrencyCheck.hs — test driver for the STM concurrent treasury (TR-006).
-- SPDX-License-Identifier: AGPL-3.0-only
-- Copyright (C) 2026 AHMADALIPARR
--
-- Spawns 8 threads that each perform 50 transfers between 4 accounts,
-- concurrently, through STM. Then checks the solvency invariants:
-- the total is conserved, no balance is negative, and the number of
-- posted instructions equals the number of successful transfers.
-- Run with: runghc ConcurrencyCheck.hs
module Main (main) where

import Concurrency
import TreasuryKernel
import Control.Concurrent (forkIO, newEmptyMVar, putMVar, takeMVar)
import Control.Concurrent.STM (atomically)
import Control.Monad (forM, forM_, replicateM)
import Data.Maybe (fromJust, isJust)

type USDMoney = Money 'USD

mk :: Rational -> USDMoney
mk x = case mkMoney x of Just m -> m; Nothing -> error "mkMoney"

-- 4 accounts, 100 each, total 400.
st0 :: TreasuryState 'USD
st0 = fromJust $ do
  s1 <- addAccount "alice" "alice-pass" (mk 100) emptyState
  s2 <- addAccount "bob" "bob-pass" (mk 100) s1
  s3 <- addAccount "carol" "carol-pass" (mk 100) s2
  addAccount "dave" "dave-pass" (mk 100) s3

names :: [String]
names = ["alice", "bob", "carol", "dave"]

passFor :: String -> String
passFor n = n ++ "-pass"

-- One thread's work: 50 transfers. Thread t sends from names[t mod 4]
-- to names[(t+1) mod 4], 1 unit each, with a fresh instruction id.
-- Returns the number of successful transfers.
worker :: ConcurrentTreasury 'USD -> Int -> IO Int
worker ct t = do
  let src = names !! (t `mod` 4)
      dst = names !! ((t + 1) `mod` 4)
  st <- readTreasury ct
  let mp = authenticate st src (passFor src)
  case mp of
    Nothing -> return 0
    Just p  -> do
      results <- forM [0..49] $ \k -> do
        let iid = "t" ++ show t ++ "-i" ++ show k
        m <- atomically $ transferSTM ct
               (Instruction iid src dst (mk 1) p 1700000000 "concurrency-test")
        return (isJust m)
      return (length (filter id results))

check :: String -> Bool -> IO Bool
check name ok = do
  putStrLn $ (if ok then "PASS " else "FAIL ") ++ name
  return ok

main :: IO ()
main = do
  ct <- newConcurrentTreasury st0
  -- 8 threads, each doing 50 transfers.
  done <- replicateM 8 newEmptyMVar
  forM_ (zip [0..7] done) $ \(t, mv) -> forkIO $ do
    n <- worker ct t
    putMVar mv n
  counts <- mapM takeMVar done
  let totalSuccess = sum counts
  final <- readTreasury ct
  r1 <- check "TR-006 total conserved under concurrency (400)" $
    total final == 400
  r2 <- check "TR-006 no balance is negative" $
    all (\a -> moneyValue (balanceOf a) >= 0) (stateAccounts final)
  r3 <- check "TR-006 posted count equals successful transfers" $
    length (statePosted final) == totalSuccess
  r4 <- check "TR-006 every account still exists (4 accounts)" $
    length (stateAccounts final) == 4
  r5 <- check "TR-006 journal is balanced" $
    journalBalanced final
  putStrLn $ "successful transfers: " ++ show totalSuccess ++ " / 400 attempted"
  let allOk = and [r1, r2, r3, r4, r5]
  putStrLn $ if allOk then "CONCURRENCY: PASS" else "CONCURRENCY: FAIL"
