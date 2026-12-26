## The two figures to touch of the post *Rays through a glass ball*, compiled with `nim js` when the page is built. The rays are
## traced by tracer.nim, on narry in the browser: first a small picture, while a finger moves, then a finer one, a strip at a time.
## The page calls `cutBall` and `controls` too, for what is shown before the script runs.
import std/strutils
from std/math import sqrt, `^`
import narry
import tracer

proc two(x: float): string = formatFloat(x, ffDecimal, 2)

proc slider(value: int): string =
  ## From 1.00 to 2.50, a hundredth at a time.
  "<div class=\"app-slide app-buttons\"><button type=\"button\" data-step=\"-1\" aria-label=\"less\">−</button>" &
    "<input type=\"range\" min=\"100\" max=\"250\" value=\"" & $value & "\" aria-label=\"how much the ball bends light\">" &
    "<button type=\"button\" data-step=\"1\" aria-label=\"more\">+</button></div>"

const stuffs = [("air", 100), ("water", 133), ("glass", 150), ("diamond", 242)]

proc controls*(value: int): string =
  result = slider(value) & "<div class=\"app-buttons\">"
  for (name, index) in stuffs: result.add "<button type=\"button\" data-index=\"" & $index & "\">" & name & "</button>"
  result.add "</div>"

# ---- The ball cut in half

const scale = 44.0           ## units of the drawing in a radius of the ball
const middleX = 132.0
const middleY = 100.0
const wide = 340.0

proc xOf(z: float): string = formatFloat(middleX + scale * z, ffDecimal, 1)
proc yOf(y: float): string = formatFloat(middleY - scale * y, ffDecimal, 1)

proc cutBall*(index: float): string {.raises: ArrayError.} =
  ## Two bundles of rays, from the top and from the foot of a tree far away on the left, through the middle of a ball.
  let ball = Ball(radius: 1.0)
  let focus = if index > 1.001: index / (2.0 * (index - 1.0)) else: 1e9
  result = "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 340 200\" width=\"340\" role=\"img\" " &
    "aria-label=\"A ball cut in half and two bundles of rays through it\">" &
    "<circle cx=\"" & xOf(0.0) & "\" cy=\"" & yOf(0.0) & "\" r=\"" & formatFloat(scale, ffDecimal, 1) &
    "\" fill=\"var(--surface)\" stroke=\"var(--neutral-6)\" stroke-width=\"1.5\"/>"
  for (tilt, colour, name) in [(-0.24, "var(--primary)", "top"), (0.24, "var(--secondary)", "foot")]:
    # five rays side by side, all with the same direction
    let forward = 1.0 / sqrt(1.0 + tilt * tilt)
    let upward = tilt * forward
    let beside = expandDims(asarray([-0.56, -0.28, 0.0, 0.28, 0.56]), 0)
    let nothing = zerosLike(beside)
    let rays = Rays(start: concat([nothing, beside * forward - 3.2 * upward, -(beside * upward) - 3.2 * forward], axis = 0),
                    way: concat([nothing, nothing + upward, nothing + forward], axis = 0))
    let far = distance(rays, ball)
    let m = meet(rays, far, ball, index, inside = 0)
    let ends = m.through[0].start + (5.0 - m.through[0].start[2 .. 2, _]) / m.through[0].way[2 .. 2, _] * m.through[0].way
    let stops = [toFloats(rays.start), toFloats(m.mirrored.start), toFloats(m.through[0].start), toFloats(ends)]
    for ray in 0 ..< 5:
      var d = ""
      for k, stop in stops:
        d.add (if k == 0: "M" else: "L") & xOf(stop[10 + ray]) & " " & yOf(stop[5 + ray])
      result.add "<path d=\"" & d & "\" fill=\"none\" stroke=\"" & colour & "\" stroke-width=\"1.3\"/>"
    let there = focus * forward
    if middleX + scale * there < wide - 40.0:
      let y = focus * upward
      result.add "<circle cx=\"" & xOf(there) & "\" cy=\"" & yOf(y) & "\" r=\"4\" fill=\"" & colour & "\"/>" &
        "<text class=\"lab\" x=\"" & xOf(there + 0.16) & "\" y=\"" & formatFloat(middleY - scale * y + (if tilt < 0: 16.0 else: -8.0), ffDecimal, 1) & "\">" & name & "</text>"
  # the tree the light comes from
  result.add "<path d=\"M13 38L24 100H2Z\" fill=\"var(--success)\" fill-opacity=\".55\"/><path d=\"M13 100V162\" stroke=\"var(--neutral-7)\" stroke-width=\"4\"/>" &
    "<text class=\"lab\" x=\"2\" y=\"30\">top</text><text class=\"lab\" x=\"2\" y=\"176\">foot</text></svg>"

proc bendFacts*(index: float): string =
  "<span>bends <b>" & two(index) & "</b></span> <span>" & (if index < 1.005: "no focus"
    else: "focus <b>" & two(index / (2.0 * (index - 1.0))) & "</b> radii from the middle") & "</span>"

proc bendNote*(index: float): string =
  if index < 1.005: "Nothing bends. The two colours never change places after the ball: whoever looks from the right sees the tree as it is."
  elif index < 1.17: "Hardly bent: the rays of one colour meet too far to the right for this drawing."
  elif index < 1.98: "The rays of each colour meet behind the ball. The top of the tree is below, the foot is above."
  elif index < 2.03: "At 2 the rays meet on the back of the ball itself."
  else: "The rays meet inside the ball."

proc bendPanel*(value: int): string {.raises: ArrayError.} =
  let index = float(value) / 100.0
  "<p class=\"app-facts\" data-facts>" & bendFacts(index) & "</p><div class=\"app-drawing\">" & cutBall(index) & "</div>" &
    controls(value) & "<p class=\"app-note\" data-note>" & bendNote(index) & "</p>"

proc lookPanel*(still: string): string =
  ## What the page shows of the ball to go around until the script runs: `still` is a picture made when the page is built.
  "<p class=\"app-facts\" data-facts><span>bends <b>1.50</b></span></p><div class=\"app-photo\">" & still & "</div>" & controls(150) &
    "<p class=\"app-note\">Drag the picture to go around the ball. The slider says how much the ball bends light.</p>"

when defined(js) and isMainModule:
  import std/dom
  type
    Context {.importjs: "CanvasRenderingContext2D".} = ref object
    ImageData {.importjs: "ImageData".} = ref object
    Bytes {.importjs: "Uint8ClampedArray".} = ref object
  proc getContext(canvas: Element): Context {.importjs: "#.getContext('2d')".}
  proc createImageData(c: Context; w, h: int): ImageData {.importjs: "#.createImageData(#, #)".}
  proc putImageData(c: Context; d: ImageData; x, y: int) {.importjs: "#.putImageData(#, #, #)".}
  proc data(d: ImageData): Bytes {.importjs: "#.data".}
  proc put(b: Bytes; i: int; x: float) {.importjs: "#[#] = #".}
  proc size(canvas: Element; w, h: int) {.importjs: "(function(c, w, h) { c.width = w; c.height = h; })(#, #, #)".}
  proc drawScaled(c: Context; other: Element; w, h: int) {.importjs: "#.drawImage(#, 0, 0, #, #)".}
  proc valueOf(e: Element): int {.importjs: "(+#.value)".}
  proc setValue(e: Element; x: int) {.importjs: "#.value = #".}
  proc closest(e: Element; what: cstring): Element {.importjs: "#.closest(#)".}
  proc now(): float {.importjs: "performance.now(@)".}
  proc capture(e: Element; ev: Event) {.importjs: "#.setPointerCapture(#.pointerId)".}
  proc xOfPointer(ev: Event): float {.importjs: "#.clientX".}

  proc pressed(root, target: Element): bool =
    ## A press on −, + or a name moves the slider, and says so.
    let input = root.querySelector("input")
    let step = target.closest("[data-step]")
    if step != nil: input.setValue(input.valueOf + parseInt($step.getAttribute("data-step")))
    let name = target.closest("[data-index]")
    if name != nil: input.setValue(parseInt($name.getAttribute("data-index")))
    step != nil or name != nil

  proc bends(root: Element) =
    proc show() =
      let index = float(root.querySelector("input").valueOf) / 100.0
      root.querySelector("[data-facts]").innerHTML = cstring(bendFacts(index))
      root.querySelector(".app-drawing").innerHTML = cstring(cutBall(index))
      root.querySelector("[data-note]").innerHTML = cstring(bendNote(index))
    root.addEventListener("input", proc (ev: Event) = show())
    root.addEventListener("click", proc (ev: Event) =
      if root.pressed(Element(ev.target)): show())

  proc looks(root: Element) =
    const rows = 240
    const columns = 320
    let canvas = document.createElement("canvas")
    let small = document.createElement("canvas")
    var turn = 0.0
    var grabbed = false
    var grabbedAt, turnThen = 0.0
    var latest = 0            # the number of the last picture asked for: an older one stops
    var waiting = false

    proc paint(on: Element; first, high, wide: int; p: seq[float]) =
      let c = on.getContext()
      let image = c.createImageData(wide, high)
      let bytes = image.data
      for i in 0 ..< high * wide:
        for k in 0 .. 2: bytes.put(4 * i + k, p[3 * i + k] * 255.0 + 0.5)
        bytes.put(4 * i + 3, 255.0)
      c.putImageData(image, 0, first)

    proc ask(high, wide, finer, first, last: int): seq[float] =
      let index = float(root.querySelector("input").valueOf) / 100.0
      toFloats(picture(camera(turn), scene(index), high, wide, zeros([1]), finer = finer, first = first, last = last))

    proc say(text: string) = root.querySelector("[data-facts]").innerHTML = cstring(text)

    proc finish(mine, finer, first: int; spent: float) =
      ## A strip of the fine picture, then the next one, unless a newer picture was asked for.
      if mine != latest: return
      let start = now()
      const strip = 12
      paint(canvas, first, strip, columns, ask(rows, columns, finer, first, first + strip))
      let total = spent + now() - start
      let index = float(root.querySelector("input").valueOf) / 100.0
      if first + strip < rows:
        discard window.setTimeout(proc () = finish(mine, finer, first + strip, total), 0)
      else:
        say("<span>bends <b>" & two(index) & "</b></span> <span><b>" & insertSep($(rows * columns * finer * finer), ',') & "</b> rays in <b>" &
          $int(total + 0.5) & "</b> ms</span>")
        if finer == 1: discard window.setTimeout(proc () = finish(mine, 2, 0, 0.0), 30)

    proc show() =
      ## A quick small picture at once, and the fine one as soon as nothing has moved for a moment.
      waiting = false
      inc latest
      let mine = latest
      const (high, wide) = (60, 80)
      small.size(wide, high)
      let start = now()
      paint(small, 0, high, wide, ask(high, wide, 1, 0, high))
      let took = now() - start
      canvas.getContext().drawScaled(small, columns, rows)
      say("<span>bends <b>" & two(float(root.querySelector("input").valueOf) / 100.0) & "</b></span> <span><b>4,800</b> rays in <b>" &
        $int(took + 0.5) & "</b> ms</span>")
      discard window.setTimeout(proc () = finish(mine, 1, 0, 0.0), 160)

    proc soon() =
      if not waiting:
        waiting = true
        discard window.requestAnimationFrame(proc (time: float) = show())

    canvas.size(columns, rows)
    canvas.setAttribute("role", "img")
    canvas.setAttribute("aria-label", "A ball of glass over a chequered floor, with balls around it")
    let frame = root.querySelector(".app-photo")
    frame.innerHTML = ""
    frame.appendChild(canvas)
    canvas.addEventListener("pointerdown", proc (ev: Event) =
      grabbed = true
      grabbedAt = ev.xOfPointer
      turnThen = turn
      canvas.capture(ev))
    canvas.addEventListener("pointermove", proc (ev: Event) =
      if grabbed:
        turn = turnThen + (ev.xOfPointer - grabbedAt) / 110.0
        soon())
    for name in ["pointerup", "pointercancel"]:
      canvas.addEventListener(cstring(name), proc (ev: Event) = grabbed = false)
    root.addEventListener("input", proc (ev: Event) = soon())
    root.addEventListener("click", proc (ev: Event) =
      if root.pressed(Element(ev.target)): soon())
    show()

  for root in document.querySelectorAll(".app[data-app=\"bend\"]"): bends(root)
  for root in document.querySelectorAll(".app[data-app=\"look\"]"): looks(root)
