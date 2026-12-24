## The interactive figure of the post *A standard way to draw an array*, compiled with
## `nim js` when the page is built. It is nimarray itself in the browser: a real `Array` on
## the CPU backend, the library's own functions on the buttons, and the library's `draw` for
## the picture. Nothing here knows how an array is drawn.
import std/[dom, strutils]
import nimarray
import nimarray/draw

type
  Choice = object
    label: string        ## the call, as it is written in Nim
    note: string         ## what it does, in a sentence
    kind: int
    shape: seq[int]
  Explorer = ref object
    root: Element
    history: seq[Array]  ## every array so far: the last one is shown
    calls: seq[string]
    notes: seq[string]
    sel: int             ## the tile that was tapped, or -1

proc esc(s: string): string = s.multiReplace(("&", "&amp;"), ("<", "&lt;"), (">", "&gt;"))

proc seqText(s: seq[int]): string =
  result = "@["
  for k, n in s:
    if k > 0: result.add ", "
    result.add $n
  result.add "]"

proc tupleText(s: seq[int]): string =
  result = shapeText(s)
  if s.len == 1: result = "(" & $s[0] & ",)"

proc offered(a: Array): seq[Choice] =
  ## The buttons: what can be asked of this array.
  let s = shape(a)
  let n = s.len
  if size(a) == 12:
    for target in [@[12], @[2, 6], @[3, 4], @[4, 3], @[2, 2, 3]]:
      if target != s:
        result.add Choice(label: "reshape(b, " & seqText(target) & ")", kind: 0, shape: target,
          note: "The same twelve numbers, read in another shape.")
  if n == 2:
    result.add Choice(label: "matrixTranspose(b)", kind: 1, note: "Rows become columns: the two strides swap places.")
  if n >= 1 and s[n - 1] > 1:
    result.add Choice(label: "slice(b, " & $(n - 1) & ", step = 2)", kind: 2,
      note: "Every other step of the last axis: its stride doubles, and the items between are stepped over.")
  if n >= 1 and s[0] > 1:
    result.add Choice(label: "flip(b, 0)", kind: 3,
      note: "Axis 0 read backwards: its stride changes sign, and the start moves to the last step.")
  if n == 1 and s[0] <= 6:
    result.add Choice(label: "broadcastTo(b, " & seqText(@[3, s[0]]) & ")", kind: 4, shape: @[3, s[0]],
      note: "Three rows from one: a new axis with a stride of 0. The rows in dashes are not in memory.")
  result.add Choice(label: "copy(b)", kind: 5, note: "New memory, the items written in reading order, and plain strides again.")

proc apply(a: Array; c: Choice): Array =
  case c.kind
  of 0: reshape(a, c.shape)
  of 1: matrixTranspose(a)
  of 2: slice(a, shape(a).len - 1, step = 2)
  of 3: flip(a, 0)
  of 4: broadcastTo(a, c.shape)
  else: copy(a)

proc render(e: Explorer) =
  let a = e.history[^1]
  var html = "<pre class=\"app-code\"><code>let a = asarray(@[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11])\nvar b = a"
  for call in e.calls: html.add "\nb = " & esc(call)
  html.add "\necho draw(b)</code></pre>"
  html.add "<p class=\"app-facts\"><span>shape <b>" & tupleText(shape(a)) & "</b></span> <span>strides <b>" &
    tupleText(strides(a)) & "</b></span> <span>starts at <b>" & $offset(a) & "</b></span> "
  if sharesMemory(a, e.history[0]): html.add "<span class=\"app-view\">a view of a's memory</span>"
  else: html.add "<span class=\"app-copy\">a copy: memory of its own</span>"
  html.add "</p>"
  var o = drawOptions(memory = true, notes = true, style = false, sel = e.sel, tap = true)
  html.add "<div class=\"app-drawing\">" & draw(a, o) & "</div>"
  if e.notes.len > 0:
    var note = e.notes[^1]
    if e.history.len > 1 and not sharesMemory(a, e.history[^2]) and not note.startsWith("New memory"):
      note.add " This one had to copy: no strides can read the old memory in this shape."
    html.add "<p class=\"app-note\">" & note & "</p>"
  else: html.add "<p class=\"app-note\">Twelve numbers in memory, read as one row. Press a button: each is a function of nimarray, run here, and the drawing is redrawn by the library.</p>"
  html.add "<p class=\"app-where\">" & (if e.sel >= 0: "The marked tile of the array is the marked tile of memory." else:
    "Tap a tile of the array to find it in memory.") & "</p>"
  html.add "<div class=\"app-buttons\">"
  for i, c in offered(a):
    html.add "<button type=\"button\" data-op=\"" & $i & "\">" & esc(c.label) & "</button>"
  html.add "</div><div class=\"app-buttons\">"
  if e.history.len > 1:
    html.add "<button type=\"button\" class=\"app-back\" data-do=\"undo\">undo</button>" &
      "<button type=\"button\" class=\"app-back\" data-do=\"reset\">start over</button>"
  html.add "</div>"
  e.root.innerHTML = html.cstring

proc attr(node: Element; name: string): string =
  ## The attribute `name` of the element or of the nearest one around it that has it.
  var n = node
  while n != nil and n != document.documentElement:
    if n.hasAttribute(name.cstring): return $n.getAttribute(name.cstring)
    n = Element(n.parentNode)
  result = ""

proc press(e: Explorer; target: Element) =
  let what = target.attr("data-do")
  let op = target.attr("data-op")
  let cell = target.attr("data-i")
  if what == "reset":
    e.history.setLen 1
    e.calls.setLen 0
    e.notes.setLen 0
    e.sel = -1
  elif what == "undo" and e.history.len > 1:
    e.history.setLen e.history.len - 1
    e.calls.setLen e.calls.len - 1
    e.notes.setLen e.notes.len - 1
    e.sel = -1
  elif op.len > 0:
    let a = e.history[^1]
    let chosen = offered(a)[parseInt(op)]
    try:
      e.history.add apply(a, chosen)
      e.calls.add chosen.label
      e.notes.add chosen.note
    except ArrayError as err:
      e.notes[^1] = "nimarray refused: " & err.msg
    e.sel = -1
  elif cell.len > 0:
    let i = parseInt(cell)
    e.sel = if e.sel == i: -1 else: i
  else: return
  e.render()

proc main() =
  for root in document.querySelectorAll(".app[data-app=\"library\"]"):
    let e = Explorer(root: root, history: @[asarray(@[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11])], sel: -1)
    root.addEventListener("click", proc (ev: Event) = e.press(Element(ev.target)))
    e.render()

# the script comes after the figure in the page, so it is there already
main()
