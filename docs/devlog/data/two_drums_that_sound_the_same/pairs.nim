## The two pairs of drums of the post, as folds of one triangle. The lists of pairs are those of the pairs 7_3 and 21_1 in Buser, Conway,
## Doyle and Semmler (1994) and in the review by Giraud and Thas (2010).
import nimarray
import drums

const sevenFolds*: array[2, Folds] = [
  [@[[2, 5], [4, 6]], @[[1, 5], [3, 4]], @[[0, 4], [1, 6]]],      # drum A: long side, short side, the other short side
  [@[[0, 3], [2, 4]], @[[0, 6], [1, 4]], @[[0, 2], [1, 5]]]]      # drum B

const
  lastFolds = @[[1, 8], [2, 16], [4, 11], [5, 19], [7, 14], [10, 17], [13, 20]]
  manyFolds*: array[2, Folds] = [
    [@[[2, 7], [3, 11], [5, 12], [8, 18], [13, 14], [15, 17], [16, 20]],
     @[[0, 17], [3, 8], [4, 12], [6, 13], [9, 19], [14, 15], [16, 18]], lastFolds],
    [@[[0, 1], [4, 17], [7, 12], [9, 16], [10, 20], [11, 13], [15, 19]],
     @[[0, 20], [3, 16], [6, 11], [8, 15], [9, 19], [10, 12], [14, 18]], lastFolds]]

proc sevens*(which, steps: int; backend = defaultBackend): Drum {.raises: ArrayError.} =
  ## A drum of Gordon, Webb and Wolpert: seven halves of a square. The short sides of the triangle are 2 long, and `steps`
  ## steps of the grid.
  if steps mod 2 == 1: fail("sevens: an even number of steps")
  drum(squares, [spot(0, 0), spot(steps, 0), spot(0, steps)], sevenFolds[which], 7, steps div 2, backend)

proc twins*(which, steps: int; backend = defaultBackend): Drum {.raises: ArrayError.} =
  ## A drum of Buser, Conway, Doyle and Semmler: 21 halves of a triangle with equal sides. The shortest side is 1 long, and `steps` steps
  ## of the grid.
  drum(leaning, [spot(0, 0), spot(steps, 0), spot(-steps, 2 * steps)], manyFolds[which], 21, steps, backend)

proc meeting*(d: Drum): Spot {.raises: ArrayError.} =
  ## The place inside a drum of `twins` where six triangles meet.
  for t in d.triangles:
    for c in t:
      var here = 0
      for u in d.triangles:
        for v in u:
          if v.i == c.i and v.j == c.j: here = here + 1
      if here == 6 and toBool(any(d.i == c.i and d.j == c.j)): return c
  fail("no six triangles meet inside")
