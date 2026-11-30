-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
--
-- RED reference functor (v1.1.0 proof-debt closure).
--
-- A MINIMAL reference category whose semantics are explicit.
-- This establishes a reference functor. It does NOT establish that
-- the original Verilog-A circuit admits such a representation.
-- Continuous circuit semantics remain a separate refinement obligation.
--
-- Objects: typed state spaces (a type X together with a validation
--   predicate; here the validation is carried by the codec).
-- Morphisms: composable, validated state transformations (functions
--   f : X -> Y that respect the validation, transported along the codec).
-- Identity and composition: the usual function identity and composition.
-- Symbolic-array representation: constructed ONLY on transformations
--   for which the codec (encoding/decoding) semantics are established.
--
-- Functor laws proved here:
--   F(id_X) = id_F(X)
--   F(g ∘ f) = F(g) ∘ F(f)
-- via the bijective encoding F(f) = encode_Y ∘ f ∘ decode_X.
--
-- No claim is made that the Verilog-A circuit (zeta_unfold_node)
-- admits this representation. That is a separate refinement obligation.

import Mathlib.Data.Fin.Basic
import Mathlib.Data.List.Basic

namespace ReimannOperatorChecked
namespace PrimeGas
namespace RedReferenceFunctor

/-- A codec: a bijective encoding between a state type `X` and a
    symbolic-array type `A`. `encode` and `decode` are inverse.
    This is the ONLY place where "symbolic-array representation"
    semantics are assumed; the functor is built on top of it. -/
structure Codec (X A : Type) where
  encode : X → A
  decode : A → X
  encode_decode : ∀ a, encode (decode a) = a
  decode_encode : ∀ x, decode (encode x) = x

/-- The functor transport: given a codec for X and a codec for Y,
    a state transformation f : X → Y is transported to the
    symbolic-array side as encode_Y ∘ f ∘ decode_X. -/
noncomputable def transport {X Y A B : Type}
    (cX : Codec X A) (cY : Codec Y B) (f : X → Y) : A → B :=
  fun a => cY.encode (f (cX.decode a))

/-- F(id_X) = id_F(X). Transporting the identity is the identity. -/
theorem transport_id {X A : Type} (cX : Codec X A) :
    transport cX cX (id : X → X) = (id : A → A) := by
  funext a
  simp [transport, cX.encode_decode]

/-- F(g ∘ f) = F(g) ∘ F(f). Transport respects composition.
    (Here g ∘ f is `Function.comp g f`, and the transported
    composition equals the composition of the transports.) -/
theorem transport_comp {X Y Z A B C : Type}
    (cX : Codec X A) (cY : Codec Y B) (cZ : Codec Z C)
    (f : X → Y) (g : Y → Z) :
    transport cX cZ (g ∘ f) = transport cY cZ g ∘ transport cX cY f := by
  funext a
  simp [transport, Function.comp, cY.decode_encode]

/- The transport is a functor on the reference category:
   `transport_id` and `transport_comp` are exactly the two functor
   laws (identity and composition are preserved). This is the
   reference functor. It is a statement about the codec transport,
   not about the Verilog-A circuit. -/

/-!
## Concrete instance: RED token state (refinement obligation)

The RED token alphabet has 9 tokens (00-08). A state is a token
index `Fin 9`. The symbolic-array representation is a list of
natural numbers (the BQN-style array).

A codec `Codec RedToken (List ℕ)` is NOT bijective on ALL lists:
`List ℕ` is larger than `Fin 9` (multi-element lists, values ≥ 9
have no preimage). The bijective codec must target the SUBTYPE of
valid token arrays (one-element lists with value < 9). Constructing
that subtype codec is a refinement obligation; it is NOT assumed
here and is left open (no incomplete proof).

The abstract functor above is complete and correct for any bijective
codec. The continuous circuit state (v, i) is NOT encoded here.
Encoding the continuous circuit state is the separate refinement
obligation.
-/

/-- The RED token state: a token index 0..8. -/
abbrev RedToken := Fin 9

/-- The valid token-array subtype: one-element lists with value < 9.
    A bijective `Codec RedToken TokenArray` is the refinement
    obligation; its construction is not attempted here. -/
def TokenArray := { l : List ℕ // l.length = 1 ∧ (l.headD 0) < 9 }

/-!
## Concrete codec: `Codec RedToken TokenArray` (A1–A3)

The token `k : Fin 9` encodes as the one-element list `[k.val]`;
a valid token array decodes as its head, which is `< 9` by the
subtype condition. Both inverse identities hold by construction.
-/

/-- Encode a token as the one-element list of its value. -/
def tokenEncode (k : RedToken) : TokenArray :=
  ⟨[k.val], by simp, k.isLt⟩

/-- Decode a token array as its head (which is `< 9` by validity). -/
def tokenDecode (a : TokenArray) : RedToken :=
  ⟨a.val.headD 0, a.property.2⟩

/-- `decode ∘ encode = id` on tokens: the head of `[k.val]` is `k.val`. -/
theorem tokenDecode_encode (k : RedToken) : tokenDecode (tokenEncode k) = k := by
  apply Fin.ext
  rfl

/-- `encode ∘ decode = id` on token arrays: a valid array has length 1,
    so it is `[head]` and re-encoding its head recovers it. -/
theorem tokenEncode_decode (a : TokenArray) : tokenEncode (tokenDecode a) = a := by
  obtain ⟨l, hl, hlt⟩ := a
  cases l with
  | nil => simp at hl
  | cons x xs =>
    cases xs with
    | nil => rfl
    | cons y ys => simp at hl

/-- The concrete RED token codec (A1, A2). -/
def redTokenCodec : Codec RedToken TokenArray where
  encode := tokenEncode
  decode := tokenDecode
  encode_decode := tokenEncode_decode
  decode_encode := tokenDecode_encode

/-- Functor identity law instantiated at the concrete codec (A3). -/
theorem redToken_transport_id :
    transport redTokenCodec redTokenCodec (id : RedToken → RedToken) =
      (id : TokenArray → TokenArray) :=
  transport_id redTokenCodec

/-- Functor composition law instantiated at the concrete codec (A3). -/
theorem redToken_transport_comp (f g : RedToken → RedToken) :
    transport redTokenCodec redTokenCodec (g ∘ f) =
      transport redTokenCodec redTokenCodec g ∘
        transport redTokenCodec redTokenCodec f :=
  transport_comp redTokenCodec redTokenCodec redTokenCodec f g

#print axioms redToken_transport_id
#print axioms redToken_transport_comp

end RedReferenceFunctor
end PrimeGas
end ReimannOperatorChecked