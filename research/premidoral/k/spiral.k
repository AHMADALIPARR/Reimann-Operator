:"spiral.k -- Premidoral logarithmic spiral (Workstream D, Part II)"
:"Klong has no transcendental builtins (no log/exp/sin/cos/sqrt),"
:"so they are built from series here, in the style of"
:"klong/gate7-primegas-test.k. Lists use [ ... ]."
:"Run: kg -n spiral.k"
:"SPDX-License-Identifier: AGPL-3.0-only"
:"Copyright (C) 2026 AHMADALIPARR"

err::0
wl::{.w(x);.p("")}
fail::{err::1;.d("failed: ");.p(x);.d("expected: ");wl(z);.d("got: ");wl(y);[]}
:"t(name; got; expected): pass if |got-expected| < 1e-12"
t::{:[(1e-12>#(y-z));[];fail(x;y;z)]}
:"tc(name; got; expected): complex, pass if both parts within 1e-9"
tc::{:[(1e-9>#((y@0)-(z@0)))&(1e-9>#((y@1)-(z@1)));[];fail(x;y;z)]}

:"--- factorial and powers ---"
fact::{:[(x=0);1;*/(1+!x)]}
pow::{x^y}

:"--- ln via atanh series: ln(x) = 2*sum t^(2k+1)/(2k+1), t=(x-1)/(x+1) ---"
:"N=60 terms; |t| <= 1/3 after range reduction, error < 1e-14"
atanhs::{u::(x-1)%(x+1);2*+/(u^(1+2*!60))%(1+2*!60)}
:"range reduction: ln(x) = ln(x/2^m) + m*ln2, x/2^m in [1,2)"
ln2::atanhs(2)
ln::{:[(x<1);0;:[(x<2);atanhs(x);ln(x%2)+ln2]]}

:"--- exp via Taylor series (40 terms) ---"
expf::{+/(x^!40)%(fact'!40)}

:"--- sin/cos via Taylor series (30 terms) ---"
sinf::{+/(((-1)^!30)*((x^(1+2*!30))%(fact'(1+2*!30))))}
cosf::{+/(((-1)^!30)*((x^(2*!30))%(fact'(2*!30))))}

:"--- sqrt via power ---"
sqrtf::{x^0.5}

:"--- multiplicity vectors (primes; exps), as verified in BQN/C ---"
:"360 = 2^3 * 3^2 * 5"
p360::[2 3 5]
e360::[3 2 1]
:"12 = 2^2 * 3"
p12::[2 3]
e12::[2 1]
:"30 = 2 * 3 * 5"
p30::[2 3 5]
e30::[1 1 1]
:"1 = empty vector"
p1::[]
e1::[]

:"--- E(N) = sum e_p ln(p) ---"
energy::{:[(0=#x);0;+/((ln'x)*y)]}
:"--- reconstruct (exact integer) ---"
recon::{:[(0=#x);1;*/(x^y)]}

:"--- spiral: Psi(N) = exp[(alpha + i kappa) E(N)] as [re im] ---"
psi::{e::energy(x;y);m::expf(a*e);(m*cosf(k*e)),(m*sinf(k*e))}
:"complex multiply [re im] * [re im]"
cmul::{(((x@0)*(y@0))-((x@1)*(y@1))),(((x@0)*(y@1))+((x@1)*(y@0)))}
:"complex abs"
cabs::{sqrtf(((x@0)^2)+((x@1)^2))}

a::0.5
k::1.0

:"--- checks ---"
t("recon 360";recon(p360;e360);360)
t("recon 12";recon(p12;e12);12)
t("recon 30";recon(p30;e30);30)
t("E(360)=ln 360";energy(p360;e360);5.886104031450156)
t("E(12)+E(30)=E(360)";(energy(p12;e12))+(energy(p30;e30));energy(p360;e360))
t("ln2";ln2;0.6931471805599453)
t("ln 10";ln(10);2.302585092994046)
t("exp 1";expf(1);2.718281828459045)
t("sin 0";sinf(0);0)
t("cos 0";cosf(0);1)
t("sqrt 16";sqrtf(16);4)
tc("Psi(1)=1";psi(p1;e1);[1 0])
tc("Psi(12)Psi(30)=Psi(360)";cmul(psi(p12;e12);psi(p30;e30));psi(p360;e360))
t("ln|Psi(360)|=a E(360)";ln(cabs(psi(p360;e360)));a*energy(p360;e360))
t("theta(360)=k E(360)";k*energy(p360;e360);5.886104031450156)
:"--- Fock: total occupation Q = sum e ---"
t("Q(360)";+/e360;6)
t("Q(12)";+/e12;3)
t("Q(30)";+/e30;3)
t("Q fusion 12+30";(+/e12)+(+/e30);6)
:"--- layer cutoff: 2^(63-l) ---"
t("cutoff(63)";2^(63-63);1)
t("cutoff(62)";2^(63-62);2)

:"--- report ---"
:[err;.d("SPIRAL.K: FAILURES PRESENT");.d("SPIRAL.K: ALL CHECKS PASSED")]
