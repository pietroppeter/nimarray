## The three figures to press of the post *What is a shader?*, compiled with `nim js` when the page is built. The GPU is reached
## through gpu.nim, and narry computes in the same page.
import std/[asyncjs, dom, strformat, strutils]
import narry
import waves, formulas, order, gpu

const
  head = staticRead("waves.wgsl") & staticRead("shader.wgsl")
  tail = staticRead("kernel.wgsl")
  rows = 240
  columns = 360

func shaderOf(line: string): string = head.replace("FORMULA", line)

type
  Context {.importjs: "CanvasRenderingContext2D".} = ref object
  ImageData {.importjs: "ImageData".} = ref object
  Bytes {.importjs: "Uint8ClampedArray".} = ref object
  Colours = array[3, array[3, float]]      ## of -1, 0 and 1: red, green and blue from 0 to 1

proc getContext(canvas: Element): Context {.importjs: "#.getContext('2d', {willReadFrequently: true})".}
proc createImageData(c: Context; w, h: int): ImageData {.importjs: "#.createImageData(#, #)".}
proc putImageData(c: Context; d: ImageData; x, y: int) {.importjs: "#.putImageData(#, #, #)".}
proc getImageData(c: Context; x, y, w, h: int): ImageData {.importjs: "#.getImageData(#, #, #, #)".}
proc data(d: ImageData): Bytes {.importjs: "#.data".}
proc `[]=`(b: Bytes; i: int; x: float) {.importjs: "#[#] = #".}
proc `[]`(b: Bytes; i: int): float {.importjs: "#[#]".}
proc size(canvas: Element; w, h: int) {.importjs: "((c, w, h) => { if (c.width !== w || c.height !== h) { c.width = w; c.height = h; } })(#, #, #)".}
proc wide(canvas: Element): int {.importjs: "#.width".}
proc tall(canvas: Element): int {.importjs: "#.height".}
proc screenWide(canvas: Element): int {.importjs: "((c) => Math.min(1600, Math.round(c.clientWidth * (window.devicePixelRatio || 1))))(#)".}
proc token(name: cstring): cstring {.importjs: "getComputedStyle(document.documentElement).getPropertyValue(#).trim()".}
proc fill(c: Context; colour: cstring) {.importjs: "#.fillStyle = #".}
proc fillRect(c: Context; x, y, w, h: int) {.importjs: "#.fillRect(#, #, #, #)".}
proc closest(e: Element; what: cstring): Element {.importjs: "#.closest(#)".}
proc valueText(e: Element): cstring {.importjs: "#.value".}
proc setValue(e: Element; x: cstring) {.importjs: "#.value = #".}
proc hide(e: Element; hidden: bool) {.importjs: "#.hidden = #".}
proc now(): float {.importjs: "performance.now()".}
proc nextFrame(f: proc ()) {.importjs: "requestAnimationFrame(#)".}
proc inView(e: Element): bool {.importjs: "((r) => !document.hidden && r.bottom > 0 && r.top < innerHeight)(#.getBoundingClientRect())".}
proc still(): bool {.importjs: "matchMedia('(prefers-reduced-motion: reduce)').matches".}
proc pause(): Future[void] {.importjs: "new Promise(r => setTimeout(r, 30))".}
proc escaped(s: string): string = s.multiReplace(("&", "&amp;"), ("<", "&lt;"), ("\"", "&quot;"))

let asker = document.createElement("canvas").getContext()
proc colours(): Colours =
  ## The colours of the look, asked of a canvas, which knows every way to write one.
  for i, name in ["--secondary", "--photo-light", "--primary"]:
    asker.fill(token(name.cstring))
    asker.fillRect(0, 0, 1, 1)
    let d = asker.getImageData(0, 0, 1, 1).data
    for b in 0 .. 2: result[i][b] = d[b] / 255.0

proc frameOf(w, h: int; time: float; many: int; c: Colours): Floats =
  ## What the page sends for a picture: sixteen numbers, in the order of `Frame` in shader.wgsl.
  result = newFloats(16)
  for i, v in [float(w), float(h), time, float(many)]: result[i] = v
  for i in 0 .. 2:
    for b in 0 .. 2: result[4 + 4 * i + b] = c[i][b]
    result[7 + 4 * i] = 1.0

proc show(canvas: Element; values: seq[float]; w, h: int; c: Colours) =
  ## Paints narry's numbers.
  canvas.size(w, h)
  let context = canvas.getContext()
  let image = context.createImageData(w, h)
  let bytes = image.data
  for i, v in values:
    let t = min(max(v, -1.0), 1.0)
    let far = (if t > 0: 2 else: 0)
    for b in 0 .. 2: bytes[4 * i + b] = 255.0 * (c[1][b] + abs(t) * (c[far][b] - c[1][b]))
    bytes[4 * i + 3] = 255.0
  context.putImageData(image, 0, 0)

const noGpu = "This browser gives a page no GPU, so narry draws. Safari has WebGPU from version 26, and Chrome on most devices."

# ------------------------------------------------------------------------------- a line, and its picture

proc lineFigure(root: Element; g: Gpu) {.async.} =
  var html = "<canvas class=\"app-paint\" data-by=\"gpu\" role=\"img\" aria-label=\"The picture of the formula\"></canvas>" &
    "<canvas class=\"app-paint\" data-by=\"narry\" role=\"img\" aria-label=\"The picture of the formula\" hidden></canvas>" &
    "<label class=\"app-title\">The colour of the pixel at x, y is<textarea class=\"app-line\" rows=\"2\" spellcheck=\"false\" autocapitalize=\"off\" autocorrect=\"off\" autocomplete=\"off\"></textarea></label>" &
    "<p class=\"app-note\" data-note></p><div class=\"app-buttons\">"
  for i, f in offered: html.add &"<button type=\"button\" data-choose=\"{i}\">{f.name}</button>"
  root.innerHTML = cstring(html & "</div>")
  let canvas = root.querySelector("[data-by=\"gpu\"]")
  let other = root.querySelector("[data-by=\"narry\"]")
  let input = root.querySelector("textarea")
  let note = root.querySelector("[data-note]")
  var program: Program
  var asked = 0
  let start = now()

  proc use(line, says: string) {.async.} =
    inc asked
    let mine = asked
    let p = await g.compile(shaderOf(line))
    if mine != asked: return           # a newer line came while this one was compiled
    if p.wrong == "":
      program = p
      note.innerHTML = cstring(escaped(says))
    else: note.innerHTML = cstring("<b>Not yet a formula.</b> The GPU's compiler says: " & escaped(p.wrong))

  proc choose(i: int) =
    let f = offered[i]
    input.setValue(f.line.cstring)
    for b in root.querySelectorAll("[data-choose]"):
      b.className = (if $b.getAttribute("data-choose") == $i: "app-on" else: "")
    if g != nil: discard use(f.line, f.note)
    else:
      note.innerHTML = cstring(f.note & " " & noGpu)
      let (x, y) = (across(rows, columns), up(rows, columns))
      other.show(toFloats(broadcastTo(f.picture(x, y, 0.0, 5), [rows, columns])), columns, rows, colours())

  root.addEventListener("click", proc (ev: Event) =
    let b = Element(ev.target).closest("[data-choose]")
    if b != nil: choose(parseInt($b.getAttribute("data-choose"))))
  if g == nil:
    canvas.hide(true)
    other.hide(false)
    input.disabled = true
    choose(5)
    return
  input.addEventListener("input", proc (ev: Event) =
    for b in root.querySelectorAll("[data-choose]"): b.className = ""
    discard use($input.valueText, "Your own formula. Try a number in place of another, or x where there is y."))
  choose(1)
  var c = colours()
  var frames = 0
  proc draw() =
    if g.lost: return
    nextFrame(draw)
    if program == nil or not canvas.inView: return
    if frames mod 30 == 0: c = colours()           # the reader may turn the light off
    inc frames
    let w = canvas.screenWide
    canvas.size(w, w * 2 div 3)
    g.paint(canvas, program, frameOf(canvas.wide, canvas.tall, (if still(): 0.0 else: (now() - start) / 1000.0), 5, c))
  draw()

# ----------------------------------------------------------------------------------- the same work in two orders

proc orderFigure(root: Element) =
  root.innerHTML = cstring("<div class=\"app-drawing\" data-both></div><div class=\"app-slide app-buttons\"><button type=\"button\" data-step=\"-1\" aria-label=\"less\">−</button>" &
    "<input type=\"range\" min=\"0\" max=\"" & $work & "\" value=\"60\" aria-label=\"how many waves have been added\"><button type=\"button\" data-step=\"1\" aria-label=\"more\">+</button></div>" &
    "<p class=\"app-facts\" data-facts></p>")
  let slide = root.querySelector("input")
  proc show() =
    let done = parseInt($slide.valueText)
    let f = finished(done)
    root.querySelector("[data-both]").innerHTML = cstring(bothOrders(done))
    root.querySelector("[data-facts]").innerHTML = cstring(&"<span>waves added on each side <b>{done}</b> of {work}</span> " &
      &"<span>finished pixels: array <b>{f.array}</b>, shader <b>{f.shader}</b></span> <span>unfinished numbers kept: array <b>{f.kept}</b>, shader <b>{(if done mod 5 == 0: 0 else: 1)}</b></span>")
  root.addEventListener("input", proc (ev: Event) = show())
  root.addEventListener("click", proc (ev: Event) =
    let b = Element(ev.target).closest("[data-step]")
    if b != nil:
      slide.setValue(cstring($(parseInt($slide.valueText) + parseInt($b.getAttribute("data-step")))))
      show())
  show()

# ------------------------------------------------------------------------------------ the same picture twice

const wavesLine = "waves(20.0 * x, 20.0 * y, time, many)"

proc byNarry(time: float; many: int): Array =
  ## A picture of narry's: the line of the shader, on a row and a column.
  let (x, y) = (across(rows, columns), up(rows, columns))
  waves(20.0 * x, 20.0 * y, time, many)

proc ms(x: float): string = (if x < 0.095: &"{x:.3f}" elif x < 9.95: &"{x:.1f}" else: $int(x + 0.5)) & " ms"

proc twiceFigure(root: Element; g: Gpu) {.async.} =
  root.innerHTML = cstring("<canvas class=\"app-paint\" data-by=\"gpu\" role=\"img\" aria-label=\"The waves, drawn by the GPU\"></canvas>" &
    "<canvas class=\"app-paint\" data-by=\"narry\" role=\"img\" aria-label=\"The waves, drawn by narry\" hidden></canvas>" &
    "<p class=\"app-facts\" data-facts></p><div class=\"app-buttons\"><button type=\"button\" data-draw=\"gpu\">the GPU draws</button>" &
    "<button type=\"button\" data-draw=\"narry\">narry draws</button><button type=\"button\" data-play></button></div>" &
    "<div class=\"app-slide app-buttons\"><button type=\"button\" data-step=\"-1\" aria-label=\"fewer waves\">−</button><span data-many></span><button type=\"button\" data-step=\"1\" aria-label=\"more waves\">+</button></div>" &
    "<div class=\"app-buttons\"><button type=\"button\" data-compare>compare the two</button></div><div data-answer></div>")
  let facts = root.querySelector("[data-facts]")
  let answer = root.querySelector("[data-answer]")
  var many = 5
  var by = (if g == nil: "narry" else: "gpu")
  var playing = g != nil and not still()
  var busy = false
  var time = 0.0
  var before = now()
  var c = colours()
  var (counted, since, rate) = (0, now(), 0.0)
  var dirty = true
  var shader, kernel: Program
  if g != nil:
    shader = await g.compile(shaderOf(wavesLine))
    kernel = await g.compile(shaderOf(wavesLine) & tail, kernel = true)

  proc labels() =
    root.querySelector("[data-play]").innerHTML = (if playing: "pause" else: "play")
    root.querySelector("[data-many]").innerHTML = cstring($many & (if many == 1: " wave" else: " waves"))
    for b in root.querySelectorAll("[data-draw]"): b.className = (if $b.getAttribute("data-draw") == by: "app-on" else: "")
    root.querySelector("[data-by=\"gpu\"]").hide(by != "gpu")
    root.querySelector("[data-by=\"narry\"]").hide(by == "gpu")
    dirty = true

  proc say() =
    let speed = (if playing and rate > 0: &"<b>{rate:.0f}</b> pictures a second" else: "standing still")
    facts.innerHTML = cstring(&"<span>{(if by == \"gpu\": \"the GPU\" else: \"narry\")}: {speed}</span> <span>time <b>{time:.1f}</b> s</span> <span>{columns} × {rows} pixels</span>")

  proc draw() =
    if g != nil and g.lost: return
    nextFrame(draw)
    let t = now()
    let passed = t - before
    before = t
    let canvas = root.querySelector(cstring("[data-by=\"" & by & "\"]"))
    if busy or not canvas.inView: (counted, since) = (0, t); return
    if playing: time += min(passed, 1000.0) / 1000.0
    elif not dirty: return
    c = (if dirty or counted == 0: colours() else: c)
    dirty = false
    if by == "gpu":
      canvas.size(columns, rows)
      g.paint(canvas, shader, frameOf(columns, rows, time, many, c))
    else: canvas.show(toFloats(byNarry(time, many)), columns, rows, c)
    inc counted
    if t - since > 700.0:
      rate = float(counted) * 1000.0 / (t - since)
      (counted, since) = (0, t)
      say()
    elif not playing: say()

  proc compare() {.async.} =
    if busy: return
    busy = true
    answer.innerHTML = "<p class=\"app-note\">Drawing the same moment with both…</p>"
    await pause()
    # narry: whole pictures for at least 300 ms
    var pictures = 0
    var mine: Array
    let t0 = now()
    while pictures < 3 or now() - t0 < 300.0:
      mine = byNarry(time, many)
      inc pictures
    let narrys = (now() - t0) / float(pictures)
    let a = toFloats(mine)
    if g == nil:
      answer.innerHTML = cstring(&"<p class=\"app-note\">narry makes a picture in <b>{ms(narrys)}</b>. {noGpu}</p>")
      busy = false
      return
    let frame = frameOf(columns, rows, time, many, c)
    let theirs = await g.run(kernel, frame, a.len)
    var (far, shades) = (0.0, 0)
    for i, v in a:
      far = max(far, abs(v - theirs[i]))
      if int(abs(v) * 255.0 + 0.5) != int(abs(theirs[i]) * 255.0 + 0.5): inc shades
    # the GPU: many pictures, then the trip back once; the time of the trip is taken away
    proc timed(w, h, times: int): Future[float] {.async.} =
      let f = frameOf(w, h, time, many, c)
      discard await g.run(kernel, f, w * h)
      let t1 = now()
      discard await g.run(kernel, f, w * h)
      let t2 = now()
      discard await g.run(kernel, f, w * h, times + 1)
      return max((now() - t2) - (t2 - t1), 0.0) / float(times)
    var times = 20
    var small = await timed(columns, rows, times)
    while small * float(times) < 100.0 and times < 2000:
      times *= 4
      small = await timed(columns, rows, times)
    let large = await timed(4 * columns, 4 * rows, max(times div 16, 4))
    # a number written in the text of the shader makes it another shader, which is compiled again
    let t3 = now()
    for i in 1 .. 5:
      let other = await g.compile(shaderOf(wavesLine.replace("time", &"{time + float(i):.4f} + 0.0 * time")) & tail, kernel = true)
      discard other
    let compiling = (now() - t3) / 5.0
    answer.innerHTML = cstring(&"""<ul class="app-legend"><li><span>Largest difference between two pixels: <b>{far:.7f}</b>, on numbers from −1 to 1. Pixels with another shade, of 255: <b>{insertSep($shades, ',')}</b> of {insertSep($a.len, ',')}.</span></li>
<li><span>One picture by narry, on one core, in JavaScript: <b>{ms(narrys)}</b>.</span></li>
<li><span>One picture by the GPU{(if g.name == "": "" else: " (" & escaped(g.name) & ")")}: <b>{ms(small)}</b>. With sixteen times the pixels: <b>{ms(large)}</b>.</span></li>
<li><span>Compiling the shader: <b>{ms(compiling)}</b>.</span></li></ul>""")
    busy = false

  root.addEventListener("click", proc (ev: Event) =
    let target = Element(ev.target)
    let whose = target.closest("[data-draw]")
    let step = target.closest("[data-step]")
    if whose != nil:
      let next = $whose.getAttribute("data-draw")
      if next == "gpu" and g == nil: answer.innerHTML = cstring("<p class=\"app-note\">" & noGpu & "</p>")
      else:
        by = next
        (counted, since, rate) = (0, now(), 0.0)
    elif step != nil: many = min(max(many + parseInt($step.getAttribute("data-step")), 1), 12)
    elif target.closest("[data-play]") != nil: playing = not playing
    elif target.closest("[data-compare]") != nil: discard compare()
    else: return
    labels())
  labels()
  draw()

proc empty(root: Element): Element {.importjs: "((r) => { const n = r.cloneNode(false); r.replaceWith(n); return n; })(#)".}

proc start(turn: int) {.async.} =
  ## Fills the two figures that paint. If the browser takes the GPU back, they start again, at most three times.
  let g = await openGpu()
  if g != nil and turn < 3: g.whenLost(proc () = discard start(turn + 1))
  for root in document.querySelectorAll(".app[data-app=\"line\"]"): discard lineFigure(root.empty, g)
  for root in document.querySelectorAll(".app[data-app=\"twice\"]"): discard twiceFigure(root.empty, g)

for root in document.querySelectorAll(".app[data-app=\"orders\"]"): orderFigure(root)
discard start(0)
