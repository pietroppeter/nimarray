## port-part-of: numpy/_core/src/multiarray/shape.c
## The rule NumPy uses to reshape without a copy (`_attempt_nocopy_reshape`, C order only),
## with strides counted in items. NumPy is BSD-3-Clause: see NOTICE at the root. It came into
## the repository with the side quest *Pictures of an array*, which checked it against NumPy on
## 1720 chains of operations; the tests of the CPU backend run the same chains.

proc reshapedStrides*(shape, strides, newShape: seq[int]; ok: var bool): seq[int] =
  ## The strides that read the same memory in the shape `newShape`, when there are such
  ## strides: `ok` says so. When there are none, a reshape has to copy. The two shapes hold
  ## the same number of items, and at least one: who calls has checked.
  ##
  ## ```nim
  ## var ok = false
  ## echo reshapedStrides(@[3, 4], @[4, 1], @[2, 6], ok), " ", ok
  ## discard reshapedStrides(@[4, 3], @[1, 4], @[12], ok)   # a transposed table
  ## echo ok
  ## ```
  ## ```text
  ## @[6, 1] true
  ## false
  ## ```
  ok = true
  result = newSeq[int](newShape.len)
  # Axes of length 1 are dropped from the old shape: their strides do not matter.
  var oldDims: seq[int] = @[]
  var oldStrides: seq[int] = @[]
  for k in 0 ..< shape.len:
    if shape[k] != 1:
      oldDims.add shape[k]
      oldStrides.add strides[k]
  # oi to oj and ni to nj are the old axes and the new axes worked on together: a run of
  # old axes and a run of new axes that hold the same number of items.
  var oi = 0
  var oj = 1
  var ni = 0
  var nj = 1
  while ni < newShape.len and oi < oldDims.len:
    var np = newShape[ni]
    var op = oldDims[oi]
    while np != op:
      if np < op:
        np = np * newShape[nj]
        inc nj
      else:
        op = op * oldDims[oj]
        inc oj
    # The old axes of the run can be merged only when walking them is one even walk.
    for k in oi ..< oj - 1:
      if oldStrides[k] != oldDims[k + 1] * oldStrides[k + 1]:
        ok = false
        return
    # The last new axis of the run steps like the last old one; the others step over it.
    result[nj - 1] = oldStrides[oj - 1]
    var nk = nj - 1
    while nk > ni:
      result[nk - 1] = result[nk] * newShape[nk]
      dec nk
    ni = nj
    inc nj
    oi = oj
    inc oj
  # New axes of length 1 at the end take the last stride.
  var last = 1
  if ni >= 1: last = result[ni - 1]
  for k in ni ..< newShape.len:
    result[k] = last
