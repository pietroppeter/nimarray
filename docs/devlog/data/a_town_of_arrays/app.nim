## The two figures of the post *A town of arrays*, compiled with `nim js` when the page is built. It is narry in the browser: the town is
## built there from a seed, a finger turns it with one matrix product, and the canvas only paints the polygons it is handed.
import std/[dom, strutils]
import narry except round
import town, view, stages

type
  Context {.importjs: "CanvasRenderingContext2D".} = ref object
  Gradient {.importjs: "CanvasGradient".} = ref object
  Floats {.importjs: "Float64Array".} = ref object
proc getContext(canvas: Element): Context {.importjs: "#.getContext('2d')".}
proc token(name: cstring): cstring {.importjs: "getComputedStyle(document.documentElement).getPropertyValue(#).trim()".}
proc fit(canvas: Element): float {.importjs: "(function(c) { const w = Math.min(1440, Math.round(c.clientWidth * Math.min(window.devicePixelRatio || 1, 2))) || 720; if (c.width !== w) { c.width = w; c.height = Math.round(w * 560 / 720); } return w / 720; })(#)".}
proc valueOf(e: Element): float {.importjs: "(+#.value)".}
proc closest(e: Element; what: cstring): Element {.importjs: "#.closest(#)".}
proc soon(f: proc ()) {.importjs: "requestAnimationFrame(#)".}
proc capture(e: Element; ev: Event) {.importjs: "#.setPointerCapture(#.pointerId)".}
proc clientX(ev: Event): float {.importjs: "#.clientX".}
proc key(ev: Event): cstring {.importjs: "#.key".}
proc paintSky(c: Context; scale: float; high, low: cstring) {.importjs: "(function(c, s, a, b) { c.setTransform(s, 0, 0, s, 0, 0); const g = c.createLinearGradient(0, 0, 0, 560); g.addColorStop(0, a); g.addColorStop(1, b); c.fillStyle = g; c.fillRect(0, 0, 720, 560); })(@)".}
proc paintStars(c: Context; at: seq[float]; much: float) {.importjs: "(function(c, at, much) { c.fillStyle = '#fff'; for (let i = 0; i < at.length; i += 3) { c.globalAlpha = much * at[i + 2]; c.fillRect(at[i] * 720, at[i + 1] * 330, 1.6, 1.6); } c.globalAlpha = 1; })(@)".}
proc paintFaces(c: Context; order: seq[int]; xy: seq[float]; colours: seq[cstring]) {.importjs: """(function(c, order, xy, colours) {
  c.lineWidth = 0.7; c.lineJoin = 'round';
  for (let i = 0; i < order.length; i++) {
    const f = order[i], k = 8 * f;
    c.fillStyle = c.strokeStyle = colours[f];
    c.beginPath(); c.moveTo(xy[k], xy[k + 1]); c.lineTo(xy[k + 2], xy[k + 3]); c.lineTo(xy[k + 4], xy[k + 5]); c.lineTo(xy[k + 6], xy[k + 7]); c.closePath();
    c.fill(); c.stroke();
  } })(@)""".}

proc css(a: Array): seq[cstring] =
  let v = toInts(astype(a * 255.0 + 0.5, dtInt32))
  for i in 0 ..< v.len div 3: result.add cstring("rgb(" & $v[3 * i] & "," & $v[3 * i + 1] & "," & $v[3 * i + 2] & ")")

let palette = paletteOf($token("--town-paints"), $token("--town-glow"), $token("--town-mark"), $token("--town-high"), $token("--town-low"),
                        $token("--town-dim"), $token("--town-bright"))
let stars = toFloats(randomState(5).randomSample([90, 3]))

type Figure = ref object
  root, canvas: Element
  whole, town: Town
  scene: Scene
  colours, sky: seq[cstring]
  hour, snowing, turned: float
  stage: int                 ## -1 for the finished town
  asked: bool                ## a frame is on its way
  held: bool
  from0, turned0: float

proc paint(f: Figure) =
  f.asked = false
  let c = f.canvas.getContext()
  let scale = fit(f.canvas)
  let pic = seen(f.scene, f.turned)
  c.paintSky(scale, f.sky[0], f.sky[1])
  let dark = lantern(f.hour)
  if dark > 0.0: c.paintStars(stars, dark)
  c.paintFaces(toInts(pic.order), toFloats(pic.points), f.colours)

proc again(f: Figure) =
  if f.asked: return
  f.asked = true
  soon(proc () = f.paint())

proc colour(f: Figure) =
  f.colours = css(if f.stage < 0: lit(f.town, f.scene, palette, f.hour, f.snowing) else: shown(f.town, f.scene, palette, f.stage))
  f.sky = css(stack([palette.between(palette.high, f.hour), palette.between(palette.low, f.hour)]))
  f.again()

proc move(f: Figure; seed: int) =
  f.whole = buildTown(seed)
  f.town = f.whole
  f.scene = sceneOf(f.town)

func clock(hour: float): string =
  let m = int(hour * 60.0 + 0.5)
  $(m div 60) & ":" & align($(m mod 60), 2, '0')

proc handle(f: Figure) =
  ## A finger that goes from left to right turns the town; one that goes up or down still moves the page.
  f.canvas = f.root.querySelector("canvas")
  f.canvas.addEventListener("pointerdown", proc (ev: Event) =
    f.held = true
    f.from0 = clientX(ev)
    f.turned0 = f.turned
    f.canvas.capture(ev))
  f.canvas.addEventListener("pointermove", proc (ev: Event) =
    if not f.held: return
    f.turned = f.turned0 + (clientX(ev) - f.from0) / float(f.canvas.clientWidth) * 3.6
    f.again())
  proc let0(ev: Event) = f.held = false
  f.canvas.addEventListener("pointerup", let0)
  f.canvas.addEventListener("pointercancel", let0)
  f.canvas.addEventListener("keydown", proc (ev: Event) =
    let k = key(ev)
    if k == "ArrowLeft": f.turned -= 0.15
    elif k == "ArrowRight": f.turned += 0.15
    else: return
    f.again())
  window.addEventListener("resize", proc (ev: Event) = f.again())

const canvasHtml = "<canvas tabindex=\"0\" role=\"img\" aria-label=\"A small town with a church between a lake and mountains; drag to turn it\"></canvas>"

proc mountTown(root: Element) =
  let f = Figure(root: root, hour: 17.3, snowing: 1.0, turned: 0.3, stage: -1)
  var seed = 7
  root.innerHTML = cstring("<div class=\"app-town\">" & canvasHtml & "</div><p class=\"app-note\" data-facts></p>" &
    "<div class=\"app-buttons app-slide app-named\"><label data-clock></label><input type=\"range\" data-do=\"hour\" aria-label=\"the hour\" min=\"12\" max=\"21\" step=\"0.1\" value=\"17.3\"></div>" &
    "<div class=\"app-buttons app-slide app-named\"><label>snow</label><input type=\"range\" data-do=\"snow\" aria-label=\"how much snow\" min=\"0\" max=\"1\" step=\"0.05\" value=\"1\"></div>" &
    "<div class=\"app-buttons\"><button type=\"button\" data-do=\"another\">another town</button></div>")
  f.handle()
  proc say() =
    root.querySelector("[data-clock]").innerHTML = cstring(clock(f.hour))
    root.querySelector("[data-facts]").innerHTML = cstring("Town number <b>" & $seed & "</b>: " & $f.town.homes.size & " houses, " &
      $f.town.trees.size.size & " firs, " & $shape(f.scene.mesh.faces)[0] & " polygons.")
  f.move(seed)
  f.colour()
  say()
  root.addEventListener("input", proc (ev: Event) =
    f.hour = root.querySelector("[data-do=hour]").valueOf
    f.snowing = root.querySelector("[data-do=snow]").valueOf
    f.colour()
    say())
  root.addEventListener("click", proc (ev: Event) =
    if Element(ev.target).closest("[data-do=another]") == nil: return
    inc seed
    f.move(seed)
    f.colour()
    say())

proc mountStages(root: Element) =
  let f = Figure(root: root, turned: 0.3, stage: 0)
  root.innerHTML = cstring("<p class=\"app-note\" data-title></p><div class=\"app-town\">" & canvasHtml & "</div><p class=\"app-note\" data-who></p>" &
    "<div class=\"app-buttons\"><button type=\"button\" data-by=\"-1\">← back</button><button type=\"button\" data-by=\"1\">next trade →</button></div>")
  f.handle()
  proc show() =
    let s = trades[f.stage]
    f.town = upTo(f.whole, f.stage)
    f.scene = sceneOf(f.town)
    f.hour = s.hour
    f.snowing = s.snowing
    f.colour()
    root.querySelector("[data-title]").innerHTML = cstring("<b>" & $(f.stage + 1) & " of " & $trades.len & ". " & s.title & "</b>")
    root.querySelector("[data-who]").innerHTML = cstring(s.who)
  f.move(7)
  show()
  root.addEventListener("click", proc (ev: Event) =
    let b = Element(ev.target).closest("[data-by]")
    if b == nil: return
    f.stage = (f.stage + parseInt($b.getAttribute("data-by")) + trades.len) mod trades.len
    show())

for root in document.querySelectorAll(".app[data-app]"):
  case $root.getAttribute("data-app")
  of "town": mountTown(root)
  of "trades": mountStages(root)
  else: discard
