## NumPy's values for `iinfo`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const iinfoCases* = """
nimarray-reference 1
numpy 2.5.5
function iinfo
case int8/bits
tol 0
in x int8 0 :
arg field str bits
out int64 - : 8
case int8/max
tol 0
in x int8 0 :
arg field str max
out int8 - : 127
case int8/min
tol 0
in x int8 0 :
arg field str min
out int8 - : -128
case int16/bits
tol 0
in x int16 0 :
arg field str bits
out int64 - : 16
case int16/max
tol 0
in x int16 0 :
arg field str max
out int16 - : 32767
case int16/min
tol 0
in x int16 0 :
arg field str min
out int16 - : -32768
case int32/bits
tol 0
in x int32 0 :
arg field str bits
out int64 - : 32
case int32/max
tol 0
in x int32 0 :
arg field str max
out int32 - : 2147483647
case int32/min
tol 0
in x int32 0 :
arg field str min
out int32 - : -2147483648
case int64/bits
tol 0
in x int64 0 :
arg field str bits
out int64 - : 64
case int64/max
tol 0
in x int64 0 :
arg field str max
out int64 - : 9223372036854775807
case int64/min
tol 0
in x int64 0 :
arg field str min
out int64 - : -9223372036854775808
case uint8/bits
tol 0
in x uint8 0 :
arg field str bits
out int64 - : 8
case uint8/max
tol 0
in x uint8 0 :
arg field str max
out uint8 - : 255
case uint8/min
tol 0
in x uint8 0 :
arg field str min
out uint8 - : 0
case uint16/bits
tol 0
in x uint16 0 :
arg field str bits
out int64 - : 16
case uint16/max
tol 0
in x uint16 0 :
arg field str max
out uint16 - : 65535
case uint16/min
tol 0
in x uint16 0 :
arg field str min
out uint16 - : 0
case uint32/bits
tol 0
in x uint32 0 :
arg field str bits
out int64 - : 32
case uint32/max
tol 0
in x uint32 0 :
arg field str max
out uint32 - : 4294967295
case uint32/min
tol 0
in x uint32 0 :
arg field str min
out uint32 - : 0
case uint64/bits
tol 0
in x uint64 0 :
arg field str bits
out int64 - : 64
case uint64/max
tol 0
in x uint64 0 :
arg field str max
out uint64 - : 18446744073709551615
case uint64/min
tol 0
in x uint64 0 :
arg field str min
out uint64 - : 0
"""
