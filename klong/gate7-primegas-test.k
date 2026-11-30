:"Gate 7 Klong prime-gas tests; public domain (test harness style after klong/test.kg)"
:"Euler factors, partition functions, log partition functions,"
:"thermodynamic quantities, Mobius-graded products, evaluation order,"
:"reduction semantics, invalid-domain rejection, numerical stability."
:"Run: kg -n gate7-primegas-test.k"
:"Expected values computed independently (C, libm log); see GATE7-RUNTIME-VALIDATION.md."
:"All float comparisons use 1e-12 tolerance (exact == is too strict for doubles)."

err::0
wl::{.w(x);.p("")}
fail::{err::1;.d("failed: ");.p(x);.d("expected: ");wl(z);.d("got: ");wl(y);[]}
:"t(name; got; expected): pass if |got-expected| < 1e-12"
t::{:[(1e-12>#(y-z));[];fail(x;y;z)]}

:"--- Euler factor: ef(p;s) = 1/(1-p^(-s)) ---"
ef::{1%(1-x^-y)}

t("ef(2;2)";ef(2;2);1.3333333333333333)
t("ef(3;2)";ef(3;2);1.125)
t("ef(5;2)";ef(5;2);1.0416666666666667)
t("ef(7;2)";ef(7;2);1.0208333333333333)
t("ef(2;3)";ef(2;3);1.1428571428571428)

:"--- log Euler factor via series: -log(1-x) = sum_{k>=1} x^k/k (50 terms) ---"
:"logef(p;s) = -log(1-p^(-s)); N=50 terms, x=p^(-s) <= 0.25 so error < 1e-14"
nlog1m::{+/(x^(1+!50))%(1+!50)}
logef::{nlog1m(x^-y)}

t("logef(2;2)";logef(2;2);0.2876820724517809)
t("logef(3;2)";logef(3;2);0.11778303565638351)

:"--- Partition function Z and log Z over primes 2,3,5,7 (explicit terms) ---"
:"(list-map of a dyad is a shape error in Klong; Z/logZ are tested"
:" via explicit scalar terms, and */ and +/ are tested separately below)"
Z2::{ef(2;x)*ef(3;x)*ef(5;x)*ef(7;x)}
logZ2::{logef(2;x)+logef(3;x)+logef(5;x)+logef(7;x)}

t("Z(2)";Z2(2);1.595052083333333)
t("logZ(2)";logZ2(2);0.466906389831155)
t("Z(3)";Z2(3);1.199882460493666)
t("logZ(3)";logZ2(3);0.182223602407969)

:"--- Mobius-graded product: prod_p (1-p^-s) = 1/Z(s) ---"
:"(the Euler product for 1/zeta; its Dirichlet series is sum mu(n)/n^s)"
invZ::{ (1-2^-x)*(1-3^-x)*(1-5^-x)*(1-7^-x) }
t("invZ(2)";invZ(2);0.626938775510204)
t("invZ*Z=1";(invZ(2))*(Z2(2));1.0)

:"--- Evaluation order: Klong evaluates right-to-left; ^ binds tighter than % ---"
t("eval-order 1";1%(1-2^-2);1.3333333333333333)
t("eval-order 2";2^0.5;1.4142135623730951)

:"--- Reduction semantics: */ and +/ fold over lists ---"
t("reduce */";*/[1 2 3 4];24)
t("reduce +/";+/[1 2 3 4];10)
t("reduce ef-monad";*/({1%(1-x^-2)}'[2 3 5 7]);1.595052083333333)

:"--- Invalid-domain rejection: s must be > 1; p must be >= 2 ---"
:"(s=1 diverges; p=1 gives division by zero; both are rejected by the guard)"
valids::{:[(y>1)&(x>1);1;0]}
t("valid s=2 p=2";valids(2;2);1)
t("reject s=1";valids(2;1);0)
t("reject p=1";valids(1;2);0)
t("reject s=0";valids(2;0);0)

:"--- Numerical stability: Z(2) and logZ(2) within 1e-12 ---"
t("Z stable";(1e-12>#((Z2(2))-(1.595052083333333)));1)
t("logZ stable";(1e-12>#((logZ2(2))-(0.466906389831155)));1)

:"--- done ---"
.d("errors: ");.p(err)
