## What every model asks of the rows it is given.
import nimarray

proc checkedRows*(X: Array; columns = -1): Array {.raises: ArrayError.} =
  ## `X` as floats: a table of finite numbers with a row or more, and, when `columns` is said, with that many columns.
  if ndim(X) != 2: fail("X has " & $ndim(X) & " axes, and must have two: rows and columns")
  if size(X) == 0: fail("X is empty")
  if columns >= 0 and shape(X)[1] != columns: fail("X has " & $shape(X)[1] & " columns, and the model learnt from " & $columns)
  if not toBool(all(isfinite(X))): fail("X has a NaN or an infinity")
  result = if isdtype(dtype(X), "real floating"): X else: astype(X, dtFloat64)
