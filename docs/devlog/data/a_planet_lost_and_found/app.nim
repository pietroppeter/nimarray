## The board to press of the post *A planet lost, and found with least squares*, compiled with `nim js` when the page is built. It is
## nimarray in the browser: a finger moves a sighting, and `bestOrbit` of orbit.nim finds the orbit again on real `Array`s. The page
## calls `firstPanel` too, for what is shown before the script runs.
import std/strutils
from std/math import `mod`
import nimarray
import orbit, sightings, pictures

type Board* = object
  first, now: Sky              ## the sightings as they were, and as the reader has them
  best, orbit: Array           ## the orbit of the first, and of the second
  there: Sky                   ## the sky of 7 December
  moved*: int                  ## the sighting that was moved, or -1
  by*: float                   ## how far, in seconds of arc
  rule*: Rule
  resting*: bool               ## the orbit has stopped changing
  day, zero, bent: seq[float]

const names = ["1 January", "2 January", "3 January", "4 January", "10 January", "13 January", "14 January", "19 January", "21 January",
  "22 January", "23 January", "28 January", "30 January", "31 January", "1 February", "2 February", "5 February", "8 February", "11 February"]

proc follow*(b: var Board; turns = 2) {.raises: ArrayError.} =
  ## Moves the orbit a few steps closer to the best one for the sightings as they are now.
  let before = b.orbit
  b.orbit = bestOrbit(b.now, b.orbit, b.rule, turns = turns)
  b.resting = toFloat(max(abs(b.orbit - before))) < 1e-7
  # the bend: where the new orbit would have been seen, beside the first one
  b.bent = toFloats(3600.0 * (sightOf(b.orbit, b.first).lat - sightOf(b.best, b.first).lat))

proc put*(b: var Board; which: int; by: float) {.raises: ArrayError.} =
  ## Sighting `which` is moved up by `by` seconds of arc from where Piazzi had it. The others go back.
  b.moved = which
  b.by = by
  let lat = copy(b.first.lat)
  if which >= 0: lat[which] = toFloat(lat[which]) + by / 3600.0
  b.now = b.first
  b.now.lat = lat
  b.resting = false

proc fresh*(): Board {.raises: ArrayError.} =
  let first = piazzi()
  let best = bestOrbit(first, guess(first))
  result = Board(first: first, now: first, best: best, orbit: best, there: zach(), moved: -1, rule: squares)
  result.day = toFloats(first.day)
  result.zero = toFloats(missesOf(best, first))[days ..< 2 * days]
  result.follow()

proc touch*(b: var Board; x, y: float; pick: bool) {.raises: ArrayError.} =
  ## A finger at a place of the strip. When it comes down it picks the sighting nearest to it from side to side.
  if pick:
    var nearest = 0
    for i in 1 ..< days:
      if abs(stripX(b.day[i]) - x) < abs(stripX(b.day[nearest]) - x): nearest = i
    b.moved = nearest
  let at = min(max((80.0 - y) / 72.0 * reach, -reach), reach)
  b.put(b.moved, at - b.zero[b.moved])

proc choose*(b: var Board; what: string) {.raises: ArrayError.} =
  case what
  of "back": b.put(-1, 0.0)
  of "wild": b.put(days - 1, 120.0)
  of "squares": b.rule = squares
  of "sizes": b.rule = sizes
  else: discard
  b.resting = false

# ---- what is on the page

proc off*(b: Board): float {.raises: ArrayError.} =
  ## How far from the place where it was found, in degrees of longitude and latitude.
  let s = sightOf(b.orbit, b.there)
  let across = (toFloat(s.long[0]) - toFloat(b.there.long[0]) + 540.0) mod 360.0 - 180.0
  toFloat(hypot(asarray(across), s.lat - b.there.lat)[0])

proc facts*(b: Board): string {.raises: ArrayError.} =
  let moved = if b.moved < 0: "none moved" else: names[b.moved] & " moved by <b>" & $int(abs(b.by) + 0.5) & "″</b>"
  "<span>" & moved & "</span> <span>December: off by <b>" & formatFloat(b.off, ffDecimal, 1) & "°</b></span>"

proc bentStrip*(b: Board): string =
  var y = b.zero
  if b.moved >= 0: y[b.moved] += b.by
  curve(b.day, b.bent, "ours") & dots(b.day, y, b.moved)

proc marks(b: Board): seq[Mark] {.raises: ArrayError.} =
  let s = sightOf(b.orbit, b.there)
  @[Mark(long: toFloat(b.there.long[0]), lat: toFloat(b.there.lat[0]), class: "fill-found", name: "found here", under: true),
    Mark(long: toFloat(s.long[0]), lat: toFloat(s.lat[0]), class: "fill-ours", name: "the orbit says")]

proc orbits(b: Board): string {.raises: ArrayError.} = ellipse(b.best, "was") & onOrbit(b.orbit, "ours")

proc buttons*(b: Board): string =
  proc button(what, label: string; on = false): string =
    "<button type=\"button\" data-do=\"" & what & "\"" & (if on: " class=\"app-on\"" else: "") & ">" & label & "</button>"
  "<div class=\"app-buttons\">" & button("wild", "a wild one") & button("back", "put it back") & "</div><div class=\"app-buttons\">" &
    button("squares", "least squares", b.rule == squares) & button("sizes", "least sizes", b.rule == sizes) & "</div>"

proc panel*(b: Board): string {.raises: ArrayError.} =
  "<p class=\"app-title\">1. The sightings, January and February 1801</p>" &
    strip(b.bentStrip, "Nineteen dots, one for each sighting, and the line of the orbit", drag = true) &
    "<p class=\"app-facts\">" & b.facts & "</p><div data-part=\"buttons\">" & b.buttons & "</div>" &
    "<p class=\"app-title\">2. The sky, 7 December 1801</p>" &
    skyMap(b.marks, "A map of the sky with the place where Ceres was found and the place the orbit gives") &
    "<p class=\"app-title\">3. The orbit, from above</p>" &
    above(b.orbits, "The sun, the orbit of the earth, and the orbit of Ceres")

proc firstPanel*(): string {.raises: ArrayError.} = panel(fresh())

when defined(js) and isMainModule:
  import std/dom

  type Figure = ref object
    root: Element
    b: Board
    down: bool

  proc render(f: Figure) =
    ## Only what changes is written again: the strip under the finger and the buttons stay.
    proc write(where, what: string) = f.root.querySelector(cstring(where)).innerHTML = cstring(what)
    write("[data-part=\"strip\"]", f.b.bentStrip)
    write(".app-facts", f.b.facts)
    write("[data-part=\"sky\"]", skyMarks(f.b.marks))
    write("[data-part=\"above\"]", f.b.orbits)

  proc finger(f: Figure; ev: MouseEvent; pick: bool) =
    let box = f.root.querySelector("[data-i=\"strip\"]").getBoundingClientRect()
    f.b.touch((float(ev.clientX) - box.left) / box.width * wide, (float(ev.clientY) - box.top) / box.height * 160.0, pick)

  proc capture(node: Element; ev: Event) {.importjs: "#.setPointerCapture(#.pointerId)".}

  for root in document.querySelectorAll(".app[data-app=\"planet\"]"):
    let f = Figure(root: root, b: fresh())
    root.innerHTML = cstring(f.b.panel)
    let drag = root.querySelector("[data-i=\"strip\"]")
    drag.addEventListener("pointerdown", proc (ev: Event) =
      f.down = true
      capture(drag, ev)
      f.finger(MouseEvent(ev), true))
    drag.addEventListener("pointermove", proc (ev: Event) =
      if f.down: f.finger(MouseEvent(ev), false))
    for name in ["pointerup", "pointercancel"]:
      drag.addEventListener(cstring(name), proc (ev: Event) = f.down = false)
    root.addEventListener("click", proc (ev: Event) =
      let what = Element(ev.target).getAttribute("data-do")
      if what != nil and what.len > 0:
        f.b.choose($what)
        root.querySelector("[data-part=\"buttons\"]").innerHTML = cstring(f.b.buttons))
    discard dom.window.setInterval(proc () =
      if not f.b.resting:
        f.b.follow()
        f.render(), 40)
