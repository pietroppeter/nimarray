## The figure with the slider of the post *Roots that fly*, compiled with `nim js` when the page is built. Every place of every root is
## computed in the reader's browser by nimarray's `eigvals`. The page calls `firstPanel` too, for what is shown before the script runs.
import std/[strutils, math]
import nimarray
import starts, plane

const
  lowest = -40.0                ## the smallest change on the slider is 2 to the -40
  stops = 65                    ## and it doubles every second stop, up to 2 to the -8
  wilkinson = 34                ## the stop of 2 to the -23, the change Wilkinson made

type Flight* = object
  start: Start
  up: bool                      ## the change is added, not taken away
  stop: int
  flying: bool
  before: seq[float]
  places: seq[seq[float]]       ## at each stop, once it has been asked for

func change(f: Flight; stop: int): float =
  let size = pow(2.0, lowest + float(stop) / 2.0)
  if f.up: size else: -size

proc begin(f: var Flight) {.raises: ArrayError.} =
  f.before = startingRoots(f.start)
  f.places = newSeq[seq[float]](stops)

proc fresh*(): Flight {.raises: ArrayError.} =
  result = Flight(start: oneToTwenty, stop: wilkinson)
  result.begin()

proc look(f: var Flight; stop: int) {.raises: ArrayError.} =
  if f.places[stop].len == 0: f.places[stop] = flown(f.start, f.change(stop))

proc prepare*(f: var Flight; most: int) {.raises: ArrayError.} =
  ## Computes up to `most` stops that are still missing, the ones before the slider first: they are the trail.
  var left = most
  for stop in countdown(f.stop, 0):
    if left == 0: return
    if f.places[stop].len == 0:
      f.look(stop)
      dec left
  for stop in f.stop ..< stops:
    if left == 0: return
    if f.places[stop].len == 0:
      f.look(stop)
      dec left

func view(f: Flight): View =
  case f.start
  of oneToTwenty: wide()
  of evenly: near()
  of centred: middle()
  of circle: unit()

proc picture*(f: var Flight): string {.raises: ArrayError.} =
  let v = f.view
  f.look(f.stop)
  result = ground(v) & marks(v, f.before, "start")
  for stop in 0 ..< f.stop: result.add marks(v, f.places[stop], "trail")
  result.add marks(v, f.places[f.stop], "now")

func distance(x: float): string =
  if x >= 0.01: formatFloat(x, ffDecimal, 2)
  elif x < 1e-12: "nothing to see"
  else: formatFloat(x, ffDecimal, max(2, int(ceil(-log10(x))) + 1))

proc facts*(f: var Flight): string {.raises: ArrayError.} =
  f.look(f.stop)
  let by = f.change(f.stop)
  let digits = int(ceil(-log10(abs(by)))) + 1
  "<span>change <b>" & (if f.up: "+" else: "−") & formatFloat(abs(by), ffDecimal, digits) &
    "</b></span> <span>farthest from any square <b>" & distance(farthest(f.places[f.stop], f.before)) & "</b></span>"

func note*(f: Flight): string =
  case f.start
  of oneToTwenty:
    if f.stop == wilkinson and not f.up: "This is Wilkinson's change: −210 became −210.00000012, and ten of the twenty roots left the line."
    elif f.stop < 14: "Nothing seems to happen yet."
    elif f.stop < 34: "Two neighbours run into each other, and leave the line together, one up and one down."
    elif f.stop == wilkinson: "The same size of change, the other way: ten roots leave the line, and other pairs have met."
    else: "The roots from 1 to 4 have hardly moved. The others are flying."
  of centred: "The same twenty steps, moved so that zero is in their middle. The same changes, and every root stays on the line, close to its place."
  of circle: "Twenty roots evenly on a circle: the polynomial x²⁰ − 1. They do not care."
  of evenly: "No polynomial here: a symmetric table with the eigenvalues 1 to 20, and the change made in one of its places."

func buttons*(f: Flight): string =
  func button(what, label: string; on = false): string =
    "<button type=\"button\" data-do=\"" & what & "\"" & (if on: " class=\"app-on\"" else: "") & ">" & label & "</button>"
  func row(inside: string): string = "<div class=\"app-buttons\">" & inside & "</div>"
  row(button("fly", if f.flying: "◼ stop" else: "▶ fly", f.flying) & button("wilkinson", "Wilkinson's change") &
      button("sign", "the other way", f.up)) &
    row(button("oneToTwenty", "1 to 20", f.start == oneToTwenty) & button("centred", "around zero", f.start == centred) &
        button("circle", "on a circle", f.start == circle) & button("evenly", "in a table", f.start == evenly))

proc panel*(f: var Flight): string {.raises: ArrayError.} =
  "<p class=\"app-facts\">" & f.facts & "</p><div class=\"app-drawing\">" &
    plane("<g data-part=\"picture\">" & f.picture & "</g>", "Twenty roots on the plane of complex numbers, where they started and where they are") &
    "</div><label class=\"app-slide\"><span>smaller</span><input type=\"range\" min=\"0\" max=\"" & $(stops - 1) & "\" value=\"" & $f.stop &
    "\" aria-label=\"Size of the change\"><span>larger</span></label><p class=\"app-note\">" & f.note & "</p><div data-part=\"buttons\">" & f.buttons & "</div>"

proc firstPanel*(): string {.raises: ArrayError.} =
  var f = fresh()
  f.prepare(stops)
  f.panel

when defined(js) and isMainModule:
  import std/dom

  type Figure = ref object
    root: Element
    f: Flight

  proc render(g: Figure) =
    ## The picture and the words. The slider and the buttons are left alone: one written anew under a finger is lost to it.
    g.root.querySelector("[data-part=\"picture\"]").innerHTML = cstring(g.f.picture)
    g.root.querySelector(".app-facts").innerHTML = cstring(g.f.facts)
    g.root.querySelector(".app-note").innerHTML = cstring(g.f.note)

  proc renderButtons(g: Figure) = g.root.querySelector("[data-part=\"buttons\"]").innerHTML = cstring(g.f.buttons)
  proc slider(g: Figure): InputElement = InputElement(g.root.querySelector("input"))

  proc press(g: Figure; what: string) =
    case what
    of "fly":
      g.f.flying = not g.f.flying
      if g.f.flying and g.f.stop == stops - 1: g.f.stop = 0
    of "wilkinson":
      g.f.flying = false
      g.f.stop = wilkinson
      if g.f.start != oneToTwenty or g.f.up:
        g.f.start = oneToTwenty
        g.f.up = false
        g.f.begin()
    of "sign":
      g.f.up = not g.f.up
      g.f.begin()
    of "oneToTwenty", "centred", "circle", "evenly":
      g.f.start = parseEnum[Start](what)
      g.f.begin()
    else: return
    g.slider.value = cstring($g.f.stop)
    g.render()
    g.renderButtons()

  proc start(root: Element) =
    let g = Figure(root: root, f: fresh())
    root.innerHTML = cstring(g.f.panel)
    root.addEventListener("click", proc (ev: Event) =
      let button = Element(ev.target).closest("[data-do]")
      if button != nil: g.press($button.getAttribute("data-do")))
    root.addEventListener("input", proc (ev: Event) =
      g.f.stop = parseInt($g.slider.value)
      if g.f.flying:
        g.f.flying = false
        g.renderButtons()
      g.render())
    discard window.setInterval(proc () =
      var missing = false
      for stop in 0 ..< g.f.stop:
        if g.f.places[stop].len == 0: missing = true
      if missing:                       # the trail fills in as it is computed
        g.f.prepare(6)
        g.render()
      elif g.f.flying:
        inc g.f.stop
        g.slider.value = cstring($g.f.stop)
        if g.f.stop == stops - 1:
          g.f.flying = false
          g.renderButtons()
        g.render()
      else: g.f.prepare(2), 90)

  for root in document.querySelectorAll(".app[data-app=\"roots\"]"): start(root)
