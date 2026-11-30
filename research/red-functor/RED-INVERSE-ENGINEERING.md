<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0 -->
<!-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->

# RED Inverse Engineering — (q, i) Resolution of the (0, 0) Obstruction

Inverse engineering the constitutive relation $q = C_{\text{base}} g(v)$ resolves the zero-state $(0,0)$ division-by-zero obstruction by transforming the singular $(v,i)$ ODE into a globally well-defined, separable Hamiltonian system in $(q,i)$ coordinates, which maps cleanly to pure rank-polymorphic array operations across all requested array languages.

## 1. Inverse-Engineering Resolution of the (0, 0) Obstruction

In the $(v, i)$ state form, $\frac{dv}{dt} = \frac{i}{C_{\text{base}} g'(v)}$ blows up at $v = 0$ because $g'(0) = 0$. Inverting the constitutive charge law $q(v) = C_{\text{base}} g(v) = C_{\text{base}} v \ln(|v|/c + 1)$ removes the division:

- **Global bijection:** Because $g(v)$ is odd, continuous, and strictly increasing ($g'(v) > 0$ for all $v \neq 0$), the inverse $v(q) = g^{-1}(q / C_{\text{base}})$ exists everywhere on $\mathbb{R}$.
- **Regularized $(q,i)$ state form:**

  $$\frac{dq}{dt} = i, \qquad \frac{di}{dt} = \frac{v(q)\,(1 - f(v(q)))}{L_{\text{base}}}, \qquad v(q) = g^{-1}(q / C_{\text{base}})$$

  At $(q, i) = (0, 0)$, both derivatives evaluate cleanly to $0$ without dividing by $g'(0)$, confirming $(0,0)$ as a true equilibrium of the DAE.
- **Why linearization still fails at $(0,0)$:** Near $q = 0$, $g(v) \sim \operatorname{sgn}(v)\frac{v^2}{c}$, so $v(q) \sim \operatorname{sgn}(q)\sqrt{\frac{c|q|}{C_{\text{base}}}}$. The $(q,i)$ vector field is $C^{0,1/2}$ Hölder continuous but not $C^1$: $\frac{\partial (di/dt)}{\partial q} \propto |q|^{-1/2} \to +\infty$ as $q \to 0$.
- **Conserved Hamiltonian & stability:** Multiplying $L_{\text{base}} \frac{di}{dt} = v(1 - f(v))$ by $i = C_{\text{base}} g'(v)\frac{dv}{dt}$ yields the exact first integral:

  $$H(q, i) = \tfrac{1}{2} L_{\text{base}} i^2 + U(v(q)), \qquad U(v) = -C_{\text{base}} \int_0^v s\,(1 - f(s))\, g'(s)\, ds$$

  At $v = 0$, $U(0) = 0$ is a local maximum (an unstable cusp-saddle). At $v_0 = \pm(e-1)c = \pm 29.347340\text{ V}$ ($q_0 = \pm 29.347340\text{ pC}$), $U(\pm v_0) = -1.105522 \times 10^{-10}\text{ J}$ are local minima (smooth centers with $\omega = 1.967994 \times 10^{10}\text{ rad/s}$), bounded by a homoclinic separatrix reaching $v_{\text{sep}} = \pm 41.976652\text{ V}$.

<svg viewBox="0 0 680 240" xmlns="http://www.w3.org/2000/svg">
  <style>
    :root {
      --lumi-ink: light-dark(#000000, #e0e0e0);
      --lumi-muted: light-dark(#5f6368, #9aa0a6);
      --lumi-dim: light-dark(#f2f0f0, #242528);
      --lumi-outline: light-dark(#727676, #9a9b9c);
      --lumi-grid: light-dark(#e3e3e3, #2d2f38);
      --lumi-curve: light-dark(#2575fc, #9dd2ff);
      --lumi-green: light-dark(#228a49, #50e389);
      --lumi-amber: light-dark(#997112, #f5d77f);
      --lumi-sans: 'Google Sans Flex', var(--font-family, 'Google Sans', sans-serif);
      --lumi-mono: 'Google Sans Code', ui-monospace, monospace;
    }
    text { font-weight: 400; stroke: none; }
    .t-l2 { font-family: var(--lumi-mono); font-size: 13px; font-style: italic; fill: var(--lumi-ink); }
    .t-l4 { font-family: var(--lumi-sans); font-size: 13px; fill: var(--lumi-muted); }
    .axis { fill: none; stroke: var(--lumi-outline); stroke-width: 1.25; }
    .grid { fill: none; stroke: var(--lumi-grid); stroke-width: 1; stroke-dasharray: 2 4; }
    .curve { fill: none; stroke: var(--lumi-curve); stroke-width: 2.25; stroke-linecap: round; }
    .sep { fill: none; stroke: var(--lumi-amber); stroke-width: 1.25; stroke-dasharray: 4 4; }
  </style>

  <!-- Legend -->
  <circle cx="190" cy="20" r="5" fill="var(--lumi-curve)"/>
  <text class="t-l2" x="202" y="20" dominant-baseline="central">Potential U(v)</text>
  <circle cx="330" cy="20" r="5" fill="var(--lumi-amber)"/>
  <text class="t-l2" x="342" y="20" dominant-baseline="central">Cusp Saddle (0,0)</text>
  <circle cx="500" cy="20" r="5" fill="var(--lumi-green)"/>
  <text class="t-l2" x="512" y="20" dominant-baseline="central">Centers (±29.35 V)</text>

  <!-- Gridlines -->
  <line class="grid" x1="80" y1="68" x2="620" y2="68"/>
  <line class="grid" x1="80" y1="120" x2="620" y2="120"/>
  <line class="grid" x1="80" y1="172" x2="620" y2="172"/>

  <!-- Separatrix U = 0 level -->
  <line class="sep" x1="128" y1="68" x2="572" y2="68"/>

  <!-- Axes -->
  <polyline class="axis" points="80,44 80,192 620,192"/>
  <text class="t-l4" x="68" y="68" text-anchor="end" dominant-baseline="central">0 J</text>
  <text class="t-l4" x="68" y="172" text-anchor="end" dominant-baseline="central">-0.11 nJ</text>

  <!-- Double-well potential U(v) -->
  <path class="curve" d="M 116 48 Q 124 60 128 68 C 155 125 190 172 220 172 C 258 172 300 68 350 68 C 400 68 442 172 480 172 C 510 172 545 125 572 68 Q 576 60 584 48"/>

  <!-- Equilibria markers -->
  <circle cx="350" cy="68" r="5" fill="var(--lumi-amber)"/>
  <circle cx="220" cy="172" r="5" fill="var(--lumi-green)"/>
  <circle cx="480" cy="172" r="5" fill="var(--lumi-green)"/>

  <!-- X-axis ticks & labels -->
  <text class="t-l4" x="128" y="210" text-anchor="middle">-41.98 V</text>
  <text class="t-l4" x="220" y="210" text-anchor="middle">-29.35 V</text>
  <text class="t-l4" x="350" y="210" text-anchor="middle">0 V</text>
  <text class="t-l4" x="480" y="210" text-anchor="middle">+29.35 V</text>
  <text class="t-l4" x="572" y="210" text-anchor="middle">+41.98 V</text>
  <text class="t-l2" x="350" y="230" text-anchor="middle">Voltage v (V)</text>
</svg>

## 2. Pure-Array Mathematical Formulation

Every operation acts uniformly on a rank-2 state tensor $X \in \mathbb{R}^{N \times 2}$ (rows = states, columns = $[q, i]$ or $[v, i]$) without scalar branches or loops:

- **Equilibria tensor:** $E_v = [0, +(e-1)c, -(e-1)c]^\top \otimes [1, 0] \in \mathbb{R}^{3 \times 2}$.
- **Elementwise constitutive maps:**

  $$f(v) = \ln(|v|/c + 1), \qquad g(v) = v\, f(v), \qquad g'(v) = f(v) + \frac{|v|}{|v| + c}$$

- **Branchless vectorized inverse** $v = g^{-1}(q / C_{\text{base}})$: Seed with the exact cusp asymptote $V_0 = \operatorname{sgn}(Y) \odot \sqrt{c \odot |Y|}$ ($Y = Q \oslash C_{\text{base}}$) and iterate $V_{k+1} = V_k - (g(V_k) - Y) \oslash \max(g'(V_k), \epsilon)$ (masked to $0$ where $Y = 0$).
- **Batched Jacobian tensor** $J \in \mathbb{R}^{2 \times 2 \times 2}$ over the two regular equilibria $V_{\text{reg}} = [+(e-1)c, -(e-1)c]$:

  $$J(v) = \begin{pmatrix} 0 & \dfrac{1}{C_{\text{base}}\, g'(v)} \\[6pt] \dfrac{1 - g'(v)}{L_{\text{base}}} & 0 \end{pmatrix}$$

## 3. Implementations Across Array Languages

### NumPy (Vectorized Rank-2 / Rank-3 Tensor Form)

```python
import numpy as np

C, L, Vref = 1e-12, 1e-9, 1.0
c = Vref * 2 * np.pi * np.e

f  = lambda v: np.log(np.abs(v) / c + 1.0)
g  = lambda v: f(v) * v
gp = lambda v: f(v) + np.abs(v) / (np.abs(v) + c)

def v_inv(q, iters=30):
    y = q / C
    v = np.sign(y) * np.sqrt(c * np.abs(y))
    for _ in range(iters):
        v = np.where(y != 0, v - (g(v) - y) / np.maximum(gp(v), 1e-30), 0.0)
    return v

def rhs_qi(Q_state):  # shape (N, 2)
    q, i = Q_state[..., 0], Q_state[..., 1]
    v = v_inv(q)
    return np.stack([i, v * (1.0 - f(v)) / L], axis=-1)

v_eq = np.array([0.0, (np.e - 1) * c, -(np.e - 1) * c])
Q_eq = np.stack([C * g(v_eq), np.zeros_like(v_eq)], axis=-1)  # (3, 2)
res  = rhs_qi(Q_eq)                                            # all zeros

# Batched Jacobians at regular equilibria (2, 2, 2)
gp_reg = gp(v_eq[1:])
J = np.zeros((2, 2, 2))
J[:, 0, 1] = 1.0 / (C * gp_reg)
J[:, 1, 0] = (1.0 - gp_reg) / L
eigs = np.linalg.eigvals(J)  # ±1.967994e10j rad/s
```

### Dex

```dex
C_base : Float = 1.0e-12
L_base : Float = 1.0e-9
c_const : Float = 2.0 * pi * exp 1.0

def f_shift (v : Float) : Float = log (abs v / c_const + 1.0)
def g_map   (v : Float) : Float = f_shift v * v
def gp_map  (v : Float) : Float = f_shift v + abs v / (abs v + c_const)

-- Vectorized over any index type n => (q, i)
def v_from_q {n} (q : n => Float) : n => Float =
  for idx.
    y = q.idx / C_base
    v0 = select (y >= 0.0) 1.0 (-1.0) * sqrt (c_const * abs y)
    yield_state v0 \v_ref.
      for _ : Fin 30.
        v = get v_ref
        v_ref := select (y == 0.0) 0.0 (v - (g_map v - y) / max (gp_map v) 1.0e-30)

def rhs_qi {n} (x : n => Fin 2 => Float) : n => Fin 2 => Float =
  v = v_from_q (for idx. x.idx.(0@_))
  for idx. [x.idx.(1@_), v.idx * (1.0 - f_shift v.idx) / L_base]

-- Regular equilibria Jacobian tensor: Fin 2 => Fin 2 => Fin 2 => Float
v_reg : Fin 2 => Float = [(exp 1.0 - 1.0) * c_const, -(exp 1.0 - 1.0) * c_const]
J_reg : Fin 2 => Fin 2 => Fin 2 => Float =
  for k.
    gpv = gp_map v_reg.k
    [[0.0, 1.0 / (C_base * gpv)], [(1.0 - gpv) / L_base, 0.0]]
```

### BQN

```bqn
C ← 1e¯12 ⋄ L ← 1e¯9 ⋄ c ← 2×π×⋆1
F  ← {•math.Log 1+(|𝕩)÷c}
G  ← {𝕩×F 𝕩}
Gp ← {(F 𝕩)+(|𝕩)÷c+|𝕩}

# Branchless inverse v = g⁻¹(q/C) over arbitrary-rank array q
VInv ← {y←𝕩÷C ⋄ {(y≠0)×𝕩-((G 𝕩)-y)÷1e¯30⌈Gp 𝕩}⍟30 (×y)×√c×|y}

# State RHS on N×2 matrix [q, i]
RhsQI ← {q‿i←<˘⍉𝕩 ⋄ v←VInv q ⋄ ⍉i≍v×(1-F v)÷L}

vEq ← 0‿1‿¯1 × c×¯1+⋆1
qEq ← (C×G vEq) ≍ 0˙¨vEq   # 3×2 equilibria array
J   ← {gp←Gp 𝕩 ⋄ ⍉>⟨0‿((÷C×gp)), ((1-gp)÷L)‿0⟩}¨ 1↓vEq
```

### K (ngn/k) & KCL Array Incidence Operator

In circuit form, KCL at the single node is the incidence-sum $A\, i_{\text{branch}} = i_C - i_L = 0$, which reduces directly to the rank-1/rank-2 array law in K:

```k
C:1e-12; L:1e-9; c:2*3.141592653589793*%1
f:{log 1+(abs x)%c}
g:{x*f x}
gp:{(f x)+(abs x)%c+abs x}

/ Vectorized Newton inverse v = g^-1(q/C)
vinv:{[q] y:q%C; v:(sign y)*sqrt c*abs y; 30{[y;v] (y~0){$[x;0;y]}'v-((g v)-y)%1e-30|gp v}[y]/v}

/ Pure-array RHS on state matrix X: (q_vec; i_vec)
rhsqi:{[x] v:vinv x 0; (x 1; v*(1-f v)%L)}

veq:(0;1;-1)*c*(exp 1)-1
jreg:{[v] p:gp v; ((0;1%C*p);((1-p)%L;0))}'1_veq
```

### Uiua

```uiua
C ← 1e-12
L ← 1e-9
c ← ×2×πₑ1
F  ← ₙ+1÷c⌵
G  ← ×F.
Gp ← +÷+c⌵⌵F.

# Branchless 30-step Newton inverse v = g⁻¹(q/C)
VInv ← (
  ÷C.          # y = q/C
  ×±⟜√×c⌵.     # v0 = sgn(y)*sqrt(c*|y|)
  ⍥(×≠0⟜(-÷↥1e-30Gp.⟜(-y G.)))30 # iterate over array
)

# Equilibria array and batched 2x2 Jacobians at ±(e-1)c
Veq ← ×0_1_¯1×c-1ₑ1
J   ← ≡(⊟⊟0÷×C Gp.⊟÷L-1 Gp.0) ↘1 Veq
```

### Wolfram Language

```wolfram
cBase = 10^-12; lBase = 10^-9; c = 2 Pi E;
f[v_]  := Log[Abs[v]/c + 1];
g[v_]  := f[v] v;
gp[v_] := f[v] + Abs[v]/(Abs[v] + c);

(* Vectorized Listable inverse v(q) *)
vInv[q_?NumericQ] := Module[{y = q/cBase, v},
  If[y == 0, 0., v = Sign[y] Sqrt[c Abs[y]];
    Nest[# - (g[#] - y)/Max[gp[#], 10^-30] &, v, 30]]];
SetAttributes[vInv, Listable];

rhsQI[states_?MatrixQ] := Module[{q = states[[All, 1]], i = states[[All, 2]], v},
  v = vInv[q];
  Transpose[{i, v (1 - f[v])/lBase}]
];

vEq = {0, (E - 1) c, -(E - 1) c};
qEq = Transpose[{cBase g[vEq], ConstantArray[0., 3]}];

(* Batched 2x2x2 Jacobian & eigenvalues at regular equilibria *)
jReg = Function[gpv, {{0, 1/(cBase gpv)}, {(1 - gpv)/lBase, 0}}] /@ gp[vEq[[2 ;; 3]]];
eigs = Eigenvalues /@ N[jReg, 16]
```

## Note

Added as provided (2026-11-29). The code blocks are source as given, not kernel-verified. The four display equations were filled in from the document's own code definitions (f, g, g', rhs_qi, Jacobian entries) at the operator's direction ("take on the debt", 2026-11-29). Implementations extracted to `inverse-engineering/` (red_qi_numpy.py, red_qi.dex, red_qi.bqn, red_qi.k, red_qi.ua, red_qi.wl).
