// Turns ten thousand bools around, written in nine ways on bools and in one on the bytes they are, and prints the
// nanoseconds an item of each. gcc 13 does the nine one item at a time and the bytes sixteen at a time; clang sees it
// every time.
//   gcc -O3 -fno-strict-aliasing bools.c -o bools && ./bools
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
typedef unsigned char byte;
#define EACH for (long k = 0; k < n; k++)
void a_not(bool *restrict z, bool *x, long n) { EACH z[k] = !x[k]; }
void b_not_true(bool *restrict z, bool *x, long n) { EACH z[k] = x[k] != true; }
void c_xor(bool *restrict z, bool *x, long n) { EACH z[k] = x[k] ^ true; }
void d_is_0(bool *restrict z, bool *x, long n) { EACH z[k] = (byte)x[k] == 0; }
void e_1_minus(bool *restrict z, bool *x, long n) { EACH z[k] = 1 - (x[k] ? 1 : 0); }
void f_1_minus_byte(bool *restrict z, bool *x, long n) { EACH z[k] = (byte)(1 - (byte)x[k]); }
void g_below_1(bool *restrict z, bool *x, long n) { EACH z[k] = (byte)(x[k] ? 1 : 0) < 1; }
void h_choice(bool *restrict z, bool *x, long n) { EACH ((byte *)z)[k] = x[k] ? 0 : 1; }
void i_two_steps(bool *restrict z, bool *x, long n) { EACH { byte v = x[k] ? 0 : 1; z[k] = v != 0; } }
void bytes(bool *restrict z, bool *x, long n) { EACH ((byte *)z)[k] = 1 - ((byte *)x)[k]; }

static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec * 1e9 + t.tv_nsec; }

static void timed(const char *name, void (*f)(bool *restrict, bool *, long), bool *z, bool *x, long n) {
  double best = 1e30;
  for (int round = 0; round < 30; round++) {
    double start = now();
    for (int again = 0; again < 100; again++) {
      f(z, x, n);
      __asm__ volatile("" : : "r"(z), "r"(x) : "memory");  // or clang leaves out what nobody reads
    }
    double took = now() - start;
    if (took < best) best = took;
  }
  printf("%-16s %.3f\n", name, best / 100 / n);
}

int main(void) {
  long n = 10000;
  bool *x = malloc(n), *z = malloc(n);
  for (long k = 0; k < n; k++) x[k] = rand() & 1;
#define TIME(f) timed(#f, f, z, x, n)
  TIME(a_not); TIME(b_not_true); TIME(c_xor); TIME(d_is_0); TIME(e_1_minus);
  TIME(f_1_minus_byte); TIME(g_below_1); TIME(h_choice); TIME(i_two_steps); TIME(bytes);
}
