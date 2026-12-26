## The pictures of the post *Name that tune*, as SVG text: stars, a star and its pairs, the votes, how often the song is right. They name no
## colour but the page's own, so they follow light and dark. The boards to press (app.nim) draw with them too.
import std/strutils
import nimarray
import shazam

const
  wide = 340.0
  left = 34.0
  right* = 334.0
  above = 16.0
  ratePer = 8000.0 / float(piece)            ## hertz from a row to the next
  columnsPer* = 8000.0 / float(hop)          ## columns a second

func n(x: float): string =
  result = formatFloat(x, ffDecimal, 1)
  if result.endsWith(".0"): result.setLen(result.len - 2)

func words(x, y: float; anchor, s: string; more = ""): string =
  "<text class=\"lab\" x=\"" & n(x) & "\" y=\"" & n(y) & "\" text-anchor=\"" & anchor & "\"" & more & ">" & s & "</text>"
func line(x1, y1, x2, y2: float; more = "stroke=\"currentColor\" stroke-opacity=\".14\""): string =
  "<line x1=\"" & n(x1) & "\" y1=\"" & n(y1) & "\" x2=\"" & n(x2) & "\" y2=\"" & n(y2) & "\" " & more & "/>"
func disc(x, y, r: float; more: string): string =
  "<circle cx=\"" & n(x) & "\" cy=\"" & n(y) & "\" r=\"" & n(r) & "\" " & more & "/>"
func svg(high: float; label, inside: string): string =
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & n(wide) & " " & n(high) & "\" width=\"" & n(wide) &
    "\" role=\"img\" aria-label=\"" & label & "\">" & inside & "</svg>"

const
  agrees = "fill=\"var(--primary)\""
  alone = "fill=\"none\" stroke=\"currentColor\" stroke-opacity=\".55\""

# ---- stars

type Sky* = object
  ## A sheet of time and pitch: `seconds` wide from `start`, up to `top` hertz, `tall` in the picture.
  start*, seconds*, top*, tall*: float

func skyX*(s: Sky; column: float): float = left + (column / columnsPer - s.start) / s.seconds * (right - left)
func skyY*(s: Sky; row: float): float = above + s.tall * (1.0 - row * ratePer / s.top)

func sheet(s: Sky): string =
  result = words(0, 10, "start", "hertz")
  for i in 0 .. 4:
    let y = above + s.tall * (1.0 - float(i) / 4.0)
    result.add words(left - 5, y + (if i == 0: 0.0 else: 4.0), "end", $int(s.top / 4.0 * float(i))) & line(left, y, right, y)
    let x = left + float(i) / 4.0 * (right - left)
    result.add line(x, above + s.tall, x, above + s.tall + 4, "stroke=\"currentColor\" stroke-opacity=\".5\"")
    result.add words(x, above + s.tall + 16, (if i == 0: "start" elif i == 4: "end" else: "middle"), n(s.start + s.seconds * float(i) / 4.0) & (if i == 4: " s" else: ""))

proc dots*(s: Sky; stars: Stars; same: seq[bool]): string {.raises: ArrayError.} =
  ## A disc for a star that agrees with the song, a ring for one that does not.
  let (t, p) = (toInts(stars.time), toInts(stars.pitch))
  for i in 0 ..< t.len:
    let (x, y) = (s.skyX(float(t[i]) + 2.0), s.skyY(float(p[i])))
    if y >= above and x <= right + 1 and x >= left:
      result.add disc(x, y, (if same[i]: 3.4 else: 2.4), (if same[i]: agrees else: alone))

func key(y: float; first, second: string): string =
  disc(left + 4, y - 4, 3.4, agrees) & words(left + 13, y, "start", first) & disc(left + 4, y + 11, 2.4, alone) & words(left + 13, y + 15, "start", second)

proc starSheet*(s: Sky; stars: Stars; same: seq[bool]; label, first, second: string; head = -1.0): string {.raises: ArrayError.} =
  ## `head`: a line at this column, where the listening is.
  let foot = above + s.tall
  svg(foot + 54, label, sheet(s) & dots(s, stars, same) &
    (if head >= 0: line(s.skyX(head), above, s.skyX(head), foot, "stroke=\"var(--primary)\" stroke-width=\"2\"") else: "") & key(foot + 34, first, second))

proc over*(spectrogram: string; stars: Stars; seconds, top: float; same: seq[bool]): string {.raises: ArrayError.} =
  ## A picture of the post *A sound as a picture*, with the stars on it. Its sheet has the same edges as ours.
  let s = Sky(start: 0.0, seconds: seconds, top: top, tall: 190.0)
  let (t, p) = (toInts(stars.time), toInts(stars.pitch))
  var rings = ""
  for i in 0 ..< t.len:
    let (x, y) = (s.skyX(float(t[i]) + 0.5), s.skyY(float(p[i])))
    if y >= above: rings.add disc(x, y, 4.0, (if same[i]: "fill=\"var(--primary)\" stroke=\"var(--paper)\" stroke-width=\"1.2\"" else: "fill=\"var(--paper)\" stroke=\"currentColor\" stroke-width=\"1.2\""))
  spectrogram.replace(" seconds</text>", " s</text>").replace("</svg>", rings & "</svg>")

# ---- a star and its pairs

proc zone*(s: Sky; stars: Stars; first: int; label: string): string {.raises: ArrayError.} =
  ## Star number `first`, the box where its partners are, and a line to each of them. One partner has its three numbers written out.
  let (t, p) = (toInts(stars.time), toInts(stars.pitch))
  let (x, y) = (s.skyX(float(t[first]) + 2.0), s.skyY(float(p[first])))
  let x2 = min(s.skyX(float(t[first] + farthest) + 2.0), right)
  let (top, foot) = (max(s.skyY(float(p[first] + widest)), above), min(s.skyY(float(p[first] - widest)), above + s.tall))
  var body = sheet(s)
  body.add "<rect x=\"" & n(x + 3) & "\" y=\"" & n(top) & "\" width=\"" & n(x2 - x - 3) & "\" height=\"" & n(foot - top) &
    "\" fill=\"var(--secondary)\" fill-opacity=\".1\" stroke=\"var(--secondary)\" stroke-dasharray=\"4 3\"/>"
  for i in 0 ..< t.len:
    if t[i] > t[first] and t[i] - t[first] <= farthest and abs(p[i] - p[first]) <= widest:
      body.add line(x, y, s.skyX(float(t[i]) + 2.0), s.skyY(float(p[i])), "stroke=\"var(--secondary)\" stroke-opacity=\".55\"")
  for i in 0 ..< t.len:
    let (a, b) = (s.skyX(float(t[i]) + 2.0), s.skyY(float(p[i])))
    if b >= above and a <= right: body.add disc(a, b, 2.4, "fill=\"currentColor\"")
  body.add disc(x, y, 5.0, agrees)
  let k = above + s.tall + 34
  body.add disc(left + 4, k - 4, 5.0, agrees) & words(left + 15, k, "start", "one star")
  body.add line(left + 78, k - 4, left + 98, k - 4, "stroke=\"var(--secondary)\"") & words(left + 103, k, "start", "its pairs, inside the dashed box")
  svg(k + 6, label, body)

# ---- the votes

proc ballotBox*(names: seq[string]; count: seq[int]; best: int; label: string): string =
  ## A bar for each song. `best` is the song that is named, or -1.
  var most = 10
  for c in count: most = max(most, c)
  var body = words(0, 10, "start", "pairs that agree on one place")
  for i, c in count:
    let y = 18.0 + 17.0 * float(i)
    let w = float(c) / float(most) * 170.0
    body.add words(122, y + 11, "end", names[i], (if i == best: " font-weight=\"700\"" else: ""))
    if c > 0:
      body.add "<rect x=\"128\" y=\"" & n(y + 2) & "\" width=\"" & n(max(w, 1.0)) & "\" height=\"11\" " &
        (if i == best: agrees else: "fill=\"currentColor\" fill-opacity=\".35\"") & "/>"
    body.add words(133 + w, y + 11, "start", $c)
  svg(22.0 + 17.0 * float(count.len), label, body)

type Ballots* = object
  name*: string
  at*: seq[int]                  ## the starting places voted for, in columns, one for each vote

proc placesPicture*(songs: seq[Ballots]; seconds: float; most: int; label: string): string =
  ## A panel for each song: how many pairs vote for each starting place in it.
  const high = 74.0
  var body = ""
  for i, s in songs:
    let foot = 24.0 + high + float(i) * (high + 44.0)
    var count = newSeq[int](int(seconds * columnsPer) + 1)
    for a in s.at:
      if a >= 0 and a < count.len: inc count[a]
    body.add words(0, foot - high - 8, "start", s.name) & line(left, foot, right, foot, "stroke=\"currentColor\" stroke-opacity=\".5\"")
    for g in [most div 2, most]:
      body.add words(left - 5, foot - high * float(g) / float(most) + 4, "end", $g) & line(left, foot - high * float(g) / float(most), right, foot - high * float(g) / float(most))
    for k, c in count:
      if c > 0:
        let x = left + float(k) / columnsPer / seconds * (right - left)
        body.add line(x, foot, x, foot - high * float(c) / float(most), "stroke=\"var(--" & (if i == 0: "primary" else: "secondary") & ")\" stroke-width=\"2\"")
    for q in 0 .. 4:
      let at = float(q) / 4.0
      body.add words(left + at * (right - left), foot + 14, (if q == 0: "start" elif q == 4: "end" else: "middle"), n(at * seconds) & (if q == 4: " s" else: ""))
  let foot = 24.0 + float(songs.len) * (high + 44.0) - 22.0
  body.add words(right, foot + 8, "end", "the place in the song, in seconds")
  svg(foot + 14, label, body)

# ---- how often it is right

type Curve* = object
  name*: string
  y*: seq[float]                 ## from 0 to 1
  at*: int                       ## the point where the name is written
  colour*: string                ## a token of the page
  dashed*: bool

proc curves*(x: seq[float]; all: seq[Curve]; label, across, up: string): string =
  const (tall, l) = (190.0, 34.0)
  let last = x[^1]
  func px(v: float): float = l + v / last * (right - l)
  func py(v: float): float = above + 6 + tall * (1.0 - v)
  var body = words(0, 10, "start", up)
  for i in 0 .. 4:
    let v = float(i) / 4.0
    body.add words(l - 5, py(v) + 4, "end", $int(v * 100) & "%") & line(l, py(v), right, py(v))
  for v in x:
    if v != 5.0 and v != 1.0 and v != 3.0: body.add words(px(v), py(0) + 15, (if v == last: "end" else: "middle"), n(v) & "×")
  body.add words(right, py(0) + 31, "end", across)
  for c in all:
    var points = ""
    for i, v in c.y: points.add n(px(x[i])) & "," & n(py(v)) & " "
    body.add "<polyline points=\"" & points.strip & "\" fill=\"none\" stroke=\"var(--" & c.colour & ")\" stroke-width=\"2.5\"" & (if c.dashed: " stroke-dasharray=\"5 4\"" else: "") & "/>"
  for c in all:
    body.add words(px(x[c.at]) + 6, py(c.y[c.at]) - 5, "start", c.name, " stroke=\"var(--paper)\" stroke-width=\"4\" paint-order=\"stroke\"")
  svg(py(0) + 38, label, body)

# ---- the seven pitches of a telephone

proc sevenBars*(strength: seq[float]; names: seq[string]; label: string): string =
  ## A bar for each pitch, the four of the rows and the three of the columns. The strongest of each group is marked.
  var body = ""
  var most = 0.4
  for v in strength: most = max(most, v)
  for (first, last, title) in [(0, 3, "rows"), (4, 6, "columns")]:
    var best = first
    for i in first .. last:
      if strength[i] > strength[best]: best = i
    let shift = if first == 0: 0.0 else: 22.0
    body.add words(float(first) * 44.0 + shift + 4, 10, "start", title)
    for i in first .. last:
      let x = float(i) * 44.0 + shift + 4
      let h = strength[i] / most * 60.0
      body.add "<rect x=\"" & n(x) & "\" y=\"" & n(80.0 - h) & "\" width=\"34\" height=\"" & n(max(h, 0.5)) & "\" " &
        (if i == best and strength[i] > 0: agrees else: "fill=\"currentColor\" fill-opacity=\".35\"") & "/>" & words(x + 17, 94, "middle", names[i])
  svg(100, label, body)
