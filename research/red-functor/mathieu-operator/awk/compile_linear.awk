#!/usr/bin/awk -f
# compile_linear.awk — linearized RED two-state circuit
# Proper coupled integrators matching the Jacobian at regular equilibrium

BEGIN {
    C = 1e-12
    L = 1e-9
    gp = 1.632120558828558
    print "* Linearized RED model at regular nonzero equilibrium"
    print ".param C=" C " L=" L " gp=" gp
    print "* dv/dt = i / (C * gp)"
    print "* di/dt = v * (1 - gp) / L"
    print "Gv v 0 VALUE={i/(C*gp)}"
    print "Gi i 0 VALUE={v*(1-gp)/L}"
    print "Cv v 0 1"
    print "Ci i 0 1"
    print ".ic v=29.347340269379632 i=0"
    print ".tran 1p 10n UIC"
    print ".end"
}
