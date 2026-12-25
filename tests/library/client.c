/* nimarray's library, used from C as nimarray.h says. `sh tools/librarytest.sh` builds and runs it. */
#include "nimarray.h"
#include <math.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define CHECK(e) do { if (!(e)) { printf("ERROR client.c:%d: %s (%s)\n", __LINE__, #e, nimarray_error()); exit(1); } } while (0)

static int told = 0;
static void tell(void *owner) { __atomic_add_fetch((int *)owner, 1, __ATOMIC_SEQ_CST); }

static double sum(nimarray a) {
  int64_t axes[8];
  int n = nimarray_ndim(a);
  for (int k = 0; k < n; k++) axes[k] = k;
  nimarray s = nimarray_reduce(NIMARRAY_REDUCE_SUM, a, n, axes, 0);
  CHECK(s != NULL && nimarray_ndim(s) == 0 && nimarray_dtype(s) == NIMARRAY_FLOAT64);
  double answer = *(double *)nimarray_data(s);
  nimarray_free(s);
  return answer;
}

static void numbers(void) {
  int64_t shape[2] = {2, 3}, got[2], swap[2] = {1, 0};
  double x[6] = {1, 2, 3, 4, 5, 6}, y[6];
  nimarray a = nimarray_load(NIMARRAY_FLOAT64, 2, shape, x);
  CHECK(a != NULL);
  nimarray t = nimarray_permute(a, 2, swap);
  nimarray_shape(t, got);
  CHECK(got[0] == 3 && got[1] == 2);
  nimarray_strides(t, got);
  CHECK(got[0] == 1 && got[1] == 3);
  CHECK(nimarray_shares_memory(a, t) == 1 && nimarray_data(a) == nimarray_data(t));
  nimarray_free(a);                       /* the view keeps the numbers */
  CHECK(nimarray_values(t, y) == 0 && y[1] == 4 && y[4] == 3);
  nimarray p = nimarray_binary(NIMARRAY_MULTIPLY, t, t);
  CHECK(sum(p) == 91);
  CHECK(nimarray_update(NIMARRAY_ADD, p, t) == 1 && sum(p) == 112);
  nimarray f = nimarray_astype(p, NIMARRAY_FLOAT32, 0);
  CHECK(nimarray_item_size(nimarray_dtype(f)) == 4 && ((float *)nimarray_data(f))[0] == 2.0f);
  int64_t at[2] = {2, 1};
  nimarray_scalar s;
  CHECK(nimarray_item(p, 2, at, &s) == 0 && s.dtype == NIMARRAY_FLOAT64 && s.f == 42);
  s.f = 0.5;
  CHECK(nimarray_set_item(p, 2, at, &s) == 0 && sum(p) == 70.5);
  nimarray back = nimarray_slice(p, 0, NIMARRAY_UNSET, NIMARRAY_UNSET, -1);
  CHECK(nimarray_offset(back) > 0);
  nimarray_free(back); nimarray_free(f); nimarray_free(p); nimarray_free(t);
  nimarray_free(NULL);

  nimarray n = nimarray_new(NIMARRAY_INT16, 1, shape + 1);
  int16_t *w = nimarray_data(n);
  for (int k = 0; k < 3; k++) w[k] = (int16_t)(100 * k);
  int64_t wide[3];
  CHECK(nimarray_values(n, wide) == 0 && wide[2] == 200);
  nimarray_free(n);
}

static void failures(void) {
  int64_t two = 2, three = 3;
  double x[3] = {1, 2, 3};
  nimarray a = nimarray_load(NIMARRAY_FLOAT64, 1, &two, x), b = nimarray_load(NIMARRAY_FLOAT64, 1, &three, x);
  CHECK(nimarray_binary(NIMARRAY_ADD, a, b) == NULL && strlen(nimarray_error()) > 10);
  CHECK(nimarray_binary(999, a, a) == NULL && strstr(nimarray_error(), "999") != NULL);
  CHECK(nimarray_load(99, 1, &two, x) == NULL && nimarray_item_size(99) == 0);
  nimarray_lock(a);
  CHECK(nimarray_writeable(a) == 0 && nimarray_write(a, a) == -1);
  CHECK(nimarray_borrow(NIMARRAY_FLOAT64, 1, &two, NULL, NULL, 1, tell, &told) == NULL && told == 0);
  nimarray_free(a); nimarray_free(b);
}

static void borrowed(void) {
  double x[6] = {1, 2, 3, 4, 5, 6};
  int64_t shape[2] = {2, 3}, steps[2] = {3, -1}, three = 3;
  told = 0;
  nimarray a = nimarray_borrow(NIMARRAY_FLOAT64, 2, shape, NULL, x, 1, tell, &told);
  CHECK(a != NULL && nimarray_data(a) == x && nimarray_writeable(a) == 1);
  x[0] = 10;
  CHECK(sum(a) == 30);
  CHECK(nimarray_update(NIMARRAY_ADD, a, a) == 1 && x[0] == 20 && x[5] == 12);
  nimarray row = nimarray_pick(a, 0, 1);
  nimarray_free(a);
  CHECK(told == 0 && *(double *)nimarray_data(row) == 8);
  nimarray_free(row);
  CHECK(told == 1);

  /* each row backwards: the first item is x[2], and the memory starts before it */
  nimarray b = nimarray_borrow(NIMARRAY_FLOAT64, 2, shape, steps, x + 2, 0, tell, &told);
  double y[6];
  CHECK(b != NULL && nimarray_data(b) == x + 2 && nimarray_values(b, y) == 0 && y[0] == x[2] && y[5] == x[3]);
  CHECK(nimarray_writeable(b) == 0 && nimarray_write(b, b) == -1);
  nimarray_free(b);
  CHECK(told == 2);

  float c[6] = {1, 2, 3, 4, 5, 6};        /* three complex numbers */
  nimarray z = nimarray_borrow(NIMARRAY_COMPLEX64, 1, &three, NULL, c, 1, NULL, NULL);
  nimarray im = nimarray_unary(NIMARRAY_IMAG, z);
  CHECK(im != NULL && nimarray_values(im, y) == 0 && y[0] == 2 && y[2] == 6);
  nimarray_free(z); nimarray_free(im);

  int64_t none = 0;
  nimarray e = nimarray_borrow(NIMARRAY_FLOAT64, 1, &none, NULL, NULL, 1, tell, &told);
  CHECK(e != NULL && nimarray_data(e) == NULL && sum(e) == 0);
  nimarray_free(e);
  CHECK(told == 3);
}

/* Threads that share one array, make views of it and give them back, and fail now and then. */
static nimarray shared;
static void *work(void *id) {
  long me = (long)id;
  int64_t n = 1000, other = 7;
  double x[7] = {0};
  for (int k = 0; k < 3000; k++) {
    nimarray v = nimarray_slice(shared, 0, me, NIMARRAY_UNSET, 2);
    nimarray d = nimarray_binary(NIMARRAY_ADD, v, v);
    int64_t len;
    nimarray_shape(d, &len);
    CHECK(len == (n - me + 1) / 2 && sum(d) == 2.0 * (double)len);
    if (k % 50 == 0) {
      nimarray w = nimarray_borrow(NIMARRAY_FLOAT64, 1, &other, NULL, x, 0, tell, &told);
      CHECK(nimarray_binary(NIMARRAY_ADD, shared, w) == NULL && strlen(nimarray_error()) > 10);
      nimarray_free(w);
    }
    nimarray_free(v); nimarray_free(d);
  }
  return NULL;
}

int main(void) {
  CHECK(nimarray_start() == NIMARRAY_ABI && nimarray_abi() == NIMARRAY_ABI && strlen(nimarray_version()) >= 5);
  numbers();
  failures();
  borrowed();
  int64_t n = 1000;
  nimarray_scalar one = {NIMARRAY_FLOAT64, 1.0, 0, 0, 0};
  shared = nimarray_fill(NIMARRAY_FLOAT64, 1, &n, &one);
  told = 0;
  pthread_t t[4];
  for (long k = 0; k < 4; k++) pthread_create(&t[k], NULL, work, (void *)k);
  for (int k = 0; k < 4; k++) pthread_join(t[k], NULL);
  CHECK(told == 240 && sum(shared) == 1000);
  nimarray_free(shared);
  printf("ok: a C program with nimarray %s\n", nimarray_version());
  return 0;
}
