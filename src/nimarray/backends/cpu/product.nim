## Internal: the loops of the matrix product.
import ../../dtypes, ../../ops, ../../kernels, ../../plain, ../../complexkernels, ../../shapes
import ../../compat/[failing, single, numbers, rows, wrapping]
import buffers, loops
include ../../compat/canfail

when not defined(js) and not defined(nimony):
  # C's `sqrt` must tell a global variable about a negative number, and an operation may stop the
  # program at a NaN: nobody asks for either here, and without them a C compiler takes several
  # square roots at a time. No value changes.
  {.localPassC: "-fno-math-errno -fno-trapping-math".}

const wideHere* = defined(amd64) and (defined(gcc) or defined(clang)) and not defined(js) and not defined(nimony) and
                 not defined(nimarrayPlainProduct)
  ## Whether the product of two tables can go in blocks with a kernel as wide as the processor (`wide.nim`).
when wideHere:
  import wide
  export wide.wideLanes, wide.setWideLanes

const wideFrom {.intdefine.} = 1728
  ## From this many multiplications on, a product of two tables goes in blocks (measured: the post A product as wide
  ## as the processor).

const fewColumns = (when defined(js): 16 else: 6)
  ## Up to this many columns on the right, a product keeps a sum for each item (`sumsOfRows`), if it has `enoughRows`.
  ## With more, a C compiler does better by taking the items of a row several at a time, which a browser's engine
  ## never does: there the sums win until the right side is too large to walk down its columns. Both are measured
  ## (the post A table times a vector).
const enoughRows = (when defined(js): 8 else: 4)

type
  MatPlan* = object
    ## A matrix product, laid out: where each matrix of the two stacks starts, the three
    ## lengths, and the step along the rows and the columns of each.
    xs*, ys*: seq[int]
    n*, k*, m*: int
    xr*, xc*, yr*, yc*: int

when not defined(nimony):
  {.push checks: off.}

template add(total, a, b: untyped) = total = plain(bAdd, total, plain(bMultiply, a, b))
  ## One product more in a running sum.

proc sumsOfRows[T: Plain](p: MatPlan; t: int; x, y, z: Row[T]; none: T) {.noinline.} =
  ## A table times a vector, or times a few columns: a sum for each row and column. A sum waits for its last
  ## addition before it takes the next, so a processor that could start several at a time has little to do with one:
  ## eight rows go together, each with a sum of its own, then four, then two. Where fewer rows are left than a loop
  ## takes, it reads the first of them again in their place and keeps one answer.
  let m = p.m
  # In a browser a dtype that is not `float64` takes its rows one at a time, as it did (see `rowsMultiplied`).
  const together = (when defined(js): T is float64 else: true)
  var r = 0
  while r < p.n:
    let left = (if together: p.n - r else: 1)
    let first = p.xs[t] + r * p.xr
    let row = (t * p.n + r) * m
    var c = 0
    if left >= 5:
      let d1 = p.xr
      let d2 = 2 * p.xr
      let d3 = 3 * p.xr
      let d4 = 4 * p.xr
      let d5 = (if left > 5: 5 * p.xr else: 0)
      let d6 = (if left > 6: 6 * p.xr else: 0)
      let d7 = (if left > 7: 7 * p.xr else: 0)
      while c < m:
        var i = first
        var j = p.ys[t] + c * p.yc
        var s0 = none
        var s1 = none
        var s2 = none
        var s3 = none
        var s4 = none
        var s5 = none
        var s6 = none
        var s7 = none
        var k = 0
        while k < p.k:
          let v = y[j]
          add(s0, x[i], v)
          add(s1, x[i + d1], v)
          add(s2, x[i + d2], v)
          add(s3, x[i + d3], v)
          add(s4, x[i + d4], v)
          add(s5, x[i + d5], v)
          add(s6, x[i + d6], v)
          add(s7, x[i + d7], v)
          i = i + p.xc
          j = j + p.yr
          k = k + 1
        z[row + c] = s0
        z[row + m + c] = s1
        z[row + 2 * m + c] = s2
        z[row + 3 * m + c] = s3
        z[row + 4 * m + c] = s4
        if left > 5: z[row + 5 * m + c] = s5
        if left > 6: z[row + 6 * m + c] = s6
        if left > 7: z[row + 7 * m + c] = s7
        c = c + 1
      r = r + 8
    elif left >= 3:
      let d1 = p.xr
      let d2 = 2 * p.xr
      let d3 = (if left > 3: 3 * p.xr else: 0)
      while c < m:
        var i = first
        var j = p.ys[t] + c * p.yc
        var s0 = none
        var s1 = none
        var s2 = none
        var s3 = none
        var k = 0
        while k < p.k:
          let v = y[j]
          add(s0, x[i], v)
          add(s1, x[i + d1], v)
          add(s2, x[i + d2], v)
          add(s3, x[i + d3], v)
          i = i + p.xc
          j = j + p.yr
          k = k + 1
        z[row + c] = s0
        z[row + m + c] = s1
        z[row + 2 * m + c] = s2
        if left > 3: z[row + 3 * m + c] = s3
        c = c + 1
      r = r + 4
    elif left == 2:
      while c < m:
        var i = first
        var j = p.ys[t] + c * p.yc
        var s0 = none
        var s1 = none
        var k = 0
        while k < p.k:
          let v = y[j]
          add(s0, x[i], v)
          add(s1, x[i + p.xr], v)
          i = i + p.xc
          j = j + p.yr
          k = k + 1
        z[row + c] = s0
        z[row + m + c] = s1
        c = c + 1
      r = r + 2
    else:
      while c < m:
        var i = first
        var j = p.ys[t] + c * p.yc
        var s0 = none
        var k = 0
        while k < p.k:
          add(s0, x[i], y[j])
          i = i + p.xc
          j = j + p.yr
          k = k + 1
        z[row + c] = s0
        c = c + 1
      r = r + 1

proc sumsTogether[T: Plain](p: MatPlan; t: int; x, y, z: Row[T]; none: T) {.noinline.} =
  ## A table times a vector, where the numbers that follow each other in memory (`xr` is 1) belong to different sums,
  ## as in a table on its side: the products of `y[k]` with all of them are added to all the sums, four values of `k` in one
  ## walk. Each sum still takes its products from the first to the last, and so keeps its bits. At most 1024 sums go
  ## together, so that they stay near.
  const block0 = 1024
  var start = 0
  while start < p.n:
    let many = min(block0, p.n - start)
    let at = t * p.n + start
    var c = 0
    while c < many:
      z[at + c] = none
      c = c + 1
    var i = p.xs[t] + start
    var j = p.ys[t]
    var k = 0
    while k + 4 <= p.k:
      let y0 = y[j]
      let y1 = y[j + p.yr]
      let y2 = y[j + 2 * p.yr]
      let y3 = y[j + 3 * p.yr]
      let i1 = i + p.xc
      let i2 = i1 + p.xc
      let i3 = i2 + p.xc
      c = 0
      while c < many:
        var v = z[at + c]
        add(v, x[i + c], y0)
        add(v, x[i1 + c], y1)
        add(v, x[i2 + c], y2)
        add(v, x[i3 + c], y3)
        z[at + c] = v
        c = c + 1
      i = i3 + p.xc
      j = j + 4 * p.yr
      k = k + 4
    while k < p.k:
      let y0 = y[j]
      c = 0
      while c < many:
        z[at + c] = plain(bAdd, z[at + c], plain(bMultiply, x[i + c], y0))
        c = c + 1
      i = i + p.xc
      j = j + p.yr
      k = k + 1
    start = start + many

proc rowsTogether[T: Plain](p: MatPlan; t, base: int; x, y, z: Row[T]; none: T) {.noinline.} =
  ## A table times a table, at `base` of `z`. The loops keep the order of each item's additions, and so its bits, but
  ## take the items of a row of the answer together: the products of `x[r, k]` with the whole row `k` of `y` are added
  ## to the whole row `r`, four values of `k` in one walk. The numbers are then read one after the other. `k` goes a
  ## block at a time, so that the rows of `y` it needs stay near.
  const block0 = 64
  let m = p.m
  var c = 0
  while c < p.n * m:
    z[base + c] = none
    c = c + 1
  var start = 0
  while start < p.k:
    let stop = min(start + block0, p.k)
    var r = 0
    while r < p.n:
      let row = base + r * m
      var i = p.xs[t] + r * p.xr + start * p.xc
      var j = p.ys[t] + start * p.yr
      var k = start
      while k + 4 <= stop:
        let x0 = x[i]
        let x1 = x[i + p.xc]
        let x2 = x[i + 2 * p.xc]
        let x3 = x[i + 3 * p.xc]
        let j1 = j + p.yr
        let j2 = j1 + p.yr
        let j3 = j2 + p.yr
        c = 0
        while c < m:
          var v = z[row + c]
          add(v, x0, y[j + c])
          add(v, x1, y[j1 + c])
          add(v, x2, y[j2 + c])
          add(v, x3, y[j3 + c])
          z[row + c] = v
          c = c + 1
        i = i + 4 * p.xc
        j = j3 + p.yr
        k = k + 4
      while k < stop:
        let x0 = x[i]
        c = 0
        while c < m:
          z[row + c] = plain(bAdd, z[row + c], plain(bMultiply, x0, y[j + c]))
          c = c + 1
        i = i + p.xc
        j = j + p.yr
        k = k + 1
      r = r + 1
    start = stop

proc turned[T: Plain](p: MatPlan; t: int; x, y, z: Row[T]; none: T) =
  ## A table on its side times a few columns: the product the other way round, `(y.T ∙ x.T).T`, whose left side is
  ## small and whose right side is then read row after row, as it lies. A product of two numbers is the same either
  ## way, and each sum takes its products in the same order, so no bit changes. The answer is small, and is turned
  ## back from a piece of memory of its own.
  let q = MatPlan(xs: @[p.ys[t]], ys: @[p.xs[t]], n: p.m, k: p.k, m: p.n, xr: p.yc, xc: p.yr, yr: p.xc, yc: p.xr)
  var held = unwritten[T](p.n * p.m)
  let w = rowToWrite(held)
  rowsTogether(q, 0, 0, y, x, w, none)
  let base = t * p.n * p.m
  var r = 0
  while r < p.n:
    var c = 0
    while c < p.m:
      z[base + r * p.m + c] = w[c * p.n + r]
      c = c + 1
    r = r + 1

proc rowsMultiplied*[T: Plain](p: MatPlan; x, y, z: Row[T]; none: T) =
  ## The product of each matrix of the left stack with the one of the right stack, into `z`. Each item of the answer
  ## is a row of the left matrix times a column of the right one, its products added from the first to the last:
  ## every loop here keeps that order for each item, and so its bits. They differ in which items they take together,
  ## chosen by the shape and by how the left side lies in memory (the post A table times a vector).
  let m = p.m
  let few = m <= fewColumns and p.n >= enoughRows
  # In a browser only `float64` is a number of the engine's own, and for the other dtypes these loops were now faster,
  # now twice as slow, with the order the engine met them in. There they keep the two loops they had.
  const all = (when defined(js): T is float64 else: true)
  var t = 0
  while t < p.xs.len:
    if all and m == 1 and p.xr == 1 and p.n >= 8: sumsTogether(p, t, x, y, z, none)
    elif m == 1 or (all and few and p.xc == 1): sumsOfRows(p, t, x, y, z, none)
    elif all and few and p.xr == 1 and p.n >= 8: turned(p, t, x, y, z, none)
    else:
      when wideHere and (T is float64 or T is float32):
        if p.n >= wideTall() and p.k >= 2 and p.n * p.k * m >= wideFrom:
          wideProduct(p.n, p.k, m, x, p.xs[t], p.xr, p.xc, y, p.ys[t], p.yr, p.yc, z, t * p.n * m)
        else: rowsTogether(p, t, t * p.n * m, x, y, z, none)
      else: rowsTogether(p, t, t * p.n * m, x, y, z, none)
    t = t + 1

proc complexMatmul*(p: MatPlan; x, y, o: Buffer) =
  var at = 0
  complexTrio(x, y, o):
    var t = 0
    while t < p.xs.len:
      var r = 0
      while r < p.n:
        var c = 0
        while c < p.m:
          var re = 0.0
          var im = 0.0
          var i = p.xs[t] + r * p.xr
          var j = p.ys[t] + c * p.yc
          var z = 0
          while z < p.k:
            let ar = xre(i)
            let ai = xim(i)
            let br = yre(j)
            let bi = yim(j)
            re = plus(re, productRe(ar, ai, br, bi, narrow), narrow)
            im = plus(im, productIm(ar, ai, br, bi, narrow), narrow)
            i = i + p.xc
            j = j + p.yr
            z = z + 1
          opair(at, re, im)
          at = at + 1
          c = c + 1
        r = r + 1
      t = t + 1

proc boolMatmul*(p: MatPlan; x, y, o: Buffer) =
  let xs = rowOf(x.b)
  let ys = rowOf(y.b)
  let z = rowToWrite(o.b)
  var at = 0
  var t = 0
  while t < p.xs.len:
    var r = 0
    while r < p.n:
      var c = 0
      while c < p.m:
        var acc = false
        var i = p.xs[t] + r * p.xr
        var j = p.ys[t] + c * p.yc
        var k = 0
        while k < p.k and not acc:
          acc = both(xs[i], ys[j])
          i = i + p.xc
          j = j + p.yr
          k = k + 1
        z[at] = acc
        at = at + 1
        c = c + 1
      r = r + 1
    t = t + 1

when not defined(nimony):
  {.pop.}

proc multiplied*[T: Plain](p: MatPlan; x, y: Numbers[T]; z: var Numbers[T]; none: T) {.canFail.} =
  rowsMultiplied(p, rowOf(x), rowOf(y), rowToWrite(z), none)

proc multiply*(p: MatPlan; isPairs: bool; x, y, o: Buffer) {.canFail.} =
  ## The product of the two stacks into `o`. `isPairs`: complex numbers.
  if isPairs: complexMatmul(p, x, y, o)
  else:
    case x.dtype
    of dtBool: boolMatmul(p, x, y, o)
    of dtInt8: multiplied(p, x.i8, y.i8, o.i8, 0'i8)
    of dtInt16: multiplied(p, x.i16, y.i16, o.i16, 0'i16)
    of dtInt32: multiplied(p, x.i32, y.i32, o.i32, 0'i32)
    of dtInt64: multiplied(p, x.i64, y.i64, o.i64, 0'i64)
    of dtUint8: multiplied(p, x.u8, y.u8, o.u8, 0'u8)
    of dtUint16: multiplied(p, x.u16, y.u16, o.u16, 0'u16)
    of dtUint32: multiplied(p, x.u32, y.u32, o.u32, 0'u32)
    of dtUint64: multiplied(p, x.u64, y.u64, o.u64, 0'u64)
    of dtFloat32: multiplied(p, x.f32, y.f32, o.f32, 0'f32)
    of dtFloat64: multiplied(p, x.f64, y.f64, o.f64, 0'f64)
    of dtComplex64, dtComplex128: discard
