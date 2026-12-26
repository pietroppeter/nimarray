## The GPU of a web page, from Nim: the few calls of WebGPU that a kernel needs, for `nim js`.
import std/[asyncjs, jsffi]

type
  BrowserGpu* = ref object
    device: JsObject
    name*: string
  Floats* {.importjs: "Float32Array".} = ref object      ## numbers of 32 bits, in the page's memory
  Room* = JsObject                                      ## numbers in the GPU's memory

proc newFloats*(n: int): Floats {.importjs: "new Float32Array(#)".}
proc `[]`*(a: Floats; i: int): float {.importjs: "#[#]".}
proc `[]=`*(a: Floats; i: int; v: float) {.importjs: "#[#] = #".}
proc len*(a: Floats): int {.importjs: "#.length".}

proc findAdapter(): Future[JsObject] {.importjs: "(navigator.gpu ? navigator.gpu.requestAdapter({powerPreference: 'high-performance'}) : Promise.resolve(null))".}
proc deviceOf(a: JsObject): Future[JsObject] {.importjs: "#.requestDevice()".}
proc nameOf(a: JsObject): cstring {.importjs: "((i) => [i.vendor, i.architecture, i.device, i.description].filter(s => s).join(' '))(#.info || {})".}
proc none(a: JsObject): bool {.importjs: "(# === null)".}

proc openGpu*(): Future[BrowserGpu] {.async.} =
  ## The GPU, or nil where the browser has none to give.
  let adapter = await findAdapter()
  if none(adapter): return BrowserGpu(nil)
  let device = await deviceOf(adapter)
  return BrowserGpu(device: device, name: $nameOf(adapter))

proc roomOf(d: JsObject; items: int): Room {.importjs: "#.createBuffer({size: # * 4, usage: 0x8C})".}
proc room*(g: BrowserGpu; items: int): Room = roomOf(g.device, items)
proc write(d: JsObject; r: Room; a: Floats) {.importjs: "((d, r, a) => d.queue.writeBuffer(r, 0, a))(@)".}
proc upload*(g: BrowserGpu; a: Floats): Room =
  result = g.room(a.len)
  write(g.device, result, a)
proc pipelineOf(d: JsObject; code: cstring): Future[JsObject] {.importjs:
  "((d, c) => d.createComputePipelineAsync({layout: 'auto', compute: {module: d.createShaderModule({code: c}), entryPoint: 'main'}}))(@)".}
proc kernel*(g: BrowserGpu; wgsl: string): Future[JsObject] = pipelineOf(g.device, wgsl.cstring)

proc runOn(d, k: JsObject; rooms: openArray[Room]; x, y: int) {.importjs: """((d, k, rooms, x, y) => {
  const e = d.createCommandEncoder(), p = e.beginComputePass();
  p.setPipeline(k);
  p.setBindGroup(0, d.createBindGroup({layout: k.getBindGroupLayout(0), entries: rooms.map((b, i) => ({binding: i, resource: {buffer: b}}))}));
  p.dispatchWorkgroups(x, y); p.end(); d.queue.submit([e.finish()]);
})(@)""".}
proc run*(g: BrowserGpu; k: JsObject; rooms: openArray[Room]; x: int; y = 1) = runOn(g.device, k, rooms, x, y)

proc readOf(d: JsObject; r: Room; items: int): Future[Floats] {.importjs: """(async (d, r, n) => {
  const to = d.createBuffer({size: n * 4, usage: 9}), e = d.createCommandEncoder();
  e.copyBufferToBuffer(r, 0, to, 0, n * 4); d.queue.submit([e.finish()]);
  await to.mapAsync(1); const a = new Float32Array(to.getMappedRange().slice(0)); to.destroy(); return a;
})(@)""".}
proc download*(g: BrowserGpu; r: Room; items: int): Future[Floats] = readOf(g.device, r, items)
proc doneOf(d: JsObject): Future[void] {.importjs: "#.queue.onSubmittedWorkDone()".}
proc wait*(g: BrowserGpu): Future[void] = doneOf(g.device)
