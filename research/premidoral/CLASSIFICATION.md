# Multiplicity Functor Spine — Classification of the 64 Theroms

Bel esprit D'accord Trust / SnapKitty Research Lab
Copyright (C) 2026 Bel esprit D'accord Trust / SnapKitty Collective.
License: GNU Affero General Public License v3 or later.

## Method

Each therom is classified separately from the immutable REGISTER.md, which
is never edited. The original claim is preserved verbatim there; this file
assesses it. Classes:

- ESTABLISHED — proved from the fundamental theorem of arithmetic, standard
  category theory, or a classical named result; a machine-checked proof or a
  cited classical theorem backs it.
- ARCHITECTURAL DEFINITION — a definition, stipulation, or construction. It
  is not a claim to be proved; it is adopted. Its content is the definition
  itself.
- CONDITIONAL — true under explicitly stated assumptions (named here). The
  original statement as written omits them.
- CONJECTURAL — a claim with no proof and no counterexample yet; the
  statement is a hypothesis, not a result.
- CONTRADICTED — false as stated. An explicit counterexample or a proof of
  falsehood is given. The corrected form, where one exists, is stated.
- OPEN — the claim depends on work not yet done (e.g. a Lean certification
  that does not exist).

Counts: ESTABLISHED 13, ARCHITECTURAL DEFINITION 14, CONDITIONAL 18,
CONJECTURAL 8, CONTRADICTED 9, OPEN 2. Total 64.

## Classification table

| ID | Class | One-line reason |
|----|-------|-----------------|
| PM-001 | ARCHITECTURAL DEFINITION | Defines "prime object" in a monoidal category. |
| PM-002 | ESTABLISHED | Fundamental theorem of arithmetic; monoid iso (N*,x) = (+) finitely-supported vectors. |
| PM-003 | ESTABLISHED | N\|M iff e_i(N) <= e_i(M) for all i; standard. |
| PM-004 | ESTABLISHED | The monoid isomorphism, not an adjunction in the strict sense; the underlying fact is the FTA. |
| PM-005 | ESTABLISHED | gcd(N,M)=1 iff disjoint support; definitional given the inner product. |
| PM-006 | ESTABLISHED | 1 maps to the zero vector; definitional. |
| PM-007 | ARCHITECTURAL DEFINITION | Defines the discrete topology on the prime spectrum. |
| PM-008 | CONTRADICTED | CPTP maps do not factor uniquely into prime-addition/subtraction morphisms. See C8. |
| PM-009 | CONDITIONAL | Prime-knot unique decomposition is classical (Schubert); "homologous under M" is an analogy, not a functor. |
| PM-010 | CONDITIONAL | Connected sum is the knot monoid operation; the parallel to tensor product is structural, not a functor. |
| PM-011 | ARCHITECTURAL DEFINITION | Notation/defines K_i^{# e_i}. |
| PM-012 | ESTABLISHED | Classical: V(K1#K2)=V(K1)V(K2) for the Jones polynomial. |
| PM-013 | ESTABLISHED | Reidemeister moves preserve knot type, hence every knot invariant. |
| PM-014 | CONJECTURAL | No established definition of S_top scaling linearly with ||e||_1 is given or cited. |
| PM-015 | CONTRADICTED | Permutations give S_n, not a faithful B_n representation. B_n is infinite; S_n is finite. See C15. |
| PM-016 | CONDITIONAL | Holds for multiplicity-preserving unitaries; inherits the corrected PM-032 ([U,Q]=0). |
| PM-017 | ESTABLISHED | CRT / prime factorisation of dimension; vector-space isomorphism. |
| PM-018 | ESTABLISHED | CRT decomposition of the QFT over Z_N into prime-power QFTs. Note: prime powers, not prime fields. |
| PM-019 | CONDITIONAL | Shor's algorithm does compute factorisation (M^{-1}); "optimal" is unproved. |
| PM-020 | CONTRADICTED | Entanglement is bounded by log(min(d1,d2)), not by gcd(d1,d2). See C20. |
| PM-021 | CONJECTURAL | No complexity proof; "polynomially with the dimension of the prime spectrum" is unquantified. |
| PM-022 | CONDITIONAL | Parity checks detect odd-weight errors only; "kernel of M" overstates the construction. |
| PM-023 | CONJECTURAL | No model of the "deterministic execution state machine" or its noise is given. |
| PM-024 | OPEN | The Lean 4 verified recurrence limits do not exist yet. |
| PM-025 | ARCHITECTURAL DEFINITION | Defines the QMHES model: primes map to frequencies omega_i. |
| PM-026 | ARCHITECTURAL DEFINITION | Defines the Fock identification e_i = occupation number. |
| PM-027 | ESTABLISHED | E_N = sum e_i ln p_i = ln N, definitional given H = sum ln(p) n_p. |
| PM-028 | CONDITIONAL | Needs the transition model specified; Hamming bound is a claim about that model. |
| PM-029 | CONDITIONAL | Depends on the BURT-IMMA architecture's actual dynamics; not proved here. |
| PM-030 | CONDITIONAL | A design constraint (ASP invariants imposed), not a theorem. |
| PM-031 | CONDITIONAL | Equilibrium condition as stated is a condition on U, essentially definitional. |
| PM-032 | CONTRADICTED | Arbitrary unitaries do NOT preserve multiplicity. The correct condition is [U,Q]=0. See C32. |
| PM-033 | ARCHITECTURAL DEFINITION | Defines the layer indexing and truncated spectra. |
| PM-034 | CONDITIONAL | Zero-padding commutes with M, but only states satisfying the target layer's cutoff embed unchanged. See Part IV note. |
| PM-035 | ARCHITECTURAL DEFINITION | Stipulates the QMHES inner product (distinct layers orthogonal). |
| PM-036 | ARCHITECTURAL DEFINITION | Stipulates the occupation cutoff e_i <= 2^{63-l}. |
| PM-037 | CONJECTURAL | Holographic reconstruction is a hypothesis, not a theorem; no bulk-boundary map is constructed. |
| PM-038 | CONTRADICTED | Reduced-state entropy is not monotone in layer index in general. See C38. |
| PM-039 | CONTRADICTED | A Z-type stabilizer detects only errors anticommuting with it, not "any deviation". See C39. |
| PM-040 | ARCHITECTURAL DEFINITION | Defines the controlled-phase gate angle theta_l = 2*pi / p_{2^l}. |
| PM-041 | ESTABLISHED | Fusion as concatenation preserves the L1 norm; definitional. |
| PM-042 | CONJECTURAL | A fault-tolerance formula with no noise model; the protection claim is unproved. |
| PM-043 | ARCHITECTURAL DEFINITION | Stipulates the ANU injection procedure (even layers only). |
| PM-044 | OPEN | The Lean 4 certification does not exist yet. |
| PM-045 | ARCHITECTURAL DEFINITION | Stipulates the adelic truncation at layer 63. |
| PM-046 | CONDITIONAL | A sector projection is CPTP only if the sectors form an orthogonal direct sum. |
| PM-047 | ESTABLISHED | E_tot = sum of layer energies; definitional. |
| PM-048 | CONJECTURAL | Uniqueness from boundary correlators is not established; see PM-037. |
| PM-049 | CONTRADICTED | Entanglement decay needs a locality model; none is given. See C49. |
| PM-050 | CONTRADICTED | The alternating sum is NOT invariant under fusion. See C50. |
| PM-051 | CONJECTURAL | No circuit construction; pi(2^63) ~ 2e17 makes the scaling formal, not measured. |
| PM-052 | CONDITIONAL | A property of a specific stabilizer-code construction, not proved here. |
| PM-053 | CONDITIONAL | Depends on the injection being layer-local and multiplicity-preserving above l. |
| PM-054 | ARCHITECTURAL DEFINITION | Defines the depth-cutoff projection rule. |
| PM-055 | ESTABLISHED | P_63 = {p <= p_{2^63}} by definition, so the union is complete for that range. |
| PM-056 | ARCHITECTURAL DEFINITION | Defines the odd-layer gauge fixing. |
| PM-057 | ARCHITECTURAL DEFINITION | Defines the bulk-boundary dictionary map. |
| PM-058 | CONJECTURAL | No teleportation protocol or success-probability proof is given. |
| PM-059 | CONDITIONAL | The equilibrium condition follows from a specific variational principle, not proved here. |
| PM-060 | CONDITIONAL | A union-bound form; needs epsilon_ANU defined and a noise model. |
| PM-061 | CONDITIONAL | Trace factorisation needs the spine functor's trace defined and the decomposition to be a tensor product. |
| PM-062 | CONDITIONAL | Holds as a definition (a sum); the invariance content inherits the corrected PM-032. |
| PM-063 | CONTRADICTED | Boundary-preserving evolutions need not be unitary on the bulk. See C63. |
| PM-064 | CONDITIONAL | Closure holds if the generators are all inside the spine by construction; faithfulness of M is established (PM-002). |

## Counterexamples (contradicted theroms)

### C8 — CPTP maps do not factor uniquely (PM-008)

A CPTP map is any completely positive trace-preserving linear map. Most
CPTP maps are not "multiplicity morphisms" at all: the completely
depolarizing channel maps every state to the maximally mixed state,
mixing all multiplicity sectors, and it is not a product of
prime-addition or prime-subtraction morphisms. Even among
multiplicity-preserving CPTP maps the factorisation is not unique: the
identity map factors trivially and also as an addition followed by the
inverse subtraction. Hence "any CPTP map ... can be uniquely factored"
is false. Corrected form: multiplicity-preserving CPTP maps that are
diagonal in the occupation basis factor (non-uniquely) into prime
raising/lowering operations.

### C15 — Permutations do not faithfully represent the braid group (PM-015)

The braid group B_n is infinite for n >= 2: the full twist has infinite
order. The symmetric group S_n (permutations of n strands) is finite
(order n!). Any homomorphism B_n -> S_n that sends a crossing to a
transposition has the pure braid group P_n in its kernel, so it cannot
be faithful. In particular the map "strand crossings correspond to
permutations of prime exponents" records only the permutation induced
by the braid, losing all braiding information. Corrected form: prime
exponents index the permutation representation B_n -> S_n, which is
surjective but has kernel P_n; a faithful representation needs the
full braid relations, not permutations alone.

### C20 — Entanglement is not bounded by the GCD (PM-020)

For a bipartite pure state on H_{d1} (x) H_{d2}, the entanglement
entropy satisfies S <= log(min(d1, d2)). Take d1 = 6, d2 = 10.
gcd(6, 10) = 2, so the claimed bound would be S <= 2 (in whatever units
the GCD is read). But the maximally entangled state across the
6-dimensional factor has S = log 6 ~ 1.79 nats ~ 2.58 bits, exceeding
log 2 = 1 bit and exceeding any reading of "bounded by 2" once units
are fixed. The bound is also dimensionally incoherent: entropy is
measured in bits/nats, the GCD is a dimensionless integer. Corrected
form: S <= log(min(d1, d2)).

### C32 — Arbitrary unitaries do not preserve multiplicity (PM-032)

Let |N> be the occupation state for N = 2 (one particle in mode 2) and
|M> the state for M = 3. The unitary U that swaps |2> and |3> is a
perfectly good unitary, but it maps a state of total multiplicity 1 to
another state of total multiplicity 1 — that preserves the total, so
take instead U that maps |2> to (|2> + |4>)/sqrt(2). The state |4>
has multiplicity vector (2, 0, ...) (two particles in mode 2), so U
changes the occupation distribution and the total particle number is
not conserved in the eigenbasis sense; the expectation of Q changes.
More directly: a beam-splitter unitary on two prime modes maps
|1, 0> to (|1, 0> + |0, 1>)/sqrt(2), changing which primes are
occupied. Hence "conserved under all strictly unitary evolutions" is
false. Corrected form: multiplicity is conserved iff [U, Q] = 0, i.e.
iff U commutes with the total occupation operator. This is the
condition the mission requires and the one implemented in the code.

### C38 — Reduced-state entropy is not monotone in layer index (PM-038)

Let rho_{l+1} be a pure entangled state on layers 0..l+1 with
S(rho_{l+1}) = 0, and let rho_l = Tr_{l+1}(rho_{l+1}) be its reduction
to layers 0..l. For a pure entangled state S(rho_l) > 0. Hence
S(rho_l) > S(rho_{l+1}), violating S(rho_l) <= S(rho_{l+1}). The
monotonicity would require an additional structure (e.g. the layers
form a quantum Markov chain under partial trace with a specific
recovery map). No such structure is given. Corrected form: monotonicity
holds under a stated Markov / data-processing assumption, not in
general.

### C39 — A Z-type stabilizer does not detect any deviation (PM-039)

S_64 = prod Z_l is a Z-type (diagonal) operator. It detects an error E
iff E anticommutes with S_64, i.e. iff E is X-type (or Y-type) on an
odd number of layers. A Z-type error commutes with S_64 and is
invisible to it. An even occupation change (e.g. adding 2 to one
mode) preserves parity and is invisible to a parity check. Hence
"detects any deviation" is false. Corrected form: S_64 detects exactly
the odd-weight X-type deviations; it does not detect Z-type errors or
even occupation changes.

### C49 — Entanglement decay needs a locality model (PM-049)

The claim that entanglement between layers l and l+k decays as
O(2^{-k}) is an area-law / Lieb-Robinson type statement. It holds for
ground states of gapped local Hamiltonians (or for states with a
finite correlation length). No Hamiltonian, gap, or locality structure
is given for the spine, so the decay is asserted without the model
that would imply it. A generic state on the spine can be maximally
entangled across distant layers. Corrected form: under a local gapped
Hamiltonian with Lieb-Robinson velocity v, the decay holds; without
that model the bound is unproved.

### C50 — The alternating sum is not invariant under fusion (PM-050)

Let layers 0 and 1 have L1 norms a and b, and layer 2 have norm c.
Before fusion: I = a - b + c - ... . Fuse layers 0 and 1 into a single
layer of norm a + b. After fusion the alternating sum (re-indexed from
the fused layer) is (a + b) - c + ... . The difference is
2b - 2c + ... , which is nonzero in general (e.g. a = 1, b = 1, c = 0
gives I = 0 before and I = 2 after). Hence I_64 is not invariant
under layer fusion. Corrected form: the plain sum sum_l ||e^{(l)}||_1
is invariant under fusion (PM-041); the alternating sum is not.

### C63 — Boundary-preserving evolutions need not be unitary on the bulk (PM-063)

A map that acts as the identity on the boundary data at layer 63 but
dissipates (e.g. a dephasing channel) in the bulk preserves the
boundary data and is not unitary on the bulk. More generally, a CPTP
map can preserve a given set of boundary correlators while being
non-unitary on the bulk degrees of freedom. Hence "all physical
evolutions that preserve the boundary data are unitary on the bulk"
is false. Corrected form: unitarity on the bulk requires the evolution
to be unitary as a map on the full bulk Hilbert space, not merely
boundary-preserving.

## Part IV note — embedding vs. occupation cutoff (PM-034)

The zero-padding embedding iota_l is faithful on multiplicity vectors
and commutes with M by construction. The subtlety is the occupation
cutoff of PM-036: layer l allows e_i <= 2^{63-l}, and the cutoff
DECREASES with l. A state at layer l with occupation near 2^{63-l}
does not satisfy the cutoff at layer l+1 (2^{63-l-1}). Hence the
admissible embedding is the RESTRICTED embedding: only states with
e_i <= 2^{63-(l+1)} embed unchanged. The implementation
(c/premidoral.c, bqn/layers.bqn) enforces this by returning an
admissibility flag; it does not silently truncate. This is the
resolution the mission requires, and it is the reason PM-034 is
CONDITIONAL rather than ESTABLISHED.
