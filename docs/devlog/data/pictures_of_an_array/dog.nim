## A second mosaic: a dog of 1024 tiles, as an array of shape (32, 32). It is drawn coarse,
## 16 by 16, every tile doubled both ways, and then a few single tiles are changed, so that
## neighbours are alike but not always equal, as in a photograph. It is there to be cut.
import toy

const coarse = [
  "................",
  ".pp..........pp.",
  ".ppp........ppp.",
  ".pppyyyyyyyyppp.",
  ".ppyyyyyyyyyypp.",
  ".ppyyeeyyeeyypp.",
  ".ppyyeeyyeeyypp.",
  "..pyyyyyyyyyyp..",
  "...yyy....yyy...",
  "...yy..ee..yy...",
  "...yy......yy...",
  "....y..pp..y....",
  ".....y.pp.y.....",
  "....bbbbbbbb....",
  "...yyyyggyyyy...",
  "..yyyyyyyyyyyy.."]

const details = [   # single tiles: (row, column, colour)
  (10, 10, 0), (10, 18, 0),     # a light in each eye
  (18, 14, 0),                  # and on the nose
  (17, 7, 3), (19, 6, 3), (17, 24, 3), (19, 25, 3),   # whiskers' roots
  (6, 13, 1), (7, 18, 1), (5, 16, 1),                 # a tuft between the ears
  (28, 16, 2)]                  # the tag of the collar catches the light

proc dog*(): Toy =
  ## The mosaic, 32 rows of 32 tiles: 0 background and muzzle, 1 ears and tongue, 2 coat,
  ## 3 eyes and nose, 4 the tag, 5 the collar.
  var items: seq[int] = @[]
  for row in coarse:
    assert row.len == 16
    for twice in 0 .. 1:
      for c in row:
        let colour = case c
          of 'p': 1
          of 'y': 2
          of 'e': 3
          of 'g': 4
          of 'b': 5
          else: 0
        items.add colour
        items.add colour
  for d in details:
    items[d[0] * 32 + d[1]] = d[2]
  result = Toy(buffer: Buffer(items: items), shape: @[32, 32], strides: @[32, 1], offset: 0)
