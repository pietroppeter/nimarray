## NumPy's values for `eye`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const eyeCases* = """
nimarray-reference 1
numpy 2.5.5
function eye
case bool/3xNone/k0
tol 0
arg n_rows int 3
arg n_cols none
arg k int 0
arg dtype str bool
out bool 3,3 : 1 0 0 0 1 0 0 0 1
case bool/3x4/k0
tol 0
arg n_rows int 3
arg n_cols int 4
arg k int 0
arg dtype str bool
out bool 3,4 : 1 0 0 0 0 1 0 0 0 0 1 0
case bool/4x3/k1
tol 0
arg n_rows int 4
arg n_cols int 3
arg k int 1
arg dtype str bool
out bool 4,3 : 0 1 0 0 0 1 0 0 0 0 0 0
case bool/3x5/k-1
tol 0
arg n_rows int 3
arg n_cols int 5
arg k int -1
arg dtype str bool
out bool 3,5 : 0 0 0 0 0 1 0 0 0 0 0 1 0 0 0
case bool/3x3/k7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int 7
arg dtype str bool
out bool 3,3 : 0 0 0 0 0 0 0 0 0
case bool/3x3/k-7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int -7
arg dtype str bool
out bool 3,3 : 0 0 0 0 0 0 0 0 0
case bool/0xNone/k0
tol 0
arg n_rows int 0
arg n_cols none
arg k int 0
arg dtype str bool
out bool 0,0 :
case bool/2x0/k0
tol 0
arg n_rows int 2
arg n_cols int 0
arg k int 0
arg dtype str bool
out bool 2,0 :
case bool/1x6/k3
tol 0
arg n_rows int 1
arg n_cols int 6
arg k int 3
arg dtype str bool
out bool 1,6 : 0 0 0 1 0 0
case int8/3xNone/k0
tol 0
arg n_rows int 3
arg n_cols none
arg k int 0
arg dtype str int8
out int8 3,3 : 1 0 0 0 1 0 0 0 1
case int8/3x4/k0
tol 0
arg n_rows int 3
arg n_cols int 4
arg k int 0
arg dtype str int8
out int8 3,4 : 1 0 0 0 0 1 0 0 0 0 1 0
case int8/4x3/k1
tol 0
arg n_rows int 4
arg n_cols int 3
arg k int 1
arg dtype str int8
out int8 4,3 : 0 1 0 0 0 1 0 0 0 0 0 0
case int8/3x5/k-1
tol 0
arg n_rows int 3
arg n_cols int 5
arg k int -1
arg dtype str int8
out int8 3,5 : 0 0 0 0 0 1 0 0 0 0 0 1 0 0 0
case int8/3x3/k7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int 7
arg dtype str int8
out int8 3,3 : 0 0 0 0 0 0 0 0 0
case int8/3x3/k-7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int -7
arg dtype str int8
out int8 3,3 : 0 0 0 0 0 0 0 0 0
case int8/0xNone/k0
tol 0
arg n_rows int 0
arg n_cols none
arg k int 0
arg dtype str int8
out int8 0,0 :
case int8/2x0/k0
tol 0
arg n_rows int 2
arg n_cols int 0
arg k int 0
arg dtype str int8
out int8 2,0 :
case int8/1x6/k3
tol 0
arg n_rows int 1
arg n_cols int 6
arg k int 3
arg dtype str int8
out int8 1,6 : 0 0 0 1 0 0
case int16/3xNone/k0
tol 0
arg n_rows int 3
arg n_cols none
arg k int 0
arg dtype str int16
out int16 3,3 : 1 0 0 0 1 0 0 0 1
case int16/3x4/k0
tol 0
arg n_rows int 3
arg n_cols int 4
arg k int 0
arg dtype str int16
out int16 3,4 : 1 0 0 0 0 1 0 0 0 0 1 0
case int16/4x3/k1
tol 0
arg n_rows int 4
arg n_cols int 3
arg k int 1
arg dtype str int16
out int16 4,3 : 0 1 0 0 0 1 0 0 0 0 0 0
case int16/3x5/k-1
tol 0
arg n_rows int 3
arg n_cols int 5
arg k int -1
arg dtype str int16
out int16 3,5 : 0 0 0 0 0 1 0 0 0 0 0 1 0 0 0
case int16/3x3/k7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int 7
arg dtype str int16
out int16 3,3 : 0 0 0 0 0 0 0 0 0
case int16/3x3/k-7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int -7
arg dtype str int16
out int16 3,3 : 0 0 0 0 0 0 0 0 0
case int16/0xNone/k0
tol 0
arg n_rows int 0
arg n_cols none
arg k int 0
arg dtype str int16
out int16 0,0 :
case int16/2x0/k0
tol 0
arg n_rows int 2
arg n_cols int 0
arg k int 0
arg dtype str int16
out int16 2,0 :
case int16/1x6/k3
tol 0
arg n_rows int 1
arg n_cols int 6
arg k int 3
arg dtype str int16
out int16 1,6 : 0 0 0 1 0 0
case int32/3xNone/k0
tol 0
arg n_rows int 3
arg n_cols none
arg k int 0
arg dtype str int32
out int32 3,3 : 1 0 0 0 1 0 0 0 1
case int32/3x4/k0
tol 0
arg n_rows int 3
arg n_cols int 4
arg k int 0
arg dtype str int32
out int32 3,4 : 1 0 0 0 0 1 0 0 0 0 1 0
case int32/4x3/k1
tol 0
arg n_rows int 4
arg n_cols int 3
arg k int 1
arg dtype str int32
out int32 4,3 : 0 1 0 0 0 1 0 0 0 0 0 0
case int32/3x5/k-1
tol 0
arg n_rows int 3
arg n_cols int 5
arg k int -1
arg dtype str int32
out int32 3,5 : 0 0 0 0 0 1 0 0 0 0 0 1 0 0 0
case int32/3x3/k7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int 7
arg dtype str int32
out int32 3,3 : 0 0 0 0 0 0 0 0 0
case int32/3x3/k-7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int -7
arg dtype str int32
out int32 3,3 : 0 0 0 0 0 0 0 0 0
case int32/0xNone/k0
tol 0
arg n_rows int 0
arg n_cols none
arg k int 0
arg dtype str int32
out int32 0,0 :
case int32/2x0/k0
tol 0
arg n_rows int 2
arg n_cols int 0
arg k int 0
arg dtype str int32
out int32 2,0 :
case int32/1x6/k3
tol 0
arg n_rows int 1
arg n_cols int 6
arg k int 3
arg dtype str int32
out int32 1,6 : 0 0 0 1 0 0
case int64/3xNone/k0
tol 0
arg n_rows int 3
arg n_cols none
arg k int 0
arg dtype str int64
out int64 3,3 : 1 0 0 0 1 0 0 0 1
case int64/3x4/k0
tol 0
arg n_rows int 3
arg n_cols int 4
arg k int 0
arg dtype str int64
out int64 3,4 : 1 0 0 0 0 1 0 0 0 0 1 0
case int64/4x3/k1
tol 0
arg n_rows int 4
arg n_cols int 3
arg k int 1
arg dtype str int64
out int64 4,3 : 0 1 0 0 0 1 0 0 0 0 0 0
case int64/3x5/k-1
tol 0
arg n_rows int 3
arg n_cols int 5
arg k int -1
arg dtype str int64
out int64 3,5 : 0 0 0 0 0 1 0 0 0 0 0 1 0 0 0
case int64/3x3/k7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int 7
arg dtype str int64
out int64 3,3 : 0 0 0 0 0 0 0 0 0
case int64/3x3/k-7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int -7
arg dtype str int64
out int64 3,3 : 0 0 0 0 0 0 0 0 0
case int64/0xNone/k0
tol 0
arg n_rows int 0
arg n_cols none
arg k int 0
arg dtype str int64
out int64 0,0 :
case int64/2x0/k0
tol 0
arg n_rows int 2
arg n_cols int 0
arg k int 0
arg dtype str int64
out int64 2,0 :
case int64/1x6/k3
tol 0
arg n_rows int 1
arg n_cols int 6
arg k int 3
arg dtype str int64
out int64 1,6 : 0 0 0 1 0 0
case uint8/3xNone/k0
tol 0
arg n_rows int 3
arg n_cols none
arg k int 0
arg dtype str uint8
out uint8 3,3 : 1 0 0 0 1 0 0 0 1
case uint8/3x4/k0
tol 0
arg n_rows int 3
arg n_cols int 4
arg k int 0
arg dtype str uint8
out uint8 3,4 : 1 0 0 0 0 1 0 0 0 0 1 0
case uint8/4x3/k1
tol 0
arg n_rows int 4
arg n_cols int 3
arg k int 1
arg dtype str uint8
out uint8 4,3 : 0 1 0 0 0 1 0 0 0 0 0 0
case uint8/3x5/k-1
tol 0
arg n_rows int 3
arg n_cols int 5
arg k int -1
arg dtype str uint8
out uint8 3,5 : 0 0 0 0 0 1 0 0 0 0 0 1 0 0 0
case uint8/3x3/k7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int 7
arg dtype str uint8
out uint8 3,3 : 0 0 0 0 0 0 0 0 0
case uint8/3x3/k-7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int -7
arg dtype str uint8
out uint8 3,3 : 0 0 0 0 0 0 0 0 0
case uint8/0xNone/k0
tol 0
arg n_rows int 0
arg n_cols none
arg k int 0
arg dtype str uint8
out uint8 0,0 :
case uint8/2x0/k0
tol 0
arg n_rows int 2
arg n_cols int 0
arg k int 0
arg dtype str uint8
out uint8 2,0 :
case uint8/1x6/k3
tol 0
arg n_rows int 1
arg n_cols int 6
arg k int 3
arg dtype str uint8
out uint8 1,6 : 0 0 0 1 0 0
case uint16/3xNone/k0
tol 0
arg n_rows int 3
arg n_cols none
arg k int 0
arg dtype str uint16
out uint16 3,3 : 1 0 0 0 1 0 0 0 1
case uint16/3x4/k0
tol 0
arg n_rows int 3
arg n_cols int 4
arg k int 0
arg dtype str uint16
out uint16 3,4 : 1 0 0 0 0 1 0 0 0 0 1 0
case uint16/4x3/k1
tol 0
arg n_rows int 4
arg n_cols int 3
arg k int 1
arg dtype str uint16
out uint16 4,3 : 0 1 0 0 0 1 0 0 0 0 0 0
case uint16/3x5/k-1
tol 0
arg n_rows int 3
arg n_cols int 5
arg k int -1
arg dtype str uint16
out uint16 3,5 : 0 0 0 0 0 1 0 0 0 0 0 1 0 0 0
case uint16/3x3/k7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int 7
arg dtype str uint16
out uint16 3,3 : 0 0 0 0 0 0 0 0 0
case uint16/3x3/k-7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int -7
arg dtype str uint16
out uint16 3,3 : 0 0 0 0 0 0 0 0 0
case uint16/0xNone/k0
tol 0
arg n_rows int 0
arg n_cols none
arg k int 0
arg dtype str uint16
out uint16 0,0 :
case uint16/2x0/k0
tol 0
arg n_rows int 2
arg n_cols int 0
arg k int 0
arg dtype str uint16
out uint16 2,0 :
case uint16/1x6/k3
tol 0
arg n_rows int 1
arg n_cols int 6
arg k int 3
arg dtype str uint16
out uint16 1,6 : 0 0 0 1 0 0
case uint32/3xNone/k0
tol 0
arg n_rows int 3
arg n_cols none
arg k int 0
arg dtype str uint32
out uint32 3,3 : 1 0 0 0 1 0 0 0 1
case uint32/3x4/k0
tol 0
arg n_rows int 3
arg n_cols int 4
arg k int 0
arg dtype str uint32
out uint32 3,4 : 1 0 0 0 0 1 0 0 0 0 1 0
case uint32/4x3/k1
tol 0
arg n_rows int 4
arg n_cols int 3
arg k int 1
arg dtype str uint32
out uint32 4,3 : 0 1 0 0 0 1 0 0 0 0 0 0
case uint32/3x5/k-1
tol 0
arg n_rows int 3
arg n_cols int 5
arg k int -1
arg dtype str uint32
out uint32 3,5 : 0 0 0 0 0 1 0 0 0 0 0 1 0 0 0
case uint32/3x3/k7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int 7
arg dtype str uint32
out uint32 3,3 : 0 0 0 0 0 0 0 0 0
case uint32/3x3/k-7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int -7
arg dtype str uint32
out uint32 3,3 : 0 0 0 0 0 0 0 0 0
case uint32/0xNone/k0
tol 0
arg n_rows int 0
arg n_cols none
arg k int 0
arg dtype str uint32
out uint32 0,0 :
case uint32/2x0/k0
tol 0
arg n_rows int 2
arg n_cols int 0
arg k int 0
arg dtype str uint32
out uint32 2,0 :
case uint32/1x6/k3
tol 0
arg n_rows int 1
arg n_cols int 6
arg k int 3
arg dtype str uint32
out uint32 1,6 : 0 0 0 1 0 0
case uint64/3xNone/k0
tol 0
arg n_rows int 3
arg n_cols none
arg k int 0
arg dtype str uint64
out uint64 3,3 : 1 0 0 0 1 0 0 0 1
case uint64/3x4/k0
tol 0
arg n_rows int 3
arg n_cols int 4
arg k int 0
arg dtype str uint64
out uint64 3,4 : 1 0 0 0 0 1 0 0 0 0 1 0
case uint64/4x3/k1
tol 0
arg n_rows int 4
arg n_cols int 3
arg k int 1
arg dtype str uint64
out uint64 4,3 : 0 1 0 0 0 1 0 0 0 0 0 0
case uint64/3x5/k-1
tol 0
arg n_rows int 3
arg n_cols int 5
arg k int -1
arg dtype str uint64
out uint64 3,5 : 0 0 0 0 0 1 0 0 0 0 0 1 0 0 0
case uint64/3x3/k7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int 7
arg dtype str uint64
out uint64 3,3 : 0 0 0 0 0 0 0 0 0
case uint64/3x3/k-7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int -7
arg dtype str uint64
out uint64 3,3 : 0 0 0 0 0 0 0 0 0
case uint64/0xNone/k0
tol 0
arg n_rows int 0
arg n_cols none
arg k int 0
arg dtype str uint64
out uint64 0,0 :
case uint64/2x0/k0
tol 0
arg n_rows int 2
arg n_cols int 0
arg k int 0
arg dtype str uint64
out uint64 2,0 :
case uint64/1x6/k3
tol 0
arg n_rows int 1
arg n_cols int 6
arg k int 3
arg dtype str uint64
out uint64 1,6 : 0 0 0 1 0 0
case float32/3xNone/k0
tol 0
arg n_rows int 3
arg n_cols none
arg k int 0
arg dtype str float32
out float32 3,3 : 3f800000 00000000 00000000 00000000 3f800000 00000000 00000000 00000000 3f800000
case float32/3x4/k0
tol 0
arg n_rows int 3
arg n_cols int 4
arg k int 0
arg dtype str float32
out float32 3,4 : 3f800000 00000000 00000000 00000000 00000000 3f800000 00000000 00000000 00000000 00000000 3f800000 00000000
case float32/4x3/k1
tol 0
arg n_rows int 4
arg n_cols int 3
arg k int 1
arg dtype str float32
out float32 4,3 : 00000000 3f800000 00000000 00000000 00000000 3f800000 00000000 00000000 00000000 00000000 00000000 00000000
case float32/3x5/k-1
tol 0
arg n_rows int 3
arg n_cols int 5
arg k int -1
arg dtype str float32
out float32 3,5 : 00000000 00000000 00000000 00000000 00000000 3f800000 00000000 00000000 00000000 00000000 00000000 3f800000 00000000 00000000 00000000
case float32/3x3/k7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int 7
arg dtype str float32
out float32 3,3 : 00000000 00000000 00000000 00000000 00000000 00000000 00000000 00000000 00000000
case float32/3x3/k-7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int -7
arg dtype str float32
out float32 3,3 : 00000000 00000000 00000000 00000000 00000000 00000000 00000000 00000000 00000000
case float32/0xNone/k0
tol 0
arg n_rows int 0
arg n_cols none
arg k int 0
arg dtype str float32
out float32 0,0 :
case float32/2x0/k0
tol 0
arg n_rows int 2
arg n_cols int 0
arg k int 0
arg dtype str float32
out float32 2,0 :
case float32/1x6/k3
tol 0
arg n_rows int 1
arg n_cols int 6
arg k int 3
arg dtype str float32
out float32 1,6 : 00000000 00000000 00000000 3f800000 00000000 00000000
case float64/3xNone/k0
tol 0
arg n_rows int 3
arg n_cols none
arg k int 0
arg dtype str float64
out float64 3,3 : 3ff0000000000000 0000000000000000 0000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 0000000000000000 3ff0000000000000
case float64/3x4/k0
tol 0
arg n_rows int 3
arg n_cols int 4
arg k int 0
arg dtype str float64
out float64 3,4 : 3ff0000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 3ff0000000000000 0000000000000000
case float64/4x3/k1
tol 0
arg n_rows int 4
arg n_cols int 3
arg k int 1
arg dtype str float64
out float64 4,3 : 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000
case float64/3x5/k-1
tol 0
arg n_rows int 3
arg n_cols int 5
arg k int -1
arg dtype str float64
out float64 3,5 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 0000000000000000
case float64/3x3/k7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int 7
arg dtype str float64
out float64 3,3 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000
case float64/3x3/k-7
tol 0
arg n_rows int 3
arg n_cols int 3
arg k int -7
arg dtype str float64
out float64 3,3 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000
case float64/0xNone/k0
tol 0
arg n_rows int 0
arg n_cols none
arg k int 0
arg dtype str float64
out float64 0,0 :
case float64/2x0/k0
tol 0
arg n_rows int 2
arg n_cols int 0
arg k int 0
arg dtype str float64
out float64 2,0 :
case float64/1x6/k3
tol 0
arg n_rows int 1
arg n_cols int 6
arg k int 3
arg dtype str float64
out float64 1,6 : 0000000000000000 0000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000
"""
