## The arrays of the post *Why so many dimensions?*, all made here, by hand and by rule: a
## ladybird on a leaf as a grey picture, a colour picture, a sprite with alpha, a clip and a
## batch of clips; and the temperatures of an invented valley through a day, at three heights.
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
  notebookDay* = [4, 9, 7, 2]
    ## the first day of the notebook of *Why arrays?*: degrees Celsius in the morning, at
    ## noon, in the evening and at night
  moments* = ["morning", "noon", "evening", "night"]
  heights* = ["the ground", "1 km up", "2 km up"]
  mapRows* = 5       ## north to south
  mapCols* = 6       ## west to east
  houseRow* = 2      ## where the notebook was kept
  houseCol* = 1

proc temperature*(moment, height, row, col: int): int =
  ## The temperature of an invented valley, in whole degrees Celsius. At the house, on the
  ## ground, it is the notebook's reading. It is six degrees colder for each kilometre up, a
  ## degree warmer for each step south, two degrees colder on the hill in the north-west, and
  ## the lake in the east warms and cools more slowly than the land around it.
  result = notebookDay[moment] - 6 * height + (row - houseRow)
  if height == 0:
    if row + col <= 1: result = result - 2                      # the hill
    if col >= 4: result = result + [1, -3, 0, 3][moment]        # the lake

proc weather*(): Toy =
  ## One day in the valley: shape (4, 3, 5, 6), moments by heights by rows by columns.
  var items: seq[int] = @[]
  for moment in 0 ..< moments.len:
    for height in 0 ..< heights.len:
      for row in 0 ..< mapRows:
        for col in 0 ..< mapCols:
          items.add temperature(moment, height, row, col)
  result = fromItems(@[moments.len, heights.len, mapRows, mapCols], items)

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
