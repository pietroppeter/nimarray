## A toy that follows two documents about the first Fortran, for the post The first arrays:
## where the manual of 15 October 1956 says an array is stored ("Arrangement of Arrays in
## Storage"), and what the Relabel formula of the report of 10 November 1954 would have done.
## It is a toy of this post: nothing here is in the library. It compiles on Nim 2, on Nimony
## and on JavaScript (check.nim).
import std/assertions

proc size*(dimensions: seq[int]): int =
  ## How many quantities `DIMENSION A(m, n, p)` sets aside: the product of the dimensions.
  result = 1
  for d in dimensions: result = result * d

proc steps*(dimensions: seq[int]): seq[int] =
  ## How far the place of an element moves when one subscript grows by one. The first
  ## subscript varies most rapidly, so its step is 1; the second moves a whole column; the
  ## third a whole sheet. Backus called this "adding an appropriate constant to the address
  ## of the preceding reference"; today the same numbers are the strides of the array.
  result = @[]
  var step = 1
  for d in dimensions:
    result.add step
    step = step * d

proc place*(dimensions, subscripts: seq[int]): int =
  ## The place of `A(i, j, k)` in the sequence the manual gives, counted from 1: `A(1, 1, 1)`
  ## is at 1, and the smallest subscript is 1.
  assert dimensions.len == subscripts.len and dimensions.len in 1 .. 3   # "1, 2, or 3 subscripts"
  let s = steps(dimensions)
  result = 1
  for axis in 0 ..< dimensions.len:
    assert subscripts[axis] in 1 .. dimensions[axis]
    result = result + (subscripts[axis] - 1) * s[axis]

proc sequence*(dimensions: seq[int]): seq[seq[int]] =
  ## The subscripts of every element, in the order of storage.
  result = newSeq[seq[int]](size(dimensions))
  var subscripts = newSeq[int](dimensions.len)
  for axis in 0 ..< dimensions.len: subscripts[axis] = 1
  for n in 0 ..< result.len:
    result[place(dimensions, subscripts) - 1] = subscripts
    var axis = 0                     # the next subscripts, the first one fastest
    while axis < dimensions.len:
      if subscripts[axis] < dimensions[axis]:
        subscripts[axis] = subscripts[axis] + 1
        break
      subscripts[axis] = 1
      axis = axis + 1

proc location*(dimensions, subscripts: seq[int]; first: int): int =
  ## The location in the machine: "All arrays are stored backwards in storage", so the
  ## sequence runs towards smaller locations from `first`, the location of `A(1, 1, 1)`.
  first - (place(dimensions, subscripts) - 1)

proc relabelled*(length, newFirst, subscript: int): int =
  ## The Relabel formula of 1954, which was never built: after `Relabel a(newFirst)` on a
  ## vector of `length` elements, a reference to `a(subscript)` means the old element this
  ## returns. The elements do not move: only their labels turn.
  (subscript - 1 + newFirst - 1) mod length + 1
