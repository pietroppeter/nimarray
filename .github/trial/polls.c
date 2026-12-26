/* What wgpuDevicePoll answers, all 32 bits of it, while the GPU works and after. */
#include "way.c"
int main(void) {
  narry_gpu_open();
  static char w[9999]; FILE *f = fopen("kernels/plain.wgsl", "rb"); long n = fread(w, 1, 9999, f);
  uint64_t k = narry_gpu_compile("p", 1, w, n), r[3] = {narry_gpu_room(1 << 22), narry_gpu_room(1 << 22), narry_gpu_room(1 << 22)};
  int32_t told[32] = {1024, 1024, 1024};
  for (int t = 0; t < 4; t++) {
    narry_gpu_run(k, r, 3, told, 32, 128, 128); narry_gpu_hand_over();
    unsigned first = wgpuDevicePoll(device, 0, NULL), v; int polls = 0;
    while (!((v = wgpuDevicePoll(device, 0, NULL)) & 255)) polls++;
    printf("polls: first %x, %d more, last %x\n", first, polls, v);
  }
}
