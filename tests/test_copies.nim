## On JavaScript, that no operation copies the numbers it has just made. JavaScript code made by Nim copies a
## seq item by item when a procedure ends with a call (`result = f(x)`), and a loop is then several times slower with
## every value right, so nothing else would notice (`compat/handing.nim` is the way around it). The copies go through one
## procedure, `nimCopy`, which is counted here. Elsewhere this file has nothing to run.
when defined(js):
  import nimarray

  const many = 1000         # more items than any shape has

  proc countCopies() =
    {.emit: """
    globalThis.copiesOfNumbers = 0;
    if (typeof nimCopy !== "undefined") {
      const copy = nimCopy;
      nimCopy = function (dest, src, info) {
        if (src && src.length >= 1000) globalThis.copiesOfNumbers++;
        return copy(dest, src, info);
      };
    }
    """.}
  proc copies(): int {.importjs: "globalThis.copiesOfNumbers@".}

  template noCopy(e: untyped) =
    block:
      let before = copies()
      let answer = e
      doAssert copies() == before, astToStr(e) & " copies its numbers " & $(copies() - before) & " time(s)"
      discard answer

  proc check() =
    countCopies()
    let seen = copies()
    let numbers = newSeq[float](many)
    var again = numbers
    again[0] = 1.0
    doAssert copies() == seen + 1, "the count does not see a copy"      # the test of the test
    for dtype in [dtFloat64, dtFloat32, dtInt32, dtInt64, dtUint8, dtBool]:
      noCopy zeros(@[many], dtype)
      noCopy ones(@[many], dtype)
      noCopy empty(@[many], dtype)
      let x = ones(@[many], dtype)
      noCopy copy(x)
      noCopy astype(x, dtFloat32)
      noCopy x == x
      noCopy concat([x, x])
      noCopy take(x, arange(many))
      noCopy sort(x)
      noCopy argsort(x)
      if dtype != dtBool:
        noCopy x + x
        noCopy x * x
        noCopy -x
        noCopy cumulativeSum(x)
    let a = ones(@[many]) / 3.0
    let t = ones(@[many, 2])
    noCopy a + 1.0
    noCopy a / a
    noCopy a ^ a
    noCopy sqrt(a)
    noCopy exp(a)
    noCopy where(a > 0.5, a, a)
    noCopy a[a > 0.0]
    noCopy sum(t, axis = 1)
    noCopy sum(t, axis = 0)
    noCopy sort(t, axis = 0)
    noCopy values(a)
    noCopy values(astype(a, dtInt32))
    noCopy t ∙ t.T
    noCopy arange(float(many))
    noCopy linspace(0.0, 1.0, many)
    let square = reshape(sin(arange(1024.0)), @[32, 32])
    noCopy matrixPower(square, 3)
    noCopy matrixNorm(square)
    noCopy vectorNorm(a)
    noCopy outer(a, a)
    noCopy qr(square)
    noCopy eigh(square + square.T)
    noCopy svd(square)
    noCopy pinv(square)
    noCopy solve(square + eye(32), square)
    noCopy inv(square + eye(32))
    noCopy cholesky(square ∙ square.T + eye(32))
    noCopy solveTriangular(square + eye(32), square)
    noCopy choSolve(square + eye(32), square)
    let z = astype(a, dtComplex128)
    noCopy values(z)
    noCopy fft(z)
    noCopy rfft(a)
    noCopy irfft(z)
    noCopy fftn(square)
    noCopy fft(ones(@[1009]))
    noCopy z + z
    noCopy z * z
    noCopy abs(z)
    var b = copy(a)
    noCopy (b += a; b[0])
    noCopy (b[b > 0.5] = 0.0; b[0])
  # a backend from outside may copy
  when not defined(nimarrayBackends): check()
