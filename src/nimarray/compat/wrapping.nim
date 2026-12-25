## Internal: sums, differences and products of integers at their own width, wrapping around as NumPy's do.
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

# ---- From one width to another
#
# `wrappedInt8(x)` is an integer of any type as an int8, wrapped around, and so on for the
# eight widths; `wholeInt8(x)` a float that is known to fit, its fraction cut off. In `nim js` an
# integer of 64 bits is a BigInt and a narrower one a plain number, and going through a BigInt
# costs about fifty nanoseconds: the operators for 32 bits are asked for by name here too.

when defined(js):
  proc wholeInt8*(x: float): int8 {.importjs: "(# << 24 >> 24)".}
    ## A float that fits, as an integer: its fraction is cut off.
    ##
    ## ```nim
    ## import nimarray/compat/wrapping
    ## echo wholeInt8(-3.7), " ", wholeUint8(200.2)
    ## ```
    ## ```text
    ## -3 200
    ## ```
  proc smallInt8[S](x: S): int8 {.importjs: "(# << 24 >> 24)".}
  proc largeInt8[S](x: S): int8 {.importjs: "Number(BigInt.asIntN(8, #))".}
  proc wrappedInt8*[S](x: S): int8 {.inline.} =
    ## An integer of any type as one of 8 bits, wrapped around.
    ##
    ## ```nim
    ## import nimarray/compat/wrapping
    ## echo wrappedInt8(200'u8), " ", wrappedUint8(-1'i64)
    ## ```
    ## ```text
    ## -56 255
    ## ```
    when S is int64 or S is uint64: result = largeInt8(x)
    else: result = smallInt8(x)
  proc wholeInt16*(x: float): int16 {.importjs: "(# << 16 >> 16)".}
  proc smallInt16[S](x: S): int16 {.importjs: "(# << 16 >> 16)".}
  proc largeInt16[S](x: S): int16 {.importjs: "Number(BigInt.asIntN(16, #))".}
  proc wrappedInt16*[S](x: S): int16 {.inline.} =
    when S is int64 or S is uint64: result = largeInt16(x)
    else: result = smallInt16(x)
  proc wholeInt32*(x: float): int32 {.importjs: "(# | 0)".}
  proc smallInt32[S](x: S): int32 {.importjs: "(# | 0)".}
  proc largeInt32[S](x: S): int32 {.importjs: "Number(BigInt.asIntN(32, #))".}
  proc wrappedInt32*[S](x: S): int32 {.inline.} =
    when S is int64 or S is uint64: result = largeInt32(x)
    else: result = smallInt32(x)
  proc wholeUint8*(x: float): uint8 {.importjs: "(# & 255)".}
  proc smallUint8[S](x: S): uint8 {.importjs: "(# & 255)".}
  proc largeUint8[S](x: S): uint8 {.importjs: "Number(BigInt.asUintN(8, #))".}
  proc wrappedUint8*[S](x: S): uint8 {.inline.} =
    when S is int64 or S is uint64: result = largeUint8(x)
    else: result = smallUint8(x)
  proc wholeUint16*(x: float): uint16 {.importjs: "(# & 65535)".}
  proc smallUint16[S](x: S): uint16 {.importjs: "(# & 65535)".}
  proc largeUint16[S](x: S): uint16 {.importjs: "Number(BigInt.asUintN(16, #))".}
  proc wrappedUint16*[S](x: S): uint16 {.inline.} =
    when S is int64 or S is uint64: result = largeUint16(x)
    else: result = smallUint16(x)
  proc wholeUint32*(x: float): uint32 {.importjs: "(# >>> 0)".}
  proc smallUint32[S](x: S): uint32 {.importjs: "(# >>> 0)".}
  proc largeUint32[S](x: S): uint32 {.importjs: "Number(BigInt.asUintN(32, #))".}
  proc wrappedUint32*[S](x: S): uint32 {.inline.} =
    when S is int64 or S is uint64: result = largeUint32(x)
    else: result = smallUint32(x)
  proc wrappedInt64*[S](x: S): int64 {.importjs: "BigInt.asIntN(64, BigInt(#))".}
  proc wrappedUint64*[S](x: S): uint64 {.importjs: "BigInt.asUintN(64, BigInt(#))".}
else:
  proc wholeInt8*(x: float): int8 {.inline.} = int8(x)
    ## A float that fits, as an integer: its fraction is cut off.
    ##
    ## ```nim
    ## import nimarray/compat/wrapping
    ## echo wholeInt8(-3.7), " ", wholeUint8(200.2)
    ## ```
    ## ```text
    ## -3 200
    ## ```
  proc wrappedInt8*[S](x: S): int8 {.inline.} = cast[int8](x)
    ## An integer of any type as one of 8 bits, wrapped around.
    ##
    ## ```nim
    ## import nimarray/compat/wrapping
    ## echo wrappedInt8(200'u8), " ", wrappedUint8(-1'i64)
    ## ```
    ## ```text
    ## -56 255
    ## ```
  proc wholeInt16*(x: float): int16 {.inline.} = int16(x)
  proc wrappedInt16*[S](x: S): int16 {.inline.} = cast[int16](x)
  proc wholeInt32*(x: float): int32 {.inline.} = int32(x)
  proc wrappedInt32*[S](x: S): int32 {.inline.} = cast[int32](x)
  proc wholeUint8*(x: float): uint8 {.inline.} = uint8(x)
  proc wrappedUint8*[S](x: S): uint8 {.inline.} = cast[uint8](x)
  proc wholeUint16*(x: float): uint16 {.inline.} = uint16(x)
  proc wrappedUint16*[S](x: S): uint16 {.inline.} = cast[uint16](x)
  proc wholeUint32*(x: float): uint32 {.inline.} = uint32(x)
  proc wrappedUint32*[S](x: S): uint32 {.inline.} = cast[uint32](x)
  proc wrappedInt64*[S](x: S): int64 {.inline.} = cast[int64](x)
  proc wrappedUint64*[S](x: S): uint64 {.inline.} = cast[uint64](x)
