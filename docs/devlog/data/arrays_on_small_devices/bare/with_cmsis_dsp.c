/* The same calculation with CMSIS-DSP: the shapes and the row means are the caller's work. */
#include "arm_math.h"
void say(int n);
int main(int argc, char **argv) {
  float32_t a[12], d[12], ones[3] = {1, 1, 1}, out[4], m;
  for (int i = 0; i < 12; i++) a[i] = i;
  for (int r = 0; r < 3; r++) { arm_mean_f32(a + 4 * r, 4, &m); arm_offset_f32(a + 4 * r, -m, d + 4 * r, 4); }
  arm_matrix_instance_f32 o = {1, 3, ones}, dm = {3, 4, d}, s = {1, 4, out};
  arm_mat_mult_f32(&o, &dm, &s);
  say((int)out[3]); return 0; }
