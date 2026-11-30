-- APD-64 ID 6 (ADR section 7, span 3378): symbolic array Q.
-- Q = [V_state, freq_shift, I, V, C_base, L_base].
-- No Hilbert-space embedding is claimed.
import Mathlib.Tactic

namespace APD64

/-- The symbolic array Q. Six real components, no Hilbert embedding claimed. -/
structure SymbolicArray where
  V_state : ℝ
  freq_shift : ℝ
  I : ℝ
  V : ℝ
  C_base : ℝ
  L_base : ℝ

/-- Q as a plain 6-tuple. -/
def SymbolicArray.toTuple (Q : SymbolicArray) : ℝ × ℝ × ℝ × ℝ × ℝ × ℝ :=
  (Q.V_state, Q.freq_shift, Q.I, Q.V, Q.C_base, Q.L_base)

/-- The array is determined by its six components. -/
theorem SymbolicArray.eq_of_components {Q₁ Q₂ : SymbolicArray}
    (h1 : Q₁.V_state = Q₂.V_state) (h2 : Q₁.freq_shift = Q₂.freq_shift)
    (h3 : Q₁.I = Q₂.I) (h4 : Q₁.V = Q₂.V)
    (h5 : Q₁.C_base = Q₂.C_base) (h6 : Q₁.L_base = Q₂.L_base) :
    Q₁ = Q₂ := by
  cases Q₁
  cases Q₂
  simp_all

/-- The 6-tuple determines the array. -/
theorem SymbolicArray.eq_of_toTuple {Q₁ Q₂ : SymbolicArray}
    (h : Q₁.toTuple = Q₂.toTuple) : Q₁ = Q₂ := by
  apply SymbolicArray.eq_of_components
  · exact congrArg Prod.fst h
  · exact congrArg (Prod.fst ∘ Prod.snd) h
  · exact congrArg (Prod.fst ∘ Prod.snd ∘ Prod.snd) h
  · exact congrArg (Prod.fst ∘ Prod.snd ∘ Prod.snd ∘ Prod.snd) h
  · exact congrArg (Prod.fst ∘ Prod.snd ∘ Prod.snd ∘ Prod.snd ∘ Prod.snd) h
  · exact congrArg (Prod.snd ∘ Prod.snd ∘ Prod.snd ∘ Prod.snd ∘ Prod.snd) h

end APD64
