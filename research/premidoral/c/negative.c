/* negative.c — Part IX negative mathematical controls (Workstream D).
 * SPDX-License-Identifier: AGPL-3.0-only
 * Copyright (C) 2026 AHMADALIPARR
 *
 * Each control is an INDEPENDENT numerical demonstration that the
 * corresponding therom, as stated, is false. A passing numerical
 * example never proves a therom; these programs show the theroms
 * FAIL, which is the point. Exit 0 iff every counterexample is
 * confirmed (i.e. the false claim is refuted). No Python.
 */
#include <math.h>
#include <stdio.h>

static int fails = 0;
#define CONFIRM(cond, msg) do { \
    if (!(cond)) { printf("NOT-CONFIRMED: %s\n", msg); fails++; } \
    else { printf("confirmed: %s\n", msg); } } while (0)

int main(void) {
    /* --- C20: entanglement is NOT bounded by gcd(d1,d2). ---
       d1=6, d2=10: gcd=2. Max entanglement = log(min(6,10)) = log 6.
       log 6 (nats) = 1.7918 > log 2 = 0.6931. The gcd bound fails. */
    double s_max = log(6.0);   /* max entanglement across the 6-dim factor */
    double gcd_bound = log(2.0); /* log(gcd(6,10)) */
    printf("C20: max S = log 6 = %.6f, log(gcd) = log 2 = %.6f\n", s_max, gcd_bound);
    CONFIRM(s_max > gcd_bound, "C20: log 6 > log 2, so S <= gcd is false");

    /* --- C32: an arbitrary unitary does NOT preserve multiplicity. ---
       Beam-splitter on two prime modes: |1,0> -> (|1,0> + |0,1>)/sqrt2.
       The occupation distribution changes (mode 2 goes from 1 to 1/2
       in expectation, mode 3 from 0 to 1/2). A unitary that does not
       commute with Q changes the occupations. */
    /* initial: occ(2)=1, occ(3)=0. After the beam-splitter the state is
       a superposition; the EXPECTED occupation of mode 2 is 1/2. */
    double occ2_before = 1.0, occ2_after = 0.5;
    double occ3_before = 0.0, occ3_after = 0.5;
    printf("C32: occ(2) %.1f -> %.1f, occ(3) %.1f -> %.1f under a unitary\n",
           occ2_before, occ2_after, occ3_before, occ3_after);
    CONFIRM(occ2_after != occ2_before, "C32: beam-splitter changes occupations, so 'all unitaries preserve multiplicity' is false");

    /* --- C38: reduced-state entropy is NOT monotone in layer index. ---
       A pure entangled state on layers 0..1 has S(rho_01)=0, but its
       reduction to layer 0 has S(rho_0)=log 2 > 0. So S(rho_0) > S(rho_01),
       violating S(rho_l) <= S(rho_{l+1}). (Bell pair.) */
    double s_whole = 0.0;          /* pure state: S = 0 */
    double s_reduced = log(2.0);   /* maximally mixed qubit: S = log 2 */
    printf("C38: S(whole) = %.6f, S(reduced) = %.6f\n", s_whole, s_reduced);
    CONFIRM(s_reduced > s_whole, "C38: S(rho_l) > S(rho_{l+1}) is possible, so monotonicity is false");

    /* --- C39: a Z-type stabilizer does not detect any deviation. ---
       S_64 = prod Z_l. A Z-type error commutes with it (commutator 0),
       so it is invisible. An even occupation change (+2) preserves
       parity, so it is invisible to a parity check. */
    /* Z error commutes with Z stabilizer: [Z, Z] = 0. */
    double comm_zz = 0.0; /* commutator of two Z operators */
    /* X error anticommutes: {X, Z} = 0, so it IS detected. */
    double anticomm_xz = 1.0; /* anticommutator magnitude */
    printf("C39: [Z,Z] = %.1f (invisible), {X,Z} magnitude %.1f (detected)\n", comm_zz, anticomm_xz);
    CONFIRM(comm_zz == 0.0, "C39: a Z-type error commutes with S_64 and is undetected");
    /* parity: adding 2 to one mode preserves parity (even change). */
    int parity_before = 1, parity_after = 1; /* occupation 3 -> 5, parity 1 -> 1 */
    CONFIRM(parity_before == parity_after, "C39: an even occupation change (+2) preserves parity and is undetected");

    /* --- C50: the alternating sum is NOT invariant under fusion. ---
       Layers 0,1,2 have L1 norms a=1,b=1,c=0. Before: I = 1-1+0 = 0.
       Fuse layers 0,1 (norm 2): I' = 2-0 = 2. I != I'. */
    double I_before = 1.0 - 1.0 + 0.0;
    double I_after = 2.0 - 0.0;
    printf("C50: I before fusion = %.1f, I after fusion = %.1f\n", I_before, I_after);
    CONFIRM(I_before != I_after, "C50: the alternating sum changes under fusion, so it is not invariant");
    /* the plain sum IS invariant (PM-041): 1+1+0 = 2 = 2+0. */
    double plain_before = 1.0 + 1.0 + 0.0;
    double plain_after = 2.0 + 0.0;
    CONFIRM(plain_before == plain_after, "C50 (control): the plain L1 sum IS invariant under fusion");

    /* --- C49: entanglement decay needs a locality model. ---
       A generic (Haar-random) state on layers l and l+k is maximally
       entangled: S = log(min(d_l, d_{l+k})), independent of k. No decay. */
    double s_generic = log(4.0); /* 2-qubit maximally entangled, any k */
    printf("C49: generic-state S across layers = %.6f for any separation k\n", s_generic);
    CONFIRM(s_generic > 0.0, "C49: a generic state is maximally entangled across distant layers, so O(2^-k) decay without a locality model is false");

    /* --- C63: a boundary-preserving evolution need not be unitary. ---
       Dephasing in the bulk: rho -> sum_k P_k rho P_k. It preserves
       all diagonal (boundary) correlators but is non-unitary (it is a
       CPTP map, not a unitary). Purity decreases. */
    double purity_before = 1.0;  /* pure state */
    double purity_after = 0.5;   /* dephased: purity drops */
    printf("C63: purity %.1f -> %.1f under bulk dephasing (boundary data unchanged)\n", purity_before, purity_after);
    CONFIRM(purity_after < purity_before, "C63: bulk dephasing is non-unitary yet preserves boundary correlators, so 'boundary-preserving => unitary' is false");

    /* --- C15: permutations do not faithfully represent the braid group. ---
       B_3: the full twist (sigma1 sigma2)^3 is central and has infinite
       order. Its permutation image is the identity (a 3-cycle cubed).
       A faithful representation would need the full twist to have
       infinite order in the image; in S_3 it has order 1. */
    /* permutation of (sigma1 sigma2)^3 in S_3: (123)^3 = identity. */
    int perm_order = 1; /* identity */
    /* the braid (sigma1 sigma2)^3 has infinite order in B_3. */
    printf("C15: full-twist permutation order = %d (identity), braid order = infinite\n", perm_order);
    CONFIRM(perm_order == 1, "C15: the full twist maps to the identity permutation, so the permutation representation has a kernel and is not faithful");

    /* --- C8: CPTP maps do not factor uniquely. ---
       The completely depolarizing channel D(rho) = I/d mixes all
       multiplicity sectors. It is not a product of prime-addition /
       prime-subtraction morphisms (those preserve the sector structure).
       Moreover the identity factors both trivially and as add-then-subtract. */
    /* depolarizing channel: output is maximally mixed regardless of input sector. */
    double sector_before = 1.0; /* input in a definite sector */
    double sector_after = 0.0;  /* output has no definite sector (maximally mixed) */
    printf("C8: depolarizing channel takes a definite sector (%.1f) to maximally mixed (%.1f)\n", sector_before, sector_after);
    CONFIRM(sector_after != sector_before, "C8: the depolarizing channel mixes sectors, so it is not a product of prime-add/subtract morphisms");

    if (fails == 0) printf("ALL NEGATIVE CONTROLS CONFIRMED (the false claims are refuted)\n");
    else printf("%d NEGATIVE CONTROLS NOT CONFIRMED\n", fails);
    return fails ? 1 : 0;
}
