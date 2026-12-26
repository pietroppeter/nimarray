## Internal: the matrix product of two tables in blocks, with a kernel as wide as the processor's registers. For Nim 2
## on C with gcc or clang, on a processor of Intel's or AMD's with 64 bits; everything else keeps the loops of
## `product.nim`.
##
## The way is Goto's, as BLIS and Mamy Ratsimbazafy's Laser tell it (the posts A matrix product that fits the cache and
## A product as wide as the processor): the steps of `k` go a block at a time, a block of each table is copied in the
## order in which it will be read, and a small kernel makes a tile of the answer at a time, which stays in the
## processor's registers for all the steps of the block. A register holds four `float64` on a processor with AVX2 and
## eight on one with AVX-512, and the program asks the processor it runs on which it has. No instruction is named and
## there is no assembly: the registers are the C compiler's vector types.
##
## Every item of the answer still takes its products from the first to the last, each one rounded and each sum rounded
## (`compat/contraction.nim`), so the bits are the ones of the other loops.
when not defined(nimony) and not defined(js):   # Nimony reads a module that is imported under a `when`, whatever it says
  import ../../compat/[rows, contraction]

  {.emit: """/*INCLUDESECTION*/
  #define NIMARRAY_LANES(name, of, n) \
    typedef of name __attribute__((vector_size(sizeof(of) * n))); \
    typedef of name##InMemory __attribute__((vector_size(sizeof(of) * n), aligned(sizeof(of)), may_alias));
  NIMARRAY_LANES(NimarrayFour, double, 4)
  NIMARRAY_LANES(NimarrayEight, double, 8)
  NIMARRAY_LANES(NimarrayFour32, float, 8)
  NIMARRAY_LANES(NimarrayEight32, float, 16)
  #define nimarrayTakeFour(p) (*(NimarrayFourInMemory*)(p))
  #define nimarrayTakeEight(p) (*(NimarrayEightInMemory*)(p))
  #define nimarrayTakeFour32(p) (*(NimarrayFour32InMemory*)(p))
  #define nimarrayTakeEight32(p) (*(NimarrayEight32InMemory*)(p))
  #define nimarrayPutFour(p, v) *(NimarrayFourInMemory*)(p) = v
  #define nimarrayPutEight(p, v) *(NimarrayEightInMemory*)(p) = v
  #define nimarrayPutFour32(p, v) *(NimarrayFour32InMemory*)(p) = v
  #define nimarrayPutEight32(p, v) *(NimarrayEight32InMemory*)(p) = v
  #define nimarrayAddTimes(t, a, b) t += (a) * (b)
  """.}

  type
    Four {.importc: "NimarrayFour", nodecl, bycopy.} = object
    Eight {.importc: "NimarrayEight", nodecl, bycopy.} = object
    Four32 {.importc: "NimarrayFour32", nodecl, bycopy.} = object
    Eight32 {.importc: "NimarrayEight32", nodecl, bycopy.} = object

  proc takeFour(p: ptr float64): Four {.importc: "nimarrayTakeFour", nodecl.}
  proc takeEight(p: ptr float64): Eight {.importc: "nimarrayTakeEight", nodecl.}
  proc takeFour32(p: ptr float32): Four32 {.importc: "nimarrayTakeFour32", nodecl.}
  proc takeEight32(p: ptr float32): Eight32 {.importc: "nimarrayTakeEight32", nodecl.}
  proc put(p: ptr float64; v: Four) {.importc: "nimarrayPutFour", nodecl.}
  proc put(p: ptr float64; v: Eight) {.importc: "nimarrayPutEight", nodecl.}
  proc put(p: ptr float32; v: Four32) {.importc: "nimarrayPutFour32", nodecl.}
  proc put(p: ptr float32; v: Eight32) {.importc: "nimarrayPutEight32", nodecl.}
  proc addTimes[V, T](t: V; a: T; b: V) {.importc: "nimarrayAddTimes", nodecl.}

  const
    deep = 256     ## how many steps of `k` go in a block
    high = 96      ## how many rows of the left table go in a block: a multiple of both heights of a tile
    tallFour = 6   ## rows of a tile: twelve registers of the sixteen there are hold it
    tallEight = 12 ## and twenty-four of the thirty-two

  {.push checks: off.}

  template kernelOf(name, take: untyped; V, T: typedesc; lanes, tall: int; target: string) =
    proc name(steps: int; x: Row[T]; xAt: int; y: Row[T]; yAt: int; z: Row[T]; zAt, zDown: int)
        {.codegenDecl: "__attribute__((target(\"" & target & "\"))) $# $#$#", noinline.} =
      ## A tile of the answer, `tall` rows by two registers, is taken out of `z`, takes `steps` products for each of its
      ## items, and is put back. The copies lie as they are read: `tall` numbers of `x` for a step, then the next.
      var t {.noinit.}: array[tall, array[2, V]]
      for r in 0 ..< tall:
        for c in 0 ..< 2: t[r][c] = take(addr z[zAt + r * zDown + c * lanes])
      var i = xAt
      var j = yAt
      for step in 0 ..< steps:
        let b0 = take(addr y[j])
        let b1 = take(addr y[j + lanes])
        for r in 0 ..< tall:
          let a = x[i + r]
          addTimes(t[r][0], a, b0)
          addTimes(t[r][1], a, b1)
        i = i + tall
        j = j + 2 * lanes
      for r in 0 ..< tall:
        for c in 0 ..< 2: put(addr z[zAt + r * zDown + c * lanes], t[r][c])

  kernelOf(tileFour, takeFour, Four, float64, 4, tallFour, "avx2")
  kernelOf(tileEight, takeEight, Eight, float64, 8, tallEight, "avx512f")
  kernelOf(tileFour32, takeFour32, Four32, float32, 8, tallFour, "avx2")
  kernelOf(tileEight32, takeEight32, Eight32, float32, 16, tallEight, "avx512f")

  template blocksOf(name, kernel: untyped; T: typedesc; tall, wide: int) =
    proc name(n, k, m: int; x: Row[T]; xAt, xr, xc: int; y: Row[T]; yAt, yr, yc: int; z: Row[T]; zAt: int) =
      ## The whole product around a kernel: `x` is `n` by `k` from `xAt`, with `xr` to its next row and `xc` to its next
      ## column, `y` is `k` by `m` likewise, and the answer lies row after row from `zAt`.
      for at in 0 ..< n * m: z[zAt + at] = T(0)
      var left = unwritten[T]((min(high, n) + tall) * min(deep, k))
      var right = unwritten[T]((m + wide) * min(deep, k))
      var spare = unwritten[T](tall * wide)
      let xs = rowToWrite(left)
      let ys = rowToWrite(right)
      let edge = rowToWrite(spare)
      var i = 0
      while i < k:                                              # a block of steps
        let steps = min(deep, k - i)
        var to = 0
        var c = 0
        while c < m:                                            # the right table, in slices of `wide` columns
          let full = c + wide <= m
          for s in 0 ..< steps:
            let at = yAt + (i + s) * yr + c * yc
            if full:
              for q in 0 ..< wide: ys[to + q] = y[at + q * yc]
            else:
              for q in 0 ..< wide: ys[to + q] = (if c + q < m: y[at + q * yc] else: T(0))
            to = to + wide
          c = c + wide
        var r = 0
        while r < n:                                            # a block of rows of the left table
          let rows = min(high, n - r)
          to = 0
          var q = 0
          while q < rows:                                       # in slices of `tall` rows
            let full = q + tall <= rows
            for s in 0 ..< steps:
              let at = xAt + (r + q) * xr + (i + s) * xc
              if full:
                for a in 0 ..< tall: xs[to + a] = x[at + a * xr]
              else:
                for a in 0 ..< tall: xs[to + a] = (if q + a < rows: x[at + a * xr] else: T(0))
              to = to + tall
            q = q + tall
          c = 0
          while c < m:                                          # a slice of the right table
            q = 0
            while q < rows:                                     # a slice of the left one: a tile of the answer
              let at = zAt + (r + q) * m + c
              if q + tall <= rows and c + wide <= m:
                kernel(steps, xs, q * steps, ys, c * steps, z, at, m)
              else:
                # a tile that hangs over the edge is made aside, and the part inside is copied
                for a in 0 ..< min(tall, rows - q):
                  for b in 0 ..< min(wide, m - c): edge[a * wide + b] = z[at + a * m + b]
                kernel(steps, xs, q * steps, ys, c * steps, edge, 0, wide)
                for a in 0 ..< min(tall, rows - q):
                  for b in 0 ..< min(wide, m - c): z[at + a * m + b] = edge[a * wide + b]
              q = q + tall
            c = c + wide
          r = r + high
        i = i + deep

  blocksOf(blocksFour, tileFour, float64, tallFour, 8)
  blocksOf(blocksEight, tileEight, float64, tallEight, 16)
  blocksOf(blocksFour32, tileFour32, float32, tallFour, 16)
  blocksOf(blocksEight32, tileEight32, float32, tallEight, 32)

  {.pop.}

  proc registers(): int =
    ## How many `float64` a register of this processor holds, for these kernels: 8, 4, or 0 for a processor that has
    ## neither kind.
    var eight {.noinit.}, four {.noinit.}: cint
    {.emit: [eight, " = __builtin_cpu_supports(\"avx512f\"); ", four, " = __builtin_cpu_supports(\"avx2\");"].}
    result = (if eight != 0: 8 elif four != 0: 4 else: 0)

  let found = registers()
  var lanes = found

  proc wideLanes*(): int {.inline.} = lanes
    ## The width the product works at: 8, 4 or 0 (the loops of `product.nim`).

  proc setWideLanes*(wanted: int) =
    ## Narrows the product, for a test or a measurement: 8, 4 or 0. Never wider than the processor is.
    lanes = (if wanted >= 8 and found >= 8: 8 elif wanted >= 4 and found >= 4: 4 else: 0)

  proc wideTall*(): int {.inline.} = (if lanes == 0: high(int) else: 2 * tallFour)
    ## The fewest rows the left table must have for the product to go in blocks: two tiles. With fewer, copying the
    ## right table costs more than the kernel gains.

  proc wideProduct*(n, k, m: int; x: Row[float64]; xAt, xr, xc: int; y: Row[float64]; yAt, yr, yc: int;
                    z: Row[float64]; zAt: int) =
    ## The product of two tables of `float64`, at the width of `wideLanes`, which is not 0. A small
    ## answer takes the narrower kernel, whose tile is half as tall and half as wide: fewer of its tiles hang over the edge.
    if lanes == 8 and n >= 4 * tallEight and m >= tallEight: blocksEight(n, k, m, x, xAt, xr, xc, y, yAt, yr, yc, z, zAt)
    else: blocksFour(n, k, m, x, xAt, xr, xc, y, yAt, yr, yc, z, zAt)

  proc wideProduct*(n, k, m: int; x: Row[float32]; xAt, xr, xc: int; y: Row[float32]; yAt, yr, yc: int;
                    z: Row[float32]; zAt: int) =
    ## The same for `float32`, whose registers hold twice as many.
    if lanes == 8 and n >= 4 * tallEight and m >= tallEight: blocksEight32(n, k, m, x, xAt, xr, xc, y, yAt, yr, yc, z, zAt)
    else: blocksFour32(n, k, m, x, xAt, xr, xc, y, yAt, yr, yc, z, zAt)
