{-# LANGUAGE DataKinds #-}
{-# LANGUAGE KindSignatures #-}
{-# LANGUAGE RoleAnnotations #-}
{-# LANGUAGE ScopedTypeVariables #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE AllowAmbiguousTypes #-}
-- TreasuryKernel.hs — Sovereign Treasury Kernel v0.2 (operational layer).
-- SPDX-License-Identifier: AGPL-3.0-only
-- Copyright (C) 2026 AHMADALIPARR
--
-- v0.2 fixes the v0.1 review findings:
--   (1) convert enforces a strictly positive FX rate and returns
--       Maybe (a non-positive rate is rejected, not silently applied).
--   (2) nominal role annotations on Money, Account, Instruction and
--       TreasuryState, so cross-currency coercion is a type error.
--       KnownCurrency singletons link the type-level currency to the
--       value-level Currency, so the journal's asset label is real,
--       not hardcoded.
--   (3) account uniqueness is enforced: addAccount rejects a duplicate
--       id, so the state can never hold two accounts with one id.
--   (4) the TreasuryState AND Account constructors are hidden; accounts
--       are created only through addAccount (which mints the owner
--       Principal) and the state is mutated only through
--       applyInstruction. Accessors read, never construct.
--   (5) authorization is bound to authenticated principals: a Principal
--       can only be minted by the treasury itself (at account creation)
--       or by authenticate (which checks the credential stored on the
--       account). An Instruction carries a Principal, not a raw string,
--       so an authorizer cannot be forged by typing a name.
--       (The credential here is a plain string; production must store a
--       hash. That is recorded, not hidden.)
--   (6) refinement: replaceFirst updates only the FIRST matching
--       account, exactly like Coq/Lean upd_bal. With uniqueness (3),
--       first-match and replace-all coincide, so the Haskell and formal
--       models agree on every reachable state.
--   (8) the journal carries transaction-level metadata: instruction id,
--       account, asset, signed amount, timestamp and provenance.
--   (7) durable transaction atomicity (TR-014) is NOT claimed here; it
--       needs the persistent journal, which is open in the registry.
-- TR-001..TR-005 are proved in treasury/coq/TreasuryKernel.v and
-- treasury/lean/TreasuryKernel.lean; this module is the operational
-- implementation they verify.
module TreasuryKernel
  ( Currency (..)
  , KnownCurrency (..)
  , Money
  , mkMoney
  , moneyValue
  , convert
  , Principal
  , authenticate
  , Account
  , accountIdOf
  , ownerOf
  , balanceOf
  , Instruction (..)
  , JournalEntry (..)
  , TreasuryState
  , emptyState
  , addAccount
  , applyInstruction
  , total
  , journalBalanced
  , stateAccounts
  , statePosted
  , stateJournal
  ) where

import Data.List (find)
import Data.Ratio ((%))

data Currency = USD | EUR | GBP | JPY | CHF
  deriving (Eq, Show, Ord, Enum, Bounded)

-- | Singleton: links a type-level currency to its value-level Currency,
-- so the journal's asset label is the state's real currency.
class KnownCurrency (c :: Currency) where
  currencyVal :: Currency
instance KnownCurrency 'USD where currencyVal = USD
instance KnownCurrency 'EUR where currencyVal = EUR
instance KnownCurrency 'GBP where currencyVal = GBP
instance KnownCurrency 'JPY where currencyVal = JPY
instance KnownCurrency 'CHF where currencyVal = CHF

-- | Money indexed by currency. The constructor is hidden; use mkMoney.
-- Nominal role: Money 'USD and Money 'EUR are not coercible.
type role Money nominal
newtype Money (c :: Currency) = Money Rational
  deriving (Eq, Show, Ord)

-- | Build a Money value. Rejects negative amounts.
mkMoney :: Rational -> Maybe (Money c)
mkMoney x
  | x >= 0    = Just (Money x)
  | otherwise = Nothing

moneyValue :: Money c -> Rational
moneyValue (Money x) = x

-- | Explicit FX conversion. The rate must be strictly positive; a
-- non-positive rate is rejected (Nothing), never silently applied.
-- The result is nonnegative because the input is nonnegative and the
-- rate is positive.
convert :: Rational -> Money c1 -> Maybe (Money c2)
convert rate (Money x)
  | rate > 0  = Just (Money (x * rate))
  | otherwise = Nothing

-- | An authenticated principal. The constructor is hidden; the only way
-- to obtain one is from the treasury itself (at account creation, via
-- addAccount) or from authenticate (which checks the credential stored
-- on the account). A raw string can never be used as an authorizer.
newtype Principal = Principal String
  deriving (Eq, Show)

type role Account nominal
data Account (c :: Currency) = Account
  { accountId  :: String
  , owner      :: Principal
  , credential :: String
  , balance    :: Money c
  } deriving (Eq, Show)

-- Read-only accessors for Account.
accountIdOf :: Account c -> String
accountIdOf = accountId

ownerOf :: Account c -> Principal
ownerOf = owner

balanceOf :: Account c -> Money c
balanceOf = balance

-- | Authenticate an account id with its credential. Returns the
-- Principal (the account id) only when the credential matches the one
-- stored on the account. NOTE: the credential is stored as a plain
-- string here; production must store a hash (e.g. SHA-256) and compare
-- hashes. The kernel does not hide that.
authenticate :: TreasuryState c -> String -> String -> Maybe Principal
authenticate st aid cred = do
  a <- findAccount aid (accounts st)
  if credential a == cred then Just (Principal aid) else Nothing

type role Instruction nominal
data Instruction (c :: Currency) = Instruction
  { instructionId :: String
  , src           :: String
  , dst           :: String
  , amount        :: Money c
  , authorizer    :: Principal
  , timestamp     :: Integer
  , provenance    :: String
  } deriving (Eq, Show)

-- | A journal entry carries transaction-level metadata: the instruction
-- that caused it, the account, the asset, the signed amount, the
-- timestamp and the provenance.
data JournalEntry = JournalEntry
  { entryInstruction :: String
  , entryAccount     :: String
  , entryAsset       :: String
  , entryAmount      :: Rational
  , entryTimestamp   :: Integer
  , entryProvenance  :: String
  } deriving (Eq, Show)

type role TreasuryState nominal
data TreasuryState (c :: Currency) = TreasuryState
  { accounts :: [Account c]
  , posted   :: [String]
  , journal  :: [JournalEntry]
  } deriving (Eq, Show)

emptyState :: TreasuryState c
emptyState = TreasuryState [] [] []

-- | Create an account. The treasury mints the owner Principal (the
-- account id); the caller supplies the credential and the opening
-- balance. Rejects a duplicate account id (Nothing), so the state can
-- never hold two accounts with one id.
addAccount :: String -> String -> Money c -> TreasuryState c
           -> Maybe (TreasuryState c)
addAccount aid cred bal st
  | any (\x -> accountId x == aid) (accounts st) = Nothing
  | otherwise = Just st { accounts = Account aid (Principal aid) cred bal
                                    : accounts st }

total :: TreasuryState c -> Rational
total st = sum [moneyValue (balance a) | a <- accounts st]

journalBalanced :: TreasuryState c -> Bool
journalBalanced st = sum (map entryAmount (journal st)) == 0

-- Read-only accessors. These read the state; they never construct it.
stateAccounts :: TreasuryState c -> [Account c]
stateAccounts = accounts

statePosted :: TreasuryState c -> [String]
statePosted = posted

stateJournal :: TreasuryState c -> [JournalEntry]
stateJournal = journal

findAccount :: String -> [Account c] -> Maybe (Account c)
findAccount aid = find (\a -> accountId a == aid)

-- | Update only the FIRST matching account, exactly like Coq/Lean
-- upd_bal. With uniqueness enforced by addAccount, first-match and
-- replace-all coincide on every reachable state.
replaceFirst :: Account c -> [Account c] -> [Account c]
replaceFirst _ [] = []
replaceFirst a (x:xs)
  | accountId x == accountId a = a : xs
  | otherwise                  = x : replaceFirst a xs

-- | Apply an instruction. Returns Nothing (state unchanged) when any
-- check fails: unknown source/destination, unauthorized authorizer,
-- insufficient funds, or a duplicate instruction id. On success returns
-- the new state with the transfer applied and one balanced journal entry
-- (debit -x, credit +x, with full metadata).
applyInstruction :: forall c. KnownCurrency c =>
  TreasuryState c -> Instruction c -> Maybe (TreasuryState c)
applyInstruction st i = do
  s <- findAccount (src i) (accounts st)
  d <- findAccount (dst i) (accounts st)
  let x = moneyValue (amount i)
  -- authorization: the authorizer Principal must own the source account
  if authorizer i /= owner s then Nothing else
    -- sufficient funds
    if moneyValue (balance s) < x then Nothing else
    -- idempotency: the instruction id must not already be posted
    if instructionId i `elem` posted st then Nothing else
    -- no self-transfer
    if src i == dst i then Nothing else
    let asset = show (currencyVal @c)
        s' = s { balance = Money (moneyValue (balance s) - x) }
        d' = d { balance = Money (moneyValue (balance d) + x) }
        accs = replaceFirst d' (replaceFirst s' (accounts st))
        entry = [ JournalEntry (instructionId i) (src i) asset (-x)
                               (timestamp i) (provenance i)
                , JournalEntry (instructionId i) (dst i) asset x
                               (timestamp i) (provenance i) ]
    in Just st { accounts = accs
               , posted = instructionId i : posted st
               , journal = entry ++ journal st
               }
