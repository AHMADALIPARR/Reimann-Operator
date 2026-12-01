{-# LANGUAGE DataKinds #-}
{-# LANGUAGE KindSignatures #-}
-- TreasuryKernel.hs — Sovereign Treasury Kernel v0.1 (operational layer).
-- SPDX-License-Identifier: AGPL-3.0-only
-- Copyright (C) 2026 AHMADALIPARR
--
-- Fixes the Currency.hs flaw: Money is now indexed by currency, so a
-- USD amount cannot be added to a EUR amount (a type error, not a
-- runtime bug). The constructor is hidden; amounts are built only
-- through mkMoney (which rejects negatives) and FX conversion is
-- explicit (convert, with a rate). A transfer is applied only when every
-- check passes; otherwise it is rejected and the state is unchanged.
-- The journal entry for a successful transfer is balanced by
-- construction (debit -x, credit +x). TR-001..TR-005 are proved in
-- treasury/coq/TreasuryKernel.v and treasury/lean/TreasuryKernel.lean;
-- this module is the operational implementation they verify.
module TreasuryKernel
  ( Currency (..)
  , Money
  , mkMoney
  , moneyValue
  , convert
  , Account (..)
  , Instruction (..)
  , TreasuryState (..)
  , emptyState
  , applyInstruction
  , total
  , journalBalanced
  ) where

import Data.List (find)
import Data.Ratio ((%))

data Currency = USD | EUR | GBP | JPY | CHF
  deriving (Eq, Show, Ord, Enum, Bounded)

-- | Money indexed by currency. The constructor is hidden; use mkMoney.
newtype Money (c :: Currency) = Money Rational
  deriving (Eq, Show, Ord)

-- | Build a Money value. Rejects negative amounts.
mkMoney :: Rational -> Maybe (Money c)
mkMoney x
  | x >= 0    = Just (Money x)
  | otherwise = Nothing

moneyValue :: Money c -> Rational
moneyValue (Money x) = x

-- | Explicit FX conversion between incompatible currencies. The rate is
-- the number of target units per source unit. Conversion is the ONLY way
-- to move value across currencies; there is no implicit coercion.
convert :: Rational -> Money c1 -> Money c2
convert rate (Money x) = Money (x * rate)

data Account (c :: Currency) = Account
  { accountId :: String
  , owner     :: String
  , balance   :: Money c
  } deriving (Eq, Show)

data Instruction (c :: Currency) = Instruction
  { instructionId :: String
  , src           :: String
  , dst           :: String
  , amount        :: Money c
  , authorizer    :: String
  } deriving (Eq, Show)

-- | A journal entry is (account, signed amount). A transfer posts exactly
-- two entries: (src, -x) and (dst, +x), which sum to zero.
type JournalEntry = (String, Rational)

data TreasuryState (c :: Currency) = TreasuryState
  { accounts :: [Account c]
  , posted   :: [String]
  , journal  :: [JournalEntry]
  } deriving (Eq, Show)

emptyState :: TreasuryState c
emptyState = TreasuryState [] [] []

total :: TreasuryState c -> Rational
total st = sum [moneyValue (balance a) | a <- accounts st]

journalBalanced :: TreasuryState c -> Bool
journalBalanced st = sum (map snd (journal st)) == 0

findAccount :: String -> [Account c] -> Maybe (Account c)
findAccount aid = find (\a -> accountId a == aid)

replaceAccount :: Account c -> [Account c] -> [Account c]
replaceAccount a = map (\x -> if accountId x == accountId a then a else x)

-- | Apply an instruction. Returns Nothing (state unchanged) when any
-- check fails: unknown source/destination, unauthorized authorizer,
-- insufficient funds, or a duplicate instruction id. On success returns
-- the new state with the transfer applied and one balanced journal entry.
applyInstruction :: TreasuryState c -> Instruction c -> Maybe (TreasuryState c)
applyInstruction st i = do
  s <- findAccount (src i) (accounts st)
  d <- findAccount (dst i) (accounts st)
  let x = moneyValue (amount i)
  -- authorization: the authorizer must own the source account
  if authorizer i /= owner s then Nothing else
    -- sufficient funds
    if moneyValue (balance s) < x then Nothing else
    -- idempotency: the instruction id must not already be posted
    if instructionId i `elem` posted st then Nothing else
    -- no self-transfer
    if src i == dst i then Nothing else
    let s' = s { balance = Money (moneyValue (balance s) - x) }
        d' = d { balance = Money (moneyValue (balance d) + x) }
        accs = replaceAccount d' (replaceAccount s' (accounts st))
        entry = [(src i, -x), (dst i, x)]
    in Just st { accounts = accs
               , posted = instructionId i : posted st
               , journal = entry ++ journal st
               }
