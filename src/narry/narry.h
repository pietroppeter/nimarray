/* narry's CPU backend as a library for C, and for anything that speaks to C.
 *
 *   nim r tools/library.nim                      writes build/libnarry.a and build/narry.h
 *   cc program.c build/libnarry.a -lm -lpthread
 *
 * The functions are the requests that a backend of narry answers, one for one. They are the engine under the
 * functions of the Array API standard, not those functions: two arrays that are added have one dtype already, and shapes
 * that broadcast. A Nim program does not call them by hand: it is built with -d:narryLibrary=build/libnarry.a.
 *
 * AN ARRAY is a handle. Every function that returns one gives you an array of your own, a view included: hand each back
 * with narry_free, once, in any order. A view keeps the numbers it reads alive.
 *
 * A FAILURE is a NULL where an array is returned, and a -1 where a yes (1) or a no (0) is. narry_error() then has the
 * message, until the next failure of the same thread. Nothing is ever thrown, and nothing stops the program.
 *
 * SHAPES are int64_t, one length per axis. STRIDES AND OFFSETS COUNT ITEMS, not bytes: multiply them by
 * narry_item_size(dtype) for NumPy, and use them as they are for DLPack.
 *
 * THREADS. Any thread may call. The library does one call at a time: another waits for its turn. An array that
 * one thread writes into while another reads it is a race of the program's.
 *
 * WHAT IS PROMISED. NARRY_ABI is the number of this interface, and narry_start() returns the number the library was
 * built with: if they differ, stop. The number rises whenever something that is here changes or goes. New functions, and
 * new codes at the end of a list, come without a new number. While narry is at version 0, any release may raise it.
 */
#ifndef NARRY_H
#define NARRY_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define NARRY_ABI 1

typedef struct narry_s *narry;

/* ---- codes: written by tools/library.nim --header, from the enums of narry */
typedef enum {
  NARRY_BOOL = 0, NARRY_INT8 = 1, NARRY_INT16 = 2, NARRY_INT32 = 3, NARRY_INT64 = 4,
  NARRY_UINT8 = 5, NARRY_UINT16 = 6, NARRY_UINT32 = 7, NARRY_UINT64 = 8, NARRY_FLOAT32 = 9,
  NARRY_FLOAT64 = 10, NARRY_COMPLEX64 = 11, NARRY_COMPLEX128 = 12
} narry_dtype_code;
typedef enum {
  NARRY_NEGATIVE = 0, NARRY_ABS = 1, NARRY_SQRT = 2, NARRY_FLOOR = 3, NARRY_CEIL = 4,
  NARRY_TRUNC = 5, NARRY_EXP = 6, NARRY_LOG = 7, NARRY_SIN = 8, NARRY_COS = 9,
  NARRY_LOGICAL_NOT = 10, NARRY_ROUND = 11, NARRY_ISNAN = 12, NARRY_ISFINITE = 13,
  NARRY_ISINF = 14, NARRY_SIGNBIT = 15, NARRY_SIGN = 16, NARRY_TAN = 17, NARRY_ASIN = 18,
  NARRY_ACOS = 19, NARRY_ATAN = 20, NARRY_SINH = 21, NARRY_COSH = 22, NARRY_TANH = 23,
  NARRY_ASINH = 24, NARRY_ACOSH = 25, NARRY_ATANH = 26, NARRY_EXPM1 = 27, NARRY_LOG1P = 28,
  NARRY_LOG2 = 29, NARRY_LOG10 = 30, NARRY_BITWISE_INVERT = 31, NARRY_POSITIVE = 32,
  NARRY_RECIPROCAL = 33, NARRY_CONJ = 34, NARRY_REAL = 35, NARRY_IMAG = 36
} narry_unary_op;
typedef enum {
  NARRY_ADD = 0, NARRY_SUBTRACT = 1, NARRY_MULTIPLY = 2, NARRY_DIVIDE = 3,
  NARRY_FLOOR_DIVIDE = 4, NARRY_REMAINDER = 5, NARRY_EQUAL = 6, NARRY_LESS = 7,
  NARRY_LESS_EQUAL = 8, NARRY_LOGICAL_AND = 9, NARRY_LOGICAL_OR = 10, NARRY_LOGICAL_XOR = 11,
  NARRY_MAXIMUM = 12, NARRY_MINIMUM = 13, NARRY_POW = 14, NARRY_ATAN2 = 15, NARRY_HYPOT = 16,
  NARRY_LOGADDEXP = 17, NARRY_COPYSIGN = 18, NARRY_NEXTAFTER = 19, NARRY_BITWISE_AND = 20,
  NARRY_BITWISE_OR = 21, NARRY_BITWISE_XOR = 22, NARRY_BITWISE_LEFT_SHIFT = 23,
  NARRY_BITWISE_RIGHT_SHIFT = 24, NARRY_COMPLEX = 25
} narry_binary_op;
typedef enum {
  NARRY_REDUCE_SUM = 0, NARRY_REDUCE_PROD = 1, NARRY_REDUCE_MAX = 2, NARRY_REDUCE_MIN = 3,
  NARRY_REDUCE_ANY = 4, NARRY_REDUCE_ALL = 5, NARRY_REDUCE_ARGMAX = 6, NARRY_REDUCE_ARGMIN = 7
} narry_reduce_op;
typedef enum {
  NARRY_COPY_IF_NEEDED = 0, NARRY_COPY_ALWAYS = 1, NARRY_COPY_NEVER = 2
} narry_copy_mode;
typedef enum {
  NARRY_ON_NEW = 0, NARRY_ON_FIRST = 1, NARRY_ON_SECOND = 2
} narry_place;
/* ---- end of the codes */

/* One number, and the dtype it is of: f for a float, f and im for a complex number, i for a signed integer and
 * a bool (0 or 1), u for an unsigned integer. */
typedef struct {
  uint8_t dtype;
  double f, im;
  int64_t i;
  uint64_t u;
} narry_scalar;

/* ---- The library */

/* Call it first, from one thread. It returns the library's NARRY_ABI. Calling it again does nothing. */
int narry_start(void);
int narry_abi(void);
const char *narry_version(void);      /* "0.1.2" */
const char *narry_error(void);
void narry_free(narry a);       /* NULL is fine */

/* ---- To make an array */

/* A new array in reading order, whose numbers are whatever was in memory: write them through narry_data. */
narry narry_new(int dtype, int ndim, const int64_t *shape);

/* An array on memory that is already there: nothing is copied, and a write through either is seen by the other.
 * `numbers` is the address of the first item, and must be aligned for the dtype. `strides` count items and may be negative
 * or 0; NULL is reading order. With `writeable` 0 the library never writes into it.
 * The memory must stay until `release(owner)` is called: when nobody reads it any more, the views of the array included. It is
 * called once, by the thread that gives the last array back, outside of the library's turn. It may be NULL.
 * On a failure `release` is not called: the memory is still yours. */
narry narry_borrow(int dtype, int ndim, const int64_t *shape, const int64_t *strides, void *numbers,
                         int writeable, void (*release)(void *owner), void *owner);

/* A new array with a copy of `numbers`, in reading order and wide: double for the floats, two double for a complex
 * number, int64_t for signed integers and bools, uint64_t for unsigned integers. */
narry narry_load(int dtype, int ndim, const int64_t *shape, const void *numbers);
/* The way back: writes the numbers of the array, in reading order and wide. */
int narry_values(narry a, void *numbers);

narry narry_fill(int dtype, int ndim, const int64_t *shape, const narry_scalar *number);
narry narry_copy(narry a);   /* in reading order, sharing nothing */

/* ---- What an array is */

int narry_dtype(narry a);
int narry_ndim(narry a);
void narry_shape(narry a, int64_t *shape);       /* writes ndim lengths */
void narry_strides(narry a, int64_t *strides);   /* writes ndim strides */
int64_t narry_offset(narry a);                   /* of the first item, in the memory it reads */
/* The address of the first item; NULL when there is none. It is good for as long as the array is yours. Several arrays may
 * read this memory, and nothing here stops a write into one that is read-only: ask narry_writeable. */
void *narry_data(narry a);
int narry_item_size(int dtype);                     /* in bytes; 0 for a dtype that is not one */
int narry_writeable(narry a);
void narry_lock(narry a);                        /* read-only from now on, for every array on this memory */
int narry_shares_memory(narry a, narry b);
narry narry_memory(narry a);                  /* all the memory it reads from, as one row, read-only */

/* ---- Item by item. The shapes broadcast; the dtypes of two arrays are the same: narry_astype makes them so. */

narry narry_unary(int op, narry a);
narry narry_binary(int op, narry a, narry b);
/* As narry_binary, and the answer may be written over `a` if `first` is 1, or over `b` if `second` is 1, when that is
 * faster and nobody else reads it. `place` says where it went: a narry_place. */
narry narry_binary_over(int op, narry a, narry b, int first, int second, int *place);
/* a = a op b, in place. 0, with nothing done, when this dtype and operation cannot: use narry_binary, narry_write. */
int narry_update(int op, narry a, narry b);
narry narry_astype(narry a, int dtype, int copy);   /* with `copy` 0, a view when the dtype is the same */
narry narry_select(narry condition, narry a, narry b);   /* the standard's `where` */

/* ---- One item, and writing into an array */

int narry_item(narry a, int count, const int64_t *index, narry_scalar *answer);
int narry_set_item(narry a, int count, const int64_t *index, const narry_scalar *number);
int narry_write(narry a, narry b);                          /* a[...] = b */
int narry_write_where(narry a, narry mask, narry b);     /* a[mask] = b */
/* Writes `b` at `places` (int64) of `axis`, which stand for that axis and the ones after it, `axes` in all. */
int narry_scatter(narry a, narry places, int axis, int axes, narry b);

/* ---- The same numbers in another shape: views, where they can be */

narry narry_reshape(narry a, int ndim, const int64_t *shape, int mode);   /* a narry_copy_mode */
narry narry_permute(narry a, int count, const int64_t *axes);
narry narry_slice(narry a, int axis, int64_t start, int64_t stop, int64_t step);   /* Python's, NARRY_UNSET for a part left out */
narry narry_pick(narry a, int axis, int64_t index);                       /* one item of an axis, which goes */
narry narry_broadcast_to(narry a, int ndim, const int64_t *shape);
narry narry_diagonal(narry a, int64_t offset);                            /* of each table of the last two axes */

#define NARRY_UNSET INT64_MIN

/* ---- Over an axis */

narry narry_reduce(int op, narry a, int count, const int64_t *axes, int keepdims);
narry narry_scan(int op, narry a, int axis);                /* a running sum or product */
narry narry_join(int count, const narry *parts, int axis);
narry narry_take(narry a, narry indices, int axis);      /* int64 positions, or a mask of bools */
narry narry_trues(narry mask);                              /* where a mask is true, as int64 */
narry narry_sort(narry a, int axis, int descending);
narry narry_argsort(narry a, int axis, int descending);
narry narry_search(narry sorted, narry probes, int right);
narry narry_matrix_product(narry a, narry b);

#ifdef __cplusplus
}
#endif
#endif
