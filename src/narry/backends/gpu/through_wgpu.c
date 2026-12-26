/* The way from narry to a GPU: wgpu-native, the C library of WebGPU, behind the dozen calls that backends/gpu.nim needs.
   In C because WebGPU is asked with records full of pointers and answers through callbacks, which the two compilers of Nim
   write differently; what is left for them are numbers and handles.

   Nothing runs when it is asked for. A kernel is written on a list, and the list is handed to the GPU when it is long, or when
   somebody wants to read numbers. That is the only place that waits. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "wgpu.h"

#define SLOT 256                 /* what the kernels are told comes in pieces of so many bytes: what WebGPU allows two to be apart */
#define SLOTS 512                /* the pieces of one list */
#define LONG 256                 /* how many kernels are written on the list before it is handed over */
#define NAMES 1024               /* the drawers in which kernels are looked for */
#define KEPT (512u << 20)        /* how many bytes nobody uses are kept, to be used again */

typedef struct Room {            /* a piece of the GPU's memory */
  WGPUBuffer buffer;
  uint64_t bytes;
  uint64_t list;                 /* the last list that has a kernel which reads or writes it */
  struct Room *next;             /* the next one that nobody uses */
} Room;

typedef struct Kernel {          /* a kernel that was compiled, under the name of its recipe */
  WGPUComputePipeline pipeline;
  WGPUBindGroupLayout layout;
  struct Kernel *next;           /* the next one in the same drawer */
  size_t length;
  char name[];
} Kernel;

static WGPUInstance instance;
static WGPUAdapter adapter;
static WGPUDevice device;
static WGPUQueue queue;
static WGPUCommandEncoder encoder;       /* the list, and the part of it that takes kernels */
static WGPUComputePassEncoder pass;
static WGPUBuffer told;                  /* what every kernel of the list is told, in pieces of SLOT bytes */
static unsigned char telling[SLOT * SLOTS];
static int written;                      /* how many kernels are on the list */
static int slot;                         /* the first piece that is free */
static uint64_t list = 1;
static Room *unused;
static uint64_t unusedBytes, largest;
static char gpuName[256], backendName[32], problem[1024];
static int64_t counts[6];                /* kernels run, lists handed over, waits, rooms made, requests answered by the processor, kernels compiled */
static Kernel *compiled[NAMES];

static WGPUStringView text(const char *s, size_t n) { WGPUStringView v; v.data = s; v.length = n; return v; }

static void keep(char *into, size_t room, WGPUStringView s) {
  size_t n = s.data == NULL ? 0 : (s.length == WGPU_STRLEN ? strlen(s.data) : s.length);
  if (n >= room) n = room - 1;
  if (n > 0) memcpy(into, s.data, n);
  into[n] = 0;
}

static void gotAdapter(WGPURequestAdapterStatus status, WGPUAdapter a, WGPUStringView message, void *done, void *unusedHere) {
  (void)unusedHere;
  adapter = a;
  if (status != WGPURequestAdapterStatus_Success) keep(problem, sizeof problem, message);
  *(int *)done = 1;
}
static void gotDevice(WGPURequestDeviceStatus status, WGPUDevice d, WGPUStringView message, void *done, void *unusedHere) {
  (void)unusedHere;
  device = d;
  if (status != WGPURequestDeviceStatus_Success) keep(problem, sizeof problem, message);
  *(int *)done = 1;
}
static void gotMap(WGPUMapAsyncStatus status, WGPUStringView message, void *done, void *unusedHere) {
  (void)unusedHere;
  if (status != WGPUMapAsyncStatus_Success) keep(problem, sizeof problem, message);
  *(int *)done = status == WGPUMapAsyncStatus_Success ? 1 : 2;
}
static void onError(WGPUDevice const *d, WGPUErrorType type, WGPUStringView message, void *a, void *b) {
  (void)d; (void)type; (void)a; (void)b;
  if (problem[0] == 0) keep(problem, sizeof problem, message);       /* the first one: the others follow from it */
}

static WGPUBuffer newBuffer(uint64_t bytes, WGPUBufferUsage usage) {
  WGPUBufferDescriptor wish;
  memset(&wish, 0, sizeof wish);
  wish.usage = usage;
  wish.size = bytes;
  return wgpuDeviceCreateBuffer(device, &wish);
}

/* 1 when there is a GPU, 0 when there is none: narry_gpu_problem says why. */
int32_t narry_gpu_open(void) {
  int done = 0;
  if (device != NULL) return 1;
  instance = wgpuCreateInstance(NULL);
  if (instance == NULL) { snprintf(problem, sizeof problem, "WebGPU does not start"); return 0; }
  WGPURequestAdapterOptions which;
  memset(&which, 0, sizeof which);
  which.featureLevel = WGPUFeatureLevel_Core;
  which.powerPreference = WGPUPowerPreference_HighPerformance;
  WGPURequestAdapterCallbackInfo onAdapter;
  memset(&onAdapter, 0, sizeof onAdapter);
  onAdapter.mode = WGPUCallbackMode_AllowSpontaneous;
  onAdapter.callback = gotAdapter;
  onAdapter.userdata1 = &done;
  wgpuInstanceRequestAdapter(instance, &which, onAdapter);
  while (!done) wgpuInstanceProcessEvents(instance);
  if (adapter == NULL) { if (problem[0] == 0) snprintf(problem, sizeof problem, "this machine has no GPU"); return 0; }
  WGPULimits limits;
  memset(&limits, 0, sizeof limits);
  wgpuAdapterGetLimits(adapter, &limits);
  limits.nextInChain = NULL;
  largest = limits.maxStorageBufferBindingSize < limits.maxBufferSize ? limits.maxStorageBufferBindingSize : limits.maxBufferSize;
  WGPUAdapterInfo info;
  memset(&info, 0, sizeof info);
  wgpuAdapterGetInfo(adapter, &info);
  keep(gpuName, sizeof gpuName, info.device);
  switch (info.backendType) {
    case WGPUBackendType_Metal: strcpy(backendName, "Metal"); break;
    case WGPUBackendType_Vulkan: strcpy(backendName, "Vulkan"); break;
    case WGPUBackendType_D3D12: strcpy(backendName, "DirectX 12"); break;
    default: strcpy(backendName, "WebGPU");
  }
  wgpuAdapterInfoFreeMembers(info);
  WGPUDeviceDescriptor wish;
  memset(&wish, 0, sizeof wish);
  wish.requiredLimits = &limits;
  wish.uncapturedErrorCallbackInfo.callback = onError;
  WGPURequestDeviceCallbackInfo onDevice;
  memset(&onDevice, 0, sizeof onDevice);
  onDevice.mode = WGPUCallbackMode_AllowSpontaneous;
  onDevice.callback = gotDevice;
  onDevice.userdata1 = &done;
  done = 0;
  wgpuAdapterRequestDevice(adapter, &wish, onDevice);
  while (!done) wgpuInstanceProcessEvents(instance);
  if (device == NULL) return 0;
  queue = wgpuDeviceGetQueue(device);
  told = newBuffer(SLOT * SLOTS, WGPUBufferUsage_Storage | WGPUBufferUsage_CopyDst);
  return 1;
}

const char *narry_gpu_name(void) { return gpuName; }
const char *narry_gpu_backend(void) { return backendName; }
int64_t narry_gpu_largest(void) { return (int64_t)largest; }
int64_t narry_gpu_count(int32_t which) { return counts[which]; }
void narry_gpu_answered_by_processor(void) { counts[4] += 1; }

/* What went wrong since the last time it was asked, or an empty text. */
const char *narry_gpu_problem(void) {
  static char last[sizeof problem];
  memcpy(last, problem, sizeof problem);
  problem[0] = 0;
  return last;
}

/* ---- The list */

static void closePass(void) {
  if (pass != NULL) {
    wgpuComputePassEncoderEnd(pass);
    wgpuComputePassEncoderRelease(pass);
    pass = NULL;
  }
}

void narry_gpu_hand_over(void) {
  if (encoder == NULL) return;
  closePass();
  if (written > 0) wgpuQueueWriteBuffer(queue, told, 0, telling, (size_t)slot * SLOT);
  WGPUCommandBuffer commands = wgpuCommandEncoderFinish(encoder, NULL);
  wgpuQueueSubmit(queue, 1, &commands);
  wgpuCommandBufferRelease(commands);
  wgpuCommandEncoderRelease(encoder);
  encoder = NULL;
  written = 0;
  slot = 0;
  list += 1;
  counts[1] += 1;
  wgpuDevicePoll(device, 0, NULL);              /* gives back what the GPU has finished with */
}

static void startList(void) {
  if (encoder == NULL) encoder = wgpuDeviceCreateCommandEncoder(device, NULL);
}

static int64_t nanoseconds(void) {
  struct timespec t;
  timespec_get(&t, TIME_UTC);
  return (int64_t)t.tv_sec * 1000000000 + t.tv_nsec;
}

/* Waits for the GPU. To be told that it is done can take longer than what it did, so for the first `patience` nanoseconds the
   program asks again and again, and only then goes to sleep. */
static int64_t patience = 2000000;
void narry_gpu_patience(int64_t ns) { patience = ns; }

static void waitForIt(const int *done) {
  int64_t start = nanoseconds();
  counts[2] += 1;
  while (nanoseconds() - start < patience) {
    /* wgpu.h says that the answer has 32 bits, and the library fills 8 of them: on Intel's processors the others are whatever was there */
    int idle = (unsigned char)wgpuDevicePoll(device, 0, NULL) != 0;
    if (done == NULL ? idle : *done) return;
  }
  do wgpuDevicePoll(device, 1, NULL); while (done != NULL && !*done);
}

void narry_gpu_wait(void) {
  narry_gpu_hand_over();
  waitForIt(NULL);
}

/* ---- Memory */

/* The sizes there are: four between a power of two and the next, so that a piece that was given back fits another array. */
static uint64_t rounded(uint64_t bytes) {
  uint64_t step = 64;
  if (bytes < 256) return 256;
  while (step * 8 < bytes) step *= 2;
  return (bytes + step - 1) / step * step;
}

/* A room of at least so many bytes, whose numbers are whatever was there. 0 when there is no such room. */
uint64_t narry_gpu_room(int64_t bytes) {
  uint64_t size = rounded((uint64_t)bytes);
  if (size > largest) size = ((uint64_t)bytes + 3) / 4 * 4;
  if (size > largest) return 0;
  for (Room **at = &unused; *at != NULL; at = &(*at)->next) {
    if ((*at)->bytes == size) {
      Room *found = *at;
      *at = found->next;
      unusedBytes -= size;
      return (uint64_t)(uintptr_t)found;
    }
  }
  Room *r = calloc(1, sizeof(Room));
  if (r == NULL) return 0;
  r->buffer = newBuffer(size, WGPUBufferUsage_Storage | WGPUBufferUsage_CopySrc | WGPUBufferUsage_CopyDst);
  r->bytes = size;
  counts[3] += 1;
  return (uint64_t)(uintptr_t)r;
}

/* Nobody needs the room any more. Kernels on the list may still use it, and it can be handed out at once all the same: the
   GPU goes through the list in order. */
void narry_gpu_give_back(uint64_t room) {
  Room *r = (Room *)(uintptr_t)room;
  if (unusedBytes + r->bytes > KEPT) {
    wgpuBufferRelease(r->buffer);
    free(r);
    return;
  }
  unusedBytes += r->bytes;
  r->next = unused;
  unused = r;
}

/* Numbers of the processor into a room. They get there before the list is run, so a list that uses the room goes first. */
void narry_gpu_put(uint64_t room, int64_t at, const void *numbers, int64_t bytes) {
  Room *r = (Room *)(uintptr_t)room;
  if (bytes == 0) return;
  if (r->list == list) narry_gpu_hand_over();
  wgpuQueueWriteBuffer(queue, r->buffer, (uint64_t)at, numbers, (size_t)bytes);
}

/* Numbers of a room for the processor: hands the list over, and waits. 1 when they are there. */
int32_t narry_gpu_get(uint64_t room, int64_t at, void *numbers, int64_t bytes) {
  Room *r = (Room *)(uintptr_t)room;
  if (bytes == 0) return 1;
  WGPUBuffer into = newBuffer((uint64_t)bytes, WGPUBufferUsage_MapRead | WGPUBufferUsage_CopyDst);
  startList();
  closePass();
  wgpuCommandEncoderCopyBufferToBuffer(encoder, r->buffer, (uint64_t)at, into, 0, (uint64_t)bytes);
  narry_gpu_hand_over();
  int done = 0;
  WGPUBufferMapCallbackInfo onMap;
  memset(&onMap, 0, sizeof onMap);
  onMap.mode = WGPUCallbackMode_AllowSpontaneous;
  onMap.callback = gotMap;
  onMap.userdata1 = &done;
  wgpuBufferMapAsync(into, WGPUMapMode_Read, 0, (size_t)bytes, onMap);
  waitForIt(&done);
  if (done == 1) {
    memcpy(numbers, wgpuBufferGetConstMappedRange(into, 0, (size_t)bytes), (size_t)bytes);
    wgpuBufferUnmap(into);
  }
  wgpuBufferRelease(into);
  return done == 1;
}

/* ---- Kernels */

static Kernel **drawer(const char *name, int64_t length) {
  uint32_t h = 2166136261u;
  for (int64_t i = 0; i < length; i++) h = (h ^ (unsigned char)name[i]) * 16777619u;
  return &compiled[h % NAMES];
}

/* The kernel of that name, or 0: compiling one takes longer than running it, so each is compiled once. */
uint64_t narry_gpu_kernel(const char *name, int64_t length) {
  for (Kernel *k = *drawer(name, length); k != NULL; k = k->next)
    if (k->length == (size_t)length && memcmp(k->name, name, (size_t)length) == 0) return (uint64_t)(uintptr_t)k;
  return 0;
}

/* Compiles a kernel from its text, whose function is `main`, for this GPU, and keeps it under a name. 0 when it does not compile. */
uint64_t narry_gpu_compile(const char *name, int64_t nameLength, const char *wgsl, int64_t length) {
  WGPUShaderSourceWGSL source;
  memset(&source, 0, sizeof source);
  source.chain.sType = WGPUSType_ShaderSourceWGSL;
  source.code = text(wgsl, (size_t)length);
  WGPUShaderModuleDescriptor wish;
  memset(&wish, 0, sizeof wish);
  wish.nextInChain = &source.chain;
  WGPUShaderModule module = wgpuDeviceCreateShaderModule(device, &wish);
  WGPUComputePipelineDescriptor p;
  memset(&p, 0, sizeof p);
  p.compute.module = module;
  p.compute.entryPoint = text("main", 4);
  Kernel *k = calloc(1, sizeof(Kernel) + (size_t)nameLength);
  if (k == NULL) return 0;
  k->pipeline = wgpuDeviceCreateComputePipeline(device, &p);
  k->layout = wgpuComputePipelineGetBindGroupLayout(k->pipeline, 0);
  wgpuShaderModuleRelease(module);
  counts[5] += 1;
  if (problem[0] != 0) { free(k); return 0; }
  k->length = (size_t)nameLength;
  memcpy(k->name, name, (size_t)nameLength);
  Kernel **first = drawer(name, nameLength);
  k->next = *first;
  *first = k;
  return (uint64_t)(uintptr_t)k;
}

/* Writes a kernel on the list: the rooms are its bindings 0, 1, ..., and what it is told, `count` whole numbers, is the next one.
   It runs on x times y groups. */
void narry_gpu_run(uint64_t kernel, const uint64_t *rooms, int32_t roomCount, const int32_t *numbers, int32_t count, int32_t x, int32_t y) {
  Kernel *k = (Kernel *)(uintptr_t)kernel;
  WGPUBindGroupEntry entries[8];
  int pieces = (count * 4 + SLOT - 1) / SLOT;
  if (written == LONG || slot + pieces > SLOTS) narry_gpu_hand_over();
  startList();
  if (pass == NULL) pass = wgpuCommandEncoderBeginComputePass(encoder, NULL);
  memset(entries, 0, sizeof entries);
  for (int i = 0; i < roomCount; i++) {
    Room *r = (Room *)(uintptr_t)rooms[i];
    r->list = list;
    entries[i].binding = (uint32_t)i;
    entries[i].buffer = r->buffer;
    entries[i].size = r->bytes;
  }
  memcpy(telling + slot * SLOT, numbers, (size_t)count * 4);
  entries[roomCount].binding = (uint32_t)roomCount;
  entries[roomCount].buffer = told;
  entries[roomCount].offset = (uint64_t)slot * SLOT;
  entries[roomCount].size = (uint64_t)pieces * SLOT;
  WGPUBindGroupDescriptor wish;
  memset(&wish, 0, sizeof wish);
  wish.layout = k->layout;
  wish.entryCount = (size_t)roomCount + 1;
  wish.entries = entries;
  WGPUBindGroup group = wgpuDeviceCreateBindGroup(device, &wish);
  wgpuComputePassEncoderSetPipeline(pass, k->pipeline);
  wgpuComputePassEncoderSetBindGroup(pass, 0, group, 0, NULL);
  wgpuComputePassEncoderDispatchWorkgroups(pass, (uint32_t)x, (uint32_t)y, 1);
  wgpuBindGroupRelease(group);
  written += 1;
  slot += pieces;
  counts[0] += 1;
}
