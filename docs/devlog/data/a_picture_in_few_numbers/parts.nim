## A picture as a sum of simple ones: the code of the post *A picture in few numbers*.
import nimarray

type Parts* = object
  ## A picture taken apart. Part `k` is a column of numbers times a row of numbers.
  columns*: Array       ## one column a part, with its weight in it
  rows*: Array          ## one row a part, of length one
  weights*: Array       ## the singular values, the largest first

proc takeApart*(picture: Array): Parts {.raises: ArrayError.} =
  let d = svd(picture, fullMatrices = false)
  Parts(columns: d.U * d.S, rows: d.Vh, weights: d.S)

proc count*(p: Parts): int {.raises: ArrayError.} = p.weights.shape[0]

proc part*(p: Parts; k: int): Array {.raises: ArrayError.} =
  ## Simple picture number `k`, from 0: a column times a row.
  outer(p.columns[_, k], p.rows[k])

proc first*(p: Parts; k: int): Array {.raises: ArrayError.} =
  ## The sum of the first `k` simple pictures.
  p.columns[_, 0 ..< k] ∙ p.rows[0 ..< k]

proc off*(a, b: Array): float {.raises: ArrayError.} =
  ## How far two pictures are from each other, in greys of 256: the root of the mean square.
  toFloat(sqrt(mean((a - b) ^ 2))) * 255.0

proc offAfter*(p: Parts; k: int): float {.raises: ArrayError.} =
  ## The same distance for the first `k` parts, from the weights of the parts left out, without making a picture.
  let pixels = p.columns.shape[0] * p.rows.shape[1]
  toFloat(sqrt(sum(p.weights[k .. _] ^ 2) / float(pixels))) * 255.0

proc enough*(p: Parts; greys: float): int {.raises: ArrayError.} =
  ## How many parts it takes to come within so many greys.
  result = 0
  while result < p.count and p.offAfter(result) > greys: inc result

proc simplest*(picture: Array; rounds: int): tuple[column, row: Array] {.raises: ArrayError.} =
  ## The one column times one row that comes closest to a picture, found without `svd`: the best column for a row, then the
  ## best row for that column, again and again.
  var row = ones([picture.shape[1]])
  var column = zeros([picture.shape[0]])
  for round in 1 .. rounds:
    column = (picture ∙ row) / vecdot(row, row)
    row = (picture.T ∙ column) / vecdot(column, column)
  (column, row)
