#!/bin/bash
# run_pipeline.sh -- Build and run the central computational pipeline.
# SPDX-License-Identifier: AGPL-3.0-only
# Copyright (C) 2026 AHMADALIPARR
#
# Integration-owned. Builds the lab C/C++ backends, the pipeline driver
# (adapters + qec/qsim reference engine + RED C + Fortran eigvalsh),
# runs the BQN SigmaMin script, diffs the lab outputs, and runs the
# driver. No Python, no HTML, no network. Exit 0 iff everything passes.
#
# Environment overrides:
#   WILLOW_MUMS  path to the willow-mums repo (default: searched next to
#                this repo: $ROOT/../../willow-mums, $ROOT/../willow-mums)
#   BQN_BIN      path to the CBQN binary (default: $HOME/workspace/.tools/bqn/bqn)
#   BUILD_DIR    build output directory (default: research/integration/build)
set -u

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/../.." && pwd)
LAB="$ROOT/research/surface-code-boundary-lab"
INT="$ROOT/research/integration"
BUILD_DIR=${BUILD_DIR:-"$INT/build"}
mkdir -p "$BUILD_DIR"

# willow-mums (external reference engine, read-only use).
if [ -n "${WILLOW_MUMS:-}" ]; then
    WM="$WILLOW_MUMS"
elif [ -d "$ROOT/../../willow-mums" ]; then
    WM="$ROOT/../../willow-mums"
elif [ -d "$ROOT/../willow-mums" ]; then
    WM="$ROOT/../willow-mums"
else
    echo "FAIL: willow-mums not found (set WILLOW_MUMS)" >&2
    exit 2
fi
BQN_BIN=${BQN_BIN:-"$HOME/workspace/.tools/bqn/bqn"}

FAIL=0
step() {
    # step <name> <command...>: run, record failure, keep going.
    name=$1; shift
    if "$@" >"$BUILD_DIR/step-$name.log" 2>&1; then
        echo "ok: build $name"
    else
        echo "FAIL: build $name (see $BUILD_DIR/step-$name.log)"
        FAIL=1
    fi
}

# 1. Lab backends (per the lab Makefile: gcc/g++ -O2).
step lab-c gcc -O2 -std=c11 -Wall -Wextra -o "$BUILD_DIR/lab_c" "$LAB/src/c/surface_code.c"
step lab-cpp g++ -O2 -std=c++17 -Wall -Wextra -o "$BUILD_DIR/lab_cpp" "$LAB/src/cpp/surface_code.cpp"

# 2. Lab runs (fixed scenario: run_memory(3, 4, 0.001, 42)).
"$BUILD_DIR/lab_c" >"$BUILD_DIR/lab_c.out" 2>"$BUILD_DIR/lab_c.err" || FAIL=1
"$BUILD_DIR/lab_cpp" >"$BUILD_DIR/lab_cpp.out" 2>"$BUILD_DIR/lab_cpp.err" || FAIL=1
# The first line names the backend; the model output (lines 2+) must be
# byte-identical between C and C++.
if diff -q <(tail -n +2 "$BUILD_DIR/lab_c.out") <(tail -n +2 "$BUILD_DIR/lab_cpp.out") >/dev/null 2>&1; then
    echo "ok: lab-c-vs-cpp model output identical"
else
    echo "FAIL: lab-c-vs-cpp model output differs"
    diff <(tail -n +2 "$BUILD_DIR/lab_c.out") <(tail -n +2 "$BUILD_DIR/lab_cpp.out") | head -20
    FAIL=1
fi

# 3. Fortran kernels object.
step ro-kernels gfortran -c -O2 -o "$BUILD_DIR/ro_kernels.o" "$ROOT/kernels/ro_kernels.f90"

# 4. Pipeline driver: adapters + qec/qsim (willow-mums, read-only) +
#    RED C (mathieu-operator) + Fortran object.
step pipeline gcc -O2 -std=c11 -Wall -Wextra \
    -I"$INT" -I"$WM/include" \
    -I"$ROOT/research/red-functor/mathieu-operator/c" -I"$ROOT/include" \
    -I"$ROOT/research/premidoral/c" \
    -o "$BUILD_DIR/scbl_pipeline" \
    "$INT/scbl_pipeline.c" "$INT/scbl_adapters.c" \
    "$WM/src/surface.c" "$WM/src/qsim.c" "$WM/src/rng.c" \
    "$WM/src/detector.c" "$WM/src/qeclearn.c" \
    "$ROOT/research/red-functor/mathieu-operator/c/red_binarray.c" \
    "$ROOT/research/premidoral/c/premidoral.c" \
    "$BUILD_DIR/ro_kernels.o" -lm -lgfortran

# 5. BQN SigmaMin / SigmaOracle / spiral values (CBQN). This CBQN's •Import
#    returns a file's value, not its namespace, so the runner
#    concatenates each operator file with its check body and runs the
#    result. The Q mirrors are covered by the qsim_state checks in the
#    driver (no q interpreter on this host).
if [ -x "$BQN_BIN" ]; then
    cat "$ROOT/research/red-functor/operators/red_functor.bqn" \
        "$INT/scbl_sigmamin_body.bqn" >"$BUILD_DIR/scbl_sigmamin_combined.bqn"
    cat "$ROOT/research/red-functor/operators/sigma_oracle.bqn" \
        "$INT/scbl_sigmaoracle_body.bqn" >"$BUILD_DIR/scbl_sigmaoracle_combined.bqn"
    cat "$ROOT/research/premidoral/bqn/spiral.bqn" \
        "$INT/scbl_spiral_body.bqn" >"$BUILD_DIR/scbl_spiral_combined.bqn"
    if "$BQN_BIN" "$BUILD_DIR/scbl_sigmamin_combined.bqn" >"$BUILD_DIR/bqn-sigmamin.txt" 2>"$BUILD_DIR/bqn-sigmamin.err" && \
       "$BQN_BIN" "$BUILD_DIR/scbl_sigmaoracle_combined.bqn" >"$BUILD_DIR/bqn-oracle.txt" 2>"$BUILD_DIR/bqn-oracle.err" && \
       "$BQN_BIN" "$BUILD_DIR/scbl_spiral_combined.bqn" >"$BUILD_DIR/bqn-spiral.txt" 2>"$BUILD_DIR/bqn-spiral.err"; then
        cat "$BUILD_DIR/bqn-sigmamin.txt" "$BUILD_DIR/bqn-oracle.txt" "$BUILD_DIR/bqn-spiral.txt" >"$BUILD_DIR/bqn-values.txt"
        echo "ok: bqn sigmamin + oracle + spiral"
    else
        echo "FAIL: bqn sigmamin/oracle/spiral (see $BUILD_DIR/bqn-*.err)"
        head -20 "$BUILD_DIR/bqn-sigmamin.err" "$BUILD_DIR/bqn-oracle.err" "$BUILD_DIR/bqn-spiral.err"
        FAIL=1
    fi
else
    echo "FAIL: bqn binary not found at $BQN_BIN (set BQN_BIN)"
    FAIL=1
fi

# 6. The connected pipeline driver.
if [ $FAIL -eq 0 ]; then
    "$BUILD_DIR/scbl_pipeline" "$ROOT" "$BUILD_DIR" \
        "$BUILD_DIR/lab_c.out" "$BUILD_DIR/lab_cpp.out" "$BUILD_DIR/bqn-values.txt"
    rc=$?
    if [ $rc -ne 0 ]; then
        echo "FAIL: scbl_pipeline exit $rc"
        FAIL=1
    fi
else
    echo "FAIL: build stage failed, pipeline driver not run"
fi

if [ $FAIL -eq 0 ]; then
    echo "PIPELINE RUNNER PASS"
    exit 0
else
    echo "PIPELINE RUNNER FAIL"
    exit 1
fi
