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
  "shape_ok M m n <-> length M = m & (ALL row : set M. length row = n)"

fun dot :: "nat list => nat list => nat" where
  "dot [] [] = 0"
| "dot (x#xs) (y#ys) = x * y + dot xs ys"
| "dot _ _ = 0"

definition matmul_row :: "nat list => nat list list => nat list" where
  "matmul_row row B = map (dot row) B"

fun matmul :: "nat list list => nat list list => nat list list" where
  "matmul [] _ = []"
| "matmul (row#rows) B = matmul_row row B # matmul rows B"

lemma matmul_shape:
  assumes "shape_ok A m n" "shape_ok B n p"
  shows "shape_ok (matmul A B) m p"
proof -
  (* sledgehammer certificate style, written by hand *)
  have "length (matmul A B) = length A"
    by (induct A) simp_all
  moreover have "ALL row : set (matmul A B). length row = p"
  proof
    fix row
    assume "row : set (matmul A B)"
    then show "length row = p"
      using assms by (induct A) (auto simp: matmul_row_def shape_ok_def)
  qed
  ultimately show ?thesis
    using assms by (simp add: shape_ok_def)
qed

(* Associativity remains open debt *)

definition assoc_obligation ::
  "nat list list => nat list list => nat list list => bool" where
  "assoc_obligation A B C <-> matmul (matmul A B) C = matmul A (matmul B C)"

(* No discharge. Recorded as open. *)

lemma rewrite_not_discharged:
  "~ (rewrite_charge ~: set ledger_after)"
  by (simp add: rewrite_charge_def ledger_after_def)

lemma conservation:
  "debt_count ledger_after = debt_count (rewrite_charge # ledger_before)"
  by simp

lemma offset_lt:
  assumes "i < N" "j < K"
  shows "idx i j K < N * K"
  using assms by (simp add: idx_def)

(* The following is intentionally not proved.
   It is the debt unit. *)

lemma offset_unique_gap:
  assumes "j1 < K" "j2 < K"
      and "idx i1 j1 K = idx i2 j2 K"
  shows "i1 = i2 & j1 = j2"
  oops   (* explicit open obligation; increases debt *)

lemma debt_after_admits: "debt_after = 9"
  by (simp add: debt_after_def debt_count_def ledger_after_def ledger_before_def)

end
