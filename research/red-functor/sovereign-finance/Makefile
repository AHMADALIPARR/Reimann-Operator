# SPDX-License-Identifier: AGPL-3.0-only
# Copyright (C) 2026 AHMADALIPARR

.PHONY: verify coq lean haskell smt clean

verify: coq lean haskell prolog smt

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
	grep -q "DETERMINISM=1" build/sf026_ops.out
	grep -q "ALL_REACHABLE=1" build/sf026_ops.out
	grep -q "BOOL_DEMORGAN=1" build/sf026_ops.out
	grep -q "BOOL_NAND_RECON=1" build/sf026_ops.out
	grep -q "DENY" build/sf026_ops.out
	grep -q "ALL_REACH_5_WITHIN_5=1" build/sf026_ops.out
	grep -q "HK_VALID=1" build/sf026_ops.out
	grep -q "ACCOUNTING_REJECT=1" build/sf026_ops.out
	grep -q "C_PROLOG_LEAN_MATCH=1" build/sf026_ops.out
	grep -q "SF026_FULL_OK=1" build/sf026_ops.out
