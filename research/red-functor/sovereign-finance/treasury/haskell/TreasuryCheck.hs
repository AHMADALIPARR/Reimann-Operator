{-# LANGUAGE DataKinds #-}
-- TreasuryCheck.hs — test driver for the Treasury Kernel v0.1.
-- SPDX-License-Identifier: AGPL-3.0-only
-- Copyright (C) 2026 AHMADALIPARR
--
-- Exercises TR-001..TR-005 operationally: conservation, unauthorized
-- rejection, insufficient-funds rejection, idempotency, atomic journal.
-- Run with: runghc TreasuryCheck.hs
module Main (main) where

import TreasuryKernel
import Data.Ratio ((%))

type USDMoney = Money 'USD

mk :: Rational -> USDMoney
mk x = case mkMoney x of Just m -> m; Nothing -> error "mkMoney"

alice :: Account 'USD
alice = Account "alice" "alice" (mk 100)

bob :: Account 'USD
bob = Account "bob" "bob" (mk 50)

st0 :: TreasuryState 'USD
st0 = TreasuryState [alice, bob] [] []

instr :: String -> String -> String -> Rational -> String -> Instruction 'USD
instr iid s d x auth = Instruction iid s d (mk x) auth

check :: String -> Bool -> IO Bool
check name ok = do
  putStrLn $ (if ok then "PASS " else "FAIL ") ++ name
  return ok

main :: IO ()
main = do
  let i1 = instr "i1" "alice" "bob" 30 "alice"
  let m1 = applyInstruction st0 i1
  r1 <- check "TR-001 conservation (total 150 preserved)" $
    case m1 of Just st1 -> total st1 == 150; Nothing -> False
  r2 <- check "TR-001 balances (alice 70, bob 80)" $
    case m1 of
      Just st1 -> [moneyValue (balance a) | a <- accounts st1] == [70, 80]
      Nothing -> False
  r3 <- check "TR-002 unauthorized rejected (bob authorizes alice's money)" $
    applyInstruction st0 (instr "i2" "alice" "bob" 10 "bob") == Nothing
  r4 <- check "TR-003 insufficient funds rejected (alice has 100, sends 200)" $
    applyInstruction st0 (instr "i3" "alice" "bob" 200 "alice") == Nothing
  r5 <- check "TR-004 idempotency (same instruction twice = once)" $
    case m1 of
      Just st1 -> applyInstruction st1 i1 == Nothing
      Nothing -> False
  r6 <- check "TR-005 atomic journal (balanced, 2 entries)" $
    case m1 of
      Just st1 -> journalBalanced st1 && length (journal st1) == 2
      Nothing -> False
  r7 <- check "TR-005 journal entries are (alice,-30),(bob,+30)" $
    case m1 of
      Just st1 -> journal st1 == [("alice", -30), ("bob", 30)]
      Nothing -> False
  r8 <- check "mkMoney rejects negatives" $ mkMoney (-5 :: Rational) == (Nothing :: Maybe USDMoney)
  r9 <- check "currency-indexed: convert is explicit (USD 10 @ 0.9 = EUR 9)" $
    moneyValue (convert (9 % 10) (mk 10) :: Money 'EUR) == 9
  let allOk = and [r1, r2, r3, r4, r5, r6, r7, r8, r9]
  putStrLn $ if allOk then "TREASURY: PASS" else "TREASURY: FAIL"
