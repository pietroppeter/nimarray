/* The start of a bare Cortex-M4 program, and a way to print one number through the emulator. */
#include <stdint.h>
extern int main(int, char **);
static void put(const char *s) { register int r0 __asm__("r0") = 4; register const char *r1 __asm__("r1") = s; __asm__ volatile("bkpt 0xAB" : : "r"(r0), "r"(r1) : "memory"); }
void say(int n) { char b[13]; int i = 11; b[12] = 0; b[11] = '\n'; unsigned u = n < 0 ? -n : n; do { b[--i] = '0' + u % 10; u /= 10; } while (u); if (n < 0) b[--i] = '-'; put(b + i); }
void Reset(void) { extern uint32_t _sbss, _ebss; *(volatile uint32_t *)0xE000ED88 |= 0xF << 20; for (uint32_t *p = &_sbss; p < &_ebss; p++) *p = 0; main(0, 0); __asm__ volatile("mov r0, #0x18\n ldr r1, =0x20026\n bkpt 0xAB" ::: "r0", "r1"); for (;;); }
__attribute__((section(".vec"), used)) const uint32_t vec[2] = { 0x20010000, (uint32_t)Reset };
