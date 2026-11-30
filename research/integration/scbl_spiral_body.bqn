# scbl_spiral_body.bqn -- BQN side of the P4 premidoral spiral check (tail).
# SPDX-License-Identifier: AGPL-3.0-only
# Copyright (C) 2026 AHMADALIPARR
#
# This file is NOT runnable standalone. The runner concatenates
# research/premidoral/bqn/spiral.bqn + this file and runs the result,
# so Factor/Energy/Psi/Embed/Fuse are in scope. (This CBQN's •Import
# returns a file's value, not its namespace, so concatenation is the
# import.) Prints label/value lines for the pipeline driver. The
# spiral parameters are alpha=0, kappa=1, so Psi(N) = exp(i*ln N).

# Print numbers with an ASCII minus: CBQN •Fmt uses ¯ for negatives,
# which the C driver cannot parse as a float.
Fmt ← { s ← •Fmt 𝕩 ⋄ (('¯' = ⊑s)) ⊑ ⟨s, "-"∾1↓s⟩ }

e360 ← Energy (Factor 360)
e12 ← Energy (Factor 12)
e30 ← Energy (Factor 30)
r360 ← Reconstruct (Factor 360)
p360 ← ⟨0,1⟩ Psi 360
p12 ← ⟨0,1⟩ Psi 12
p30 ← ⟨0,1⟩ Psi 30
t360 ← TotalOcc (Factor 360)
emb62 ← ⊑ (62 Embed (Factor 360))
emb0 ← ⊑ (0 Embed (Factor 12))
fu ← (Factor 12) Fuse (Factor 30)
fue ← Energy fu
fuo ← TotalOcc fu

•Out "energy360 " ∾ Fmt e360
•Out "energy12 " ∾ Fmt e12
•Out "energy30 " ∾ Fmt e30
•Out "recon360 " ∾ Fmt r360
•Out "psi360_re " ∾ Fmt (⊑p360)
•Out "psi360_im " ∾ Fmt (1⊑p360)
•Out "psi12_re " ∾ Fmt (⊑p12)
•Out "psi12_im " ∾ Fmt (1⊑p12)
•Out "psi30_re " ∾ Fmt (⊑p30)
•Out "psi30_im " ∾ Fmt (1⊑p30)
•Out "totalocc360 " ∾ Fmt t360
•Out "embed62_ok " ∾ Fmt emb62
•Out "embed0_ok " ∾ Fmt emb0
•Out "fuse_energy " ∾ Fmt fue
•Out "fuse_occ " ∾ Fmt fuo
