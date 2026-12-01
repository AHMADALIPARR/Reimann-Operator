{-# LANGUAGE DataKinds #-}
-- ForgeCheck.hs — test driver for the FORGE asset model (v0.2).
-- SPDX-License-Identifier: AGPL-3.0-only
-- Copyright (C) 2026 AHMADALIPARR
--
-- Exercises FRG-001 (supply S_t = S_0 + M_t - B_t) and FRG-002
-- (reservation 0 <= R_a <= B_a, A_a = B_a - R_a) operationally, plus
-- the asset precision rules. Run with: runghc ForgeCheck.hs
module Main (main) where

import ForgeAsset
import Data.Ratio ((%))
import Data.Maybe (fromJust, isJust, isNothing)

check :: String -> Bool -> IO Bool
check name ok = do
  putStrLn $ (if ok then "PASS " else "FAIL ") ++ name
  return ok

main :: IO ()
main = do
  let s0 = ForgeSupply 1000 0 0
  r1 <- check "FRG-001 supply identity (S_t = S_0 + M_t - B_t)" $
    supply s0 == 1000
  r2 <- check "FRG-001 mint increases supply by exactly the amount" $
    case mint 500 s0 of
      Just s1 -> supply s1 == 1500
      Nothing -> False
  r3 <- check "FRG-001 burn decreases supply by exactly the amount" $
    case mint 500 s0 >>= burn 200 of
      Just s2 -> supply s2 == 1300
      Nothing -> False
  r4 <- check "FRG-001 burn more than the supply is rejected" $
    isNothing (burn 2000 s0)
  r5 <- check "FRG-001 mint rejects a negative amount" $
    isNothing (mint (-1) s0)
  let res0 = Reservation 100 0
  r6 <- check "FRG-002 available = balance - reserved (100 - 0 = 100)" $
    available res0 == 100
  r7 <- check "FRG-002 reserve moves available by exactly the amount" $
    case reserve 30 res0 of
      Just r1 -> available r1 == 70 && resReserved r1 == 30
      Nothing -> False
  r8 <- check "FRG-002 reserve more than available is rejected" $
    isNothing (reserve 101 res0)
  r9 <- check "FRG-002 release restores available" $
    case reserve 30 res0 >>= release 30 of
      Just r2 -> available r2 == 100 && resReserved r2 == 0
      Nothing -> False
  r10 <- check "FRG-002 release more than reserved is rejected" $
    isNothing (release 1 res0)
  r11 <- check "FRG precision is 10^18 base units" $
    assetPrecision (DigitalAsset FRG) == 10 ^ (18 :: Integer)
  r12 <- check "USD precision is 100 minor units, JPY is 1" $
    assetPrecision (FiatAsset USD) == 100
    && assetPrecision (FiatAsset JPY) == 1
  r13 <- check "toMajor converts FRG base units (10^18 -> 1 FRG)" $
    case mkQuantity (10 ^ (18 :: Integer)) :: Maybe (Quantity ('DigitalAsset 'FRG)) of
      Just q -> toMajor (DigitalAsset FRG) q == 1
      Nothing -> False
  r14 <- check "fromMajor rejects a value not representable in precision" $
    isNothing (fromMajor (FiatAsset USD) (1 % 3) :: Maybe (Quantity ('FiatAsset 'USD)))
  r15 <- check "fromMajor accepts an exact value (USD 1.50 -> 150 minor)" $
    case fromMajor (FiatAsset USD) (3 % 2) :: Maybe (Quantity ('FiatAsset 'USD)) of
      Just q -> quantityValue q == 150
      Nothing -> False
  r16 <- check "mkQuantity rejects negatives" $
    isNothing (mkQuantity (-1) :: Maybe (Quantity ('DigitalAsset 'FRG)))
  let allOk = and [r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16]
  putStrLn $ if allOk then "FORGE: PASS" else "FORGE: FAIL"
