## Taking a part of an array with many axes, one choice for each axis: all of it, or one
## step. Used by the figures of the post *Why so many dimensions?* when the page is built and
## by app.nim in the browser, so the two cannot disagree.
import nd, draw, scenes

const all* = -1   ## the choice that keeps an axis whole, Python's `:`

type Scene* = object
  name*: string         ## how the array is called in the code that is shown
  a*: Toy
  axes*: seq[Axis]
  colour*: bool         ## the last axis holds the colours of a pixel
  lo*, hi*: int         ## the lowest and the highest item, for the shades
  legend*: string       ## what an item is, written under every drawing

proc part*(s: Scene; choice: seq[int]): Toy =
  ## The part that the choices leave: every axis with one step chosen is gone from the shape.
  ## A view: the picks go from the last axis to the first, so the axes before keep their place.
  result = s.a
  for axis in countdown(choice.len - 1, 0):
    if choice[axis] != all: result = result.pick(axis, choice[axis])

proc picture*(s: Scene; choice: seq[int]): Picture =
  ## The part, with what the drawing needs to know: the axes that are left, and how an item
  ## is shown.
  var axes: seq[Axis] = @[]
  for axis in 0 ..< choice.len:
    if choice[axis] == all: axes.add s.axes[axis]
  result = Picture(a: s.part(choice), axes: axes, look: lkShade, tint: -1, lo: s.lo, hi: s.hi, legend: s.legend, sel: -1)
  if s.colour:
    if choice[^1] == all: result.look = lkColour
    else:
      result.look = lkGrey
      result.tint = choice[^1]

proc codeText*(s: Scene; choice: seq[int]): string =
  ## The part as Python writes it: `clip[3, :, 5, :]`.
  result = s.name & "["
  for axis in 0 ..< choice.len:
    if axis > 0: result.add ", "
    result.add (if choice[axis] == all: ":" else: $choice[axis])
  result.add "]"

proc words*(s: Scene; choice: seq[int]): string =
  ## What was chosen and what is left, in a sentence.
  var chosen = ""
  var left = ""
  var count = 0
  for axis in 0 ..< choice.len:
    if choice[axis] == all:
      if left.len > 0: left.add ", "
      left.add s.axes[axis].name & " (" & $s.a.shape[axis] & ")"
      inc count
    else:
      if chosen.len > 0: chosen.add ", "
      chosen.add stepName(s.axes[axis], choice[axis])
  if chosen.len == 0: result = "Nothing is chosen: the whole array. "
  else: result = "Chosen: " & chosen & ". "
  if count == 0: result.add "No axis is left: one number."
  elif count == 1: result.add "One axis is left: " & left & "."
  else: result.add $count & " axes are left: " & left & "."

proc numbered(name, one: string): Axis = Axis(name: name, one: one, labels: @[])

proc clipScene*(): Scene =
  Scene(name: "clip", a: clip(), colour: true,
        axes: @[numbered("frames", "frame"), numbered("rows", "row"), numbered("columns", "column"),
                Axis(name: "colours", one: "colour", labels: @["red", "green", "blue"])])

proc roomScene*(): Scene =
  let air = room()
  var lo = air.buffer.items[0]
  var hi = lo
  for i in 0 ..< air.buffer.items.len:
    lo = min(lo, air.buffer.items[i])
    hi = max(hi, air.buffer.items[i])
  Scene(name: "room", a: air, colour: false, lo: lo, hi: hi,
        legend: "degrees Celsius: the stronger the blue, the warmer\nheater: bottom left. window: right wall, in the first slice",
        axes: @[Axis(name: "moments", one: "moment", labels: @moments),
                Axis(name: "slices", one: "slice", labels: @slices),
                Axis(name: "heights", one: "height", labels: @heights),
                numbered("places", "place")])

proc pictureAxes*(): seq[Axis] =
  @[numbered("rows", "row"), numbered("columns", "column"),
    Axis(name: "colours", one: "colour", labels: @["red", "green", "blue"])]
