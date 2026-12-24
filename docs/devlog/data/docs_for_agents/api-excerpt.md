# nimarray: reference (an excerpt of the sketch: three names of nimarray/functions)

## add

```nim
proc add(x1, x2: Array): Array
```

The sum of each pair of elements. Integers wrap around, as NumPy's do. Two shapes that
differ broadcast, as in every function of two arrays: a column and a row make a table.

```nim
echo add(asarray(@[1.0, 2.0]), asarray(@[0.5, 0.5]))
echo add(asarray(@[127], dtInt8), asarray(@[1], dtInt8))
echo add(reshape(asarray(@[10, 20]), @[2, 1]), asarray(@[1, 2, 3]))
```
```text
[1.5, 2.5]
[-128]
[[11, 12, 13], [21, 22, 23]]
```

## sum

```nim
proc sum(x: Array; keepdims: bool = false): Array
proc sum(x: Array; axis: int; keepdims: bool = false): Array
proc sum(x: Array; axis: seq[int]; keepdims: bool = false): Array
```

The sum of the elements: of all of them, or along the axis or the axes given, and
`keepdims` keeps those axes with a length of 1. The standard's `sum`. Small integers are
added as `int64` (unsigned ones as `uint64`), as in NumPy, so the sum does not wrap
around. Floats are added in NumPy's order, in pairs, and have its bits.

```nim
let a = asarray(@[@[1, 2, 3], @[4, 5, 6]])
echo sum(a), " ", sum(a, axis = 0), " ", sum(a, axis = 1, keepdims = true)
echo sum(asarray(@[100, 100], dtInt8)), " ", dtype(sum(asarray(@[100, 100], dtInt8)))
```
```text
21 [5, 7, 9] [[6], [15]]
200 dtInt64
```

## matmul

```nim
proc matmul(x1, x2: Array): Array
```

The matrix product: each element of the answer is a row of `x1` times a column of
`x2`. The standard's `matmul` (Python's `@`; NumPy's older name is `dot`). `(n, k)`
times `(k, m)` is `(n, m)`; an array with one axis is a row on the left and a column on
the right; axes before the last two broadcast. Whole numbers have NumPy's values. For
other floats NumPy hands the work to a BLAS library, which adds in another order: the
answers agree to a few units in the last place.

```nim
let a = asarray(@[@[1.0, 2.0], @[3.0, 4.0]])
echo matmul(a, a), " ", matmul(a, asarray(@[1.0, 1.0])), " ", matmul(asarray(@[1, 2]), asarray(@[3, 4]))
```
```text
[[7.0, 10.0], [15.0, 22.0]] [3.0, 7.0] 11
```
