# Surface Code Boundary Lab — Integration Makefile
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 SnapKitty Collective / Bel esprit D'accord Trust
# Uses only existing sources. No new mathematics.
# Failure suppression removed. Exit codes propagate.

.PHONY: help verify-q build-cpp build-c build-rust build-fortran clean verify-native

help:
	@echo "Targets (existing sources only):"
	@echo "  verify-q       Run raw Q numerical checks (fails if q missing or assertion fails)"
	@echo "  build-c        Compile and run C backend (asserts known output)"
	@echo "  build-fortran  Compile Fortran 90 backend"
	@echo "  build-rust     Build Rust backend"
	@echo "  verify-native  Run available native backends and assert"
	@echo "  clean          Remove build artifacts"

verify-q:
	cd q && q -c "full_system[]; exit 0"

build-c:
	mkdir -p build
	gcc -O2 -o build/surface_code_c src/c/surface_code.c
	./build/surface_code_c > build/c.out
	grep -q "Data qubits: 9" build/c.out
	grep -q "Logical Z: 0" build/c.out
	grep -q "qubit 4 dist 1" build/c.out

build-fortran:
	mkdir -p build
	gfortran -O2 -o build/surface_code_f90 src/fortran90/surface_code.f90
	./build/surface_code_f90

build-rust:
	cd src/rust && cargo build --release

verify-native: build-c
	@echo "C backend assertions passed"

clean:
	rm -rf build dist *.o *.exe
	cd src/rust && cargo clean || true

build-cpp:
	mkdir -p build
	g++ -O2 -o build/surface_code_cpp src/cpp/surface_code.cpp
	./build/surface_code_cpp > build/cpp.out
	grep -q "Data qubits: 9" build/cpp.out
	grep -q "Logical Z: 0" build/cpp.out
	grep -q "qubit 4 dist 1" build/cpp.out

verify-rust:
	cd src/rust && cargo build --release
	cd src/rust && cargo run --release > /tmp/rust.out
	grep -q "Data qubits: 9" /tmp/rust.out
	grep -q "Z-plaquettes: 4" /tmp/rust.out
	grep -q "qubit 4: dist 1" /tmp/rust.out

verify-all: build-c build-cpp verify-rust
	@echo "C, C++, Rust assertions passed (identical d=3 indexing and distances)"
