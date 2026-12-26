## The figures to press of the post *Two drums that sound the same*, as HTML: the page calls these when it is built, for what is
## shown before a press, and app.nim after every press.
import std/[strutils, math]
import nimarray
import drums, pairs, strike, picture, surface

type
  Pair* = object
    ## Two drums that can be hit, and what was hit last on each.
    stage*: Stage
    names*: array[2, string]
    pitch*, waves*: Array
    shapes*: array[2, Array]
    hits*: array[2, int]          ## the point last hit on each drum
    strengths*, sounds*: array[2, Array]

proc strikeAt*(p: var Pair; which, point: int) {.raises: ArrayError.} =
  p.hits[which] = point
  p.strengths[which] = strengths(p.shapes[which], p.pitch, point)
  p.sounds[which] = hit(p.waves, p.strengths[which])

proc makePair(a, b: Drum; names: array[2, string]; first: array[2, int]): Pair {.raises: ArrayError.} =
  let (x, y) = (a.modes, b.modes)
  let pitch = pitches(x.eigenvalues)
  let quiet = zeros([1])
  result = Pair(stage: stage([a, b], 2), names: names, pitch: pitch, waves: waves(pitch), shapes: [x.shapes, y.shapes],
                hits: first, strengths: [quiet, quiet], sounds: [quiet, quiet])
  for k in 0 .. 1: result.strikeAt(k, first[k])

proc pairOf*(which: string): Pair {.raises: ArrayError.} =
  ## The pair of a figure: "drums" is the pair of 1992, "twins" the pair of 1994, hit where six triangles meet.
  if which == "drums":
    let (a, b) = (sevens(0, 8), sevens(1, 8))
    makePair(a, b, ["Drum A", "Drum B"], [a.points div 2, b.points div 3])
  else:
    let (c, d) = (twins(0, 3), twins(1, 3))
    makePair(c, d, ["Drum C", "Drum D"], [c.pointAt(c.meeting), d.pointAt(d.meeting)])

proc nearest*(p: Pair; which: int; x, y: float): int {.raises: ArrayError.} =
  ## The point of a drum nearest to a place of the drawing.
  let s = p.stage.drums[which]
  let (i, j) = (toInts(s.drum.i), toInts(s.drum.j))
  var best = 1e18
  for n in 0 ..< i.len:
    let (a, b) = s.at(float(i[n]), float(j[n]))
    let far = (a - x) * (a - x) + (b - y) * (b - y)
    if far < best:
      best = far
      result = n

proc bars(p: Pair): string {.raises: ArrayError.} =
  ## The tones of the last hit on each drum: the first drum's upwards, the second's downwards, at the same pitches.
  let pitch = toFloats(p.pitch)
  let top = pitch[^1] * 1.03
  func x(hertz: float): float = 26 + 306 * hertz / top
  const middle = 60.0
  result = "<svg class=\"drum\" viewBox=\"0 0 340 140\" role=\"img\" aria-label=\"The tones of the two hits: the same pitches, each as loud as its hit made it\">"
  for k in 0 .. 1:
    let s = toFloats(p.strengths[k] / max(p.strengths[k]))
    var path = ""
    for n, v in s:
      let tall = sqrt(v) * 48
      if tall >= 0.2: path.add "M" & d1(x(pitch[n]) - 1.5) & " " & d1(middle) & "h3v" & d1(if k == 0: -tall else: tall) & "h-3z"
    result.add "<path class=\"drum-bar\" d=\"" & path & "\"/>" & label(12, (if k == 0: middle - 20 else: middle + 28), p.names[k][^1 .. ^1])
  result.add "<path class=\"drum-axis\" d=\"M26 " & d1(middle) & "H334\"/>"
  var hertz = 200
  while float(hertz) < top:
    result.add "<path class=\"drum-axis\" d=\"M" & d1(x(float(hertz))) & " 112v5\"/>" & label(x(float(hertz)), 128, $hertz, "drum-small")
    hertz += 200
  result.add label(170, 139, "pitch, in hertz", "drum-small") & "</svg>"

func button(words, attrs: string; on = false): string =
  "<button type=\"button\" " & attrs & (if on: " class=\"app-on\"" else: "") & ">" & words & "</button>"

proc hitPanel*(p: Pair; twins: bool): string {.raises: ArrayError.} =
  var inside = ""
  for k, s in p.stage.drums:
    let (i, j) = (toInts(s.drum.i)[p.hits[k]], toInts(s.drum.j)[p.hits[k]])
    let (x, y) = s.at(float(i), float(j))
    inside.add p.stage.title(k, p.names[k]) & "<g class=\"drum-hit\" data-drum=\"" & $k & "\">" & s.tiles &
      "<rect class=\"drum-mark\" x=\"" & d1(x - 6) & "\" y=\"" & d1(y - 6) & "\" width=\"12\" height=\"12\" rx=\"2\"/></g>"
  result = "<div class=\"app-drawing\">" & p.stage.whole(inside, "The two drums; press one to hit it") & "</div><div class=\"app-buttons\">" &
    button("▶ hit " & p.names[0][^1 .. ^1], "data-again=\"0\"") & button("▶ hit " & p.names[1][^1 .. ^1], "data-again=\"1\"")
  if twins: result.add button("back to the marked spots", "data-back=\"1\"")
  let apart = toFloat(max(abs(p.sounds[0] - p.sounds[1])))
  result.add "</div><div class=\"app-drawing\">" & p.bars & "</div><p class=\"app-note\">" & (
    if apart < 1e-9: "The two sounds are the <b>same</b>, sample by sample."
    else: "The same pitches, each louder or softer. At its worst moment one sound is <b>" & $int(round(100 * apart / 0.8)) & "%</b> of a full swing from the other.") & "</p>"

proc membranePanel*(t: Tuned; terms: int): string {.raises: ArrayError.} =
  result = "<div class=\"app-buttons\">"
  for n in [1, 2, 3, 4, allTerms]:
    result.add button($n & (if n == 1: " wave" else: " waves"), "data-terms=\"" & $n & "\"", n == terms)
  result.add "</div><div class=\"app-drawing\">" & surface(t, terms) & "</div><p class=\"app-note\">" & (case terms
    of 1: "One wave. It is still along the two sides of the inner corner, and nowhere else."
    of 2: "Two waves: the shape of the logo. The outer edge waves in the air."
    of 3: "Three waves, and the outer edge comes down."
    of 4: "Four waves. What is left at the edge is too small to see."
    else: "Eight waves: the edge is still, and this is the lowest mode of the L.") & "</p>"
