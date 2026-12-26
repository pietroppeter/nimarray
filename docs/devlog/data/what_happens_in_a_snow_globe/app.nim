## The globe of the post *What happens in a snow globe*, compiled with `nim js` when the page is built. The water, the flakes and the
## heap are computed here by narry, thirty times a second; the screen shows the moments between two steps, so it moves as smoothly as
## the screen can.
import std/[dom, math, strutils]
import narry except round
import water, heap, globe, hand, feel

type
  Canvas {.importc.} = ref object of Element
    width, height: int
  Pen {.importc.} = ref object
    fillStyle, strokeStyle, lineCap: cstring
    globalAlpha, lineWidth: float
  Box = ref object
    left, top, width, height: float

proc pen(c: Canvas): Pen {.importjs: "#.getContext('2d')".}
proc clearRect(p: Pen; x, y, w, h: float) {.importjs: "#.clearRect(@)".}
proc beginPath(p: Pen) {.importjs: "#.beginPath()".}
proc arc(p: Pen; x, y, r, a, b: float) {.importjs: "#.arc(@)".}
proc ellipse(p: Pen; x, y, a, b, turned, start, stop: float) {.importjs: "#.ellipse(@)".}
proc moveTo(p: Pen; x, y: float) {.importjs: "#.moveTo(@)".}
proc lineTo(p: Pen; x, y: float) {.importjs: "#.lineTo(@)".}
proc closePath(p: Pen) {.importjs: "#.closePath()".}
proc fill(p: Pen) {.importjs: "#.fill()".}
proc stroke(p: Pen) {.importjs: "#.stroke()".}
proc boxOf(e: Element): Box {.importjs: "#.getBoundingClientRect()".}
proc hold(e: Element; ev: Event) {.importjs: "#.setPointerCapture(#.pointerId)".}
proc at(ev: Event; axis: cstring): float {.importjs: "#['client' + #]".}
proc token(name: cstring): cstring {.importjs: "getComputedStyle(document.documentElement).getPropertyValue(#).trim()".}
proc calm(): bool {.importjs: "(matchMedia('(prefers-reduced-motion: reduce)').matches && (() => true)(@))".}
proc seenBy(e: Element; f: proc (seen: bool)) = {.emit: ["new IntersectionObserver(all => all.forEach(o => ", f, "(o.isIntersecting))).observe(", e, ");"].}

const
  side = 760.0               ## points of the drawing along an edge
  radius = 292.0             ## of the globe in it
  (cx, cy) = (380.0, 380.0)
  levels = 6                 ## how many whites the snow has

type Show = ref object
  root: Element
  canvas: Canvas
  pen: Pen
  g: Globe
  hand: Hand
  before: tuple[x, faces, held: Array]     ## the last step but one
  shown, faces: Array                      ## the last step, in the room
  what: Gesture
  since: float                             ## seconds since the gesture began
  busy: bool                               ## whether a gesture is on
  byPhone: bool
  feel: Feel
  pull: array[3, float]
  drag: tuple[on: bool; angle, turned: float]
  late, last: float                        ## seconds not yet computed; when the last frame was
  next: Hand                               ## the hand after the step under way
  half: bool                               ## whether half of the next step is done
  done: bool                               ## or all of it
  still: int                               ## steps in which nothing moved
  running, seen, ready: bool

proc part(s: Show; name: string): Element = s.root.querySelector(cstring("[data-part=\"" & name & "\"]"))
proc say(s: Show; text: string) = s.part("hint").textContent = cstring(text)

# ---- what is seen

proc glass(s: Show; night, light: cstring) =
  let p = s.pen
  p.globalAlpha = 1.0
  p.fillStyle = night
  p.beginPath()
  p.arc(cx, cy, radius, 0.0, 2.0 * PI)
  p.fill()

proc foot(s: Show; held: seq[float]) =
  ## What the globe stands on. It turns with the glass, so it shows how the glass is held.
  let p = s.pen
  proc put(x, y, z: float): tuple[x, y, z: float] =
    (cx + radius * (held[0] * x + held[1] * y + held[2] * z), cy - radius * (held[3] * x + held[4] * y + held[5] * z),
     held[6] * x + held[7] * y + held[8] * z)
  p.fillStyle = token("--neutral-7")
  # two rings and the band between them: where the corners of the outline are does not change for a turn about any axis we draw
  let (upper, lower) = (put(0, -0.9, 0), put(0, -1.13, 0))
  let (ax, ay) = (lower.x - upper.x, lower.y - upper.y)
  let long = hypot(ax, ay) + 0.001
  let (nx, ny) = (-ay / long, ax / long)
  p.globalAlpha = 1.0
  p.beginPath()
  p.moveTo(upper.x + nx * radius * 0.45, upper.y + ny * radius * 0.45)
  p.lineTo(lower.x + nx * radius * 0.6, lower.y + ny * radius * 0.6)
  p.lineTo(lower.x - nx * radius * 0.6, lower.y - ny * radius * 0.6)
  p.lineTo(upper.x - nx * radius * 0.45, upper.y - ny * radius * 0.45)
  p.closePath()
  p.fill()
  # notches around it, so that a twist is seen too
  p.strokeStyle = token("--paper")
  p.lineWidth = 5.0
  p.globalAlpha = 0.55
  for k in 0 ..< 10:
    let a = 2.0 * PI * float(k) / 10.0
    let (u, l) = (put(0.52 * cos(a), -1.01, 0.52 * sin(a)), put(0.57 * cos(a), -1.09, 0.57 * sin(a)))
    if u.z < 0.0: continue
    p.beginPath()
    p.moveTo(u.x, u.y)
    p.lineTo(l.x, l.y)
    p.stroke()
  p.globalAlpha = 1.0

proc draw(s: Show; part: float) {.raises: ArrayError.} =
  ## `part` is how far the screen is between the last two steps.
  let p = s.pen
  let x = toFloats(s.before.x + (s.shown - s.before.x) * part)
  let f = toFloats(s.before.faces + (s.faces - s.before.faces) * part)
  let held = toFloats(s.before.held + (s.hand.held - s.before.held) * part)
  p.clearRect(0, 0, side, side)
  s.foot(held)
  let (night, light) = (token("--photo-dark"), token("--photo-light"))
  s.glass(night, light)
  let n = x.len div 3
  let wide = s.g.heap.wide * radius * 1.15
  # the flakes that catch the light are drawn last
  var level = newSeq[int](n)
  for i in 0 ..< n:
    let bright = abs(f[i] * -0.42 + f[n + i] * 0.70 + f[2 * n + i] * 0.58)
    let near = (x[2 * n + i] + 1.0) / 2.0
    # no two flakes are quite as white
    let own = 0.75 + 0.25 * float((i * 5) mod 8) / 7.0
    level[i] = min(levels - 1, int((0.25 + 0.75 * bright * bright) * own * (0.45 + 0.55 * near) * float(levels)))
  p.fillStyle = light
  for l in 0 ..< levels:
    p.globalAlpha = 0.28 + 0.72 * float(l) / float(levels - 1)
    p.beginPath()
    for i in 0 ..< n:
      if level[i] != l: continue
      let closer = 1.0 + 0.10 * x[2 * n + i]
      let (px, py) = (cx + radius * x[i] * closer * 0.985, cy - radius * x[n + i] * closer * 0.985)
      let (fx, fy, fz) = (f[i], -f[n + i], f[2 * n + i])
      let a = arctan2(fy, fx) + PI / 2.0
      let thin = max(0.28, min(1.0, abs(fz)))
      p.moveTo(px + wide * closer * cos(a), py + wide * closer * sin(a))
      p.ellipse(px, py, wide * closer, wide * closer * thin, a, 0.0, 2.0 * PI)
    p.fill()
  # the glass
  p.globalAlpha = 0.5
  p.strokeStyle = token("--neutral-5")
  p.lineWidth = 7.0
  p.beginPath()
  p.arc(cx, cy, radius + 3.0, 0.0, 2.0 * PI)
  p.stroke()
  p.globalAlpha = 0.22
  p.strokeStyle = light
  p.lineCap = "round"
  p.lineWidth = 12.0
  p.beginPath()
  p.arc(cx, cy, radius * 0.9, 1.08 * PI, 1.36 * PI)
  p.stroke()
  # where down is, when the phone says it
  if s.byPhone:
    let (dx, dy) = (s.pull[0], -s.pull[1])
    let flat = hypot(dx, dy)
    if flat > 0.15:
      let (ux, uy) = (dx / flat, dy / flat)
      let (tx, ty) = (cx + ux * (radius + 34.0), cy + uy * (radius + 34.0))
      p.globalAlpha = min(1.0, flat)
      p.fillStyle = token("--primary")
      p.beginPath()
      p.moveTo(tx, ty)
      p.lineTo(tx - ux * 22.0 - uy * 13.0, ty - uy * 22.0 + ux * 13.0)
      p.lineTo(tx - ux * 22.0 + uy * 13.0, ty - uy * 22.0 - ux * 13.0)
      p.closePath()
      p.fill()
  p.globalAlpha = 1.0

# ---- what moves

proc keep(s: Show) {.raises: ArrayError.} =
  s.before = (s.shown, s.faces, s.hand.held)

proc look(s: Show) {.raises: ArrayError.} =
  s.shown = s.hand.held ∙ s.g.x
  s.faces = s.hand.held ∙ s.g.faces

proc finish(s: Show) {.raises: ArrayError.} =
  if not s.half: return
  s.g.finish()
  s.half = false

proc start(s: Show) {.raises: ArrayError.} =
  var felt: Felt
  if s.byPhone:
    let (pull, turning) = s.feel.take()
    # no harder than a hand can: a phone that is dropped says anything
    let hard = sqrt(pull[0] * pull[0] + pull[1] * pull[1] + pull[2] * pull[2])
    let least = if hard > 5.0: 5.0 / hard else: 1.0
    for k in 0 .. 2: s.pull[k] = pull[k] * least
    felt = Felt(pull: asarray(s.pull), turning: clip(asarray(turning), -20.0, 20.0))
  else:
    var pushed, turning = zeros(3)
    if s.busy:
      (pushed, turning) = moving(s.what, s.since)
      s.since += step
      if s.since > lasts[s.what]: s.busy = false
    if s.drag.turned != 0.0:
      turning = turning + asarray([0.0, 0.0, max(-12.0, min(12.0, s.drag.turned / step))])
      s.drag.turned = 0.0
    felt = s.next.feels(pushed, turning, step)
  s.g.turn(felt.turning)
  s.g.start(felt.pull)
  s.half = true

proc atRest(s: Show): bool {.raises: ArrayError.} =
  not s.byPhone and not s.busy and not s.drag.on and s.g.speed < 0.02 and toFloat(max(abs(s.shown - s.before.x))) < 1e-4

proc frame(s: Show; now: float) =
  if not (s.running and s.seen):
    s.running = false
    return
  # a page that was hidden does not catch up
  s.late = min(s.late + (now - s.last) / 1000.0, 2.0 * step)
  s.last = now
  try:
    if s.late >= step:
      # the next step is there already: show the way to it, and begin the one after
      if not s.half and not s.done: s.start()
      s.finish()
      s.keep()
      s.hand = s.next
      s.look()
      s.late -= step
      s.done = false
      if s.atRest(): inc s.still else: s.still = 0
    elif s.half:
      s.finish()
      s.done = true
    if not s.done and not s.half: s.start()
    s.draw(min(1.0, s.late / step))
    if s.still > 30:
      s.running = false
      return
  except ArrayError as e:
    s.say(e.msg)
    return
  discard window.requestAnimationFrame(proc (t: float) = s.frame(t))

proc go(s: Show) =
  if s.running or not s.ready: return
  s.running = true
  s.still = 0
  discard window.requestAnimationFrame(proc (t: float) =
    s.last = t
    s.frame(t))

proc begin(s: Show; what: Gesture) =
  if s.busy or not s.ready: return
  s.byPhone = false
  s.what = what
  s.since = 0.0
  s.busy = true
  s.go()

proc phone(s: Show) =
  proc no() = s.say("This page may not feel the phone. The buttons do the same.")
  if not s.feel.isNil:
    s.byPhone = not s.byPhone
    s.go()
    return
  let f = Feel()
  f.listen(no)
  discard window.setTimeout(proc () =
    if not f.ever: no(), 4000)
  proc wait() =
    if f.ever:
      s.feel = f
      s.byPhone = true
      try: (s.hand, s.next) = (upright(), upright())
      except ArrayError: discard
      s.say("Now tilt the phone, turn it over, shake it, or lay it flat. The mark at the edge of the glass says where down is.")
      s.go()
    else: discard window.setTimeout(wait, 100)
  wait()

proc mount(root: Element) =
  let s = Show(root: root, seen: true)
  var buttons = ""
  for what in Gesture: buttons.add "<button type=\"button\" data-do=\"" & $ord(what) & "\">" & $what & "</button>"
  if canFeel(): buttons.add "<button type=\"button\" data-part=\"phone\">Feel my phone</button>"
  root.innerHTML = cstring("<canvas class=\"app-globe\" role=\"img\" aria-label=\"A snow globe\"></canvas><div class=\"app-buttons\">" & buttons &
    "</div><p class=\"app-note\" data-part=\"hint\" aria-live=\"polite\">Finding the fifty swirls of the water…</p>")
  s.canvas = Canvas(root.querySelector("canvas"))
  s.canvas.width = int(side)
  s.canvas.height = int(side)
  s.pen = s.canvas.pen
  # the still picture first, then the long part, a swirl at a time, so that the page stays awake
  discard window.setTimeout(proc () =
    try:
      s.g = newGlobe(usual())
      (s.hand, s.next) = (upright(), upright())
      s.look()
      s.keep()
      s.draw(1.0)
      let by = s.g.water.startCarry
      let all = size(s.g.water.fades)
      proc next(j: int) =
        try:
          if j < all:
            s.g.water.carryOf(by, j)
            discard window.setTimeout(proc () = next(j + 1), 0)
          else:
            s.ready = true
            s.say("Press a button, or turn the globe with a finger." & (if canFeel(): " With the last button, the snow falls where your phone says down is." else: ""))
            if not calm(): s.go()
        except ArrayError as e: s.say(e.msg)
      next(0)
    except ArrayError as e: s.say(e.msg), 30)
  root.addEventListener("click", proc (ev: Event) =
    let b = Element(ev.target)
    if b.hasAttribute("data-do"): s.begin(Gesture(parseInt($b.getAttribute("data-do"))))
    elif $b.getAttribute("data-part") == "phone": s.phone())
  proc angle(ev: Event): float =
    let box = s.canvas.boxOf
    arctan2(box.top + box.height * cy / side - ev.at("Y"), ev.at("X") - box.left - box.width * cx / side)
  s.canvas.addEventListener("pointerdown", proc (ev: Event) =
    if s.byPhone or not s.ready: return
    s.drag = (true, ev.angle, 0.0)
    s.canvas.hold(ev)
    s.go())
  s.canvas.addEventListener("pointermove", proc (ev: Event) =
    if not s.drag.on: return
    let a = ev.angle
    var d = a - s.drag.angle
    if d > PI: d -= 2.0 * PI
    if d < -PI: d += 2.0 * PI
    s.drag.turned += d
    s.drag.angle = a)
  proc let_go(ev: Event) = s.drag.on = false
  s.canvas.addEventListener("pointerup", let_go)
  s.canvas.addEventListener("pointercancel", let_go)
  root.seenBy(proc (seen: bool) =
    s.seen = seen
    if seen and not calm(): s.go())

for root in document.querySelectorAll(".app[data-app=\"globe\"]"): mount(root)
