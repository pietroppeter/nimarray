## NumPy's values for `asarray`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const asarrayCases* = """
nimarray-reference 1
numpy 2.5.5
function asarray
case int8-to-int64
tol 0
in x int8 2,3 : 127 -128 76 26 82 95
arg dtype str int64
out int64 2,3 : 127 -128 76 26 82 95
case int8-to-float32
tol 0
in x int8 2,3 : 127 -128 76 26 82 95
arg dtype str float32
out float32 2,3 : 42fe0000 c3000000 42980000 41d00000 42a40000 42be0000
case int8-to-float64
tol 0
in x int8 2,3 : 127 -128 76 26 82 95
arg dtype str float64
out float64 2,3 : 405fc00000000000 c060000000000000 4053000000000000 403a000000000000 4054800000000000 4057c00000000000
case uint8-to-int64
tol 0
in x uint8 2,3 : 255 0 33 36 84 72
arg dtype str int64
out int64 2,3 : 255 0 33 36 84 72
case uint8-to-float32
tol 0
in x uint8 2,3 : 255 0 33 36 84 72
arg dtype str float32
out float32 2,3 : 437f0000 00000000 42040000 42100000 42a80000 42900000
case uint8-to-float64
tol 0
in x uint8 2,3 : 255 0 33 36 84 72
arg dtype str float64
out float64 2,3 : 406fe00000000000 0000000000000000 4040800000000000 4042000000000000 4055000000000000 4052000000000000
case bool-to-int64
tol 0
in x bool 2,3 : 0 0 1 1 0 1
arg dtype str int64
out int64 2,3 : 0 0 1 1 0 1
case bool-to-float32
tol 0
in x bool 2,3 : 0 0 1 1 0 1
arg dtype str float32
out float32 2,3 : 00000000 00000000 3f800000 3f800000 00000000 3f800000
case bool-to-float64
tol 0
in x bool 2,3 : 0 0 1 1 0 1
arg dtype str float64
out float64 2,3 : 0000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000
case float32-to-float32
tol 0
in x float32 2,3 : 3f8d6c0c bf2e211a 3f90f8c0 3dd7114f 3eefa223 beba6188
arg dtype str float32
out float32 2,3 : 3f8d6c0c bf2e211a 3f90f8c0 3dd7114f 3eefa223 beba6188
case float32-to-float64
tol 0
in x float32 2,3 : 3f8d6c0c bf2e211a 3f90f8c0 3dd7114f 3eefa223 beba6188
arg dtype str float64
out float64 2,3 : 3ff1ad8180000000 bfe5c42340000000 3ff21f1800000000 3fbae229e0000000 3fddf44460000000 bfd74c3100000000
"""
