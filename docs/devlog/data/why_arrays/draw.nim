## Draws the memory of memory.nim as SVG text: one long street of cells, twelve to a line,
## every block where it sits. The cells a question read are framed, and each pointer it
## followed is an arc to the block it led to. The same code draws the figure when the page is
## built and redraws it in the browser (app.nim). It names no colour: its classes are styled
## in docs/theme.nim (`.arr`), from the tokens of the look.
import memory

const
  pitch = 27        ## from one cell to the next
  side = 25         ## a cell
  perRow = 12       ## cells in a line
  margin = 4
  linePitch = 46    ## from one line of memory to the next: room for the arcs
  top = 20
  width* = perRow * pitch + 2 * margin
  levels = 12       ## shades a number can take (`t0` .. `t11` in theme.nim)

type Place = object
  x, y: int

proc places(h: Heap): seq[seq[Place]] =
  ## Where every cell of every block is drawn: blocks in memory order, a gap of one cell
  ## between two blocks, and no block cut in two by the end of a line.
  result = @[]
  for b in h.blocks:
    var row: seq[Place] = @[]
    for c in b.cells: row.add Place(x: 0, y: 0)
    result.add row
  var at = 0
  for b in h.order:
    let n = h.blocks[b].cells.len
    if at mod perRow != 0 and at mod perRow + n > perRow: at = (at div perRow + 1) * perRow
    for c in 0 ..< n:
      result[b][c] = Place(x: margin + ((at + c) mod perRow) * pitch, y: top + ((at + c) div perRow) * linePitch)
    at += n + 1

proc shade(n: int): int =
  result = n * (levels - 1) div 9
  if result > levels - 1: result = levels - 1

proc drawHeap*(h: Heap; t: Trace; asked = true): string =
  ## The memory of `h`. With `asked`, the cells of the trace `t` are framed and the others fade.
  let at = places(h)
  var hit: seq[seq[bool]] = @[]
  for b in h.blocks: hit.add newSeq[bool](b.cells.len)
  if asked:
    for s in t.steps: hit[s.blk][s.cell] = true
  var parts = ""
  var bottom = 0
  for b in 0 ..< h.blocks.len:
    for c in 0 ..< h.blocks[b].cells.len:
      let cell = h.blocks[b].cells[c]
      let p = at[b][c]
      if p.y + side > bottom: bottom = p.y + side
      var class = "tile"
      var label = ""
      case cell.kind
      of ckHeader: class.add " hdr"
      of ckPointer:
        class.add " ptr"
        label = "→"
      of ckNumber:
        class.add " t" & $shade(cell.value)
        label = $cell.value
      if asked: class.add (if hit[b][c]: " hit" else: " dim")
      parts.add "<g class=\"" & class & "\"><rect x=\"" & $p.x & "\" y=\"" & $p.y & "\" width=\"" & $side &
        "\" height=\"" & $side & "\"/>"
      if label.len > 0:
        parts.add "<text x=\"" & $(p.x + side div 2) & "\" y=\"" & $(p.y + 17) & "\" text-anchor=\"middle\">" & label & "</text>"
      parts.add "</g>"
  if asked:
    # an arc for every pointer followed: from the pointer to the first cell of its block
    for s in t.steps:
      let cell = h.blocks[s.blk].cells[s.cell]
      if cell.kind != ckPointer: continue
      let a = at[s.blk][s.cell]
      let b = at[cell.value][0]
      let x1 = a.x + side div 2
      let x2 = b.x + side div 2
      let lift = if a.y == b.y: 16 else: 12
      parts.add "<path class=\"jump ax0\" d=\"M" & $x1 & " " & $a.y & " C" & $x1 & " " & $(a.y - lift) & " " &
        $x2 & " " & $(b.y - lift) & " " & $x2 & " " & $(b.y - 1) & "\"/>"
      parts.add "<path class=\"head ax0\" d=\"M" & $(x2 - 3) & " " & $(b.y - 6) & " L" & $x2 & " " & $(b.y - 1) &
        " L" & $(x2 + 3) & " " & $(b.y - 6) & " Z\"/>"
  let height = bottom + margin
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $width & " " & $height &
    "\" width=\"" & $width & "\" height=\"" & $height & "\" role=\"img\" aria-label=\"" & layoutName(h.layout) &
    ", as cells of memory\">" & parts & "</svg>"

proc facts*(h: Heap; t: Trace): string =
  ## What the walk cost, as a line of HTML for under the drawing.
  "<span>pointers followed <b>" & $t.hops & "</b></span> <span>blocks of memory visited <b>" &
    $t.blocksVisited & "</b></span> <span>answer <b>" & $t.answer & "</b></span>"

proc panel*(h: Heap; q: Question): string =
  ## A layout answering a question: its name, the code that asks, the drawing, the cost.
  let t = h.ask(q)
  "<p class=\"app-title\">" & layoutName(h.layout) & " <span>" & $h.cellCount & " cells for " &
    $h.numberCount & " numbers</span></p>" &
    "<pre class=\"app-code\"><code>" & code(h.layout, q) & "</code></pre>" &
    "<div class=\"app-drawing\">" & drawHeap(h, t) & "</div>" &
    "<p class=\"app-facts\">" & facts(h, t) & "</p>"

proc panels*(q: Question): string =
  ## The three layouts answering the same question, one under the other.
  result = ""
  for layout in [loPyList, loSeqSeq, loBlock]:
    result.add panel(build(layout, 3, 4, biscuits), q)
