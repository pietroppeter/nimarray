/* Times the kernels of a folder on products of float32 tables, and compares each answer with the plain kernel's.
   try KERNEL.wgsl... : the first is the plain one. It borrows narry's way to WebGPU, with two lines changed by build.sh. */
#include "way.c"
#include <math.h>
#include <time.h>
static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec * 1e3 + t.tv_nsec / 1e6; }
static char *slurp(const char *p, long *n) { FILE *f = fopen(p, "rb"); fseek(f, 0, SEEK_END); *n = ftell(f); rewind(f); char *b = malloc(*n + 1); if (fread(b, 1, *n, f) != (size_t)*n) exit(2); b[*n] = 0; fclose(f); return b; }
int main(int argc, char **argv) {
  static const int shapes[][3] = {{256,256,256},{512,512,512},{1024,1024,1024},{2048,2048,2048},{100000,32,8},{32,100000,8},{100000,32,32},{4096,256,256},{64,64,64}};
  if (!narry_gpu_open() || device == NULL) { puts(narry_gpu_problem()); return 1; }
  narry_gpu_patience(100000000);
  printf("gpu %s, %s, cooperative %d\n", narry_gpu_name(), narry_gpu_backend(), cooperative);
  for (size_t s = 0; s < sizeof shapes / sizeof shapes[0]; s++) {
    int m = shapes[s][0], k = shapes[s][1], n = shapes[s][2];
    size_t za = (size_t)m * k, zb = (size_t)k * n, zc = (size_t)m * n;
    float *a = malloc(za * 4), *b = malloc(zb * 4), *want = malloc(zc * 4), *got = malloc(zc * 4);
    unsigned r = 1;
    for (size_t i = 0; i < za; i++) { r = r * 1664525u + 1013904223u; a[i] = (float)(r >> 8) / 8388608.0f - 1; }
    for (size_t i = 0; i < zb; i++) { r = r * 1664525u + 1013904223u; b[i] = (float)(r >> 8) / 8388608.0f - 1; }
    uint64_t rooms[3] = {narry_gpu_room(za * 4), narry_gpu_room(zb * 4), narry_gpu_room(zc * 4)};
    narry_gpu_put(rooms[0], 0, a, za * 4); narry_gpu_put(rooms[1], 0, b, zb * 4);
    for (int trust = 0; trust < 2; trust++) for (int i = 1; i < argc; i++) {
      if (strstr(argv[i], "coop") && !cooperative) continue;
      if (getenv("SKIP") && atoi(getenv("SKIP")) < m && atoi(getenv("SKIP")) < k) continue;
      char name[300]; snprintf(name, sizeof name, "%s %d", argv[i], trust);
      long len; char *w = slurp(argv[i], &len); int cols, rows; sscanf(w, "// %d %d", &cols, &rows);
      if (strstr(argv[i], "coop") && (m % rows || n % cols || k % 8)) { free(w); continue; }   /* these write whole blocks only */
      unchecked = trust;
      uint64_t kernel = narry_gpu_kernel(name, strlen(name));
      if (!kernel) kernel = narry_gpu_compile(name, strlen(name), w, len);
      const char *p = narry_gpu_problem();
      if (!kernel || p[0]) { printf("%s: %s\n", name, p); continue; }
      int32_t told3[32] = {m, k, n, k, 1, n, 1};
      double best = 1e9;
      narry_gpu_wait();
      for (int t = 0; t < 7; t++) {
        if (t > 2 && best > 300) break;
        double at = now();
        narry_gpu_run(kernel, rooms, 3, told3, 32, (n + cols - 1) / cols, (m + rows - 1) / rows);
        narry_gpu_wait();
        double took = now() - at; if (took < best) best = took;
      }
      narry_gpu_get(rooms[2], 0, got, zc * 4);
      if (i == 1 && !trust) memcpy(want, got, zc * 4);
      double far = 0; size_t other = 0;
      for (size_t j = 0; j < zc; j++) { double d = fabs((double)got[j] - want[j]); if (d > far || d != d) far = d; other += got[j] != want[j]; }
      p = narry_gpu_problem();
      const char *slash = strrchr(argv[i], '/');
      printf("%6d x %6d x %4d  %-18s %-9s %9.2f ms  %7.1f GFlops  apart %.1e, %zu of %zu %s\n", m, k, n, slash ? slash + 1 : argv[i], trust ? "unchecked" : "checked",
             best, 2.0 * m * k * n / best / 1e6, far, other, zc, p);
      fflush(stdout); free(w);
    }
    for (int i = 0; i < 3; i++) narry_gpu_give_back(rooms[i]);
    free(a); free(b); free(want); free(got);
  }
}
