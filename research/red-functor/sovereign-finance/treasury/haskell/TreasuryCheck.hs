{-# LANGUAGE DataKinds #-}
-- TreasuryCheck.hs — test driver for the Treasury Kernel v0.2.
-- SPDX-License-Identifier: AGPL-3.0-only
-- Copyright (C) 2026 AHMADALIPARR
--
-- Exercises TR-001..TR-005 operationally, plus the v0.2 fixes:
-- positive FX rates, nominal roles (compile-time), account uniqueness,
-- encapsulated state, authenticated principals, first-match refinement,
-- journal metadata. Run with: runghc TreasuryCheck.hs
module Main (main) where

import TreasuryKernel
import Data.Ratio ((%))
import Data.Maybe (fromJust, isJust, isNothing)

type USDMoney = Money 'USD

mk :: Rational -> USDMoney
mk x = case mkMoney x of Just m -> m; Nothing -> error "mkMoney"

-- Build the state through addAccount (uniqueness enforced, owner
-- Principal minted by the treasury).
st0 :: TreasuryState 'USD
st0 = fromJust $ do
  s1 <- addAccount "alice" "alice-pass" (mk 100) emptyState
  addAccount "bob" "bob-pass" (mk 50) s1

instr :: String -> String -> String -> Rational -> Principal -> Instruction 'USD
instr iid s d x auth = Instruction iid s d (mk x) auth 1700000000 "test"

aliceP :: Principal
aliceP = fromJust (authenticate st0 "alice" "alice-pass")

bobP :: Principal
bobP = fromJust (authenticate st0 "bob" "bob-pass")

check :: String -> Bool -> IO Bool
check name ok = do
  putStrLn $ (if ok then "PASS " else "FAIL ") ++ name
  return ok

main :: IO ()
main = do
  let i1 = instr "i1" "alice" "bob" 30 aliceP
  let m1 = applyInstruction st0 i1
  r1 <- check "TR-001 conservation (total 150 preserved)" $
    case m1 of Just st1 -> total st1 == 150; Nothing -> False
  r2 <- check "TR-001 balances (alice 70, bob 80)" $
    case m1 of
      Just st1 ->
        let bal aid = [moneyValue (balanceOf a) | a <- stateAccounts st1, accountIdOf a == aid]
        in bal "alice" == [70] && bal "bob" == [80]
      Nothing -> False
  r3 <- check "TR-002 unauthorized rejected (bob's Principal on alice's money)" $
    applyInstruction st0 (instr "i2" "alice" "bob" 10 bobP) == Nothing
  r4 <- check "TR-003 insufficient funds rejected (alice has 100, sends 200)" $
    applyInstruction st0 (instr "i3" "alice" "bob" 200 aliceP) == Nothing
  r5 <- check "TR-004 idempotency (same instruction twice = once)" $
    case m1 of
      Just st1 -> applyInstruction st1 i1 == Nothing
      Nothing -> False
  r6 <- check "TR-005 atomic journal (balanced, 2 entries)" $
    case m1 of
      Just st1 -> journalBalanced st1 && length (stateJournal st1) == 2
      Nothing -> False
  r7 <- check "TR-005 journal entries carry metadata (instr, account, asset, amount, ts, prov)" $
    case m1 of
      Just st1 ->
        let j = stateJournal st1
        in length j == 2
           && entryInstruction (head j) == "i1"
           && entryAccount (head j) == "alice"
           && entryAsset (head j) == "USD"
           && entryAmount (head j) == -30
           && entryTimestamp (head j) == 1700000000
           && entryProvenance (head j) == "test"
           && entryAmount (j !! 1) == 30
      Nothing -> False
  r8 <- check "mkMoney rejects negatives" $ mkMoney (-5 :: Rational) == (Nothing :: Maybe USDMoney)
  r9 <- check "convert rejects a non-positive FX rate" $
    isNothing (convert (-1) (mk 10) :: Maybe (Money 'EUR))
    && isNothing (convert 0 (mk 10) :: Maybe (Money 'EUR))
  r10 <- check "convert accepts a positive FX rate (USD 10 @ 0.9 = EUR 9)" $
    case convert (9 % 10) (mk 10) :: Maybe (Money 'EUR) of
      Just m -> moneyValue m == 9
      Nothing -> False
  r11 <- check "addAccount rejects a duplicate account id" $
    isNothing (addAccount "alice" "other-pass" (mk 1) st0)
  r12 <- check "authenticate rejects a wrong credential" $
    isNothing (authenticate st0 "alice" "wrong-pass")
  r13 <- check "authenticate mints a Principal for the right credential" $
    isJust (authenticate st0 "alice" "alice-pass")
  let allOk = and [r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13]
  putStrLn $ if allOk then "TREASURY: PASS" else "TREASURY: FAIL"
