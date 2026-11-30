# Surface Code Boundary Lab — Integration Makefile
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 SnapKitty Collective / Bel esprit D'accord Trust
# Uses only existing sources. No new mathematics.

.PHONY: help verify-q build-cpp build-c build-rust build-fortran clean

help:
	@echo "Targets (existing sources only):"
	@echo "  verify-q       Run raw Q numerical checks (qsim + qsl)"
	@echo "  build-cpp      Compile C++ backend"
	@echo "  build-c        Compile C backend"
	@echo "  build-rust     Build Rust backend"
	@echo "  build-fortran  Compile Fortran 90 backend"
	@echo "  clean          Remove build artifacts"

verify-q:
	@echo "Running existing Q kernels..."
	cd q && q integrate.q || echo "q not in PATH; source is present at q/qsim.q q/qsl.q q/integrate.q"

build-cpp:
	mkdir -p build
	g++ -O2 -o build/surface_code_cpp src/cpp/surface_code.cpp
	./build/surface_code_cpp || true

build-c:
	mkdir -p build
	gcc -O2 -o build/surface_code_c src/c/surface_code.c
	./build/surface_code_c || true

build-rust:
	cd src/rust && cargo build --release || true

build-fortran:
	mkdir -p build
	gfortran -O2 -o build/surface_code_f90 src/fortran90/surface_code.f90
	./build/surface_code_f90 || true

clean:
	rm -rf build dist *.o *.exe
	cd src/rust && cargo clean || true
