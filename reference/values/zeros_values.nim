## NumPy's values for `zeros`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const zerosCases* = """
nimarray-reference 1
numpy 2.5.5
function zeros
case bool/0
tol 0
arg shape ints 0
arg dtype str bool
out bool 0 :
case bool/3
tol 0
arg shape ints 3
arg dtype str bool
out bool 3 : 0 0 0
case bool/2x3
tol 0
arg shape ints 2,3
arg dtype str bool
out bool 2,3 : 0 0 0 0 0 0
case bool/scalar
tol 0
arg shape ints -
arg dtype str bool
out bool - : 0
case bool/2x0x2
tol 0
arg shape ints 2,0,2
arg dtype str bool
out bool 2,0,2 :
case int8/0
tol 0
arg shape ints 0
arg dtype str int8
out int8 0 :
case int8/3
tol 0
arg shape ints 3
arg dtype str int8
out int8 3 : 0 0 0
case int8/2x3
tol 0
arg shape ints 2,3
arg dtype str int8
out int8 2,3 : 0 0 0 0 0 0
case int8/scalar
tol 0
arg shape ints -
arg dtype str int8
out int8 - : 0
case int8/2x0x2
tol 0
arg shape ints 2,0,2
arg dtype str int8
out int8 2,0,2 :
case int16/0
tol 0
arg shape ints 0
arg dtype str int16
out int16 0 :
case int16/3
tol 0
arg shape ints 3
arg dtype str int16
out int16 3 : 0 0 0
case int16/2x3
tol 0
arg shape ints 2,3
arg dtype str int16
out int16 2,3 : 0 0 0 0 0 0
case int16/scalar
tol 0
arg shape ints -
arg dtype str int16
out int16 - : 0
case int16/2x0x2
tol 0
arg shape ints 2,0,2
arg dtype str int16
out int16 2,0,2 :
case int32/0
tol 0
arg shape ints 0
arg dtype str int32
out int32 0 :
case int32/3
tol 0
arg shape ints 3
arg dtype str int32
out int32 3 : 0 0 0
case int32/2x3
tol 0
arg shape ints 2,3
arg dtype str int32
out int32 2,3 : 0 0 0 0 0 0
case int32/scalar
tol 0
arg shape ints -
arg dtype str int32
out int32 - : 0
case int32/2x0x2
tol 0
arg shape ints 2,0,2
arg dtype str int32
out int32 2,0,2 :
case int64/0
tol 0
arg shape ints 0
arg dtype str int64
out int64 0 :
case int64/3
tol 0
arg shape ints 3
arg dtype str int64
out int64 3 : 0 0 0
case int64/2x3
tol 0
arg shape ints 2,3
arg dtype str int64
out int64 2,3 : 0 0 0 0 0 0
case int64/scalar
tol 0
arg shape ints -
arg dtype str int64
out int64 - : 0
case int64/2x0x2
tol 0
arg shape ints 2,0,2
arg dtype str int64
out int64 2,0,2 :
case uint8/0
tol 0
arg shape ints 0
arg dtype str uint8
out uint8 0 :
case uint8/3
tol 0
arg shape ints 3
arg dtype str uint8
out uint8 3 : 0 0 0
case uint8/2x3
tol 0
arg shape ints 2,3
arg dtype str uint8
out uint8 2,3 : 0 0 0 0 0 0
case uint8/scalar
tol 0
arg shape ints -
arg dtype str uint8
out uint8 - : 0
case uint8/2x0x2
tol 0
arg shape ints 2,0,2
arg dtype str uint8
out uint8 2,0,2 :
case uint16/0
tol 0
arg shape ints 0
arg dtype str uint16
out uint16 0 :
case uint16/3
tol 0
arg shape ints 3
arg dtype str uint16
out uint16 3 : 0 0 0
case uint16/2x3
tol 0
arg shape ints 2,3
arg dtype str uint16
out uint16 2,3 : 0 0 0 0 0 0
case uint16/scalar
tol 0
arg shape ints -
arg dtype str uint16
out uint16 - : 0
case uint16/2x0x2
tol 0
arg shape ints 2,0,2
arg dtype str uint16
out uint16 2,0,2 :
case uint32/0
tol 0
arg shape ints 0
arg dtype str uint32
out uint32 0 :
case uint32/3
tol 0
arg shape ints 3
arg dtype str uint32
out uint32 3 : 0 0 0
case uint32/2x3
tol 0
arg shape ints 2,3
arg dtype str uint32
out uint32 2,3 : 0 0 0 0 0 0
case uint32/scalar
tol 0
arg shape ints -
arg dtype str uint32
out uint32 - : 0
case uint32/2x0x2
tol 0
arg shape ints 2,0,2
arg dtype str uint32
out uint32 2,0,2 :
case uint64/0
tol 0
arg shape ints 0
arg dtype str uint64
out uint64 0 :
case uint64/3
tol 0
arg shape ints 3
arg dtype str uint64
out uint64 3 : 0 0 0
case uint64/2x3
tol 0
arg shape ints 2,3
arg dtype str uint64
out uint64 2,3 : 0 0 0 0 0 0
case uint64/scalar
tol 0
arg shape ints -
arg dtype str uint64
out uint64 - : 0
case uint64/2x0x2
tol 0
arg shape ints 2,0,2
arg dtype str uint64
out uint64 2,0,2 :
case float32/0
tol 0
arg shape ints 0
arg dtype str float32
out float32 0 :
case float32/3
tol 0
arg shape ints 3
arg dtype str float32
out float32 3 : 00000000 00000000 00000000
case float32/2x3
tol 0
arg shape ints 2,3
arg dtype str float32
out float32 2,3 : 00000000 00000000 00000000 00000000 00000000 00000000
case float32/scalar
tol 0
arg shape ints -
arg dtype str float32
out float32 - : 00000000
case float32/2x0x2
tol 0
arg shape ints 2,0,2
arg dtype str float32
out float32 2,0,2 :
case float64/0
tol 0
arg shape ints 0
arg dtype str float64
out float64 0 :
case float64/3
tol 0
arg shape ints 3
arg dtype str float64
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case float64/2x3
tol 0
arg shape ints 2,3
arg dtype str float64
out float64 2,3 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000
case float64/scalar
tol 0
arg shape ints -
arg dtype str float64
out float64 - : 0000000000000000
case float64/2x0x2
tol 0
arg shape ints 2,0,2
arg dtype str float64
out float64 2,0,2 :
case complex128/2x3
tol 0
arg shape ints 2,3
arg dtype str complex128
out complex128 2,3 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000
case complex64/2x3
tol 0
arg shape ints 2,3
arg dtype str complex64
out complex64 2,3 : 00000000 00000000 00000000 00000000 00000000 00000000 00000000 00000000 00000000 00000000 00000000 00000000
"""
