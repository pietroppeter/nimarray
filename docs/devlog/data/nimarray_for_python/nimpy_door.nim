## nimlang's way: the same door as a Python module, made with nimpy.
##
##   nimlang build-ext nimpy_door.nim
import std/[json, strutils]
import nimpy
import door

template guarded(body: untyped): untyped =
  ## nimpy hands an exception of Nim to Python as one of Python's; its message is kept.
  try: body
  except ArrayError as e: raise newException(ValueError, e.msg)

proc call(name: string; handles: seq[int]; params: string): seq[int] {.exportpy.} =
  guarded:
    var arrays: seq[Array]
    for h in handles: arrays.add held(h)
    for a in door.call(name, arrays, if params.len == 0: newJObject() else: parseJson(params)): result.add handle(a)
proc from_address(dtype: string; shape: seq[int]; data: int; backend: string): int {.exportpy.} =
  guarded: result = handle(fromBytes(dtypeOf(dtype), shape, cast[pointer](data), backendNamed(backend)))
proc read(x, target: int) {.exportpy.} =
  guarded: toBytes(held(x), cast[pointer](target))
proc describe(x: int): tuple[dtype: int, shape: seq[int], backend: int] {.exportpy.} =
  (ord(dtype(held(x))), shape(held(x)), ord(backend(held(x))))
proc free(x: int) {.exportpy.} = release(x)
proc backends(): seq[string] {.exportpy.} = everyBackend.split(",")
