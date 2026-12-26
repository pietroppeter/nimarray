## What the post shows of the library and of its examples, as they were on 26 December 2026. Copied, not compiled.

# ---- examples/scikit_learn/logistic_regression.nim

proc slopesAndLoss(X, Y, w: Array; s: LogisticRegression): Array {.raises: ArrayError.} =
  ## How surprised the coefficients `w` are by the classes, plus the penalty: the slope along each of them, and the loss
  ## itself last. In one array, because on a GPU each array that is read is a wait. `Y` has a 1 where a row
  ## is of a class; `w` has a row for each column of `Y`, the intercept last.
  let n = float(shape(X)[0])
  let d = shape(X)[1]
  let coef = w[_, 0 ..< d]
  var z = X ∙ coef.T
  if s.fitIntercept: z = z + w[_, d]
  # the logarithm for the loss and the probabilities for the slope, from the same exponentials
  let two = shape(Y)[1] == 1
  let (total, chances) = if two: logaddexpAndExpit(z) else: logsumexpAndSoftmax(z, axis = 1)
  let surprise = total - (if two: Y * z else: sum(Y * z, axis = 1, keepdims = true))
  let off = chances - Y
  let value = sum(surprise) / n + s.alpha / (2.0 * n) * sum(coef * coef)
  var slopes = (off.T ∙ X + s.alpha * coef) / n
  if s.fitIntercept:
    slopes = concat([slopes, sum(off, axis = 0, keepdims = true).T / n], axis = 1)
  result = concat([reshape(slopes, [-1]), reshape(value, [1])])

# the walk, in `fit`
  # the optimiser reads its few numbers all the time, so they stay with the processor; the rows stay where they are
  var w = lbfgs(zeros(k * p, dtype(rows), bkCpu), gtol = s.tol, ftol = 64.0 * 2.220446049250313e-16,
                maxiter = s.maxIter, maxls = 50)
  while w.why == walking:
    let seen = to(slopesAndLoss(rows, Y, to(reshape(w.x, [k, p]), backend(rows)), s), bkCpu)
    w.tell(toFloat(seen[^1]), seen[0 ..< k * p])

# ---- examples/scipy/optimize.nim

proc seen(w: Descent; fun, t, slopeHere: float): float {.raises: ArrayError.} =
  ## The function at the end of a step of length `t`. With `float32` numbers a step near the bottom changes the function by less than its
  ## last digits can say, and the search would believe that the ground is flat. The slopes at both ends still know
  ## how far down it went: the mean of the two, times the length. With `float64` it is what it was told, as in SciPy.
  result = fun
  let digits = finfo(dtype(w.x)).eps
  if digits > 1e-10 and abs(fun - w.fun0) <= 16.0 * digits * max(abs(fun), abs(w.fun0)):
    result = w.fun0 + t * (w.slope0 + slopeHere) / 2.0

# ---- src/narry/backends/gpu.nim

proc gpuToCpu*(a: GpuArray): CpuArray {.canFail.} =
  ## The numbers on the CPU backend, for whoever asked to write as they like. This waits for the GPU.
  let c = onCpu(a)
  if a.buf.numbers.here.len == 0 and c.offset == 0 and size(c.shape) == bufferLen(c.buf):      # nobody else has these
    result = CpuArray(buf: c.buf, dt: c.dt, shape: c.shape, strides: c.strides, offset: 0, readOnly: false)
  else: result = copy(c)

proc gpuFromCpu*(c: CpuArray): GpuArray {.canFail.} =
  ## An array of the CPU backend, copied into the GPU's memory.
  result = sent(c)
  if result.buf.numbers.here.len > 0: result.buf.numbers.here = @[]      # `sent` may have kept the caller's own buffer, which can be written
# the end of the file
