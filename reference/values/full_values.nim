## NumPy's values for `full`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const fullCases* = """
nimarray-reference 1
numpy 2.5.5
function full
case default/0
tol 0
arg shape ints 2,2
arg fill_value int 0
out int64 2,2 : 0 0 0 0
case float32/0
tol 0
arg shape ints 3
arg fill_value int 0
arg dtype str float32
out float32 3 : 00000000 00000000 00000000
case float64/0
tol 0
arg shape ints 3
arg fill_value int 0
arg dtype str float64
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case int8/0
tol 0
arg shape ints 3
arg fill_value int 0
arg dtype str int8
out int8 3 : 0 0 0
case int64/0
tol 0
arg shape ints 3
arg fill_value int 0
arg dtype str int64
out int64 3 : 0 0 0
case uint8/0
tol 0
arg shape ints 3
arg fill_value int 0
arg dtype str uint8
out uint8 3 : 0 0 0
case bool/0
tol 0
arg shape ints 3
arg fill_value int 0
arg dtype str bool
out bool 3 : 0 0 0
case default/7
tol 0
arg shape ints 2,2
arg fill_value int 7
out int64 2,2 : 7 7 7 7
case float32/7
tol 0
arg shape ints 3
arg fill_value int 7
arg dtype str float32
out float32 3 : 40e00000 40e00000 40e00000
case float64/7
tol 0
arg shape ints 3
arg fill_value int 7
arg dtype str float64
out float64 3 : 401c000000000000 401c000000000000 401c000000000000
case int8/7
tol 0
arg shape ints 3
arg fill_value int 7
arg dtype str int8
out int8 3 : 7 7 7
case int64/7
tol 0
arg shape ints 3
arg fill_value int 7
arg dtype str int64
out int64 3 : 7 7 7
case uint8/7
tol 0
arg shape ints 3
arg fill_value int 7
arg dtype str uint8
out uint8 3 : 7 7 7
case bool/7
tol 0
arg shape ints 3
arg fill_value int 7
arg dtype str bool
out bool 3 : 1 1 1
case default/-3
tol 0
arg shape ints 2,2
arg fill_value int -3
out int64 2,2 : -3 -3 -3 -3
case float32/-3
tol 0
arg shape ints 3
arg fill_value int -3
arg dtype str float32
out float32 3 : c0400000 c0400000 c0400000
case float64/-3
tol 0
arg shape ints 3
arg fill_value int -3
arg dtype str float64
out float64 3 : c008000000000000 c008000000000000 c008000000000000
case default/2.5
tol 0
arg shape ints 2,2
arg fill_value float 4004000000000000
out float64 2,2 : 4004000000000000 4004000000000000 4004000000000000 4004000000000000
case float32/2.5
tol 0
arg shape ints 3
arg fill_value float 4004000000000000
arg dtype str float32
out float32 3 : 40200000 40200000 40200000
case float64/2.5
tol 0
arg shape ints 3
arg fill_value float 4004000000000000
arg dtype str float64
out float64 3 : 4004000000000000 4004000000000000 4004000000000000
case default/-0.0
tol 0
arg shape ints 2,2
arg fill_value float 8000000000000000
out float64 2,2 : 8000000000000000 8000000000000000 8000000000000000 8000000000000000
case float32/-0.0
tol 0
arg shape ints 3
arg fill_value float 8000000000000000
arg dtype str float32
out float32 3 : 80000000 80000000 80000000
case float64/-0.0
tol 0
arg shape ints 3
arg fill_value float 8000000000000000
arg dtype str float64
out float64 3 : 8000000000000000 8000000000000000 8000000000000000
case default/inf
tol 0
arg shape ints 2,2
arg fill_value float 7ff0000000000000
out float64 2,2 : 7ff0000000000000 7ff0000000000000 7ff0000000000000 7ff0000000000000
case float32/inf
tol 0
arg shape ints 3
arg fill_value float 7ff0000000000000
arg dtype str float32
out float32 3 : 7f800000 7f800000 7f800000
case float64/inf
tol 0
arg shape ints 3
arg fill_value float 7ff0000000000000
arg dtype str float64
out float64 3 : 7ff0000000000000 7ff0000000000000 7ff0000000000000
case default/nan
tol 0
arg shape ints 2,2
arg fill_value float 7ff8000000000000
out float64 2,2 : 7ff8000000000000 7ff8000000000000 7ff8000000000000 7ff8000000000000
case float32/nan
tol 0
arg shape ints 3
arg fill_value float 7ff8000000000000
arg dtype str float32
out float32 3 : 7fc00000 7fc00000 7fc00000
case float64/nan
tol 0
arg shape ints 3
arg fill_value float 7ff8000000000000
arg dtype str float64
out float64 3 : 7ff8000000000000 7ff8000000000000 7ff8000000000000
case default/True
tol 0
arg shape ints 2,2
arg fill_value bool 1
out bool 2,2 : 1 1 1 1
case float32/True
tol 0
arg shape ints 3
arg fill_value bool 1
arg dtype str float32
out float32 3 : 3f800000 3f800000 3f800000
case float64/True
tol 0
arg shape ints 3
arg fill_value bool 1
arg dtype str float64
out float64 3 : 3ff0000000000000 3ff0000000000000 3ff0000000000000
case int8/True
tol 0
arg shape ints 3
arg fill_value bool 1
arg dtype str int8
out int8 3 : 1 1 1
case int64/True
tol 0
arg shape ints 3
arg fill_value bool 1
arg dtype str int64
out int64 3 : 1 1 1
case uint8/True
tol 0
arg shape ints 3
arg fill_value bool 1
arg dtype str uint8
out uint8 3 : 1 1 1
case bool/True
tol 0
arg shape ints 3
arg fill_value bool 1
arg dtype str bool
out bool 3 : 1 1 1
case default/False
tol 0
arg shape ints 2,2
arg fill_value bool 0
out bool 2,2 : 0 0 0 0
case float32/False
tol 0
arg shape ints 3
arg fill_value bool 0
arg dtype str float32
out float32 3 : 00000000 00000000 00000000
case float64/False
tol 0
arg shape ints 3
arg fill_value bool 0
arg dtype str float64
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case int8/False
tol 0
arg shape ints 3
arg fill_value bool 0
arg dtype str int8
out int8 3 : 0 0 0
case int64/False
tol 0
arg shape ints 3
arg fill_value bool 0
arg dtype str int64
out int64 3 : 0 0 0
case uint8/False
tol 0
arg shape ints 3
arg fill_value bool 0
arg dtype str uint8
out uint8 3 : 0 0 0
case bool/False
tol 0
arg shape ints 3
arg fill_value bool 0
arg dtype str bool
out bool 3 : 0 0 0
case complex128/2x3-2j
tol 0
arg shape ints 2,3
arg fill_value complex 3ff0000000000000 4000000000000000
arg dtype str complex128
out complex128 2,3 : 3ff0000000000000 4000000000000000 3ff0000000000000 4000000000000000 3ff0000000000000 4000000000000000 3ff0000000000000 4000000000000000 3ff0000000000000 4000000000000000 3ff0000000000000 4000000000000000
case complex64/2x3-2j
tol 0
arg shape ints 2,3
arg fill_value complex 3ff0000000000000 4000000000000000
arg dtype str complex64
out complex64 2,3 : 3f800000 40000000 3f800000 40000000 3f800000 40000000 3f800000 40000000 3f800000 40000000 3f800000 40000000
"""
