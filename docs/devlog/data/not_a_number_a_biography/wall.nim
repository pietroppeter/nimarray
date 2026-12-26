## What one NaN does to a sort and to a search for the largest, when both only ever ask `a < b`. The figure *a wall in the
## sort* of the post *Not a number, a biography*: the reader moves the NaN. narry's own answers stand beside them.
## Used by the page and by app.nim.
import std/[assertions, strutils]
import narry
when defined(nimony): import std/syncio

const marbles* = @[5.0, 2, 7, 1, 6, 3, 8, 4]

proc sortedByLess*(v: seq[float]): seq[float] =
  ## The sort one learns first: each number moves left while it is smaller than its neighbour.
  result = v
  for i in 1 ..< result.len:
    let x = result[i]
    var k = i
    while k > 0 and x < result[k - 1]:
      result[k] = result[k - 1]
      dec k
    result[k] = x

proc largestByLess*(v: seq[float]): float =
  ## The largest, with one walk.
  result = v[0]
  for x in v:
    if result < x: result = x

proc listWith*(place: int): seq[float] =
  ## The numbers, with a NaN in one place, or none for a place that is not there.
  result = marbles
  if place in 0 ..< result.len: result[place] = NaN

func n(x: float): string = formatFloat(x, ffDecimal, 1)
func word(x: float): string = (if x != x: "NaN" else: $int(x))

func text(x, y: float; s: string; anchor = "start"; size = 12.0; fill = "var(--neutral-8)"; weight = 500): string =
  "<text x=\"" & n(x) & "\" y=\"" & n(y) & "\" text-anchor=\"" & anchor & "\" font-size=\"" & n(size) &
    "\" font-weight=\"" & $weight & "\" fill=\"" & fill & "\">" & s & "</text>"

func row(y: float; title: string; v: seq[float]; tap = false): string =
  ## A title and its tiles, 74 high.
  result = text(0, y + 13, title, size = 13.5, fill = "currentColor", weight = 600)
  for k, a in v:
    let left = float(k) * 41
    let odd = a != a
    result.add (if tap: "<g data-i=\"" & $k & "\">" else: "<g>") & "<rect x=\"" & n(left) & "\" y=\"" & n(y + 21) & "\" width=\"38\" height=\"40\" " &
      (if odd: "fill=\"var(--primary)\"" else: "fill=\"currentColor\" fill-opacity=\"" & formatFloat(0.04 + 0.03 * a, ffDecimal, 2) & "\"") & "/>" &
      text(left + 19, y + 46, word(a), "middle", (if odd: 12.5 else: 16), (if odd: "var(--paper)" else: "currentColor"), 600) & "</g>"

func verdict(y: float; words: string; good: bool): string =
  text(0, y + 3, (if good: "✓ " else: "✗ ") & words, size = 12.5, fill = (if good: "var(--success-text)" else: "var(--primary-text)"), weight = 600)

proc drawWall*(place: int): string {.raises: ArrayError.} =
  let v = listWith(place)
  let x = asarray(v)
  let byLess = sortedByLess(v)
  var numbers: seq[float] = @[]
  for a in byLess:
    if a == a: numbers.add a
  let apart = numbers != sortedByLess(numbers)
  let (walked, right) = (largestByLess(v), toFloat(max(x)))
  var parts = row(0, "The list: tap where the NaN goes", v, tap = true) & row(74, "Sorted by asking only “a &lt; b”", byLess) &
    verdict(148, (if apart: "sorted on each side of the NaN, and not across it" else: "in order"), not apart) &
    row(172, "Sorted by narry: NaN goes last", toFloats(sort(x))) & verdict(246, "in order", true)
  let y = 270.0
  parts.add text(0, y + 12, "The largest, by asking only “a &lt; b”: <tspan font-weight=\"700\">" & word(walked) & "</tspan>", size = 13.5, fill = "currentColor")
  parts.add text(0, y + 32, "The largest, by narry: <tspan font-weight=\"700\">" & word(right) & "</tspan>", size = 13.5, fill = "currentColor")
  "<svg font-family=\"var(--display)\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 326 " & n(y + 42) & "\" width=\"326\" role=\"img\" aria-label=\"" &
    "Eight tiles, one of them NaN, sorted by a simple sort and by narry\">" & parts & "</svg>"

when isMainModule:
  try:
    for place in 0 .. 7:
      let v = listWith(place)
      assert sortedByLess(v)[place] != sortedByLess(v)[place]          # the NaN never moves
      assert toFloats(sort(asarray(v)))[7] != toFloats(sort(asarray(v)))[7]
      assert (largestByLess(v) != largestByLess(v)) == (place == 0)
      assert drawWall(place).len > 0
    echo "wall: ok"
  except ArrayError as e: echo e.msg
