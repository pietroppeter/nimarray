/* NumPy's own LAPACK (lapack_lite) for a browser: the one function JavaScript calls, and the few of the C library that it needs.
   Built by measure.sh with clang, for WebAssembly, with nothing else. */
typedef __SIZE_TYPE__ size_t;

int lite_dgemm_(char *, char *, int *, int *, int *, double *, double *, int *, double *, int *, double *, double *, int *);
int lite_dsyevd_(char *, char *, int *, double *, int *, double *, double *, int *, int *, int *, int *);
int lite_dgesdd_(char *, int *, int *, double *, int *, double *, double *, int *, double *, int *, double *, int *, int *, int *);

int run(int question, int n, double *a, double *b, double *values, double *left, double *right, double *work, int room, int *places) {
  int info = 0, places_room = 50 * n + 100;
  double nothing = 0, once = 1;
  if (question == 0) lite_dgemm_("N", "N", &n, &n, &n, &once, a, &n, b, &n, &nothing, left, &n);
  if (question == 1) lite_dsyevd_("V", "L", &n, a, &n, values, work, &room, places, &places_room, &info);
  if (question == 2) lite_dgesdd_("S", &n, &n, a, &n, values, left, &n, right, &n, work, &room, places, &info);
  return info;
}

/* the C library, as much as is needed */
void *stderr;
int lite_xerbla_(char *name, int *which) { __builtin_trap(); }
void exit(int code) { __builtin_trap(); }
void abort(void) { __builtin_trap(); }
double sqrt(double x) { return __builtin_sqrt(x); }
float sqrtf(float x) { return __builtin_sqrtf(x); }
double floor(double x) { return __builtin_floor(x); }
double fabs(double x) { return __builtin_fabs(x); }
void *memcpy(void *to, const void *from, size_t n) { return __builtin_memcpy(to, from, n); }
void *memmove(void *to, const void *from, size_t n) { return __builtin_memmove(to, from, n); }
void *memset(void *to, int byte, size_t n) { return __builtin_memset(to, byte, n); }
size_t strlen(const char *s) { size_t n = 0; while (s[n]) n++; return n; }
int strcmp(const char *a, const char *b) { while (*a && *a == *b) a++, b++; return *a - *b; }
char *strcpy(char *to, const char *from) { char *start = to; while ((*to++ = *from++)); return start; }
void *malloc(size_t n) { return 0; }
void free(void *p) {}
int printf(const char *f, ...) { return 0; }
int sprintf(char *to, const char *f, ...) { return 0; }
int fprintf(void *file, const char *f, ...) { return 0; }
int fflush(void *file) { return 0; }
int putc(int c, void *file) { return 0; }
