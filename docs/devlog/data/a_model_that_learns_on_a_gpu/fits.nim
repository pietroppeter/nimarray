## Times the logistic regression and the PCA of examples/ on the processor and on the GPU, on the same numbers.
##
##   sh tools/gpu.sh r -d:release docs/devlog/data/a_model_that_learns_on_a_gpu/fits.nim [ROWS,ROWS...]
##
## With a folder build/fits it leaves its tables there, and sklearns.py times scikit-learn on them.
## Prints: what | rows | columns | classes | backend and dtype | milliseconds, the best of three | steps | waits | kernels | asked of the processor
import std/[monotimes, os, strformat, strutils, times]
import narry
import narry/backends/gpu
import ../../../../examples/scikit_learn/[logistic_regression, pca]

proc table(rows, columns, classes: int): (Array, Array) =
  ## Rows of normal numbers, and a class for each: the highest of `classes` scores, with some noise.
  let r = randomState(rows + columns)
  let X = astype(reshape(r.standardNormal(rows * columns), [rows, columns]), dtFloat32)
  let w = astype(reshape(r.standardNormal(columns * classes), [columns, classes]), dtFloat32)
  let noise = astype(reshape(r.standardNormal(rows * classes), [rows, classes]), dtFloat32)
  result = (X, astype(argmax(X ∙ w + 2.0 * noise, axis = 1), dtInt32))

proc show(what, kind: string; rows, columns, classes, steps: int; best: float; before, after: GpuCounts) =
  echo &"{what} | {rows} | {columns} | {classes} | {kind} | {best:.2f} | {steps} | {after.waits - before.waits} | {after.kernels - before.kernels} | {after.byProcessor - before.byProcessor}"

template timed(what, kind: string; rows, columns, classes: int; body: untyped) =
  ## `body` gives how many steps it took.
  var best = 1e9
  var steps = 0
  var before, after = gpuCounts()
  for round in 1 .. 3:
    before = gpuCounts()
    let start = getMonoTime()
    steps = body
    best = min(best, float((getMonoTime() - start).inMicroseconds) / 1000)
    after = gpuCounts()
  show(what, kind, rows, columns, classes, steps, best, before, after)

proc save(name: string; a: Array) =
  ## The numbers as they are in memory, for `sklearns.py`.
  let v = values(a)
  let f = open(name, fmWrite)
  for x in v.f:
    var y = float32(x)
    discard f.writeBuffer(addr y, 4)
  for x in v.i:
    var y = int32(x)
    discard f.writeBuffer(addr y, 4)
  close(f)

proc main() =
  gpuPatience(1_000_000)
  let sizes = if paramCount() > 0: paramStr(1).split(',') else: @["1000", "10000", "100000", "1000000"]
  for given in sizes:
    let rows = parseInt(given)
    for (columns, classes) in [(32, 2), (32, 8), (256, 2)]:
      if rows * columns > 64_000_000: continue
      let (X, y) = table(rows, columns, classes)
      if dirExists("build/fits"):
        save(&"build/fits/X-{rows}-{columns}-{classes}", X)
        save(&"build/fits/y-{rows}-{columns}-{classes}", y)
      let (gX, gy) = (to(X, bkGpu), to(y, bkGpu))
      let model = logisticRegression()
      timed("regression", "cpu float32", rows, columns, classes, model.fit(X, y).nIter)
      if rows <= 100_000:
        let wide = astype(X, dtFloat64)
        timed("regression", "cpu float64", rows, columns, classes, model.fit(wide, y).nIter)
      timed("regression", "gpu float32", rows, columns, classes, model.fit(gX, gy).nIter)
      timed("regression", "gpu float32, the trip too", rows, columns, classes, model.fit(to(X, bkGpu), to(y, bkGpu)).nIter)
      if classes == 2:
        timed("pca", "cpu float32", rows, columns, 0, pca(8).fit(X).nComponents)
        timed("pca", "gpu float32", rows, columns, 0, pca(8).fit(gX).nComponents)
      flushFile stdout
  echo gpuName()
main()
