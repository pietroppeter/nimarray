## The figures to press of the post *Two drums that sound the same*, compiled with `nim js` when the page is built. It is nimarray in
## the browser: the drums are tuned there (`eigh`) at the first press, and every sound is a matrix product. A drum sounds only when it is hit.
import std/[dom, strutils]
import nimarray
import ../a_sound_as_a_picture/audio
import panels, strike, surface

proc attr(node: Element; name: string): string =
  ## The attribute `name` of the element or of the nearest one around it that has it.
  var n = node
  while n != nil and n != document.documentElement:
    if n.hasAttribute(name.cstring): return $n.getAttribute(name.cstring)
    n = Element(n.parentNode)
  result = ""

type Box = ref object
  left, top, width, height: float
proc boxOf(e: Element): Box {.importjs: "#.getBoundingClientRect()".}

const slower = 60.0       ## the skin is drawn this many times slower than it moves

proc mountPair(root: Element; which: string) =
  var p: Pair
  var ready = false
  var frames: Interval

  proc calm() =
    if frames != nil: window.clearInterval(frames)
    frames = nil

  proc animate(k: int) =
    ## Colours the tiles of the drum that was hit: only what changed is written.
    let tiles = root.querySelectorAll(("[data-drum='" & $k & "'] .drum-tile").cstring)
    let (shapes, point) = (p.shapes[k], p.hits[k])
    var most = 0.0
    var t = 0.0
    frames = window.setInterval(proc () =
      t += 0.05 / slower
      let h = toFloats(shapeAt(shapes, p.pitch, point, t))
      var now = 0.0
      for v in h: now = max(now, abs(v))
      if t < 0.004: most = max(most, now)
      for n, tile in tiles:
        let level = min(1.0, 1.6 * abs(h[n]) / most)
        tile.setAttribute("fill-opacity", formatFloat(level, ffDecimal, 2).cstring)
        tile.setAttribute("class", (if h[n] < 0: cstring"drum-tile drum-below" else: cstring"drum-tile"))
        tile.style.setProperty("fill-opacity", formatFloat(level, ffDecimal, 2).cstring)
      if t > 0.18:
        calm()
        for tile in tiles: tile.style.setProperty("fill-opacity", "0"), 50)

  root.addEventListener("click", proc (ev: Event) =
    let target = Element(ev.target)
    let (drum, again, back) = (target.attr("data-drum"), target.attr("data-again"), target.attr("data-back"))
    if drum.len + again.len + back.len == 0: return
    if not ready:
      p = pairOf(which)
      ready = true
    var k = 0
    if back.len > 0:
      let first = pairOf(which)
      for d in 0 .. 1: p.strikeAt(d, first.hits[d])
    elif again.len > 0: k = parseInt(again)
    else:
      k = parseInt(drum)
      let box = boxOf(root.querySelector("svg.drum"))
      let e = MouseEvent(ev)
      let unit = 340.0 / box.width
      p.strikeAt(k, p.nearest(k, (float(e.clientX) - box.left) * unit, (float(e.clientY) - box.top) * unit))
    calm()
    root.innerHTML = hitPanel(p, which == "twins").cstring
    if back.len > 0: return
    play(p.sounds[k], rate, proc (part: float) = discard, proc () = discard)
    animate(k))

proc mountMembrane(root: Element) =
  var tuned: Tuned
  var ready = false
  root.addEventListener("click", proc (ev: Event) =
    let terms = Element(ev.target).attr("data-terms")
    if terms.len == 0: return
    if not ready:
      tuned = tuneIt()
      ready = true
    root.innerHTML = membranePanel(tuned, parseInt(terms)).cstring)

for root in document.querySelectorAll(".app[data-app]"):
  case $root.getAttribute("data-app")
  of "drums": mountPair(root, "drums")
  of "twins": mountPair(root, "twins")
  of "membrane": mountMembrane(root)
  else: discard
