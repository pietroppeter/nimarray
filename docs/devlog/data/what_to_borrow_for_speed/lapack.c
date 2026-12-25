/* Times a LAPACK, whichever it is linked with, on tables of random numbers: -DF(x)=... says how it spells its names.
   `lapack 50 200` prints a line `what side milliseconds` for each question, the fastest run; with ONLY=solve in the
   environment, for that one. Built and run by measure.sh. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

extern int F(dgemm)(), F(dsyevd)(), F(dgesdd)(), F(dpotrf)(), F(dgesv)(), F(dgeqrf)(), F(dorgqr)();

static const char *questions[] = {"product", "solve", "cholesky", "qr", "eigh", "svd"};
static double *second, *work, *table, *left, *right, *values;
static int *places, *pivots, room, places_room, info, one = 1;

static double now(void) {
  struct timespec t;
  clock_gettime(CLOCK_MONOTONIC, &t);
  return t.tv_sec * 1e3 + t.tv_nsec / 1e6;
}

static void fill(long count, double *a) {
  long seed = 42;
  for (long i = 0; i < count; i++) {
    seed = seed * 16807 % 2147483647;
    a[i] = seed / 2147483647.0 * 2 - 1;
  }
}

static void ask(int question, int n) {           /* the answer goes over `table` */
  double nothing = 0, once = 1;
  switch (question) {
  case 0: F(dgemm)("N", "N", &n, &n, &n, &once, table, &n, second, &n, &nothing, left, &n, 1, 1); break;
  case 1: F(dgesv)(&n, &one, table, &n, pivots, values, &n, &info); break;
  case 2: F(dpotrf)("L", &n, table, &n, &info, 1); break;
  case 3:
    F(dgeqrf)(&n, &n, table, &n, values, work, &room, &info);
    F(dorgqr)(&n, &n, &n, table, &n, values, work, &room, &info);
    break;
  case 4: F(dsyevd)("V", "L", &n, table, &n, values, work, &room, places, &places_room, &info, 1, 1); break;
  case 5: F(dgesdd)("S", &n, &n, table, &n, values, left, &n, right, &n, work, &room, places, &info, 1); break;
  }
  if (info) { fprintf(stderr, "%s of side %d: info %d\n", questions[question], n, info); exit(1); }
}

int main(int count, char **sides) {
  for (int i = 1; i < count; i++) {
    int n = atoi(sides[i]);
    long size = (long)n * n;
    room = 20 * n * n + 400 * n + 1000;
    places_room = 50 * n + 100;
    double *given = malloc(size * 8), *asked = malloc(size * 8);
    second = malloc(size * 8); table = malloc(size * 8); left = malloc(size * 8); right = malloc(size * 8);
    values = malloc(n * 8); work = malloc(room * 8L); places = malloc(places_room * 4); pivots = malloc(n * 4);
    fill(size, given);
    fill(size, second);
    for (int question = 0; question < 6; question++) {
      if (getenv("ONLY") && strcmp(getenv("ONLY"), questions[question])) continue;
      for (int r = 0; r < n; r++)
        for (int c = 0; c < n; c++) {
          double x = given[r * n + c], turned = given[c * n + r];
          asked[r * n + c] = question == 4 ? (c < r ? turned : x)                          /* symmetric */
                           : question == 2 ? (x + turned) / 2 + (r == c ? 2 * n : 0) : x;  /* and with a heavy diagonal */
        }
      double fastest = 1e30, total = 0;
      for (int run = 0; run < 3 || (total < 150 && run < 2000); run++) {
        memcpy(table, asked, size * 8);
        fill(n, values);
        double start = now();
        ask(question, n);
        double took = now() - start;
        total += took;
        if (took < fastest) fastest = took;
      }
      printf("%s %d %.5f\n", questions[question], n, fastest);
    }
    free(given); free(asked); free(second); free(table); free(left); free(right); free(values); free(work); free(places); free(pivots);
  }
}
