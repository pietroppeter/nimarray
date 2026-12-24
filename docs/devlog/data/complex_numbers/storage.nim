## Three ways to keep `n` complex numbers, timed: *pairs* (one seq of floats: real, imaginary,
## real, ...), *split* (two seqs of floats) and *objects* (one seq of `Complex[float]`). Prints
## one line of JSON, nanoseconds per complex number. measure.sh runs it on C compiled by Nim 2
## and by Nimony, and in a browser.
##
## The arithmetic is the same in the three; only where a part is read and written differs. Each
## loop is a procedure over `openArray` and writes where an answer already is, so that no
## memory is asked for while the clock runs.
import std/[complex, math, monotimes, times]
when defined(nimony): import std/syncio

const
  sizes = [1000, 1_000_000]
  rounds = 7
  roundNs = 20_000_000

template nsEach(batch: int; body: untyped): float =
  ## Nanoseconds for one run of `body`: the fastest of the rounds.
  var fastest = 1e30
  for round in 0 ..< rounds:
    var reps = 0
    var elapsed = 0'i64
    let start = getMonoTime()
    while elapsed < roundNs:
      for again in 0 ..< batch: body
      reps += batch
      elapsed = (getMonoTime() - start).inNanoseconds
    let each = float(elapsed) / float(reps)
    if each < fastest: fastest = each
  fastest

func r2(x: float): string =
  let cents = int(x * 100 + 0.5)
  result = $(cents div 100) & "."
  if cents mod 100 < 10: result.add "0"
  result.add $(cents mod 100)

template sure(condition: bool) =
  if not condition: quit("a check of the measurement failed")

# ---- pairs: number k is x[2k], x[2k + 1]

proc addPairs(e: var openArray[float]; x, y: openArray[float]) =
  for i in 0 ..< x.len: e[i] = x[i] + y[i]      # the loop of a float array, unchanged

proc mulPairs(e: var openArray[float]; x, y: openArray[float]) =
  var i = 0
  while i < x.len:
    let a = x[i]
    let b = x[i + 1]
    let c = y[i]
    let d = y[i + 1]
    e[i] = a * c - b * d
    e[i + 1] = a * d + b * c
    i += 2

proc absPairs(e: var openArray[float]; x: openArray[float]) =
  for k in 0 ..< e.len: e[k] = hypot(x[2 * k], x[2 * k + 1])

proc realPairs(e: var openArray[float]; x, y: openArray[float]) =
  ## `real(x) + real(y)`, the two read as views: every other float.
  for k in 0 ..< e.len: e[k] = x[2 * k] + y[2 * k]

# ---- split: number k is xr[k], xi[k]

proc addFloats(e: var openArray[float]; x, y: openArray[float]) =
  for i in 0 ..< x.len: e[i] = x[i] + y[i]

proc mulSplit(er, ei: var openArray[float]; xr, xi, yr, yi: openArray[float]) =
  for k in 0 ..< xr.len:
    let a = xr[k]
    let b = xi[k]
    let c = yr[k]
    let d = yi[k]
    er[k] = a * c - b * d
    ei[k] = a * d + b * c

proc absSplit(e: var openArray[float]; xr, xi: openArray[float]) =
  for k in 0 ..< e.len: e[k] = hypot(xr[k], xi[k])

# ---- objects: number k is x[k], an object with two fields

type C = Complex[float]

proc addObjects(e: var openArray[C]; x, y: openArray[C]) =
  for k in 0 ..< x.len:
    e[k].re = x[k].re + y[k].re
    e[k].im = x[k].im + y[k].im

proc mulObjects(e: var openArray[C]; x, y: openArray[C]) =
  for k in 0 ..< x.len:
    let a = x[k].re
    let b = x[k].im
    let c = y[k].re
    let d = y[k].im
    e[k].re = a * c - b * d
    e[k].im = a * d + b * c

proc mulOperator(e: var openArray[C]; x, y: openArray[C]) =
  ## The same with the `*` of std/complex, which returns a new object each time.
  for k in 0 ..< x.len: e[k] = x[k] * y[k]

proc absObjects(e: var openArray[float]; x: openArray[C]) =
  for k in 0 ..< e.len: e[k] = hypot(x[k].re, x[k].im)

proc realObjects(e: var openArray[float]; x, y: openArray[C]) =
  for k in 0 ..< e.len: e[k] = x[k].re + y[k].re

# ---- a Fourier transform, the loop that complex numbers are for: radix 2, in place, on
# numbers already in the order it needs (their shuffling is left out, being the same for all)

proc fftPairs(x: var openArray[float]; w: openArray[float]) =
  let n = x.len div 2
  var half = 1
  while half < n:
    let step = n div (2 * half)
    var start = 0
    while start < n:
      for k in 0 ..< half:
        let c = w[2 * k * step]
        let d = w[2 * k * step + 1]
        let i = 2 * (start + k)
        let j = i + 2 * half
        let tr = x[j] * c - x[j + 1] * d
        let ti = x[j] * d + x[j + 1] * c
        x[j] = x[i] - tr
        x[j + 1] = x[i + 1] - ti
        x[i] = x[i] + tr
        x[i + 1] = x[i + 1] + ti
      start += 2 * half
    half *= 2

proc fftSplit(xr, xi: var openArray[float]; wr, wi: openArray[float]) =
  let n = xr.len
  var half = 1
  while half < n:
    let step = n div (2 * half)
    var start = 0
    while start < n:
      for k in 0 ..< half:
        let c = wr[k * step]
        let d = wi[k * step]
        let i = start + k
        let j = i + half
        let tr = xr[j] * c - xi[j] * d
        let ti = xr[j] * d + xi[j] * c
        xr[j] = xr[i] - tr
        xi[j] = xi[i] - ti
        xr[i] = xr[i] + tr
        xi[i] = xi[i] + ti
      start += 2 * half
    half *= 2

proc fftObjects(x: var openArray[C]; w: openArray[C]) =
  let n = x.len
  var half = 1
  while half < n:
    let step = n div (2 * half)
    var start = 0
    while start < n:
      for k in 0 ..< half:
        let c = w[k * step].re
        let d = w[k * step].im
        let i = start + k
        let j = i + half
        let tr = x[j].re * c - x[j].im * d
        let ti = x[j].re * d + x[j].im * c
        x[j].re = x[i].re - tr
        x[j].im = x[i].im - ti
        x[i].re = x[i].re + tr
        x[i].im = x[i].im + ti
      start += 2 * half
    half *= 2

proc part(k, seed: int): float = float((k * seed) mod 17) / 16.0 - 0.5

proc run() =
  var sink = 0.0
  var line = "{\"target\": \""
  when defined(nimony): line.add "C, by Nimony"
  elif defined(js): line.add "browser"
  else: line.add "C"
  line.add "\", \"sizes\": ["
  for s, n in sizes:
    var xr, xi, yr, yi, er, ei, f, g: seq[float]
    newSeq(xr, n); newSeq(xi, n); newSeq(yr, n); newSeq(yi, n)
    newSeq(er, n); newSeq(ei, n); newSeq(f, n); newSeq(g, n)
    var xp, yp, ep: seq[float]
    newSeq(xp, 2 * n); newSeq(yp, 2 * n); newSeq(ep, 2 * n)
    var xo, yo, eo: seq[C]
    newSeq(xo, n); newSeq(yo, n); newSeq(eo, n)
    for k in 0 ..< n:
      xr[k] = part(k, 3); xi[k] = part(k, 5); yr[k] = part(k, 7); yi[k] = part(k, 11)
      xp[2 * k] = xr[k]; xp[2 * k + 1] = xi[k]
      yp[2 * k] = yr[k]; yp[2 * k + 1] = yi[k]
      xo[k] = C(re: xr[k], im: xi[k])
      yo[k] = C(re: yr[k], im: yi[k])
    mulPairs(ep, xp, yp)
    mulSplit(er, ei, xr, xi, yr, yi)
    mulObjects(eo, xo, yo)
    for k in 0 ..< n:
      sure ep[2 * k] == er[k] and ep[2 * k + 1] == ei[k] and eo[k].re == er[k] and eo[k].im == ei[k]
    if s > 0: line.add ", "
    line.add "{\"n\": " & $n
    let batch = max(1, 10_000 div n)
    template put(name: string; body: untyped) =
      line.add ", \"" & name & "\": " & r2(nsEach(batch, body) / float(n))
    put "add_pairs", (addPairs(ep, xp, yp); sink += ep[n])
    put "add_split", (addFloats(er, xr, yr); addFloats(ei, xi, yi); sink += er[n - 1])
    put "add_objects", (addObjects(eo, xo, yo); sink += eo[n - 1].re)
    put "mul_pairs", (mulPairs(ep, xp, yp); sink += ep[n])
    put "mul_split", (mulSplit(er, ei, xr, xi, yr, yi); sink += er[n - 1])
    put "mul_objects", (mulObjects(eo, xo, yo); sink += eo[n - 1].re)
    put "mul_operator", (mulOperator(eo, xo, yo); sink += eo[n - 1].re)
    put "abs_pairs", (absPairs(f, xp); sink += f[n - 1])
    put "abs_split", (absSplit(f, xr, xi); sink += f[n - 1])
    put "abs_objects", (absObjects(f, xo); sink += f[n - 1])
    put "real_pairs", (realPairs(f, xp, yp); sink += f[n - 1])
    put "real_split", (addFloats(f, xr, yr); sink += f[n - 1])
    put "real_objects", (realObjects(f, xo, yo); sink += f[n - 1])
    # the transform: 1024 numbers, or 2^19 (a power of two near the size), starting again from
    # the same numbers each time so that they do not grow
    var m = 1024
    if n > 1000: m = 524288
    var wr, wi, wp, tr, ti, tp: seq[float]
    newSeq(wr, m div 2); newSeq(wi, m div 2); newSeq(wp, m)
    newSeq(tr, m); newSeq(ti, m); newSeq(tp, 2 * m)
    var wo, tobj: seq[C]
    newSeq(wo, m div 2); newSeq(tobj, m)
    for k in 0 ..< m div 2:
      let angle = -2.0 * PI * float(k) / float(m)
      wr[k] = cos(angle); wi[k] = sin(angle)
      wp[2 * k] = wr[k]; wp[2 * k + 1] = wi[k]
      wo[k] = C(re: wr[k], im: wi[k])
    template refill() =
      for k in 0 ..< m:
        tr[k] = part(k, 3); ti[k] = part(k, 5)
        tp[2 * k] = tr[k]; tp[2 * k + 1] = ti[k]
        tobj[k].re = tr[k]; tobj[k].im = ti[k]
    refill()
    fftPairs(tp, wp); fftSplit(tr, ti, wr, wi); fftObjects(tobj, wo)
    for k in 0 ..< m:
      sure tp[2 * k] == tr[k] and tp[2 * k + 1] == ti[k] and tobj[k].re == tr[k] and tobj[k].im == ti[k]
    line.add ", \"fft_n\": " & $m
    # a browser's clock steps by a tenth of a millisecond, so the short transform is run 150
    # times between two readings; its numbers grow each time, and stay below the largest float
    let runs = if m == 1024: 150 else: 1
    template putFft(name: string; body: untyped) =
      var fastest = 1e30
      for round in 0 ..< (if m == 1024: 60 else: 5):
        refill()
        let start = getMonoTime()
        for again in 0 ..< runs: body
        let took = float((getMonoTime() - start).inNanoseconds) / float(runs)
        if took < fastest: fastest = took
      line.add ", \"" & name & "\": " & r2(fastest / float(m))
    putFft "fft_pairs", fftPairs(tp, wp)
    putFft "fft_split", fftSplit(tr, ti, wr, wi)
    putFft "fft_objects", fftObjects(tobj, wo)
    sink += tp[0] + tr[0] + tobj[0].re
    line.add "}"
  line.add "]}"
  echo line
  sure sink != 1.0e300

run()
