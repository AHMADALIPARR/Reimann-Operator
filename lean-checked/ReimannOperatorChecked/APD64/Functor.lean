-- APD-64 ID 2 (ADR section 3, span 2177): forward functor F: CIRCUIT -> SYMBOLIC_ARRAY.
-- The object map F is the static (equilibrium) extraction: I = dq/dt = 0 and
-- dI/dt = 0, so I = 0 and V = V_state * freq_shift. The dynamic I and V need a
-- time trajectory (the DAE, conditional) and are not part of the static map.
-- Identity and composition laws hold on the F-compatible subcategory: a circuit
-- map f is F-compatible when it sends F-fibers to F-fibers, i.e. F c1 = F c2
-- implies F (f c1) = F (f c2). On that subcategory F is a functor into the
-- image of F (reachable arrays), and map_id / map_comp are proved.
import ReimannOperatorChecked.APD64.Circuit
import ReimannOperatorChecked.APD64.SymbolicArray
import Mathlib.Tactic

namespace APD64

/-- The forward functor's object map: static extraction Circuit -> SymbolicArray. -/
noncomputable def FunctorObj (c : Circuit) : SymbolicArray where
  V_state := c.V_state
  freq_shift := c.freq_shift
  I := 0
  V := c.V_state * c.freq_shift
  C_base := c.C_base
  L_base := c.L_base

/-- A circuit map is F-compatible when it sends F-fibers to F-fibers. -/
def FCompatible (f : Circuit → Circuit) : Prop :=
  ∀ c₁ c₂ : Circuit, FunctorObj c₁ = FunctorObj c₂ → FunctorObj (f c₁) = FunctorObj (f c₂)

/-- The identity map is F-compatible. -/
theorem FCompatible.id : FCompatible id := by
  intro c₁ c₂ h
  exact h

/-- Composition of F-compatible maps is F-compatible. -/
theorem FCompatible.comp {f g : Circuit → Circuit}
    (hf : FCompatible f) (hg : FCompatible g) : FCompatible (g ∘ f) := by
  intro c₁ c₂ h
  have h1 : FunctorObj (f c₁) = FunctorObj (f c₂) := hf c₁ c₂ h
  exact hg (f c₁) (f c₂) h1

/-- The image of F: arrays reachable from some circuit. -/
def ArrayImage := { Q : SymbolicArray // ∃ c : Circuit, FunctorObj c = Q }

/-- The functor's action on a compatible map, on the image of F. -/
noncomputable def FunctorMap {f : Circuit → Circuit} (_hf : FCompatible f) :
    ArrayImage → ArrayImage :=
  fun ⟨_Q, hQ⟩ => ⟨FunctorObj (f (Classical.choose hQ)), f (Classical.choose hQ), rfl⟩

/-- Functor law (identity): F maps the identity circuit map to the identity
    array map, on the image of F. -/
theorem FunctorMap_id : FunctorMap FCompatible.id = id := by
  funext ⟨Q, hQ⟩
  apply Subtype.ext
  show FunctorObj (id (Classical.choose hQ)) = Q
  simp only [id_eq]
  exact Classical.choose_spec hQ

/-- Functor law (composition): F maps composition of circuit maps to
    composition of array maps, on the image of F. -/
theorem FunctorMap_comp {f g : Circuit → Circuit}
    (hf : FCompatible f) (hg : FCompatible g) :
    FunctorMap (FCompatible.comp hf hg) = FunctorMap hg ∘ FunctorMap hf := by
  funext ⟨Q, hQ⟩
  apply Subtype.ext
  show FunctorObj ((g ∘ f) (Classical.choose hQ)) =
    FunctorObj (g (Classical.choose
      (⟨FunctorObj (f (Classical.choose hQ)), f (Classical.choose hQ), rfl⟩ : ArrayImage).2))
  simp only [Function.comp_apply]
  -- The chosen preimage of F (f (choose hQ)) has the same F-value as f (choose hQ).
  have hpre : FunctorObj (Classical.choose
      (⟨FunctorObj (f (Classical.choose hQ)), f (Classical.choose hQ), rfl⟩ : ArrayImage).2)
      = FunctorObj (f (Classical.choose hQ)) :=
    Classical.choose_spec
      (⟨FunctorObj (f (Classical.choose hQ)), f (Classical.choose hQ), rfl⟩ : ArrayImage).2
  exact hg _ _ hpre.symm

end APD64
