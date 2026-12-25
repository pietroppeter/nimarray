## The functions of `scipy.special` that a logistic regression stands on, written with nimarray: from any number to a
## probability and back to its logarithm, for one number (`expit`, `logExpit`) and for a row of them (`softmax`,
## `logsumexp`). Item by item or along an axis, and good for very large numbers, for infinities and for NaN, where the
## formula of a textbook overflows. Names are SciPy's in camelCase, and so are the answers (tests/test_fits.nim).
import nimarray

proc expit*(x: Array): Array {.raises: ArrayError.} = 1.0 / (1.0 + exp(-x))
  ## The logistic function: 0 becomes a half, a large number almost 1, a very negative one almost 0.

proc logExpit*(x: Array): Array {.raises: ArrayError.} = -logaddexp(0.0, -x)
  ## The logarithm of `expit`, also where `expit` is 0 or 1 as a float.

proc largest(x: Array; axis: int): Array {.raises: ArrayError.} =
  ## The largest along an axis, to be taken out before an `exp`; 0 where it is infinite, since taking an infinity out of itself is NaN.
  let top = max(x, axis = axis, keepdims = true)
  result = where(isfinite(top), top, 0.0)

proc logsumexp*(x: Array; axis: int; keepdims = false): Array {.raises: ArrayError.} =
  ## The logarithm of the sum of the exponentials along an axis.
  let top = largest(x, axis)
  result = log(sum(exp(x - top), axis = axis, keepdims = true)) + top
  if not keepdims: result = squeeze(result, axis = axis)

proc logsumexp*(x: Array): Array {.raises: ArrayError.} = logsumexp(reshape(x, [-1]), axis = 0)
  ## The same, of all the numbers.

proc softmax*(x: Array; axis: int): Array {.raises: ArrayError.} =
  ## The numbers along an axis as probabilities: each is positive, and together they are 1.
  let e = exp(x - largest(x, axis))
  result = e / sum(e, axis = axis, keepdims = true)

# ---- two answers for one exp

proc logsumexpAndSoftmax*(x: Array; axis: int): tuple[total, chances: Array] {.raises: ArrayError.} =
  ## `logsumexp`, with its axis kept as 1, and `softmax`. Together they take the exponentials once: a loss needs one of
  ## them and its slope the other, and in a fit the exponentials are what costs.
  let top = largest(x, axis)
  let e = exp(x - top)
  let all = sum(e, axis = axis, keepdims = true)
  result = (total: log(all) + top, chances: e / all)

proc logaddexpAndExpit*(x: Array): tuple[total, chances: Array] {.raises: ArrayError.} =
  ## `logaddexp(0, x)` and `expit(x)`, from one exponential, of a number that is never above 0.
  let e = exp(-abs(x))
  let whole = 1.0 + e
  result = (total: maximum(x, 0.0) + log1p(e), chances: where(x > 0.0, 1.0, e) / whole)
