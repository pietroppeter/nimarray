## The pasta cutter, as slices: a picture cut into strips one tile wide, the strips dealt into
## two piles, and the same again across. A pile is a view with a step of 2: nothing is copied.
import toy

type Piece* = object
  text*: string   ## how the piece is written in NumPy
  view*: Toy

proc cut*(picture: Toy; times: int): seq[Piece] =
  ## The piles after `times` passes through the cutter (0, 1 or 2), in the order they lie on
  ## the table: left to right, then top to bottom.
  result = @[]
  if times <= 0:
    result.add Piece(text: "dog", view: picture)
  elif times == 1:
    for first in 0 .. 1:   # strips along the columns: even ones to the left pile, odd to the right
      result.add Piece(text: "dog[:, " & $first & "::2]", view: picture.slice(1, first, none, 2))
  else:
    for top in 0 .. 1:     # then strips along the rows of both piles
      for first in 0 .. 1:
        result.add Piece(text: "dog[" & $top & "::2, " & $first & "::2]",
                         view: picture.slice(1, first, none, 2).slice(0, top, none, 2))
