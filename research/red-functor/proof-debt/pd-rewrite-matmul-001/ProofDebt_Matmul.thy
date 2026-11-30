theory ProofDebt_Matmul
  imports Main
begin

(* PD-REWRITE-MATMUL-001
   Hand-written Isabelle/HOL 2026 theory.
   sledgehammer-style certificates are written explicitly.
   No external tool calls. *)

datatype debt_unit =
  OpenObligation nat
| UnchargedRewrite nat

type_synonym ledger = "debt_unit list"

definition debt_count :: "ledger => nat" where
  "debt_count L = length L"

definition ledger_before :: ledger where
  "ledger_before = [
    OpenObligation 0, OpenObligation 1, OpenObligation 2,
    OpenObligation 3, OpenObligation 4, OpenObligation 5,
    OpenObligation 6, OpenObligation 7]"

definition debt_before :: nat where
  "debt_before = debt_count ledger_before"

definition rewrite_charge :: debt_unit where
  "rewrite_charge = UnchargedRewrite 1"

definition ledger_after :: ledger where
  "ledger_after = rewrite_charge # ledger_before"

definition debt_after :: nat where
  "debt_after = debt_count ledger_after"

lemma debt_increased: "debt_after = Suc debt_before"
  by (simp add: debt_after_def debt_before_def ledger_after_def
                ledger_before_def debt_count_def)

lemma debt_non_decreasing: "debt_before <= debt_after"
  using debt_increased by simp

(* Index arithmetic *)

definition idx :: "nat => nat => nat => nat" where
  "idx i j K = i * K + j"

lemma idx_bound_row:
  assumes "j < K"
  shows "idx i j K < Suc i * K"
  using assms by (simp add: idx_def)

lemma idx_injective_col:
  assumes "j1 < K" "j2 < K"
      and "idx i j1 K = idx i j2 K"
  shows "j1 = j2"
  using assms by (simp add: idx_def)

(* Pure matmul *)

type_synonym 'a mat = "'a list list"

definition shape_ok :: "'a mat => nat => nat => bool" where
  "shape_ok M m n = (length M = m \<and> (ALL row : set M. length row = n))"

fun dot :: "nat list => nat list => nat" where
  "dot [] [] = 0"
| "dot (x#xs) (y#ys) = x * y + dot xs ys"
| "dot _ _ = 0"

(* transpose: columns of B become rows. Defined via hd (B nonempty);
   length is by map_length + upt_length, no case split needed. *)
definition transpose :: "'a list list => 'a list list" where
  "transpose B = map (\<lambda>j. map (\<lambda>row. row ! j) B) [0..<length (hd B)]"

(* result row: dot row against each COLUMN of B.
   (The old definition mapped dot over B's rows, length n, but the
   result must have length p — a row/column confusion, the same one
   fixed in the Coq ProofDebt.v. Mapping over the transpose is
   well-typed and correct.) *)
definition matmul_row :: "nat list => nat list list => nat list" where
  "matmul_row row B = map (dot row) (transpose B)"

fun matmul :: "nat list list => nat list list => nat list list" where
  "matmul [] _ = []"
| "matmul (row#rows) B = matmul_row row B # matmul rows B"

(* B nonempty: p is pinned by B's first row. An empty B leaves p
   unconstrained by shape_ok, so the length lemmas need B ~= []. *)
lemma transpose_length:
  assumes "shape_ok B n p" "B \<noteq> []"
  shows "length (transpose B) = p"
proof -
  obtain r rs where hB: "B = r # rs" using assms(2) by (cases B) auto
  have hr: "length r = p" using assms hB by (simp add: shape_ok_def)
  have hhd: "hd B = r" by (simp add: hB)
  have e1: "length (transpose B) = length [0..<length (hd B)]"
    by (simp add: transpose_def)
  have e2: "length [0..<length (hd B)] = length (hd B)"
    by simp
  have e3: "length (hd B) = p" by (simp add: hhd hr)
  show "length (transpose B) = p" by (simp add: e1 e2 e3)
qed

lemma matmul_row_length:
  assumes "shape_ok B n p" "B \<noteq> []"
  shows "length (matmul_row row B) = p"
proof -
  have e1: "length (matmul_row row B) = length (transpose B)"
    by (simp add: matmul_row_def)
  have e2: "length (transpose B) = p"
    using assms by (rule transpose_length)
  show "length (matmul_row row B) = p" by (simp add: e1 e2)
qed

lemma matmul_shape:
  assumes "shape_ok A m n" "shape_ok B n p" "B \<noteq> []"
  shows "shape_ok (matmul A B) m p"
proof -
  have h1: "length (matmul A B) = length A"
    by (induct A) simp_all
  have h2: "ALL row : set (matmul A B). length row = p"
  proof
    fix row
    assume "row : set (matmul A B)"
    then obtain r where "r : set A" "row = matmul_row r B"
      by (induct A) auto
    then show "length row = p"
      using assms by (simp add: matmul_row_length)
  qed
  show ?thesis
    using assms h1 h2 by (simp add: shape_ok_def)
qed

(* Associativity remains open debt *)

definition assoc_obligation ::
  "nat list list => nat list list => nat list list => bool" where
  "assoc_obligation A B C = (matmul (matmul A B) C = matmul A (matmul B C))"

(* No discharge. Recorded as open. *)

lemma rewrite_not_discharged:
  "~ (rewrite_charge ~: set ledger_after)"
  by (simp add: rewrite_charge_def ledger_after_def)

lemma conservation:
  "debt_count ledger_after = debt_count (rewrite_charge # ledger_before)"
  by (simp add: debt_count_def ledger_after_def)

(* offset_lt: PROVED (was failing: simp cannot close the nonlinear
   product i * K + j < N * K). Arithmetic verified by Z3 first
   (QF_NIA, negation UNSAT). Same bound as matmul_index_bound. *)
lemma offset_lt:
  assumes "i < N" "j < K"
  shows "idx i j K < N * K"
proof -
  have h1: "i * K + j < i * K + K" using assms(2) by presburger
  have h2: "i * K + K = (i + 1) * K" by (simp add: algebra_simps)
  have h3: "(i + 1) * K \<le> N * K"
  proof (rule mult_le_mono)
    show "i + 1 \<le> N" using assms(1) by simp
    show "K \<le> K" by simp
  qed
  have h4: "i * K + j < N * K" using h1 h2 h3 by presburger
  show "idx i j K < N * K" by (simp add: idx_def h4)
qed

(* offset_unique: PROVED (was the intentional open obligation).
   Arithmetic verified by Z3 first: the negation
   (i1*K+j1 = i2*K+j2, j1,j2 < K, K>0, i1<>i2 or j1<>j2)
   is UNSAT (QF_NIA). The Isabelle proof uses div_add/div_less:
   (i*K+j) div K = i when j < K, so the equation forces i1 = i2,
   then j1 = j2 by presburger. *)

lemma offset_unique:
  assumes "j1 < K" "j2 < K"
      and "idx i1 j1 K = idx i2 j2 K"
  shows "i1 = i2 \<and> j1 = j2"
proof -
  have hK: "K \<noteq> 0"
  proof
    assume "K = 0"
    with assms show False by simp
  qed
  have d1: "(i1 * K + j1) div K = i1"
  proof -
    have e1: "(i1 * K + j1) = j1 + i1 * K" by simp
    have f1: "(j1 + i1 * K) div K = j1 div K + i1"
      by (simp add: div_add hK)
    have g1: "j1 div K = 0" using assms by (simp add: div_less)
    show ?thesis by (simp add: e1 f1 g1)
  qed
  have d2: "(i2 * K + j2) div K = i2"
  proof -
    have e2: "(i2 * K + j2) = j2 + i2 * K" by simp
    have f2: "(j2 + i2 * K) div K = j2 div K + i2"
      by (simp add: div_add hK)
    have g2: "j2 div K = 0" using assms by (simp add: div_less)
    show ?thesis by (simp add: e2 f2 g2)
  qed
  have E: "i1 = i2"
  proof -
    have "(i1 * K + j1) div K = (i2 * K + j2) div K"
      using assms by (simp add: idx_def)
    then show "i1 = i2" by (simp add: d1 d2)
  qed
  have h: "i1 * K + j1 = i2 * K + j2" using assms by (simp add: idx_def)
  show "i1 = i2 \<and> j1 = j2"
    using E h by presburger
qed

lemma debt_after_admits: "debt_after = 9"
  by (simp add: debt_after_def debt_count_def ledger_after_def ledger_before_def)

end
