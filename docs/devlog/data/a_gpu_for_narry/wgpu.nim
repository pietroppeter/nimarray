## A GPU from Nim through wgpu-native, the C library of WebGPU: the few calls that a kernel needs.
## The same program runs on Metal (a Mac), Vulkan (Linux) and DirectX 12 (Windows).
const wgpuHome {.strdefine.} = "wgpu"
{.passC: "-I" & wgpuHome & "/include/webgpu".}
when defined(windows): {.passL: wgpuHome & "/lib/libwgpu_native.dll.a".}      # and wgpu_native.dll beside the program
else: {.passL: wgpuHome & "/lib/libwgpu_native.a -lm".}
when defined(macosx):
  {.passL: "-framework Metal -framework QuartzCore -framework Foundation -framework CoreFoundation -framework CoreGraphics -framework IOKit -lobjc".}
elif not defined(windows):
  {.passL: "-ldl -lpthread".}
{.push header: "wgpu.h".}
type
  Handle* = pointer
  Text* {.importc: "WGPUStringView", incompleteStruct.} = object
    data*: cstring
    length*: csize_t
  Chain* {.importc: "WGPUChainedStruct", incompleteStruct.} = object
    next*: pointer
    sType*: cint
  AdapterDone {.importc: "WGPURequestAdapterCallbackInfo", incompleteStruct.} = object
    mode: cint
    callback: pointer
    userdata1: pointer
  DeviceDone {.importc: "WGPURequestDeviceCallbackInfo", incompleteStruct.} = object
    mode: cint
    callback: pointer
    userdata1: pointer
  MapDone {.importc: "WGPUBufferMapCallbackInfo", incompleteStruct.} = object
    mode: cint
    callback: pointer
    userdata1: pointer
  Limits* {.importc: "WGPULimits", incompleteStruct.} = object
    maxStorageBufferBindingSize*, maxBufferSize*: uint64
  ErrorInfo {.importc: "WGPUUncapturedErrorCallbackInfo", incompleteStruct.} = object
    callback: pointer
  DeviceWish {.importc: "WGPUDeviceDescriptor", incompleteStruct.} = object
    requiredLimits: ptr Limits
    uncapturedErrorCallbackInfo: ErrorInfo
  AdapterInfo {.importc: "WGPUAdapterInfo", incompleteStruct.} = object
    device, description: Text
    backendType: cint
  Wgsl {.importc: "WGPUShaderSourceWGSL", incompleteStruct.} = object
    chain: Chain
    code: Text
  ShaderWish {.importc: "WGPUShaderModuleDescriptor", incompleteStruct.} = object
    nextInChain: pointer
  BufferWish {.importc: "WGPUBufferDescriptor", incompleteStruct.} = object
    usage, size: uint64
  Stage {.importc: "WGPUComputeState", incompleteStruct.} = object
    module: pointer
    entryPoint: Text
  PipelineWish {.importc: "WGPUComputePipelineDescriptor", incompleteStruct.} = object
    compute: Stage
  Entry {.importc: "WGPUBindGroupEntry", incompleteStruct.} = object
    binding: uint32
    buffer: pointer
    offset, size: uint64
  GroupWish {.importc: "WGPUBindGroupDescriptor", incompleteStruct.} = object
    layout: pointer
    entryCount: csize_t
    entries: ptr Entry
proc wgpuCreateInstance(d: pointer): pointer {.importc.}
proc wgpuInstanceRequestAdapter(i, o: pointer, c: AdapterDone) {.importc.}
proc wgpuInstanceProcessEvents(i: pointer) {.importc.}
proc wgpuAdapterRequestDevice(a: pointer, d: ptr DeviceWish, c: DeviceDone) {.importc.}
proc wgpuAdapterGetLimits(a: pointer, l: ptr Limits) {.importc.}
proc wgpuAdapterGetInfo(a: pointer, l: ptr AdapterInfo) {.importc.}
proc wgpuDeviceGetQueue(d: pointer): pointer {.importc.}
proc wgpuDevicePoll(d: pointer, wait: uint32, s: pointer): uint32 {.importc.}
proc wgpuDeviceCreateShaderModule(d: pointer, w: ptr ShaderWish): pointer {.importc.}
proc wgpuDeviceCreateComputePipeline(d: pointer, w: ptr PipelineWish): pointer {.importc.}
proc wgpuComputePipelineGetBindGroupLayout(p: pointer, i: uint32): pointer {.importc.}
proc wgpuDeviceCreateBuffer(d: pointer, w: ptr BufferWish): pointer {.importc.}
proc wgpuDeviceCreateBindGroup(d: pointer, w: ptr GroupWish): pointer {.importc.}
proc wgpuDeviceCreateCommandEncoder(d, w: pointer): pointer {.importc.}
proc wgpuCommandEncoderBeginComputePass(e, w: pointer): pointer {.importc.}
proc wgpuComputePassEncoderSetPipeline(p, l: pointer) {.importc.}
proc wgpuComputePassEncoderSetBindGroup(p: pointer, i: uint32, g: pointer, n: csize_t, o: pointer) {.importc.}
proc wgpuComputePassEncoderDispatchWorkgroups(p: pointer, x, y, z: uint32) {.importc.}
proc wgpuComputePassEncoderEnd(p: pointer) {.importc.}
proc wgpuCommandEncoderCopyBufferToBuffer(e, a: pointer, ao: uint64, b: pointer, bo, n: uint64) {.importc.}
proc wgpuCommandEncoderFinish(e, w: pointer): pointer {.importc.}
proc wgpuQueueSubmit(q: pointer, n: csize_t, c: ptr pointer) {.importc.}
proc wgpuQueueWriteBuffer(q, b: pointer, o: uint64, data: pointer, n: csize_t) {.importc.}
proc wgpuBufferMapAsync(b: pointer, mode: uint64, o, n: csize_t, c: MapDone) {.importc.}
proc wgpuBufferGetConstMappedRange(b: pointer, o, n: csize_t): pointer {.importc.}
proc wgpuBufferUnmap(b: pointer) {.importc.}
proc wgpuBufferRelease(b: pointer) {.importc.}
proc wgpuBindGroupRelease(b: pointer) {.importc.}
proc wgpuCommandBufferRelease(b: pointer) {.importc.}
proc wgpuCommandEncoderRelease(b: pointer) {.importc.}
proc wgpuComputePassEncoderRelease(b: pointer) {.importc.}
{.pop.}

type
  Gpu* = object
    device, queue, instance: pointer
    name*: string
    backend*: string
    largest*: uint64          ## the most bytes one array may have
  Numbers* = object           ## float32 numbers in the GPU's memory
    buffer: pointer
    bytes: uint64
  Kernel* = object
    pipeline, layout: pointer

template made(T: typedesc, x, body: untyped): untyped =
  ## One of the library's records, all zeros but what `body` sets: Nim knows only the fields named above.
  block:
    var x {.noinit.}: T
    zeroMem(addr x, sizeof(T))
    body
    x

proc text(s: string): Text = Text(data: s.cstring, length: s.len.csize_t)
proc str(t: Text): string =
  result = newString(if t.length > 100000: 0 else: t.length.int)
  if result.len > 0: copyMem(addr result[0], t.data, result.len)

proc gotHandle(status: cint, h: pointer, msg: Text, u1, u2: pointer) {.cdecl.} =
  cast[ptr pointer](u1)[] = h
proc gotMap(status: cint, msg: Text, u1, u2: pointer) {.cdecl.} =
  cast[ptr cint](u1)[] = status
var gpuErrors*: seq[string]      ## what went wrong, for a program that sets `keepErrors`; otherwise an error ends it
var keepErrors* = false

proc onError(d: ptr pointer, kind: cint, msg: Text, u1, u2: pointer) {.cdecl.} =
  if keepErrors: gpuErrors.add str(msg)
  else: quit "GPU error: " & str(msg)

proc openGpu*(): Gpu =
  result.instance = wgpuCreateInstance(nil)
  var adapter, device: pointer
  wgpuInstanceRequestAdapter(result.instance, nil, made(AdapterDone, x, (x.mode = 3; x.callback = cast[pointer](gotHandle); x.userdata1 = addr adapter)))
  while adapter == nil: wgpuInstanceProcessEvents(result.instance)
  var limits: Limits
  wgpuAdapterGetLimits(adapter, addr limits)
  var info: AdapterInfo
  wgpuAdapterGetInfo(adapter, addr info)
  result.name = str(info.device)
  result.backend = case info.backendType
    of 4: "DirectX 12"
    of 5: "Metal"
    of 6: "Vulkan"
    else: "backend " & $info.backendType
  result.largest = min(limits.maxStorageBufferBindingSize, limits.maxBufferSize)
  var wish = made(DeviceWish, x, (x.requiredLimits = addr limits; x.uncapturedErrorCallbackInfo = made(ErrorInfo, x, (x.callback = cast[pointer](onError)))))
  wgpuAdapterRequestDevice(adapter, addr wish, made(DeviceDone, x, (x.mode = 3; x.callback = cast[pointer](gotHandle); x.userdata1 = addr device)))
  while device == nil: wgpuInstanceProcessEvents(result.instance)
  result.device = device
  result.queue = wgpuDeviceGetQueue(device)

proc kernel*(g: Gpu, wgsl: string): Kernel =
  ## Compiles a kernel, written in WGSL, for the GPU of this machine.
  var source = made(Wgsl, x, (x.chain = made(Chain, x, (x.sType = 2)); x.code = text(wgsl)))   # 2: WGPUSType_ShaderSourceWGSL
  var wish = made(ShaderWish, x, (x.nextInChain = addr source))
  let module = wgpuDeviceCreateShaderModule(g.device, addr wish)
  var p = made(PipelineWish, x, (x.compute = made(Stage, x, (x.module = module; x.entryPoint = text("main")))))
  result.pipeline = wgpuDeviceCreateComputePipeline(g.device, addr p)
  result.layout = wgpuComputePipelineGetBindGroupLayout(result.pipeline, 0)

proc room*(g: Gpu, items: int, usage = 0x8C'u64): Numbers =   # storage, copy from, copy to
  var wish = made(BufferWish, x, (x.usage = usage; x.size = uint64(items * 4)))
  Numbers(buffer: wgpuDeviceCreateBuffer(g.device, addr wish), bytes: uint64(items * 4))
proc upload*(g: Gpu, a: openArray[float32]): Numbers =
  result = g.room(a.len)
  wgpuQueueWriteBuffer(g.queue, result.buffer, 0, unsafeAddr a[0], csize_t(a.len * 4))
proc free*(a: Numbers) = wgpuBufferRelease(a.buffer)

proc wait*(g: Gpu) = discard wgpuDevicePoll(g.device, 1, nil)
proc over*(g: Gpu): bool = wgpuDevicePoll(g.device, 0, nil) != 0   ## Whether everything handed over is done, without waiting.

proc run*(g: Gpu, k: Kernel, arrays: openArray[Numbers], x: int, y = 1) =
  ## Hands the kernel to the GPU, on x times y groups. It returns before the GPU has finished.
  var entries: array[4, Entry]
  for i, a in arrays: entries[i] = made(Entry, x, (x.binding = uint32(i); x.buffer = a.buffer; x.size = a.bytes))
  var wish = made(GroupWish, x, (x.layout = k.layout; x.entryCount = csize_t(arrays.len); x.entries = addr entries[0]))
  let group = wgpuDeviceCreateBindGroup(g.device, addr wish)
  let e = wgpuDeviceCreateCommandEncoder(g.device, nil)
  let pass = wgpuCommandEncoderBeginComputePass(e, nil)
  wgpuComputePassEncoderSetPipeline(pass, k.pipeline)
  wgpuComputePassEncoderSetBindGroup(pass, 0, group, 0, nil)
  wgpuComputePassEncoderDispatchWorkgroups(pass, uint32(x), uint32(y), 1)
  wgpuComputePassEncoderEnd(pass)
  var c = wgpuCommandEncoderFinish(e, nil)
  wgpuQueueSubmit(g.queue, 1, addr c)
  wgpuComputePassEncoderRelease(pass); wgpuCommandBufferRelease(c)
  wgpuCommandEncoderRelease(e); wgpuBindGroupRelease(group)

proc download*(g: Gpu, a: Numbers): seq[float32] =
  let into = g.room(int(a.bytes div 4), 0x9)   # read by the processor, copy to
  let e = wgpuDeviceCreateCommandEncoder(g.device, nil)
  wgpuCommandEncoderCopyBufferToBuffer(e, a.buffer, 0, into.buffer, 0, a.bytes)
  var c = wgpuCommandEncoderFinish(e, nil)
  wgpuQueueSubmit(g.queue, 1, addr c)
  var status: cint = 0
  wgpuBufferMapAsync(into.buffer, 1, 0, csize_t(a.bytes), made(MapDone, x, (x.mode = 3; x.callback = cast[pointer](gotMap); x.userdata1 = addr status)))
  while status == 0: g.wait()
  result = newSeq[float32](int(a.bytes div 4))
  copyMem(addr result[0], wgpuBufferGetConstMappedRange(into.buffer, 0, csize_t(a.bytes)), a.bytes)
  wgpuBufferUnmap(into.buffer); into.free()
  wgpuCommandBufferRelease(c); wgpuCommandEncoderRelease(e)
