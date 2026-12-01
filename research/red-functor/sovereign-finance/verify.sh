#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only
# Copyright (C) 2026 AHMADALIPARR
# verify.sh — tranche 1 only. Every step must run; nothing is claimed
# green unless it ran. Deferred files are listed in audit/proof-debt.jsonl
# and are NOT compiled here.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

fail=0
step() { echo "== $1"; }

step "zero-python gate"
if find . -name '*.py' -print -quit | grep -q .; then
  echo "FAIL: .py files present"; fail=1
else echo "ok: no .py files"; fi

step "sorry/admit gate (coq, lean, haskell, k, treasury)"
if grep -rnE '\b(sorry|admit|Admitted|Axiom)\b' coq lean haskell k treasury --include='*.v' --include='*.lean' --include='*.hs' --include='*.k' | grep -v 'OPEN' ; then
  echo "FAIL: sorry/admit found"; fail=1
else echo "ok: no sorry/admit"; fi

step "coq"
for f in LedgerConservation DoubleEntry HolographicLedger Settlement RoundingBounds NoArbitrage CompoundInterest NetPresentValue BondPricing PutCallParity PortfolioVariance KellyCriterion; do
  coqc -Q coq SovereignFinance "coq/$f.v"
  echo "ok: coq/$f.v"
done

step "lean"
lean lean/Transfer.lean
echo "ok: lean/Transfer.lean"
lean lean/HKDSL.lean
echo "ok: lean/HKDSL.lean"
lean lean/SF024.lean
echo "ok: lean/SF024.lean"
lean lean/SF025.lean
echo "ok: lean/SF025.lean"
lean lean/SF026.lean
echo "ok: lean/SF026.lean"

step "haskell"
(cd haskell && runghc Check.hs)

step "prolog"
(cd prolog && swipl -s checks.pl -g run_checks -t halt)

step "smt"
for f in Solvency Exposure; do
  out="$(z3 "smt/$f.smt2")"
  echo "smt/$f.smt2: $(echo "$out" | tr '\n' ' ')"
  if printf '%s\n' "$out" | grep -qv '^unsat$'; then echo "FAIL: expected only unsat"; fail=1; fi
done

step "treasury kernel v0.1 (TR-001..TR-005)"
coqc -Q treasury/coq TreasuryKernel "treasury/coq/TreasuryKernel.v"
echo "ok: treasury/coq/TreasuryKernel.v"
lean treasury/lean/TreasuryKernel.lean
echo "ok: treasury/lean/TreasuryKernel.lean"
(cd treasury/haskell && runghc TreasuryCheck.hs)

step "treasury forge supply v0.2 (FRG-001..FRG-003)"
coqc -Q treasury/coq ForgeSupply "treasury/coq/ForgeSupply.v"
echo "ok: treasury/coq/ForgeSupply.v"
lean treasury/lean/ForgeSupply.lean
echo "ok: treasury/lean/ForgeSupply.lean"
(cd treasury/haskell && runghc ForgeCheck.hs)

step "treasury concurrency v0.2 (TR-006)"
(cd treasury/haskell && runghc ConcurrencyCheck.hs)
if [ -f "$HOME/workspace/.tools/tla/tla2tools.jar" ]; then
  (cd treasury/tla && java -cp "$HOME/workspace/.tools/tla/tla2tools.jar" tlc2.TLC -config Concurrency.cfg Concurrency.tla | grep -q "No error has been found" && echo "ok: treasury/tla/Concurrency.tla (TLC)")
else echo "skip: TLC jar not present (treasury/tla/Concurrency.tla not model-checked)"; fi

step "open proof debt (not compiled, listed)"
grep -c '"status":"open"' audit/proof-debt.jsonl | xargs echo "open obligations:"
grep -c '"status":"closed"' audit/proof-debt.jsonl | xargs echo "closed obligations:"
grep -c '"status":"open"' audit/treasury-registry.jsonl | xargs echo "open treasury obligations:"
grep -c '"status":"closed"' audit/treasury-registry.jsonl | xargs echo "closed treasury obligations:"
grep -c '"status":"open"' audit/forge-registry.jsonl | xargs echo "open forge obligations:"
grep -c '"status":"closed"' audit/forge-registry.jsonl | xargs echo "closed forge obligations:"

if [ "$fail" -ne 0 ]; then echo "VERIFY: FAIL"; exit 1; fi
echo "VERIFY: PASS"
