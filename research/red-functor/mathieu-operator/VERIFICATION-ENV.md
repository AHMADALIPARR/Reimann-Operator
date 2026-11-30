# External verification environment

Mathematical derivation, symbolic cross-check, numerical simulation and mechanically checked formal proof are distinct.

## Why3 / WhyML
- Official Why3 Docker images or the `why3` package from the OCaml opam repository.
- Recommended: `docker run -it --rm why3org/why3:latest` (or the current official tag).
- Prover dependencies: Alt-Ergo, CVC4/CVC5, Z3 (installable inside the same container).

## ngspice
- Official ngspice source or the `ngspice` package in Debian/Ubuntu.
- Recommended: `docker run -it --rm ngspice/ngspice:latest` (community images) or a minimal Debian container with `apt-get install ngspice`.

## PHP evidence ledger
- Any PHP ≥ 7.4 CLI with the hash extension (standard).
- No external composer packages required.

These environments are identified for independent reproduction. They are not installed in the current sandbox.  
No proof debt is decremented by their mere existence.
