## NumPy's values for `can_cast`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const canCastCases* = """
nimarray-reference 1
numpy 2.5.5
function can_cast
case bool-to-bool
tol 0
in x bool 0 :
arg dtype str bool
out bool - : 1
case bool-to-int8
tol 0
in x bool 0 :
arg dtype str int8
out bool - : 1
case bool-to-int16
tol 0
in x bool 0 :
arg dtype str int16
out bool - : 1
case bool-to-int32
tol 0
in x bool 0 :
arg dtype str int32
out bool - : 1
case bool-to-int64
tol 0
in x bool 0 :
arg dtype str int64
out bool - : 1
case bool-to-uint8
tol 0
in x bool 0 :
arg dtype str uint8
out bool - : 1
case bool-to-uint16
tol 0
in x bool 0 :
arg dtype str uint16
out bool - : 1
case bool-to-uint32
tol 0
in x bool 0 :
arg dtype str uint32
out bool - : 1
case bool-to-uint64
tol 0
in x bool 0 :
arg dtype str uint64
out bool - : 1
case bool-to-float32
tol 0
in x bool 0 :
arg dtype str float32
out bool - : 1
case bool-to-float64
tol 0
in x bool 0 :
arg dtype str float64
out bool - : 1
case bool-to-complex64
tol 0
in x bool 0 :
arg dtype str complex64
out bool - : 1
case bool-to-complex128
tol 0
in x bool 0 :
arg dtype str complex128
out bool - : 1
case int8-to-bool
tol 0
in x int8 0 :
arg dtype str bool
out bool - : 0
case int8-to-int8
tol 0
in x int8 0 :
arg dtype str int8
out bool - : 1
case int8-to-int16
tol 0
in x int8 0 :
arg dtype str int16
out bool - : 1
case int8-to-int32
tol 0
in x int8 0 :
arg dtype str int32
out bool - : 1
case int8-to-int64
tol 0
in x int8 0 :
arg dtype str int64
out bool - : 1
case int8-to-uint8
tol 0
in x int8 0 :
arg dtype str uint8
out bool - : 0
case int8-to-uint16
tol 0
in x int8 0 :
arg dtype str uint16
out bool - : 0
case int8-to-uint32
tol 0
in x int8 0 :
arg dtype str uint32
out bool - : 0
case int8-to-uint64
tol 0
in x int8 0 :
arg dtype str uint64
out bool - : 0
case int8-to-float32
tol 0
in x int8 0 :
arg dtype str float32
out bool - : 1
case int8-to-float64
tol 0
in x int8 0 :
arg dtype str float64
out bool - : 1
case int8-to-complex64
tol 0
in x int8 0 :
arg dtype str complex64
out bool - : 1
case int8-to-complex128
tol 0
in x int8 0 :
arg dtype str complex128
out bool - : 1
case int16-to-bool
tol 0
in x int16 0 :
arg dtype str bool
out bool - : 0
case int16-to-int8
tol 0
in x int16 0 :
arg dtype str int8
out bool - : 0
case int16-to-int16
tol 0
in x int16 0 :
arg dtype str int16
out bool - : 1
case int16-to-int32
tol 0
in x int16 0 :
arg dtype str int32
out bool - : 1
case int16-to-int64
tol 0
in x int16 0 :
arg dtype str int64
out bool - : 1
case int16-to-uint8
tol 0
in x int16 0 :
arg dtype str uint8
out bool - : 0
case int16-to-uint16
tol 0
in x int16 0 :
arg dtype str uint16
out bool - : 0
case int16-to-uint32
tol 0
in x int16 0 :
arg dtype str uint32
out bool - : 0
case int16-to-uint64
tol 0
in x int16 0 :
arg dtype str uint64
out bool - : 0
case int16-to-float32
tol 0
in x int16 0 :
arg dtype str float32
out bool - : 1
case int16-to-float64
tol 0
in x int16 0 :
arg dtype str float64
out bool - : 1
case int16-to-complex64
tol 0
in x int16 0 :
arg dtype str complex64
out bool - : 1
case int16-to-complex128
tol 0
in x int16 0 :
arg dtype str complex128
out bool - : 1
case int32-to-bool
tol 0
in x int32 0 :
arg dtype str bool
out bool - : 0
case int32-to-int8
tol 0
in x int32 0 :
arg dtype str int8
out bool - : 0
case int32-to-int16
tol 0
in x int32 0 :
arg dtype str int16
out bool - : 0
case int32-to-int32
tol 0
in x int32 0 :
arg dtype str int32
out bool - : 1
case int32-to-int64
tol 0
in x int32 0 :
arg dtype str int64
out bool - : 1
case int32-to-uint8
tol 0
in x int32 0 :
arg dtype str uint8
out bool - : 0
case int32-to-uint16
tol 0
in x int32 0 :
arg dtype str uint16
out bool - : 0
case int32-to-uint32
tol 0
in x int32 0 :
arg dtype str uint32
out bool - : 0
case int32-to-uint64
tol 0
in x int32 0 :
arg dtype str uint64
out bool - : 0
case int32-to-float32
tol 0
in x int32 0 :
arg dtype str float32
out bool - : 0
case int32-to-float64
tol 0
in x int32 0 :
arg dtype str float64
out bool - : 1
case int32-to-complex64
tol 0
in x int32 0 :
arg dtype str complex64
out bool - : 0
case int32-to-complex128
tol 0
in x int32 0 :
arg dtype str complex128
out bool - : 1
case int64-to-bool
tol 0
in x int64 0 :
arg dtype str bool
out bool - : 0
case int64-to-int8
tol 0
in x int64 0 :
arg dtype str int8
out bool - : 0
case int64-to-int16
tol 0
in x int64 0 :
arg dtype str int16
out bool - : 0
case int64-to-int32
tol 0
in x int64 0 :
arg dtype str int32
out bool - : 0
case int64-to-int64
tol 0
in x int64 0 :
arg dtype str int64
out bool - : 1
case int64-to-uint8
tol 0
in x int64 0 :
arg dtype str uint8
out bool - : 0
case int64-to-uint16
tol 0
in x int64 0 :
arg dtype str uint16
out bool - : 0
case int64-to-uint32
tol 0
in x int64 0 :
arg dtype str uint32
out bool - : 0
case int64-to-uint64
tol 0
in x int64 0 :
arg dtype str uint64
out bool - : 0
case int64-to-float32
tol 0
in x int64 0 :
arg dtype str float32
out bool - : 0
case int64-to-float64
tol 0
in x int64 0 :
arg dtype str float64
out bool - : 1
case int64-to-complex64
tol 0
in x int64 0 :
arg dtype str complex64
out bool - : 0
case int64-to-complex128
tol 0
in x int64 0 :
arg dtype str complex128
out bool - : 1
case uint8-to-bool
tol 0
in x uint8 0 :
arg dtype str bool
out bool - : 0
case uint8-to-int8
tol 0
in x uint8 0 :
arg dtype str int8
out bool - : 0
case uint8-to-int16
tol 0
in x uint8 0 :
arg dtype str int16
out bool - : 1
case uint8-to-int32
tol 0
in x uint8 0 :
arg dtype str int32
out bool - : 1
case uint8-to-int64
tol 0
in x uint8 0 :
arg dtype str int64
out bool - : 1
case uint8-to-uint8
tol 0
in x uint8 0 :
arg dtype str uint8
out bool - : 1
case uint8-to-uint16
tol 0
in x uint8 0 :
arg dtype str uint16
out bool - : 1
case uint8-to-uint32
tol 0
in x uint8 0 :
arg dtype str uint32
out bool - : 1
case uint8-to-uint64
tol 0
in x uint8 0 :
arg dtype str uint64
out bool - : 1
case uint8-to-float32
tol 0
in x uint8 0 :
arg dtype str float32
out bool - : 1
case uint8-to-float64
tol 0
in x uint8 0 :
arg dtype str float64
out bool - : 1
case uint8-to-complex64
tol 0
in x uint8 0 :
arg dtype str complex64
out bool - : 1
case uint8-to-complex128
tol 0
in x uint8 0 :
arg dtype str complex128
out bool - : 1
case uint16-to-bool
tol 0
in x uint16 0 :
arg dtype str bool
out bool - : 0
case uint16-to-int8
tol 0
in x uint16 0 :
arg dtype str int8
out bool - : 0
case uint16-to-int16
tol 0
in x uint16 0 :
arg dtype str int16
out bool - : 0
case uint16-to-int32
tol 0
in x uint16 0 :
arg dtype str int32
out bool - : 1
case uint16-to-int64
tol 0
in x uint16 0 :
arg dtype str int64
out bool - : 1
case uint16-to-uint8
tol 0
in x uint16 0 :
arg dtype str uint8
out bool - : 0
case uint16-to-uint16
tol 0
in x uint16 0 :
arg dtype str uint16
out bool - : 1
case uint16-to-uint32
tol 0
in x uint16 0 :
arg dtype str uint32
out bool - : 1
case uint16-to-uint64
tol 0
in x uint16 0 :
arg dtype str uint64
out bool - : 1
case uint16-to-float32
tol 0
in x uint16 0 :
arg dtype str float32
out bool - : 1
case uint16-to-float64
tol 0
in x uint16 0 :
arg dtype str float64
out bool - : 1
case uint16-to-complex64
tol 0
in x uint16 0 :
arg dtype str complex64
out bool - : 1
case uint16-to-complex128
tol 0
in x uint16 0 :
arg dtype str complex128
out bool - : 1
case uint32-to-bool
tol 0
in x uint32 0 :
arg dtype str bool
out bool - : 0
case uint32-to-int8
tol 0
in x uint32 0 :
arg dtype str int8
out bool - : 0
case uint32-to-int16
tol 0
in x uint32 0 :
arg dtype str int16
out bool - : 0
case uint32-to-int32
tol 0
in x uint32 0 :
arg dtype str int32
out bool - : 0
case uint32-to-int64
tol 0
in x uint32 0 :
arg dtype str int64
out bool - : 1
case uint32-to-uint8
tol 0
in x uint32 0 :
arg dtype str uint8
out bool - : 0
case uint32-to-uint16
tol 0
in x uint32 0 :
arg dtype str uint16
out bool - : 0
case uint32-to-uint32
tol 0
in x uint32 0 :
arg dtype str uint32
out bool - : 1
case uint32-to-uint64
tol 0
in x uint32 0 :
arg dtype str uint64
out bool - : 1
case uint32-to-float32
tol 0
in x uint32 0 :
arg dtype str float32
out bool - : 0
case uint32-to-float64
tol 0
in x uint32 0 :
arg dtype str float64
out bool - : 1
case uint32-to-complex64
tol 0
in x uint32 0 :
arg dtype str complex64
out bool - : 0
case uint32-to-complex128
tol 0
in x uint32 0 :
arg dtype str complex128
out bool - : 1
case uint64-to-bool
tol 0
in x uint64 0 :
arg dtype str bool
out bool - : 0
case uint64-to-int8
tol 0
in x uint64 0 :
arg dtype str int8
out bool - : 0
case uint64-to-int16
tol 0
in x uint64 0 :
arg dtype str int16
out bool - : 0
case uint64-to-int32
tol 0
in x uint64 0 :
arg dtype str int32
out bool - : 0
case uint64-to-int64
tol 0
in x uint64 0 :
arg dtype str int64
out bool - : 0
case uint64-to-uint8
tol 0
in x uint64 0 :
arg dtype str uint8
out bool - : 0
case uint64-to-uint16
tol 0
in x uint64 0 :
arg dtype str uint16
out bool - : 0
case uint64-to-uint32
tol 0
in x uint64 0 :
arg dtype str uint32
out bool - : 0
case uint64-to-uint64
tol 0
in x uint64 0 :
arg dtype str uint64
out bool - : 1
case uint64-to-float32
tol 0
in x uint64 0 :
arg dtype str float32
out bool - : 0
case uint64-to-float64
tol 0
in x uint64 0 :
arg dtype str float64
out bool - : 1
case uint64-to-complex64
tol 0
in x uint64 0 :
arg dtype str complex64
out bool - : 0
case uint64-to-complex128
tol 0
in x uint64 0 :
arg dtype str complex128
out bool - : 1
case float32-to-bool
tol 0
in x float32 0 :
arg dtype str bool
out bool - : 0
case float32-to-int8
tol 0
in x float32 0 :
arg dtype str int8
out bool - : 0
case float32-to-int16
tol 0
in x float32 0 :
arg dtype str int16
out bool - : 0
case float32-to-int32
tol 0
in x float32 0 :
arg dtype str int32
out bool - : 0
case float32-to-int64
tol 0
in x float32 0 :
arg dtype str int64
out bool - : 0
case float32-to-uint8
tol 0
in x float32 0 :
arg dtype str uint8
out bool - : 0
case float32-to-uint16
tol 0
in x float32 0 :
arg dtype str uint16
out bool - : 0
case float32-to-uint32
tol 0
in x float32 0 :
arg dtype str uint32
out bool - : 0
case float32-to-uint64
tol 0
in x float32 0 :
arg dtype str uint64
out bool - : 0
case float32-to-float32
tol 0
in x float32 0 :
arg dtype str float32
out bool - : 1
case float32-to-float64
tol 0
in x float32 0 :
arg dtype str float64
out bool - : 1
case float32-to-complex64
tol 0
in x float32 0 :
arg dtype str complex64
out bool - : 1
case float32-to-complex128
tol 0
in x float32 0 :
arg dtype str complex128
out bool - : 1
case float64-to-bool
tol 0
in x float64 0 :
arg dtype str bool
out bool - : 0
case float64-to-int8
tol 0
in x float64 0 :
arg dtype str int8
out bool - : 0
case float64-to-int16
tol 0
in x float64 0 :
arg dtype str int16
out bool - : 0
case float64-to-int32
tol 0
in x float64 0 :
arg dtype str int32
out bool - : 0
case float64-to-int64
tol 0
in x float64 0 :
arg dtype str int64
out bool - : 0
case float64-to-uint8
tol 0
in x float64 0 :
arg dtype str uint8
out bool - : 0
case float64-to-uint16
tol 0
in x float64 0 :
arg dtype str uint16
out bool - : 0
case float64-to-uint32
tol 0
in x float64 0 :
arg dtype str uint32
out bool - : 0
case float64-to-uint64
tol 0
in x float64 0 :
arg dtype str uint64
out bool - : 0
case float64-to-float32
tol 0
in x float64 0 :
arg dtype str float32
out bool - : 0
case float64-to-float64
tol 0
in x float64 0 :
arg dtype str float64
out bool - : 1
case float64-to-complex64
tol 0
in x float64 0 :
arg dtype str complex64
out bool - : 0
case float64-to-complex128
tol 0
in x float64 0 :
arg dtype str complex128
out bool - : 1
case complex64-to-bool
tol 0
in x complex64 0 :
arg dtype str bool
out bool - : 0
case complex64-to-int8
tol 0
in x complex64 0 :
arg dtype str int8
out bool - : 0
case complex64-to-int16
tol 0
in x complex64 0 :
arg dtype str int16
out bool - : 0
case complex64-to-int32
tol 0
in x complex64 0 :
arg dtype str int32
out bool - : 0
case complex64-to-int64
tol 0
in x complex64 0 :
arg dtype str int64
out bool - : 0
case complex64-to-uint8
tol 0
in x complex64 0 :
arg dtype str uint8
out bool - : 0
case complex64-to-uint16
tol 0
in x complex64 0 :
arg dtype str uint16
out bool - : 0
case complex64-to-uint32
tol 0
in x complex64 0 :
arg dtype str uint32
out bool - : 0
case complex64-to-uint64
tol 0
in x complex64 0 :
arg dtype str uint64
out bool - : 0
case complex64-to-float32
tol 0
in x complex64 0 :
arg dtype str float32
out bool - : 0
case complex64-to-float64
tol 0
in x complex64 0 :
arg dtype str float64
out bool - : 0
case complex64-to-complex64
tol 0
in x complex64 0 :
arg dtype str complex64
out bool - : 1
case complex64-to-complex128
tol 0
in x complex64 0 :
arg dtype str complex128
out bool - : 1
case complex128-to-bool
tol 0
in x complex128 0 :
arg dtype str bool
out bool - : 0
case complex128-to-int8
tol 0
in x complex128 0 :
arg dtype str int8
out bool - : 0
case complex128-to-int16
tol 0
in x complex128 0 :
arg dtype str int16
out bool - : 0
case complex128-to-int32
tol 0
in x complex128 0 :
arg dtype str int32
out bool - : 0
case complex128-to-int64
tol 0
in x complex128 0 :
arg dtype str int64
out bool - : 0
case complex128-to-uint8
tol 0
in x complex128 0 :
arg dtype str uint8
out bool - : 0
case complex128-to-uint16
tol 0
in x complex128 0 :
arg dtype str uint16
out bool - : 0
case complex128-to-uint32
tol 0
in x complex128 0 :
arg dtype str uint32
out bool - : 0
case complex128-to-uint64
tol 0
in x complex128 0 :
arg dtype str uint64
out bool - : 0
case complex128-to-float32
tol 0
in x complex128 0 :
arg dtype str float32
out bool - : 0
case complex128-to-float64
tol 0
in x complex128 0 :
arg dtype str float64
out bool - : 0
case complex128-to-complex64
tol 0
in x complex128 0 :
arg dtype str complex64
out bool - : 0
case complex128-to-complex128
tol 0
in x complex128 0 :
arg dtype str complex128
out bool - : 1
"""
