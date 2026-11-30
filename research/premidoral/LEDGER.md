# Multiplicity Functor Spine — Holographic Proof-Debt Ledger (PM-001..PM-064)

Bel esprit D'accord Trust / SnapKitty Research Lab
Copyright (C) 2026 Bel esprit D'accord Trust / SnapKitty Collective.
License: GNU Affero General Public License v3 or later.

## Accounting substrate

This ledger mirrors the sovereign-finance holographic ledger
(research/red-functor/sovereign-finance/coq/HolographicLedger.v): every
obligation is a (proposition, settled?) pair, and

  Opened = Settled + Outstanding

is a conservation law on COUNTS, not on proof validity. A therom is
SETTLED only when the Evidence column names an actual proof artifact
(a kernel-checked file, a verified computation, or a cited classical
theorem). A numerical example never settles a therom. A contradicted
therom is SETTLED-as-contradicted when the counterexample is recorded;
it is not "proved".

This is a SEPARATE ledger from the RED and sovereign-finance
obligations. It does not merge with them.

## Conservation

Opened: 64. Settled: 27. Outstanding: 37.

Settled = 13 ESTABLISHED + 14 ARCHITECTURAL DEFINITION.
Outstanding = 18 CONDITIONAL + 8 CONJECTURAL + 9 CONTRADICTED + 2 OPEN.

Note: the 9 CONTRADICTED theroms are outstanding as PROOF obligations
(their corrected forms are not yet proved); their counterexamples are
recorded in CLASSIFICATION.md, so the contradiction itself is
established. The 14 ARCHITECTURAL DEFINITION theroms are settled
because a definition is discharged by being stated, not by being
proved.

## Register

Columns: ID | Class | Formal proposition (short) | Assumptions | Depends on | Evidence | Counterexample | Status | Source artifact

| ID | Class | Formal proposition | Assumptions | Depends | Evidence | Counterexample | Status | Source |
|----|-------|--------------------|-------------|---------|----------|----------------|--------|--------|
| PM-001 | ARCHITECTURAL DEFINITION | prime object: P not-cong A (x) B, A,B != 1 | monoidal category C_N | — | definition | — | SETTLED | REGISTER.md |
| PM-002 | ESTABLISHED | M: N -> finitely-supported (e_p); N = prod p^{e_p}; faithful, full, essentially surjective, monoidal | fundamental theorem of arithmetic | PM-001 | coq/Premidoral.v (peval_add, peval_factor, vdivides_peval, vdivides_refl); lean/Premidoral.lean (mult_add, mult_reconstruct, div_iff_le, mult_pow); isabelle/Premidoral.thy (mult_add, mult_reconstruct, div_iff_subset, mult_pow) | — | SETTLED | coq/Premidoral.v, lean/Premidoral.lean, isabelle/Premidoral.thy |
| PM-003 | ESTABLISHED | N\|M iff e_p(N) <= e_p(M) for all p | FTA | PM-002 | coq/Premidoral.v (vdivides_peval, vdivides_refl); lean/Premidoral.lean (div_iff_le); isabelle/Premidoral.thy (div_iff_subset) | — | SETTLED | coq/Premidoral.v, lean/Premidoral.lean, isabelle/Premidoral.thy |
| PM-004 | ESTABLISHED | M(N*M) = M(N)+M(M); inverse reconstructs N | FTA | PM-002 | coq/Premidoral.v (peval_add, peval_factor); lean/Premidoral.lean (mult_add, mult_reconstruct, mult_pow); isabelle/Premidoral.thy (mult_add, mult_reconstruct, mult_pow) | — | SETTLED | coq/Premidoral.v, lean/Premidoral.lean, isabelle/Premidoral.thy |
| PM-005 | ESTABLISHED | gcd(N,M)=1 iff disjoint support | FTA | PM-002 | lean/Premidoral.lean (coprime_disjoint); coq/Premidoral.v (disjoint, coprime_eval — definitions) | — | SETTLED | lean/Premidoral.lean, coq/Premidoral.v |
| PM-006 | ESTABLISHED | M(1) = 0 vector | FTA | PM-002 | coq/Premidoral.v (peval_nil); lean/Premidoral.lean (mult_one); isabelle/Premidoral.thy (mult_one) | — | SETTLED | coq/Premidoral.v, lean/Premidoral.lean, isabelle/Premidoral.thy |
| PM-007 | ARCHITECTURAL DEFINITION | discrete topology on prime spectrum | — | PM-001 | definition | — | SETTLED | REGISTER.md |
| PM-008 | CONTRADICTED | (false as stated) | — | PM-002 | — | C8: depolarizing channel; non-unique factorisation | OUTSTANDING (corrected form unproved) | CLASSIFICATION.md |
| PM-009 | CONDITIONAL | prime knots decompose uniquely (Schubert); analogy to primes | Schubert prime decomposition | PM-001 | classical: Schubert (1949) | — | OUTSTANDING | — |
| PM-010 | CONDITIONAL | connected sum is the knot monoid operation | knot monoid | PM-009 | classical: connected-sum monoid | — | OUTSTANDING | — |
| PM-011 | ARCHITECTURAL DEFINITION | K_i^{# e_i} notation | — | PM-009 | definition | — | SETTLED | REGISTER.md |
| PM-012 | ESTABLISHED | V(K1#K2)=V(K1)V(K2) | Jones polynomial | PM-010 | classical: Jones (1985) | — | SETTLED | CLASSIFICATION.md |
| PM-013 | ESTABLISHED | Reidemeister moves preserve knot type | Reidemeister theorem | PM-009 | classical: Reidemeister (1927) | — | SETTLED | CLASSIFICATION.md |
| PM-014 | CONJECTURAL | S_top prop sum e_i | definition of S_top | PM-002 | — | — | OUTSTANDING | — |
| PM-015 | CONTRADICTED | (false as stated) | — | — | — | C15: B_n infinite, S_n finite, kernel P_n | OUTSTANDING (corrected form unproved) | CLASSIFICATION.md |
| PM-016 | CONDITIONAL | sector change needs non-multiplicity-preserving map | [U,Q]=0 | PM-032 | — | — | OUTSTANDING | — |
| PM-017 | ESTABLISHED | H_N cong (x) H_{p_i}^{ (x) e_i} | CRT / dimension factorisation | PM-002 | coq/Premidoral.v (peval_factor); lean/Premidoral.lean (mult_reconstruct, mult_pow); isabelle/Premidoral.thy (mult_reconstruct, mult_pow) — the Hilbert-space isomorphism itself is the classical CRT/dimension consequence, not separately machine-checked | — | SETTLED | coq/Premidoral.v, lean/Premidoral.lean, isabelle/Premidoral.thy |
| PM-018 | ESTABLISHED | QFT over Z_N = CRT product of prime-power QFTs | CRT | PM-017 | classical: CRT QFT decomposition | — | SETTLED | CLASSIFICATION.md |
| PM-019 | CONDITIONAL | Shor computes M^{-1} | Shor's algorithm | PM-002 | classical: Shor (1994) for factorisation; optimality unproved | — | OUTSTANDING | — |
| PM-020 | CONTRADICTED | (false as stated) | — | PM-017 | — | C20: d1=6,d2=10, S=log 6 > log 2 | OUTSTANDING (corrected form: S<=log min(d1,d2)) | CLASSIFICATION.md |
| PM-021 | CONJECTURAL | simulating M is polynomial in spectrum dimension | — | PM-002 | — | — | OUTSTANDING | — |
| PM-022 | CONDITIONAL | parity checks detect odd-weight errors | stabilizer code | PM-002 | — | parity misses even changes | OUTSTANDING | — |
| PM-023 | CONJECTURAL | phase crystallisation locks exponents | architecture model | PM-026 | — | — | OUTSTANDING | — |
| PM-024 | OPEN | reverse quantum walk localises on prime roots, Lean-verified | Lean 4 recurrence limits | PM-002 | — | — | OUTSTANDING | — |
| PM-025 | ARCHITECTURAL DEFINITION | primes map to frequencies omega_i | — | PM-001 | definition | — | SETTLED | REGISTER.md |
| PM-026 | ARCHITECTURAL DEFINITION | e_i = occupation number n_i | — | PM-025 | definition | — | SETTLED | REGISTER.md |
| PM-027 | ESTABLISHED | E_N = sum e_i ln p_i = ln N | H = sum ln(p) n_p | PM-026 | lean/Premidoral.lean (energy_eq_log); bqn/spiral.bqn (E multiplicativity); c/premidoral.c (pm_energy) | — | SETTLED | lean/Premidoral.lean, bqn/spiral.bqn, c/premidoral.c |
| PM-028 | CONDITIONAL | transition entropy <= Hamming distance | transition model | PM-002 | — | — | OUTSTANDING | — |
| PM-029 | CONDITIONAL | outer-product memory conserves sum e_i | BURT-IMMA dynamics | PM-026 | — | — | OUTSTANDING | — |
| PM-030 | CONDITIONAL | ASP invariants govern Fock transitions | ASP encoding | PM-026 | — | — | OUTSTANDING | — |
| PM-031 | CONDITIONAL | equilibrium iff U stabilises occupations | — | PM-026 | — | — | OUTSTANDING | — |
| PM-032 | CONTRADICTED | (false as stated) | — | PM-026 | — | C32: beam-splitter / swap unitary | OUTSTANDING (corrected form [U,Q]=0, implemented in c/premidoral.c) | CLASSIFICATION.md, c/premidoral.c |
| PM-033 | ARCHITECTURAL DEFINITION | layers l in {0..63}, P_l = {p <= p_{2^l}} | — | — | definition | — | SETTLED | REGISTER.md |
| PM-034 | CONDITIONAL | embedding commutes with M (restricted) | admissibility: e_i <= 2^{63-(l+1)} | PM-033, PM-036 | coq/Premidoral.v (embed_admissible); c/premidoral.c (pm_embed, pm_admissible); bqn/spiral.bqn (Admissible, Embed) | cutoff decreases with l | OUTSTANDING | coq/Premidoral.v, c/premidoral.c, bqn/spiral.bqn |
| PM-035 | ARCHITECTURAL DEFINITION | distinct layers orthogonal | — | PM-033 | definition | — | SETTLED | REGISTER.md |
| PM-036 | ARCHITECTURAL DEFINITION | e_i <= 2^{63-l} | — | PM-033 | definition | — | SETTLED | REGISTER.md |
| PM-037 | CONJECTURAL | boundary reconstructs bulk uniquely | bulk-boundary map | PM-033 | — | — | OUTSTANDING | — |
| PM-038 | CONTRADICTED | (false as stated) | — | — | — | C38: pure entangled state, S(rho_l) > S(rho_{l+1}) | OUTSTANDING (corrected form needs Markov assumption) | CLASSIFICATION.md |
| PM-039 | CONTRADICTED | (false as stated) | — | — | — | C39: Z-type errors commute with S_64; even changes invisible | OUTSTANDING (corrected form: detects odd X-type only) | CLASSIFICATION.md |
| PM-040 | ARCHITECTURAL DEFINITION | theta_l = 2*pi / p_{2^l} | — | PM-033 | definition | — | SETTLED | REGISTER.md |
| PM-041 | ESTABLISHED | fusion preserves L1 norm | fusion = concatenation | PM-002 | coq/Premidoral.v (fusion_l1); c/premidoral.c (pm_fuse, pm_total_occ); bqn/spiral.bqn (Fuse, TotalOcc) | — | SETTLED | coq/Premidoral.v, c/premidoral.c, bqn/spiral.bqn |
| PM-042 | CONJECTURAL | d_l = ceil(log2(64-l)) + 3 protects layer l | noise model | PM-033 | — | no noise model | OUTSTANDING | — |
| PM-043 | ARCHITECTURAL DEFINITION | ANU bits at even layers only | — | PM-033 | definition | — | SETTLED | REGISTER.md |
| PM-044 | OPEN | reverse walk terminates in O(l) steps, Lean-certified | Lean 4 | PM-024 | — | — | OUTSTANDING | — |
| PM-045 | ARCHITECTURAL DEFINITION | primes beyond p_{2^63} inert | — | PM-033 | definition | — | SETTLED | REGISTER.md |
| PM-046 | CONDITIONAL | sector projection is CPTP | orthogonal sector decomposition | PM-009 | — | — | OUTSTANDING | — |
| PM-047 | ESTABLISHED | E_tot = sum of layer energies | — | PM-027, PM-033 | c/premidoral.c (pm_energy); bqn/spiral.bqn (Energy) | — | SETTLED | c/premidoral.c, bqn/spiral.bqn |
| PM-048 | CONJECTURAL | boundary correlators determine bulk up to gauge | — | PM-037 | — | — | OUTSTANDING | — |
| PM-049 | CONTRADICTED | (false as stated) | — | — | — | C49: no locality model; generic state maximally entangled | OUTSTANDING (corrected form needs local gapped Hamiltonian) | CLASSIFICATION.md |
| PM-050 | CONTRADICTED | (false as stated) | — | PM-041 | — | C50: fusion changes the alternating sum by 2b-2c | OUTSTANDING (corrected form: plain sum is invariant, PM-041) | CLASSIFICATION.md |
| PM-051 | CONJECTURAL | complexity O(64 * pi(2^63)) | circuit construction | PM-033 | — | pi(2^63) ~ 2e17, formal only | OUTSTANDING | — |
| PM-052 | CONDITIONAL | logical X,Z commute with stabilizer iff support multiple of p_{2^l} | code construction | PM-033 | — | — | OUTSTANDING | — |
| PM-053 | CONDITIONAL | ANU injection commutes with M for l' > l | layer-local injection | PM-043 | — | — | OUTSTANDING | — |
| PM-054 | ARCHITECTURAL DEFINITION | no morphism increases layer index beyond 63 | — | PM-033 | definition | — | SETTLED | REGISTER.md |
| PM-055 | ESTABLISHED | union of P_l contains every prime <= p_{2^63} | P_63 by definition | PM-033 | c/premidoral.c (pm_layer_valid, pm_cutoff) — spectrum completeness is definitional (P_63 by construction); the C functions verify layer validity and the cutoff values | — | SETTLED | c/premidoral.c |
| PM-056 | ARCHITECTURAL DEFINITION | odd layers gauge-fixed (lowest mode phase 0) | — | PM-033 | definition | — | SETTLED | REGISTER.md |
| PM-057 | ARCHITECTURAL DEFINITION | dictionary: e_i^{(l)} -> Delta = e_i^{(l)} ln p_i^{(l)} | — | PM-033 | definition | — | SETTLED | REGISTER.md |
| PM-058 | CONJECTURAL | teleportation success 1 - O(2^{-l}) | Bell measurement protocol | PM-034 | — | — | OUTSTANDING | — |
| PM-059 | CONDITIONAL | equilibrium iff e_i/e_j = ln p_j / ln p_i | variational principle | PM-027 | — | — | OUTSTANDING | — |
| PM-060 | CONDITIONAL | decoherence <= T * 64 * epsilon_ANU | noise model, epsilon_ANU defined | PM-043 | — | — | OUTSTANDING | — |
| PM-061 | CONDITIONAL | Tr(M_64) = prod Tr(M_l) | trace defined, tensor decomposition | PM-002 | — | — | OUTSTANDING | — |
| PM-062 | CONDITIONAL | M_total^{(64)} = sum M_total^{(l)} | corrected PM-032 | PM-032 | — | — | OUTSTANDING | — |
| PM-063 | CONTRADICTED | (false as stated) | — | PM-037 | — | C63: boundary-preserving dephasing in bulk | OUTSTANDING (corrected form: unitarity is a property of the bulk map) | CLASSIFICATION.md |
| PM-064 | CONDITIONAL | closure + faithfulness of M_64 | generators inside spine | PM-002, PM-033 | faithfulness via PM-002 | — | OUTSTANDING | — |

## Admission conditions

A therom moves from OUTSTANDING to SETTLED only when:

1. ESTABLISHED: a kernel-checked proof (Coq/Lean/Isabelle) or a cited
   classical theorem with an exact reference is recorded in the
   Evidence column, and the artifact digest is in SHA256SUMS.
2. ARCHITECTURAL DEFINITION: the definition is stated in the register.
   (Already satisfied for all 14.)
3. CONDITIONAL / CONJECTURAL / OPEN: the missing assumption or proof
   is supplied and the Evidence column is updated; the class is then
   re-assessed, never silently re-labelled.
4. CONTRADICTED: the corrected form is proved, and the original is
   kept as contradicted in the register. A counterexample alone does
   not settle the therom; it settles the contradiction.

No therom is settled by a numerical example. No therom is settled by
an unexecuted claim.
