#!/usr/bin/awk -f
# compile_red.awk — nonlinear RED reference model
# Behavioral sources realizing the governing equations
# Q(v) = C * g(v), g(v) = v * ln(1 + |v|/c)

BEGIN {
    C = 1e-12
    L = 1e-9
    c = 17.079468445347132
    print "* Nonlinear RED reference"
    print ".param C=" C " L=" L " c=" c
    print "Ccap v 0 Q=C*v*ln(1+abs(v)/c)"
    print "Lser i 0 " L
    print "Biv v 0 I=i"
    print "Bvi i 0 V=v*(1-ln(1+abs(v)/c))"
    print ".ic v=29.347340269379632 i=0"
    print ".tran 1p 100n"
    print ".end"
}
