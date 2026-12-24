## NumPy's values for `count_nonzero`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const countNonzeroCases* = """
nimarray-reference 1
numpy 2.5.5
function count_nonzero
case bool/special
tol 0
in x bool 6 : 1 0 0 1 1 0
out int64 - : 3
case bool/3x4
tol 0
in x bool 3,4 : 1 0 0 0 0 0 0 1 0 0 0 1
out int64 - : 3
case bool/2x3x4
tol 0
in x bool 2,3,4 : 1 0 0 0 0 0 0 1 0 0 0 1 0 0 0 1 0 0 0 1 1 0 0 0
out int64 - : 6
case bool/none
tol 0
in x bool 2,2 : 0 0 0 0
out int64 - : 0
case bool/empty
tol 0
in x bool 0 :
out int64 - : 0
case bool/transposed
tol 0
in x bool 4,3 : 1 0 0 0 0 0 0 0 0 0 1 1
out int64 - : 3
case bool/3x4-axis0
tol 0
in x bool 3,4 : 1 0 0 0 0 0 0 1 0 0 0 1
arg axis int 0
out int64 4 : 1 0 0 2
case bool/2x3x4-axis1-keepdims
tol 0
in x bool 2,3,4 : 1 0 0 0 0 0 0 1 0 0 0 1 0 0 0 1 0 0 0 1 1 0 0 0
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 1 0 0 2 1 0 0 2
case int8/special
tol 0
in x int8 12 : 3 0 127 1 3 -128 0 2 127 1 2 3
out int64 - : 10
case int8/3x4
tol 0
in x int8 3,4 : 127 -128 62 27 49 0 -82 0 -7 50 0 78
out int64 - : 9
case int8/2x3x4
tol 0
in x int8 2,3,4 : 127 -128 62 27 49 0 -82 0 -7 50 0 78 -7 50 0 78 49 0 -82 0 127 -128 62 27
out int64 - : 18
case int8/none
tol 0
in x int8 2,2 : 0 0 0 0
out int64 - : 0
case int8/empty
tol 0
in x int8 0 :
out int64 - : 0
case int8/transposed
tol 0
in x int8 4,3 : 127 49 -7 -128 0 50 62 -82 0 27 0 78
out int64 - : 9
case int8/3x4-axis0
tol 0
in x int8 3,4 : 127 -128 62 27 49 0 -82 0 -7 50 0 78
arg axis int 0
out int64 4 : 3 2 2 2
case int8/2x3x4-axis1-keepdims
tol 0
in x int8 2,3,4 : 127 -128 62 27 49 0 -82 0 -7 50 0 78 -7 50 0 78 49 0 -82 0 127 -128 62 27
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 3 2 2 2 3 2 2 2
case int64/special
tol 0
in x int64 12 : 3 0 9223372036854775807 1 3 -9223372036854775808 0 2 9223372036854775807 1 2 3
out int64 - : 10
case int64/3x4
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 0 -23 0 -92 -7 -57 0 64 0 0
out int64 - : 7
case int64/2x3x4
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 0 -23 0 -92 -7 -57 0 64 0 0 0 64 0 0 0 -92 -7 -57 9223372036854775807 -9223372036854775808 0 -23
out int64 - : 14
case int64/none
tol 0
in x int64 2,2 : 0 0 0 0
out int64 - : 0
case int64/empty
tol 0
in x int64 0 :
out int64 - : 0
case int64/transposed
tol 0
in x int64 4,3 : 9223372036854775807 0 0 -9223372036854775808 -92 64 0 -7 0 -23 -57 0
out int64 - : 7
case int64/3x4-axis0
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 0 -23 0 -92 -7 -57 0 64 0 0
arg axis int 0
out int64 4 : 1 3 1 2
case int64/2x3x4-axis1-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 0 -23 0 -92 -7 -57 0 64 0 0 0 64 0 0 0 -92 -7 -57 9223372036854775807 -9223372036854775808 0 -23
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 1 3 1 2 1 3 1 2
case uint8/special
tol 0
in x uint8 12 : 3 0 255 1 3 0 0 2 255 1 2 3
out int64 - : 9
case uint8/3x4
tol 0
in x uint8 3,4 : 0 0 0 11 0 91 0 98 0 61 0 47
out int64 - : 5
case uint8/2x3x4
tol 0
in x uint8 2,3,4 : 0 0 0 11 0 91 0 98 0 61 0 47 0 61 0 47 0 91 0 98 0 0 0 11
out int64 - : 10
case uint8/none
tol 0
in x uint8 2,2 : 0 0 0 0
out int64 - : 0
case uint8/empty
tol 0
in x uint8 0 :
out int64 - : 0
case uint8/transposed
tol 0
in x uint8 4,3 : 0 0 0 0 91 61 0 0 0 11 98 47
out int64 - : 5
case uint8/3x4-axis0
tol 0
in x uint8 3,4 : 0 0 0 11 0 91 0 98 0 61 0 47
arg axis int 0
out int64 4 : 0 2 0 3
case uint8/2x3x4-axis1-keepdims
tol 0
in x uint8 2,3,4 : 0 0 0 11 0 91 0 98 0 61 0 47 0 61 0 47 0 91 0 98 0 0 0 11
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 0 2 0 3 0 2 0 3
case uint64/special
tol 0
in x uint64 12 : 3 0 18446744073709551615 1 3 0 0 2 18446744073709551615 1 2 3
out int64 - : 9
case uint64/3x4
tol 0
in x uint64 3,4 : 0 0 54 72 4 0 0 74 0 26 0 51
out int64 - : 6
case uint64/2x3x4
tol 0
in x uint64 2,3,4 : 0 0 54 72 4 0 0 74 0 26 0 51 0 26 0 51 4 0 0 74 0 0 54 72
out int64 - : 12
case uint64/none
tol 0
in x uint64 2,2 : 0 0 0 0
out int64 - : 0
case uint64/empty
tol 0
in x uint64 0 :
out int64 - : 0
case uint64/transposed
tol 0
in x uint64 4,3 : 0 4 0 0 0 26 54 0 0 72 74 51
out int64 - : 6
case uint64/3x4-axis0
tol 0
in x uint64 3,4 : 0 0 54 72 4 0 0 74 0 26 0 51
arg axis int 0
out int64 4 : 1 1 1 3
case uint64/2x3x4-axis1-keepdims
tol 0
in x uint64 2,3,4 : 0 0 54 72 4 0 0 74 0 26 0 51 0 26 0 51 4 0 0 74 0 0 54 72
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 1 1 1 3 1 1 1 3
case float32/special
tol 0
in x float32 14 : 40200000 80000000 00000000 7fc00000 bfc00000 7f800000 40200000 ff800000 00000000 80000000 7fc00000 3a83126f bfc00000 40e00000
out int64 - : 10
case float32/3x4
tol 0
in x float32 3,4 : 3f822139 bf112c26 00000000 bfdf7b69 3fc10b9f bfd45f55 bf23ed60 bffc946e 3ea4eac4 00000000 3d86262a 3f55337c
out int64 - : 10
case float32/2x3x4
tol 0
in x float32 2,3,4 : 3f822139 bf112c26 00000000 bfdf7b69 3fc10b9f bfd45f55 bf23ed60 bffc946e 3ea4eac4 00000000 3d86262a 3f55337c 3ea4eac4 00000000 3d86262a 3f55337c 3fc10b9f bfd45f55 bf23ed60 bffc946e 3f822139 bf112c26 00000000 bfdf7b69
out int64 - : 20
case float32/none
tol 0
in x float32 2,2 : 00000000 00000000 00000000 00000000
out int64 - : 0
case float32/empty
tol 0
in x float32 0 :
out int64 - : 0
case float32/transposed
tol 0
in x float32 4,3 : 3f822139 3fc10b9f 3ea4eac4 bf112c26 bfd45f55 00000000 00000000 bf23ed60 3d86262a bfdf7b69 bffc946e 3f55337c
out int64 - : 10
case float32/3x4-axis0
tol 0
in x float32 3,4 : 3f822139 bf112c26 00000000 bfdf7b69 3fc10b9f bfd45f55 bf23ed60 bffc946e 3ea4eac4 00000000 3d86262a 3f55337c
arg axis int 0
out int64 4 : 3 2 2 3
case float32/2x3x4-axis1-keepdims
tol 0
in x float32 2,3,4 : 3f822139 bf112c26 00000000 bfdf7b69 3fc10b9f bfd45f55 bf23ed60 bffc946e 3ea4eac4 00000000 3d86262a 3f55337c 3ea4eac4 00000000 3d86262a 3f55337c 3fc10b9f bfd45f55 bf23ed60 bffc946e 3f822139 bf112c26 00000000 bfdf7b69
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 3 2 2 3 3 2 2 3
case float64/special
tol 0
in x float64 14 : 4004000000000000 8000000000000000 0000000000000000 7ff8000000000000 bff8000000000000 7ff0000000000000 4004000000000000 fff0000000000000 0000000000000000 8000000000000000 7ff8000000000000 3f50624dd2f1a9fc bff8000000000000 401c000000000000
out int64 - : 10
case float64/3x4
tol 0
in x float64 3,4 : bff88a79eef121f2 0000000000000000 0000000000000000 0000000000000000 0000000000000000 bffb25eb4b258900 0000000000000000 3fe803379137d9f8 bfe61b148c0c3898 0000000000000000 0000000000000000 0000000000000000
out int64 - : 4
case float64/2x3x4
tol 0
in x float64 2,3,4 : bff88a79eef121f2 0000000000000000 0000000000000000 0000000000000000 0000000000000000 bffb25eb4b258900 0000000000000000 3fe803379137d9f8 bfe61b148c0c3898 0000000000000000 0000000000000000 0000000000000000 bfe61b148c0c3898 0000000000000000 0000000000000000 0000000000000000 0000000000000000 bffb25eb4b258900 0000000000000000 3fe803379137d9f8 bff88a79eef121f2 0000000000000000 0000000000000000 0000000000000000
out int64 - : 8
case float64/none
tol 0
in x float64 2,2 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000
out int64 - : 0
case float64/empty
tol 0
in x float64 0 :
out int64 - : 0
case float64/transposed
tol 0
in x float64 4,3 : bff88a79eef121f2 0000000000000000 bfe61b148c0c3898 0000000000000000 bffb25eb4b258900 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 3fe803379137d9f8 0000000000000000
out int64 - : 4
case float64/3x4-axis0
tol 0
in x float64 3,4 : bff88a79eef121f2 0000000000000000 0000000000000000 0000000000000000 0000000000000000 bffb25eb4b258900 0000000000000000 3fe803379137d9f8 bfe61b148c0c3898 0000000000000000 0000000000000000 0000000000000000
arg axis int 0
out int64 4 : 2 1 0 1
case float64/2x3x4-axis1-keepdims
tol 0
in x float64 2,3,4 : bff88a79eef121f2 0000000000000000 0000000000000000 0000000000000000 0000000000000000 bffb25eb4b258900 0000000000000000 3fe803379137d9f8 bfe61b148c0c3898 0000000000000000 0000000000000000 0000000000000000 bfe61b148c0c3898 0000000000000000 0000000000000000 0000000000000000 0000000000000000 bffb25eb4b258900 0000000000000000 3fe803379137d9f8 bff88a79eef121f2 0000000000000000 0000000000000000 0000000000000000
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 2 1 0 1 2 1 0 1
"""
