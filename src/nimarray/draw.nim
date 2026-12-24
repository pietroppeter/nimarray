## Drawings of an array: `draw` gives SVG text, `drawText` plain text for a terminal.
##
## A drawing shows an array as its shape says: a grid of tiles, each shaded by its number,
## under a line that says its shape, its dtype and its backend. That is `draw(a)`, for looking
## at what an array holds. Each other part is asked for: `memory = true` draws over it the
## **memory**, one row of tiles with every number the array reads from, an arc for each axis
## that says how far a step along it jumps (its stride), and the strides and the start in
## words; `notes = true` writes under it which axis went where and what a tile in dashes is;
## `mark` marks some items. A tile of memory in dashes is one the array steps over; a tile of
## the array in dashes is a ghost, read again through a stride of 0 (a broadcast).
##
## The entry point does not import this module: `import nimarray/draw` beside `import
## nimarray`, so a program that draws nothing carries none of it (decision 0028).
##
## One rule lays out any number of axes: the last two are a grid, the axis before them repeats
## the grid side by side, the one before that repeats the line of grids; of the axes before
## those only the first step is drawn, and the drawing says so. A long axis is drawn as its
## head and its tail, with dots where steps are skipped and the number of the steps beside
## the gap; `keep` chooses other steps to draw between them, and `edge` how many at each end.
##
## A drawing names no colour for its tiles: it has classes, and `drawCss` has their rules,
## written on a few CSS variables (`--arr-ink`, `--arr-shade`, ...). With `style = true`
## (the default) the SVG carries the rules, a palette for light and dark (it follows the
## reader's system) and its own paper, so the file stands alone; a site that has its own
## colours asks for `style = false`, puts `drawCss()` in its stylesheet once and sets the
## variables. The colours are read by a browser: a program that does not know CSS variables
## draws the tiles black.
import dtypes, complexnumbers, values, shapes, backend
import compat/failing
include compat/canfail

const
  pitch = 27        # from one tile to the next
  perRow = 12       # tiles of memory in a row
  margin = 4
  gap = 8           # between two grids
  gapWidth = 14     # where steps of an axis are skipped
  levels = 12       # shades a number can take: `t0` .. `t11`
  drawingWidth* = perRow * pitch + 2 * margin
    ## The width of a drawing, in the units of its `viewBox`: it fits a phone.

type
  Strided* = object
    ## What a drawing needs to know of an array, whatever made it: the memory as one row, and
    ## the way the array reads it. `strided(a)` makes one from an `Array`; a page that has its
    ## own toy array fills one by hand.
    memory*: Values       ## every number the array reads from, one row (its shape has one axis)
    shape*: seq[int]
    strides*: seq[int]    ## in items, one per axis
    offset*: int          ## where the first item is in the memory
    viewed*: bool         ## false when the backend does not say how it keeps its numbers
    backend*: string      ## the name of the backend, for the header; empty: not said

  Axis* = object
    ## A name for an axis, so that a drawing can speak of frames and rows and not of axis 0.
    name*: string         ## what its steps are, in the plural: "frames"
    one*: string          ## one step: "frame"
    labels*: seq[string]  ## a name for each step ("noon"); empty when a number will do

  Look* = enum
    ## What the colour of a tile says.
    lkShade      ## an item is a quantity: a shade from the lowest to the highest
    lkGrey       ## an item is a brightness from 0 to 255
    lkColour     ## the last axis holds the red, green and blue of a pixel: three items, one tile

  DrawOptions* = object
    ## How to draw. Made by `drawOptions`, which has the defaults.
    header*: bool         ## a line over the array: its shape, its dtype and its backend
    memory*: bool         ## the memory, its jumps, and a line with the strides and the start, over the array
    jumps*: bool          ## an arc for each stride, when the memory fits one row
    ghosts*: bool         ## a tile read again through a stride of 0 is drawn in dashes
    arrows*: bool         ## an arrow for each of the last two axes, in the colour of its jump
    numbers*: bool        ## a number in each tile that is wide enough for one
    notes*: bool          ## words under the drawing: which axis went where, what a tile in dashes is
    style*: bool          ## the SVG carries its own CSS and palette
    sel*: int             ## an item to mark, counted in reading order, or -1
    mark*: seq[int]       ## more items to mark, counted in reading order (`itemsReadBy` lists a view's)
    tap*: bool            ## tiles carry `data-i`, for a page that answers a press
    axes*: seq[Axis]      ## a name for each axis; empty: "axis 0", "axis 1"
    look*: Look
    tint*: int            ## with lkGrey: -1 grey, 0 red, 1 green, 2 blue
    tintByGrid*: bool     ## with lkGrey and three axes: the grids are red, green, blue in order
    lo*, hi*: float       ## with lkShade: the lightest and the strongest; equal: from the memory
    legend*: string       ## what a shade or a number means, a line or more, under the drawing
    minTile*: int         ## grids fold onto more lines until a tile is at least this wide
    maxTiles*: int        ## an array with more items than this is cut
    maxMemory*: int       ## a memory with more items than this is cut
    edge*: int            ## when over 0: an axis longer than twice this shows this many steps at each end
    keep*: seq[seq[int]]  ## for each axis, the steps to draw, in order (`headAndTail` makes one); empty: all that fit

  Drawing = object
    parts: string
    height: int
    musts: seq[string]      # words that are written whatever `notes` says: what was left out
    marked: seq[bool]       # for each item of the array in reading order, whether it is marked
    markedAt: seq[bool]     # the same for each item of the memory

  Plan = object
    # how the axes of an array are laid out, after the cuts
    g: int                          # axes that are laid out (all, or all but the colour)
    first: int                      # the first axis that is laid out: n > 4 leaves some out
    cols, rows, grids, lines: int   # what the array has
    cs, rs, gs, ls: seq[int]        # the steps of each that are drawn
    perLine: int                    # grids on a line
    t, inner: int                   # a tile: its pitch and its side
    numbers: bool

proc drawOptions*(memory = false; numbers = true; style = true; sel = -1; jumps = true; ghosts = true;
                  arrows = true; notes = false; tap = false; look = lkShade;
                  legend = ""; edge = 0; header = true; mark: seq[int] = @[]): DrawOptions =
  ## The options of a drawing, with their defaults, which are the ones of `draw(a)`: the
  ## array under its header, and neither the memory nor the notes. The common ones are also
  ## arguments of `draw` itself; the rarer ones are fields to set afterwards (`axes`, `keep`,
  ## `tint`, `lo` and `hi`, `maxTiles`), on what this returns, for `draw(a, options)`.
  ##
  ## ```nim
  ## import nimarray/draw
  ## var o = drawOptions(memory = true, edge = 3)
  ## o.axes = @[Axis(name: "rows", one: "row"), Axis(name: "columns", one: "column")]
  ## echo o.memory, " ", o.notes, " ", o.header, " ", o.axes.len
  ## ```
  ## ```text
  ## true false true 2
  ## ```
  result = DrawOptions(header: header, memory: memory, jumps: jumps, ghosts: ghosts, arrows: arrows, numbers: numbers,
    notes: notes, style: style, sel: sel, mark: mark, tap: tap, axes: @[], look: look, tint: -1, tintByGrid: false,
    lo: 0.0, hi: 0.0, legend: legend, minTile: (if numbers: 20 else: 5), maxTiles: 4096,
    maxMemory: 48, edge: edge, keep: @[])

# ---- The array as a drawing sees it

proc strided*(a: Array): Strided {.canFail.} =
  ## What a drawing needs of an array: its memory, shape, strides and offset. On a backend
  ## without views the memory is the array's own numbers in reading order, and `viewed` is
  ## false: a drawing then shows the array alone.
  ##
  ## ```nim
  ## import nimarray/draw
  ## let s = strided(slice(asarray(@[1, 2, 3, 4, 5, 6]), 0, 1, step = 2))
  ## echo s.memory, " ", s.shape, " ", s.strides, " ", s.offset
  ## ```
  ## ```text
  ## [1, 2, 3, 4, 5, 6] @[3] @[2] 1
  ## ```
  if has(backend(a), capViews):
    result = Strided(memory: memory(a), shape: shape(a), strides: strides(a), offset: offset(a),
                     viewed: true, backend: name(backend(a)))
  else:
    var v = values(a)
    let s = v.shape
    v.shape = @[size(s)]
    result = Strided(memory: v, shape: s, strides: rowStrides(s), offset: 0, viewed: false, backend: name(backend(a)))

proc count(v: Values): int =
  case kind(v.dtype)
  of dkFloat: result = v.f.len
  of dkBool, dkSigned: result = v.i.len
  of dkUnsigned: result = v.u.len
  of dkComplex: result = v.f.len div 2

proc number(v: Values; k: int): float =
  ## What a tile is shaded by: the number, or the modulus of a complex one.
  case kind(v.dtype)
  of dkFloat: result = v.f[k]
  of dkBool, dkSigned: result = float(v.i[k])
  of dkUnsigned: result = float(v.u[k])
  of dkComplex: result = abs(complex(v.f[2 * k], v.f[2 * k + 1]))

proc isFinite(x: float): bool = x == x and x - x == 0.0

proc digits(n: int64): string =
  # the same text on the three targets
  result = ""
  var m = n
  if m < 0'i64: m = -m
  if m == 0'i64: result = "0"
  while m > 0'i64:
    result = $int(m mod 10'i64) & result
    m = m div 10'i64
  if n < 0'i64: result = "-" & result

proc floatLabel(x: float): string =
  ## A float short enough for a tile: whole when it is whole or large, else two decimals under ten and
  ## one above, without zeros at the end.
  if x != x: return "nan"
  if not isFinite(x): return (if x > 0.0: "inf" else: "-inf")
  let size = if x < 0.0: -x else: x
  if size >= 1.0e15: return (if x > 0.0: "big" else: "-big")
  let places = if size >= 1000.0: 1 elif size >= 10.0: 10 else: 100
  let scaled = int64(size * float(places) + 0.5)
  let whole = scaled div int64(places)
  var rest = scaled mod int64(places)
  result = digits(whole)
  if rest != 0'i64:
    var text = digits(rest)
    if places == 100 and rest < 10'i64: text = "0" & text
    while text.len > 0 and text[text.len - 1] == '0': text.setLen(text.len - 1)
    result = result & "." & text
  if x < 0.0 and scaled != 0'i64: result = "-" & result

proc label(v: Values; k: int): string =
  case kind(v.dtype)
  of dkFloat: result = floatLabel(v.f[k])
  of dkBool: result = (if v.i[k] != 0'i64: "T" else: "F")
  of dkSigned: result = $v.i[k]
  of dkUnsigned: result = $v.u[k]
  of dkComplex:
    let im = floatLabel(v.f[2 * k + 1])
    result = floatLabel(v.f[2 * k]) & (if im[0] == '-': "" else: "+") & im & "j"

proc range(s: Strided; o: DrawOptions; lo, hi: var float) =
  ## The lightest and the strongest shade: the options', or 0 (or the lowest, when it is
  ## under 0) and the highest of the memory.
  lo = o.lo
  hi = o.hi
  if hi > lo: return
  lo = 0.0
  hi = 0.0
  for k in 0 ..< count(s.memory):
    let x = number(s.memory, k)
    if isFinite(x):
      if x < lo: lo = x
      if x > hi: hi = x
  if hi <= lo: hi = lo + 1.0

proc level(x, lo, hi: float): int =
  ## The shade of a number: 0 is the lightest, `levels - 1` the strongest.
  result = 0
  if isFinite(x):
    let share = (x - lo) * float(levels - 1) / (hi - lo)
    if share >= float(levels - 1): result = levels - 1
    elif share > 0.0: result = int(share)

proc tupleText(s: seq[int]): string =
  ## A shape or strides as Python prints a tuple: `(3, 4)`, `(12,)`, `()`.
  result = shapeText(s)
  if s.len == 1: result = "(" & $s[0] & ",)"

proc position(s: Strided; index: seq[int]): int =
  result = s.offset
  for k in 0 ..< index.len: result = result + index[k] * s.strides[k]

proc reads(s: Strided): seq[bool] =
  ## For each item of the memory, whether the array reads it.
  let n = count(s.memory)
  result = newSeq[bool](n)
  let total = size(s.shape)
  var index = newSeq[int](s.shape.len)
  for c in 0 ..< total:
    let p = position(s, index)
    if p >= 0 and p < n: result[p] = true
    var k = s.shape.len - 1
    while k >= 0:
      index[k] = index[k] + 1
      if index[k] < s.shape[k]: break
      index[k] = 0
      k = k - 1

# ---- SVG, piece by piece

proc text(d: var Drawing; x, y: int; s: string; class = "lab"; anchor = "start") =
  d.parts.add "<text x=\"" & $x & "\" y=\"" & $y & "\" class=\"" & class & "\" text-anchor=\"" &
    anchor & "\">" & s & "</text>"

proc tile(d: var Drawing; x, y, side: int; label, class: string; attrs = "") =
  ## A square tile, with a number in it when there is room.
  d.parts.add "<g class=\"" & class & "\"" & attrs & "><rect x=\"" & $x & "\" y=\"" & $y &
    "\" width=\"" & $side & "\" height=\"" & $side & "\"/>"
  if label.len > 0:
    var shown = label
    var small = ""
    if label.len > 3:
      small = " class=\"sm\""
      if label.len > 5:
        shown = ""
        for k in 0 ..< 4: shown.add label[k]
        shown.add "…"
    d.parts.add "<text" & small & " x=\"" & $(x + side div 2) & "\" y=\"" & $(y + side div 2 + 4) &
      "\" text-anchor=\"middle\">" & shown & "</text>"
  d.parts.add "</g>"

proc arrow(d: var Drawing; x1, y1, x2, y2: int; class: string) =
  ## A straight arrow, for an axis.
  d.parts.add "<path class=\"axis " & class & "\" d=\"M" & $x1 & " " & $y1 & " L" & $x2 & " " & $y2 & "\"/>"
  if x1 == x2:
    d.parts.add "<path class=\"head " & class & "\" d=\"M" & $(x2 - 3) & " " & $(y2 - 5) & " L" & $x2 & " " & $y2 &
      " L" & $(x2 + 3) & " " & $(y2 - 5) & " Z\"/>"
  else:
    d.parts.add "<path class=\"head " & class & "\" d=\"M" & $(x2 - 5) & " " & $(y2 - 3) & " L" & $x2 & " " & $y2 &
      " L" & $(x2 - 5) & " " & $(y2 + 3) & " Z\"/>"

proc signed(n: int): string =
  if n > 0: "+" & $n else: $n

proc rgb(r, g, b: int): string = "rgb(" & $r & "," & $g & "," & $b & ")"

proc byte(x: float): int =
  result = 0
  if x == x:
    if x >= 255.0: result = 255
    elif x > 0.0: result = int(x)

proc tinted(v, tint: int): string =
  ## A brightness as a colour: grey, or the red, green or blue it stands for.
  case tint
  of 0: result = rgb(v, 0, 0)
  of 1: result = rgb(0, v, 0)
  of 2: result = rgb(0, 0, v)
  else: result = rgb(v, v, v)

proc numberClass(v, tint: int): string =
  ## A number is written light on a dark tile and dark on a light one.
  let seen = if tint == 2: v div 4 elif tint == 0: v div 2 else: v
  if seen < 120: "num on-dark" else: "num on-light"

proc axisName(o: DrawOptions; k: int): string =
  if k < o.axes.len and o.axes[k].name.len > 0: o.axes[k].name else: "axis " & $k

proc axisOne(o: DrawOptions; k: int): string =
  if k < o.axes.len and o.axes[k].one.len > 0: o.axes[k].one else: "step of axis " & $k

proc stepName(o: DrawOptions; k, i: int): string =
  ## What step `i` of axis `k` is called: its label, "frame 3", or "axis 0: 3".
  if k < o.axes.len and i < o.axes[k].labels.len: result = o.axes[k].labels[i]
  elif k < o.axes.len and o.axes[k].one.len > 0: result = o.axes[k].one & " " & $i
  else: result = "axis " & $k & ": " & $i

proc goes(o: DrawOptions; k: int; where: string): string =
  # "rows go down", but "axis 0 goes down"
  if k < o.axes.len and o.axes[k].name.len > 0: o.axes[k].name & " go " & where
  else: "axis " & $k & " goes " & where

# ---- Which steps of a long axis are drawn

proc headAndTail*(n, edge: int; between: seq[int] = @[]): seq[int] =
  ## Which steps of an axis of `n` to draw: the first `edge`, the last `edge`, and the ones
  ## named `between` them, in order. For the `keep` of the options: a drawing leaves a gap
  ## with dots wherever two steps it draws are not neighbours.
  ##
  ## ```nim
  ## import nimarray/draw
  ## echo headAndTail(100, 2), " ", headAndTail(100, 2, @[50, 51])
  ## ```
  ## ```text
  ## @[0, 1, 98, 99] @[0, 1, 50, 51, 98, 99]
  ## ```
  result = @[]
  for k in 0 ..< n:
    var wanted = k < edge or k >= n - edge
    if not wanted:
      for b in between:
        if b == k: wanted = true
    if wanted: result.add k

proc chosen(o: DrawOptions; axis, n, budget: int): seq[int] =
  ## The steps of an axis that are drawn: the ones the options keep; else, when the axis is
  ## longer than what fits, its head and its tail.
  result = @[]
  if axis >= 0 and axis < o.keep.len and o.keep[axis].len > 0:
    for k in o.keep[axis]:
      if k >= 0 and k < n and (result.len == 0 or k > result[result.len - 1]): result.add k
  if result.len == 0:
    if o.edge > 0 and n > 2 * o.edge: result = headAndTail(n, o.edge)
    elif budget >= n: result = headAndTail(n, n)
    else:
      let head = (budget + 1) div 2
      for k in 0 ..< head: result.add k
      for k in n - (budget - head) ..< n: result.add k

proc gaps(steps: seq[int]): int =
  ## How many times the steps that are drawn skip some.
  result = 0
  for j in 1 ..< steps.len:
    if steps[j] != steps[j - 1] + 1: result = result + 1

proc places(steps: seq[int]; t: int): seq[int] =
  ## Where each drawn step starts, in units from the first: a tile each, and a gap at a skip.
  result = newSeq[int](steps.len)
  var at = 0
  for j in 0 ..< steps.len:
    if j > 0 and steps[j] != steps[j - 1] + 1: at = at + gapWidth
    result[j] = at
    at = at + t

proc runsText(steps: seq[int]): string =
  ## The steps as words: "0 to 2 and 197 to 199".
  result = ""
  var j = 0
  var parts: seq[string] = @[]
  while j < steps.len:
    var last = j
    while last + 1 < steps.len and steps[last + 1] == steps[last] + 1: last = last + 1
    if last == j: parts.add $steps[j]
    else: parts.add $steps[j] & " to " & $steps[last]
    j = last + 1
  for k in 0 ..< parts.len:
    if k > 0: result.add (if k == parts.len - 1: " and " else: ", ")
    result.add parts[k]

proc edgeOfRun(steps: seq[int]; j: int): bool =
  ## Whether the drawn step `j` is the first or the last of a run of neighbours.
  result = j == 0 or j == steps.len - 1 or steps[j] != steps[j - 1] + 1 or steps[j + 1] != steps[j] + 1

# ---- The memory

proc isMarked(d: Drawing; ordinal: int): bool =
  result = ordinal >= 0 and ordinal < d.marked.len and d.marked[ordinal]

proc drawMemory(d: var Drawing; s: Strided; o: DrawOptions; lo, hi: float; notes: var seq[string]) =
  ## The memory as rows of tiles: the ones the array reads are shaded by their number, the
  ## others are in dashes. Over one row, each axis is a jump from the first item read.
  let n = count(s.memory)
  let used = reads(s)
  d.text(margin, d.height + 11, "memory: " & $n & (if n == 1: " item" else: " items"))
  d.height += 18
  if o.jumps and n <= perRow and size(s.shape) > 0:
    let base = d.height + 40
    var any = false
    for k in 0 ..< s.shape.len:
      if s.shape[k] < 2: continue
      any = true
      let x1 = margin + s.offset * pitch + (pitch - 2) div 2
      let stride = s.strides[k]
      let class = "ax" & $(k mod 3)
      if stride == 0:
        # a step that goes nowhere: a loop, drawn to the left of the tile's middle
        d.parts.add "<circle class=\"jump " & class & "\" cx=\"" & $(x1 - 5) & "\" cy=\"" & $(base - 10) & "\" r=\"7\"/>"
        d.text(x1 - 5, base - 20, "0", "jumplab " & class, "middle")
        continue
      # two axes with the same stride make the same jump: the later one is drawn higher
      var same = 0
      for j in 0 ..< k:
        if s.shape[j] > 1 and s.strides[j] == stride: same = same + 1
      let x2 = x1 + stride * pitch
      let far = if stride < 0: -stride else: stride
      let rise = min(28, 9 + 3 * far) + 9 * same
      # the arcs start and land a little apart, so that two axes do not hide each other
      let nudge = (k mod 3 - 1) * 3
      d.parts.add "<path class=\"jump " & class & "\" d=\"M" & $(x1 + nudge) & " " & $(base - 2) & " Q" &
        $((x1 + x2) div 2) & " " & $(base - 2 * rise) & " " & $(x2 + nudge) & " " & $(base - 4) & "\"/>"
      d.parts.add "<path class=\"head " & class & "\" d=\"M" & $(x2 + nudge - 3) & " " & $(base - 6) & " L" &
        $(x2 + nudge) & " " & $(base - 1) & " L" & $(x2 + nudge + 3) & " " & $(base - 6) & " Z\"/>"
      d.text((x1 + x2) div 2 + nudge, base - rise - 3, signed(stride), "jumplab " & class, "middle")
    if any: d.height += 42
  # a long memory is its head and its tail, whole rows of each
  var shown: seq[int] = @[]
  if n <= o.maxMemory:
    for k in 0 ..< n: shown.add k
  else:
    let half = max(perRow, o.maxMemory div 2 div perRow * perRow)
    shown = headAndTail(n, half)
  var stepped = false
  var y = d.height
  for j in 0 ..< shown.len:
    let p = shown[j]
    if j > 0 and p != shown[j - 1] + 1:
      d.text(margin + perRow * pitch div 2, y + 12, "⋮", "skip", "middle")
      y = y + 18
    let x = margin + (j mod perRow) * pitch
    var class = "idle"
    if used[p]: class = "tile t" & $level(number(s.memory, p), lo, hi)
    else: stepped = true
    if p < d.markedAt.len and d.markedAt[p]: class.add " sel"
    d.tile(x, y, pitch - 2, label(s.memory, p), class)
    d.text(x + (pitch - 2) div 2, y + pitch + 7, $p, "pos", "middle")
    if j mod perRow == perRow - 1 or j == shown.len - 1: y = y + pitch + 12
  d.height = y
  if stepped: notes.add "memory: a tile in dashes is one the array steps over"
  if shown.len < n: d.musts.add "memory: items " & runsText(shown) & " of " & $n & " are drawn"
  # what belongs to the memory, in words: how the array reads it
  if s.shape.len > 0:
    d.text(margin, d.height + 9, "strides " & tupleText(s.strides) & ", starts at item " & $s.offset)
    d.height += 14

# ---- The array

proc plan(s: Strided; o: DrawOptions; avail: int): Plan =
  let n = s.shape.len
  let pixel = o.look == lkColour and n >= 1 and s.shape[n - 1] >= 3
  var g = if pixel: n - 1 else: n
  let last = g                       # one past the last axis laid out
  if g > 4: g = 4
  result = Plan(g: g, first: last - g, cols: 1, rows: 1, grids: 1, lines: 1, cs: @[0], rs: @[0], gs: @[0],
                ls: @[0], perLine: 1, t: pitch, inner: pitch - 2, numbers: false)
  if g >= 1: result.cols = s.shape[last - 1]
  if g >= 2: result.rows = s.shape[last - 2]
  if g >= 3: result.grids = s.shape[last - 3]
  if g >= 4: result.lines = s.shape[last - 4]
  # how many steps of each axis fit, when the options do not say which to keep
  var dc = min(result.cols, 96)
  var dr = min(result.rows, 96)
  var dg = min(result.grids, 12)
  var dl = min(result.lines, 6)
  while dc * dr * dg * dl > o.maxTiles:
    # too many tiles: the longest of what is drawn is halved
    if dg > 2 and dg >= dl: dg = (dg + 1) div 2
    elif dl > 2: dl = (dl + 1) div 2
    elif dr >= dc: dr = (dr + 1) div 2
    else: dc = (dc + 1) div 2
  result.cs = chosen(o, last - 1, result.cols, dc)
  result.rs = chosen(o, last - 2, result.rows, dr)
  result.gs = chosen(o, last - 3, result.grids, dg)
  result.ls = chosen(o, last - 4, result.lines, dl)
  result.perLine = result.gs.len
  let cols = max(result.cs.len, 1)
  let lost = gaps(result.cs) * gapWidth + (if result.rs.len < result.rows: 20 else: 0)   # the gaps, and the row numbers
  var t = min(pitch, (avail - (result.perLine - 1) * gap - result.perLine * lost) div (max(result.perLine, 1) * cols))
  if g == 3:
    # three axes: the grids fold onto more lines until a tile is wide enough
    while t < min(o.minTile, pitch) and result.perLine > 1:
      result.perLine = (result.perLine + 1) div 2
      t = min(pitch, (avail - (result.perLine - 1) * gap - result.perLine * lost) div (result.perLine * cols))
  if t < 2: t = 2
  result.t = t
  result.inner = if t >= 20: t - 2 elif t >= 8: t - 1 else: t   # small tiles touch: a picture stays whole
  result.numbers = t >= 20 and not pixel and o.numbers

proc drawGrid(d: var Drawing; s: Strided; o: DrawOptions; lo, hi: float; x0, avail: int; centre: bool;
              notes: var seq[string]): int =
  ## The array as its shape says, from `x0`, in at most `avail` units. Returns the width it took.
  let n = s.shape.len
  let arrows = o.arrows
  let padLeft = if arrows and n >= 2: 24 else: 0
  let p = plan(s, o, avail - padLeft)
  let g = p.g
  let axCols = p.first + g - 1
  let axRows = p.first + g - 2
  let axGrids = p.first + g - 3
  let axLines = p.first + g - 4
  let pixel = o.look == lkColour and n >= 1 and s.shape[n - 1] >= 3
  let xs = places(p.cs, p.t)
  let ys = places(p.rs, p.t)
  let colsCut = p.cs.len < p.cols
  let rowsCut = p.rs.len < p.rows
  let gridW = p.cs.len * p.t + gaps(p.cs) * gapWidth + (if rowsCut: 20 else: 0)
  let gridH = p.rs.len * p.t + gaps(p.rs) * gapWidth + (if colsCut: 10 else: 0)
  let across = p.perLine * gridW + (p.perLine - 1) * gap
  var left = x0 + padLeft
  if centre and avail - padLeft > across: left = left + (avail - padLeft - across) div 2
  let padTop = if arrows and g >= 1: 16 else: 0
  let caption = if g >= 3: 13 else: 0
  let heading = if g >= 4: 15 else: 0
  let gridLines = if g == 3: (p.gs.len + p.perLine - 1) div p.perLine else: p.ls.len
  let lineH = heading + caption + gridH + 8
  let top = d.height + padTop
  # the last two axes, as arrows in the colours of their jumps, on the first grid
  if arrows and g >= 1 and p.cs.len > 0:
    let class = "ax" & $(axCols mod 3)
    let y = top - 7                    # over the names of the grids, when there are any
    let reach = min(gridW - 2, 40)
    d.arrow(left, y, left + reach, y, class)
    d.text(left + reach + 4, y + 4, axisName(o, axCols), "axlab " & class)
  if arrows and g >= 2 and p.rs.len > 0:
    let class = "ax" & $(axRows mod 3)
    let y = top + heading + caption
    let reach = min(gridH - 2, 40)
    d.arrow(left - 9, y, left - 9, y + reach, class)
    d.parts.add "<text class=\"axlab " & class & "\" text-anchor=\"middle\" transform=\"translate(" & $(left - 14) &
      " " & $(y + max(reach div 2, 17)) & ") rotate(-90)\">" & axisName(o, axRows) & "</text>"
  # the names: a heading over each line of grids, a caption over each grid
  for line in 0 ..< gridLines:
    let y = top + line * lineH
    if g >= 4: d.text(left, y + 11, stepName(o, axLines, p.ls[line]), "cap line" & (if arrows: " ax" & $(axLines mod 3) else: ""))
    if g >= 3:
      for k in 0 ..< p.perLine:
        let which = if g == 3: line * p.perLine + k else: k
        if which < p.gs.len:
          # a name that is wider than its grid gives way to the number of the step
          var name = stepName(o, axGrids, p.gs[which])
          if name.len * 5 > gridW + gap - 2: name = $p.gs[which]
          d.text(left + k * (gridW + gap), y + heading + 10, name, "cap" & (if arrows: " ax" & $(axGrids mod 3) else: ""))
  # the tiles, in reading order
  let m = count(s.memory)
  var index = newSeq[int](n)
  var ghostly = false
  let tilesW = gridW - (if rowsCut: 20 else: 0)
  let tilesH = gridH - (if colsCut: 10 else: 0)
  for jl in 0 ..< p.ls.len:
    for jg in 0 ..< p.gs.len:
      let onLine = if g == 3: jg div p.perLine else: jl
      let gx = left + (if g == 3: jg mod p.perLine else: jg) * (gridW + gap)
      let gy = top + onLine * lineH + heading + caption
      # where steps are skipped: dots in the gap, and the number of the steps beside it
      for j in 0 ..< p.cs.len:
        if j > 0 and p.cs[j] != p.cs[j - 1] + 1:
          d.text(gx + xs[j] - gapWidth div 2, gy + tilesH div 2 + 4, "⋯", "skip", "middle")
        if colsCut and edgeOfRun(p.cs, j):
          d.text(gx + xs[j] + p.inner div 2, gy + tilesH + 8, $p.cs[j], "pos", "middle")
      for j in 0 ..< p.rs.len:
        if j > 0 and p.rs[j] != p.rs[j - 1] + 1:
          d.text(gx + tilesW div 2, gy + ys[j] - gapWidth div 2 + 4, "⋮", "skip", "middle")
        if rowsCut and edgeOfRun(p.rs, j):
          d.text(gx + tilesW + 3, gy + ys[j] + p.inner div 2 + 3, $p.rs[j], "pos")
      for jr in 0 ..< p.rs.len:
        for jc in 0 ..< p.cs.len:
          let line = p.ls[jl]
          let grid = p.gs[jg]
          let row = p.rs[jr]
          let col = p.cs[jc]
          if g >= 1: index[axCols] = col
          if g >= 2: index[axRows] = row
          if g >= 3: index[axGrids] = grid
          if g >= 4: index[axLines] = line
          let where = position(s, index)
          if where < 0 or where >= m: continue
          let ordinal = ((line * p.grids + grid) * p.rows + row) * p.cols + col
          let x = gx + xs[jc]
          let y = gy + ys[jr]
          let tap = if o.tap: " data-i=\"" & $ordinal & "\"" else: ""
          let box = " x=\"" & $x & "\" y=\"" & $y & "\" width=\"" & $p.inner & "\" height=\"" & $p.inner & "\""
          var ghost = false
          if o.ghosts:
            for k in 0 ..< n:
              if s.strides[k] == 0 and index[k] > 0: ghost = true
          case o.look
          of lkColour:
            if pixel:
              let step = s.strides[n - 1]
              if where + 2 * step >= 0 and where + 2 * step < m:
                d.parts.add "<rect class=\"px\" fill=\"" & rgb(byte(number(s.memory, where)),
                  byte(number(s.memory, where + step)), byte(number(s.memory, where + 2 * step))) & "\"" &
                  box & tap & "/>"
            else:
              let v = byte(number(s.memory, where))
              d.parts.add "<rect class=\"px\" fill=\"" & rgb(v, v, v) & "\"" & box & tap & "/>"
          of lkGrey:
            let v = byte(number(s.memory, where))
            let tint = if o.tintByGrid: grid else: o.tint
            d.parts.add "<rect class=\"px\" fill=\"" & tinted(v, tint) & "\"" & box & tap & "/>"
            if p.numbers:
              d.text(x + p.inner div 2, y + p.inner div 2 + 3, $v, numberClass(v, tint), "middle")
          of lkShade:
            var class = "tile t" & $level(number(s.memory, where), lo, hi)
            if ghost:
              class = "ghost"
              ghostly = true
            if isMarked(d, ordinal) and p.numbers: class.add " sel"
            d.tile(x, y, p.inner, (if p.numbers: label(s.memory, where) else: ""), class, tap)
          if isMarked(d, ordinal) and not (o.look == lkShade and p.numbers):
            d.parts.add "<rect class=\"pick\" x=\"" & $(x - 1) & "\" y=\"" & $(y - 1) & "\" width=\"" &
              $(p.inner + 2) & "\" height=\"" & $(p.inner + 2) & "\"/>"
  d.height = top + gridLines * lineH - 6
  if g < 2: d.height = max(d.height, top + pitch)
  result = padLeft + (if centre: max(across, 0) + (left - x0 - padLeft) else: across)
  # in words: which axis went where, and what was left out
  if g >= 2: notes.add goes(o, axRows, "down") & ", " & goes(o, axCols, "across")
  elif g == 1: notes.add goes(o, axCols, "across")
  if g >= 4: notes.add "a grid for each " & axisOne(o, axGrids) & ", a line of grids for each " & axisOne(o, axLines)
  elif g == 3: notes.add "a grid for each " & axisOne(o, axGrids)
  if pixel: notes.add "a tile is a pixel: its " & $s.shape[n - 1] & " " & axisName(o, n - 1) & " are mixed"
  for k in 0 ..< p.first:
    if s.shape[k] > 1: d.musts.add axisName(o, k) & ": only the first of " & $s.shape[k] & " is drawn"
  if p.ls.len < p.lines: d.musts.add axisName(o, axLines) & ": " & runsText(p.ls) & " of " & $p.lines & " are drawn"
  if p.gs.len < p.grids: d.musts.add axisName(o, axGrids) & ": " & runsText(p.gs) & " of " & $p.grids & " are drawn"
  if rowsCut: d.musts.add axisName(o, axRows) & ": " & runsText(p.rs) & " of " & $p.rows & " are drawn"
  if colsCut: d.musts.add axisName(o, axCols) & ": " & runsText(p.cs) & " of " & $p.cols & " are drawn"
  if ghostly: notes.add "a tile in dashes is a ghost: it is not in memory, a stride of 0 reads its neighbour again"

proc addLines(notes: var seq[string]; s: string) =
  var line = ""
  for c in s:
    if c == '\n':
      notes.add line
      line = ""
    else: line.add c
  if line.len > 0: notes.add line

proc writeNotes(d: var Drawing; notes: seq[string]; w = drawingWidth) =
  ## The words under a drawing, a note to a line; a note too long for the width goes on.
  let fit = max(20, (w - 2 * margin) div 5 - 4)
  d.height += 8
  for note in notes:
    var line = ""
    var word = ""
    for k in 0 .. note.len:
      if k < note.len and note[k] != ' ': word.add note[k]
      else:
        if line.len > 0 and line.len + 1 + word.len > fit:
          d.text(margin, d.height + 11, line)
          d.height += 14
          line = "  " & word
        elif line.len > 0: line = line & " " & word
        else: line = word
        word = ""
    if line.len > 0:
      d.text(margin, d.height + 11, line)
      d.height += 14

# ---- The colours

proc drawCss*(): string =
  ## The CSS of a drawing: the rules of its classes, written on variables. A site puts it in
  ## its stylesheet once, draws with `style = false`, and sets the variables on `.arr`:
  ## `--arr-paper`, `--arr-ink`, `--arr-muted`, `--arr-line`, `--arr-faint`, `--arr-shade` (the
  ## colour a tile takes as its number grows), `--arr-mark` (the marked tile), `--arr-ax0`,
  ## `--arr-ax1`, `--arr-ax2` (the axes; `--arr-ax0-text` for their words, when the page wants
  ## them darker), `--arr-mono` and `--arr-sans` (the typefaces).
  ##
  ## ```nim
  ## import nimarray/draw
  ## echo drawCss().len > 1000, " ", drawCss()[0 ..< 4]
  ## ```
  ## ```text
  ## true .arr
  ## ```
  result = """.arr { max-width: 100%; height: auto; font-family: var(--arr-mono, ui-monospace, monospace); }
.arr text { font-size: 11px; fill: var(--arr-ink); }
.arr text.sm { font-size: 7.5px; }
.arr .lab { font: 500 10.5px var(--arr-sans, system-ui, sans-serif); fill: var(--arr-muted); }
.arr .pos { font-size: 8px; fill: var(--arr-muted); }
.arr text.skip { font-size: 13px; fill: var(--arr-muted); }
.arr .tile rect { stroke: var(--arr-line); stroke-width: .6; }
.arr .idle rect { fill: none; stroke: var(--arr-faint); stroke-dasharray: 2 2.5; }
.arr .idle text { fill: var(--arr-faint); }
.arr .ghost rect { fill: none; stroke: var(--arr-line); stroke-dasharray: 3 2.5; }
.arr .ghost text { fill: var(--arr-line); }
.arr .sel rect { stroke: var(--arr-mark); stroke-width: 3.5; stroke-dasharray: none; }
.arr .pick { fill: none; stroke: var(--arr-ink); stroke-width: 2; }
.arr .axis, .arr .jump { fill: none; stroke-width: 1.6; stroke: var(--ax); }
.arr .ax0 { --ax: var(--arr-ax0); --ax-text: var(--arr-ax0-text, var(--arr-ax0)); }
.arr .ax1 { --ax: var(--arr-ax1); --ax-text: var(--arr-ax1-text, var(--arr-ax1)); }
.arr .ax2 { --ax: var(--arr-ax2); --ax-text: var(--arr-ax2-text, var(--arr-ax2)); }
.arr .head { fill: var(--ax); }
.arr text.axlab, .arr text.jumplab { font: 600 10.5px var(--arr-sans, system-ui, sans-serif); fill: var(--ax-text); }
.arr .px { stroke: none; }
.arr .paper { fill: var(--arr-paper); }
.arr .sign { font: 600 17px var(--arr-sans, system-ui, sans-serif); }
.arr text.cap { font: 500 9.5px var(--arr-sans, system-ui, sans-serif); fill: var(--ax-text, var(--arr-muted)); }
.arr text.cap.line { font-weight: 600; font-size: 10.5px; }
.arr text.num { font-size: 9.5px; pointer-events: none; }
.arr text.on-dark { fill: white; }
.arr text.on-light { fill: black; }
.arr [data-i] { cursor: pointer; }
"""
  # the shades: the light half takes ink for its number, the strong half paper
  for i in 0 ..< levels:
    let strong = i >= levels div 2
    let share = if strong: 58 + (i - levels div 2) * 8 else: 5 + i * 7
    result.add ".arr .t" & $i & " rect { fill: color-mix(in oklab, var(--arr-shade) " & $share &
      "%, var(--arr-paper)); }\n"
    if strong: result.add ".arr .t" & $i & " text { fill: var(--arr-paper); }\n"

proc palette(): string =
  ## The colours of a drawing that stands alone, light and dark.
  result = ".arr.alone { --arr-paper: #ffffff; --arr-ink: #1d2126; --arr-muted: #5f6975; --arr-line: #98a1ad; " &
    "--arr-faint: #b9c0c9; --arr-shade: #2a6fb0; --arr-mark: #e0a100; --arr-ax0: #7a3cc4; --arr-ax1: #1f6fb5; " &
    "--arr-ax2: #1c7c46; }\n" &
    "@media (prefers-color-scheme: dark) { .arr.alone { --arr-paper: #17191d; --arr-ink: #eceae4; --arr-muted: #a3abb6; " &
    "--arr-line: #77808c; --arr-faint: #555d68; --arr-shade: #76b2ee; --arr-mark: #f0c030; --arr-ax0: #c09af5; " &
    "--arr-ax1: #76b2ee; --arr-ax2: #6fcf97; } }\n"

proc finish(d: Drawing; o: DrawOptions; label: string; w = drawingWidth): string =
  ## The whole SVG. One that stands alone has the class `alone`, its palette, the rules, and
  ## its own paper under the tiles, so that it reads on any page and in a file of its own.
  result = "<svg class=\"arr" & (if o.style: " alone" else: "") & "\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " &
    $w & " " & $d.height & "\" width=\"" & $w & "\" height=\"" & $d.height & "\" role=\"img\" aria-label=\"" &
    label & "\">"
  if o.style:
    result.add "<style>" & palette() & drawCss() & "</style><rect class=\"paper\" width=\"" & $w &
      "\" height=\"" & $d.height & "\"/>"
  result.add d.parts & "</svg>"

# ---- Drawing

proc setMarks(d: var Drawing; s: Strided; o: DrawOptions) =
  ## Which items are marked, in the array and in the memory.
  let total = size(s.shape)
  let m = count(s.memory)
  var wanted = o.mark
  if o.sel >= 0: wanted.add o.sel
  if wanted.len == 0: return
  d.marked = newSeq[bool](total)
  d.markedAt = newSeq[bool](m)
  for ordinal in wanted:
    if ordinal < 0 or ordinal >= total: continue
    d.marked[ordinal] = true
    var index = newSeq[int](s.shape.len)
    var rest = ordinal
    var k = s.shape.len - 1
    while k >= 0:
      index[k] = rest mod s.shape[k]
      rest = rest div s.shape[k]
      k = k - 1
    let at = position(s, index)
    if at >= 0 and at < m: d.markedAt[at] = true

proc headerText(s: Strided): string =
  result = "shape " & tupleText(s.shape) & " of " & name(s.memory.dtype)
  if s.backend.len > 0: result.add " on " & s.backend

proc draw*(s: Strided; options: DrawOptions): string =
  ## An array as SVG text. `draw(a)` is the array as its shape says, a tile for each item,
  ## under a line with its shape, its dtype and its backend. The other parts are asked for:
  ## `memory = true` draws over it the memory the array reads, with the strides as jumps;
  ## `notes = true` writes under it which axis went where; `mark` marks items (`itemsReadBy`
  ## lists the ones a view reads); `edge = 3` draws a long axis as three steps at each end;
  ## `header = false`, `arrows = false` and `numbers = false` leave a part out; `style = false`
  ## is for a page that has the colours (`drawCss`). The rarer options are fields of
  ## `drawOptions`, given whole: `draw(a, options)`.
  ##
  ## ```nim
  ## import nimarray/draw
  ## let a = reshape(asarray(@[1, 2, 3, 4, 5, 6]), @[2, 3])
  ## let plain = draw(a)
  ## let whole = draw(matrixTranspose(a), memory = true, notes = true)
  ## echo plain[0 ..< 15], " ... ", whole.len > plain.len
  ## ```
  ## ```text
  ## <svg class="arr ... true
  ## ```
  var d = Drawing(parts: "", height: 0, musts: @[], marked: @[], markedAt: @[])
  var notes: seq[string] = @[]
  var lo = 0.0
  var hi = 0.0
  range(s, options, lo, hi)
  setMarks(d, s, options)
  let withMemory = options.memory and s.viewed
  if withMemory:
    drawMemory(d, s, options, lo, hi, notes)
    d.height += 8
  if options.header:
    d.text(margin, d.height + 11, headerText(s))
    d.height += 16
  discard drawGrid(d, s, options, lo, hi, margin, drawingWidth - 2 * margin, not withMemory and not options.header, notes)
  if options.memory and not s.viewed:
    d.musts.add "this backend does not say how it keeps its numbers: no memory is drawn"
  var words: seq[string] = @[]
  if options.notes: words = notes
  for must in d.musts: words.add must
  addLines(words, options.legend)
  if words.len > 0: writeNotes(d, words)
  d.height += 6
  result = finish(d, options, "An array of shape " & tupleText(s.shape) &
    (if withMemory: " and the memory it reads" else: ""))

proc draw*(a: Array; options: DrawOptions): string {.canFail.} =
  result = draw(strided(a), options)

proc draw*(a: Array; memory = false; header = true; notes = false; arrows = true; numbers = true; edge = 0;
           mark: seq[int] = @[]; legend = ""; style = true): string {.canFail.} =
  result = draw(strided(a), drawOptions(memory = memory, header = header, notes = notes, arrows = arrows,
    numbers = numbers, edge = edge, mark = mark, legend = legend, style = style))

proc itemsReadBy*(a, view: Array): seq[int] {.canFail.} =
  ## The items of `a`, counted in reading order, that `view` reads too: for `mark`, to show
  ## in a drawing of an array which part of it a view is. Fails when the two do not share
  ## their memory.
  ##
  ## ```nim
  ## import nimarray/draw
  ## let a = reshape(asarray(@[1, 2, 3, 4, 5, 6]), @[2, 3])
  ## let column = slice(a, 1, 1, 2)
  ## echo itemsReadBy(a, column), " ", draw(a, mark = itemsReadBy(a, column)).len > 0
  ## ```
  ## ```text
  ## @[1, 4] true
  ## ```
  result = @[]
  if not sharesMemory(a, view):
    fail("itemsReadBy: the second array is not a view of the first")
  let whole = strided(a)
  let used = reads(strided(view))
  var index = newSeq[int](whole.shape.len)
  for ordinal in 0 ..< size(whole.shape):
    let at = position(whole, index)
    if at >= 0 and at < used.len and used[at]: result.add ordinal
    var k = whole.shape.len - 1
    while k >= 0:
      index[k] = index[k] + 1
      if index[k] < whole.shape[k]: break
      index[k] = 0
      k = k - 1

proc findFrom(s, sub: string; start: int): int =
  result = -1
  var i = start
  while i + sub.len <= s.len:
    var same = true
    for k in 0 ..< sub.len:
      if s[i + k] != sub[k]:
        same = false
        break
    if same: return i
    i = i + 1

proc withoutStyle*(svg: string): string =
  ## A drawing without the colours it carries, for a page that has them (`drawCss`): what
  ## `style = false` would have drawn. A page that shows the code of its drawings uses it, so
  ## that the code can be the plain `draw(a)`.
  ##
  ## ```nim
  ## import nimarray/draw
  ## let a = asarray(@[1, 2, 3])
  ## echo withoutStyle(draw(a)) == draw(a, style = false)
  ## ```
  ## ```text
  ## true
  ## ```
  let first = findFrom(svg, "<style>", 0)
  let paper = if first >= 0: findFrom(svg, "<rect class=\"paper\"", first) else: -1
  let last = if paper >= 0: findFrom(svg, "/>", paper) else: -1
  if last < 0: return svg
  result = ""
  let alone = findFrom(svg, " alone\"", 0)
  for k in 0 ..< first:
    if alone >= 0 and k >= alone and k < alone + 6: continue
    result.add svg[k]
  for k in last + 2 ..< svg.len: result.add svg[k]

proc drawBeside*(arrays: seq[Strided]; between: seq[string]; options: DrawOptions): string =
  ## Arrays on one line, with a sign between each two: `a + b = c`. Each is drawn as its shape
  ## says, without its memory, all shaded on one scale, so a broadcast shows as ghosts.
  ##
  ## ```nim
  ## import nimarray/draw
  ## let column = reshape(asarray(@[0, 10, 20]), @[3, 1])
  ## let row = asarray(@[1, 2, 3])
  ## let sum = column + row
  ## let svg = drawBeside(@[strided(broadcastTo(column, @[3, 3])), strided(broadcastTo(row, @[3, 3])),
  ##                        strided(sum)], @["+", "="], drawOptions())
  ## echo svg[0 ..< 15], " ... ", svg.len > 2000
  ## ```
  ## ```text
  ## <svg class="arr ... true
  ## ```
  var d = Drawing(parts: "", height: 0, musts: @[], marked: @[], markedAt: @[])
  var notes: seq[string] = @[]
  var lo = options.lo
  var hi = options.hi
  if hi <= lo:
    # one scale for all: the widest range of any of them
    for k in 0 ..< arrays.len:
      var l = 0.0
      var h = 0.0
      range(arrays[k], options, l, h)
      if k == 0 or l < lo: lo = l
      if k == 0 or h > hi: hi = h
  var o = options
  o.sel = -1
  o.mark = @[]
  var x = margin
  var bottom = 0
  let each = if arrays.len > 0: (drawingWidth - 2 * margin - 22 * (arrays.len - 1)) div arrays.len else: 0
  for k in 0 ..< arrays.len:
    d.height = 0
    var own: seq[string] = @[]
    if k > 0:
      let rows = if arrays[k].shape.len >= 2: arrays[k].shape[arrays[k].shape.len - 2] else: 1
      d.text(x + 8, 16 + pitch * rows div 2 + 6, (if k - 1 < between.len: between[k - 1] else: ""), "sign", "middle")
      x += 16
    x += drawGrid(d, arrays[k], o, lo, hi, x, each, false, own) + 6
    bottom = max(bottom, d.height)
    for note in own:
      var seen = false
      for old in notes:
        if old == note: seen = true
      if not seen: notes.add note
  d.height = bottom
  var words: seq[string] = @[]
  if options.notes: words = notes
  for must in d.musts:
    var seen = false
    for old in words:
      if old == must: seen = true
    if not seen: words.add must
  addLines(words, options.legend)
  if words.len > 0: writeNotes(d, words, max(x, 200))
  d.height += 6
  result = finish(d, options, "Arrays side by side", max(x, 200))

# ---- Text

proc padded(s: string; w: int): string =
  result = ""
  for k in s.len ..< w: result.add " "
  result.add s

proc textSteps(n, fit: int): seq[int] =
  ## The steps of an axis that a text drawing writes: all, or the head and the tail, leaving
  ## one place for the dots.
  if n <= fit: result = headAndTail(n, n)
  else: result = chosen(drawOptions(), -1, n, max(1, fit - 1))

proc drawText*(s: Strided; memory = false): string =
  ## An array as plain text, for a terminal: a line with its shape, its dtype and its
  ## backend, then the array. With `memory = true`, first the memory in one row with a `^`
  ## under each item the array reads, and the strides and the start. Of a row or a column too
  ## long to fit, the head and the tail are written, with `...` between them.
  ##
  ## ```nim
  ## import nimarray/draw
  ## let a = reshape(asarray(@[1, 2, 3, 4, 5, 6, 7, 8]), @[2, 4])
  ## echo drawText(a)
  ## echo drawText(slice(a, 1, step = 2), memory = true)
  ## ```
  ## ```text
  ## shape (2, 4) of int64 on cpu
  ##   1  2  3  4
  ##   5  6  7  8
  ## memory: 8 items (^ marks the ones the array reads)
  ##   1  2  3  4  5  6  7  8
  ##   ^     ^     ^     ^
  ## strides (4, 2), starts at item 0
  ## shape (2, 2) of int64 on cpu
  ##   1  3
  ##   5  7
  ## ```
  result = ""
  let m = count(s.memory)
  let n = s.shape.len
  var w = 1
  for k in 0 ..< m: w = max(w, label(s.memory, k).len)
  w = w + 2
  let fit = max(1, 78 div w)
  if memory and s.viewed:
    let used = reads(s)
    result.add "memory: " & $m & (if m == 1: " item" else: " items") & " (^ marks the ones the array reads)\n"
    var marks = ""
    let ms = textSteps(m, fit)
    for j in 0 ..< ms.len:
      if j > 0 and ms[j] != ms[j - 1] + 1:
        result.add padded("...", w)
        marks.add padded("", w)
      result.add padded(label(s.memory, ms[j]), w)
      marks.add padded((if used[ms[j]]: "^" else: ""), w)
    while marks.len > 0 and marks[marks.len - 1] == ' ': marks.setLen(marks.len - 1)
    result.add "\n" & marks & "\n"
    result.add "strides " & tupleText(s.strides) & ", starts at item " & $s.offset & "\n"
  result.add headerText(s) & "\n"
  # the array: a grid for each step of the axes before the last two
  let cols = if n >= 1: s.shape[n - 1] else: 1
  let rows = if n >= 2: s.shape[n - 2] else: 1
  var outer = 1
  for k in 0 ..< n - 2: outer = outer * s.shape[k]
  let cs = textSteps(cols, fit)
  let rs = textSteps(rows, 20)
  var index = newSeq[int](n)
  var lines = 0
  for b in 0 ..< outer:
    if lines >= 40:
      result.add "...\n"
      break
    if n > 2:
      var where = ""
      for k in 0 ..< n - 2:
        if k > 0: where.add ", "
        where.add "axis " & $k & ": " & $index[k]
      result.add where & "\n"
      lines = lines + 1
    for jr in 0 ..< rs.len:
      if jr > 0 and rs[jr] != rs[jr - 1] + 1:
        result.add padded("...", w) & "\n"
        lines = lines + 1
      if n >= 2: index[n - 2] = rs[jr]
      for jc in 0 ..< cs.len:
        if jc > 0 and cs[jc] != cs[jc - 1] + 1: result.add padded("...", w)
        if n >= 1: index[n - 1] = cs[jc]
        let p = position(s, index)
        result.add padded((if p >= 0 and p < m: label(s.memory, p) else: "?"), w)
      result.add "\n"
      lines = lines + 1
    var k = n - 3
    while k >= 0:
      index[k] = index[k] + 1
      if index[k] < s.shape[k]: break
      index[k] = 0
      k = k - 1
  if result.len > 0 and result[result.len - 1] == '\n': result.setLen(result.len - 1)

proc drawText*(a: Array; memory = false): string {.canFail.} =
  result = drawText(strided(a), memory)
