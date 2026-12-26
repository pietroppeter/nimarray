## The walk of the fit with uneven columns, step by step: how far the coefficients are from the lowest point after 1, 2, 3, ... steps.
## Run as it is, and with the examples as they were before this step (`git worktree add old 75964cee`): walk.txt has both.
## Prints: dtype | steps | the largest distance, as a part of the largest coefficient | the loss, all its digits | why it stopped
import std/strformat
import narry
import ../../../../tools/referee
import ../../../../reference/scikit_learn/logistic_regression as theirs
import ../../../../examples/scikit_learn/logistic_regression
import ../../../../tests/answers
for c in parseReference(logisticRegressionCases).cases:
  if c.label != "uneven-columns": continue
  let lowest = wanted(c, "lowestCoef", bkCpu)
  for d in [dtFloat64, dtFloat32]:
    var steps = 1
    while true:
      let m = logisticRegression(alpha = arg(c, "alpha").floatValue, tol = arg(c, "tol").floatValue, maxIter = steps)
        .fit(astype(given(c, "X", bkCpu), d), given(c, "y", bkCpu))
      let off = number(max(abs(m.coef - lowest))) / number(max(abs(lowest)))
      echo &"{dtype(m.coef)} | {steps} | {off:.3e} | {m.why}"
      if m.nIter < steps or m.converged: break
      inc steps
