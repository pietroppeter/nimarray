## The valley to walk in of the post *How an optimiser stops*, compiled with `nim js` when the page is
## built: walk.nim itself, on nimarray, in the browser. The page calls `firstPanel` too, for what is shown
## before the script runs.
import std/strutils
import nimarray
import walk, check, chart

type Hiker* = object
  w: Walk
  path: seq[(float, float)]
  memory: int
  playing: bool
  start: (float, float)

proc place(x: Array): (float, float) {.raises: ArrayError.} = (toFloat(x[0]), toFloat(x[1]))

proc look(h: var Hiker) {.raises: ArrayError.} =
  ## The walk asks for one place, and is told what is there.
  if h.w.why != walking: return
  let here = h.w.x
  let before = h.w.steps
  let (v, g) = valleyAt(here)
  tell(h.w, v, g)
  if h.w.steps > before or h.w.calls == 1: h.path.add place(here)

proc fresh*(start = (-1.2, 1.0); memory = 10): Hiker {.raises: ArrayError.} =
  result = Hiker(w: walkFrom(asarray(@[start[0], start[1]]), tol = 1e-4, memory = memory, most = 20000), path: @[],
                 memory: memory, playing: false, start: start)
  look(result)

proc short(x: float): string = (if x >= 0.01 or x == 0.0: formatFloat(x, ffDecimal, 2) else: formatFloat(x, ffScientific, 0))

proc panel*(h: Hiker): string {.raises: ArrayError.} =
  proc button(what, label: string; on = false): string =
    "<button type=\"button\" data-do=\"" & what & "\"" & (if on: " class=\"app-on\"" else: "") & ">" & label & "</button>"
  let over = h.w.why != walking
  let (a, b) = h.path[h.path.len - 1]
  let (v, g) = valleyAt(asarray(@[a, b]))
  let note =
    if h.path.len == 1 and not over: "Down is where the ground is pale; the cross is the lowest point. The empty square is where it will look first."
    elif not over: "The empty square is the next place to look."
    elif h.w.why == slope: "It stopped: no slope is over 0.0001. The lowest point is " & short(max(abs(a - 1.0), abs(b - 1.0))) & " away."
    else: "It stopped: " & $h.w.why & "."
  result = "<p class=\"app-facts\"><span>steps <b>" & $h.w.steps & "</b></span> <span>looks <b>" & $h.w.calls & "</b></span> <span>height <b>" & short(v) &
    "</b></span> <span>slope <b>" & short(largest(g)) & "</b></span></p><div class=\"app-drawing\">" & valleyMap(h.path, place(h.w.x), not over) &
    "</div><p class=\"app-note\">" & note & "</p><div class=\"app-buttons\">" & button("walk", if h.playing: "■ stop" else: "▶ walk", h.playing) &
    button("one", "one look") & button("again", "start again") & "</div><div class=\"app-buttons\">" & button("m0", "remembers nothing", h.memory == 0) &
    button("m1", "1 step", h.memory == 1) & button("m10", "10 steps", h.memory == 10) & "</div>"

proc firstPanel*(): string {.raises: ArrayError.} = panel(fresh())

when defined(js) and isMainModule:
  import std/dom

  proc attr(node: Element; name: cstring): string =
    ## The attribute `name` of the element or of the nearest one around it that has it.
    var n = node
    while n != nil and n != document.documentElement:
      if n.hasAttribute(name): return $n.getAttribute(name)
      n = Element(n.parentNode)
    ""

  type Figure = ref object
    root: Element
    h: Hiker

  proc render(f: Figure) = f.root.innerHTML = panel(f.h).cstring

  proc press(f: Figure; ev: MouseEvent) =
    let target = Element(ev.target)
    case target.attr("data-do")
    of "walk":
      if f.h.w.why != walking: f.h = fresh(f.h.start, f.h.memory)
      f.h.playing = not f.h.playing
    of "one":
      f.h.playing = false
      f.h.look()
    of "again": f.h = fresh(f.h.start, f.h.memory)
    of "m0": f.h = fresh(f.h.start, 0)
    of "m1": f.h = fresh(f.h.start, 1)
    of "m10": f.h = fresh(f.h.start, 10)
    else:
      if target.attr("data-i").len == 0: return
      let box = f.root.querySelector(".app-drawing g").getBoundingClientRect()
      f.h = fresh((west + (float(ev.clientX) - box.left) / box.width * (east - west),
                   north - (float(ev.clientY) - box.top) / box.height * (north - south)), f.h.memory)
    f.render()

  for root in document.querySelectorAll(".app[data-app=\"valley\"]"):
    let f = Figure(root: root, h: fresh())
    f.render()
    root.addEventListener("click", proc (ev: Event) = f.press(MouseEvent(ev)))
    # slowly at first, so that a short walk can be watched, and faster the longer it gets
    discard dom.window.setInterval(proc () =
      if f.h.playing:
        for k in 0 .. min(200, f.h.w.calls div 25): f.h.look()
        if f.h.w.why != walking: f.h.playing = false
        f.render(), 160)
