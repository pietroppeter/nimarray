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
  linePitch = 56    ## from one line of memory to the next: room for the names and the arcs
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
  result = (n - 1) * (levels - 1) div 11
  if result > levels - 1: result = levels - 1

proc blockName*(h: Heap; b: int): string =
  ## What a block is, in a word, written under it in the drawing.
  case h.layout
  of loPyList:
    if b == 0: "temps"
    elif b <= h.rows: "day " & $(b - 1)
    else: $((b - 1 - h.rows) div h.cols) & "," & $((b - 1 - h.rows) mod h.cols)
  of loSeqSeq:
    if b == 0: "temps" else: "day " & $(b - 1)
  of loBlock:
    if b == 0: "temps" else: ""

proc asked(q: Question; r, c: int): bool =
  ## Whether the reading of day `r` at time `c` is one the question asks for.
  case q
  of quAll: true
  of quRow: r == askRow
  of quColumn: c == askCol
  of quItem: r == askRow and c == askCol

const timeMarks = ["🌅", "☀️", "🌇", "🌙"]  ## morning, noon, evening, night

proc drawNotebook*(q: Question): string =
  ## The notebook as a person reads it: a row for each day, a column for each time of day,
  ## the readings asked for framed.
  const left = 52
  var parts = ""
  for c in 0 ..< 4:
    parts.add "<text x=\"" & $(left + c * pitch + side div 2) & "\" y=\"14\" class=\"mark\" text-anchor=\"middle\">" & timeMarks[c] & "</text>"
  for r in 0 ..< 3:
    parts.add "<text x=\"" & $(left - 8) & "\" y=\"" & $(top + r * pitch + 17) & "\" class=\"lab\" text-anchor=\"end\">day " & $r & "</text>"
    for c in 0 ..< 4:
      let n = readings[r * 4 + c]
      parts.add "<g class=\"tile t" & $shade(n) & (if asked(q, r, c): " hit" else: " dim") & "\"><rect x=\"" &
        $(left + c * pitch) & "\" y=\"" & $(top + r * pitch) & "\" width=\"" & $side & "\" height=\"" & $side &
        "\"/><text x=\"" & $(left + c * pitch + side div 2) & "\" y=\"" & $(top + r * pitch + 17) &
        "\" text-anchor=\"middle\">" & $n & "</text></g>"
  let w = left + 4 * pitch + margin
  let hgt = top + 3 * pitch + margin
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $w & " " & $hgt & "\" width=\"" & $w &
    "\" height=\"" & $hgt & "\" role=\"img\" aria-label=\"The notebook: three days of four readings\">" & parts & "</svg>"

proc swatch(class, label: string): string =
  ## One cell, for the legend.
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 27 27\" width=\"27\" height=\"27\" aria-hidden=\"true\">" &
    "<g class=\"tile " & class & "\"><rect x=\"1\" y=\"1\" width=\"25\" height=\"25\"/>" &
    (if label.len > 0: "<text x=\"13\" y=\"18\" text-anchor=\"middle\">" & label & "</text>" else: "") & "</g></svg>"

proc legend*(): string =
  ## What the three kinds of cell are.
  "<ul class=\"app-legend\">" &
    "<li>" & swatch("t6", "7") & "<span><b>a number</b>: one reading, in degrees.</span></li>" &
    "<li>" & swatch("ptr", "→") & "<span><b>a pointer</b>: not a temperature, but the address of another block. To use it, the program has to go there.</span></li>" &
    "<li>" & swatch("hdr", "") & "<span><b>a header</b>: what a block says about itself (what it is, how long it is). It holds no reading.</span></li>" &
    "</ul>"

proc why*(l: Layout): string =
  ## What the layout is, and why its blocks are where they are.
  case l
  of loPyList:
    "The list <code>temps</code> holds three pointers, one to each day. A day is a list too: four pointers, one to each reading. " &
      "And each reading is an object of its own, a header and the number; its name here is its day and its time, so <code>1,2</code> " &
      "is day 1, evening. Python makes every one of these when it needs it and puts it where there is room, so they end up all over memory."
  of loSeqSeq:
    "The seq <code>temps</code> holds, for each day, its length and a pointer to it. A day is one block with its four readings " &
      "side by side. The three days are made one at a time, each where there is room."
  of loBlock:
    "A small header that says <i>three rows of four</i> and points to one block: the twelve readings, day after day. " &
      "Under each is its place in the block, counted from 0."

proc story*(l: Layout; q: Question): seq[string] =
  ## The walk, in sentences, in the order it happens.
  case l
  of loPyList:
    case q
    of quItem: @["In <code>temps</code>, take pointer 1 and go where it leads: day 1.",
                 "In day 1, take pointer 2 and go where it leads: the object of the reading 1,2.",
                 "Read the number in it."]
    of quRow: @["In <code>temps</code>, take pointer 1 and go to day 1.",
                "In day 1, take each of the four pointers, go to the object it leads to, and read its number."]
    of quColumn: @["In <code>temps</code>, take a pointer and go to its day. Three times, once for each day.",
                   "In each day, take pointer 2, go to the object it leads to, and read its number."]
    of quAll: @["In <code>temps</code>, take a pointer and go to its day. Three times.",
                "In each day, take each of the four pointers, go to the object, read its number. Twelve times."]
  of loSeqSeq:
    case q
    of quItem: @["In <code>temps</code>, take the pointer of day 1 and go there.", "Read the number at place 2 of the day."]
    of quRow: @["In <code>temps</code>, take the pointer of day 1 and go there.", "Read its four numbers, one after the other."]
    of quColumn: @["In <code>temps</code>, take the pointer of a day and go there. Three times, once for each day.",
                   "In each day, read the number at place 2."]
    of quAll: @["In <code>temps</code>, take the pointer of a day and go there. Three times.",
                "In each day, read its four numbers, one after the other."]
  of loBlock:
    case q
    of quItem: @["Take the one pointer and go to the numbers.",
                 "Day 1, evening is at place 1 × 4 + 2 = 6: one whole day of four readings before it, then two more. Read it."]
    of quRow: @["Take the one pointer and go to the numbers.", "Day 1 starts at place 1 × 4 = 4. Read four numbers from there."]
    of quColumn: @["Take the one pointer and go to the numbers.", "The evenings start at place 2. Read it, jump four places ahead, read, jump, read."]
    of quAll: @["Take the one pointer and go to the numbers.", "Read all twelve, one after the other."]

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
  # in the one block, the place of every number under it
  if h.layout == loBlock:
    for c in 0 ..< h.blocks[1].cells.len:
      let p = at[1][c]
      parts.add "<text x=\"" & $(p.x + side div 2) & "\" y=\"" & $(p.y + side + 10) & "\" class=\"pos\" text-anchor=\"middle\">" & $c & "</text>"
  # the name of every block, under its first cell
  for b in 0 ..< h.blocks.len:
    let p = at[b][0]
    parts.add "<text x=\"" & $p.x & "\" y=\"" & $(p.y + side + 11) & "\" class=\"lab\">" & blockName(h, b) & "</text>"
  if asked:
    # an arc for every pointer followed: from the pointer to the first cell of its block,
    # with its place in the walk when the walk is short enough to number
    var hop = 0
    for s in t.steps:
      let cell = h.blocks[s.blk].cells[s.cell]
      if cell.kind != ckPointer: continue
      inc hop
      let a = at[s.blk][s.cell]
      let b = at[cell.value][0]
      let x1 = a.x + side div 2
      let x2 = b.x + side div 2
      let lift = if a.y == b.y: 16 else: 12
      parts.add "<path class=\"jump ax0\" d=\"M" & $x1 & " " & $a.y & " C" & $x1 & " " & $(a.y - lift) & " " &
        $x2 & " " & $(b.y - lift) & " " & $x2 & " " & $(b.y - 1) & "\"/>"
      parts.add "<path class=\"head ax0\" d=\"M" & $(x2 - 3) & " " & $(b.y - 6) & " L" & $x2 & " " & $(b.y - 1) &
        " L" & $(x2 + 3) & " " & $(b.y - 6) & " Z\"/>"
      if t.hops <= 6:
        parts.add "<text x=\"" & $(x1 + 4) & "\" y=\"" & $(a.y - 7) & "\" class=\"jumplab ax0\">" & $hop & "</text>"
  let height = bottom + 14 + margin
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $width & " " & $height &
    "\" width=\"" & $width & "\" height=\"" & $height & "\" role=\"img\" aria-label=\"" & layoutName(h.layout) &
    ", as cells of memory\">" & parts & "</svg>"

proc facts*(h: Heap; t: Trace): string =
  ## What the walk read and what it cost, as a line of HTML for under the drawing.
  var read = ""
  for i, v in t.values:
    if i > 0: read.add ", "
    read.add $v
  "<span>read <b>" & read & "</b></span> <span>pointers followed <b>" & $t.hops &
    "</b></span> <span>blocks of memory visited <b>" & $t.blocksVisited & "</b></span>"

proc panel*(h: Heap; q: Question): string =
  ## A layout answering a question: its name, what it is, the code that asks, the drawing,
  ## the walk in sentences, and what it cost.
  let t = h.ask(q)
  result = "<p class=\"app-title\">" & layoutName(h.layout) & " <span>" & $h.cellCount & " cells for " &
    $h.numberCount & " numbers</span></p>" &
    "<p class=\"app-note\">" & why(h.layout) & "</p>" &
    "<pre class=\"app-code\"><code>" & code(h.layout, q) & "</code></pre>" &
    "<div class=\"app-drawing\">" & drawHeap(h, t) & "</div><ol class=\"app-steps\">"
  for line in story(h.layout, q): result.add "<li>" & line & "</li>"
  result.add "</ol><p class=\"app-facts\">" & facts(h, t) & "</p>"

proc panels*(q: Question): string =
  ## The notebook, the legend, and the three layouts answering the same question.
  result = "<p class=\"app-note\">You asked for <b>" & label(q) & "</b>: the framed readings of the notebook. " &
    "A row is a day; a column is a time of day: 🌅 morning, ☀️ noon, 🌇 evening, 🌙 night.</p>" &
    "<div class=\"app-drawing\">" & drawNotebook(q) & "</div>" &
    "<p class=\"app-note\">Below, the same notebook in a computer's memory, kept three ways. Memory is one long line of cells, " &
    "drawn here twelve to a line. The cells are grouped in blocks, each with its name under it. A cell is one of three things:</p>" &
    legend() &
    "<p class=\"app-note\">The framed cells are the ones read to answer. An arc is a pointer followed, numbered in the order it happens.</p>"
  for layout in [loPyList, loSeqSeq, loBlock]:
    result.add panel(build(layout, 3, 4, readings), q)
