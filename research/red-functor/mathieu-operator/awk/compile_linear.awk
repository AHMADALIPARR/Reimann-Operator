#!/usr/bin/awk -f
# compile_linear.awk — linearized RED two-state circuit
# Parameters from RED-EQUILIBRIUM-INVESTIGATION.md

BEGIN {
    C = 1e-12
    L = 1e-9
    gp = 1.632120558828558
    print "* Linearized RED model at regular equilibrium"
    print ".param C=" C " L=" L " gp=" gp
    print "Cint v 0 {C*gp}"
    print "Lint i 0 {L}"
    print "Bdv v 0 I=i/(C*gp)"
    print "Bdi i 0 I=v*(1-gp)/L"
    print ".ic v=29.347340269379632 i=0"
    print ".tran 1p 10n"
    print ".end"
}
