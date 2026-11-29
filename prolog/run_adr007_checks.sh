#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
# Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
# Run the ADR-007 pure ISO Prolog checker (from the repo root).
# Exits 0 only when every positive invariant passes and every
# negative control (mutation) is rejected.
set -u
cd "$(dirname "$0")/.." || exit 1
swipl prolog/adr007_check.pl
