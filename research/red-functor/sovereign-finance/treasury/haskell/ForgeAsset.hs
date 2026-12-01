{-# LANGUAGE DataKinds #-}
{-# LANGUAGE KindSignatures #-}
{-# LANGUAGE RoleAnnotations #-}
-- ForgeAsset.hs — Universal asset type + FORGE supply and reservation.
-- SPDX-License-Identifier: AGPL-3.0-only
-- Copyright (C) 2026 AHMADALIPARR
--
-- v0.2 FORGE asset integration. Fiat money and digital assets are
-- distinguished at the type level (they are NOT one enumeration):
--   data Fiat = USD | EUR | GBP | JPY | CHF
--   data Token = FRG
--   data Asset = FiatAsset Fiat | DigitalAsset Token
-- Quantity is indexed by Asset with a nominal role, so a Quantity
-- 'FRG cannot be coerced to a Quantity '(FiatAsset 'USD). The
-- constructor is private; mkQuantity rejects negatives.
-- Precision: FRG uses exact integer base units at 18 decimal places
-- (1 FRG = 10^18 base units). Fiat settlement uses the currency's
-- minor units (USD/EUR/GBP/CHF = 100 per major, JPY = 1 per major).
-- Internal valuation mathematics continues in exact rationals.
--
-- Supply invariant (FRG-001): S_t = S_0 + M_t - B_t.
-- Reservation invariant (FRG-002): 0 <= R_a <= B_a, A_a = B_a - R_a.
-- Both are proved in treasury/coq/ForgeSupply.v and
-- treasury/lean/ForgeSupply.lean; this module is the operational
-- implementation they verify.
module ForgeAsset
  ( Fiat (..)
  , Token (..)
  , Asset (..)
  , Quantity
  , mkQuantity
  , quantityValue
  , assetPrecision
  , toMajor
  , fromMajor
  , ForgeSupply (..)
  , supply
  , mint
  , burn
  , Reservation (..)
  , available
  , reserve
  , release
  ) where

import Data.Ratio (denominator, numerator)

data Fiat = USD | EUR | GBP | JPY | CHF
  deriving (Eq, Show, Ord, Enum, Bounded)

data Token = FRG
  deriving (Eq, Show, Ord, Enum, Bounded)

data Asset = FiatAsset Fiat | DigitalAsset Token
  deriving (Eq, Show, Ord)

-- | Quantity indexed by Asset. Nominal role: Quantity 'FRG and
-- Quantity '(FiatAsset 'USD) are not coercible.
type role Quantity nominal
newtype Quantity (a :: Asset) = Quantity Integer
  deriving (Eq, Show, Ord)

-- | Build a Quantity. Rejects negative amounts.
mkQuantity :: Integer -> Maybe (Quantity a)
mkQuantity x
  | x >= 0    = Just (Quantity x)
  | otherwise = Nothing

quantityValue :: Quantity a -> Integer
quantityValue (Quantity x) = x

-- | Base/minor units per major unit. FRG: 10^18. USD/EUR/GBP/CHF: 100.
-- JPY: 1 (no minor unit).
assetPrecision :: Asset -> Integer
assetPrecision (DigitalAsset FRG) = 10 ^ (18 :: Integer)
assetPrecision (FiatAsset JPY)    = 1
assetPrecision (FiatAsset _)      = 100

-- | Convert base/minor units to major units (exact rational).
toMajor :: Asset -> Quantity a -> Rational
toMajor asset (Quantity x) = fromIntegral x / fromIntegral (assetPrecision asset)

-- | Convert major units to base/minor units. Rejects a value that is
-- not exactly representable in the asset's precision.
fromMajor :: Asset -> Rational -> Maybe (Quantity a)
fromMajor asset r =
  let p = assetPrecision asset
      n = r * fromIntegral p
  in if denominator n == 1 && n >= 0
     then Just (Quantity (numerator n))
     else Nothing

-- | FORGE supply. S_t = S_0 + M_t - B_t.
data ForgeSupply = ForgeSupply
  { initial :: Integer
  , minted  :: Integer
  , burned  :: Integer
  } deriving (Eq, Show)

supply :: ForgeSupply -> Integer
supply s = initial s + minted s - burned s

-- | Mint new base units. Rejects a negative amount.
mint :: Integer -> ForgeSupply -> Maybe ForgeSupply
mint x s
  | x >= 0    = Just s { minted = minted s + x }
  | otherwise = Nothing

-- | Burn base units. Rejects a negative amount and burning more than
-- the current supply.
burn :: Integer -> ForgeSupply -> Maybe ForgeSupply
burn x s
  | x < 0          = Nothing
  | x > supply s   = Nothing
  | otherwise      = Just s { burned = burned s + x }

-- | A reservation on an account balance (base/minor units).
-- Invariant: 0 <= reserved <= balance; available = balance - reserved.
data Reservation = Reservation
  { resBalance  :: Integer
  , resReserved :: Integer
  } deriving (Eq, Show)

available :: Reservation -> Integer
available r = resBalance r - resReserved r

-- | Reserve funds. Rejects a negative amount and reserving more than
-- the available funds.
reserve :: Integer -> Reservation -> Maybe Reservation
reserve x r
  | x < 0                    = Nothing
  | x > available r          = Nothing
  | otherwise                = Just r { resReserved = resReserved r + x }

-- | Release reserved funds. Rejects a negative amount and releasing
-- more than is reserved.
release :: Integer -> Reservation -> Maybe Reservation
release x r
  | x < 0                    = Nothing
  | x > resReserved r        = Nothing
  | otherwise                = Just r { resReserved = resReserved r - x }
