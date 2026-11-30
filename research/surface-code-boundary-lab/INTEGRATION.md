# Existing System Integration

Upstream pin: 5d3fc77a17b11022eaf7e820bb67afa2b9275725  
Remote head: 938b9103ce300c167f23c2175281b40eb86300b2

## Kernels (unchanged)

- Raw Q statevector: `q/qsim.q`
- Raw QSL: `q/qsl.q`
- CUDA-Q: `src/cudaq/repetition_syndrome.cpp`, `src/cudaq/surface_utils.cpp`
- Q#: `src/qsharp/Main.qs`, `src/qsharp/Utilities.qs`
- Quipper: `src/quipper/repetition_syndrome.hs`
- Rust: `src/rust/src/main.rs`
- Fortran 90, Forth, C, C++, MLIR

All implement the same distance-3 rotated surface-code stabilizer extraction (9 data qubits, weight-4 bulk faces, weight-2 boundary checks).

## Integration adapter

`q/integrate.q` loads the existing Q modules and runs the numerical checks already present in those files. No new operators, no new mathematics.

## Verification

```sh
make verify-q
```

Python and HTML remain stripped. No architectural changes.
