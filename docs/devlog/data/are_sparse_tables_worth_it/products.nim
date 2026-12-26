## What a model that learns by products asks of its table: the two products and its sizes. An `Array` has them, and so has each table of this post. A toy, not a part of the library.
import narry

type Products* = concept
  ## A table that a full one can be multiplied by, on either side.
  proc `∙`(table: Self; w: Array): Array {.raises: ArrayError.}
  proc `∙`(w: Array; table: Self): Array {.raises: ArrayError.}
  proc shape(table: Self): seq[int]
  proc astype(table: Self; dtype: DType): Self {.raises: ArrayError.}
  proc checkRows(table: Self) {.raises: ArrayError.}
