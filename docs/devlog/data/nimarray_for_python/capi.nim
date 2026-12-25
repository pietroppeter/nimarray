## nimaki's way: a C ABI, for ctypes or for anything that can call C. No Python is needed to
## build it, and none is named in it.
import std/json
import door

var lastError {.threadvar.}: string

template guarded(body: untyped): cint =
  ## An error does not cross the door: the answer is -1, and `na_error` has the message.
  try:
    body
  except CatchableError as e:
    lastError = e.msg
    cint(-1)

{.push exportc, cdecl, dynlib.}
proc na_error(): cstring = lastError.cstring

proc na_backends(): cstring = everyBackend.cstring

proc na_call(name: cstring; xs: ptr UncheckedArray[int]; n: cint; params: cstring;
             answers: ptr UncheckedArray[int]; room: cint): cint =
  ## The number of answers, and their handles in `answers`; -1 for an error.
  guarded:
    var arrays: seq[Array]
    for i in 0 ..< n: arrays.add held(xs[i])
    let got = call($name, arrays, if params.isNil: newJObject() else: parseJson($params))
    if got.len > room: fail("too many answers")
    for i, a in got: answers[i] = handle(a)
    cint(got.len)

proc na_from(dtype: cstring; ndim: cint; shape: ptr UncheckedArray[int]; data: pointer; backend: cstring; answer: ptr int): cint =
  guarded:
    var s: seq[int]
    for i in 0 ..< ndim: s.add shape[i]
    answer[] = handle(fromBytes(dtypeOf($dtype), s, data, backendNamed($backend)))
    0
proc na_read(x: int; target: pointer): cint =
  guarded:
    toBytes(held(x), target)
    0
proc na_ndim(x: int): cint = cint(ndim(held(x)))
proc na_dtype(x: int): cint = cint(ord(dtype(held(x))))
proc na_backend(x: int): cint = cint(ord(backend(held(x))))
proc na_shape(x: int; target: ptr UncheckedArray[int]) =
  for i, n in shape(held(x)): target[i] = n
proc na_free(x: int) = release(x)
{.pop.}
