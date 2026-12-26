## The snow globe that rings, a first try, compiled with `nim js`: a text grows a crystal (flake.nim), the globe is shaken
## (air.nim), and a crystal that is tapped is heard (bell.nim).
import std/[dom, strutils, math, random]
import narry
import air, bell
import ../narry_0_1/flake
import ../a_sound_as_a_picture/loudspeaker

type
  Canvas {.importc.} = ref object of Element
    width, height: int
  Pen {.importc.} = ref object
    fillStyle, strokeStyle: cstring
    globalAlpha, lineWidth: float
  Box = ref object
    left, top, width, height: float

proc pen(c: Canvas): Pen {.importjs: "#.getContext('2d')".}
proc clearRect(p: Pen; x, y, w, h: float) {.importjs: "#.clearRect(@)".}
proc fillRect(p: Pen; x, y, w, h: float) {.importjs: "#.fillRect(@)".}
proc beginPath(p: Pen) {.importjs: "#.beginPath()".}
proc arc(p: Pen; x, y, r, a, b: float) {.importjs: "#.arc(@)".}
proc moveTo(p: Pen; x, y: float) {.importjs: "#.moveTo(@)".}
proc lineTo(p: Pen; x, y: float) {.importjs: "#.lineTo(@)".}
proc fill(p: Pen) {.importjs: "#.fill()".}
proc stroke(p: Pen) {.importjs: "#.stroke()".}
proc save(p: Pen) {.importjs: "#.save()".}
proc restore(p: Pen) {.importjs: "#.restore()".}
proc clip(p: Pen) {.importjs: "#.clip()".}
proc translate(p: Pen; x, y: float) {.importjs: "#.translate(@)".}
proc rotate(p: Pen; a: float) {.importjs: "#.rotate(#)".}
proc drawImage(p: Pen; c: Canvas; x, y, w, h: float) {.importjs: "#.drawImage(@)".}
proc boxOf(e: Element): Box {.importjs: "#.getBoundingClientRect()".}
proc colourOf(e: Element): cstring {.importjs: "getComputedStyle(#).color".}
proc hold(e: Element; ev: Event) {.importjs: "#.setPointerCapture(#.pointerId)".}
proc now(): float {.importjs: "performance.now()".}
proc calm(): bool {.importjs: "matchMedia('(prefers-reduced-motion: reduce)').matches".}
proc cut(s: cstring; n: int): cstring {.importjs: "Array.from(#).slice(0, #).join('')".}

const
  wide = 720.0               ## points of the drawing along an edge
  most = 6                   ## crystals in the globe
  longest = 24
  apartBy = 0.42             ## seconds from one bell to the next

type Crystal = ref object
  name: string
  picture: Canvas
  bell: Bell
  row, col: seq[float]       ## the tiles of the bell
  sound: seq[float]          ## of a hit at its tip
  angle, size: float
  struck: float              ## when it last rang

let
  root = document.getElementById("globe-app")
  globe = Canvas(document.getElementById("globe"))
  ink = globe.pen
proc part(name: string): Element = root.querySelector(cstring("[data-part=\"" & name & "\"]"))
proc colour(name: string): cstring = part(name).colourOf

var
  sky = stillAir()
  snow = fresh(700, 0.008, 0.05, 0.16, 3)
  chance = randomState(5)
  large = Snow(x: zeros(0), y: zeros(0), fall: zeros(0), rest: zeros(0), wide: zeros(0))
  crystals: seq[Crystal]
  f: Flake                   ## the crystal that grows
  picture: Canvas
  name = ""
  growing = false
  next: seq[string]
  upside = -1e9              ## when the globe was last shaken
  front: Crystal             ## the crystal that came forward to be heard
  tile = 0                   ## where it was hit
  moving = true
  last, lastTick = 0.0
  hand: tuple[down: bool; x, y, far: float]

proc edgeOf(text: string): int =
  ## How far the crystal of a text grows: small ones ring higher.
  var n = 7
  for letter in text: n = (n * 33 + ord(letter)) mod 65521
  32 + 7 * (n mod 5)

proc paint(f: Flake; canvas: Canvas) =
  ## The crystal in one picture, a dot for each cell of ice.
  const side = 480.0
  canvas.width = int(side)
  canvas.height = int(side)
  let p = canvas.pen
  let cells = nonzero(f.water >= 1.0)
  let (row, col) = (toFloats(astype(cells[0], dtFloat64)), toFloats(astype(cells[1], dtFloat64)))
  let step = side / float(2 * f.edge + 1)
  p.fillStyle = colour("ice")
  p.beginPath()
  for i in 0 ..< row.len:
    let (r, c) = (row[i] - float(f.edge), col[i] - float(f.edge))
    let (x, y) = (side / 2 + (c + r / 2) * step, side / 2 + r * step * 0.8660254)
    p.moveTo(x + step * 0.62, y)
    p.arc(x, y, step * 0.62, 0.0, 6.2832)
  p.fill()

proc hint(text: string) = part("hint").textContent = cstring(text)

proc begin(text: string) =
  name = text
  f = seedIn(weatherOf(text), edge = edgeOf(text))
  picture = Canvas(document.createElement("canvas"))
  growing = true
  front = nil

proc finish() =
  growing = false
  f.paint(picture)
  let c = Crystal(name: name, picture: picture, bell: bellOf(f), size: 0.7, struck: -1e9)
  c.row = toFloats(astype(c.bell.row, dtFloat64))
  c.col = toFloats(astype(c.bell.col, dtFloat64))
  c.sound = toFloats(c.bell.hit(0))
  if crystals.len == most:
    crystals.delete(0)
    large.dropFirst()
  let width = 0.05 + 0.0021 * float(f.edge)
  crystals.add c
  large.add(0.5 + rand(0.04) - 0.02, 0.4, 0.11 + 0.0006 * float(60 - f.edge), ground + 0.045 - width / 2 + rand(0.02), width)
  moving = true
  part("ring").removeAttribute("hidden")
  hint(name & " has " & $c.row.len & " tiles, and rings lowest at " & $int(toFloat(c.bell.pitch[0])) & " hertz. Tap it to hear it.")
  if next.len > 0:
    begin(next[0])
    next.delete(0)

proc tick() =
  ## Grows for a few milliseconds, so that every browser keeps up.
  if not growing: return
  let started = now()
  var steps = 0
  while not f.done and steps < 14 and now() - started < 22:
    f.grow()
    inc steps
  if f.done: finish()
  elif not calm(): f.paint(picture)

# ---- hearing

proc strike(c: Crystal; at: int) =
  front = c
  tile = at
  c.struck = now()
  playSamples(@[toFloats(c.bell.hit(at))], rate, proc (part: float) = discard, proc () = discard)
  hint(c.name & " rings. Tap another part of it, or outside it to put it back.")

proc ringAll() =
  ## From left to right, one after the other.
  if crystals.len == 0: return
  front = nil
  let x = toFloats(large.x)
  var order: seq[int]
  for i in 0 ..< crystals.len:
    var k = order.len
    while k > 0 and x[order[k - 1]] > x[i]: dec k
    order.insert(i, k)
  let gap = int(apartBy * float(rate))
  var all = newSeq[float](gap * (order.len - 1) + crystals[0].sound.len)
  for k, i in order:
    for n, v in crystals[i].sound: all[k * gap + n] += v * 0.5
    crystals[i].struck = now() + float(k) * apartBy * 1000
  playSamples(@[all], rate, proc (part: float) = discard, proc () = discard)

proc shake() =
  front = nil
  upside = now()
  moving = true

# ---- the phone itself: a page may feel how it moves, on an iPhone only after asking, from a press

type Motion {.importc: "DeviceMotionEvent".} = ref object of Event
proc feels(): bool {.importjs: "('DeviceMotionEvent' in window && navigator.maxTouchPoints > 0 && (() => true)(@))".}
proc ask(yes, no: proc ()) {.importjs: "((y, n) => { const D = DeviceMotionEvent; if (!D.requestPermission) y(); else D.requestPermission().then(a => a == 'granted' ? y() : n(), n) })(@)".}
proc along(m: Motion): float {.importjs: "(#.acceleration.x || 0)".}
proc upward(m: Motion): float {.importjs: "(#.acceleration.y || 0)".}
proc known(m: Motion): bool {.importjs: "(#.acceleration?.x != null)".}

var
  felt = false               ## whether a movement was ever heard of
  listening = false

proc byHand(ev: Event) =
  let m = Motion(ev)
  if not m.known: return
  felt = true
  let (x, y) = (m.along, m.upward)
  let hard = hypot(x, y)     # metres a second, each second; a walk is about 3
  if hard < 6.0: return
  # the glass moves and the air stays behind: it is pushed the other way. The phone counts y upwards, the page downwards
  let push = min(0.5, hard * 0.02) / hard
  for k in 0 .. 2: sky.push(0.25 + 0.25 * float(k), 0.72, -x * push, y * push, 0.12)
  moving = true
  if hard > 14.0 and now() - upside > 500: shake()

proc giveUp() = hint("This page cannot feel the phone move here. The shake button does the same.")

proc listen() =
  if listening: return
  ask(proc () =
        listening = true
        window.addEventListener("devicemotion", byHand)
        hint("Now shake the phone.")
        discard window.setTimeout(proc () = (if not felt: giveUp()), 1500),
      giveUp)

# ---- what is seen

const frontWide = 0.86       ## how much of the globe a crystal fills when it comes forward

proc spot(c: Crystal; i: int): tuple[x, y, step: float] =
  ## Where a tile of the crystal in front is drawn.
  var far = 1.0
  for k in 0 ..< c.row.len: far = max(far, max(abs(c.row[k]), max(abs(c.col[k]), abs(c.row[k] + c.col[k]))))
  let step = wide * frontWide / (2.0 * far + 1.0)
  (wide / 2 + (c.col[i] + c.row[i] / 2) * step, wide / 2 + c.row[i] * step * 0.8660254, step)

proc drawFront(at: float) =
  let c = front
  let t = (at - c.struck) / 1000
  let moved = c.bell.swing(tile, max(0.0, t), 320.0)
  let h = toFloats(moved)
  # the colours say which way and where most, at every moment; how loud is only in how they fade
  let usual = sqrt(toFloat(mean(moved * moved))) + 1e-9
  ink.globalAlpha = 0.72
  ink.fillStyle = colour("sky")
  ink.fillRect(0, 0, wide, wide)
  let (pale, up, down) = (colour("ice"), colour("up"), colour("down"))
  let step = c.spot(0).step
  for i in 0 ..< h.len:
    let s = (x: wide / 2 + (c.col[i] + c.row[i] / 2) * step, y: wide / 2 + c.row[i] * step * 0.8660254)
    let level = min(1.0, 0.75 * abs(h[i]) / usual) * exp(-0.7 * max(0.0, t))
    ink.beginPath()
    ink.arc(s.x, s.y, step * (0.5 + 0.22 * level * (if h[i] > 0: 1.0 else: -0.6)), 0.0, 6.2832)
    ink.globalAlpha = 1.0
    ink.fillStyle = pale
    ink.fill()
    ink.globalAlpha = level
    ink.fillStyle = if h[i] > 0: up else: down
    ink.fill()
  ink.globalAlpha = 1.0

proc draw(at: float) =
  ink.clearRect(0, 0, wide, wide)
  ink.save()
  ink.beginPath()
  ink.arc(wide / 2, wide / 2, wide * 0.485, 0.0, 6.2832)
  ink.clip()
  ink.fillStyle = colour("sky")
  ink.fillRect(0, 0, wide, wide)
  let pale = colour("ice")
  ink.globalAlpha = 0.3
  ink.fillStyle = pale
  ink.fillRect(0, wide * (ground + 0.012), wide, wide)
  let (x, y) = (toFloats(snow.x), toFloats(snow.y))
  ink.globalAlpha = 0.85
  ink.beginPath()
  for i in 0 ..< x.len:
    let r = 1.8 + float(i mod 5) * 0.55
    ink.moveTo(x[i] * wide + r, y[i] * wide)
    ink.arc(x[i] * wide, y[i] * wide, r, 0.0, 6.2832)
  ink.fill()
  ink.globalAlpha = 1.0
  let (cx, cy, cw) = (toFloats(large.x), toFloats(large.y), toFloats(large.wide))
  for i, c in crystals:
    if c == front: continue
    let rung = (at - c.struck) / 1000
    let swell = if rung > 0 and rung < 0.7: 1.0 + 0.35 * sin(rung / 0.7 * PI) else: 1.0
    let s = c.size * wide * swell
    ink.save()
    ink.translate(cx[i] * wide, cy[i] * wide)
    ink.rotate(c.angle)
    ink.drawImage(c.picture, -s / 2, -s / 2, s, s)
    ink.restore()
  if growing and picture != nil and picture.width > 0:
    let s = 0.7 * wide
    ink.drawImage(picture, wide / 2 - s / 2, wide * 0.4 - s / 2, s, s)
  if front != nil: drawFront(at)
  ink.restore()
  ink.beginPath()
  ink.arc(wide / 2, wide / 2, wide * 0.485, 0.0, 6.2832)
  ink.lineWidth = 7
  ink.strokeStyle = colour("glass")
  ink.stroke()

proc move(at, seconds: float) =
  ## The air, then what it carries.
  let turned = (at - upside) / 1000
  let shaken = turned < 0.6
  if shaken:
    for k in 1 .. 3:
      let a = rand(2.0) * PI
      let s = rand(1.0)
      sky.push(0.5 + rand(0.6) - 0.3, 0.55 + rand(0.5) - 0.2, 0.5 * cos(a), 0.4 * sin(a) - 0.12 * s, 0.05 + rand(0.05))
  if moving or shaken:
    sky.blow(seconds)
    let weight = if shaken: -3.6 else: 1.0
    snow.carry(sky, seconds, weight, chance)
    if crystals.len > 0:
      let before = toFloats(large.x)
      large.carry(sky, seconds, if shaken: -3.0 else: 1.0)
      large.apart(seconds)
      let after = toFloats(large.x)
      for i, c in crystals: c.angle += (after[i] - before[i]) * 5.0
    moving = shaken or hand.down or sky.speed > 0.004 or toFloat(max(snow.rest - snow.y)) > 0.002 or
      (crystals.len > 0 and toFloat(max(large.rest - large.y)) > 0.002)
  let goal = toFloats(large.wide)
  for i, c in crystals:
    let part = min(1.0, seconds * 3.5)
    if abs(c.size - goal[i]) > 0.0005: c.size += (goal[i] - c.size) * part

proc frame(at: float) =
  let seconds = min(0.05, (at - last) / 1000)
  if seconds > 0.015:
    last = at
    if at - lastTick > 40:
      lastTick = at
      tick()
    move(at, seconds)
    draw(at)
  discard window.requestAnimationFrame(frame)

# ---- the hand

proc place(ev: Event): tuple[x, y: float] =
  let box = globe.boxOf
  let e = MouseEvent(ev)
  ((float(e.clientX) - box.left) / box.width, (float(e.clientY) - box.top) / box.height)

proc tap(x, y: float) =
  if front != nil:
    var (best, at) = (1e9, 0)
    for i in 0 ..< front.row.len:
      let s = front.spot(i)
      let d = hypot(s.x - x * wide, s.y - y * wide)
      if d < best: (best, at) = (d, i)
    if best < 40: strike(front, at) else: front = nil
    return
  let (cx, cy, cw) = (toFloats(large.x), toFloats(large.y), toFloats(large.wide))
  var (best, at) = (0.03, -1)
  for i in 0 ..< crystals.len:
    let d = hypot(cx[i] - x, cy[i] - y) - cw[i] / 2
    if d < best: (best, at) = (d, i)
  if at >= 0: strike(crystals[at], 0)

globe.addEventListener("pointerdown", proc (ev: Event) =
  let p = place(ev)
  hand = (true, p.x, p.y, 0.0)
  globe.hold(ev))
globe.addEventListener("pointermove", proc (ev: Event) =
  if not hand.down: return
  let p = place(ev)
  let (dx, dy) = (p.x - hand.x, p.y - hand.y)
  hand.far += hypot(dx, dy)
  if hand.far > 0.03 and front == nil:
    sky.push(p.x, p.y, max(-0.6, min(0.6, dx * 9.0)), max(-0.6, min(0.6, dy * 9.0)), 0.09)
    moving = true
  (hand.x, hand.y) = (p.x, p.y))
globe.addEventListener("pointerup", proc (ev: Event) =
  if hand.down and hand.far < 0.03: tap(hand.x, hand.y)
  hand.down = false)
globe.addEventListener("pointercancel", proc (ev: Event) = hand.down = false)

let field = root.querySelector(".app-name")
root.querySelector("form").addEventListener("submit", proc (ev: Event) =
  ev.preventDefault()
  field.blur()
  let text = ($cut(field.value, longest)).strip
  if text.len == 0: return
  field.value = ""
  for c in crystals:
    if c.name == text:
      hint(text & " is in the globe already.")
      return
  if growing: (if text != name and text notin next: next.add text)
  else: begin(text))
part("shake").addEventListener("click", proc (ev: Event) = shake())
if feels(): part("phone").removeAttribute("hidden")
part("phone").addEventListener("click", proc (ev: Event) = listen())
part("ring").addEventListener("click", proc (ev: Event) = ringAll())

randomize()
globe.width = int(wide)
globe.height = int(wide)
begin("narry")
discard window.requestAnimationFrame(frame)
