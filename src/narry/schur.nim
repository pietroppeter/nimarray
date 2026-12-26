## Internal: the eigenvalues and eigenvectors of any square table, in plain Nim, for `eig` and `eigvals`. A table that is not symmetric can turn as
## well as stretch, so everything here is in complex numbers, also for a real table. Four steps: the table is balanced
## (its numbers brought to about one size); mirrors make it almost a triangle (one
## diagonal is left under the main one: a Hessenberg table); small turns walk that diagonal away, with a shift that makes the last number go first
## (the QR walk, with Wilkinson's shift); and the vectors of the triangle that is left are found from the bottom up, and turned back.
##
## The steps are the textbook ones, as LAPACK's `zgehd2`, `zlahqr` and `ztrevc` and EISPACK's `comqr2` do them, written from their description and not ported.
## A caller divides the table by a power of two first, and keeps a NaN or an infinity out.
import std/math
import factors
import compat/[rows, failing, handing]
include compat/canfail

const eps = 2.220446049250313e-16

# The indices follow from a table's side, and the tests run every hard table with the checks on (see factors.nim).
when not defined(nimony) and (defined(release) or defined(danger)):
  {.push checks: off.}

proc inComplex*(a: Grid): Grid =
  ## The same table with two floats for each number.
  hand(result, newGrid(a.rows, a.cols, 2))
  if a.w == 2:
    let x = rowOf(a.at)
    let y = rowToWrite(result.at)
    var k = 0
    while k < a.rows * a.cols * 2:
      y[k] = x[k]
      k = k + 1
  else:
    let x = rowOf(a.at)
    let y = rowToWrite(result.at)
    var k = 0
    while k < a.rows * a.cols:
      y[2 * k] = x[k]
      k = k + 1

proc squareRoot(re, im: float; outRe, outIm: var float) =
  ## The square root of a complex number, the one on the right half of the plane.
  let size = sqrt(re * re + im * im)
  if size == 0.0:
    outRe = 0.0
    outIm = 0.0
  else:
    let s = sqrt((size + abs(re)) * 0.5)
    if re >= 0.0:
      outRe = s
      outIm = im / (2.0 * s)
    else:
      outRe = abs(im) / (2.0 * s)
      outIm = if im < 0.0: -s else: s

const farthest = 2.582249878086909e120       # 2 to the 400: no number is multiplied by more, so nothing overflows on the way back

proc lengthOf(g: Row[float]; start, step, count: int): float =
  ## The square root of the sum of the squares of `count` complex numbers, `step` apart. Divided by the largest first: a square of 1e-170 is nothing.
  var top = 0.0
  var i = 0
  while i < count:
    let at = 2 * (start + i * step)
    top = max(top, max(abs(g[at]), abs(g[at + 1])))
    i = i + 1
  result = 0.0
  if top > 0.0:
    i = 0
    while i < count:
      let at = 2 * (start + i * step)
      let p = g[at] / top
      let r = g[at + 1] / top
      result = result + p * p + r * r
      i = i + 1
    result = top * sqrt(result)

proc balance(a: var Grid; order: var seq[int]; by: var seq[float]) =
  ## The same eigenvalues in a table that is easier to walk. First the values that can be read off are put in the corners: a row with nothing beside its
  ## diagonal goes to the bottom, a column with nothing beside it to the left. Then, for what is left, column `i` is multiplied by a power of two and row `i` divided by it, until the two are
  ## about as long. A power of two costs no digit. Without this a table with numbers of very different size loses the small ones,
  ## and with them eigenvalues (the post *Eigenvalues that were lost*).
  ##
  ## The method is Osborne's and Parlett and Reinsch's, as LAPACK's `zgebal` does it, written from its description. The lengths count the number on the diagonal too, as James, Langou
  ## and Lowery say (arXiv 1401.5766): without it a table that needs nothing is pulled apart, and its vectors are spoilt.
  ##
  ## Place `k` of the table that comes out was `order[k]`, and an eigenvector's number there is to be multiplied by `by[k]`.
  let n = a.rows
  let g = rowToWrite(a.at)
  order = @[]
  by = @[]
  var i = 0
  while i < n:
    order.add i
    by.add 1.0
    i = i + 1
  var low = 0
  var high = n - 1
  var corner = 0            # 0: rows for the bottom, 1: columns for the left, 2: done
  while corner < 2 and low < high:
    var found = -1
    i = high
    while i >= low and found < 0:
      var alone = true
      var j = low
      while j <= high and alone:
        let at = if corner == 0: 2 * (i * n + j) else: 2 * (j * n + i)
        if j != i and (g[at] != 0.0 or g[at + 1] != 0.0): alone = false
        j = j + 1
      if alone: found = i
      i = i - 1
    if found < 0:
      corner = corner + 1
    else:
      let to = if corner == 0: high else: low
      if found != to:
        swap(order[found], order[to])
        var k = 0
        while k < 2 * n:
          let x = g[2 * found * n + k]
          g[2 * found * n + k] = g[2 * to * n + k]
          g[2 * to * n + k] = x
          k = k + 1
        k = 0
        while k < n:
          var part = 0
          while part < 2:
            let x = g[2 * (k * n + found) + part]
            g[2 * (k * n + found) + part] = g[2 * (k * n + to) + part]
            g[2 * (k * n + to) + part] = x
            part = part + 1
          k = k + 1
      if corner == 0: high = high - 1
      else: low = low + 1
  var moved = low < high
  while moved:
    moved = false
    i = low
    while i <= high:
      var column = lengthOf(g, low * n + i, n, high - low + 1)
      var row = lengthOf(g, i * n + low, 1, high - low + 1)
      let before = column + row
      var f = 1.0
      if column > 0.0 and row > 0.0:
        while column < row * 0.5 and by[i] * f < farthest:
          column = column * 2.0
          row = row * 0.5
          f = f * 2.0
        while column * 0.5 >= row and by[i] * f > 1.0 / farthest:
          column = column * 0.5
          row = row * 2.0
          f = f * 0.5
      if f != 1.0 and column + row < 0.95 * before:
        moved = true
        by[i] = by[i] * f
        var k = 0
        while k < n:
          if k != i:
            g[2 * (k * n + i)] = g[2 * (k * n + i)] * f
            g[2 * (k * n + i) + 1] = g[2 * (k * n + i) + 1] * f
            g[2 * (i * n + k)] = g[2 * (i * n + k)] / f
            g[2 * (i * n + k) + 1] = g[2 * (i * n + k) + 1] / f
          k = k + 1
      i = i + 1

proc almostTriangle(a: var Grid; q: var Grid; vectors: bool) =
  ## Mirrors from both sides empty each column under the first diagonal below the main one. `q` collects them: the table that came in
  ## is `q` times the one that goes out times the conjugate transpose of `q`.
  let n = a.rows
  let g = rowToWrite(a.at)
  let z = rowToWrite(q.at)
  var vs: seq[float] = @[]
  hand(vs, unwritten[float](2 * n + 2))
  var ws: seq[float] = @[]
  hand(ws, unwritten[float](2 * n + 2))
  let v = rowToWrite(vs)
  let w = rowToWrite(ws)
  var k = 0
  while k < n - 2:
    let alphaRe = g[2 * ((k + 1) * n + k)]
    let alphaIm = g[2 * ((k + 1) * n + k) + 1]
    var rest = 0.0
    var i = k + 2
    while i < n:
      let p = g[2 * (i * n + k)]
      let r = g[2 * (i * n + k) + 1]
      rest = rest + p * p + r * r
      i = i + 1
    if rest != 0.0 or alphaIm != 0.0:
      let size = sqrt(alphaRe * alphaRe + alphaIm * alphaIm + rest)
      let beta = if alphaRe >= 0.0: -size else: size
      let tauRe = (beta - alphaRe) / beta
      let tauIm = -alphaIm / beta
      let dRe = alphaRe - beta
      let den = dRe * dRe + alphaIm * alphaIm
      let sRe = dRe / den
      let sIm = -alphaIm / den
      v[2 * (k + 1)] = 1.0
      v[2 * (k + 1) + 1] = 0.0
      i = k + 2
      while i < n:
        let p = g[2 * (i * n + k)]
        let r = g[2 * (i * n + k) + 1]
        v[2 * i] = p * sRe - r * sIm
        v[2 * i + 1] = p * sIm + r * sRe
        g[2 * (i * n + k)] = 0.0
        g[2 * (i * n + k) + 1] = 0.0
        i = i + 1
      g[2 * ((k + 1) * n + k)] = beta
      g[2 * ((k + 1) * n + k) + 1] = 0.0
      # from the right, on every row: a = a - tau (a v) vᴴ; the same for q
      var pass = 0
      while pass < (if vectors: 2 else: 1):
        let t = if pass == 0: g else: z
        var row = 0
        while row < n:
          var sumRe = 0.0
          var sumIm = 0.0
          var j = k + 1
          while j < n:
            let p = t[2 * (row * n + j)]
            let r = t[2 * (row * n + j) + 1]
            sumRe = sumRe + (p * v[2 * j] - r * v[2 * j + 1])
            sumIm = sumIm + (p * v[2 * j + 1] + r * v[2 * j])
            j = j + 1
          let mRe = sumRe * tauRe - sumIm * tauIm
          let mIm = sumRe * tauIm + sumIm * tauRe
          j = k + 1
          while j < n:
            # times the conjugate of v
            t[2 * (row * n + j)] = t[2 * (row * n + j)] - (mRe * v[2 * j] + mIm * v[2 * j + 1])
            t[2 * (row * n + j) + 1] = t[2 * (row * n + j) + 1] - (mIm * v[2 * j] - mRe * v[2 * j + 1])
            j = j + 1
          row = row + 1
        pass = pass + 1
      # from the left, on the rows below k: a = a - conj(tau) v (vᴴ a)
      var j = k + 1
      while j < n:
        w[2 * j] = 0.0
        w[2 * j + 1] = 0.0
        j = j + 1
      i = k + 1
      while i < n:
        let vr = v[2 * i]
        let vi = v[2 * i + 1]
        j = k + 1
        while j < n:
          let p = g[2 * (i * n + j)]
          let r = g[2 * (i * n + j) + 1]
          w[2 * j] = w[2 * j] + (vr * p + vi * r)
          w[2 * j + 1] = w[2 * j + 1] + (vr * r - vi * p)
          j = j + 1
        i = i + 1
      i = k + 1
      while i < n:
        # v times the conjugate of tau
        let mRe = v[2 * i] * tauRe + v[2 * i + 1] * tauIm
        let mIm = v[2 * i + 1] * tauRe - v[2 * i] * tauIm
        j = k + 1
        while j < n:
          g[2 * (i * n + j)] = g[2 * (i * n + j)] - (mRe * w[2 * j] - mIm * w[2 * j + 1])
          g[2 * (i * n + j) + 1] = g[2 * (i * n + j) + 1] - (mRe * w[2 * j + 1] + mIm * w[2 * j])
          j = j + 1
        i = i + 1
    k = k + 1

proc size1(g: Row[float]; at: int): float {.inline.} = abs(g[at]) + abs(g[at + 1])

proc pieces(a: Grid): seq[float] =
  ## For each place on the diagonal of an almost triangular table, how large the piece it is in is: the square root of the sum of its squares. Where the number under
  ## the diagonal is zero the table falls apart into pieces that know nothing of each other's size, and a rounding of a large one is not a rounding of a small one.
  let n = a.rows
  let g = rowOf(a.at)
  result = @[]
  var first = 0
  while first < n:
    var last = first
    while last < n - 1 and (g[2 * ((last + 1) * n + last)] != 0.0 or g[2 * ((last + 1) * n + last) + 1] != 0.0): last = last + 1
    var sum = 0.0
    var i = first
    while i <= last:
      var j = first
      while j <= last:
        let at = 2 * (i * n + j)
        sum = sum + g[at] * g[at] + g[at + 1] * g[at + 1]
        j = j + 1
      i = i + 1
    i = first
    while i <= last:
      result.add sqrt(sum)
      i = i + 1
    first = last + 1

proc walkToTriangle(a: var Grid; q: var Grid; sizes: seq[float]; vectors: bool) {.canFail.} =
  ## The QR walk on an almost triangular table. Each sweep takes a shift away from the diagonal, turns the rows so that the diagonal below
  ## the main one is zero, turns the columns the same way, and puts the shift back. The shift is the eigenvalue of the last two rows that is nearest to the last
  ## number, which makes the last number under the diagonal go to nothing fast; then the table is one row shorter. Without `vectors`
  ## only the part still walked is turned. `sizes` are from `pieces`.
  let n = a.rows
  let g = rowToWrite(a.at)
  let z = rowToWrite(q.at)
  var turns: seq[float] = @[]
  hand(turns, unwritten[float](4 * n + 4))
  let t = rowToWrite(turns)
  var last = n - 1
  var sweeps = 0
  while last >= 0:
    # where the part that still hangs together starts
    var first = last
    while first > 0:
      var near = size1(g, 2 * ((first - 1) * n + first - 1)) + size1(g, 2 * (first * n + first))
      if near == 0.0: near = sizes[first]
      if size1(g, 2 * (first * n + first - 1)) <= eps * near:
        g[2 * (first * n + first - 1)] = 0.0
        g[2 * (first * n + first - 1) + 1] = 0.0
        break
      first = first - 1
    if first == last:
      last = last - 1
      sweeps = 0
    else:
      sweeps = sweeps + 1
      if sweeps > 60: fail("eig: the eigenvalues did not settle")
      var shiftRe = 0.0
      var shiftIm = 0.0
      if sweeps == 10 or sweeps == 20 or sweeps == 40:
        # a walk that goes in circles is sent somewhere else
        shiftRe = abs(g[2 * (last * n + last - 1)])
        if last >= 2: shiftRe = shiftRe + abs(g[2 * ((last - 1) * n + last - 2)])
      else:
        let aRe = g[2 * ((last - 1) * n + last - 1)]
        let aIm = g[2 * ((last - 1) * n + last - 1) + 1]
        let bRe = g[2 * ((last - 1) * n + last)]
        let bIm = g[2 * ((last - 1) * n + last) + 1]
        let cRe = g[2 * (last * n + last - 1)]
        let cIm = g[2 * (last * n + last - 1) + 1]
        let dRe = g[2 * (last * n + last)]
        let dIm = g[2 * (last * n + last) + 1]
        let pRe = (aRe - dRe) * 0.5
        let pIm = (aIm - dIm) * 0.5
        let qRe = bRe * cRe - bIm * cIm
        let qIm = bRe * cIm + bIm * cRe
        var rootRe = 0.0
        var rootIm = 0.0
        squareRoot(pRe * pRe - pIm * pIm + qRe, 2.0 * pRe * pIm + qIm, rootRe, rootIm)
        if pRe * rootRe + pIm * rootIm < 0.0:
          rootRe = -rootRe
          rootIm = -rootIm
        let eRe = pRe + rootRe
        let eIm = pIm + rootIm
        let den = eRe * eRe + eIm * eIm
        shiftRe = dRe
        shiftIm = dIm
        if den > 0.0:
          shiftRe = dRe - (qRe * eRe + qIm * eIm) / den
          shiftIm = dIm - (qIm * eRe - qRe * eIm) / den
      var i = first
      while i <= last:
        g[2 * (i * n + i)] = g[2 * (i * n + i)] - shiftRe
        g[2 * (i * n + i) + 1] = g[2 * (i * n + i) + 1] - shiftIm
        i = i + 1
      let lastCol = if vectors: n - 1 else: last
      let firstRow = if vectors: 0 else: first
      # turn rows i and i + 1 so that the number under the diagonal is zero
      i = first
      while i < last:
        let xRe = g[2 * (i * n + i)]
        let xIm = g[2 * (i * n + i) + 1]
        let yRe = g[2 * ((i + 1) * n + i)]
        let yIm = g[2 * ((i + 1) * n + i) + 1]
        let r = sqrt(xRe * xRe + xIm * xIm + yRe * yRe + yIm * yIm)
        var cRe = 1.0
        var cIm = 0.0
        var sRe = 0.0
        var sIm = 0.0
        if r > 0.0:
          cRe = xRe / r
          cIm = xIm / r
          sRe = yRe / r
          sIm = yIm / r
        t[4 * i] = cRe
        t[4 * i + 1] = cIm
        t[4 * i + 2] = sRe
        t[4 * i + 3] = sIm
        let up = 2 * (i * n)
        let down = 2 * ((i + 1) * n)
        var j = i
        while j <= lastCol:
          let pRe = g[up + 2 * j]
          let pIm = g[up + 2 * j + 1]
          let qRe = g[down + 2 * j]
          let qIm = g[down + 2 * j + 1]
          # conj(c) p + conj(s) q, and c q - s p
          g[up + 2 * j] = cRe * pRe + cIm * pIm + sRe * qRe + sIm * qIm
          g[up + 2 * j + 1] = cRe * pIm - cIm * pRe + sRe * qIm - sIm * qRe
          g[down + 2 * j] = cRe * qRe - cIm * qIm - (sRe * pRe - sIm * pIm)
          g[down + 2 * j + 1] = cRe * qIm + cIm * qRe - (sRe * pIm + sIm * pRe)
          j = j + 1
        g[down + 2 * i] = 0.0
        g[down + 2 * i + 1] = 0.0
        i = i + 1
      # the same turns on the columns
      i = first
      while i < last:
        let cRe = t[4 * i]
        let cIm = t[4 * i + 1]
        let sRe = t[4 * i + 2]
        let sIm = t[4 * i + 3]
        var pass = 0
        while pass < (if vectors: 2 else: 1):
          let m = if pass == 0: g else: z
          var row = if pass == 0: firstRow else: 0
          let stop = if pass == 0: i + 1 else: n - 1
          while row <= stop:
            let at = 2 * (row * n + i)
            let pRe = m[at]
            let pIm = m[at + 1]
            let qRe = m[at + 2]
            let qIm = m[at + 3]
            # p c + q s, and q conj(c) - p conj(s)
            m[at] = pRe * cRe - pIm * cIm + qRe * sRe - qIm * sIm
            m[at + 1] = pRe * cIm + pIm * cRe + qRe * sIm + qIm * sRe
            m[at + 2] = qRe * cRe + qIm * cIm - (pRe * sRe + pIm * sIm)
            m[at + 3] = qIm * cRe - qRe * cIm - (pIm * sRe - pRe * sIm)
            row = row + 1
          pass = pass + 1
        i = i + 1
      i = first
      while i <= last:
        g[2 * (i * n + i)] = g[2 * (i * n + i)] + shiftRe
        g[2 * (i * n + i) + 1] = g[2 * (i * n + i) + 1] + shiftIm
        i = i + 1

proc vectorsOf(a: Grid; q: Grid; order: seq[int]; by: seq[float]): Grid =
  ## The eigenvectors, one in each column, of the table whose triangle is `a` and whose turns are `q`. The vector of a triangle for the value at place
  ## `k` is found from place `k` up, one number at a time; `q` turns it back, and `order` and `by` undo `balance`. Each has length one, and its largest number is real and above zero.
  let n = a.rows
  hand(result, newGrid(n, n, 2))
  let g = rowOf(a.at)
  let z = rowOf(q.at)
  let o = rowToWrite(result.at)
  var xs: seq[float] = @[]
  hand(xs, unwritten[float](2 * n + 2))
  var ys: seq[float] = @[]
  hand(ys, unwritten[float](2 * n + 2))
  let x = rowToWrite(xs)
  let y = rowToWrite(ys)
  var whole = 0.0
  var k = 0
  while k < n * n:
    whole = max(whole, size1(g, 2 * k))
    k = k + 1
  let small = max(eps * whole, 1.0e-290)
  k = 0
  while k < n:
    x[2 * k] = 1.0
    x[2 * k + 1] = 0.0
    var i = k - 1
    while i >= 0:
      var sumRe = 0.0
      var sumIm = 0.0
      var j = i + 1
      while j <= k:
        let pRe = g[2 * (i * n + j)]
        let pIm = g[2 * (i * n + j) + 1]
        sumRe = sumRe + (pRe * x[2 * j] - pIm * x[2 * j + 1])
        sumIm = sumIm + (pRe * x[2 * j + 1] + pIm * x[2 * j])
        j = j + 1
      var dRe = g[2 * (i * n + i)] - g[2 * (k * n + k)]
      var dIm = g[2 * (i * n + i) + 1] - g[2 * (k * n + k) + 1]
      if abs(dRe) + abs(dIm) < small:
        # two equal values: the nearest table that has a vector here
        dRe = small
        dIm = 0.0
      # a division that does not square a very small number
      let m = max(abs(dRe), abs(dIm))
      dRe = dRe / m
      dIm = dIm / m
      let den = dRe * dRe + dIm * dIm
      x[2 * i] = -(sumRe * dRe + sumIm * dIm) / den / m
      x[2 * i + 1] = -(sumIm * dRe - sumRe * dIm) / den / m
      if abs(x[2 * i]) + abs(x[2 * i + 1]) > 1.0e150:
        j = i
        while j <= k:
          x[2 * j] = x[2 * j] * 1.0e-150
          x[2 * j + 1] = x[2 * j + 1] * 1.0e-150
          j = j + 1
      i = i - 1
    # back through the turns, then to length one
    var top = 0.0
    var topAt = 0
    var row = 0
    while row < n:
      var sumRe = 0.0
      var sumIm = 0.0
      var j = 0
      while j <= k:
        let pRe = z[2 * (row * n + j)]
        let pIm = z[2 * (row * n + j) + 1]
        sumRe = sumRe + (pRe * x[2 * j] - pIm * x[2 * j + 1])
        sumIm = sumIm + (pRe * x[2 * j + 1] + pIm * x[2 * j])
        j = j + 1
      sumRe = sumRe * by[row]
      sumIm = sumIm * by[row]
      y[2 * order[row]] = sumRe
      y[2 * order[row] + 1] = sumIm
      if abs(sumRe) + abs(sumIm) > top:
        top = abs(sumRe) + abs(sumIm)
        topAt = order[row]
      row = row + 1
    if top > 0.0:
      var length = 0.0
      row = 0
      while row < n:
        let pRe = y[2 * row] / top
        let pIm = y[2 * row + 1] / top
        length = length + pRe * pRe + pIm * pIm
        row = row + 1
      length = sqrt(length)
      let tRe = y[2 * topAt] / top
      let tIm = y[2 * topAt + 1] / top
      let tSize = sqrt(tRe * tRe + tIm * tIm)
      # times the conjugate of the largest number over its size, over the length
      let fRe = tRe / tSize / length / top
      let fIm = -tIm / tSize / length / top
      row = 0
      while row < n:
        o[2 * (row * n + k)] = y[2 * row] * fRe - y[2 * row + 1] * fIm
        o[2 * (row * n + k) + 1] = y[2 * row] * fIm + y[2 * row + 1] * fRe
        row = row + 1
    k = k + 1

proc eigOf*(a: Grid; vectors: bool; values, sizes: var seq[float]; v: var Grid) {.canFail.} =
  ## The eigenvalues of a square table, as pairs of floats in the order the walk leaves them, and, when asked, the eigenvectors in the columns of `v`.
  ## `sizes` says for each value how large the part of the table is that it was found in: its error is a few roundings of that.
  let n = a.rows
  var left = Grid(rows: 0, cols: 0, w: 2, at: @[])
  hand(left.at, inComplex(a).at)
  left.rows = n
  left.cols = n
  var q = Grid(rows: 0, cols: 0, w: 2, at: @[])
  hand(q.at, newGrid(n, n, 2).at)
  q.rows = n
  q.cols = n
  let turned = rowToWrite(q.at)
  var k = 0
  while k < n:
    turned[2 * (k * n + k)] = 1.0
    k = k + 1
  var order: seq[int] = @[]
  var by: seq[float] = @[]
  balance(left, order, by)
  almostTriangle(left, q, vectors)
  sizes = pieces(left)
  walkToTriangle(left, q, sizes, vectors)
  values = @[]
  let g = rowOf(left.at)
  k = 0
  while k < n:
    values.add g[2 * (k * n + k)]
    values.add g[2 * (k * n + k) + 1]
    k = k + 1
  if vectors:
    let found = vectorsOf(left, q, order, by)
    v.rows = n
    v.cols = n
    v.w = 2
    hand(v.at, found.at)

when not defined(nimony) and (defined(release) or defined(danger)):
  {.pop.}
