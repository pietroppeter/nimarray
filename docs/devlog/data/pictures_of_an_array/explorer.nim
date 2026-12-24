## The interactive drawings of the post *Pictures of an array*, compiled with `nim js` when
## the page is built. Each `<div class="app" data-app="...">` of the page becomes an explorer:
## an array, the buttons that change it, and its drawing, redrawn by the same toy.nim and
## draw.nim that drew the figures of the page.
import std/[dom, strutils]
import toy, ops, draw, mosaic, dog, cut

type
  Explorer = ref object
    root: Element
    mosaic: bool           ## draws a picture of tiles instead of numbered ones
    start: Toy             ## what "start over" goes back to
    startText: string      ## how the start is written in Python
    history: seq[Toy]      ## every array so far: the last one is shown
    texts: seq[string]     ## the operation that made each
    notes: seq[string]     ## what each operation did to the memory
    sel: int               ## the cell that was tapped, or -1

proc esc(s: string): string = s.multiReplace(("&", "&amp;"), ("<", "&lt;"), (">", "&gt;"))

proc tupleText(s: seq[int]; times = 1): string =
  var scaled: seq[int]
  for n in s: scaled.add n * times
  shapeText(scaled)

proc offered(e: Explorer; a: Toy): seq[Op] =
  ## The buttons: for the picture, a reshape only changes how many tiles a row has.
  if not e.mosaic: return available(a)
  for cols in [4, 6, 8, 12, 16, 24, 32, 48]:
    if a.size mod cols == 0 and a.shape != @[a.size div cols, cols]:
      result.add Op(kind: opReshape, shape: @[a.size div cols, cols])
  result.add Op(kind: opTranspose)
  for axis in 0 .. 1:
    if a.shape[axis] > 1:
      result.add Op(kind: opStep, axis: axis)
      result.add Op(kind: opReverse, axis: axis)
  result.add Op(kind: opCopy)

proc note(before, after: Toy; op: Op): string =
  ## What the operation did, in a sentence.
  let moved = not after.sharesMemory(before)
  case op.kind
  of opReshape:
    if moved: "This one had to copy. No strides can read that memory in this shape, so the items were written again, in reading order, into new memory."
    else: "Nothing moved. New strides read the same memory in the new shape."
  of opTranspose: "Nothing moved. The shape and the strides were reversed."
  of opStep: "Nothing moved. The stride of that axis doubled, so every other item is skipped."
  of opReverse: "Nothing moved. The stride changed its sign, and the start went to the last item."
  of opTail: "Nothing moved. The start went one step forward."
  of opCopy: "A copy: new memory, the items in reading order, and the plain strides again."

proc where(a: Toy; sel: int): string =
  ## The sum that finds the tapped cell in memory.
  var index = newSeq[int](a.shape.len)
  var rest = sel
  for k in countdown(a.shape.len - 1, 0):
    index[k] = rest mod a.shape[k]
    rest = rest div a.shape[k]
  var name = "b["
  var sum = $a.offset
  for k in 0 ..< index.len:
    if k > 0: name.add ", "
    name.add $index[k]
    sum.add " + " & $index[k] & "·" & (if a.strides[k] < 0: "(" & $a.strides[k] & ")" else: $a.strides[k])
  let p = a.position(index)
  "<code>" & name & "]</code> is at <code>" & sum & " = " & $p & "</code> in memory, and holds " & $a.buffer.items[p] & "."

proc render(e: Explorer) =
  let a = e.history[^1]
  let first = e.history[0]
  var html = "<pre class=\"app-code\"><code>a = " & esc(e.startText) & "\nb = a"
  for t in e.texts: html.add esc(t)
  html.add "</code></pre>"
  html.add "<p class=\"app-facts\"><span>shape <b>" & shapeText(a.shape) & "</b></span> <span>strides <b>" &
    tupleText(a.strides) & "</b> items, " & tupleText(a.strides, 8) & " bytes</span> <span>starts at <b>" & $a.offset & "</b></span> "
  if a.sharesMemory(first): html.add "<span class=\"app-view\">a view of a's memory</span>"
  else: html.add "<span class=\"app-copy\">a copy: memory of its own</span>"
  html.add " <span>" & (if a.isContiguous: "contiguous" else: "not contiguous") & "</span></p>"
  html.add "<div class=\"app-drawing\">" & (if e.mosaic: drawMosaic(a) else: drawArray(a, e.sel)) & "</div>"
  if e.notes.len > 0: html.add "<p class=\"app-note\">" & e.notes[^1] & "</p>"
  elif e.mosaic: html.add "<p class=\"app-note\">The picture is 192 items in memory, read as 12 rows of 16. Press a button: only the reading changes.</p>"
  else: html.add "<p class=\"app-note\">Twelve items in memory, read as one row. Press a button to change how they are read.</p>"
  if not e.mosaic:
    if e.sel >= 0: html.add "<p class=\"app-where\">" & where(a, e.sel) & "</p>"
    else: html.add "<p class=\"app-where\">Tap a cell of the array to find it in memory.</p>"
  html.add "<div class=\"app-buttons\">"
  for i, op in e.offered(a):
    html.add "<button type=\"button\" data-op=\"" & $i & "\">" & esc(op.label) & "</button>"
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
    e.texts.setLen 0
    e.notes.setLen 0
    e.sel = -1
  elif what == "undo" and e.history.len > 1:
    e.history.setLen e.history.len - 1
    e.texts.setLen e.texts.len - 1
    e.notes.setLen e.notes.len - 1
    e.sel = -1
  elif op.len > 0:
    let a = e.history[^1]
    let chosen = e.offered(a)[parseInt(op)]
    let b = a.apply(chosen)
    e.history.add b
    e.texts.add chosen.label
    e.notes.add note(a, b, chosen)
    e.sel = -1
  elif cell.len > 0 and not e.mosaic:
    let i = parseInt(cell)
    e.sel = if e.sel == i: -1 else: i
  else: return
  e.render()

proc mount(root: Element) =
  let e = Explorer(root: root, sel: -1, mosaic: $root.getAttribute("data-app") == "mosaic")
  if e.mosaic:
    e.start = fish()
    e.startText = "fish  # 192 items, shape (12, 16)"
  else:
    e.start = arange(12)
    e.startText = "np.arange(12)"
  e.history = @[e.start]
  root.addEventListener("click", proc (ev: Event) = e.press(Element(ev.target)))
  e.render()

# ------------------------------------------------------------------------------- the cutter
type
  Cutter = ref object
    root: Element
    picture: Toy
    times: int     ## passes through the cutter so far: 0, 1 or 2
    chosen: int    ## the pile that was tapped, or -1

proc render(c: Cutter) =
  let pieces = cut(c.picture, c.times)
  var views: seq[Toy] = @[]
  for p in pieces: views.add p.view
  var html = "<pre class=\"app-code\"><code>dog  # 1024 items, shape (32, 32)"
  if c.times > 0:
    for i, p in pieces: html.add "\n" & "abcd"[i] & " = " & esc(p.text)
  html.add "</code></pre>"
  if c.chosen >= 0:
    let v = views[c.chosen]
    html.add "<p class=\"app-facts\"><span><b>" & "abcd"[c.chosen] & "</b></span> <span>shape <b>" & shapeText(v.shape) &
      "</b></span> <span>strides <b>" & shapeText(v.strides) & "</b> items</span> <span>starts at <b>" & $v.offset &
      "</b></span> <span class=\"app-view\">a view of dog's memory</span></p>"
  html.add "<div class=\"app-drawing\">" & drawCut(c.picture, views, c.chosen) & "</div>"
  if c.times == 0:
    html.add "<p class=\"app-note\">A dog of 1024 tiles. Press the button: the strips are one tile wide.</p>"
  elif c.chosen < 0:
    html.add "<p class=\"app-note\">Nothing moved in memory: each pile reads every other tile of the dog above. Tap a pile to see which.</p>"
  else:
    html.add "<p class=\"app-note\">The tiles this pile reads are the ones still lit in the dog above. " &
      (if c.times == 1: "It skips every other column." else: "It skips every other column and every other row.") & "</p>"
  html.add "<div class=\"app-buttons\">"
  if c.times == 0: html.add "<button type=\"button\" data-do=\"cut\">cut into strips, deal them into two piles</button>"
  elif c.times == 1: html.add "<button type=\"button\" data-do=\"cut\">turn the piles, cut again</button>"
  if c.times > 0:
    html.add "<button type=\"button\" class=\"app-back\" data-do=\"undo\">undo</button>"
  html.add "</div>"
  c.root.innerHTML = html.cstring

proc press(c: Cutter; target: Element) =
  let what = target.attr("data-do")
  let pile = target.attr("data-i")
  if what == "cut" and c.times < 2:
    inc c.times
    c.chosen = -1
  elif what == "undo" and c.times > 0:
    dec c.times
    c.chosen = -1
  elif pile.len > 0:
    let i = parseInt(pile)
    c.chosen = if c.chosen == i: -1 else: i
  else: return
  c.render()

proc mountCutter(root: Element) =
  let c = Cutter(root: root, picture: dog(), times: 0, chosen: -1)
  root.addEventListener("click", proc (ev: Event) = c.press(Element(ev.target)))
  c.render()

proc main() =
  for root in document.querySelectorAll(".app[data-app]"):
    if $root.getAttribute("data-app") == "cutter": mountCutter(root)
    else: mount(root)

# the script comes after the figures in the page, so they are there already
main()
