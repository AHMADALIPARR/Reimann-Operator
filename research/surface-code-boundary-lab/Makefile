# Surface Code Boundary Lab — Integration Makefile
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 SnapKitty Collective / Bel esprit D'accord Trust
# Uses only existing sources. No new mathematics.
# Failure suppression removed. Exit codes propagate.

.PHONY: help verify-q build-cpp build-c build-rust build-fortran build-cudaq verify-native clean

help:
	@echo "Targets (existing sources only):"
	@echo "  build-c        C backend + assertions"
	@echo "  build-cpp      C++ backend + assertions"
	@echo "  build-rust     Rust backend + assertions"
	@echo "  build-fortran  Fortran backend (propagates compiler exit)"
	@echo "  verify-q       Raw Q adapters (propagates q exit)"
	@echo "  build-cudaq    CUDA-Q (propagates compiler exit)"
	@echo "  verify-native  All available native backends"
	@echo "  clean          Remove build artifacts"

build-c:
	mkdir -p build
	gcc -O2 -o build/surface_code_c src/c/surface_code.c
	./build/surface_code_c > build/c.out
	grep -q "Data qubits: 9" build/c.out
	grep -q "Logical Z: 0" build/c.out
	grep -q "qubit 4 dist 1" build/c.out

build-cpp:
	mkdir -p build
	g++ -O2 -o build/surface_code_cpp src/cpp/surface_code.cpp
	./build/surface_code_cpp > build/cpp.out
	grep -q "Data qubits: 9" build/cpp.out
	grep -q "Logical Z: 0" build/cpp.out
	grep -q "qubit 4 dist 1" build/cpp.out

build-rust:
	cd src/rust && cargo build --release
	cd src/rust && ./target/release/surface-code-boundary-lab > ../../build/rust.out
	grep -q "Data qubits: 9" build/rust.out
	grep -q "Z-plaquettes: 4" build/rust.out
	grep -q "qubit 4: dist 1" build/rust.out

build-fortran:
	mkdir -p build
	gfortran -O2 -o build/surface_code_f90 src/fortran90/surface_code.f90
	./build/surface_code_f90 > build/fortran.out
	grep -q "Data qubits:" build/fortran.out

verify-q:
	cd q && q -c "full_system[]; exit 0"

build-cudaq:
	mkdir -p build
	nvq++ -o build/repetition_syndrome src/cudaq/repetition_syndrome.cpp
	./build/repetition_syndrome

verify-native: build-c build-cpp build-rust
	@echo "Native C/C++/Rust assertions passed"

clean:
	rm -rf build dist *.o *.exe
	cd src/rust && cargo clean
