/* What a compiler makes of a NaN when it is told that there are none: the same five lines, built without and with
   -ffast-math. fast.sh runs it, and fast.txt has what it printed. */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>

int main(int count, char **words) {
  double zero = atof(count > 1 ? words[1] : "0");       /* read when it runs, so that nothing is known before */
  double x = zero / zero;
  printf("x == x: %s, isnan(x): %s, x - x: %g, x * 0: %g\n", x == x ? "true" : "false", isnan(x) ? "true" : "false", fabs(x - x), fabs(x * 0));
}
