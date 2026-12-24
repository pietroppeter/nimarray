## NumPy's values for `zeros_like`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const zerosLikeCases* = """
nimarray-reference 1
numpy 2.5.5
function zeros_like
case bool/2x3
tol 0
in x bool 2,3 : 0 0 0 1 0 0
out bool 2,3 : 0 0 0 0 0 0
case int8/2x3
tol 0
in x int8 2,3 : 127 -128 -13 36 -68 -83
out int8 2,3 : 0 0 0 0 0 0
case int16/2x3
tol 0
in x int16 2,3 : 32767 -32768 98 75 96 38
out int16 2,3 : 0 0 0 0 0 0
case int32/2x3
tol 0
in x int32 2,3 : 2147483647 -2147483648 -5 -61 -31 -14
out int32 2,3 : 0 0 0 0 0 0
case int64/2x3
tol 0
in x int64 2,3 : 9223372036854775807 -9223372036854775808 -23 71 87 56
out int64 2,3 : 0 0 0 0 0 0
case uint8/2x3
tol 0
in x uint8 2,3 : 255 0 6 66 40 94
out uint8 2,3 : 0 0 0 0 0 0
case uint16/2x3
tol 0
in x uint16 2,3 : 65535 0 12 67 22 51
out uint16 2,3 : 0 0 0 0 0 0
case uint32/2x3
tol 0
in x uint32 2,3 : 4294967295 0 52 69 15 94
out uint32 2,3 : 0 0 0 0 0 0
case uint64/2x3
tol 0
in x uint64 2,3 : 18446744073709551615 0 3 12 63 24
out uint64 2,3 : 0 0 0 0 0 0
case float32/2x3
tol 0
in x float32 2,3 : bf90646e 3fd552c1 3ea49faf 3f71e582 bfa325c4 bfd3ff47
out float32 2,3 : 00000000 00000000 00000000 00000000 00000000 00000000
case float64/2x3
tol 0
in x float64 2,3 : bfc6e4ccbb3fb8e0 bfe2903cf5867000 bfc8c005f464cf10 3ff845de97fd018e 3fe93f0c15d0a850 bfe6f2a29843ad80
out float64 2,3 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000
"""
