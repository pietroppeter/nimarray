## A logistic regression in float32 beside the same in float64: the nine cases of scikit-learn's, on the CPU backend.
## It needs fit32.patch, which lets the examples keep the dtype they are given. Prints: label | steps in 64 | steps in 32 | why it stopped | how far apart the coefficients, as a part of the largest | same classes
import std/strformat
import narry
import ../../../../tools/referee
import ../../../../reference/scikit_learn/logistic_regression as theirs
import ../../../../examples/scikit_learn/logistic_regression
import ../../../../examples/scipy/optimize
import ../../../../tests/answers
let file = parseReference(logisticRegressionCases)
for c in file.cases:
  proc fitted(d: DType): FittedLogisticRegression =
    logisticRegression(alpha = arg(c, "alpha").floatValue, fitIntercept = arg(c, "intercept").boolValue, tol = arg(c, "tol").floatValue,
      maxIter = arg(c, "maxSteps").intValue).fit(astype(given(c, "X", bkCpu), d), given(c, "y", bkCpu))
  let (a, b) = (fitted(dtFloat64), fitted(dtFloat32))
  let new = given(c, "new", bkCpu)
  let apart = number(max(abs(a.coef - b.coef))) / number(max(abs(a.coef)))
  let theirs = number(max(abs(a.coef - wanted(c, "lowestCoef", bkCpu)))) / number(max(abs(a.coef)))
  let mine = number(max(abs(b.coef - wanted(c, "lowestCoef", bkCpu)))) / number(max(abs(a.coef)))
  echo &"{c.label} | {a.nIter} | {b.nIter} | {b.why} | {apart:.1e} | from the lowest: {theirs:.1e} {mine:.1e} | {toBool(all(a.predict(new) == b.predict(astype(new, dtFloat32))))} | {dtype(b.coef)}"
