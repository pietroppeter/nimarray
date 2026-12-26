## The figures to press of the post *What is the sound of snow?*, compiled with `nim js` when the page is built. It is narry in the browser:
## the pictures, the clicks, the bubbles and the snow over a sound are computed there. A sound plays only when its button is pressed.
import std/[dom, strutils]
import narry
import ../a_sound_as_a_picture/audio
import snow, panels

proc now(): int {.importjs: "(Date.now() % 1000000007)".}
proc value(node: Element): cstring {.importjs: "#.value".}

proc attr(node: Element; name: string): string =
  ## The attribute `name` of the element or of the nearest one around it that has it.
  var n = node
  while n != nil and n != document.documentElement:
    if n.hasAttribute(name.cstring): return $n.getAttribute(name.cstring)
    n = Element(n.parentNode)
  result = ""

proc part(root: Element; name: string): Element = root.querySelector(cstring("[data-part=\"" & name & "\"]"))

proc clipsHere(): Clips =
  let node = document.querySelector("[data-cold]")
  clipsOf(unpacked($node.getAttribute("data-cold")), unpacked($node.getAttribute("data-warm")))

let clips = clipsHere()
let rng = randomState(now())

proc hear(root: Element; sound: Array; first, last: float; ended: proc ()) =
  ## Plays it while a line runs over the picture, from `first` to `last`.
  proc head(x: float) =
    let line = root.querySelector("[data-head]")
    if line == nil: return
    line.setAttribute("x1", cstring($x))
    line.setAttribute("x2", cstring($x))
  play(sound, rate, proc (part: float) = head(first + part * (last - first)), proc () =
    head(-9.0)
    ended())

proc press(root: Element; name: string; chosen: int) =
  ## Marks the chosen button of a row. The buttons stay where they are.
  for i, b in root.querySelectorAll(cstring("[data-" & name & "]")):
    b.setAttribute("aria-pressed", if i == chosen: cstring"true" else: cstring"false")
    b.setAttribute("class", if i == chosen: cstring"app-on" else: cstring"")

proc mountSteps(root: Element) =
  var b = Board()
  var playing = -1
  proc names() =
    for i, node in root.querySelectorAll("[data-clip]"):
      node.textContent = cstring((if i == playing: "■ " else: "▶ ") & clipNames[i])
  root.addEventListener("click", proc (ev: Event) =
    let clip = Element(ev.target).attr("data-clip")
    if clip.len == 0: return
    let (which, was) = (parseInt(clip), playing)
    silence()
    if was == which: return
    b.clip = which
    playing = which
    root.press("clip", which)
    root.part("view").innerHTML = stepsView(b, clips).cstring
    names()
    root.hear(clips.sound[which], headFrom, headTo, proc () =
      playing = -1
      names()))

proc mountMade(root: Element) =
  var b = Board(cold: 20, crowd: 2)
  var sound = made(b, clips, rng)
  proc again() =
    silence()
    sound = made(b, clips, rng)
    root.part("view").innerHTML = madeView(b, clips, sound).cstring
  root.addEventListener("input", proc (ev: Event) =
    silence()
    b.cold = parseInt($Element(ev.target).value)
    root.part("view").innerHTML = madeView(b, clips, sound).cstring)
  root.addEventListener("click", proc (ev: Event) =
    let target = Element(ev.target)
    let crowd = target.attr("data-crowd")
    if crowd.len > 0:
      b.crowd = parseInt(crowd)
      root.press("crowd", b.crowd)
    elif target.attr("data-walk").len == 0: return
    again()
    root.hear(sound, headFrom, headTo, proc () = discard))

proc mountWater(root: Element) =
  var b = Board(slower: 1)
  root.addEventListener("click", proc (ev: Event) =
    let target = Element(ev.target)
    let (many, slower) = (target.attr("data-flakes"), target.attr("data-slower"))
    if many.len > 0: b.many = many == "1"
    elif slower.len > 0:
      b.slower = parseInt(slower)
      root.press("slower", b.slower)
    else: return
    silence()
    let sound = onWater(b, rng)
    root.part("view").innerHTML = waterView(b, sound).cstring
    root.hear(sound, headFrom, headTo, proc () = discard))

proc mountDeep(root: Element) =
  var b = Board(deep: 20)
  root.addEventListener("input", proc (ev: Event) =
    silence()
    b.deep = parseInt($Element(ev.target).value)
    root.part("view").innerHTML = deepView(b, clips).cstring)
  root.addEventListener("click", proc (ev: Event) =
    if Element(ev.target).attr("data-deep").len == 0: return
    silence()
    root.hear(buried(clips.sound[0], float(b.deep)), headFrom, headTo, proc () = discard))

# the script comes after the figures in the page, so they are there already
for root in document.querySelectorAll(".app[data-app]"):
  case $root.getAttribute("data-app")
  of "steps": mountSteps(root)
  of "made": mountMade(root)
  of "water": mountWater(root)
  of "deep": mountDeep(root)
  else: discard
