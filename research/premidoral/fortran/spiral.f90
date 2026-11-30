! spiral.f90 — Premidoral logarithmic spiral (Workstream D, Part II)
! SPDX-License-Identifier: AGPL-3.0-only
! Copyright (C) 2026 AHMADALIPARR
!
! E(N) = sum e_p ln(p) = ln(N); Psi(N) = exp[(alpha + i kappa) E(N)].
! Complex numbers as complex(kind=8). Exact integers retained as
! integer(kind=8) alongside the floating-point spiral coordinates.
module premidoral_spiral
  implicit none
  private
  public :: pm_energy, pm_psi, pm_theta, pm_logmag, pm_wrap_phase
  public :: pm_factor_360, pm_factor_12, pm_factor_30, pi
  real(kind=8), parameter :: pi = 3.14159265358979323846d0
contains
  ! Logarithmic energy from a multiplicity vector (primes, exps, n).
  pure function pm_energy(primes, exps, n) result(e)
    integer(kind=8), intent(in) :: primes(*), exps(*)
    integer, intent(in) :: n
    real(kind=8) :: e
    integer :: i
    e = 0.0d0
    do i = 1, n
      e = e + real(exps(i), kind=8) * log(real(primes(i), kind=8))
    end do
  end function pm_energy

  ! Normalised spiral map Psi(N) = exp[(alpha + i kappa) E(N)].
  pure function pm_psi(alpha, kappa, primes, exps, n) result(z)
    real(kind=8), intent(in) :: alpha, kappa
    integer(kind=8), intent(in) :: primes(*), exps(*)
    integer, intent(in) :: n
    complex(kind=8) :: z
    real(kind=8) :: e, m, th
    e = pm_energy(primes, exps, n)
    m = exp(alpha * e)
    th = kappa * e
    z = cmplx(m * cos(th), m * sin(th), kind=8)
  end function pm_psi

  ! Unwrapped phase theta(N) = kappa * E(N).
  pure function pm_theta(kappa, primes, exps, n) result(th)
    real(kind=8), intent(in) :: kappa
    integer(kind=8), intent(in) :: primes(*), exps(*)
    integer, intent(in) :: n
    real(kind=8) :: th
    th = kappa * pm_energy(primes, exps, n)
  end function pm_theta

  ! Log magnitude ln|Psi(N)| = alpha * E(N).
  pure function pm_logmag(alpha, primes, exps, n) result(lm)
    real(kind=8), intent(in) :: alpha
    integer(kind=8), intent(in) :: primes(*), exps(*)
    integer, intent(in) :: n
    real(kind=8) :: lm
    lm = alpha * pm_energy(primes, exps, n)
  end function pm_logmag

  ! Wrap a phase to (-pi, pi].
  pure function pm_wrap_phase(theta) result(w)
    real(kind=8), intent(in) :: theta
    real(kind=8) :: w
    w = mod(theta + pi, 2.0d0 * pi)
    if (w < 0.0d0) w = w + 2.0d0 * pi
    w = w - pi
  end function pm_wrap_phase

  ! Fixed multiplicity vectors (as verified in BQN/C/K).
  subroutine pm_factor_360(primes, exps, n)
    integer(kind=8), intent(out) :: primes(*), exps(*)
    integer, intent(out) :: n
    primes(1) = 2; primes(2) = 3; primes(3) = 5
    exps(1) = 3; exps(2) = 2; exps(3) = 1
    n = 3
  end subroutine pm_factor_360

  subroutine pm_factor_12(primes, exps, n)
    integer(kind=8), intent(out) :: primes(*), exps(*)
    integer, intent(out) :: n
    primes(1) = 2; primes(2) = 3
    exps(1) = 2; exps(2) = 1
    n = 2
  end subroutine pm_factor_12

  subroutine pm_factor_30(primes, exps, n)
    integer(kind=8), intent(out) :: primes(*), exps(*)
    integer, intent(out) :: n
    primes(1) = 2; primes(2) = 3; primes(3) = 5
    exps(1) = 1; exps(2) = 1; exps(3) = 1
    n = 3
  end subroutine pm_factor_30
end module premidoral_spiral

! Test driver: verifies E(N)=ln N, Psi(1)=1, Psi(NM)=Psi(N)Psi(M),
! ln|Psi|=alpha E, theta=kappa E, and phase wrap. Exit 0 iff all pass.
program test_spiral
  use premidoral_spiral
  implicit none
  integer :: fails = 0
  integer(kind=8) :: p360(3), e360(3), p12(2), e12(2), p30(3), e30(3)
  integer(kind=8) :: p1(1), e1(1)
  integer :: n360, n12, n30, n1
  real(kind=8) :: alpha, kappa, tol
  complex(kind=8) :: z1, z12, z30, z360, prod
  tol = 1.0d-12
  alpha = 0.5d0
  kappa = 1.0d0
  call pm_factor_360(p360, e360, n360)
  call pm_factor_12(p12, e12, n12)
  call pm_factor_30(p30, e30, n30)
  n1 = 0
  p1(1) = 0; e1(1) = 0

  call check("E(360)=ln 360", abs(pm_energy(p360, e360, n360) - log(360.0d0)) < tol)
  call check("E(12)+E(30)=E(360)", &
    abs((pm_energy(p12, e12, n12) + pm_energy(p30, e30, n30)) - pm_energy(p360, e360, n360)) < tol)
  z1 = pm_psi(alpha, kappa, p1, e1, n1)
  call check("Psi(1)=1 (re)", abs(real(z1) - 1.0d0) < tol)
  call check("Psi(1)=1 (im)", abs(aimag(z1)) < tol)
  z12 = pm_psi(alpha, kappa, p12, e12, n12)
  z30 = pm_psi(alpha, kappa, p30, e30, n30)
  z360 = pm_psi(alpha, kappa, p360, e360, n360)
  prod = z12 * z30
  call check("Psi(12)Psi(30)=Psi(360) (re)", abs(real(prod) - real(z360)) < tol)
  call check("Psi(12)Psi(30)=Psi(360) (im)", abs(aimag(prod) - aimag(z360)) < tol)
  call check("ln|Psi(360)|=alpha E", abs(log(abs(z360)) - pm_logmag(alpha, p360, e360, n360)) < tol)
  call check("theta(360)=kappa E", abs(pm_theta(kappa, p360, e360, n360) - kappa * pm_energy(p360, e360, n360)) < tol)
  call check("wrap(theta)=theta-2pi", &
    abs(pm_wrap_phase(pm_theta(kappa, p360, e360, n360)) - &
        (pm_theta(kappa, p360, e360, n360) - 2.0d0 * pi)) < tol)

  if (fails == 0) then
    write(*, '(A)') "SPIRAL.F90: ALL CHECKS PASSED"
  else
    write(*, '(A,I0,A)') "SPIRAL.F90: ", fails, " CHECKS FAILED"
  end if
  if (fails /= 0) stop 1
contains
  subroutine check(msg, ok)
    character(len=*), intent(in) :: msg
    logical, intent(in) :: ok
    if (ok) then
      write(*, '(A,A)') "ok: ", msg
    else
      write(*, '(A,A)') "FAIL: ", msg
      fails = fails + 1
    end if
  end subroutine check
end program test_spiral
