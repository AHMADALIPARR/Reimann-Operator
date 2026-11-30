# Surface Code Boundary Lab — Integration Makefile
# SPDX-License-Identifier: AGPL-3.0-or-later
# Failure suppression removed. Exit codes propagate.
# No new mathematics.

.PHONY: help build-c build-cpp build-rust build-fortran build-cudaq build-drivers verify-drivers verify-q clean

help:
	@echo "build-c build-cpp build-rust build-fortran build-cudaq build-drivers verify-drivers verify-q"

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

build-fortran:
	mkdir -p build
	gfortran -O2 -o build/surface_code_f90 src/fortran90/surface_code.f90
	./build/surface_code_f90 > build/fortran.out
	grep -q "Data qubits:" build/fortran.out

build-cudaq:
	mkdir -p build
	nvq++ -o build/repetition_syndrome src/cudaq/repetition_syndrome.cpp
	./build/repetition_syndrome

build-drivers:
	mkdir -p build
	gcc -O2 -o build/integrate_drivers src/c/integrate_drivers.c \
	  -I../premidoral/c -I../red-functor/apd-64 \
	  -I../red-functor/mathieu-operator/c \
	  ../premidoral/c/premidoral.c \
	  ../red-functor/apd-64/arena.c \
	  ../red-functor/mathieu-operator/c/red_binarray.c -lm

verify-drivers: build-drivers
	./build/integrate_drivers > build/drivers.out
	grep -q "PREMIDORAL_RECON=360" build/drivers.out
	grep -q "PREMIDORAL_ENERGY=5.8861040315" build/drivers.out
	grep -q "PREMIDORAL_PSI_RE=360.0000000000" build/drivers.out
	grep -q "RED_RESOLVED_ROOTS=8" build/drivers.out
	grep -q "PREMIDORAL_REDB_RT=360" build/drivers.out
	grep -q "RED_HEAT_TRACE=" build/drivers.out
	grep -q "SEDONA_P64_LEN=64" build/drivers.out
	grep -q "PREMIDORAL_PHI_RE=360.0000000000" build/drivers.out
	grep -q "PREMIDORAL_LOGMAG=5.8861040315" build/drivers.out
	grep -q "RED_SIGMA_MIN=1.0000000000" build/drivers.out
	grep -q "RED_BIN_ENERGY_COUNT=1" build/drivers.out
	grep -q "RED_NORMALIZE_W=0.7071067812" build/drivers.out
	grep -q "RED_JACOBIAN=0.0000000000,0.5000000000,-1.0000000000,0.0000000000" build/drivers.out
	grep -q "RED_PROJECTOR_SUM_OK=1" build/drivers.out
	grep -q "RED_SENSITIVITY_OK=1" build/drivers.out
	grep -q "RED_ADJOINT_RES=0.0000000000,0.0000000000,0.0000000000,0.0000000000" build/drivers.out
	grep -q "RED_PROJECTOR_IDEMPOTENT=1" build/drivers.out
	grep -q "RED_PROJECTOR_COMPLEMENT=1" build/drivers.out
	grep -q "RED_PROJECTOR_RECON=1" build/drivers.out
	grep -q "RED_ADJOINT_RES_ALL_ZERO=1" build/drivers.out
	grep -q "RED_SENSITIVITY_CLG_OK=1" build/drivers.out
	grep -q "RED_JAC_EIGENVALUE_IMAG=0.7071067812" build/drivers.out
	grep -q "RED_RIGHT_EVEC_OK=1" build/drivers.out
	grep -q "RED_WEIGHTED_SELF_ADJOINT=1" build/drivers.out
	grep -q "ALL_ASSERTIONS_PASSED" build/drivers.out

verify-q:
	cd q && q -c "full_system[]; exit 0"

clean:
	rm -rf build
	cd src/rust && cargo clean

verify-vanish:
	mkdir -p build
	gcc -O2 -Wall -Wextra -Werror -o build/red_vanish vanish/red_vanish.c vanish/poly.c
	./build/red_vanish > build/vanish.out
	grep -q "RED_J1_CLEARED=0" build/vanish.out
	grep -q "RED_J2_CLEARED=0" build/vanish.out
	grep -q "RED_OMEGA_CLEARED=0" build/vanish.out
	grep -q "DENY" build/vanish.out
	grep -q "RED_VANISH_OK=1" build/vanish.out
	gcc -O2 -Wall -Wextra -Werror -o build/test_poly vanish/test_poly.c vanish/poly.c
	./build/test_poly

verify-pipeline:
	@echo "SCHEME: BLOCKED (racket not installed)"
	@echo "OPENMATH: BLOCKED (xsltproc not installed)"
	@echo "XSLT: BLOCKED (xsltproc not installed)"
	@echo "CERTIFICATE: BLOCKED (xsltproc not installed)"
	@echo "ELF: BLOCKED (full toolchain not exercised)"
	@echo "VM: BLOCKED (vanish-vm not built)"
	@echo "AMPL: BLOCKED (ampl not installed)"
	@echo "LEAN: BLOCKED (lake/lean not installed)"
	@echo "ADMISSION: BLOCKED (upstream verify.sh requires lake/emacs)"
	@echo "PIPELINE_STATUS=BLOCKED"

verify-consume: verify-drivers
	mkdir -p build
	gcc -O2 -Wall -Wextra -Werror -I vanishing-calculator-upstream/vanish-lisp/math \
	  -o build/red_consume vanish/red_consume.c \
	  vanishing-calculator-upstream/vanish-lisp/math/poly.c -lm
	./build/red_consume build/drivers.out > build/consume.out
	grep -q "ADJOINT_RESIDUAL_VANISHES=1" build/consume.out
	grep -q "J1_CLEARED_VANISHES=1" build/consume.out
	grep -q "PROJECTOR_RECON_OK=1" build/consume.out
	grep -q "DENY" build/consume.out
	grep -q "CONSUME_OK=1" build/consume.out
	@echo "SCHEME: BLOCKED"
	@echo "OPENMATH: BLOCKED"
	@echo "XSLT: BLOCKED"
	@echo "CERTIFICATE: BLOCKED"
	@echo "ELF: BLOCKED"
	@echo "VM: BLOCKED"
	@echo "AMPL: BLOCKED"
	@echo "LEAN: BLOCKED"

# Native C stages from frozen calculator (GNU11).
# Tool availability detected at runtime; no hardcoded BLOCKED.
UP := vanishing-calculator-upstream/vanish-lisp
CFLAGS_NATIVE := -std=gnu11 -O2 -Wall -Wextra -Werror

.PHONY: build-native verify-native

build-native:
	mkdir -p build/vanish-native
	gcc $(CFLAGS_NATIVE) -o build/vanish-native/test_poly $(UP)/math/test_poly.c $(UP)/math/poly.c
	gcc $(CFLAGS_NATIVE) -o build/vanish-native/ampl_check $(UP)/ampl/check.c $(UP)/math/poly.c -I$(UP)/math
	gcc $(CFLAGS_NATIVE) -o build/vanish-native/vanish_vm $(UP)/vm/vanish-vm.c $(UP)/math/poly.c $(UP)/elf/abi/elfio.c $(UP)/elf/abi/sha256.c $(UP)/elf/abi/verify.c -I$(UP)/math -I$(UP)/elf/abi
	gcc $(CFLAGS_NATIVE) -o build/vanish-native/vanish_elf $(UP)/elf/writer/vanish-elf.c $(UP)/elf/abi/elfio.c $(UP)/elf/abi/sha256.c -I$(UP)/elf/abi
	gcc $(CFLAGS_NATIVE) -o build/vanish-native/vanish_load $(UP)/elf/loader/vanish-load.c $(UP)/elf/abi/elfio.c $(UP)/elf/abi/sha256.c $(UP)/elf/abi/verify.c -I$(UP)/elf/abi
	gcc $(CFLAGS_NATIVE) -o build/vanish-native/vanish_link $(UP)/elf/linker/vanish-link.c $(UP)/elf/abi/*.c -I$(UP)/elf/abi

verify-native: build-native
	./build/vanish-native/test_poly > build/vanish-native/test_poly.out
	./build/vanish-native/ampl_check > build/vanish-native/ampl_check.out
	@echo "==== tool detection ===="
	@for t in racket emacs xsltproc lean lake ampl; do \
	  if command -v $$t >/dev/null 2>&1; then echo "$$t: PRESENT"; else echo "$$t: ABSENT"; fi; \
	done
	@echo "NATIVE_BUILD_OK=1"

verify-elf-pipeline: build-native
	mkdir -p build/elf-pipeline
	# Extract inputs from committed certificates
	sed -n 's/.*\(<program>.*<\/program>\).*/\1/p' \
	  vanishing-calculator-upstream/vanish-lisp/certificates/ex1.cert.xml > build/elf-pipeline/program.xml
	sed -n 's/.*<target>\(<vanish>.*<\/vanish>\)<\/target>.*/\1/p' \
	  vanishing-calculator-upstream/vanish-lisp/certificates/ex1.cert.xml > build/elf-pipeline/ast.xml
	cp vanishing-calculator-upstream/vanish-lisp/certificates/ex1.cert.xml build/elf-pipeline/cert.xml
	# Seal
	./build/vanish-native/vanish_elf -o build/elf-pipeline/ex1.elf \
	  build/elf-pipeline/program.xml build/elf-pipeline/ast.xml build/elf-pipeline/cert.xml
	# Load and VM
	./build/vanish-native/vanish_load build/elf-pipeline/ex1.elf
	./build/vanish-native/vanish_vm build/elf-pipeline/ex1.elf
	# Corrupt and expect exit 1
	cp build/elf-pipeline/ex1.elf build/elf-pipeline/corrupt.elf
	printf '\x00' | dd of=build/elf-pipeline/corrupt.elf bs=1 seek=100 conv=notrunc status=none
	./build/vanish-native/vanish_load build/elf-pipeline/corrupt.elf; test $$? -eq 1
	./build/vanish-native/vanish_vm build/elf-pipeline/corrupt.elf; test $$? -eq 1
	@echo "ELF_PIPELINE_OK=1"
