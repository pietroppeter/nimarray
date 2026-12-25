/* nimarray's CPU backend as a library for C, and for anything that speaks to C.
 *
 *   nim r tools/library.nim                      writes build/libnimarray.a and build/nimarray.h
 *   cc program.c build/libnimarray.a -lm -lpthread
 *
 * The functions are the requests that a backend of nimarray answers, one for one. They are the engine under the
 * functions of the Array API standard, not those functions: two arrays that are added have one dtype already, and shapes
 * that broadcast. A Nim program does not call them by hand: it is built with -d:nimarrayLibrary=build/libnimarray.a.
 *
 * AN ARRAY is a handle. Every function that returns one gives you an array of your own, a view included: hand each back
 * with nimarray_free, once, in any order. A view keeps the numbers it reads alive.
 *
 * A FAILURE is a NULL where an array is returned, and a -1 where a yes (1) or a no (0) is. nimarray_error() then has the
 * message, until the next failure of the same thread. Nothing is ever thrown, and nothing stops the program.
 *
 * SHAPES are int64_t, one length per axis. STRIDES AND OFFSETS COUNT ITEMS, not bytes: multiply them by
 * nimarray_item_size(dtype) for NumPy, and use them as they are for DLPack.
 *
 * THREADS. Any thread may call. The library does one call at a time: another waits for its turn. An array that
 * one thread writes into while another reads it is a race of the program's.
 *
 * WHAT IS PROMISED. NIMARRAY_ABI is the number of this interface, and nimarray_start() returns the number the library was
 * built with: if they differ, stop. The number rises whenever something that is here changes or goes. New functions, and
 * new codes at the end of a list, come without a new number. While nimarray is at version 0, any release may raise it.
 */
#ifndef NIMARRAY_H
#define NIMARRAY_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define NIMARRAY_ABI 1

typedef struct nimarray_s *nimarray;

/* ---- codes: written by tools/library.nim --header, from the enums of nimarray */
typedef enum {
  NIMARRAY_BOOL = 0, NIMARRAY_INT8 = 1, NIMARRAY_INT16 = 2, NIMARRAY_INT32 = 3, NIMARRAY_INT64 = 4,
  NIMARRAY_UINT8 = 5, NIMARRAY_UINT16 = 6, NIMARRAY_UINT32 = 7, NIMARRAY_UINT64 = 8, NIMARRAY_FLOAT32 = 9,
  NIMARRAY_FLOAT64 = 10, NIMARRAY_COMPLEX64 = 11, NIMARRAY_COMPLEX128 = 12
} nimarray_dtype_code;
typedef enum {
  NIMARRAY_NEGATIVE = 0, NIMARRAY_ABS = 1, NIMARRAY_SQRT = 2, NIMARRAY_FLOOR = 3, NIMARRAY_CEIL = 4,
  NIMARRAY_TRUNC = 5, NIMARRAY_EXP = 6, NIMARRAY_LOG = 7, NIMARRAY_SIN = 8, NIMARRAY_COS = 9,
  NIMARRAY_LOGICAL_NOT = 10, NIMARRAY_ROUND = 11, NIMARRAY_ISNAN = 12, NIMARRAY_ISFINITE = 13,
  NIMARRAY_ISINF = 14, NIMARRAY_SIGNBIT = 15, NIMARRAY_SIGN = 16, NIMARRAY_TAN = 17, NIMARRAY_ASIN = 18,
  NIMARRAY_ACOS = 19, NIMARRAY_ATAN = 20, NIMARRAY_SINH = 21, NIMARRAY_COSH = 22, NIMARRAY_TANH = 23,
  NIMARRAY_ASINH = 24, NIMARRAY_ACOSH = 25, NIMARRAY_ATANH = 26, NIMARRAY_EXPM1 = 27, NIMARRAY_LOG1P = 28,
  NIMARRAY_LOG2 = 29, NIMARRAY_LOG10 = 30, NIMARRAY_BITWISE_INVERT = 31, NIMARRAY_POSITIVE = 32,
  NIMARRAY_RECIPROCAL = 33, NIMARRAY_CONJ = 34, NIMARRAY_REAL = 35, NIMARRAY_IMAG = 36
} nimarray_unary_op;
typedef enum {
  NIMARRAY_ADD = 0, NIMARRAY_SUBTRACT = 1, NIMARRAY_MULTIPLY = 2, NIMARRAY_DIVIDE = 3,
  NIMARRAY_FLOOR_DIVIDE = 4, NIMARRAY_REMAINDER = 5, NIMARRAY_EQUAL = 6, NIMARRAY_LESS = 7,
  NIMARRAY_LESS_EQUAL = 8, NIMARRAY_LOGICAL_AND = 9, NIMARRAY_LOGICAL_OR = 10, NIMARRAY_LOGICAL_XOR = 11,
  NIMARRAY_MAXIMUM = 12, NIMARRAY_MINIMUM = 13, NIMARRAY_POW = 14, NIMARRAY_ATAN2 = 15, NIMARRAY_HYPOT = 16,
  NIMARRAY_LOGADDEXP = 17, NIMARRAY_COPYSIGN = 18, NIMARRAY_NEXTAFTER = 19, NIMARRAY_BITWISE_AND = 20,
  NIMARRAY_BITWISE_OR = 21, NIMARRAY_BITWISE_XOR = 22, NIMARRAY_BITWISE_LEFT_SHIFT = 23,
  NIMARRAY_BITWISE_RIGHT_SHIFT = 24, NIMARRAY_COMPLEX = 25
} nimarray_binary_op;
typedef enum {
  NIMARRAY_REDUCE_SUM = 0, NIMARRAY_REDUCE_PROD = 1, NIMARRAY_REDUCE_MAX = 2, NIMARRAY_REDUCE_MIN = 3,
  NIMARRAY_REDUCE_ANY = 4, NIMARRAY_REDUCE_ALL = 5, NIMARRAY_REDUCE_ARGMAX = 6, NIMARRAY_REDUCE_ARGMIN = 7
} nimarray_reduce_op;
typedef enum {
  NIMARRAY_COPY_IF_NEEDED = 0, NIMARRAY_COPY_ALWAYS = 1, NIMARRAY_COPY_NEVER = 2
} nimarray_copy_mode;
typedef enum {
  NIMARRAY_ON_NEW = 0, NIMARRAY_ON_FIRST = 1, NIMARRAY_ON_SECOND = 2
} nimarray_place;
/* ---- end of the codes */

/* One number, and the dtype it is of: f for a float, f and im for a complex number, i for a signed integer and
 * a bool (0 or 1), u for an unsigned integer. */
typedef struct {
  uint8_t dtype;
  double f, im;
  int64_t i;
  uint64_t u;
} nimarray_scalar;

/* ---- The library */

/* Call it first, from one thread. It returns the library's NIMARRAY_ABI. Calling it again does nothing. */
int nimarray_start(void);
int nimarray_abi(void);
const char *nimarray_version(void);   /* "0.1.2" */
const char *nimarray_error(void);
void nimarray_free(nimarray a);       /* NULL is fine */

/* ---- To make an array */

/* A new array in reading order, whose numbers are whatever was in memory: write them through nimarray_data. */
nimarray nimarray_new(int dtype, int ndim, const int64_t *shape);

/* An array on memory that is already there: nothing is copied, and a write through either is seen by the other.
 * `numbers` is the address of the first item, and must be aligned for the dtype. `strides` count items and may be negative
 * or 0; NULL is reading order. With `writeable` 0 the library never writes into it.
 * The memory must stay until `release(owner)` is called: when nobody reads it any more, the views of the array included. It is
 * called once, by the thread that gives the last array back, outside of the library's turn. It may be NULL.
 * On a failure `release` is not called: the memory is still yours. */
nimarray nimarray_borrow(int dtype, int ndim, const int64_t *shape, const int64_t *strides, void *numbers,
                         int writeable, void (*release)(void *owner), void *owner);

/* A new array with a copy of `numbers`, in reading order and wide: double for the floats, two double for a complex
 * number, int64_t for signed integers and bools, uint64_t for unsigned integers. */
nimarray nimarray_load(int dtype, int ndim, const int64_t *shape, const void *numbers);
/* The way back: writes the numbers of the array, in reading order and wide. */
int nimarray_values(nimarray a, void *numbers);

nimarray nimarray_fill(int dtype, int ndim, const int64_t *shape, const nimarray_scalar *number);
nimarray nimarray_copy(nimarray a);   /* in reading order, sharing nothing */

/* ---- What an array is */

int nimarray_dtype(nimarray a);
int nimarray_ndim(nimarray a);
void nimarray_shape(nimarray a, int64_t *shape);       /* writes ndim lengths */
void nimarray_strides(nimarray a, int64_t *strides);   /* writes ndim strides */
int64_t nimarray_offset(nimarray a);                   /* of the first item, in the memory it reads */
/* The address of the first item; NULL when there is none. It is good for as long as the array is yours. Several arrays may
 * read this memory, and nothing here stops a write into one that is read-only: ask nimarray_writeable. */
void *nimarray_data(nimarray a);
int nimarray_item_size(int dtype);                     /* in bytes; 0 for a dtype that is not one */
int nimarray_writeable(nimarray a);
void nimarray_lock(nimarray a);                        /* read-only from now on, for every array on this memory */
int nimarray_shares_memory(nimarray a, nimarray b);
nimarray nimarray_memory(nimarray a);                  /* all the memory it reads from, as one row, read-only */

/* ---- Item by item. The shapes broadcast; the dtypes of two arrays are the same: nimarray_astype makes them so. */

nimarray nimarray_unary(int op, nimarray a);
nimarray nimarray_binary(int op, nimarray a, nimarray b);
/* As nimarray_binary, and the answer may be written over `a` if `first` is 1, or over `b` if `second` is 1, when that is
 * faster and nobody else reads it. `place` says where it went: a nimarray_place. */
nimarray nimarray_binary_over(int op, nimarray a, nimarray b, int first, int second, int *place);
/* a = a op b, in place. 0, with nothing done, when this dtype and operation cannot: use nimarray_binary, nimarray_write. */
int nimarray_update(int op, nimarray a, nimarray b);
nimarray nimarray_astype(nimarray a, int dtype, int copy);   /* with `copy` 0, a view when the dtype is the same */
nimarray nimarray_select(nimarray condition, nimarray a, nimarray b);   /* the standard's `where` */

/* ---- One item, and writing into an array */

int nimarray_item(nimarray a, int count, const int64_t *index, nimarray_scalar *answer);
int nimarray_set_item(nimarray a, int count, const int64_t *index, const nimarray_scalar *number);
int nimarray_write(nimarray a, nimarray b);                          /* a[...] = b */
int nimarray_write_where(nimarray a, nimarray mask, nimarray b);     /* a[mask] = b */
/* Writes `b` at `places` (int64) of `axis`, which stand for that axis and the ones after it, `axes` in all. */
int nimarray_scatter(nimarray a, nimarray places, int axis, int axes, nimarray b);

/* ---- The same numbers in another shape: views, where they can be */

nimarray nimarray_reshape(nimarray a, int ndim, const int64_t *shape, int mode);   /* a nimarray_copy_mode */
nimarray nimarray_permute(nimarray a, int count, const int64_t *axes);
nimarray nimarray_slice(nimarray a, int axis, int64_t start, int64_t stop, int64_t step);   /* Python's, NIMARRAY_UNSET for a part left out */
nimarray nimarray_pick(nimarray a, int axis, int64_t index);                       /* one item of an axis, which goes */
nimarray nimarray_broadcast_to(nimarray a, int ndim, const int64_t *shape);
nimarray nimarray_diagonal(nimarray a, int64_t offset);                            /* of each table of the last two axes */

#define NIMARRAY_UNSET INT64_MIN

/* ---- Over an axis */

nimarray nimarray_reduce(int op, nimarray a, int count, const int64_t *axes, int keepdims);
nimarray nimarray_scan(int op, nimarray a, int axis);                /* a running sum or product */
nimarray nimarray_join(int count, const nimarray *parts, int axis);
nimarray nimarray_take(nimarray a, nimarray indices, int axis);      /* int64 positions, or a mask of bools */
nimarray nimarray_trues(nimarray mask);                              /* where a mask is true, as int64 */
nimarray nimarray_sort(nimarray a, int axis, int descending);
nimarray nimarray_argsort(nimarray a, int axis, int descending);
nimarray nimarray_search(nimarray sorted, nimarray probes, int right);
nimarray nimarray_matrix_product(nimarray a, nimarray b);

#ifdef __cplusplus
}
#endif
#endif
