## The GPU of a web page that paints, from Nim: the few calls of WebGPU that a picture, and an array beside it, need.
import std/[asyncjs, jsffi, dom]

type
  Gpu* = ref object
    device: JsObject
    format: cstring
    name*: string
    lost*: bool           ## a phone may take the GPU back from a page
  Floats* {.importjs: "Float32Array".} = ref object
  Program* = ref object
    ## A formula, compiled: as a shader and, when asked, as a kernel.
    pipeline*: JsObject
    wrong*: string        ## what the compiler said, when it could not

proc whenLostDo(d: JsObject; f: proc ()) {.importjs: "#.lost.then(#)".}
proc whenLost*(g: Gpu; f: proc ()) =
  ## Calls `f` if the browser takes the GPU back.
  g.device.whenLostDo(proc () =
    g.lost = true
    f())

proc newFloats*(n: int): Floats {.importjs: "new Float32Array(#)".}
proc `[]`*(a: Floats; i: int): float {.importjs: "#[#]".}
proc `[]=`*(a: Floats; i: int; v: float) {.importjs: "#[#] = #".}
proc len*(a: Floats): int {.importjs: "#.length".}

proc findDevice(): Future[JsObject] {.importjs: """(async () => {
  try {
    const a = navigator.gpu && await navigator.gpu.requestAdapter();
    if (!a) return null;
    const i = a.info || {}, d = await a.requestDevice();
    return {d, f: navigator.gpu.getPreferredCanvasFormat(), n: [i.vendor, i.architecture, i.description].filter((s, at, all) => s && all.indexOf(s) === at).join(' ')};
  } catch (e) { return null; }
})(@)""".}
proc none(a: JsObject): bool {.importjs: "(# === null)".}
proc d(a: JsObject): JsObject {.importjs: "#.d".}
proc f(a: JsObject): cstring {.importjs: "#.f".}
proc n(a: JsObject): cstring {.importjs: "#.n".}

proc openGpu*(): Future[Gpu] {.async.} =
  ## The GPU, or nil where the browser has none to give.
  let found = await findDevice()
  if none(found): return Gpu(nil)
  return Gpu(device: found.d, format: found.f, name: $found.n)

proc compiled(d: JsObject; format, code: cstring; kernel: bool): Future[JsObject] {.importjs: """(async (d, format, code, kernel) => {
  const m = d.createShaderModule({code});
  const wrong = (await m.getCompilationInfo()).messages.filter(x => x.type === 'error');
  if (wrong.length) return {p: null, w: wrong[0].message};
  try {
    const p = kernel ? await d.createComputePipelineAsync({layout: 'auto', compute: {module: m, entryPoint: 'item'}})
      : await d.createRenderPipelineAsync({layout: 'auto', vertex: {module: m, entryPoint: 'corner'},
          fragment: {module: m, entryPoint: 'pixel', targets: [{format}]}});
    return {p, w: ''};
  } catch (e) { return {p: null, w: e.message}; }
})(@)""".}
proc p(a: JsObject): JsObject {.importjs: "#.p".}
proc w(a: JsObject): cstring {.importjs: "#.w".}

proc compile*(g: Gpu; code: string; kernel = false): Future[Program] {.async.} =
  let c = await compiled(g.device, g.format, code.cstring, kernel)
  return Program(pipeline: c.p, wrong: $c.w)

proc paintOn(d: JsObject; format: cstring; canvas: Element; p: JsObject; numbers: Floats) {.importjs: """((d, format, canvas, p, numbers) => {
  if (!canvas.gpu) {
    canvas.gpu = canvas.getContext('webgpu');
    canvas.gpu.configure({device: d, format, alphaMode: 'opaque'});
    canvas.frame = d.createBuffer({size: 64, usage: 0x48});
  }
  d.queue.writeBuffer(canvas.frame, 0, numbers);
  const e = d.createCommandEncoder();
  const s = e.beginRenderPass({colorAttachments: [{view: canvas.gpu.getCurrentTexture().createView(), loadOp: 'clear', storeOp: 'store'}]});
  s.setPipeline(p);
  s.setBindGroup(0, d.createBindGroup({layout: p.getBindGroupLayout(0), entries: [{binding: 0, resource: {buffer: canvas.frame}}]}));
  s.draw(3); s.end(); d.queue.submit([e.finish()]);
})(@)""".}
proc paint*(g: Gpu; canvas: Element; p: Program; frame: Floats) = paintOn(g.device, g.format, canvas, p.pipeline, frame)

proc runOn(d, p: JsObject; numbers: Floats; items, times: int): Future[Floats] {.importjs: """(async (d, p, numbers, items, times) => {
  const frame = d.createBuffer({size: 64, usage: 0x48}), answer = d.createBuffer({size: items * 4, usage: 0x84});
  const g = d.createBindGroup({layout: p.getBindGroupLayout(0), entries: [{binding: 0, resource: {buffer: frame}}, {binding: 1, resource: {buffer: answer}}]});
  for (let i = 0; i < times; i++) {
    d.queue.writeBuffer(frame, 0, numbers);
    const e = d.createCommandEncoder(), s = e.beginComputePass();
    s.setPipeline(p); s.setBindGroup(0, g); s.dispatchWorkgroups(Math.ceil(items / 64)); s.end(); d.queue.submit([e.finish()]);
  }
  const back = d.createBuffer({size: items * 4, usage: 9}), e = d.createCommandEncoder();
  e.copyBufferToBuffer(answer, 0, back, 0, items * 4); d.queue.submit([e.finish()]);
  await back.mapAsync(1);
  const a = new Float32Array(back.getMappedRange().slice(0));
  frame.destroy(); answer.destroy(); back.destroy();
  return a;
})(@)""".}
proc run*(g: Gpu; p: Program; frame: Floats; items: int; times = 1): Future[Floats] =
  ## The numbers of a kernel, read back, after running it `times` times.
  runOn(g.device, p.pipeline, frame, items, times)
