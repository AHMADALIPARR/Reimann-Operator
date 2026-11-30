# PQTWIN reference harness

Local defensive prototype for dual-signature computational admission. Build: `make check` with OpenSSL 3.5+ development headers, pkg-config and a C11 compiler. `receipt.txt` records a local successful run.

The program creates ephemeral ML-DSA-65 and SLH-DSA-SHA2-192s keys, signs the same fixed-width manifest, verifies both signatures and binds a synthetic artifact's SHA-256 digest, epoch, sequence, previous manifest digest and QRA state. It compares native and NAND admission across 48 input cases and checks rejection of altered signatures, artifact data, denied Boolean inputs and replay.

Scope limitations: synthetic artifact is not an ELF; VM verdict is a test input, not a real VM output. There is no DMZ networking, hardware enclave, persistent state, trusted key enrollment, production parser, clock validity interval, HAWK backend or quantum simulation. The Boolean cases validate the finite reference model, not the cryptographic security of the signature algorithms. `admission.smt2` specifies three policy checks expected to be UNSAT, but no SMT solver was available in this runtime, so those checks are not claimed as run. Source only; no keys or binaries distributed.

The next integration must consume actual ELF/VM and calculator results, use a trusted verification key store, bind evidence to its verified inputs and use atomic durable state updates. A simulated isolation boundary is not hardware attestation. Keep experimental algorithm research separate from the production admission policy.
