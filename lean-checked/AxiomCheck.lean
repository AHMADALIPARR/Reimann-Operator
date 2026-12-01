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
#print axioms sovereignty_lock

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

-- v1.1.0 proof-debt closure: Gate 1 (thermodynamic differentiation).
-- v1.1.0 Gate 1: thermodynamic differentiation, general prime set P.
#print axioms ReimannOperatorChecked.PrimeGas.rpow_neg_lt_one_gen
#print axioms ReimannOperatorChecked.PrimeGas.Zgen_pos
#print axioms ReimannOperatorChecked.PrimeGas.logZgen_eq_log
#print axioms ReimannOperatorChecked.PrimeGas.logZgen_pos
#print axioms ReimannOperatorChecked.PrimeGas.eulerLog_deriv_simplify
#print axioms ReimannOperatorChecked.PrimeGas.hasDerivAt_eulerLog_term
#print axioms ReimannOperatorChecked.PrimeGas.hasDerivAt_logZgen
#print axioms ReimannOperatorChecked.PrimeGas.Ugen_eq_neg_deriv_logZgen
#print axioms ReimannOperatorChecked.PrimeGas.hasDerivAt_Ugen_term
#print axioms ReimannOperatorChecked.PrimeGas.hasDerivAt_Ugen
#print axioms ReimannOperatorChecked.PrimeGas.deriv2_logZgen_eq_Vargen
#print axioms ReimannOperatorChecked.PrimeGas.Vargen_pos
#print axioms ReimannOperatorChecked.PrimeGas.Cgen_nonneg
#print axioms ReimannOperatorChecked.PrimeGas.Cgen_eq
#print axioms ReimannOperatorChecked.PrimeGas.Fgen_eq
#print axioms ReimannOperatorChecked.PrimeGas.Sgen_eq
#print axioms ReimannOperatorChecked.PrimeGas.Sgen_pos

-- v1.1.0 proof-debt closure: Gate 2 (truncation bounds, general).
-- v1.1.0 Gate 2: truncation bounds (integral test + integer tail).
#print axioms ReimannOperatorChecked.PrimeGas.summable_nat_rpow_neg
#print axioms ReimannOperatorChecked.PrimeGas.integrableOn_Ioi_one_rpow_neg
#print axioms ReimannOperatorChecked.PrimeGas.integral_Ioi_rpow_neg
#print axioms ReimannOperatorChecked.PrimeGas.tsum_tail_rpow_le
#print axioms ReimannOperatorChecked.PrimeGas.neg_log_le_div
#print axioms ReimannOperatorChecked.PrimeGas.logZgen_eq_sum
#print axioms ReimannOperatorChecked.PrimeGas.logZgen_mono
#print axioms ReimannOperatorChecked.PrimeGas.Zgen_mono
#print axioms ReimannOperatorChecked.PrimeGas.tsum_indicator_tail_rpow_eq
#print axioms ReimannOperatorChecked.PrimeGas.tsum_indicator_tail_rpow_le
#print axioms ReimannOperatorChecked.PrimeGas.prime_tail_le_int_tail
#print axioms ReimannOperatorChecked.PrimeGas.prime_tail_rpow_le
#print axioms ReimannOperatorChecked.PrimeGas.log_tail_le
#print axioms ReimannOperatorChecked.PrimeGas.logZeta_summable
#print axioms ReimannOperatorChecked.PrimeGas.logZeta_eq_add_tail
#print axioms ReimannOperatorChecked.PrimeGas.logZeta_sub_logZgen_le
#print axioms ReimannOperatorChecked.PrimeGas.logZeta_ge_logZgen
#print axioms ReimannOperatorChecked.PrimeGas.logZeta_sub_logZgen_311_2
#print axioms ReimannOperatorChecked.PrimeGas.logZeta_sub_logZgen_311_3
#print axioms ReimannOperatorChecked.PrimeGas.logZeta_sub_logZgen_311_4
#print axioms ReimannOperatorChecked.PrimeGas.logZeta_sub_logZgen_311_2_num
#print axioms ReimannOperatorChecked.PrimeGas.logZeta_sub_logZgen_311_3_num
#print axioms ReimannOperatorChecked.PrimeGas.logZeta_sub_logZgen_311_4_num
#print axioms ReimannOperatorChecked.PrimeGas.logZeta_eq_log_riemannZeta
#print axioms ReimannOperatorChecked.PrimeGas.riemannZeta_re_pos
#print axioms ReimannOperatorChecked.PrimeGas.Zgen_le_riemannZeta
#print axioms ReimannOperatorChecked.PrimeGas.Zgen_le_riemannZeta_exp

-- v1.1.0 proof-debt closure: Gate 3 H1-H4 (diagonal Hamiltonian).
#print axioms ReimannOperatorChecked.PrimeGas.energy_eq
#print axioms ReimannOperatorChecked.PrimeGas.energy_nonneg
#print axioms ReimannOperatorChecked.PrimeGas.energy_pos_of_two_le
#print axioms ReimannOperatorChecked.PrimeGas.energy_one
#print axioms ReimannOperatorChecked.PrimeGas.energy_summable_of_finite_support
#print axioms ReimannOperatorChecked.PrimeGas.energy_weighted_summable_of_finite_support
#print axioms ReimannOperatorChecked.PrimeGas.finite_support_in_maximal_domain
#print axioms ReimannOperatorChecked.PrimeGas.mem_l2_of_finite_support

-- v1.1.0 proof-debt closure: RED reference functor.
#print axioms ReimannOperatorChecked.PrimeGas.RedReferenceFunctor.transport_id
#print axioms ReimannOperatorChecked.PrimeGas.RedReferenceFunctor.transport_comp

-- v1.1.0 proof-debt closure: Gate 6 finite-dimensional CRT.
#print axioms ReimannOperatorChecked.PrimeGas.FiniteDimensionalCRT.crtIndexEquiv_bijective
#print axioms ReimannOperatorChecked.PrimeGas.FiniteDimensionalCRT.crt_basis_bijection
#print axioms ReimannOperatorChecked.PrimeGas.FiniteDimensionalCRT.crt_inner_preservation
#print axioms ReimannOperatorChecked.PrimeGas.FiniteDimensionalCRT.crtUnitary_norm
#print axioms ReimannOperatorChecked.PrimeGas.FiniteDimensionalCRT.crtUnitary_surjective
#print axioms ReimannOperatorChecked.PrimeGas.FiniteDimensionalCRT.crt_eigenvalue_conjugation
#print axioms ReimannOperatorChecked.PrimeGas.FiniteDimensionalCRT.crt_kernel_conjugation
#print axioms ReimannOperatorChecked.PrimeGas.FiniteDimensionalCRT.crt_range_conjugation

-- v1.1.0 proof-debt closure: Gate 8 resolvent core.
#print axioms ReimannOperatorChecked.PrimeGas.ResolventBoundedBelow.inner_self_adjoint_real
#print axioms ReimannOperatorChecked.PrimeGas.ResolventBoundedBelow.sub_real_smul_self_adjoint
#print axioms ReimannOperatorChecked.PrimeGas.ResolventBoundedBelow.norm_identity
#print axioms ReimannOperatorChecked.PrimeGas.ResolventBoundedBelow.bounded_below_of_nonreal

-- v1.1.0 proof-debt closure: Gate 8 resolvent chain (complete).
#print axioms ReimannOperatorChecked.PrimeGas.ResolventBoundedBelow.injective_of_nonreal
#print axioms ReimannOperatorChecked.PrimeGas.ResolventBoundedBelow.antilipschitz_of_nonreal
#print axioms ReimannOperatorChecked.PrimeGas.ResolventBoundedBelow.closed_range_of_nonreal
#print axioms ReimannOperatorChecked.PrimeGas.ResolventBoundedBelow.adjoint_self_adjoint
#print axioms ReimannOperatorChecked.PrimeGas.ResolventBoundedBelow.adjoint_sub_smul
#print axioms ReimannOperatorChecked.PrimeGas.ResolventBoundedBelow.range_orthogonal_eq_bot
#print axioms ReimannOperatorChecked.PrimeGas.ResolventBoundedBelow.surjective_of_nonreal
#print axioms ReimannOperatorChecked.PrimeGas.ResolventBoundedBelow.bijective_of_nonreal
#print axioms ReimannOperatorChecked.PrimeGas.ResolventBoundedBelow.nonreal_bijective
