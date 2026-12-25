// Two loops for a browser, compiled to WebAssembly with instructions that take two floats at a time:
//   clang --target=wasm32 -O3 -msimd128 -mbulk-memory -nostdlib -Wl,--no-entry -Wl,--export=product,--export=exps,--export=__heap_base -o kernels.wasm kernels.c
// The product keeps the order of the sums of the library's own loop, so the answers have the same bits.
#include <wasm_simd128.h>

void product(int n, int k, int m, const double *restrict x, const double *restrict y, double *restrict z) {
  for (int i = 0; i < n * m; i++) z[i] = 0;
  if (m == 1) {
    for (int r = 0; r < n; r++) {
      double s = 0;
      for (int j = 0; j < k; j++) s += x[r * k + j] * y[j];
      z[r] = s;
    }
    return;
  }
  for (int start = 0; start < k; start += 64) {
    int stop = start + 64 < k ? start + 64 : k;
    for (int r = 0; r < n; r++) {
      double *restrict row = z + r * m;
      int j = start;
      for (; j + 4 <= stop; j += 4) {
        const double *y0 = y + j * m, *y1 = y0 + m, *y2 = y1 + m, *y3 = y2 + m;
        double x0 = x[r * k + j], x1 = x[r * k + j + 1], x2 = x[r * k + j + 2], x3 = x[r * k + j + 3];
        for (int c = 0; c < m; c++) row[c] = (((row[c] + x0 * y0[c]) + x1 * y1[c]) + x2 * y2[c]) + x3 * y3[c];
      }
      for (; j < stop; j++)
        for (int c = 0; c < m; c++) row[c] += x[r * k + j] * y[j * m + c];
    }
  }
}

// e^x as in lent.nim, two at a time, over the numbers themselves. Good from -708 to 709: enough for a measurement.
void exps(double *x, int n) {
  const v128_t shift = wasm_f64x2_splat(6755399441055744.0), one = wasm_f64x2_splat(1.0);
  static const double c[] = {1.0 / 479001600, 1.0 / 39916800, 1.0 / 3628800, 1.0 / 362880, 1.0 / 40320, 1.0 / 5040,
                             1.0 / 720, 1.0 / 120, 1.0 / 24, 1.0 / 6, 0.5, 1.0, 1.0};
  for (int i = 0; i < n; i += 2) {
    v128_t v = i + 1 < n ? wasm_v128_load(x + i) : wasm_f64x2_splat(x[i]);
    v128_t t = wasm_f64x2_add(wasm_f64x2_mul(v, wasm_f64x2_splat(1.4426950408889634)), shift);
    v128_t k = wasm_f64x2_sub(t, shift);
    v128_t r = wasm_f64x2_sub(wasm_f64x2_sub(v, wasm_f64x2_mul(k, wasm_f64x2_splat(6.93147180369123816490e-01))),
                              wasm_f64x2_mul(k, wasm_f64x2_splat(1.90821492927058770002e-10)));
    v128_t p = wasm_f64x2_splat(1.0 / 6227020800.0);
    for (int j = 0; j < 13; j++) p = wasm_f64x2_add(wasm_f64x2_mul(p, r), wasm_f64x2_splat(c[j]));
    v128_t power = wasm_i64x2_shl(wasm_i64x2_add(t, wasm_i64x2_splat(1023)), 52);
    p = wasm_f64x2_mul(p, power);
    if (i + 1 < n) wasm_v128_store(x + i, p); else x[i] = wasm_f64x2_extract_lane(p, 0);
  }
}
