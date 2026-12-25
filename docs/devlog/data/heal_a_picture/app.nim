## The picture to press of the post *Heal a picture*, compiled with `nim js` when the page is
## built. It is nimarray in the browser: every frame is `close` or a few `settle` of heal.nim
## on real `Array`s. The page calls `firstPanel` too, for what is shown before the script runs.
import std/strutils
import nimarray
import heal, scene, picture

type Patient* = object
  p*, hole*: Array             ## the picture now, and the pixels lost since it was whole
  at: Places
  ready, playing*, rested*: bool
  turns*: int
  note*: string

const
  whole = "The whole picture. Tap it to make a hole, or press one of the buttons."
  smooth = "Now heal it."
  greyStep = 1e-4

proc fresh*(): Patient {.raises: ArrayError.} =
  Patient(p: scene(), hole: zeros(@[rows, columns], dtBool), rested: true, note: whole)

proc damage*(e: var Patient; mask: Array) {.raises: ArrayError.} =
  ## Loses the pixels of the mask, with those that were lost before.
  e.p = lose(e.p, mask)
  e.hole = e.hole or mask
  e.ready = false
  e.rested = false
  e.playing = false
  e.turns = 0
  e.note = smooth

proc turn*(e: var Patient; most = 1) {.raises: ArrayError.} =
  ## One turn while there are holes; then up to `most` turns of settling.
  if e.rested: return
  if toBool(any(isnan(e.p))):
    if toBool(all(isnan(e.p))):
      e.note = "No pixel is left to start from. Press whole again."
      e.rested = true
      e.playing = false
      return
    e.p = close(e.p)
    inc e.turns
    e.note = "Closing: the hole fills from its edge inwards."
    return
  if not e.ready:
    e.at = places(e.hole)
    e.ready = true
  e.note = "Settling: the filled pixels find the mean of their neighbours, and creases fade."
  for k in 1 .. most:
    inc e.turns
    if settle(e.p, e.at) <= greyStep:
      e.rested = true
      e.playing = false
      e.note = "At rest: another turn would change nothing you can see."
      return

proc panel*(e: Patient): string {.raises: ArrayError.} =
  proc button(what, label: string; on = false): string =
    "<button type=\"button\" data-do=\"" & what & "\"" & (if on: " class=\"app-on\"" else: "") & ">" & label & "</button>"
  let missing = toInt(sum(isnan(e.p)))
  let lost = toInt(sum(e.hole))
  result = "<p class=\"app-facts\"><span>missing <b>" & $missing & "</b> of " & $(rows * columns) & "</span> <span>turn <b>" &
    $e.turns & "</b></span>"
  if lost > 0 and missing == 0:
    result.add " <span>off by <b>" & formatFloat(offBy(e.p, scene(), e.hole), ffDecimal, 1) & "</b> greys of 256</span>"
  result.add "</p><div class=\"app-drawing\">" & picture(e.p, "A bay with a lighthouse; " & $missing & " pixels are missing") & "</div>" &
    "<p class=\"app-note\">" & e.note & "</p><div class=\"app-buttons\">" &
    button("heal", if e.playing: "■ stop" else: "▶ heal", e.playing) & button("one", "one turn") & button("whole", "whole again") &
    "</div><div class=\"app-buttons\">" & button("scratch", "two scratches") & button("half", "lose half") &
    button("nine", "lose 9 in 10") & "</div>"

proc firstPanel*(): string {.raises: ArrayError.} =
  ## What the page shows first: two holes, one easy and one hard.
  var e = fresh()
  e.damage(disc(12.0, 50.0, 7.0) or disc(30.0, 72.0, 7.0))
  panel(e)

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
    e: Patient
    seed: int

  proc render(f: Figure) = f.root.innerHTML = panel(f.e).cstring

  proc press(f: Figure; ev: MouseEvent) =
    let target = Element(ev.target)
    case target.attr("data-do")
    of "heal": f.e.playing = not f.e.playing and not f.e.rested
    of "one":
      f.e.playing = false
      f.e.turn()
    of "whole": f.e = fresh()
    of "scratch": f.e.damage(scratch())
    of "half", "nine":
      inc f.seed
      f.e = fresh()
      f.e.damage(grains(if target.attr("data-do") == "half": 0.5 else: 0.9, f.seed))
    else:
      if target.attr("data-i").len == 0: return
      let box = f.root.querySelector(".app-drawing g").getBoundingClientRect()
      f.e.damage(disc((float(ev.clientY) - box.top) / box.height * float(rows) - 0.5,
                      (float(ev.clientX) - box.left) / box.width * float(columns) - 0.5, 6.0))
    f.render()

  for root in document.querySelectorAll(".app[data-app=\"heal\"]"):
    let f = Figure(root: root, e: fresh())
    f.e.damage(disc(12.0, 50.0, 7.0) or disc(30.0, 72.0, 7.0))
    f.render()
    root.addEventListener("click", proc (ev: Event) = f.press(MouseEvent(ev)))
    # a few turns a second while it plays, so that the closing can be watched
    discard dom.window.setInterval(proc () =
      if f.e.playing:
        f.e.turn(6)
        f.render(), 120)
