## The figures to press of the post *A sound as a picture*, compiled with `nim js` when the page
## is built. It is nimarray in the browser: every picture and every sound is computed there by
## sound.nim. A sound plays only when its button is pressed.
import std/[dom, strutils]
import nimarray
import audio, panels, picture, tune

proc attr(node: Element; name: string): string =
  ## The attribute `name` of the element or of the nearest one around it that has it.
  var n = node
  while n != nil and n != document.documentElement:
    if n.hasAttribute(name.cstring): return $n.getAttribute(name.cstring)
    n = Element(n.parentNode)
  result = ""

proc follow(root: Element): proc (part: float) =
  ## Moves the line over the picture to the moment that is heard.
  result = proc (part: float) =
    let head = root.querySelector("[data-head]")
    let x = $(plotLeft() + part * (plotRight(false) - plotLeft()))
    head.setAttribute("x1", x.cstring)
    head.setAttribute("x2", x.cstring)

proc mountLens(root: Element) =
  var climbing = false
  var which = 1
  var playing = false
  proc render() = root.innerHTML = lensPanel(soundOf(climbing), climbing, which, playing).cstring
  root.addEventListener("click", proc (ev: Event) =
    let target = Element(ev.target)
    let (s, w) = (target.attr("data-sound"), target.attr("data-window"))
    if s.len > 0:
      silence()
      climbing = s == "1"
    elif w.len > 0: which = parseInt(w)
    elif target.attr("data-play").len > 0:
      if playing: silence(); return
      play(soundOf(climbing), rate, root.follow, proc () =
        playing = false
        render())
      playing = true
    else: return
    render())
  render()

proc mountCut(root: Element) =
  var what = kAll
  var playing = false
  var part = theTune()
  proc render() = root.innerHTML = cutPanel(part, what, playing).cstring
  root.addEventListener("click", proc (ev: Event) =
    let k = Element(ev.target).attr("data-keep")
    if k.len == 0: return
    let again = playing and Kept(parseInt(k)) == what
    silence()
    if again: return
    what = Kept(parseInt(k))
    part = kept(theTune(), what)
    play(part, rate, root.follow, proc () =
      playing = false
      render())
    playing = true
    render())
  render()

proc main() =
  for root in document.querySelectorAll(".app[data-app]"):
    case $root.getAttribute("data-app")
    of "lens": mountLens(root)
    of "cut": mountCut(root)
    else: discard

# the script comes after the figures in the page, so they are there already
main()
