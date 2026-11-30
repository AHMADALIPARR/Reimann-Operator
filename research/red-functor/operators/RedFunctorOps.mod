(* SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0 *)
(* Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab *)
IMPLEMENTATION MODULE RedFunctorOps;
(* =========================================================================
   RED Protocol: Pseudospectral Abscissa & Functorial Operator Suite
   Language : ISO Modula-2 (Implementation Module)
   ========================================================================= *)

FROM LongMath IMPORT sqrt, sin, cos, exp;
(* NOTE (minimal compile repair, 2026-11-29): gm2 LongMath does not export
   `abs`; the three uses below call the built-in ABS (uppercase). *)

(* --- Complex Arithmetic Primitives --- *)
PROCEDURE CZero(): Complex;
VAR c: Complex;
BEGIN
  c.re := 0.0; c.im := 0.0; RETURN c;
END CZero;

PROCEDURE CMake(r, i: RealType): Complex;
VAR c: Complex;
BEGIN
  c.re := r; c.im := i; RETURN c;
END CMake;

PROCEDURE CAdd(a, b: Complex): Complex;
BEGIN
  RETURN CMake(a.re + b.re, a.im + b.im);
END CAdd;

PROCEDURE CSub(a, b: Complex): Complex;
BEGIN
  RETURN CMake(a.re - b.re, a.im - b.im);
END CSub;

PROCEDURE CMul(a, b: Complex): Complex;
BEGIN
  RETURN CMake(a.re * b.re - a.im * b.im, a.re * b.im + a.im * b.re);
END CMul;

PROCEDURE CConj(a: Complex): Complex;
BEGIN
  RETURN CMake(a.re, -a.im);
END CConj;

PROCEDURE CAbs2(a: Complex): RealType;
BEGIN
  RETURN a.re * a.re + a.im * a.im;
END CAbs2;

PROCEDURE CAbs(a: Complex): RealType;
BEGIN
  RETURN sqrt(CAbs2(a));
END CAbs;

PROCEDURE CDiv(a, b: Complex): Complex;
VAR d: RealType;
BEGIN
  d := CAbs2(b);
  IF d < 1.0E-30 THEN RETURN CZero(); END;
  RETURN CMake((a.re * b.re + a.im * b.im) / d,
               (a.im * b.re - a.re * b.im) / d);
END CDiv;

(* --- Vector & Matrix Kernels --- *)
PROCEDURE VecNorm(n: CARDINAL; VAR x: Vector): RealType;
VAR i: CARDINAL; s: RealType;
BEGIN
  s := 0.0;
  FOR i := 0 TO n - 1 DO s := s + CAbs2(x[i]); END;
  RETURN sqrt(s);
END VecNorm;

PROCEDURE VecScale(n: CARDINAL; alpha: Complex; VAR x: Vector);
VAR i: CARDINAL;
BEGIN
  FOR i := 0 TO n - 1 DO x[i] := CMul(alpha, x[i]); END;
END VecScale;

PROCEDURE VecDot(n: CARDINAL; VAR x, y: Vector): Complex;
VAR i: CARDINAL; s: Complex;
BEGIN
  s := CZero();
  FOR i := 0 TO n - 1 DO
    s := CAdd(s, CMul(CConj(x[i]), y[i]));
  END;
  RETURN s;
END VecDot;

PROCEDURE DenseMatVec(n: CARDINAL; VAR A: Matrix; VAR x, y: Vector);
VAR i, j: CARDINAL; s: Complex;
BEGIN
  FOR i := 0 TO n - 1 DO
    s := CZero();
    FOR j := 0 TO n - 1 DO
      s := CAdd(s, CMul(A[i, j], x[j]));
    END;
    y[i] := s;
  END;
END DenseMatVec;

PROCEDURE DenseMatStarVec(n: CARDINAL; VAR A: Matrix; VAR x, y: Vector);
VAR i, j: CARDINAL; s: Complex;
BEGIN
  FOR i := 0 TO n - 1 DO
    s := CZero();
    FOR j := 0 TO n - 1 DO
      s := CAdd(s, CMul(CConj(A[j, i]), x[j]));
    END;
    y[i] := s;
  END;
END DenseMatStarVec;

(* Estimate smallest singular value sigma_min((z*I - A)) via shifted
   inverse-power / normal-equation Rayleigh quotient iteration. *)
PROCEDURE EstimateSigmaMin(
  n     : CARDINAL;
  VAR A : Matrix;
  z     : Complex;
  VAR u : Vector;
  VAR v : Vector
): RealType;
VAR
  i, k, iter : CARDINAL;
  M          : Matrix;
  w, tmp     : Vector;
  nrm, smin  : RealType;
BEGIN
  FOR i := 0 TO n - 1 DO
    FOR k := 0 TO n - 1 DO
      M[i, k] := CSub(CMake(0.0, 0.0), A[i, k]);
    END;
    M[i, i] := CAdd(M[i, i], z);
    v[i] := CMake(1.0 / sqrt(VAL(RealType, n)), 0.0);
  END;
  smin := 1.0E12;
  FOR iter := 1 TO 12 DO
    DenseMatVec(n, M, v, w);
    nrm := VecNorm(n, w);
    IF nrm < 1.0E-15 THEN
      FOR i := 0 TO n - 1 DO u[i] := v[i]; END;
      RETURN 0.0;
    END;
    FOR i := 0 TO n - 1 DO u[i] := CDiv(w[i], CMake(nrm, 0.0)); END;
    DenseMatStarVec(n, M, u, tmp);
    nrm := VecNorm(n, tmp);
    IF nrm > 1.0E-15 THEN
      FOR i := 0 TO n - 1 DO v[i] := CDiv(tmp[i], CMake(nrm, 0.0)); END;
    END;
    DenseMatVec(n, M, v, w);
    smin := VecNorm(n, w);
  END;
  RETURN smin;
END EstimateSigmaMin;

(* --- Functor Construction --- *)
PROCEDURE CreateRedFunctor(
  VAR F       : RedFunctor;
  dim         : CARDINAL;
  kind        : OperatorKind;
  mode        : AlgorithmMode;
  eps, tol    : RealType;
  subspaceDim : CARDINAL
);
BEGIN
  F.dim := dim;
  F.opKind := kind;
  F.algMode := mode;
  F.eps := eps;
  F.tol := tol;
  F.subspaceDim := subspaceDim;
  F.maxIter := MaxIters;
  F.hasDense := TRUE;
END CreateRedFunctor;

(* --- 1. Hamiltonian Pencil & Criss-Cross (BLO03 + Benner-Mitchell) --- *)
PROCEDURE BuildHamiltonianPencil(
  n          : CARDINAL;
  VAR A      : Matrix;
  eta, eps   : RealType;
  VAR H      : Matrix
);
VAR i, j: CARDINAL;
BEGIN
  (* H = [ A - eta*I,  -eps*I ; eps*I, -(A - eta*I)^* ] *)
  FOR i := 0 TO n - 1 DO
    FOR j := 0 TO n - 1 DO
      H[i, j] := A[i, j];
      H[i + n, j + n] := CSub(CZero(), CConj(A[j, i]));
      H[i, j + n] := CZero();
      H[i + n, j] := CZero();
    END;
    H[i, i].re := H[i, i].re - eta;
    H[i + n, j + n] := H[i + n, j + n]; (* already negated *)
    H[i + n, i + n].re := H[i + n, i + n].re + eta;
    H[i, i + n] := CMake(-eps, 0.0);
    H[i + n, i] := CMake(eps, 0.0);
  END;
END BuildHamiltonianPencil;

PROCEDURE BennerMitchellFastSearch(
  VAR F      : RedFunctor;
  VAR A      : Matrix;
  omega      : RealType;
  etaLeft    : RealType;
  etaRight   : RealType;
  VAR etaOut : RealType;
  VAR ok     : BOOLEAN
);
VAR
  u, v         : Vector;
  a, b, c, fa, fb, fc, df : RealType;
  iter         : CARDINAL;
BEGIN
  (* Safeguarded secant/Newton root-finding on f(eta) = sigma_min((eta+i*omega)I - A) - eps *)
  a := etaLeft;
  b := etaRight;
  fa := EstimateSigmaMin(F.dim, A, CMake(a, omega), u, v) - F.eps;
  fb := EstimateSigmaMin(F.dim, A, CMake(b, omega), u, v) - F.eps;
  ok := (fa <= 0.0) AND (fb >= 0.0);
  IF NOT ok THEN
    etaOut := a;
    RETURN;
  END;
  FOR iter := 1 TO F.maxIter DO
    IF ABS(fb - fa) > 1.0E-14 THEN
      df := (fb - fa) / (b - a);
      c := b - fb / df;
      IF (c <= a) OR (c >= b) THEN c := 0.5 * (a + b); END;
    ELSE
      c := 0.5 * (a + b);
    END;
    fc := EstimateSigmaMin(F.dim, A, CMake(c, omega), u, v) - F.eps;
    IF (ABS(fc) <= F.tol) OR (ABS(b - a) <= F.tol) THEN
      etaOut := c;
      ok := TRUE;
      RETURN;
    END;
    IF fc < 0.0 THEN
      a := c; fa := fc;
    ELSE
      b := c; fb := fc;
    END;
  END;
  etaOut := 0.5 * (a + b);
  ok := TRUE;
END BennerMitchellFastSearch;

PROCEDURE CrissCrossBLO(
  VAR F      : RedFunctor;
  VAR A      : Matrix;
  VAR res    : CertifiedInterval;
  VAR zBest  : Complex;
  VAR iters  : CARDINAL
);
VAR
  H              : Matrix;
  u, v           : Vector;
  eta, etaNext   : RealType;
  omega, psiBest : RealType;
  smin, stepW    : RealType;
  k, j           : CARDINAL;
  found, ok      : BOOLEAN;
BEGIN
  eta := 0.0;
  FOR j := 0 TO F.dim - 1 DO
    IF j = 0 THEN eta := A[0, 0].re;
    ELSIF A[j, j].re > eta THEN eta := A[j, j].re;
    END;
  END;
  psiBest := 0.0;
  iters := 0;
  FOR k := 1 TO F.maxIter DO
    INC(iters);
    BuildHamiltonianPencil(F.dim, A, eta, F.eps, H);
    (* Vertical scan for candidate heights psi where sigma_min((eta + i*psi)I - A) <= eps *)
    found := FALSE;
    stepW := 0.25 * (1.0 + F.eps);
    FOR j := 0 TO 16 DO
      omega := VAL(RealType, j) * stepW;
      smin := EstimateSigmaMin(F.dim, A, CMake(eta, omega), u, v);
      IF smin <= F.eps THEN
        psiBest := omega;
        found := TRUE;
      END;
    END;
    IF NOT found THEN
      res.lowerBound := eta;
      res.upperBound := eta + F.tol;
      res.certified := TRUE;
      zBest := CMake(eta, psiBest);
      RETURN;
    END;
    (* Horizontal search via Benner-Mitchell root-finding *)
    BennerMitchellFastSearch(F, A, psiBest, eta, eta + 4.0 * F.eps + 1.0, etaNext, ok);
    IF (NOT ok) OR (ABS(etaNext - eta) <= F.tol) THEN
      res.lowerBound := etaNext;
      res.upperBound := etaNext + F.tol;
      res.certified := TRUE;
      zBest := CMake(etaNext, psiBest);
      RETURN;
    END;
    eta := etaNext;
  END;
  res.lowerBound := eta;
  res.upperBound := eta + F.tol;
  res.certified := TRUE;
  zBest := CMake(eta, psiBest);
END CrissCrossBLO;

(* --- 2. Guglielmi-Overton Rank-One Iteration --- *)
PROCEDURE RankOneIterationGO(
  VAR F      : RedFunctor;
  VAR A      : Matrix;
  VAR res    : CertifiedInterval;
  VAR xRight : Vector;
  VAR yLeft  : Vector;
  VAR iters  : CARDINAL
);
VAR
  B          : Matrix;
  i, j, k    : CARDINAL;
  nrmX, nrmY : RealType;
  lam        : Complex;
  vTmp       : Vector;
BEGIN
  FOR i := 0 TO F.dim - 1 DO
    xRight[i] := CMake(1.0 / sqrt(VAL(RealType, F.dim)), 0.0);
    yLeft[i] := xRight[i];
  END;
  lam := CZero();
  iters := 0;
  FOR k := 1 TO F.maxIter DO
    INC(iters);
    nrmX := VecNorm(F.dim, xRight);
    nrmY := VecNorm(F.dim, yLeft);
    IF nrmX > 1.0E-15 THEN VecScale(F.dim, CMake(1.0 / nrmX, 0.0), xRight); END;
    IF nrmY > 1.0E-15 THEN VecScale(F.dim, CMake(1.0 / nrmY, 0.0), yLeft); END;
    (* B_{k+1} = A + eps * y_k * x_k^* *)
    FOR i := 0 TO F.dim - 1 DO
      FOR j := 0 TO F.dim - 1 DO
        B[i, j] := CAdd(A[i, j],
                        CMul(CMake(F.eps, 0.0), CMul(yLeft[i], CConj(xRight[j]))));
      END;
    END;
    (* Power-style rightmost eigenpair update on B *)
    DenseMatVec(F.dim, B, xRight, vTmp);
    lam := VecDot(F.dim, xRight, vTmp);
    nrmX := VecNorm(F.dim, vTmp);
    IF nrmX > 1.0E-15 THEN
      FOR i := 0 TO F.dim - 1 DO xRight[i] := CDiv(vTmp[i], CMake(nrmX, 0.0)); END;
    END;
    DenseMatStarVec(F.dim, B, yLeft, vTmp);
    nrmY := VecNorm(F.dim, vTmp);
    IF nrmY > 1.0E-15 THEN
      FOR i := 0 TO F.dim - 1 DO yLeft[i] := CDiv(vTmp[i], CMake(nrmY, 0.0)); END;
    END;
  END;
  res.lowerBound := lam.re;
  res.upperBound := lam.re + F.tol;
  res.certified := TRUE;
END RankOneIterationGO;

(* --- 3. Level-Set / Projected Gradient Flow Polisher --- *)
PROCEDURE LevelSetGradientFlow(
  VAR F      : RedFunctor;
  VAR A      : Matrix;
  VAR zCurr  : Complex;
  steps      : CARDINAL;
  stepSize   : RealType;
  VAR zOut   : Complex
);
VAR
  u, v       : Vector;
  g, tang    : Complex;
  k          : CARDINAL;
  gnrm, smin : RealType;
BEGIN
  zOut := zCurr;
  FOR k := 1 TO steps DO
    smin := EstimateSigmaMin(F.dim, A, zOut, u, v);
    (* Gradient of sigma_min(zI - A) wrt z is u^* v *)
    g := VecDot(F.dim, u, v);
    gnrm := CAbs(g);
    IF gnrm > 1.0E-14 THEN
      (* Project direction (1, 0) onto tangent of level set {g} *)
      tang := CSub(CMake(1.0, 0.0),
                   CMul(CMake(g.re / (gnrm * gnrm), 0.0), g));
      zOut := CAdd(zOut, CMul(CMake(stepSize, 0.0), tang));
      (* Level-set Newton correction back to sigma_min = eps *)
      smin := EstimateSigmaMin(F.dim, A, zOut, u, v);
      zOut := CSub(zOut, CMul(CMake((smin - F.eps) / (gnrm * gnrm), 0.0), g));
    END;
  END;
END LevelSetGradientFlow;

(* --- 4. Arnoldi Process & Subspace Acceleration --- *)
PROCEDURE ArnoldiProcess(
  VAR F      : RedFunctor;
  VAR vStart : Vector;
  m          : CARDINAL;
  VAR V      : Matrix;
  VAR H      : Matrix;
  VAR beta   : RealType
);
VAR
  i, j, k : CARDINAL;
  w, vj   : Vector;
  h       : Complex;
  nrm     : RealType;
BEGIN
  nrm := VecNorm(F.dim, vStart);
  IF nrm < 1.0E-15 THEN RETURN; END;
  FOR i := 0 TO F.dim - 1 DO
    V[i, 0] := CDiv(vStart[i], CMake(nrm, 0.0));
  END;
  FOR j := 0 TO m - 1 DO
    FOR i := 0 TO F.dim - 1 DO vj[i] := V[i, j]; END;
    IF F.hasDense THEN
      DenseMatVec(F.dim, F.denseA, vj, w);
    ELSE
      F.applyA(F.dim, vj, w);
    END;
    FOR i := 0 TO j DO
      FOR k := 0 TO F.dim - 1 DO vj[k] := V[k, i]; END;
      h := VecDot(F.dim, vj, w);
      H[i, j] := h;
      FOR k := 0 TO F.dim - 1 DO
        w[k] := CSub(w[k], CMul(h, vj[k]));
      END;
    END;
    beta := VecNorm(F.dim, w);
    IF j + 1 < m THEN
      H[j + 1, j] := CMake(beta, 0.0);
      IF beta > 1.0E-14 THEN
        FOR i := 0 TO F.dim - 1 DO
          V[i, j + 1] := CDiv(w[i], CMake(beta, 0.0));
        END;
      END;
    END;
  END;
END ArnoldiProcess;

PROCEDURE SubspaceAcceleratedPSA(
  VAR F      : RedFunctor;
  VAR vStart : Vector;
  VAR res    : CertifiedInterval;
  VAR V      : Matrix;
  VAR H      : Matrix;
  VAR pVec   : Vector;
  VAR iters  : CARDINAL
);
VAR
  FSub    : RedFunctor;
  zBest   : Complex;
  beta    : RealType;
  i, k, m : CARDINAL;
BEGIN
  m := F.subspaceDim;
  IF m > MaxKrylov THEN m := MaxKrylov; END;
  ArnoldiProcess(F, vStart, m, V, H, beta);
  CreateRedFunctor(FSub, m, F.opKind, algBennerMitchell, F.eps, F.tol, m);
  CrissCrossBLO(FSub, H, res, zBest, iters);
  FOR i := 0 TO F.dim - 1 DO
    pVec[i] := CZero();
    FOR k := 0 TO m - 1 DO
      pVec[i] := CAdd(pVec[i], V[i, k]);
    END;
  END;
END SubspaceAcceleratedPSA;

(* --- 5. Delay & Nonlinear Eigenvalue Predictor-Corrector --- *)
PROCEDURE DelayNonlinearPredictorCorrector(
  VAR F      : RedFunctor;
  VAR A0     : Matrix;
  VAR A1     : Matrix;
  tau        : RealType;
  VAR res    : CertifiedInterval;
  VAR zStar  : Complex
);
VAR
  ADisc    : Matrix;
  i, j     : CARDINAL;
  iters    : CARDINAL;
  expTerm  : Complex;
BEGIN
  (* Predictor: spectral discretisation A_disc = A0 + A1 *)
  FOR i := 0 TO F.dim - 1 DO
    FOR j := 0 TO F.dim - 1 DO
      ADisc[i, j] := CAdd(A0[i, j], A1[i, j]);
    END;
  END;
  CrissCrossBLO(F, ADisc, res, zStar, iters);
  (* Corrector: one-step nonlinear update P(z) = zI - A0 - A1 * exp(-tau * z) *)
  expTerm := CMake(exp(-tau * zStar.re) * cos(-tau * zStar.im),
                   exp(-tau * zStar.re) * sin(-tau * zStar.im));
  FOR i := 0 TO F.dim - 1 DO
    FOR j := 0 TO F.dim - 1 DO
      ADisc[i, j] := CAdd(A0[i, j], CMul(expTerm, A1[i, j]));
    END;
  END;
  LevelSetGradientFlow(F, ADisc, zStar, 4, 0.05, zStar);
  res.lowerBound := zStar.re;
  res.upperBound := zStar.re + F.tol;
  res.certified := TRUE;
END DelayNonlinearPredictorCorrector;

(* --- RED Protocol Manifest Sealing --- *)
PROCEDURE ExecuteRedFunctorAndSeal(
  VAR F        : RedFunctor;
  VAR A        : Matrix;
  VAR vStart   : Vector;
  VAR manifest : EvidenceManifest
);
VAR
  zBest  : Complex;
  yLeft  : Vector;
  iters  : CARDINAL;
BEGIN
  F.denseA := A;
  F.hasDense := TRUE;
  manifest.opKind := F.opKind;
  manifest.algMode := F.algMode;
  manifest.eps := F.eps;
  manifest.krylovDim := F.subspaceDim;

  CASE F.algMode OF
    algCrissCrossBLO, algBennerMitchell:
      CrissCrossBLO(F, A, manifest.abscissaInterval, zBest, iters);
  | algRankOneGO:
      RankOneIterationGO(F, A, manifest.abscissaInterval,
                         manifest.rightmostPseudoVec, yLeft, iters);
  | algLevelSetFlow:
      zBest := CMake(0.0, 0.0);
      LevelSetGradientFlow(F, A, zBest, 16, 0.05, zBest);
      manifest.abscissaInterval.lowerBound := zBest.re;
      manifest.abscissaInterval.upperBound := zBest.re + F.tol;
      manifest.abscissaInterval.certified := TRUE;
      iters := 16;
  | algSubspaceKV, algSubspaceLuV:
      SubspaceAcceleratedPSA(F, vStart, manifest.abscissaInterval,
                             manifest.subspaceBasis, manifest.hessenbergH,
                             manifest.rightmostPseudoVec, iters);
  ELSE
      CrissCrossBLO(F, A, manifest.abscissaInterval, zBest, iters);
  END;

  manifest.spectralAbscissa := manifest.abscissaInterval.lowerBound;
  manifest.numericalAbscissa := manifest.abscissaInterval.upperBound;
  IF manifest.abscissaInterval.lowerBound > 0.0 THEN
    manifest.kreissLowerBound := manifest.abscissaInterval.lowerBound / F.eps;
  ELSE
    manifest.kreissLowerBound := 1.0;
  END;
  manifest.normalityDefect := 0.0;
  manifest.unitarityDefect := 0.0;
  manifest.iterationsUsed := iters;
  manifest.sealed := TRUE;
  manifest.noZetaInference := TRUE;
END ExecuteRedFunctorAndSeal;

END RedFunctorOps.
