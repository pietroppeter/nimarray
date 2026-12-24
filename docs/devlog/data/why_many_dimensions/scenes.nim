## The arrays of the post *Why so many dimensions?*, all made here, by hand and by rule: a
## ladybird on a leaf as a grey picture, a colour picture, a sprite with alpha, a clip and a
## batch of clips; and the air of a room with a heater and a window, as it warms.
## Every item is the thing itself: a brightness from 0 to 255, or degrees Celsius.
import nd

# ------------------------------------------------------------------------------ the ladybird
const
  pictureRows* = 10
  pictureCols* = 12
  frames* = 8
  red* = [215, 40, 35]      ## the ladybird's back
  black* = [25, 22, 24]     ## its spots and its head
  dew* = [205, 232, 238]    ## a drop of dew on the leaf

const sprite = [   # R the red back, k a black spot, h the head, . nothing: the leaf shows
  ".RRR.",
  "RkRRh",
  "RRRkh",
  "RkRRh",
  ".RRR."]

proc leafAt(row, col: int): array[3, int] =
  ## The leaf under the ladybird: green, a little uneven, with a darker vein along row 8.
  if row == 1 and col == 9: return dew
  if row == 8: return [38, 104 + 2 * (col mod 3), 44]
  let uneven = (row * 5 + col * 3) mod 4
  result = [50 + 3 * uneven, 136 + 2 * uneven, 56 + uneven]

proc leaf*(): Toy =
  ## The leaf alone: shape (10, 12, 3), rows by columns by colours (red, green, blue).
  var items: seq[int] = @[]
  for row in 0 ..< pictureRows:
    for col in 0 ..< pictureCols:
      for v in leafAt(row, col): items.add v
  result = fromItems(@[pictureRows, pictureCols, 3], items)

proc ladybird*(): Toy =
  ## The ladybird alone, a sprite of shape (5, 5, 4): red, green, blue and alpha. Alpha is
  ## 255 where there is ladybird and 0 where there is none, so the colour there does not matter.
  var items: seq[int] = @[]
  for line in sprite:
    for c in line:
      case c
      of 'R': items.add red[0]; items.add red[1]; items.add red[2]; items.add 255
      of 'k', 'h': items.add black[0]; items.add black[1]; items.add black[2]; items.add 255
      else: items.add 0; items.add 0; items.add 0; items.add 0
  result = fromItems(@[sprite.len, sprite[0].len, 4], items)

proc over*(top, back: Toy; row, col: int): Toy =
  ## `top`, a picture with alpha, laid over `back` with its corner at (row, col). Each colour
  ## of each pixel is mixed by the alpha of `top`: all of `top` at 255, all of `back` at 0.
  ## A new picture: `back` is not changed.
  result = back.copy
  for r in 0 ..< top.shape[0]:
    for c in 0 ..< top.shape[1]:
      if row + r < 0 or row + r >= back.shape[0] or col + c < 0 or col + c >= back.shape[1]: continue
      let alpha = top.at(@[r, c, 3])
      for k in 0 .. 2:
        let mixed = (top.at(@[r, c, k]) * alpha + back.at(@[row + r, col + c, k]) * (255 - alpha)) div 255
        result.put(@[row + r, col + c, k], mixed)

proc picture*(): Toy =
  ## The colour picture: the ladybird on the leaf. Shape (10, 12, 3).
  ladybird().over(leaf(), 3, 3)

proc grey*(colour: Toy): Toy =
  ## A grey picture from a colour one: the mean of the three colours of each pixel, which
  ## folds the last axis away. Shape (rows, columns).
  colour.meanAxis(colour.shape.len - 1)

proc clip*(row = 3): Toy =
  ## Eight pictures, one after the other: the ladybird walks one column to the right in each.
  ## Shape (8, 10, 12, 3): frames by rows by columns by colours.
  var parts: seq[Toy] = @[]
  for frame in 0 ..< frames:
    parts.add ladybird().over(leaf(), row, frame)
  result = stack(parts)

proc batch*(): Toy =
  ## Four clips in one array, shape (4, 8, 10, 12, 3): the ladybird on three different rows,
  ## and the first clip once more, played backwards.
  let first = clip(3)
  result = stack(@[first, clip(0), clip(5), first.slice(0, step = -1)])

# ------------------------------------------------------------------------------- the weather
const
  moments* = ["at the start", "after 4 steps", "after 16 steps", "after 64 steps"]
  momentSteps = [0, 4, 16, 64]
  slices* = ["by the window", "mid room", "far side"]
  heights* = ["ceiling", "high", "middle", "low", "floor"]
  across* = 8           ## places from the heater's wall, 0, to the window's wall, 7
  coldRoom* = 12        ## degrees Celsius everywhere before the heater is turned on
  heater* = 30          ## the air at the heater, on the floor by the left wall
  window* = 2           ## the air at the window, high on the right wall, in the first slice

type Air = object
  ## The air of a room in hundredths of a degree, so that whole numbers are enough:
  ## slices by heights by places across, in one row.
  hundredths: seq[int]

proc where(slice, height, place: int): int =
  ## Where a point of the room is in the row. A point outside the room is the nearest one
  ## inside: a wall gives back what it gets.
  let s = max(0, min(slices.len - 1, slice))
  let h = max(0, min(heights.len - 1, height))
  let p = max(0, min(across - 1, place))
  result = (s * heights.len + h) * across + p

proc hold(air: var Air) =
  ## What does not change: the heater is hot in every slice, the window is cold in the first.
  for slice in 0 ..< slices.len: air.hundredths[where(slice, heights.len - 1, 0)] = heater * 100
  air.hundredths[where(0, 1, across - 1)] = window * 100
  air.hundredths[where(0, 2, across - 1)] = window * 100

proc step(air: Air): Air =
  ## One step of the rule, a toy and not physics. Warm air is lighter than cold air, so the
  ## air goes round: up the heater's wall, along the ceiling, down the window's wall and back
  ## along the floor. A point on that loop takes three quarters of the air that arrives from
  ## behind it. Then every point mixes a little with its six neighbours.
  let floor = heights.len - 1
  let wall = across - 1
  result = Air(hundredths: newSeq[int](air.hundredths.len))
  for slice in 0 ..< slices.len:
    for height in 0 ..< heights.len:
      for place in 0 ..< across:
        let here = air.hundredths[where(slice, height, place)]
        var behind = here
        if place == 0 and height < floor: behind = air.hundredths[where(slice, height + 1, place)]       # rising
        elif height == 0 and place > 0: behind = air.hundredths[where(slice, height, place - 1)]         # along the ceiling
        elif place == wall and height > 0: behind = air.hundredths[where(slice, height - 1, place)]      # sinking
        elif height == floor and place < wall: behind = air.hundredths[where(slice, height, place + 1)]  # along the floor
        let carried = (here + 3 * behind) div 4
        let around = air.hundredths[where(slice, height - 1, place)] + air.hundredths[where(slice, height + 1, place)] +
          air.hundredths[where(slice, height, place - 1)] + air.hundredths[where(slice, height, place + 1)] +
          air.hundredths[where(slice - 1, height, place)] + air.hundredths[where(slice + 1, height, place)]
        result.hundredths[where(slice, height, place)] = (10 * carried + around) div 16
  result.hold

proc room*(): Toy =
  ## The air of a room after the heater is turned on, in whole degrees Celsius: shape
  ## (4, 3, 5, 8), moments by slices by heights by places across. Height 0 is the ceiling,
  ## so that a drawing has the floor at the bottom.
  var air = Air(hundredths: newSeq[int](slices.len * heights.len * across))
  for i in 0 ..< air.hundredths.len: air.hundredths[i] = coldRoom * 100
  air.hold
  var items: seq[int] = @[]
  var done = 0
  for steps in momentSteps:
    while done < steps:
      air = air.step
      inc done
    for i in 0 ..< air.hundredths.len: items.add (air.hundredths[i] + 50) div 100
  result = fromItems(@[moments.len, slices.len, heights.len, across], items)

# --------------------------------------------------------------------------------- the sound
const
  rate* = 8000            ## samples in a second
  loudest* = 12000        ## of the 32767 a 16-bit sample can reach
  melody = [523, 659, 784, 1047, 1319, 1047, 784, 659]   ## left: eight short notes, in hertz
  drone = [262, 392]                                     ## right: two long ones
  shortNote = rate div 4
  longNote = rate

proc triangle(n, hertz: int): int =
  ## A triangle wave at sample `n`: the cone of the loudspeaker goes out and comes back in
  ## straight lines, `hertz` times a second. Whole numbers only, from -loudest to loudest.
  let p = (n * hertz) mod rate          # how far into one cycle, in steps of 1/rate
  let x = 4 * p
  var v = x                             # the first quarter: going out
  if x >= 3 * rate: v = x - 4 * rate    # the last quarter: coming back from the other side
  elif x >= rate: v = 2 * rate - x      # the middle: coming back and going through
  result = loudest * v div rate

proc fading(n, length: int): int =
  ## A note is loudest when it starts and fades to a fifth: 100 down to 20, in hundredths.
  100 - 80 * n div length

proc tune*(): Toy =
  ## Two seconds of sound of our own, shape (16000, 2): samples by channels. Channel 0 is the
  ## left loudspeaker, channel 1 the right one. An item says where the cone is at that moment.
  var items: seq[int] = @[]
  for n in 0 ..< 2 * rate:
    let left = triangle(n, melody[n div shortNote]) * fading(n mod shortNote, shortNote) div 100
    let right = triangle(n, drone[n div longNote]) * fading(n mod longNote, longNote) div 100
    items.add left
    items.add right
  result = fromItems(@[2 * rate, 2], items)
