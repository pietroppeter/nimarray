## The explorer of the post *A Mandelbrot set, broadcast*, compiled with `nim js` when the
## page is built. It is nimarray in the browser: each frame is one call of `turn` of
## mandelbrot.nim on real `Array`s, and the picture is drawn from the array of counts.
import std/strutils
import std/dom except Window   # the window here is a piece of the plane
import nimarray
import mandelbrot, picture

const
  rows = 105
  columns = 140
  more = 60           ## turns added by a press

type Explorer = ref object
  root: Element
  view: Window
  cr, ci, zr, zi, stayed: Array
  done, limit: int
  note: string

proc look(e: Explorer; x, y, width: float; limit: int; note: string) =
  e.view = window(rows, columns, x, y, width)
  (e.cr, e.ci) = (across(e.view), down(e.view))
  e.zr = asarray(0.0)
  e.zi = e.zr
  e.stayed = asarray(0)
  e.done = 0
  e.limit = limit
  e.note = note

proc button(what, label: string): string =
  "<button type=\"button\" data-do=\"" & what & "\">" & label & "</button>"

proc short(x: float): string =
  result = formatFloat(x, ffDecimal, 9)
  while result.endsWith("0") and not result.endsWith(".0"): result.setLen(result.len - 1)

proc render(e: Explorer) =
  let here = toInt(sum(e.stayed == e.done))
  var html = "<p class=\"app-facts\"><span>turn <b>" & $e.done & "</b> of " & $e.limit & "</span> <span>still here <b>" &
    $here & "</b> of " & $(rows * columns) & " points</span></p>"
  html.add "<div class=\"app-drawing\">" & picture(e.stayed, e.done, "The Mandelbrot set after " & $e.done & " turns") & "</div>"
  html.add "<p class=\"app-note\">" & e.note & "</p>"
  html.add "<p class=\"app-where\">Centre " & short(e.view.x) & " across, " & short(e.view.y) & " up; " &
    short(e.view.width) & " wide.</p>"
  html.add "<div class=\"app-buttons\">" & button("out", "zoom out") & button("more", $more & " more turns") &
    button("again", "again") & "</div>"
  html.add "<div class=\"app-buttons\">" & button("whole", "whole set") & button("seahorses", "seahorse valley") &
    button("small", "a small copy") & "</div>"
  e.root.innerHTML = html.cstring

proc attr(node: Element; name: string): string =
  ## The attribute `name` of the element or of the nearest one around it that has it.
  var n = node
  while n != nil and n != document.documentElement:
    if n.hasAttribute(name.cstring): return $n.getAttribute(name.cstring)
    n = Element(n.parentNode)
  result = ""

const zoomed = "Tap again to go closer. Purple points have not left yet: when the edge looks swollen, ask for more turns."

proc press(e: Explorer; ev: MouseEvent) =
  let target = Element(ev.target)
  case target.attr("data-do")
  of "out": e.look(e.view.x, e.view.y, min(e.view.width * 3.0, 8.0), e.limit, zoomed)
  of "more": e.limit += more; return
  of "again": e.look(e.view.x, e.view.y, e.view.width, e.limit, e.note)
  of "whole": e.look(-0.6, 0.0, 3.2, more, "The whole set. Tap the picture to look closer at a place.")
  of "seahorses": e.look(-0.7463, 0.1102, 0.009, 5 * more, "Seahorse valley, between the heart and the disc on its left.")
  of "small": e.look(-1.7575, 0.0, 0.08, 2 * more, "On the thin line to the left of the set there are small copies of it. This is the largest of them.")
  else:
    if target.attr("data-i").len == 0: return
    let box = e.root.querySelector(".app-drawing g").getBoundingClientRect()
    let right = (float(ev.clientX) - box.left) / box.width - 0.5
    let up = 0.5 - (float(ev.clientY) - box.top) / box.height
    let tall = e.view.width * float(rows) / float(columns)
    e.look(e.view.x + right * e.view.width, e.view.y + up * tall, e.view.width / 3.0, e.limit, zoomed)

proc main() =
  for root in document.querySelectorAll(".app[data-app=\"mandelbrot\"]"):
    let e = Explorer(root: root)
    e.look(-0.6, 0.0, 3.2, more, "The whole set. Tap the picture to look closer at a place.")
    root.addEventListener("click", proc (ev: Event) = e.press(MouseEvent(ev)))
    # a frame a turn while there are turns to do; nothing is computed when there are none
    discard dom.window.setInterval(proc () =
      if e.done < e.limit:
        turn(e.zr, e.zi, e.stayed, e.cr, e.ci)
        inc e.done
        e.render(), 40)

# the script comes after the figure in the page, so it is there already
main()
