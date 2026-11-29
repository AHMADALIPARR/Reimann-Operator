-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
-- CI prints the axioms of the main theorems and of the last generated level; the job fails on sorryAx.
import ReimannOperatorChecked
open RiemannDiracOperatorChecked
#print axioms critical_line_of_dirac_operator
#print axioms all_nontrivial_zeros_on_line
#print axioms selfAdjointRel_pow
#print axioms pow_16_selfAdjoint
#print axioms pow_16_eigenvalue_real
#print axioms pow_16_inner_real
#print axioms trunc_16_nullspace
#print axioms outer_product_nullspace
#print axioms alloy_red2_discontinuity
#print axioms second_connector_fails_reachability
#print axioms weil_bound_exists
#print axioms weil_bound_genus_two

-- ADR-008: axioms of the new machine-checked theorems.
-- Arithmetic (CRT / word semantics / residue equivalence).
#print axioms ReimannOperatorChecked.Arithmetic.zm02_M
#print axioms ReimannOperatorChecked.Arithmetic.zm02_pairwise_coprime
#print axioms ReimannOperatorChecked.Arithmetic.zm02_reconstruction
#print axioms ReimannOperatorChecked.Arithmetic.zm02_congruences
#print axioms ReimannOperatorChecked.Arithmetic.zm02_residues
#print axioms ReimannOperatorChecked.Arithmetic.zm02_crt_reconstruction
#print axioms ReimannOperatorChecked.Arithmetic.zm02_inverse_checks
#print axioms ReimannOperatorChecked.Arithmetic.zm02_nonCoprime_collapse
#print axioms ReimannOperatorChecked.Arithmetic.zm02_product_fits_int64
#print axioms ReimannOperatorChecked.Arithmetic.zm02_residues_fit_int64
#print axioms ReimannOperatorChecked.Arithmetic.zm02_cofactors_fit_int64
#print axioms ReimannOperatorChecked.Arithmetic.zm02_inverses_fit_int64
#print axioms ReimannOperatorChecked.Arithmetic.zm02_crt_sum_fits_int64
#print axioms ReimannOperatorChecked.Arithmetic.zm02_operands_fit_int64
#print axioms ReimannOperatorChecked.Arithmetic.zm02_int_nat_agreement
#print axioms ReimannOperatorChecked.Arithmetic.zm02_mod_2pow64_ne_mod_M
#print axioms ReimannOperatorChecked.Arithmetic.zm02_products_coprime
#print axioms ReimannOperatorChecked.Arithmetic.zm02_product_eq_M
#print axioms ReimannOperatorChecked.Arithmetic.modEq_of_coprime_pair
#print axioms ReimannOperatorChecked.Arithmetic.zm02_residue_injective_nat
#print axioms ReimannOperatorChecked.Arithmetic.val_cast_zmod
#print axioms ReimannOperatorChecked.Arithmetic.zm02_residue_injective
-- Prime gas (spectrum / Euler factors / partition function / Hamiltonian /
-- thermodynamics / truncation bounds).
#print axioms ReimannOperatorChecked.PrimeGas.P64_length
#print axioms ReimannOperatorChecked.PrimeGas.P64_all_prime
#print axioms ReimannOperatorChecked.PrimeGas.P64_pairwise
#print axioms ReimannOperatorChecked.PrimeGas.P64_max
#print axioms ReimannOperatorChecked.PrimeGas.primes_below_312_card
#print axioms ReimannOperatorChecked.PrimeGas.rpow_neg_lt_one
#print axioms ReimannOperatorChecked.PrimeGas.euler_factor_pos
#print axioms ReimannOperatorChecked.PrimeGas.euler_factor_gt_one
#print axioms ReimannOperatorChecked.PrimeGas.euler_factor_antitone
#print axioms ReimannOperatorChecked.PrimeGas.P64_two_le
#print axioms ReimannOperatorChecked.PrimeGas.Z64_pos
#print axioms ReimannOperatorChecked.PrimeGas.logZ64_eq
#print axioms ReimannOperatorChecked.PrimeGas.Z64_gt_one
#print axioms ReimannOperatorChecked.PrimeGas.modeEnergy_zero
#print axioms ReimannOperatorChecked.PrimeGas.modeEnergy_strictMono
#print axioms ReimannOperatorChecked.PrimeGas.modeEnergy_unbounded
#print axioms ReimannOperatorChecked.PrimeGas.meanEnergyU_pos
#print axioms ReimannOperatorChecked.PrimeGas.varH_pos
#print axioms ReimannOperatorChecked.PrimeGas.heatCapacity_pos
#print axioms ReimannOperatorChecked.PrimeGas.heatCapacity_eq
#print axioms ReimannOperatorChecked.PrimeGas.entropyS_pos
#print axioms ReimannOperatorChecked.PrimeGas.neg_log_le
#print axioms ReimannOperatorChecked.PrimeGas.euler_factor_tail_bound
-- Operator (residue unitary / spectral preservation / correspondence).
#print axioms ReimannOperatorChecked.Operator.residueMap_bijective
#print axioms ReimannOperatorChecked.Operator.residueMap_preserves_norm
#print axioms ReimannOperatorChecked.Operator.residueMap_card
#print axioms ReimannOperatorChecked.Operator.IsHermitian_unitary_conj
#print axioms ReimannOperatorChecked.Operator.eigenvalue_unitary_conj
#print axioms ReimannOperatorChecked.Operator.unitary_inv
#print axioms ReimannOperatorChecked.Operator.correspondence_is_conditional
