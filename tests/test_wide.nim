## The matrix product in blocks, at each width of register the processor has, gives the bits of the plain loops: on
## floats that are not whole numbers, where the order of the additions shows. Only where the product can be wide
## (Nim 2 on C with gcc or clang, a processor of Intel's or AMD's) and is compiled with the program; elsewhere this
## file has nothing to run.
import nimarray/backends/cpu/product
when wideHere and not defined(nimarrayLibrary):
  import nimarray

  proc same(a, b: Array): bool = a.dtype == b.dtype and a.shape == b.shape and toBool(all(a == b))

  proc check() =
    let rng = randomState(1968)
    let widest = wideLanes()
    var products = 0
    for dtype in [dtFloat64, dtFloat32]:
      for shape in [[12, 2, 12], [12, 12, 12], [13, 7, 9], [17, 3, 40], [24, 5, 16], [47, 9, 11], [48, 2, 12], [49, 31, 33],
                    [96, 4, 16], [97, 6, 17], [100, 257, 35], [200, 513, 50], [5, 2, 30]]:
        let (n, k, m) = (shape[0], shape[1], shape[2])
        let rights = [astype(rng.uniform(-2.0, 2.0, [k, m]), dtype), astype(rng.uniform(-2.0, 2.0, [m, k]), dtype).T]
        let lefts = [astype(rng.uniform(-2.0, 2.0, [n, k]), dtype), astype(rng.uniform(-2.0, 2.0, [k, n]), dtype).T,
                     astype(rng.uniform(-2.0, 2.0, [n, 2 * k + 1]), dtype)[_, 1 .. _ | 2],
                     astype(rng.uniform(-2.0, 2.0, [2, n, k]), dtype)]       # two tables, one over the other
        for left in lefts:
          for right in rights:
            setWideLanes(0)
            let plain = left ∙ right
            for lanes in [4, 8]:
              setWideLanes(lanes)
              doAssert same(plain, left ∙ right), $dtype & " " & $shape & " at " & $wideLanes() & " lanes"
              products += 1
    # a number that is not one: where it lands in a block or a tile must not matter
    let a = rng.uniform(-2.0, 2.0, [30, 20])
    let b = rng.uniform(-2.0, 2.0, [20, 25])
    a[29, 19] = Inf
    b[0, 24] = NaN
    setWideLanes(0)
    let plain = a ∙ b
    setWideLanes(widest)
    let wide = a ∙ b
    doAssert toBool(all((plain == wide) or (isnan(plain) and isnan(wide))))
    doAssert products > 0

  check()
