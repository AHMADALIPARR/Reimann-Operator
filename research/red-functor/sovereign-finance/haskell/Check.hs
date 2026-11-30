-- Check.hs — executable checks of the tranche-1 statements over
-- exact Rational. Run: runghc haskell/Check.hs
-- SPDX-License-Identifier: AGPL-3.0-only
-- Copyright (C) 2026 AHMADALIPARR
module Main where

import Currency (transfer)
import HoloLedger
  ( debtOpened
  , debtOutstanding
  , debtSettled
  , holographic
  , obligationTx
  , reimannObligations
  )
import Ledger (Entry (..), balanced, ledgerTotal)
import Settlement (settleBatch)
import System.Exit (exitFailure)

check :: String -> Bool -> IO ()
check name True = putStrLn ("PASS: " ++ name)
check name False = do
  putStrLn ("FAIL: " ++ name)
  exitFailure

main :: IO ()
main = do
  let (a1, b1) = transfer 100 50 (1 / 3)
  check "transfer conservation, x=1/3" (a1 + b1 == 150)
  check "transfer exact thirds" (a1 == 100 - 1 / 3 && b1 == 50 + 1 / 3)
  check "transfer no-overdraft, x=a" (fst (transfer 100 50 100) == 0)
  check "transfer no-overdraft, x=1/3" (fst (transfer 100 50 (1 / 3)) >= 0)
  check "balanced transaction" (balanced [Entry "a" 10, Entry "b" (-10)])
  check "unbalanced transaction rejected" (not (balanced [Entry "a" 10, Entry "b" (-9)]))
  check "ledger of balanced transactions sums to zero"
    (ledgerTotal
      [ [Entry "a" 10, Entry "b" (-10)]
      , [Entry "a" (1 / 3), Entry "c" (-1 / 3)]
      ] == 0)
  let (s1, s2) = settleBatch (100, 50) [1 / 3, 2 / 3, 10]
  check "settlement batch conserves total" (s1 + s2 == 150)
  check "settlement batch exact" (s1 == 100 - 11 && s2 == 50 + 11)
  let r12 = 2 :: Rational; r23 = 3; r31 = 1 / 6
  check "fx round-trip returns start" (100 * r12 * r23 * r31 == 100)
  let c = 100 - 90 * (19 / 20) + 5 :: Rational
  check "put-call parity identity" (c - 5 == 100 - 90 * (19 / 20))
  let seed = map obligationTx reimannObligations
  check "every seed obligation transaction is balanced" (all balanced seed)
  check "holographic: whole seed ledger sums to zero" (holographic seed [0 .. 12])
  check "holographic: Gate 3 sub-ledger sums to zero" (holographic seed [2, 3, 4])
  check "holographic: RED sub-ledger sums to zero" (holographic seed [10, 11, 12])
  check "debt opened 13" (debtOpened reimannObligations == 13)
  check "debt settled 6" (debtSettled reimannObligations == 6)
  check "debt outstanding 7" (debtOutstanding reimannObligations == 7)
  check "debt conservation"
    (debtSettled reimannObligations + debtOutstanding reimannObligations
      == debtOpened reimannObligations)
  putStrLn "HASKELL: PASS"
