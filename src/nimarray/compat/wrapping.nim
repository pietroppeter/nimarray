## Sums, differences and products of integers at their own width, wrapping around as NumPy's do.
## A compatibility module (decision 0006). On C, Nim 2 and Nimony have them (`+%` for signed
## integers). In `nim js`, `+%` on an `int8`, an `int16` or an `int32` goes through a BigInt, an
## integer of any size, and is about twenty times slower than the three operators
## JavaScript itself has for 32 bits, so those are asked for by name.

when defined(js):
  proc plus*(a, b: int8): int8 {.importjs: "((# + #) << 24 >> 24)".}
    ## The sum, wrapped around. With `minus` and `times`, for each integer type.
    ##
    ## ```nim
    ## import nimarray/compat/wrapping
    ## echo plus(127'i8, 1'i8), " ", minus(0'u8, 1'u8), " ", times(65536'i32, 65536'i32)
    ## ```
    ## ```text
    ## -128 255 0
    ## ```
  proc minus*(a, b: int8): int8 {.importjs: "((# - #) << 24 >> 24)".}
  proc times*(a, b: int8): int8 {.importjs: "((# * #) << 24 >> 24)".}
  proc plus*(a, b: int16): int16 {.importjs: "((# + #) << 16 >> 16)".}
  proc minus*(a, b: int16): int16 {.importjs: "((# - #) << 16 >> 16)".}
  proc times*(a, b: int16): int16 {.importjs: "((# * #) << 16 >> 16)".}
  proc plus*(a, b: int32): int32 {.importjs: "((# + #) | 0)".}
  proc minus*(a, b: int32): int32 {.importjs: "((# - #) | 0)".}
  proc times*(a, b: int32): int32 {.importjs: "Math.imul(#, #)".}
else:
  proc plus*(a, b: int8): int8 {.inline.} =
    ## The sum, wrapped around. With `minus` and `times`, for each integer type.
    ##
    ## ```nim
    ## import nimarray/compat/wrapping
    ## echo plus(127'i8, 1'i8), " ", minus(0'u8, 1'u8), " ", times(65536'i32, 65536'i32)
    ## ```
    ## ```text
    ## -128 255 0
    ## ```
    result = a +% b
  proc minus*(a, b: int8): int8 {.inline.} =
    ## The difference, wrapped around.
    ##
    ## ```nim
    ## import nimarray/compat/wrapping
    ## echo minus(-128'i8, 1'i8)
    ## ```
    ## ```text
    ## 127
    ## ```
    result = a -% b
  proc times*(a, b: int8): int8 {.inline.} =
    ## The product, wrapped around.
    ##
    ## ```nim
    ## import nimarray/compat/wrapping
    ## echo times(16'i8, 16'i8)
    ## ```
    ## ```text
    ## 0
    ## ```
    result = a *% b
  proc plus*(a, b: int16): int16 {.inline.} = a +% b
  proc minus*(a, b: int16): int16 {.inline.} = a -% b
  proc times*(a, b: int16): int16 {.inline.} = a *% b
  proc plus*(a, b: int32): int32 {.inline.} = a +% b
  proc minus*(a, b: int32): int32 {.inline.} = a -% b
  proc times*(a, b: int32): int32 {.inline.} = a *% b

proc plus*(a, b: int64): int64 {.inline.} = a +% b
proc minus*(a, b: int64): int64 {.inline.} = a -% b
proc times*(a, b: int64): int64 {.inline.} = a *% b
proc plus*(a, b: uint8): uint8 {.inline.} = a + b
proc minus*(a, b: uint8): uint8 {.inline.} = a - b
proc times*(a, b: uint8): uint8 {.inline.} = a * b
proc plus*(a, b: uint16): uint16 {.inline.} = a + b
proc minus*(a, b: uint16): uint16 {.inline.} = a - b
proc times*(a, b: uint16): uint16 {.inline.} = a * b
proc plus*(a, b: uint32): uint32 {.inline.} = a + b
proc minus*(a, b: uint32): uint32 {.inline.} = a - b
proc times*(a, b: uint32): uint32 {.inline.} = a * b
proc plus*(a, b: uint64): uint64 {.inline.} = a + b
proc minus*(a, b: uint64): uint64 {.inline.} = a - b
proc times*(a, b: uint64): uint64 {.inline.} = a * b
