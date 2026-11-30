-- APD-64 ID 1 (ADR sections 2-3, span 1398): circuit semantic extraction.
-- Canonical equations, with the V_ref normalisation made explicit:
--   V_state    = V(in) - V(out)
--   freq_shift = ln(1 + |V_state| / (2 * pi * e * V_ref))
--   q          = C_base * V_state * freq_shift
-- Under V_ref = 1 the freq_shift is the ADR form ln(1 + |V_state| / (2*pi*e)).
-- DAE well-posedness (I = dq/dt, V_contrib) is conditional on a differentiable
-- time trajectory; the algebraic core here is unconditional.
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Tactic

namespace APD64

/-- A circuit branch: two node voltages, base capacitance/inductance,
    and the reference voltage the log argument is measured against. -/
structure Circuit where
  V_in : ℝ
  V_out : ℝ
  C_base : ℝ
  L_base : ℝ
  V_ref : ℝ

/-- State voltage: V(in) - V(out). -/
noncomputable def Circuit.V_state (c : Circuit) : ℝ := c.V_in - c.V_out

/-- Frequency shift, with the reference scale explicit. -/
noncomputable def Circuit.freq_shift (c : Circuit) : ℝ :=
  Real.log (1 + |c.V_state| / (2 * Real.pi * Real.exp 1 * c.V_ref))

/-- Charge: q = C_base * V_state * freq_shift. -/
noncomputable def Circuit.charge (c : Circuit) : ℝ :=
  c.C_base * c.V_state * c.freq_shift

/-- The log argument is positive whenever the reference scale is positive,
    so freq_shift is well-defined for every circuit with V_ref > 0. -/
theorem Circuit.freq_shift_arg_pos {c : Circuit} (h : 0 < c.V_ref) :
    0 < 1 + |c.V_state| / (2 * Real.pi * Real.exp 1 * c.V_ref) := by
  have h1 : (0:ℝ) < 2 * Real.pi * Real.exp 1 * c.V_ref := by
    positivity
  have h2 : (0:ℝ) ≤ |c.V_state| / (2 * Real.pi * Real.exp 1 * c.V_ref) := by
    positivity
  linarith

/-- Under the V_ref = 1 normalisation, freq_shift is the ADR form. -/
theorem Circuit.freq_shift_eq_adr {c : Circuit} (h : c.V_ref = 1) :
    c.freq_shift = Real.log (1 + |c.V_state| / (2 * Real.pi * Real.exp 1)) := by
  unfold Circuit.freq_shift
  rw [h]
  simp

/-- The charge satisfies its defining equation. -/
theorem Circuit.charge_eq (c : Circuit) :
    c.charge = c.C_base * c.V_state * c.freq_shift :=
  rfl

/-- The state voltage is the node-voltage difference. -/
theorem Circuit.V_state_eq (c : Circuit) :
    c.V_state = c.V_in - c.V_out :=
  rfl

end APD64
