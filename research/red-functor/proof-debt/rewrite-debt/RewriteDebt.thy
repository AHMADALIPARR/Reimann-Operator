theory RewriteDebt
  imports Main
begin

definition debt_before :: nat where "debt_before = 8"
definition debt_after  :: nat where "debt_after  = 8"
definition destructive_edits :: nat where "destructive_edits = 1"

lemma debt_non_decreasing: "debt_after >= debt_before"
  by (simp add: debt_after_def debt_before_def)

lemma no_discharge: "debt_after = debt_before"
  by (simp add: debt_after_def debt_before_def)

lemma edit_count: "destructive_edits = 1"
  by (simp add: destructive_edits_def)

(* sledgehammer-style certificate placeholder — not a live call *)
lemma comment_only_edit: "destructive_edits = 1 ==> True"
  by simp

end
