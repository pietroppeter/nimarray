/* The two loops of browser_rows.js in WebAssembly, for the post "How array loops get fast":
   measure.sh compiles them with clang twice, without and with -msimd128. */
void add(double *restrict z, const double *restrict x, const double *restrict y, int n) {
  for (int k = 0; k < n; k++) z[k] = x[k] + y[k];
}
void addBytes(unsigned char *restrict z, const unsigned char *restrict x, const unsigned char *restrict y, int n) {
  for (int k = 0; k < n; k++) z[k] = (unsigned char)(x[k] + y[k]);
}
