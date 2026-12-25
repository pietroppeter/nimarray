## The Mandelbrot set with a complex array: `turns` of the post *A Mandelbrot set, broadcast*, which
## had to carry a real array for each part, written again with one array. Beside it `living`, which
## computes only the points that have not left, with a mask between the brackets.
import nimarray

proc plane*(rows, columns: int): Array {.raises: ArrayError.} =
  ## The points of the picture: the real part grows along a row, the imaginary part up a column.
  let x = linspace(-2.2, 1.0, columns)
  let tall = 3.2 / float(columns - 1) * float(rows - 1) / 2.0
  let y = linspace(tall, -tall, rows)
  result = complex(x, y[_, newaxis])

proc turns*(c: Array; limit: int): Array {.raises: ArrayError.} =
  ## For every point c, how many of the first `limit` turns of z = z * z + c leave z within 2 of 0.
  var z = zerosLike(c)
  result = zeros(shape(c), dtInt64)
  for turn in 1 .. limit:
    z = z * z + c
    result += abs(z) <= 2.0

proc living*(plane: Array; limit: int): Array {.raises: ArrayError.} =
  ## The same counts, computing at each turn only the points that have not left.
  var c = reshape(plane, @[-1])
  var place = arange(size(c))
  var z = zerosLike(c)
  let count = full(shape(c), limit)
  for turn in 0 ..< limit:
    if size(z) == 0: break
    z = z * z + c
    let near = abs(z) <= 2.0
    count[place[not near]] = turn
    (z, c, place) = (z[near], c[near], place[near])
  result = reshape(count, shape(plane))
