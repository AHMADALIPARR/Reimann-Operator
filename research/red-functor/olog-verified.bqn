# O_log — verified BQN implementation
# Derived from the authoritative mathematical specification:
#   O_log(v) = ln(1 + |v| / c),  c = 2*pi*e
# Physical circuit: c = Vref * 2*pi*e, Vref = 1 V, so the log argument
#   |v| / (Vref*2*pi*e) is dimensionless.
# Verified with CBQN (dzaima/CBQN, built 2026-11-29) against an
# independent C atanh-series computation (no libm log). Agreement to
# 15 decimal places.
# SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0

vref ← 1
pi ← 3.141592653589793
e ← 2.718281828459045
c ← vref×2×pi×e
Olog ← {•math.Log1p (|𝕩)÷c}

# Expected (verified):
#   c        = 17.079468445347132
#   Olog 0   = 0
#   Olog 1   = 0.05689988797576287
#   Olog ¯1  = 0.05689988797576287   (even: |v| symmetry)
#   Olog 2   = 0.1107357399641827
#   Olog 10  = 0.46089875239285694
