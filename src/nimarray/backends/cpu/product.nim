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

type
  MatPlan* = object
    ## A matrix product, laid out: where each matrix of the two stacks starts, the three
    ## lengths, and the step along the rows and the columns of each.
    xs*, ys*: seq[int]
    n*, k*, m*: int
    xr*, xc*, yr*, yc*: int

when not defined(nimony):
  {.push checks: off.}

proc rowsMultiplied*[T: Plain](p: MatPlan; x, y, z: Row[T]; none: T) {.noinline.} =
  ## Each item of the answer is a row of the left matrix times a column of the right one, its
  ## products added from the first to the last. The loops keep that order for each item, and so
  ## its bits, but take the items of a row of the answer together: the products of `x[r, k]` with
  ## the whole row `k` of `y` are added to the whole row `r`, four values of `k` in one walk. The
  ## numbers are then read one after the other. `k` goes a block at a time, so that the rows of
  ## `y` it needs stay near.
  const block0 = 64
  let m = p.m
  var t = 0
  while t < p.xs.len:
    let base = t * p.n * m
    var c = 0
    while c < p.n * m:
      z[base + c] = none
      c = c + 1
    if m == 1:
      # one column: a sum for each row
      var r = 0
      while r < p.n:
        var i = p.xs[t] + r * p.xr
        var j = p.ys[t]
        var total = none
        var k = 0
        while k < p.k:
          total = plain(bAdd, total, plain(bMultiply, x[i], y[j]))
          i = i + p.xc
          j = j + p.yr
          k = k + 1
        z[base + r] = total
        r = r + 1
    else:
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
              var v = plain(bAdd, z[row + c], plain(bMultiply, x0, y[j + c]))
              v = plain(bAdd, v, plain(bMultiply, x1, y[j1 + c]))
              v = plain(bAdd, v, plain(bMultiply, x2, y[j2 + c]))
              z[row + c] = plain(bAdd, v, plain(bMultiply, x3, y[j3 + c]))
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
