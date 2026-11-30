# Surface Code Boundary Lab — Integration Makefile
# SPDX-License-Identifier: AGPL-3.0-or-later
# Failure suppression removed. Exit codes propagate.
# No new mathematics.

.PHONY: help build-c build-cpp build-rust build-drivers verify-drivers verify-q clean

help:
	@echo "build-c build-cpp build-rust build-drivers verify-drivers verify-q"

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
	mkdir -p build
	cd src/rust && ./target/release/surface-code-boundary-lab > ../../build/rust.out
	grep -q "Data qubits: 9" build/rust.out
	grep -q "Z-plaquettes: 4" build/rust.out
	grep -q "qubit 4: dist 1" build/rust.out

build-drivers:
	mkdir -p build
	gcc -O2 -o build/integrate_drivers src/c/integrate_drivers.c \
	  ../../research/premidoral/c/premidoral.c \
	  ../../research/red-functor/apd-64/arena.c -lm

verify-drivers: build-drivers
	./build/integrate_drivers > build/drivers.out
	grep -q "PREMIDORAL_RECON=360" build/drivers.out
	grep -q "RED_RESOLVED_ROOTS=8" build/drivers.out
	grep -q "PREMIDORAL_ENERGY=" build/drivers.out

verify-q:
	cd q && q -c "full_system[]; exit 0"

clean:
	rm -rf build
	cd src/rust && cargo clean
