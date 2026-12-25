## The snowflake with a crank in the page, compiled with `nim js` when the page is built: crystal.nim and screen.nim are
## the console's own, and this file has what the console brings by itself, a screen, a crank and buttons.
import std/[dom, math]
import nimarray
import crystal, screen

const
  edge = 60
  degreesPerStep = 6.0
  names = ["nimarray", "Nim", "Nimony", "NumPy", "SciNim", "Pietro"]
  starts = ["ne", "fio", "kri", "sno", "al", "bri", "mi", "la", "zu", "ge"]
  ends = ["ve", "cco", "sta", "wy", "ba", "na", "lo", "ra", "mi", "lu"]

type
  Context {.importjs: "CanvasRenderingContext2D".} = ref object
    fillStyle, font: cstring
  Pixels {.importjs: "ImageData".} = ref object
  Console = ref object
    root, crank, arm: Element
    context: Context
    pixels: Pixels
    frame: array[rowBytes * screenHeight, uint8]
    flake: Flake
    name: string
    place, milliseconds: int
    owed, angle: float
    turning, alone, air, dirty: bool

proc getContext(canvas: Element): Context {.importjs: "#.getContext('2d')".}
proc newPixels(c: Context; w, h: int): Pixels {.importjs: "#.createImageData(#, #)".}
proc put(p: Pixels; at, value: int) {.importjs: "#.data[#] = #".}
proc putPixels(c: Context; p: Pixels; x, y: int) {.importjs: "#.putImageData(#, #, #)".}
proc fillText(c: Context; text: cstring; x, y: int) {.importjs: "#.fillText(#, #, #)".}
proc now(): float {.importjs: "performance.now()".}
proc capture(e: Element; ev: Event) {.importjs: "#.setPointerCapture(#.pointerId)".}
proc x(ev: Event): float {.importjs: "#.clientX".}
proc y(ev: Event): float {.importjs: "#.clientY".}
proc key(ev: Event): cstring {.importjs: "#.key".}

proc plant(c: Console; name: string) =
  c.name = name
  c.flake = seedIn(weatherOf(name), edge)
  c.owed = 0
  c.dirty = true

proc show(c: Console) =
  c.frame.clear()
  c.frame.paint(c.flake, c.air)
  for y in 0 ..< screenHeight:
    for x in 0 ..< screenWidth:
      let white = (c.frame[y * rowBytes + x shr 3] and (0x80'u8 shr (x and 7))) != 0
      let at = 4 * (y * screenWidth + x)
      for part in 0 .. 2: c.pixels.put(at + part, if white: 235 else: 28)
      c.pixels.put(at + 3, 255)
  c.context.putPixels(c.pixels, 0, 0)
  c.context.fillStyle = "rgb(235, 235, 235)"
  c.context.font = "600 17px monospace"
  c.context.fillText(cstring(c.name), 276, 32)
  c.context.font = "14px monospace"
  c.context.fillText(cstring($c.flake.steps & " steps"), 276, 58)
  if c.milliseconds > 0: c.context.fillText(cstring($c.milliseconds & " ms a step"), 276, 80)
  if c.flake.done: c.context.fillText("done", 276, 108)
  elif c.flake.steps == 0: c.context.fillText("turn the crank", 276, 108)
  c.arm.setAttribute("transform", cstring("rotate(" & $int(c.angle) & " 60 60)"))
  c.crank.setAttribute("aria-valuenow", cstring($c.flake.steps))

proc turn(c: Console; degrees: float) =
  c.angle = c.angle + degrees
  if degrees > 0 and not c.flake.done: c.owed += degrees / degreesPerStep
  c.dirty = true

proc angleOf(c: Console; ev: Event): float =
  let box = c.crank.getBoundingClientRect()
  radToDeg(arctan2(ev.y - (box.top + box.bottom) / 2, ev.x - (box.left + box.right) / 2))

proc tick(c: Console) =
  if c.alone: c.turn(2 * degreesPerStep)
  let start = now()
  while c.owed >= 1 and not c.flake.done and now() - start < 30:
    let before = now()
    c.flake.grow()
    c.milliseconds = int(round(now() - before))
    c.owed -= 1
    c.dirty = true
  if c.owed > 60: c.owed = 60
  if c.flake.done:
    c.owed = 0
    if c.alone:
      c.alone = false
      c.root.querySelector("[data-do=\"alone\"]").classList.remove("app-on")
  if c.dirty: c.show()
  c.dirty = false

proc press(c: Console; what: string) =
  case what
  of "next", "before":
    c.place = (c.place + (if what == "next": 1 else: names.len - 1)) mod names.len
    c.plant(names[c.place])
  of "new":
    let draw = int(now())
    c.plant(starts[draw mod starts.len] & ends[(draw div 10) mod ends.len])
  of "air", "alone":
    if what == "air": c.air = not c.air
    else: c.alone = not c.alone and not c.flake.done
    c.dirty = true
    let button = c.root.querySelector(cstring("[data-do=\"" & what & "\"]"))
    if (if what == "air": c.air else: c.alone): button.classList.add("app-on") else: button.classList.remove("app-on")
  else: discard

proc main() =
  for root in document.querySelectorAll(".app[data-app=\"crank\"]"):
    let c = Console(root: root)
    root.innerHTML = """<div class="app-console"><canvas class="app-screen" width="400" height="240" role="img"
aria-label="A snow crystal on a black and white screen"></canvas><svg class="app-crank" viewBox="0 0 120 120" role="slider" tabindex="0"
aria-label="The crank: turn it to grow the crystal" aria-valuemin="0" aria-valuemax="4000" aria-valuenow="0"><circle cx="60" cy="60" r="54"/><g><path
d="M60 60V20"/><circle cx="60" cy="20" r="14"/></g><circle cx="60" cy="60" r="7"/></svg></div><div class="app-buttons"><button type="button" data-do="before"
aria-label="The name before">◀</button><button type="button" data-do="next" aria-label="The next name">▶</button><button type="button"
data-do="new">A: a new one</button><button type="button" data-do="air">B: the water</button><button type="button" data-do="alone">turn it for me</button></div>"""
    c.crank = root.querySelector(".app-crank")
    c.arm = c.crank.querySelector("g")
    c.context = root.querySelector("canvas").getContext()
    c.pixels = c.context.newPixels(screenWidth, screenHeight)
    c.plant(names[0])
    root.addEventListener("click", proc (ev: Event) =
      let target = Element(ev.target)
      if target.hasAttribute("data-do"): c.press($target.getAttribute("data-do")))
    c.crank.addEventListener("pointerdown", proc (ev: Event) =
      c.crank.capture(ev)
      c.turning = true
      c.angle = c.angleOf(ev) + 90            # the handle comes under the finger
      c.dirty = true)
    c.crank.addEventListener("pointermove", proc (ev: Event) =
      if c.turning:
        var moved = (c.angleOf(ev) + 90 - c.angle) mod 360
        if moved > 180: moved -= 360
        if moved < -180: moved += 360
        c.turn(moved))
    for over in ["pointerup", "pointercancel"]:
      c.crank.addEventListener(cstring(over), proc (ev: Event) = c.turning = false)
    c.crank.addEventListener("keydown", proc (ev: Event) =
      if ev.key in [cstring"ArrowRight", "ArrowUp"]:
        ev.preventDefault()
        c.turn(30))
    discard window.setInterval(proc () = c.tick(), 33)

# the script comes after the figure in the page, so it is there already
main()
