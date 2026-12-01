# SPDX-License-Identifier: AGPL-3.0-only
# Copyright (C) 2026 AHMADALIPARR

.PHONY: verify coq lean haskell smt treasury clean

verify: coq lean haskell prolog smt treasury

treasury:
	coqc -Q treasury/coq TreasuryKernel treasury/coq/TreasuryKernel.v
	lean treasury/lean/TreasuryKernel.lean
	cd treasury/haskell && runghc TreasuryCheck.hs
	coqc -Q treasury/coq ForgeSupply treasury/coq/ForgeSupply.v
	lean treasury/lean/ForgeSupply.lean
	cd treasury/haskell && runghc ForgeCheck.hs
	cd treasury/haskell && runghc ConcurrencyCheck.hs

coq:
	coqc -Q coq SovereignFinance coq/LedgerConservation.v
	coqc -Q coq SovereignFinance coq/DoubleEntry.v
	coqc -Q coq SovereignFinance coq/HolographicLedger.v
	coqc -Q coq SovereignFinance coq/Settlement.v
	coqc -Q coq SovereignFinance coq/RoundingBounds.v
	coqc -Q coq SovereignFinance coq/NoArbitrage.v

lean:
	lean lean/Transfer.lean
	lean lean/HKDSL.lean
	lean lean/SF024.lean
	lean lean/SF025.lean
	lean lean/SF026.lean

haskell:
	cd haskell && runghc Check.hs

prolog:
	cd prolog && swipl -s checks.pl -g run_checks -t halt

smt:
	z3 smt/Solvency.smt2
	z3 smt/Exposure.smt2

clean:
	rm -f coq/*.vo coq/*.vos coq/*.vok coq/*.glob coq/.??*.aux

sf026-ops:
	mkdir -p build
	gcc -O2 -Wall -Wextra -Werror -o build/sf026_ops c/sf026_ops.c
	./build/sf026_ops > build/sf026_ops.out
	grep -q "TOTAL=48" build/sf026_ops.out
	grep -q "MLDSA_SLHDSA_AVAILABLE=0" build/sf026_ops.out
	grep -q "FULL_ADMISSION=0" build/sf026_ops.out
	grep -q "DENIAL_PRESERVES_STATE=1" build/sf026_ops.out
	grep -q "SF026_PQ_OK=1" build/sf026_ops.out
