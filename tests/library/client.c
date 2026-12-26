/* narry's library, used from C as narry.h says. `sh tools/librarytest.sh` builds and runs it. */
#include "narry.h"
#include <math.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define CHECK(e) do { if (!(e)) { printf("ERROR client.c:%d: %s (%s)\n", __LINE__, #e, narry_error()); exit(1); } } while (0)

static int told = 0;
static void tell(void *owner) { __atomic_add_fetch((int *)owner, 1, __ATOMIC_SEQ_CST); }

static double sum(narry a) {
  int64_t axes[8];
  int n = narry_ndim(a);
  for (int k = 0; k < n; k++) axes[k] = k;
  narry s = narry_reduce(NARRY_REDUCE_SUM, a, n, axes, 0);
  CHECK(s != NULL && narry_ndim(s) == 0 && narry_dtype(s) == NARRY_FLOAT64);
  double answer = *(double *)narry_data(s);
  narry_free(s);
  return answer;
}

static void numbers(void) {
  int64_t shape[2] = {2, 3}, got[2], swap[2] = {1, 0};
  double x[6] = {1, 2, 3, 4, 5, 6}, y[6];
  narry a = narry_load(NARRY_FLOAT64, 2, shape, x);
  CHECK(a != NULL);
  narry t = narry_permute(a, 2, swap);
  narry_shape(t, got);
  CHECK(got[0] == 3 && got[1] == 2);
  narry_strides(t, got);
  CHECK(got[0] == 1 && got[1] == 3);
  CHECK(narry_shares_memory(a, t) == 1 && narry_data(a) == narry_data(t));
  narry_free(a);                          /* the view keeps the numbers */
  CHECK(narry_values(t, y) == 0 && y[1] == 4 && y[4] == 3);
  narry p = narry_binary(NARRY_MULTIPLY, t, t);
  CHECK(sum(p) == 91);
  CHECK(narry_update(NARRY_ADD, p, t) == 1 && sum(p) == 112);
  narry f = narry_astype(p, NARRY_FLOAT32, 0);
  CHECK(narry_item_size(narry_dtype(f)) == 4 && ((float *)narry_data(f))[0] == 2.0f);
  int64_t at[2] = {2, 1};
  narry_scalar s;
  CHECK(narry_item(p, 2, at, &s) == 0 && s.dtype == NARRY_FLOAT64 && s.f == 42);
  s.f = 0.5;
  CHECK(narry_set_item(p, 2, at, &s) == 0 && sum(p) == 70.5);
  narry back = narry_slice(p, 0, NARRY_UNSET, NARRY_UNSET, -1);
  CHECK(narry_offset(back) > 0);
  narry_free(back); narry_free(f); narry_free(p); narry_free(t);
  narry_free(NULL);

  narry n = narry_new(NARRY_INT16, 1, shape + 1);
  int16_t *w = narry_data(n);
  for (int k = 0; k < 3; k++) w[k] = (int16_t)(100 * k);
  int64_t wide[3];
  CHECK(narry_values(n, wide) == 0 && wide[2] == 200);
  narry_free(n);
}

static void failures(void) {
  int64_t two = 2, three = 3;
  double x[3] = {1, 2, 3};
  narry a = narry_load(NARRY_FLOAT64, 1, &two, x), b = narry_load(NARRY_FLOAT64, 1, &three, x);
  CHECK(narry_binary(NARRY_ADD, a, b) == NULL && strlen(narry_error()) > 10);
  CHECK(narry_binary(999, a, a) == NULL && strstr(narry_error(), "999") != NULL);
  CHECK(narry_load(99, 1, &two, x) == NULL && narry_item_size(99) == 0);
  narry_lock(a);
  CHECK(narry_writeable(a) == 0 && narry_write(a, a) == -1);
  CHECK(narry_borrow(NARRY_FLOAT64, 1, &two, NULL, NULL, 1, tell, &told) == NULL && told == 0);
  narry_free(a); narry_free(b);
}

static void borrowed(void) {
  double x[6] = {1, 2, 3, 4, 5, 6};
  int64_t shape[2] = {2, 3}, steps[2] = {3, -1}, three = 3;
  told = 0;
  narry a = narry_borrow(NARRY_FLOAT64, 2, shape, NULL, x, 1, tell, &told);
  CHECK(a != NULL && narry_data(a) == x && narry_writeable(a) == 1);
  x[0] = 10;
  CHECK(sum(a) == 30);
  CHECK(narry_update(NARRY_ADD, a, a) == 1 && x[0] == 20 && x[5] == 12);
  narry row = narry_pick(a, 0, 1);
  narry_free(a);
  CHECK(told == 0 && *(double *)narry_data(row) == 8);
  narry_free(row);
  CHECK(told == 1);

  /* each row backwards: the first item is x[2], and the memory starts before it */
  narry b = narry_borrow(NARRY_FLOAT64, 2, shape, steps, x + 2, 0, tell, &told);
  double y[6];
  CHECK(b != NULL && narry_data(b) == x + 2 && narry_values(b, y) == 0 && y[0] == x[2] && y[5] == x[3]);
  CHECK(narry_writeable(b) == 0 && narry_write(b, b) == -1);
  narry_free(b);
  CHECK(told == 2);

  float c[6] = {1, 2, 3, 4, 5, 6};        /* three complex numbers */
  narry z = narry_borrow(NARRY_COMPLEX64, 1, &three, NULL, c, 1, NULL, NULL);
  narry im = narry_unary(NARRY_IMAG, z);
  CHECK(im != NULL && narry_values(im, y) == 0 && y[0] == 2 && y[2] == 6);
  narry_free(z); narry_free(im);

  int64_t none = 0;
  narry e = narry_borrow(NARRY_FLOAT64, 1, &none, NULL, NULL, 1, tell, &told);
  CHECK(e != NULL && narry_data(e) == NULL && sum(e) == 0);
  narry_free(e);
  CHECK(told == 3);
}

/* Threads that share one array, make views of it and give them back, and fail now and then. */
static narry shared;
static void *work(void *id) {
  long me = (long)id;
  int64_t n = 1000, other = 7;
  double x[7] = {0};
  for (int k = 0; k < 3000; k++) {
    narry v = narry_slice(shared, 0, me, NARRY_UNSET, 2);
    narry d = narry_binary(NARRY_ADD, v, v);
    int64_t len;
    narry_shape(d, &len);
    CHECK(len == (n - me + 1) / 2 && sum(d) == 2.0 * (double)len);
    if (k % 50 == 0) {
      narry w = narry_borrow(NARRY_FLOAT64, 1, &other, NULL, x, 0, tell, &told);
      CHECK(narry_binary(NARRY_ADD, shared, w) == NULL && strlen(narry_error()) > 10);
      narry_free(w);
    }
    narry_free(v); narry_free(d);
  }
  return NULL;
}

int main(void) {
  CHECK(narry_start() == NARRY_ABI && narry_abi() == NARRY_ABI && strlen(narry_version()) >= 5);
  numbers();
  failures();
  borrowed();
  int64_t n = 1000;
  narry_scalar one = {NARRY_FLOAT64, 1.0, 0, 0, 0};
  shared = narry_fill(NARRY_FLOAT64, 1, &n, &one);
  told = 0;
  pthread_t t[4];
  for (long k = 0; k < 4; k++) pthread_create(&t[k], NULL, work, (void *)k);
  for (int k = 0; k < 4; k++) pthread_join(t[k], NULL);
  CHECK(told == 240 && sum(shared) == 1000);
  narry_free(shared);
  printf("ok: a C program with narry %s\n", narry_version());
  return 0;
}
