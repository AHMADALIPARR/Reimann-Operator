% SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
% Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
%
% ADR-007 witness facts (ground data).
%
% These are the compact ground facts / witnesses emitted by the
% verifier / test harness (see haskell/ MTC.Verifier for the
% numerical side). The pure ISO Prolog checker in
% adr007_invariants.pl verifies them; it never computes matrices
% or spectra itself.
%
% Canonical Atlas instance: scope q = 4, modality T = 3,
% context O = 8. 96 classes, carrier dimension 24.

:- dynamic adr007_param/2.
:- dynamic status_tier/1.
:- dynamic claim_status/2.
:- dynamic claim_proven/1.
:- dynamic embed/2.
:- dynamic project/2.
:- dynamic state_count/2.
:- dynamic subalgebra_size/2.

% ADR-007 parameters (canonical Atlas instance).
adr007_param(scope, 4).
adr007_param(modality, 3).
adr007_param(context, 8).
adr007_param(class_count, 96).
adr007_param(carrier_dim, 24).
adr007_param(central_charge_mod8, 5).

% Status tiers (honesty discipline).
status_tier(open).
status_tier(some_true).
status_tier(build).

% Claims and their status.
%   open      -- asserted by no one; must never be marked proven.
%   some_true -- partially verified.
%   build     -- constructed and checked.
claim_status(carrier_dimension, some_true).
claim_status(content_addressing, some_true).
claim_status(mtc_axioms, build).
claim_status(universality_pu576, open).

% Claims asserted as proven (true). An open claim must never
% appear here; the honesty check rejects it if it does.
claim_proven(carrier_dimension).
claim_proven(content_addressing).
claim_proven(mtc_axioms).

% Content-addressing embedding: content -> code (kappa).
% Witness set: distinct contents map to distinct codes.
embed(a, 1).
embed(b, 2).
embed(c, 3).
embed(d, 4).
embed(e, 5).
embed(f, 6).

% Projection pi: code -> content (the left inverse of embed).
project(1, a).
project(2, b).
project(3, c).
project(4, d).
project(5, e).
project(6, f).

% State counts: two independent computations that must agree.
state_count(reported, 32).
state_count(recomputed, 32).

% Local subalgebra sizes: two independent computations that must
% agree.
subalgebra_size(reported, 976).
subalgebra_size(recomputed, 976).
