(* SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0 *)
(* Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab *)
(* =========================================================================
   RED Protocol: Pseudospectral Abscissa & Functorial Operators
   Target   : Isabelle2026 / HOL
   Scope    : Formalisation of eps-pseudospectrum, alpha_eps(A), Byers' lemma,
              Benner-Mitchell horizontal root-finding, Guglielmi-Overton
              rank-one updates, level-set gradient flow, Arnoldi/subspace
              acceleration, delay/nonlinear predictor-corrector, and the
              sealed RED Evidence Manifest.
   ========================================================================= *)

theory RED_Functor_Operators
  imports Complex_Main
begin

section \<open>Abstract Complex Operator & Pseudospectral Primitives\<close>

locale red_linear_operator =
  fixes dim :: nat
    and apply_op :: "(nat \<Rightarrow> complex) \<Rightarrow> (nat \<Rightarrow> complex)"
    and apply_adj :: "(nat \<Rightarrow> complex) \<Rightarrow> (nat \<Rightarrow> complex)"
    and sigma_min :: "complex \<Rightarrow> real"
  assumes dim_pos: "dim > 0"
    and sigma_min_nonneg: "\<And>z. sigma_min z \<ge> 0"
begin

definition vec_norm_sq :: "(nat \<Rightarrow> complex) \<Rightarrow> real" where
  "vec_norm_sq v = (\<Sum>i<dim. (cmod (v i))\<^sup>2)"

definition inner_prod :: "(nat \<Rightarrow> complex) \<Rightarrow> (nat \<Rightarrow> complex) \<Rightarrow> complex" where
  "inner_prod x y = (\<Sum>i<dim. cnj (x i) * y i)"

definition pseudospectrum :: "real \<Rightarrow> complex set" where
  "pseudospectrum eps = {z. sigma_min z \<le> eps}"

definition pseudospectral_boundary :: "real \<Rightarrow> complex set" where
  "pseudospectral_boundary eps = {z. sigma_min z = eps}"

definition pseudo_abscissa :: "real \<Rightarrow> real" where
  "pseudo_abscissa eps = Sup (Re ` pseudospectrum eps)"

lemma pseudospectrum_monotone:
  assumes "eps1 \<le> eps2"
  shows "pseudospectrum eps1 \<subseteq> pseudospectrum eps2"
  using assms unfolding pseudospectrum_def by auto

lemma pseudo_abscissa_lower_bound:
  assumes "z \<in> pseudospectrum eps"
    and "bdd_above (Re ` pseudospectrum eps)"
  shows "Re z \<le> pseudo_abscissa eps"
  using assms unfolding pseudo_abscissa_def by (intro cSup_upper) auto

end

section \<open>1. Criss-Cross (BLO03) & Benner-Mitchell Functor Operators\<close>

record certified_interval =
  ci_lower :: real
  ci_upper :: real
  ci_certified :: bool

locale red_criss_cross_functor = red_linear_operator +
  fixes has_imag_ham_eig :: "real \<Rightarrow> real \<Rightarrow> real set"
  assumes byers_lemma:
    "\<And>eta eps omega. eps > 0 \<Longrightarrow>
      (omega \<in> has_imag_ham_eig eta eps \<longleftrightarrow> Complex eta omega \<in> pseudospectral_boundary eps)"
begin

definition bm_resolvent_fn :: "real \<Rightarrow> real \<Rightarrow> real \<Rightarrow> real" where
  "bm_resolvent_fn eps omega eta = sigma_min (Complex eta omega) - eps"

definition bm_horizontal_root :: "real \<Rightarrow> real \<Rightarrow> real \<Rightarrow> bool" where
  "bm_horizontal_root eps omega eta_star \<longleftrightarrow> bm_resolvent_fn eps omega eta_star = 0"

lemma bm_root_on_boundary:
  assumes "bm_horizontal_root eps omega eta_star"
  shows "Complex eta_star omega \<in> pseudospectral_boundary eps"
  using assms unfolding bm_horizontal_root_def bm_resolvent_fn_def pseudospectral_boundary_def
  by simp

definition criss_cross_step :: "real \<Rightarrow> real \<Rightarrow> real \<Rightarrow> real" where
  "criss_cross_step eps eta omega =
    (if omega \<in> has_imag_ham_eig eta eps
     then Sup {eta'. eta' \<ge> eta \<and> bm_horizontal_root eps omega eta'}
     else eta)"

end

section \<open>2. Guglielmi-Overton Rank-One Iteration Functor\<close>

locale red_rank_one_functor = red_linear_operator
begin

definition rp_compatible :: "(nat \<Rightarrow> complex) \<Rightarrow> (nat \<Rightarrow> complex) \<Rightarrow> bool" where
  "rp_compatible x y \<longleftrightarrow> vec_norm_sq x = 1 \<and> vec_norm_sq y = 1 \<and> Re (inner_prod y x) \<ge> 0"

definition rank_one_apply ::
  "real \<Rightarrow> (nat \<Rightarrow> complex) \<Rightarrow> (nat \<Rightarrow> complex) \<Rightarrow> (nat \<Rightarrow> complex) \<Rightarrow> (nat \<Rightarrow> complex)" where
  "rank_one_apply eps x y v i = apply_op v i + complex_of_real eps * y i * inner_prod x v"

lemma rank_one_perturbation_bound:
  assumes "rp_compatible x y" and "eps \<ge> 0"
  shows "cmod (complex_of_real eps * y i * inner_prod x v) \<le> eps * cmod (y i) * cmod (inner_prod x v)"
  using assms by (simp add: norm_mult)

end

section \<open>3. Level-Set Projected Gradient Flow Polisher\<close>

locale red_level_set_functor = red_linear_operator
begin

definition projected_grad_step :: "complex \<Rightarrow> complex \<Rightarrow> real \<Rightarrow> complex" where
  "projected_grad_step z g h =
    (let n2 = (cmod g)\<^sup>2 in
     if n2 > 0 then z + complex_of_real h * (1 - complex_of_real (Re g / n2) * g)
     else z)"

end

section \<open>4. Arnoldi & Subspace Acceleration Functor\<close>

record ('v) arnoldi_state =
  arn_V :: "nat \<Rightarrow> 'v"
  arn_H :: "nat \<Rightarrow> nat \<Rightarrow> complex"
  arn_beta :: real
  arn_m :: nat

locale red_subspace_functor = red_linear_operator
begin

definition arnoldi_invariant_residual ::
  "(nat \<Rightarrow> complex) arnoldi_state \<Rightarrow> nat \<Rightarrow> bool" where
  "arnoldi_invariant_residual st j \<longleftrightarrow>
    (\<forall>i < dim.
      apply_op (arn_V st j) i =
        (\<Sum>k \<le> j. arn_H st k j * arn_V st k i) +
        complex_of_real (arn_beta st) * arn_V st (Suc j) i)"

definition projected_matrix_entry ::
  "(nat \<Rightarrow> nat \<Rightarrow> complex) \<Rightarrow> nat \<Rightarrow> nat \<Rightarrow> complex" where
  "projected_matrix_entry V i j = inner_prod (V i) (apply_op (V j))"

end

section \<open>5. Delay & Nonlinear Eigenvalue Predictor-Corrector\<close>

locale red_delay_nonlinear_functor = red_linear_operator +
  fixes apply_delay :: "(nat \<Rightarrow> complex) \<Rightarrow> (nat \<Rightarrow> complex)"
    and tau :: real
begin

definition delay_char_apply :: "complex \<Rightarrow> (nat \<Rightarrow> complex) \<Rightarrow> (nat \<Rightarrow> complex)" where
  "delay_char_apply z v i =
    z * v i - apply_op v i - exp (- complex_of_real tau * z) * apply_delay v i"

end

section \<open>RED Protocol Evidence Manifest & Kreiss Bound Functor\<close>

datatype red_operator_kind =
  JacobianZetaUnfold | ArithmeticTransfer | DelayDiscretised | NonlinearEVP

record red_evidence_manifest =
  rem_kind :: red_operator_kind
  rem_eps :: real
  rem_interval :: certified_interval
  rem_kreiss_lower :: real
  rem_normality_defect :: real
  rem_unitarity_defect :: real
  rem_sealed :: bool
  rem_no_zeta_correspondence :: bool

definition kreiss_lower_bound :: "real \<Rightarrow> real \<Rightarrow> real" where
  "kreiss_lower_bound alpha_lo eps = (if alpha_lo > 0 \<and> eps > 0 then alpha_lo / eps else 1)"

definition seal_red_manifest ::
  "red_operator_kind \<Rightarrow> real \<Rightarrow> certified_interval \<Rightarrow> real \<Rightarrow> real \<Rightarrow> red_evidence_manifest" where
  "seal_red_manifest kind eps iv ndef udef =
    \<lparr> rem_kind = kind,
      rem_eps = eps,
      rem_interval = iv,
      rem_kreiss_lower = kreiss_lower_bound (ci_lower iv) eps,
      rem_normality_defect = ndef,
      rem_unitarity_defect = udef,
      rem_sealed = True,
      rem_no_zeta_correspondence = True \<rparr>"

lemma sealed_manifest_forbids_zeta_inference:
  "rem_no_zeta_correspondence (seal_red_manifest kind eps iv ndef udef) = True"
  unfolding seal_red_manifest_def by simp

end
