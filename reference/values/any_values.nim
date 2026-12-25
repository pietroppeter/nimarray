## NumPy's values for `any`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const anyCases* = """
nimarray-reference 1
numpy 2.5.5
function any
case bool/n0
tol 0
in x bool 0 :
out bool - : 0
case bool/n1
tol 0
in x bool 1 : 1
out bool - : 1
case bool/n2
tol 0
in x bool 2 : 1 1
out bool - : 1
case bool/n9
tol 0
in x bool 9 : 0 0 0 1 0 1 1 0 1
out bool - : 1
case bool/special
tol 0
in x bool 6 : 1 0 0 1 1 0
out bool - : 1
case bool/3x4-all
tol 0
in x bool 3,4 : 1 0 0 1 0 1 0 0 0 0 0 1
arg axis none
out bool - : 1
case bool/3x4-axis0
tol 0
in x bool 3,4 : 1 0 0 1 0 1 0 0 0 0 0 1
arg axis int 0
out bool 4 : 1 1 0 1
case bool/3x4-axis1
tol 0
in x bool 3,4 : 1 0 0 1 0 1 0 0 0 0 0 1
arg axis int 1
out bool 3 : 1 1 1
case bool/3x4-axis-1
tol 0
in x bool 3,4 : 1 0 0 1 0 1 0 0 0 0 0 1
arg axis int -1
out bool 3 : 1 1 1
case bool/3x4-axis-2
tol 0
in x bool 3,4 : 1 0 0 1 0 1 0 0 0 0 0 1
arg axis int -2
out bool 4 : 1 1 0 1
case bool/3x4-axes0+1
tol 0
in x bool 3,4 : 1 0 0 1 0 1 0 0 0 0 0 1
arg axis ints 0,1
out bool - : 1
case bool/3x4-axes1+0
tol 0
in x bool 3,4 : 1 0 0 1 0 1 0 0 0 0 0 1
arg axis ints 1,0
out bool - : 1
case bool/2x3x4-all
tol 0
in x bool 2,3,4 : 1 1 1 0 0 1 0 0 0 0 1 0 0 1 0 0 0 0 0 1 1 1 1 0
arg axis none
out bool - : 1
case bool/2x3x4-axis0
tol 0
in x bool 2,3,4 : 1 1 1 0 0 1 0 0 0 0 1 0 0 1 0 0 0 0 0 1 1 1 1 0
arg axis int 0
out bool 3,4 : 1 1 1 0 0 1 0 1 1 1 1 0
case bool/2x3x4-axis1
tol 0
in x bool 2,3,4 : 1 1 1 0 0 1 0 0 0 0 1 0 0 1 0 0 0 0 0 1 1 1 1 0
arg axis int 1
out bool 2,4 : 1 1 1 0 1 1 1 1
case bool/2x3x4-axis2
tol 0
in x bool 2,3,4 : 1 1 1 0 0 1 0 0 0 0 1 0 0 1 0 0 0 0 0 1 1 1 1 0
arg axis int 2
out bool 2,3 : 1 1 1 1 1 1
case bool/2x3x4-axes0+2
tol 0
in x bool 2,3,4 : 1 1 1 0 0 1 0 0 0 0 1 0 0 1 0 0 0 0 0 1 1 1 1 0
arg axis ints 0,2
out bool 3 : 1 1 1
case bool/2x3x4-axes1+2
tol 0
in x bool 2,3,4 : 1 1 1 0 0 1 0 0 0 0 1 0 0 1 0 0 0 0 0 1 1 1 1 0
arg axis ints 1,2
out bool 2 : 1 1
case bool/2x3x4-axes0+1
tol 0
in x bool 2,3,4 : 1 1 1 0 0 1 0 0 0 0 1 0 0 1 0 0 0 0 0 1 1 1 1 0
arg axis ints 0,1
out bool 4 : 1 1 1 1
case bool/2x3x4-axes0+1+2
tol 0
in x bool 2,3,4 : 1 1 1 0 0 1 0 0 0 0 1 0 0 1 0 0 0 0 0 1 1 1 1 0
arg axis ints 0,1,2
out bool - : 1
case bool/2x3x4-axes
tol 0
in x bool 2,3,4 : 1 1 1 0 0 1 0 0 0 0 1 0 0 1 0 0 0 0 0 1 1 1 1 0
arg axis ints -
out bool 2,3,4 : 1 1 1 0 0 1 0 0 0 0 1 0 0 1 0 0 0 0 0 1 1 1 1 0
case bool/2x3x4-axis1-keepdims
tol 0
in x bool 2,3,4 : 1 1 1 0 0 1 0 0 0 0 1 0 0 1 0 0 0 0 0 1 1 1 1 0
arg axis int 1
arg keepdims bool 1
out bool 2,1,4 : 1 1 1 0 1 1 1 1
case bool/2x3x4-all-keepdims
tol 0
in x bool 2,3,4 : 1 1 1 0 0 1 0 0 0 0 1 0 0 1 0 0 0 0 0 1 1 1 1 0
arg keepdims bool 1
out bool 1,1,1 : 1
case bool/2x3x4-axes-keepdims
tol 0
in x bool 2,3,4 : 1 1 1 0 0 1 0 0 0 0 1 0 0 1 0 0 0 0 0 1 1 1 1 0
arg axis ints 0,2
arg keepdims bool 1
out bool 1,3,1 : 1 1 1
case bool/3x1-all
tol 0
in x bool 3,1 : 1 0 1
arg axis none
out bool - : 1
case bool/3x1-axis0
tol 0
in x bool 3,1 : 1 0 1
arg axis int 0
out bool 1 : 1
case bool/3x1-axis1
tol 0
in x bool 3,1 : 1 0 1
arg axis int 1
out bool 3 : 1 0 1
case bool/2x0x3-all
tol 0
in x bool 2,0,3 :
arg axis none
out bool - : 0
case bool/2x0x3-axis0
tol 0
in x bool 2,0,3 :
arg axis int 0
out bool 0,3 :
case bool/2x0x3-axis1
tol 0
in x bool 2,0,3 :
arg axis int 1
out bool 2,3 : 0 0 0 0 0 0
case bool/2x0x3-axis2
tol 0
in x bool 2,0,3 :
arg axis int 2
out bool 2,0 :
case bool/2x0x3-axis1-keepdims
tol 0
in x bool 2,0,3 :
arg axis int 1
arg keepdims bool 1
out bool 2,1,3 : 0 0 0 0 0 0
case bool/2x0x3-all-keepdims
tol 0
in x bool 2,0,3 :
arg keepdims bool 1
out bool 1,1,1 : 0
case bool/2x0x3-axes-keepdims
tol 0
in x bool 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out bool 1,0,1 :
case bool/scalar-all
tol 0
in x bool - : 0
arg axis none
out bool - : 0
case int8/n0
tol 0
in x int8 0 :
out bool - : 0
case int8/n1
tol 0
in x int8 1 : 127
out bool - : 1
case int8/n2
tol 0
in x int8 2 : 127 -128
out bool - : 1
case int8/n9
tol 0
in x int8 9 : 127 -128 43 -85 -48 83 -16 -47 -6
out bool - : 1
case int8/special
tol 0
in x int8 12 : 3 0 127 1 3 -128 0 2 127 1 2 3
out bool - : 1
case int8/3x4-all
tol 0
in x int8 3,4 : 127 -128 -29 100 -23 5 -21 -3 82 100 -64 71
arg axis none
out bool - : 1
case int8/3x4-axis0
tol 0
in x int8 3,4 : 127 -128 -29 100 -23 5 -21 -3 82 100 -64 71
arg axis int 0
out bool 4 : 1 1 1 1
case int8/3x4-axis1
tol 0
in x int8 3,4 : 127 -128 -29 100 -23 5 -21 -3 82 100 -64 71
arg axis int 1
out bool 3 : 1 1 1
case int8/3x4-axis-1
tol 0
in x int8 3,4 : 127 -128 -29 100 -23 5 -21 -3 82 100 -64 71
arg axis int -1
out bool 3 : 1 1 1
case int8/3x4-axis-2
tol 0
in x int8 3,4 : 127 -128 -29 100 -23 5 -21 -3 82 100 -64 71
arg axis int -2
out bool 4 : 1 1 1 1
case int8/3x4-axes0+1
tol 0
in x int8 3,4 : 127 -128 -29 100 -23 5 -21 -3 82 100 -64 71
arg axis ints 0,1
out bool - : 1
case int8/3x4-axes1+0
tol 0
in x int8 3,4 : 127 -128 -29 100 -23 5 -21 -3 82 100 -64 71
arg axis ints 1,0
out bool - : 1
case int8/2x3x4-all
tol 0
in x int8 2,3,4 : 127 -128 -8 -3 -72 54 66 -62 33 -53 -74 -61 -51 100 21 -27 -44 -91 38 20 -40 -3 -90 -68
arg axis none
out bool - : 1
case int8/2x3x4-axis0
tol 0
in x int8 2,3,4 : 127 -128 -8 -3 -72 54 66 -62 33 -53 -74 -61 -51 100 21 -27 -44 -91 38 20 -40 -3 -90 -68
arg axis int 0
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case int8/2x3x4-axis1
tol 0
in x int8 2,3,4 : 127 -128 -8 -3 -72 54 66 -62 33 -53 -74 -61 -51 100 21 -27 -44 -91 38 20 -40 -3 -90 -68
arg axis int 1
out bool 2,4 : 1 1 1 1 1 1 1 1
case int8/2x3x4-axis2
tol 0
in x int8 2,3,4 : 127 -128 -8 -3 -72 54 66 -62 33 -53 -74 -61 -51 100 21 -27 -44 -91 38 20 -40 -3 -90 -68
arg axis int 2
out bool 2,3 : 1 1 1 1 1 1
case int8/2x3x4-axes0+2
tol 0
in x int8 2,3,4 : 127 -128 -8 -3 -72 54 66 -62 33 -53 -74 -61 -51 100 21 -27 -44 -91 38 20 -40 -3 -90 -68
arg axis ints 0,2
out bool 3 : 1 1 1
case int8/2x3x4-axes1+2
tol 0
in x int8 2,3,4 : 127 -128 -8 -3 -72 54 66 -62 33 -53 -74 -61 -51 100 21 -27 -44 -91 38 20 -40 -3 -90 -68
arg axis ints 1,2
out bool 2 : 1 1
case int8/2x3x4-axes0+1
tol 0
in x int8 2,3,4 : 127 -128 -8 -3 -72 54 66 -62 33 -53 -74 -61 -51 100 21 -27 -44 -91 38 20 -40 -3 -90 -68
arg axis ints 0,1
out bool 4 : 1 1 1 1
case int8/2x3x4-axes0+1+2
tol 0
in x int8 2,3,4 : 127 -128 -8 -3 -72 54 66 -62 33 -53 -74 -61 -51 100 21 -27 -44 -91 38 20 -40 -3 -90 -68
arg axis ints 0,1,2
out bool - : 1
case int8/2x3x4-axes
tol 0
in x int8 2,3,4 : 127 -128 -8 -3 -72 54 66 -62 33 -53 -74 -61 -51 100 21 -27 -44 -91 38 20 -40 -3 -90 -68
arg axis ints -
out bool 2,3,4 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case int8/2x3x4-axis1-keepdims
tol 0
in x int8 2,3,4 : 127 -128 -8 -3 -72 54 66 -62 33 -53 -74 -61 -51 100 21 -27 -44 -91 38 20 -40 -3 -90 -68
arg axis int 1
arg keepdims bool 1
out bool 2,1,4 : 1 1 1 1 1 1 1 1
case int8/2x3x4-all-keepdims
tol 0
in x int8 2,3,4 : 127 -128 -8 -3 -72 54 66 -62 33 -53 -74 -61 -51 100 21 -27 -44 -91 38 20 -40 -3 -90 -68
arg keepdims bool 1
out bool 1,1,1 : 1
case int8/2x3x4-axes-keepdims
tol 0
in x int8 2,3,4 : 127 -128 -8 -3 -72 54 66 -62 33 -53 -74 -61 -51 100 21 -27 -44 -91 38 20 -40 -3 -90 -68
arg axis ints 0,2
arg keepdims bool 1
out bool 1,3,1 : 1 1 1
case int8/3x1-all
tol 0
in x int8 3,1 : 127 -128 33
arg axis none
out bool - : 1
case int8/3x1-axis0
tol 0
in x int8 3,1 : 127 -128 33
arg axis int 0
out bool 1 : 1
case int8/3x1-axis1
tol 0
in x int8 3,1 : 127 -128 33
arg axis int 1
out bool 3 : 1 1 1
case int8/2x0x3-all
tol 0
in x int8 2,0,3 :
arg axis none
out bool - : 0
case int8/2x0x3-axis0
tol 0
in x int8 2,0,3 :
arg axis int 0
out bool 0,3 :
case int8/2x0x3-axis1
tol 0
in x int8 2,0,3 :
arg axis int 1
out bool 2,3 : 0 0 0 0 0 0
case int8/2x0x3-axis2
tol 0
in x int8 2,0,3 :
arg axis int 2
out bool 2,0 :
case int8/2x0x3-axis1-keepdims
tol 0
in x int8 2,0,3 :
arg axis int 1
arg keepdims bool 1
out bool 2,1,3 : 0 0 0 0 0 0
case int8/2x0x3-all-keepdims
tol 0
in x int8 2,0,3 :
arg keepdims bool 1
out bool 1,1,1 : 0
case int8/2x0x3-axes-keepdims
tol 0
in x int8 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out bool 1,0,1 :
case int8/scalar-all
tol 0
in x int8 - : 127
arg axis none
out bool - : 1
case int64/n0
tol 0
in x int64 0 :
out bool - : 0
case int64/n1
tol 0
in x int64 1 : 9223372036854775807
out bool - : 1
case int64/n2
tol 0
in x int64 2 : 9223372036854775807 -9223372036854775808
out bool - : 1
case int64/n9
tol 0
in x int64 9 : 9223372036854775807 -9223372036854775808 -50 -17 83 32 85 -39 -91
out bool - : 1
case int64/special
tol 0
in x int64 12 : 3 0 9223372036854775807 1 3 -9223372036854775808 0 2 9223372036854775807 1 2 3
out bool - : 1
case int64/3x4-all
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -65 -32 -9 66 -67 52 -9 -55 -16 -67
arg axis none
out bool - : 1
case int64/3x4-axis0
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -65 -32 -9 66 -67 52 -9 -55 -16 -67
arg axis int 0
out bool 4 : 1 1 1 1
case int64/3x4-axis1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -65 -32 -9 66 -67 52 -9 -55 -16 -67
arg axis int 1
out bool 3 : 1 1 1
case int64/3x4-axis-1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -65 -32 -9 66 -67 52 -9 -55 -16 -67
arg axis int -1
out bool 3 : 1 1 1
case int64/3x4-axis-2
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -65 -32 -9 66 -67 52 -9 -55 -16 -67
arg axis int -2
out bool 4 : 1 1 1 1
case int64/3x4-axes0+1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -65 -32 -9 66 -67 52 -9 -55 -16 -67
arg axis ints 0,1
out bool - : 1
case int64/3x4-axes1+0
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -65 -32 -9 66 -67 52 -9 -55 -16 -67
arg axis ints 1,0
out bool - : 1
case int64/2x3x4-all
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -52 81 -24 6 38 7 -21 90 77 -58 44 81 25 53 66 53 51 -20 13 43 -3 -23
arg axis none
out bool - : 1
case int64/2x3x4-axis0
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -52 81 -24 6 38 7 -21 90 77 -58 44 81 25 53 66 53 51 -20 13 43 -3 -23
arg axis int 0
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case int64/2x3x4-axis1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -52 81 -24 6 38 7 -21 90 77 -58 44 81 25 53 66 53 51 -20 13 43 -3 -23
arg axis int 1
out bool 2,4 : 1 1 1 1 1 1 1 1
case int64/2x3x4-axis2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -52 81 -24 6 38 7 -21 90 77 -58 44 81 25 53 66 53 51 -20 13 43 -3 -23
arg axis int 2
out bool 2,3 : 1 1 1 1 1 1
case int64/2x3x4-axes0+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -52 81 -24 6 38 7 -21 90 77 -58 44 81 25 53 66 53 51 -20 13 43 -3 -23
arg axis ints 0,2
out bool 3 : 1 1 1
case int64/2x3x4-axes1+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -52 81 -24 6 38 7 -21 90 77 -58 44 81 25 53 66 53 51 -20 13 43 -3 -23
arg axis ints 1,2
out bool 2 : 1 1
case int64/2x3x4-axes0+1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -52 81 -24 6 38 7 -21 90 77 -58 44 81 25 53 66 53 51 -20 13 43 -3 -23
arg axis ints 0,1
out bool 4 : 1 1 1 1
case int64/2x3x4-axes0+1+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -52 81 -24 6 38 7 -21 90 77 -58 44 81 25 53 66 53 51 -20 13 43 -3 -23
arg axis ints 0,1,2
out bool - : 1
case int64/2x3x4-axes
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -52 81 -24 6 38 7 -21 90 77 -58 44 81 25 53 66 53 51 -20 13 43 -3 -23
arg axis ints -
out bool 2,3,4 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case int64/2x3x4-axis1-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -52 81 -24 6 38 7 -21 90 77 -58 44 81 25 53 66 53 51 -20 13 43 -3 -23
arg axis int 1
arg keepdims bool 1
out bool 2,1,4 : 1 1 1 1 1 1 1 1
case int64/2x3x4-all-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -52 81 -24 6 38 7 -21 90 77 -58 44 81 25 53 66 53 51 -20 13 43 -3 -23
arg keepdims bool 1
out bool 1,1,1 : 1
case int64/2x3x4-axes-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -52 81 -24 6 38 7 -21 90 77 -58 44 81 25 53 66 53 51 -20 13 43 -3 -23
arg axis ints 0,2
arg keepdims bool 1
out bool 1,3,1 : 1 1 1
case int64/3x1-all
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 59
arg axis none
out bool - : 1
case int64/3x1-axis0
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 59
arg axis int 0
out bool 1 : 1
case int64/3x1-axis1
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 59
arg axis int 1
out bool 3 : 1 1 1
case int64/2x0x3-all
tol 0
in x int64 2,0,3 :
arg axis none
out bool - : 0
case int64/2x0x3-axis0
tol 0
in x int64 2,0,3 :
arg axis int 0
out bool 0,3 :
case int64/2x0x3-axis1
tol 0
in x int64 2,0,3 :
arg axis int 1
out bool 2,3 : 0 0 0 0 0 0
case int64/2x0x3-axis2
tol 0
in x int64 2,0,3 :
arg axis int 2
out bool 2,0 :
case int64/2x0x3-axis1-keepdims
tol 0
in x int64 2,0,3 :
arg axis int 1
arg keepdims bool 1
out bool 2,1,3 : 0 0 0 0 0 0
case int64/2x0x3-all-keepdims
tol 0
in x int64 2,0,3 :
arg keepdims bool 1
out bool 1,1,1 : 0
case int64/2x0x3-axes-keepdims
tol 0
in x int64 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out bool 1,0,1 :
case int64/scalar-all
tol 0
in x int64 - : 9223372036854775807
arg axis none
out bool - : 1
case uint8/n0
tol 0
in x uint8 0 :
out bool - : 0
case uint8/n1
tol 0
in x uint8 1 : 255
out bool - : 1
case uint8/n2
tol 0
in x uint8 2 : 255 0
out bool - : 1
case uint8/n9
tol 0
in x uint8 9 : 255 0 47 11 17 82 9 41 15
out bool - : 1
case uint8/special
tol 0
in x uint8 12 : 3 0 255 1 3 0 0 2 255 1 2 3
out bool - : 1
case uint8/3x4-all
tol 0
in x uint8 3,4 : 255 0 92 25 15 81 90 56 83 57 28 18
arg axis none
out bool - : 1
case uint8/3x4-axis0
tol 0
in x uint8 3,4 : 255 0 92 25 15 81 90 56 83 57 28 18
arg axis int 0
out bool 4 : 1 1 1 1
case uint8/3x4-axis1
tol 0
in x uint8 3,4 : 255 0 92 25 15 81 90 56 83 57 28 18
arg axis int 1
out bool 3 : 1 1 1
case uint8/3x4-axis-1
tol 0
in x uint8 3,4 : 255 0 92 25 15 81 90 56 83 57 28 18
arg axis int -1
out bool 3 : 1 1 1
case uint8/3x4-axis-2
tol 0
in x uint8 3,4 : 255 0 92 25 15 81 90 56 83 57 28 18
arg axis int -2
out bool 4 : 1 1 1 1
case uint8/3x4-axes0+1
tol 0
in x uint8 3,4 : 255 0 92 25 15 81 90 56 83 57 28 18
arg axis ints 0,1
out bool - : 1
case uint8/3x4-axes1+0
tol 0
in x uint8 3,4 : 255 0 92 25 15 81 90 56 83 57 28 18
arg axis ints 1,0
out bool - : 1
case uint8/2x3x4-all
tol 0
in x uint8 2,3,4 : 255 0 79 22 82 0 88 72 80 5 48 27 20 54 43 10 38 44 29 11 79 48 39 14
arg axis none
out bool - : 1
case uint8/2x3x4-axis0
tol 0
in x uint8 2,3,4 : 255 0 79 22 82 0 88 72 80 5 48 27 20 54 43 10 38 44 29 11 79 48 39 14
arg axis int 0
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case uint8/2x3x4-axis1
tol 0
in x uint8 2,3,4 : 255 0 79 22 82 0 88 72 80 5 48 27 20 54 43 10 38 44 29 11 79 48 39 14
arg axis int 1
out bool 2,4 : 1 1 1 1 1 1 1 1
case uint8/2x3x4-axis2
tol 0
in x uint8 2,3,4 : 255 0 79 22 82 0 88 72 80 5 48 27 20 54 43 10 38 44 29 11 79 48 39 14
arg axis int 2
out bool 2,3 : 1 1 1 1 1 1
case uint8/2x3x4-axes0+2
tol 0
in x uint8 2,3,4 : 255 0 79 22 82 0 88 72 80 5 48 27 20 54 43 10 38 44 29 11 79 48 39 14
arg axis ints 0,2
out bool 3 : 1 1 1
case uint8/2x3x4-axes1+2
tol 0
in x uint8 2,3,4 : 255 0 79 22 82 0 88 72 80 5 48 27 20 54 43 10 38 44 29 11 79 48 39 14
arg axis ints 1,2
out bool 2 : 1 1
case uint8/2x3x4-axes0+1
tol 0
in x uint8 2,3,4 : 255 0 79 22 82 0 88 72 80 5 48 27 20 54 43 10 38 44 29 11 79 48 39 14
arg axis ints 0,1
out bool 4 : 1 1 1 1
case uint8/2x3x4-axes0+1+2
tol 0
in x uint8 2,3,4 : 255 0 79 22 82 0 88 72 80 5 48 27 20 54 43 10 38 44 29 11 79 48 39 14
arg axis ints 0,1,2
out bool - : 1
case uint8/2x3x4-axes
tol 0
in x uint8 2,3,4 : 255 0 79 22 82 0 88 72 80 5 48 27 20 54 43 10 38 44 29 11 79 48 39 14
arg axis ints -
out bool 2,3,4 : 1 0 1 1 1 0 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case uint8/2x3x4-axis1-keepdims
tol 0
in x uint8 2,3,4 : 255 0 79 22 82 0 88 72 80 5 48 27 20 54 43 10 38 44 29 11 79 48 39 14
arg axis int 1
arg keepdims bool 1
out bool 2,1,4 : 1 1 1 1 1 1 1 1
case uint8/2x3x4-all-keepdims
tol 0
in x uint8 2,3,4 : 255 0 79 22 82 0 88 72 80 5 48 27 20 54 43 10 38 44 29 11 79 48 39 14
arg keepdims bool 1
out bool 1,1,1 : 1
case uint8/2x3x4-axes-keepdims
tol 0
in x uint8 2,3,4 : 255 0 79 22 82 0 88 72 80 5 48 27 20 54 43 10 38 44 29 11 79 48 39 14
arg axis ints 0,2
arg keepdims bool 1
out bool 1,3,1 : 1 1 1
case uint8/3x1-all
tol 0
in x uint8 3,1 : 255 0 6
arg axis none
out bool - : 1
case uint8/3x1-axis0
tol 0
in x uint8 3,1 : 255 0 6
arg axis int 0
out bool 1 : 1
case uint8/3x1-axis1
tol 0
in x uint8 3,1 : 255 0 6
arg axis int 1
out bool 3 : 1 0 1
case uint8/2x0x3-all
tol 0
in x uint8 2,0,3 :
arg axis none
out bool - : 0
case uint8/2x0x3-axis0
tol 0
in x uint8 2,0,3 :
arg axis int 0
out bool 0,3 :
case uint8/2x0x3-axis1
tol 0
in x uint8 2,0,3 :
arg axis int 1
out bool 2,3 : 0 0 0 0 0 0
case uint8/2x0x3-axis2
tol 0
in x uint8 2,0,3 :
arg axis int 2
out bool 2,0 :
case uint8/2x0x3-axis1-keepdims
tol 0
in x uint8 2,0,3 :
arg axis int 1
arg keepdims bool 1
out bool 2,1,3 : 0 0 0 0 0 0
case uint8/2x0x3-all-keepdims
tol 0
in x uint8 2,0,3 :
arg keepdims bool 1
out bool 1,1,1 : 0
case uint8/2x0x3-axes-keepdims
tol 0
in x uint8 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out bool 1,0,1 :
case uint8/scalar-all
tol 0
in x uint8 - : 255
arg axis none
out bool - : 1
case uint64/n0
tol 0
in x uint64 0 :
out bool - : 0
case uint64/n1
tol 0
in x uint64 1 : 18446744073709551615
out bool - : 1
case uint64/n2
tol 0
in x uint64 2 : 18446744073709551615 0
out bool - : 1
case uint64/n9
tol 0
in x uint64 9 : 18446744073709551615 0 90 89 8 61 86 77 95
out bool - : 1
case uint64/special
tol 0
in x uint64 12 : 3 0 18446744073709551615 1 3 0 0 2 18446744073709551615 1 2 3
out bool - : 1
case uint64/3x4-all
tol 0
in x uint64 3,4 : 18446744073709551615 0 53 88 88 62 82 77 20 20 97 78
arg axis none
out bool - : 1
case uint64/3x4-axis0
tol 0
in x uint64 3,4 : 18446744073709551615 0 53 88 88 62 82 77 20 20 97 78
arg axis int 0
out bool 4 : 1 1 1 1
case uint64/3x4-axis1
tol 0
in x uint64 3,4 : 18446744073709551615 0 53 88 88 62 82 77 20 20 97 78
arg axis int 1
out bool 3 : 1 1 1
case uint64/3x4-axis-1
tol 0
in x uint64 3,4 : 18446744073709551615 0 53 88 88 62 82 77 20 20 97 78
arg axis int -1
out bool 3 : 1 1 1
case uint64/3x4-axis-2
tol 0
in x uint64 3,4 : 18446744073709551615 0 53 88 88 62 82 77 20 20 97 78
arg axis int -2
out bool 4 : 1 1 1 1
case uint64/3x4-axes0+1
tol 0
in x uint64 3,4 : 18446744073709551615 0 53 88 88 62 82 77 20 20 97 78
arg axis ints 0,1
out bool - : 1
case uint64/3x4-axes1+0
tol 0
in x uint64 3,4 : 18446744073709551615 0 53 88 88 62 82 77 20 20 97 78
arg axis ints 1,0
out bool - : 1
case uint64/2x3x4-all
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 23 99 38 1 80 96 26 61 7 22 42 70 68 34 40 44 83 29 0 72 78
arg axis none
out bool - : 1
case uint64/2x3x4-axis0
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 23 99 38 1 80 96 26 61 7 22 42 70 68 34 40 44 83 29 0 72 78
arg axis int 0
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case uint64/2x3x4-axis1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 23 99 38 1 80 96 26 61 7 22 42 70 68 34 40 44 83 29 0 72 78
arg axis int 1
out bool 2,4 : 1 1 1 1 1 1 1 1
case uint64/2x3x4-axis2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 23 99 38 1 80 96 26 61 7 22 42 70 68 34 40 44 83 29 0 72 78
arg axis int 2
out bool 2,3 : 1 1 1 1 1 1
case uint64/2x3x4-axes0+2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 23 99 38 1 80 96 26 61 7 22 42 70 68 34 40 44 83 29 0 72 78
arg axis ints 0,2
out bool 3 : 1 1 1
case uint64/2x3x4-axes1+2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 23 99 38 1 80 96 26 61 7 22 42 70 68 34 40 44 83 29 0 72 78
arg axis ints 1,2
out bool 2 : 1 1
case uint64/2x3x4-axes0+1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 23 99 38 1 80 96 26 61 7 22 42 70 68 34 40 44 83 29 0 72 78
arg axis ints 0,1
out bool 4 : 1 1 1 1
case uint64/2x3x4-axes0+1+2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 23 99 38 1 80 96 26 61 7 22 42 70 68 34 40 44 83 29 0 72 78
arg axis ints 0,1,2
out bool - : 1
case uint64/2x3x4-axes
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 23 99 38 1 80 96 26 61 7 22 42 70 68 34 40 44 83 29 0 72 78
arg axis ints -
out bool 2,3,4 : 1 0 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 0 1 1
case uint64/2x3x4-axis1-keepdims
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 23 99 38 1 80 96 26 61 7 22 42 70 68 34 40 44 83 29 0 72 78
arg axis int 1
arg keepdims bool 1
out bool 2,1,4 : 1 1 1 1 1 1 1 1
case uint64/2x3x4-all-keepdims
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 23 99 38 1 80 96 26 61 7 22 42 70 68 34 40 44 83 29 0 72 78
arg keepdims bool 1
out bool 1,1,1 : 1
case uint64/2x3x4-axes-keepdims
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 23 99 38 1 80 96 26 61 7 22 42 70 68 34 40 44 83 29 0 72 78
arg axis ints 0,2
arg keepdims bool 1
out bool 1,3,1 : 1 1 1
case uint64/3x1-all
tol 0
in x uint64 3,1 : 18446744073709551615 0 14
arg axis none
out bool - : 1
case uint64/3x1-axis0
tol 0
in x uint64 3,1 : 18446744073709551615 0 14
arg axis int 0
out bool 1 : 1
case uint64/3x1-axis1
tol 0
in x uint64 3,1 : 18446744073709551615 0 14
arg axis int 1
out bool 3 : 1 0 1
case uint64/2x0x3-all
tol 0
in x uint64 2,0,3 :
arg axis none
out bool - : 0
case uint64/2x0x3-axis0
tol 0
in x uint64 2,0,3 :
arg axis int 0
out bool 0,3 :
case uint64/2x0x3-axis1
tol 0
in x uint64 2,0,3 :
arg axis int 1
out bool 2,3 : 0 0 0 0 0 0
case uint64/2x0x3-axis2
tol 0
in x uint64 2,0,3 :
arg axis int 2
out bool 2,0 :
case uint64/2x0x3-axis1-keepdims
tol 0
in x uint64 2,0,3 :
arg axis int 1
arg keepdims bool 1
out bool 2,1,3 : 0 0 0 0 0 0
case uint64/2x0x3-all-keepdims
tol 0
in x uint64 2,0,3 :
arg keepdims bool 1
out bool 1,1,1 : 0
case uint64/2x0x3-axes-keepdims
tol 0
in x uint64 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out bool 1,0,1 :
case uint64/scalar-all
tol 0
in x uint64 - : 18446744073709551615
arg axis none
out bool - : 1
case float32/n0
tol 0
in x float32 0 :
out bool - : 0
case float32/n1
tol 0
in x float32 1 : 3fe3ce31
out bool - : 1
case float32/n2
tol 0
in x float32 2 : 3fb4eecf be31e215
out bool - : 1
case float32/n9
tol 0
in x float32 9 : 3f98892c 3fdb01ef bfa9b8df bfce441c 3fbec534 3ec370a1 3fe2d718 bf0636ac 3fbf8fa5
out bool - : 1
case float32/special
tol 0
in x float32 14 : 40200000 80000000 00000000 7fc00000 bfc00000 7f800000 40200000 ff800000 00000000 80000000 7fc00000 3a83126f bfc00000 40e00000
out bool - : 1
case float32/zeros
tol 0
in x float32 10 : 40200000 80000000 00000000 bfc00000 40200000 00000000 80000000 3a83126f bfc00000 40e00000
out bool - : 1
case float32/minus-zeros
tol 0
in x float32 2 : 80000000 80000000
out bool - : 0
case float32/zeros-both
tol 0
in x float32 5 : 00000000 80000000 00000000 80000000 80000000
out bool - : 0
case float32/3x4-all
tol 0
in x float32 3,4 : 3fba54d4 bfae6bf3 bfe41bf5 be08105c 3f7cfcdf 3fe46a5c 3fa47c93 3f9d8a3e bf0507b3 bea362d5 bf8a6cc8 3f7c76a9
arg axis none
out bool - : 1
case float32/3x4-axis0
tol 0
in x float32 3,4 : 3fba54d4 bfae6bf3 bfe41bf5 be08105c 3f7cfcdf 3fe46a5c 3fa47c93 3f9d8a3e bf0507b3 bea362d5 bf8a6cc8 3f7c76a9
arg axis int 0
out bool 4 : 1 1 1 1
case float32/3x4-axis1
tol 0
in x float32 3,4 : 3fba54d4 bfae6bf3 bfe41bf5 be08105c 3f7cfcdf 3fe46a5c 3fa47c93 3f9d8a3e bf0507b3 bea362d5 bf8a6cc8 3f7c76a9
arg axis int 1
out bool 3 : 1 1 1
case float32/3x4-axis-1
tol 0
in x float32 3,4 : 3fba54d4 bfae6bf3 bfe41bf5 be08105c 3f7cfcdf 3fe46a5c 3fa47c93 3f9d8a3e bf0507b3 bea362d5 bf8a6cc8 3f7c76a9
arg axis int -1
out bool 3 : 1 1 1
case float32/3x4-axis-2
tol 0
in x float32 3,4 : 3fba54d4 bfae6bf3 bfe41bf5 be08105c 3f7cfcdf 3fe46a5c 3fa47c93 3f9d8a3e bf0507b3 bea362d5 bf8a6cc8 3f7c76a9
arg axis int -2
out bool 4 : 1 1 1 1
case float32/3x4-axes0+1
tol 0
in x float32 3,4 : 3fba54d4 bfae6bf3 bfe41bf5 be08105c 3f7cfcdf 3fe46a5c 3fa47c93 3f9d8a3e bf0507b3 bea362d5 bf8a6cc8 3f7c76a9
arg axis ints 0,1
out bool - : 1
case float32/3x4-axes1+0
tol 0
in x float32 3,4 : 3fba54d4 bfae6bf3 bfe41bf5 be08105c 3f7cfcdf 3fe46a5c 3fa47c93 3f9d8a3e bf0507b3 bea362d5 bf8a6cc8 3f7c76a9
arg axis ints 1,0
out bool - : 1
case float32/2x3x4-all
tol 0
in x float32 2,3,4 : 3eda5ddc 3f708db8 bf94d98c bf2dd757 bff6048f bfbf1806 3e8b63e7 bf8e8cfa bfada00d 3fd309e3 3ff118b0 3fd0cab2 3fe70043 3fabcd13 bfc3a6a4 bf84f3ef bfdece55 bf4aafa6 be12394f bf2b6da9 be329718 bf2e6e7f 3fb1d229 bff05c5e
arg axis none
out bool - : 1
case float32/2x3x4-axis0
tol 0
in x float32 2,3,4 : 3eda5ddc 3f708db8 bf94d98c bf2dd757 bff6048f bfbf1806 3e8b63e7 bf8e8cfa bfada00d 3fd309e3 3ff118b0 3fd0cab2 3fe70043 3fabcd13 bfc3a6a4 bf84f3ef bfdece55 bf4aafa6 be12394f bf2b6da9 be329718 bf2e6e7f 3fb1d229 bff05c5e
arg axis int 0
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case float32/2x3x4-axis1
tol 0
in x float32 2,3,4 : 3eda5ddc 3f708db8 bf94d98c bf2dd757 bff6048f bfbf1806 3e8b63e7 bf8e8cfa bfada00d 3fd309e3 3ff118b0 3fd0cab2 3fe70043 3fabcd13 bfc3a6a4 bf84f3ef bfdece55 bf4aafa6 be12394f bf2b6da9 be329718 bf2e6e7f 3fb1d229 bff05c5e
arg axis int 1
out bool 2,4 : 1 1 1 1 1 1 1 1
case float32/2x3x4-axis2
tol 0
in x float32 2,3,4 : 3eda5ddc 3f708db8 bf94d98c bf2dd757 bff6048f bfbf1806 3e8b63e7 bf8e8cfa bfada00d 3fd309e3 3ff118b0 3fd0cab2 3fe70043 3fabcd13 bfc3a6a4 bf84f3ef bfdece55 bf4aafa6 be12394f bf2b6da9 be329718 bf2e6e7f 3fb1d229 bff05c5e
arg axis int 2
out bool 2,3 : 1 1 1 1 1 1
case float32/2x3x4-axes0+2
tol 0
in x float32 2,3,4 : 3eda5ddc 3f708db8 bf94d98c bf2dd757 bff6048f bfbf1806 3e8b63e7 bf8e8cfa bfada00d 3fd309e3 3ff118b0 3fd0cab2 3fe70043 3fabcd13 bfc3a6a4 bf84f3ef bfdece55 bf4aafa6 be12394f bf2b6da9 be329718 bf2e6e7f 3fb1d229 bff05c5e
arg axis ints 0,2
out bool 3 : 1 1 1
case float32/2x3x4-axes1+2
tol 0
in x float32 2,3,4 : 3eda5ddc 3f708db8 bf94d98c bf2dd757 bff6048f bfbf1806 3e8b63e7 bf8e8cfa bfada00d 3fd309e3 3ff118b0 3fd0cab2 3fe70043 3fabcd13 bfc3a6a4 bf84f3ef bfdece55 bf4aafa6 be12394f bf2b6da9 be329718 bf2e6e7f 3fb1d229 bff05c5e
arg axis ints 1,2
out bool 2 : 1 1
case float32/2x3x4-axes0+1
tol 0
in x float32 2,3,4 : 3eda5ddc 3f708db8 bf94d98c bf2dd757 bff6048f bfbf1806 3e8b63e7 bf8e8cfa bfada00d 3fd309e3 3ff118b0 3fd0cab2 3fe70043 3fabcd13 bfc3a6a4 bf84f3ef bfdece55 bf4aafa6 be12394f bf2b6da9 be329718 bf2e6e7f 3fb1d229 bff05c5e
arg axis ints 0,1
out bool 4 : 1 1 1 1
case float32/2x3x4-axes0+1+2
tol 0
in x float32 2,3,4 : 3eda5ddc 3f708db8 bf94d98c bf2dd757 bff6048f bfbf1806 3e8b63e7 bf8e8cfa bfada00d 3fd309e3 3ff118b0 3fd0cab2 3fe70043 3fabcd13 bfc3a6a4 bf84f3ef bfdece55 bf4aafa6 be12394f bf2b6da9 be329718 bf2e6e7f 3fb1d229 bff05c5e
arg axis ints 0,1,2
out bool - : 1
case float32/2x3x4-axes
tol 0
in x float32 2,3,4 : 3eda5ddc 3f708db8 bf94d98c bf2dd757 bff6048f bfbf1806 3e8b63e7 bf8e8cfa bfada00d 3fd309e3 3ff118b0 3fd0cab2 3fe70043 3fabcd13 bfc3a6a4 bf84f3ef bfdece55 bf4aafa6 be12394f bf2b6da9 be329718 bf2e6e7f 3fb1d229 bff05c5e
arg axis ints -
out bool 2,3,4 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case float32/2x3x4-axis1-keepdims
tol 0
in x float32 2,3,4 : 3eda5ddc 3f708db8 bf94d98c bf2dd757 bff6048f bfbf1806 3e8b63e7 bf8e8cfa bfada00d 3fd309e3 3ff118b0 3fd0cab2 3fe70043 3fabcd13 bfc3a6a4 bf84f3ef bfdece55 bf4aafa6 be12394f bf2b6da9 be329718 bf2e6e7f 3fb1d229 bff05c5e
arg axis int 1
arg keepdims bool 1
out bool 2,1,4 : 1 1 1 1 1 1 1 1
case float32/2x3x4-all-keepdims
tol 0
in x float32 2,3,4 : 3eda5ddc 3f708db8 bf94d98c bf2dd757 bff6048f bfbf1806 3e8b63e7 bf8e8cfa bfada00d 3fd309e3 3ff118b0 3fd0cab2 3fe70043 3fabcd13 bfc3a6a4 bf84f3ef bfdece55 bf4aafa6 be12394f bf2b6da9 be329718 bf2e6e7f 3fb1d229 bff05c5e
arg keepdims bool 1
out bool 1,1,1 : 1
case float32/2x3x4-axes-keepdims
tol 0
in x float32 2,3,4 : 3eda5ddc 3f708db8 bf94d98c bf2dd757 bff6048f bfbf1806 3e8b63e7 bf8e8cfa bfada00d 3fd309e3 3ff118b0 3fd0cab2 3fe70043 3fabcd13 bfc3a6a4 bf84f3ef bfdece55 bf4aafa6 be12394f bf2b6da9 be329718 bf2e6e7f 3fb1d229 bff05c5e
arg axis ints 0,2
arg keepdims bool 1
out bool 1,3,1 : 1 1 1
case float32/3x1-all
tol 0
in x float32 3,1 : 3ff1d449 bf44ce91 bfb5319e
arg axis none
out bool - : 1
case float32/3x1-axis0
tol 0
in x float32 3,1 : 3ff1d449 bf44ce91 bfb5319e
arg axis int 0
out bool 1 : 1
case float32/3x1-axis1
tol 0
in x float32 3,1 : 3ff1d449 bf44ce91 bfb5319e
arg axis int 1
out bool 3 : 1 1 1
case float32/2x0x3-all
tol 0
in x float32 2,0,3 :
arg axis none
out bool - : 0
case float32/2x0x3-axis0
tol 0
in x float32 2,0,3 :
arg axis int 0
out bool 0,3 :
case float32/2x0x3-axis1
tol 0
in x float32 2,0,3 :
arg axis int 1
out bool 2,3 : 0 0 0 0 0 0
case float32/2x0x3-axis2
tol 0
in x float32 2,0,3 :
arg axis int 2
out bool 2,0 :
case float32/2x0x3-axis1-keepdims
tol 0
in x float32 2,0,3 :
arg axis int 1
arg keepdims bool 1
out bool 2,1,3 : 0 0 0 0 0 0
case float32/2x0x3-all-keepdims
tol 0
in x float32 2,0,3 :
arg keepdims bool 1
out bool 1,1,1 : 0
case float32/2x0x3-axes-keepdims
tol 0
in x float32 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out bool 1,0,1 :
case float32/scalar-all
tol 0
in x float32 - : 3fd8232d
arg axis none
out bool - : 1
case float64/n0
tol 0
in x float64 0 :
out bool - : 0
case float64/n1
tol 0
in x float64 1 : 3ffc1f8a50baf04e
out bool - : 1
case float64/n2
tol 0
in x float64 2 : 3ff3c31640ae2902 3fe54780535873c8
out bool - : 1
case float64/n9
tol 0
in x float64 9 : 3fa08eaaf36e2bc0 3ff68eafb09d2c88 bfd5d957eedb3cf8 3fd1808d23421140 3fbe7455db08fe00 3fdd8ab05b39cd18 bffb430e6cff47d0 3ffe48861eaca0ae bfe80faa338720a0
out bool - : 1
case float64/special
tol 0
in x float64 14 : 4004000000000000 8000000000000000 0000000000000000 7ff8000000000000 bff8000000000000 7ff0000000000000 4004000000000000 fff0000000000000 0000000000000000 8000000000000000 7ff8000000000000 3f50624dd2f1a9fc bff8000000000000 401c000000000000
out bool - : 1
case float64/zeros
tol 0
in x float64 10 : 4004000000000000 8000000000000000 0000000000000000 bff8000000000000 4004000000000000 0000000000000000 8000000000000000 3f50624dd2f1a9fc bff8000000000000 401c000000000000
out bool - : 1
case float64/minus-zeros
tol 0
in x float64 2 : 8000000000000000 8000000000000000
out bool - : 0
case float64/zeros-both
tol 0
in x float64 5 : 0000000000000000 8000000000000000 0000000000000000 8000000000000000 8000000000000000
out bool - : 0
case float64/3x4-all
tol 0
in x float64 3,4 : 3ffce224e7a62c8a bffd0fb8e735f708 3fc294d5c1a883b0 3ff2530df68e7eba 3ffd6804fa7d222c bff11c065f9cbf36 3ffa7f6c5a2979b8 bfcc8a62df2b07b0 bfe90892aaad0084 3ffddd3039f559a0 bff59d1fc42ea4ce 3fe52aa44560d364
arg axis none
out bool - : 1
case float64/3x4-axis0
tol 0
in x float64 3,4 : 3ffce224e7a62c8a bffd0fb8e735f708 3fc294d5c1a883b0 3ff2530df68e7eba 3ffd6804fa7d222c bff11c065f9cbf36 3ffa7f6c5a2979b8 bfcc8a62df2b07b0 bfe90892aaad0084 3ffddd3039f559a0 bff59d1fc42ea4ce 3fe52aa44560d364
arg axis int 0
out bool 4 : 1 1 1 1
case float64/3x4-axis1
tol 0
in x float64 3,4 : 3ffce224e7a62c8a bffd0fb8e735f708 3fc294d5c1a883b0 3ff2530df68e7eba 3ffd6804fa7d222c bff11c065f9cbf36 3ffa7f6c5a2979b8 bfcc8a62df2b07b0 bfe90892aaad0084 3ffddd3039f559a0 bff59d1fc42ea4ce 3fe52aa44560d364
arg axis int 1
out bool 3 : 1 1 1
case float64/3x4-axis-1
tol 0
in x float64 3,4 : 3ffce224e7a62c8a bffd0fb8e735f708 3fc294d5c1a883b0 3ff2530df68e7eba 3ffd6804fa7d222c bff11c065f9cbf36 3ffa7f6c5a2979b8 bfcc8a62df2b07b0 bfe90892aaad0084 3ffddd3039f559a0 bff59d1fc42ea4ce 3fe52aa44560d364
arg axis int -1
out bool 3 : 1 1 1
case float64/3x4-axis-2
tol 0
in x float64 3,4 : 3ffce224e7a62c8a bffd0fb8e735f708 3fc294d5c1a883b0 3ff2530df68e7eba 3ffd6804fa7d222c bff11c065f9cbf36 3ffa7f6c5a2979b8 bfcc8a62df2b07b0 bfe90892aaad0084 3ffddd3039f559a0 bff59d1fc42ea4ce 3fe52aa44560d364
arg axis int -2
out bool 4 : 1 1 1 1
case float64/3x4-axes0+1
tol 0
in x float64 3,4 : 3ffce224e7a62c8a bffd0fb8e735f708 3fc294d5c1a883b0 3ff2530df68e7eba 3ffd6804fa7d222c bff11c065f9cbf36 3ffa7f6c5a2979b8 bfcc8a62df2b07b0 bfe90892aaad0084 3ffddd3039f559a0 bff59d1fc42ea4ce 3fe52aa44560d364
arg axis ints 0,1
out bool - : 1
case float64/3x4-axes1+0
tol 0
in x float64 3,4 : 3ffce224e7a62c8a bffd0fb8e735f708 3fc294d5c1a883b0 3ff2530df68e7eba 3ffd6804fa7d222c bff11c065f9cbf36 3ffa7f6c5a2979b8 bfcc8a62df2b07b0 bfe90892aaad0084 3ffddd3039f559a0 bff59d1fc42ea4ce 3fe52aa44560d364
arg axis ints 1,0
out bool - : 1
case float64/2x3x4-all
tol 0
in x float64 2,3,4 : 3fd99fcabea88868 bff8f93b44540256 bfd49541d65d7810 3ff3820fbd0d2a7e 3ff8513cf04917de bfe1c8ef960a0e04 3fec25f632c0af9c bfe28fb7b1267140 3f82a9213f309000 bfe6dc45c6ddc0f0 bfc2240f74a91140 3fcc522e1ec954b0 3fd8e44e50e87888 bff69ea62a49a2ac bff6456b6fa84296 bfeeac15d031a058 bff5a868de74d912 3ff3fdfd523eac7c bfe95bb6357450cc 3ffce4b084ebac18 bfc1c0fa60d04350 3ffb86fd02533580 3fedc2e0431b6a3c bfffe237a828dd74
arg axis none
out bool - : 1
case float64/2x3x4-axis0
tol 0
in x float64 2,3,4 : 3fd99fcabea88868 bff8f93b44540256 bfd49541d65d7810 3ff3820fbd0d2a7e 3ff8513cf04917de bfe1c8ef960a0e04 3fec25f632c0af9c bfe28fb7b1267140 3f82a9213f309000 bfe6dc45c6ddc0f0 bfc2240f74a91140 3fcc522e1ec954b0 3fd8e44e50e87888 bff69ea62a49a2ac bff6456b6fa84296 bfeeac15d031a058 bff5a868de74d912 3ff3fdfd523eac7c bfe95bb6357450cc 3ffce4b084ebac18 bfc1c0fa60d04350 3ffb86fd02533580 3fedc2e0431b6a3c bfffe237a828dd74
arg axis int 0
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case float64/2x3x4-axis1
tol 0
in x float64 2,3,4 : 3fd99fcabea88868 bff8f93b44540256 bfd49541d65d7810 3ff3820fbd0d2a7e 3ff8513cf04917de bfe1c8ef960a0e04 3fec25f632c0af9c bfe28fb7b1267140 3f82a9213f309000 bfe6dc45c6ddc0f0 bfc2240f74a91140 3fcc522e1ec954b0 3fd8e44e50e87888 bff69ea62a49a2ac bff6456b6fa84296 bfeeac15d031a058 bff5a868de74d912 3ff3fdfd523eac7c bfe95bb6357450cc 3ffce4b084ebac18 bfc1c0fa60d04350 3ffb86fd02533580 3fedc2e0431b6a3c bfffe237a828dd74
arg axis int 1
out bool 2,4 : 1 1 1 1 1 1 1 1
case float64/2x3x4-axis2
tol 0
in x float64 2,3,4 : 3fd99fcabea88868 bff8f93b44540256 bfd49541d65d7810 3ff3820fbd0d2a7e 3ff8513cf04917de bfe1c8ef960a0e04 3fec25f632c0af9c bfe28fb7b1267140 3f82a9213f309000 bfe6dc45c6ddc0f0 bfc2240f74a91140 3fcc522e1ec954b0 3fd8e44e50e87888 bff69ea62a49a2ac bff6456b6fa84296 bfeeac15d031a058 bff5a868de74d912 3ff3fdfd523eac7c bfe95bb6357450cc 3ffce4b084ebac18 bfc1c0fa60d04350 3ffb86fd02533580 3fedc2e0431b6a3c bfffe237a828dd74
arg axis int 2
out bool 2,3 : 1 1 1 1 1 1
case float64/2x3x4-axes0+2
tol 0
in x float64 2,3,4 : 3fd99fcabea88868 bff8f93b44540256 bfd49541d65d7810 3ff3820fbd0d2a7e 3ff8513cf04917de bfe1c8ef960a0e04 3fec25f632c0af9c bfe28fb7b1267140 3f82a9213f309000 bfe6dc45c6ddc0f0 bfc2240f74a91140 3fcc522e1ec954b0 3fd8e44e50e87888 bff69ea62a49a2ac bff6456b6fa84296 bfeeac15d031a058 bff5a868de74d912 3ff3fdfd523eac7c bfe95bb6357450cc 3ffce4b084ebac18 bfc1c0fa60d04350 3ffb86fd02533580 3fedc2e0431b6a3c bfffe237a828dd74
arg axis ints 0,2
out bool 3 : 1 1 1
case float64/2x3x4-axes1+2
tol 0
in x float64 2,3,4 : 3fd99fcabea88868 bff8f93b44540256 bfd49541d65d7810 3ff3820fbd0d2a7e 3ff8513cf04917de bfe1c8ef960a0e04 3fec25f632c0af9c bfe28fb7b1267140 3f82a9213f309000 bfe6dc45c6ddc0f0 bfc2240f74a91140 3fcc522e1ec954b0 3fd8e44e50e87888 bff69ea62a49a2ac bff6456b6fa84296 bfeeac15d031a058 bff5a868de74d912 3ff3fdfd523eac7c bfe95bb6357450cc 3ffce4b084ebac18 bfc1c0fa60d04350 3ffb86fd02533580 3fedc2e0431b6a3c bfffe237a828dd74
arg axis ints 1,2
out bool 2 : 1 1
case float64/2x3x4-axes0+1
tol 0
in x float64 2,3,4 : 3fd99fcabea88868 bff8f93b44540256 bfd49541d65d7810 3ff3820fbd0d2a7e 3ff8513cf04917de bfe1c8ef960a0e04 3fec25f632c0af9c bfe28fb7b1267140 3f82a9213f309000 bfe6dc45c6ddc0f0 bfc2240f74a91140 3fcc522e1ec954b0 3fd8e44e50e87888 bff69ea62a49a2ac bff6456b6fa84296 bfeeac15d031a058 bff5a868de74d912 3ff3fdfd523eac7c bfe95bb6357450cc 3ffce4b084ebac18 bfc1c0fa60d04350 3ffb86fd02533580 3fedc2e0431b6a3c bfffe237a828dd74
arg axis ints 0,1
out bool 4 : 1 1 1 1
case float64/2x3x4-axes0+1+2
tol 0
in x float64 2,3,4 : 3fd99fcabea88868 bff8f93b44540256 bfd49541d65d7810 3ff3820fbd0d2a7e 3ff8513cf04917de bfe1c8ef960a0e04 3fec25f632c0af9c bfe28fb7b1267140 3f82a9213f309000 bfe6dc45c6ddc0f0 bfc2240f74a91140 3fcc522e1ec954b0 3fd8e44e50e87888 bff69ea62a49a2ac bff6456b6fa84296 bfeeac15d031a058 bff5a868de74d912 3ff3fdfd523eac7c bfe95bb6357450cc 3ffce4b084ebac18 bfc1c0fa60d04350 3ffb86fd02533580 3fedc2e0431b6a3c bfffe237a828dd74
arg axis ints 0,1,2
out bool - : 1
case float64/2x3x4-axes
tol 0
in x float64 2,3,4 : 3fd99fcabea88868 bff8f93b44540256 bfd49541d65d7810 3ff3820fbd0d2a7e 3ff8513cf04917de bfe1c8ef960a0e04 3fec25f632c0af9c bfe28fb7b1267140 3f82a9213f309000 bfe6dc45c6ddc0f0 bfc2240f74a91140 3fcc522e1ec954b0 3fd8e44e50e87888 bff69ea62a49a2ac bff6456b6fa84296 bfeeac15d031a058 bff5a868de74d912 3ff3fdfd523eac7c bfe95bb6357450cc 3ffce4b084ebac18 bfc1c0fa60d04350 3ffb86fd02533580 3fedc2e0431b6a3c bfffe237a828dd74
arg axis ints -
out bool 2,3,4 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case float64/2x3x4-axis1-keepdims
tol 0
in x float64 2,3,4 : 3fd99fcabea88868 bff8f93b44540256 bfd49541d65d7810 3ff3820fbd0d2a7e 3ff8513cf04917de bfe1c8ef960a0e04 3fec25f632c0af9c bfe28fb7b1267140 3f82a9213f309000 bfe6dc45c6ddc0f0 bfc2240f74a91140 3fcc522e1ec954b0 3fd8e44e50e87888 bff69ea62a49a2ac bff6456b6fa84296 bfeeac15d031a058 bff5a868de74d912 3ff3fdfd523eac7c bfe95bb6357450cc 3ffce4b084ebac18 bfc1c0fa60d04350 3ffb86fd02533580 3fedc2e0431b6a3c bfffe237a828dd74
arg axis int 1
arg keepdims bool 1
out bool 2,1,4 : 1 1 1 1 1 1 1 1
case float64/2x3x4-all-keepdims
tol 0
in x float64 2,3,4 : 3fd99fcabea88868 bff8f93b44540256 bfd49541d65d7810 3ff3820fbd0d2a7e 3ff8513cf04917de bfe1c8ef960a0e04 3fec25f632c0af9c bfe28fb7b1267140 3f82a9213f309000 bfe6dc45c6ddc0f0 bfc2240f74a91140 3fcc522e1ec954b0 3fd8e44e50e87888 bff69ea62a49a2ac bff6456b6fa84296 bfeeac15d031a058 bff5a868de74d912 3ff3fdfd523eac7c bfe95bb6357450cc 3ffce4b084ebac18 bfc1c0fa60d04350 3ffb86fd02533580 3fedc2e0431b6a3c bfffe237a828dd74
arg keepdims bool 1
out bool 1,1,1 : 1
case float64/2x3x4-axes-keepdims
tol 0
in x float64 2,3,4 : 3fd99fcabea88868 bff8f93b44540256 bfd49541d65d7810 3ff3820fbd0d2a7e 3ff8513cf04917de bfe1c8ef960a0e04 3fec25f632c0af9c bfe28fb7b1267140 3f82a9213f309000 bfe6dc45c6ddc0f0 bfc2240f74a91140 3fcc522e1ec954b0 3fd8e44e50e87888 bff69ea62a49a2ac bff6456b6fa84296 bfeeac15d031a058 bff5a868de74d912 3ff3fdfd523eac7c bfe95bb6357450cc 3ffce4b084ebac18 bfc1c0fa60d04350 3ffb86fd02533580 3fedc2e0431b6a3c bfffe237a828dd74
arg axis ints 0,2
arg keepdims bool 1
out bool 1,3,1 : 1 1 1
case float64/3x1-all
tol 0
in x float64 3,1 : 3ffc720f69b96b4e 3ffb68072283688a 3fee34609a77438c
arg axis none
out bool - : 1
case float64/3x1-axis0
tol 0
in x float64 3,1 : 3ffc720f69b96b4e 3ffb68072283688a 3fee34609a77438c
arg axis int 0
out bool 1 : 1
case float64/3x1-axis1
tol 0
in x float64 3,1 : 3ffc720f69b96b4e 3ffb68072283688a 3fee34609a77438c
arg axis int 1
out bool 3 : 1 1 1
case float64/2x0x3-all
tol 0
in x float64 2,0,3 :
arg axis none
out bool - : 0
case float64/2x0x3-axis0
tol 0
in x float64 2,0,3 :
arg axis int 0
out bool 0,3 :
case float64/2x0x3-axis1
tol 0
in x float64 2,0,3 :
arg axis int 1
out bool 2,3 : 0 0 0 0 0 0
case float64/2x0x3-axis2
tol 0
in x float64 2,0,3 :
arg axis int 2
out bool 2,0 :
case float64/2x0x3-axis1-keepdims
tol 0
in x float64 2,0,3 :
arg axis int 1
arg keepdims bool 1
out bool 2,1,3 : 0 0 0 0 0 0
case float64/2x0x3-all-keepdims
tol 0
in x float64 2,0,3 :
arg keepdims bool 1
out bool 1,1,1 : 0
case float64/2x0x3-axes-keepdims
tol 0
in x float64 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out bool 1,0,1 :
case float64/scalar-all
tol 0
in x float64 - : bffd1d7253cb565e
arg axis none
out bool - : 1
case complex128/3x4/axis-all
tol 0
in x complex128 3,4 : 0000000000000000 3ff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 bff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 8000000000000000 bff0000000000000 8000000000000000 8000000000000000 0000000000000000 8000000000000000 bff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000
arg axis none
out bool - : 1
case complex128/3x4/axis-axis0
tol 0
in x complex128 3,4 : 0000000000000000 3ff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 bff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 8000000000000000 bff0000000000000 8000000000000000 8000000000000000 0000000000000000 8000000000000000 bff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000
arg axis int 0
out bool 4 : 1 1 1 1
case complex128/3x4/axis-axis1
tol 0
in x complex128 3,4 : 0000000000000000 3ff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 bff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 8000000000000000 bff0000000000000 8000000000000000 8000000000000000 0000000000000000 8000000000000000 bff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000
arg axis int 1
out bool 3 : 1 1 1
case complex128/3x4/axis-axis-1
tol 0
in x complex128 3,4 : 0000000000000000 3ff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 bff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 8000000000000000 bff0000000000000 8000000000000000 8000000000000000 0000000000000000 8000000000000000 bff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000
arg axis int -1
out bool 3 : 1 1 1
case complex128/3x4/axis-axes0+1
tol 0
in x complex128 3,4 : 0000000000000000 3ff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 bff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 8000000000000000 bff0000000000000 8000000000000000 8000000000000000 0000000000000000 8000000000000000 bff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000
arg axis ints 0,1
out bool - : 1
case complex128/2x3x4/axis-all
tol 0
in x complex128 2,3,4 : 0000000000000000 bff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 8000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 bff0000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 8000000000000000 3ff0000000000000 bff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 8000000000000000 bff0000000000000 0000000000000000 bff0000000000000 8000000000000000 0000000000000000 8000000000000000 0000000000000000 0000000000000000
arg axis none
out bool - : 1
case complex128/2x3x4/axis-axis0
tol 0
in x complex128 2,3,4 : 0000000000000000 bff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 8000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 bff0000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 8000000000000000 3ff0000000000000 bff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 8000000000000000 bff0000000000000 0000000000000000 bff0000000000000 8000000000000000 0000000000000000 8000000000000000 0000000000000000 0000000000000000
arg axis int 0
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case complex128/2x3x4/axis-axis1
tol 0
in x complex128 2,3,4 : 0000000000000000 bff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 8000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 bff0000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 8000000000000000 3ff0000000000000 bff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 8000000000000000 bff0000000000000 0000000000000000 bff0000000000000 8000000000000000 0000000000000000 8000000000000000 0000000000000000 0000000000000000
arg axis int 1
out bool 2,4 : 1 1 1 1 1 1 1 1
case complex128/2x3x4/axis-axis2
tol 0
in x complex128 2,3,4 : 0000000000000000 bff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 8000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 bff0000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 8000000000000000 3ff0000000000000 bff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 8000000000000000 bff0000000000000 0000000000000000 bff0000000000000 8000000000000000 0000000000000000 8000000000000000 0000000000000000 0000000000000000
arg axis int 2
out bool 2,3 : 1 1 1 1 1 1
case complex128/2x3x4/axis-axes0+2
tol 0
in x complex128 2,3,4 : 0000000000000000 bff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 8000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 bff0000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 8000000000000000 3ff0000000000000 bff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 8000000000000000 bff0000000000000 0000000000000000 bff0000000000000 8000000000000000 0000000000000000 8000000000000000 0000000000000000 0000000000000000
arg axis ints 0,2
out bool 3 : 1 1 1
case complex128/2x3x4/axis-axes1+2
tol 0
in x complex128 2,3,4 : 0000000000000000 bff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 8000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 bff0000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 8000000000000000 3ff0000000000000 bff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 8000000000000000 bff0000000000000 0000000000000000 bff0000000000000 8000000000000000 0000000000000000 8000000000000000 0000000000000000 0000000000000000
arg axis ints 1,2
out bool 2 : 1 1
case complex128/2x3x4/axis-axes0+1
tol 0
in x complex128 2,3,4 : 0000000000000000 bff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 8000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 bff0000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 8000000000000000 3ff0000000000000 bff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 8000000000000000 bff0000000000000 0000000000000000 bff0000000000000 8000000000000000 0000000000000000 8000000000000000 0000000000000000 0000000000000000
arg axis ints 0,1
out bool 4 : 1 1 1 1
case complex128/keepdims
tol 0
in x complex128 3,4 : 3fb3aae84b43f1c0 bff5c830b25d7f94 3fd80d2b8ee86280 bfd637264940cf08 3ffceef0539b420e 3ff9eccc3f89cbc8 bff61f93e43a22aa 3fe04542fb5450ac bfd47808553e1008 bff95a05e1e4aa60 bffaf3b468c78000 3fb532b9a4180f40 3ff381b72c21d4fa 3fe0eb510dda57c4 bff01524f969fe5a bff808f204cc5686 3fcf82dc2b577f20 bfc15a36ec08d570 bfd6837a31847d88 3fd38ff2a0e83070 bfd862b353dc2cb0 bff2e631e4a7259c bfefaeb4d3990778 3ff92d34dcc91bba
arg axis int 0
arg keepdims bool 1
out bool 1,4 : 1 1 1 1
case complex64/3x4/axis-all
tol 0
in x complex64 3,4 : 80000000 00000000 bf800000 bf800000 80000000 3f800000 80000000 bf800000 3f800000 00000000 00000000 bf800000 80000000 bf800000 bf800000 3f800000 00000000 80000000 00000000 80000000 00000000 bf800000 00000000 80000000
arg axis none
out bool - : 1
case complex64/3x4/axis-axis0
tol 0
in x complex64 3,4 : 80000000 00000000 bf800000 bf800000 80000000 3f800000 80000000 bf800000 3f800000 00000000 00000000 bf800000 80000000 bf800000 bf800000 3f800000 00000000 80000000 00000000 80000000 00000000 bf800000 00000000 80000000
arg axis int 0
out bool 4 : 1 1 1 1
case complex64/3x4/axis-axis1
tol 0
in x complex64 3,4 : 80000000 00000000 bf800000 bf800000 80000000 3f800000 80000000 bf800000 3f800000 00000000 00000000 bf800000 80000000 bf800000 bf800000 3f800000 00000000 80000000 00000000 80000000 00000000 bf800000 00000000 80000000
arg axis int 1
out bool 3 : 1 1 1
case complex64/3x4/axis-axis-1
tol 0
in x complex64 3,4 : 80000000 00000000 bf800000 bf800000 80000000 3f800000 80000000 bf800000 3f800000 00000000 00000000 bf800000 80000000 bf800000 bf800000 3f800000 00000000 80000000 00000000 80000000 00000000 bf800000 00000000 80000000
arg axis int -1
out bool 3 : 1 1 1
case complex64/3x4/axis-axes0+1
tol 0
in x complex64 3,4 : 80000000 00000000 bf800000 bf800000 80000000 3f800000 80000000 bf800000 3f800000 00000000 00000000 bf800000 80000000 bf800000 bf800000 3f800000 00000000 80000000 00000000 80000000 00000000 bf800000 00000000 80000000
arg axis ints 0,1
out bool - : 1
case complex64/2x3x4/axis-all
tol 0
in x complex64 2,3,4 : 80000000 bf800000 80000000 3f800000 bf800000 80000000 bf800000 3f800000 3f800000 bf800000 00000000 80000000 00000000 80000000 3f800000 bf800000 3f800000 00000000 3f800000 3f800000 80000000 80000000 00000000 80000000 00000000 00000000 80000000 00000000 00000000 80000000 80000000 80000000 80000000 3f800000 bf800000 80000000 00000000 00000000 80000000 80000000 bf800000 bf800000 80000000 80000000 00000000 80000000 bf800000 00000000
arg axis none
out bool - : 1
case complex64/2x3x4/axis-axis0
tol 0
in x complex64 2,3,4 : 80000000 bf800000 80000000 3f800000 bf800000 80000000 bf800000 3f800000 3f800000 bf800000 00000000 80000000 00000000 80000000 3f800000 bf800000 3f800000 00000000 3f800000 3f800000 80000000 80000000 00000000 80000000 00000000 00000000 80000000 00000000 00000000 80000000 80000000 80000000 80000000 3f800000 bf800000 80000000 00000000 00000000 80000000 80000000 bf800000 bf800000 80000000 80000000 00000000 80000000 bf800000 00000000
arg axis int 0
out bool 3,4 : 1 1 1 1 1 1 0 1 1 1 0 1
case complex64/2x3x4/axis-axis1
tol 0
in x complex64 2,3,4 : 80000000 bf800000 80000000 3f800000 bf800000 80000000 bf800000 3f800000 3f800000 bf800000 00000000 80000000 00000000 80000000 3f800000 bf800000 3f800000 00000000 3f800000 3f800000 80000000 80000000 00000000 80000000 00000000 00000000 80000000 00000000 00000000 80000000 80000000 80000000 80000000 3f800000 bf800000 80000000 00000000 00000000 80000000 80000000 bf800000 bf800000 80000000 80000000 00000000 80000000 bf800000 00000000
arg axis int 1
out bool 2,4 : 1 1 1 1 1 1 0 1
case complex64/2x3x4/axis-axis2
tol 0
in x complex64 2,3,4 : 80000000 bf800000 80000000 3f800000 bf800000 80000000 bf800000 3f800000 3f800000 bf800000 00000000 80000000 00000000 80000000 3f800000 bf800000 3f800000 00000000 3f800000 3f800000 80000000 80000000 00000000 80000000 00000000 00000000 80000000 00000000 00000000 80000000 80000000 80000000 80000000 3f800000 bf800000 80000000 00000000 00000000 80000000 80000000 bf800000 bf800000 80000000 80000000 00000000 80000000 bf800000 00000000
arg axis int 2
out bool 2,3 : 1 1 1 0 1 1
case complex64/2x3x4/axis-axes0+2
tol 0
in x complex64 2,3,4 : 80000000 bf800000 80000000 3f800000 bf800000 80000000 bf800000 3f800000 3f800000 bf800000 00000000 80000000 00000000 80000000 3f800000 bf800000 3f800000 00000000 3f800000 3f800000 80000000 80000000 00000000 80000000 00000000 00000000 80000000 00000000 00000000 80000000 80000000 80000000 80000000 3f800000 bf800000 80000000 00000000 00000000 80000000 80000000 bf800000 bf800000 80000000 80000000 00000000 80000000 bf800000 00000000
arg axis ints 0,2
out bool 3 : 1 1 1
case complex64/2x3x4/axis-axes1+2
tol 0
in x complex64 2,3,4 : 80000000 bf800000 80000000 3f800000 bf800000 80000000 bf800000 3f800000 3f800000 bf800000 00000000 80000000 00000000 80000000 3f800000 bf800000 3f800000 00000000 3f800000 3f800000 80000000 80000000 00000000 80000000 00000000 00000000 80000000 00000000 00000000 80000000 80000000 80000000 80000000 3f800000 bf800000 80000000 00000000 00000000 80000000 80000000 bf800000 bf800000 80000000 80000000 00000000 80000000 bf800000 00000000
arg axis ints 1,2
out bool 2 : 1 1
case complex64/2x3x4/axis-axes0+1
tol 0
in x complex64 2,3,4 : 80000000 bf800000 80000000 3f800000 bf800000 80000000 bf800000 3f800000 3f800000 bf800000 00000000 80000000 00000000 80000000 3f800000 bf800000 3f800000 00000000 3f800000 3f800000 80000000 80000000 00000000 80000000 00000000 00000000 80000000 00000000 00000000 80000000 80000000 80000000 80000000 3f800000 bf800000 80000000 00000000 00000000 80000000 80000000 bf800000 bf800000 80000000 80000000 00000000 80000000 bf800000 00000000
arg axis ints 0,1
out bool 4 : 1 1 1 1
case complex64/keepdims
tol 0
in x complex64 3,4 : bfd63bd4 bfc31d70 3f34984f be1617d4 be4efc03 bf53cec7 3dea92c7 bd5efad1 bf939535 3fe74677 bfe9920d 3fbff9b3 3f1b3dad beb63c90 bf6487b3 3f3f380d 3fc6a3a0 3f22fd23 bf400bb6 3f0961d3 3fbd09fa bfbe76a4 3f5c60de 3f865f20
arg axis int 0
arg keepdims bool 1
out bool 1,4 : 1 1 1 1
"""
