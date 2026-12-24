/* The same cases asked of C99's complex numbers: gcc's `*` and `/`, which follow Annex G of
   the C standard, and the C library's functions. One line per case, name|real|imaginary. */
#include <complex.h>
#include <math.h>
#include <stdio.h>
#define SAY(name, z) do { double complex v = (z); printf("%s|%.17g|%.17g\n", name, creal(v), cimag(v)); } while (0)
int main(void) {
  volatile double big = INFINITY, zero = 0.0, minus = -0.0, none = NAN;
  volatile double complex a, b;
#define TWO(name, x, op, y) a = x; b = y; SAY(name, a op b)
#define C CMPLX
  TWO("mul cancel", C(1 + 2.220446049250313e-16, 1), *, C(1 - 1.1102230246251565e-16, 1));
  TWO("mul inf", C(big, 0), *, C(1, 0));
  TWO("mul inf inf", C(big, big), *, C(1, 1));
  TWO("mul inf nan", C(big, none), *, C(1, 1));
  TWO("div big", C(1, 0), /, C(1e200, 1e200));
  TWO("div small", C(1e-200, 1e-200), /, C(1e-200, 1e-200));
  TWO("div huge", C(1e308, 1e308), /, C(1e308, 1e308));
  TWO("div zero", C(1, 1), /, C(zero, zero));
  TWO("div inf", C(1, 1), /, C(big, big));
  SAY("abs big", cabs(C(3e200, 4e200)));
  SAY("abs inf nan", cabs(C(big, none)));
  SAY("sqrt above", csqrt(C(-4, zero)));
  SAY("sqrt below", csqrt(C(-4, minus)));
  SAY("sqrt big", csqrt(C(1e308, 1e308)));
  SAY("sqrt thin", csqrt(C(-1, 1e-10)));
  SAY("log above", clog(C(-1, zero)));
  SAY("log below", clog(C(-1, minus)));
  SAY("log zero", clog(C(zero, zero)));
  SAY("exp big", cexp(C(710, 1.5)));
  SAY("exp inf", cexp(C(-big, big)));
  SAY("pow square", cpow(C(1, 2), C(2, 0)));
  SAY("pow zero", cpow(C(0, 0), C(-1, 0)));
  SAY("tanh big", ctanh(C(800, 1)));
  SAY("asin above", casin(C(2, zero)));
  SAY("asin below", casin(C(2, minus)));
  SAY("atan small", catan(C(1e-10, 0)));
}
