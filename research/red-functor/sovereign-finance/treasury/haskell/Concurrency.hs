{-# LANGUAGE DataKinds #-}
-- Concurrency.hs — Concurrent treasury over STM (TR-006).
-- SPDX-License-Identifier: AGPL-3.0-only
-- Copyright (C) 2026 AHMADALIPARR
--
-- TR-006: concurrent transactions preserve solvency constraints.
-- The state lives in a TVar; every transfer runs inside atomically, so
-- each transaction sees a consistent state and concurrent transfers are
-- serialized by STM. A failed transfer is a no-op (the state is
-- unchanged), so a rejected transfer can never break solvency. The
-- formal proof that any interleaved sequence preserves solvency is in
-- treasury/coq/TreasuryKernel.v (tr006) and
-- treasury/lean/TreasuryKernel.lean (tr006_solvency); this module is the
-- operational STM implementation they verify. The TLA+ model is in
-- treasury/tla/Concurrency.tla (checked by TLC).
module Concurrency
  ( ConcurrentTreasury
  , newConcurrentTreasury
  , transferSTM
  , readTreasury
  ) where

import Control.Concurrent.STM
import TreasuryKernel

-- | A treasury whose state is shared between threads.
newtype ConcurrentTreasury (c :: Currency) = ConcurrentTreasury
  { stateVar :: TVar (TreasuryState c) }

newConcurrentTreasury :: TreasuryState c -> IO (ConcurrentTreasury c)
newConcurrentTreasury st = ConcurrentTreasury <$> newTVarIO st

-- | Apply an instruction inside a transaction. Reads the current state,
-- applies the instruction, and writes the new state back on success.
-- Returns Nothing (and writes nothing) when the instruction is rejected.
-- Because this runs inside atomically, two concurrent transfers never
-- observe a half-applied state.
transferSTM :: KnownCurrency c => ConcurrentTreasury c -> Instruction c
            -> STM (Maybe (TreasuryState c))
transferSTM ct i = do
  st <- readTVar (stateVar ct)
  case applyInstruction st i of
    Nothing  -> return Nothing
    Just st' -> writeTVar (stateVar ct) st' >> return (Just st')

readTreasury :: ConcurrentTreasury c -> IO (TreasuryState c)
readTreasury ct = atomically $ readTVar (stateVar ct)
