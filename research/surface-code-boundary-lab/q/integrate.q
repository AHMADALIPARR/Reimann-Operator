/ SPDX-License-Identifier: AGPL-3.0-or-later
/ Copyright (C) 2026 SnapKitty Collective
/ Central entry. Loads adapters (which load the kernels).
/ No circular dependency.

\l adapters.q

full_system:{ run_adapters[] }
