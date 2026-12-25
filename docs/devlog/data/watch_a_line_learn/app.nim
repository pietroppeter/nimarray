## The board to press of the post *Watch a line learn*, compiled with `nim js` when the page is
## built. It is nimarray in the browser: a step is `learn` of learn.nim on real `Array`s. The page
## calls `firstPanel` too, for what is shown before the script runs.
import std/strutils
import nimarray
import learn, points, board

type Learner* = object
  xy, kind: seq[float]        ## the points, as the reader put them
  X, y, w*: Array
  shape*: Shape
  rate*: float
  brush: int                  ## the kind of the next point
  steps*: int
  playing*, rested*: bool
  note: string

const
  restAt = 1e-4               ## steepness: under this the line rests
  most = 20_000               ## steps before it pauses by itself
  rates = [0.1, 1.0, 20.0]
  welcome = "The line starts in a wrong place. Press learn. Then tap the board to add a point, or tap a point to take it away."

proc wrongLine(shape: Shape): Array {.raises: ArrayError.} =
  ## Where learning starts: a line that leans the wrong way.
  result = zeros(if shape == straight: 3 else: 6)
  result[0 .. 2] = asarray(@[0.3, -2.0, 2.0])

proc gather(e: var Learner) {.raises: ArrayError.} =
  ## The arrays, from the points.
  e.y = asarray(e.kind)
  if e.kind.len > 0: e.X = columns(reshape(asarray(e.xy), @[-1, 2]), e.shape)

proc forget*(e: var Learner) {.raises: ArrayError.} =
  e.w = wrongLine(e.shape)
  e.steps = 0
  e.rested = false

proc put*(e: var Learner; p: Points; note: string) {.raises: ArrayError.} =
  e.xy = toFloats(p.xy)
  e.kind = toFloats(p.kind)
  e.gather()
  e.forget()
  e.playing = false
  e.note = note

proc wrong(e: Learner): int {.raises: ArrayError.} =
  if e.kind.len == 0: 0 else: toInt(sum((e.X ∙ e.w > 0) != (e.y > 0)))

proc tap*(e: var Learner; x, y: float) {.raises: ArrayError.} =
  ## Takes away the point under the finger, or puts one there.
  var hit = -1
  var nearest = 0.004
  for i in 0 ..< e.kind.len:
    let (dx, dy) = (e.xy[2 * i] - x, e.xy[2 * i + 1] - y)
    if dx * dx + dy * dy < nearest: (hit, nearest) = (i, dx * dx + dy * dy)
  if hit >= 0:
    e.kind.delete(hit)
    e.xy.delete(2 * hit + 1)
    e.xy.delete(2 * hit)
  else:
    e.xy.add [x, y]
    e.kind.add float(e.brush)
  e.gather()
  if e.rested and e.kind.len > 0:      # it was at rest among the old points
    e.playing = true
    e.rested = false
    e.steps = 0

proc turn*(e: var Learner; count = 1) {.raises: ArrayError.} =
  ## Learns for `count` steps, or until it rests.
  if e.kind.len == 0:
    e.playing = false
    e.note = "There is nothing to learn from. Tap the board to add points."
    return
  for k in 1 .. count:
    inc e.steps
    if learn(e.X, e.y, e.w, e.rate) < restAt:
      e.rested = true
      e.playing = false
      e.note = "At rest: no small move makes the points less surprising. Add a point and it moves again."
      return
  if e.wrong() == 0:
    e.note = "Every point is on its side, and still it learns: the dashed lines close in, because being surer costs nothing."
  elif e.rate > 1.0:
    e.note = "Steps this big jump over the best line, land on the other side, and jump back."
  else: e.note = "Learning: each step moves the line a little towards fewer surprises."
  if e.steps >= most and e.playing:
    e.playing = false
    e.note = "Paused after " & $e.steps & " steps. It has not come to rest."

func pace*(e: Learner): int =
  ## Steps in a frame: one at first, so that each can be seen, then more.
  min(1 + e.steps div 25, 20)

proc choose*(e: var Learner; what: string) {.raises: ArrayError.} =
  ## What a button does.
  case what
  of "learn": e.playing = not e.playing and not e.rested
  of "one":
    e.playing = false
    if not e.rested: e.turn()
  of "forget":
    e.forget()
    e.playing = false
    e.note = welcome
  of "square": e.brush = 0
  of "disc": e.brush = 1
  of "mixed": e.put(mixed(), "Two clouds that overlap. No line gets every point right.")
  of "apart": e.put(apart(), "Two clouds with a street between them. Watch the dashed lines after every point is right.")
  of "ring": e.put(ring(), "Discs inside, squares around. Learn with a straight line first, then let it bend.")
  of "clear": e.put(Points(xy: zeros(@[0, 2]), kind: zeros(0)), "An empty board. Choose a square or a disc and tap.")
  of "bend":
    let moved = e.steps > 0      # it was learning: go on with the other line
    e.shape = if e.shape == straight: curved else: straight
    e.gather()
    e.forget()
    e.playing = moved
    e.note = if e.shape == curved: "Now the line can bend: three more columns, and the same code." else: "A straight line again."
  of "rate0", "rate1", "rate2":
    e.rate = rates[ord(what[4]) - ord('0')]
    if e.rested:
      e.rested = false
      e.note = "Another size of step. Press learn."
  else: discard

# ---- what is on the page

proc facts*(e: Learner): string {.raises: ArrayError.} =
  let surprise = if e.kind.len == 0: 0.0 else: loss(e.X, e.y, e.w)
  "<span>step <b>" & $e.steps & "</b></span> <span>surprise <b>" & formatFloat(surprise, ffDecimal, 3) &
    "</b></span> <span>on the wrong side <b>" & $e.wrong() & "</b> of " & $e.kind.len & "</span>"

proc picture*(e: Learner): string {.raises: ArrayError.} = belief(e.w, e.shape) & dots(e.xy, e.kind)

proc buttons*(e: Learner): string =
  proc button(what, label: string; on = false): string =
    "<button type=\"button\" data-do=\"" & what & "\"" & (if on: " class=\"app-on\"" else: "") & ">" & label & "</button>"
  proc row(inside: string): string = "<div class=\"app-buttons\">" & inside & "</div>"
  row(button("learn", if e.playing: "◼ stop" else: "▶ learn", e.playing) & button("one", "one step") & button("forget", "forget")) &
    row(button("square", "■ add squares", e.brush == 0) & button("disc", "● add discs", e.brush == 1)) &
    row(button("mixed", "overlapping") & button("apart", "a street") & button("ring", "a ring") & button("clear", "clear")) &
    row(button("bend", if e.shape == curved: "it can bend" else: "let it bend", e.shape == curved) &
        button("rate0", "small steps", e.rate == rates[0]) & button("rate1", "good steps", e.rate == rates[1]) &
        button("rate2", "too big", e.rate == rates[2]))

func note*(e: Learner): string = e.note

proc panel*(e: Learner): string {.raises: ArrayError.} =
  "<p class=\"app-facts\">" & e.facts & "</p><div class=\"app-drawing\">" &
    board("<g data-part=\"picture\">" & e.picture & "</g><rect data-i=\"board\" width=\"340\" height=\"340\" fill=\"transparent\"/>",
      "A board with purple squares and blue discs, and the line that parts them") &
    "</div><p class=\"app-note\">" & e.note & "</p><div data-part=\"buttons\">" & e.buttons & "</div>"

proc fresh*(): Learner {.raises: ArrayError.} =
  result = Learner(shape: straight, rate: 1.0, brush: 1)
  result.put(mixed(), welcome)

proc firstPanel*(): string {.raises: ArrayError.} = panel(fresh())

when defined(js) and isMainModule:
  import std/dom except board

  proc attr(node: Element; name: cstring): string =
    ## The attribute `name` of the element or of the nearest one around it that has it.
    var n = node
    while n != nil and n != document.documentElement:
      if n.hasAttribute(name): return $n.getAttribute(name)
      n = Element(n.parentNode)
    ""

  type Figure = ref object
    root: Element
    e: Learner

  proc render(f: Figure) =
    ## Only what changes is written again: a button that was replaced between the finger's down and
    ## up would never be pressed.
    f.root.querySelector(".app-facts").innerHTML = cstring(f.e.facts)
    f.root.querySelector("[data-part=\"picture\"]").innerHTML = cstring(f.e.picture)
    f.root.querySelector(".app-note").innerHTML = cstring(f.e.note)

  proc renderButtons(f: Figure) = f.root.querySelector("[data-part=\"buttons\"]").innerHTML = cstring(f.e.buttons)

  proc press(f: Figure; ev: MouseEvent) =
    let target = Element(ev.target)
    let what = target.attr("data-do")
    if what.len > 0: f.e.choose(what)
    elif target.attr("data-i").len > 0:
      let box = f.root.querySelector("[data-i]").getBoundingClientRect()
      f.e.tap((float(ev.clientX) - box.left) / box.width * 2.0 - 1.0, 1.0 - (float(ev.clientY) - box.top) / box.height * 2.0)
    else: return
    f.render()
    f.renderButtons()

  for root in document.querySelectorAll(".app[data-app=\"learn\"]"):
    let f = Figure(root: root, e: fresh())
    root.innerHTML = cstring(f.e.panel)
    root.addEventListener("click", proc (ev: Event) = f.press(MouseEvent(ev)))
    discard dom.window.setInterval(proc () =
      if f.e.playing:
        f.e.turn(f.e.pace)
        f.render()
        if not f.e.playing: f.renderButtons(), 60)
