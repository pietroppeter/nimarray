/* What a bare processor needs before main: a stack, the floating point unit switched on, and the C library's files
   sent to the emulator. Also the counters the post reads: instructions (a timer of the board, with -icount shift=0,
   ticks once every 40), the most memory in use at once, and the deepest stack. */
#include <stdint.h>
#include <stdlib.h>
#include <malloc.h>
#include <stdio.h>
extern int main(int, char**);
extern void initialise_monitor_handles(void);
extern uint32_t __stack_top, __stack_low, __heap_low, __heap_top;
#define TIMER ((volatile uint32_t*)0x40000000)

void* _sbrk(int n) {
  static char* at = 0;
  if (!at) at = (char*)&__heap_low;
  if (at + n > (char*)&__heap_top) return (void*)-1;
  char* was = at; at += n; return was;
}
static uint32_t used, most, pieces;
void* __real_malloc(size_t n); void __real_free(void* p); void* __real_realloc(void* p, size_t n); void* __real_calloc(size_t a, size_t b);
static void* took(void* p) { if (p) { used += malloc_usable_size(p); pieces++; if (used > most) most = used; } return p; }
void* __wrap_malloc(size_t n) { return took(__real_malloc(n)); }
void* __wrap_calloc(size_t a, size_t b) { return took(__real_calloc(a, b)); }
void __wrap_free(void* p) { if (p) used -= malloc_usable_size(p); __real_free(p); }
void* __wrap_realloc(void* p, size_t n) { if (p) used -= malloc_usable_size(p); return took(__real_realloc(p, n)); }
uint32_t memoryNow(void) { return used; }
uint32_t memoryMost(void) { return most; }
uint32_t memoryPieces(void) { return pieces; }
void memoryAgain(void) { most = used; pieces = 0; }
uint32_t ticks(void) { return 0xffffffffu - TIMER[1]; }
uint32_t stackMost(void) {
  uint32_t* p = &__stack_low; while (*p == 0xa5a5a5a5) p++;
  return (uint32_t)((char*)&__stack_top - (char*)p);
}
void reset(void) {
  *(volatile uint32_t*)0xE000ED88 |= 0xF << 20; __asm volatile("dsb; isb");
  uint32_t here; for (uint32_t* p = &__stack_low; p < &here - 16; p++) *p = 0xa5a5a5a5;
  TIMER[2] = 0xffffffff; TIMER[1] = 0xffffffff; TIMER[0] = 1;
  initialise_monitor_handles();
  exit(main(0, 0));
}
void fault(void) { static const char m[] = "FAULT\n"; __asm volatile("mov r0,#4\n mov r1,%0\n bkpt 0xab\n mov r0,#0x18\n ldr r1,=0x20023\n bkpt 0xab" :: "r"(m) : "r0","r1"); for(;;); }
__attribute__((section(".vectors"), used)) void* const vectors[16] = { &__stack_top, reset, fault, fault, fault, fault, fault };
void _init(void) {} void _fini(void) {}
