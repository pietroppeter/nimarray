## Counts the multiplications of an elimination by halves, and who does them: the recursion of src/nimarray/systems.nim (`eliminate`
## and `down`) walked without any numbers.
type Work* = object
  inProducts*, total*: float

const few = 16
const fromProduct = 20_000

proc product(w: var Work; rows, steps, cols: int) =
  let n = float(rows) * float(steps) * float(cols)
  w.total += n
  if n >= fromProduct: w.inProducts += n

proc down(w: var Work; n, m: int) =
  if n <= few: w.total += float(n * (n - 1) div 2 * m)
  else:
    let h = n div 2
    down(w, h, m)
    product(w, n - h, h, m)
    down(w, n - h, m)

proc eliminate(w: var Work; n, first, width: int) =
  if width <= few:
    for c in first ..< first + width: w.total += float((n - c - 1) * (first + width - c))
  else:
    let h = width div 2
    eliminate(w, n, first, h)
    down(w, h, width - h)
    product(w, n - first - h, h, width - h)
    eliminate(w, n, first + h, width - h)

proc workOf*(n: int): Work =
  ## The multiplications that make a table of `n` rows two triangles.
  eliminate(result, n, 0, n)
