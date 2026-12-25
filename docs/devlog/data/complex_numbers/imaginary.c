// What C makes of infinity times i, of a cast to a real type, and of an order. Printed by gcc 13.3:
//   nan + inf i, no imaginary type, CMPLX: 0 + inf i, cast: 1
// With -DORDER it does not compile: "invalid operands to binary <".
// gcc imaginary.c -o imaginary -lm && ./imaginary
#include <complex.h>
#include <math.h>
#include <stdio.h>

int main(void) {
  double complex z = INFINITY * I;
  printf("%s + %g i, ", isnan(creal(z)) ? "nan" : "a number", cimag(z));
#ifdef _Imaginary_I
  printf("an imaginary type, ");
#else
  printf("no imaginary type, ");
#endif
  double complex pair = CMPLX(0.0, INFINITY);
  printf("CMPLX: %g + %g i, ", creal(pair), cimag(pair));
  printf("cast: %g\n", (double)(1.0 + 2.0 * I));
#ifdef ORDER
  printf("%d\n", z < pair);
#endif
}
