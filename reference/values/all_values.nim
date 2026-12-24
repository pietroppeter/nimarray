## NumPy's values for `all`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const allCases* = """
nimarray-reference 1
numpy 2.5.5
function all
case bool/n0
tol 0
in x bool 0 :
out bool - : 1
case bool/n1
tol 0
in x bool 1 : 0
out bool - : 0
case bool/n2
tol 0
in x bool 2 : 1 0
out bool - : 0
case bool/n9
tol 0
in x bool 9 : 0 1 1 1 0 1 0 1 1
out bool - : 0
case bool/special
tol 0
in x bool 6 : 1 0 0 1 1 0
out bool - : 0
case bool/3x4-all
tol 0
in x bool 3,4 : 1 1 0 1 0 1 1 1 0 1 1 1
arg axis none
out bool - : 0
case bool/3x4-axis0
tol 0
in x bool 3,4 : 1 1 0 1 0 1 1 1 0 1 1 1
arg axis int 0
out bool 4 : 0 1 0 1
case bool/3x4-axis1
tol 0
in x bool 3,4 : 1 1 0 1 0 1 1 1 0 1 1 1
arg axis int 1
out bool 3 : 0 0 0
case bool/3x4-axis-1
tol 0
in x bool 3,4 : 1 1 0 1 0 1 1 1 0 1 1 1
arg axis int -1
out bool 3 : 0 0 0
case bool/3x4-axis-2
tol 0
in x bool 3,4 : 1 1 0 1 0 1 1 1 0 1 1 1
arg axis int -2
out bool 4 : 0 1 0 1
case bool/3x4-axes0+1
tol 0
in x bool 3,4 : 1 1 0 1 0 1 1 1 0 1 1 1
arg axis ints 0,1
out bool - : 0
case bool/3x4-axes1+0
tol 0
in x bool 3,4 : 1 1 0 1 0 1 1 1 0 1 1 1
arg axis ints 1,0
out bool - : 0
case bool/2x3x4-all
tol 0
in x bool 2,3,4 : 0 1 0 0 1 0 1 0 0 1 1 1 0 1 0 1 1 0 0 1 0 1 0 0
arg axis none
out bool - : 0
case bool/2x3x4-axis0
tol 0
in x bool 2,3,4 : 0 1 0 0 1 0 1 0 0 1 1 1 0 1 0 1 1 0 0 1 0 1 0 0
arg axis int 0
out bool 3,4 : 0 1 0 0 1 0 0 0 0 1 0 0
case bool/2x3x4-axis1
tol 0
in x bool 2,3,4 : 0 1 0 0 1 0 1 0 0 1 1 1 0 1 0 1 1 0 0 1 0 1 0 0
arg axis int 1
out bool 2,4 : 0 0 0 0 0 0 0 0
case bool/2x3x4-axis2
tol 0
in x bool 2,3,4 : 0 1 0 0 1 0 1 0 0 1 1 1 0 1 0 1 1 0 0 1 0 1 0 0
arg axis int 2
out bool 2,3 : 0 0 0 0 0 0
case bool/2x3x4-axes0+2
tol 0
in x bool 2,3,4 : 0 1 0 0 1 0 1 0 0 1 1 1 0 1 0 1 1 0 0 1 0 1 0 0
arg axis ints 0,2
out bool 3 : 0 0 0
case bool/2x3x4-axes1+2
tol 0
in x bool 2,3,4 : 0 1 0 0 1 0 1 0 0 1 1 1 0 1 0 1 1 0 0 1 0 1 0 0
arg axis ints 1,2
out bool 2 : 0 0
case bool/2x3x4-axes0+1
tol 0
in x bool 2,3,4 : 0 1 0 0 1 0 1 0 0 1 1 1 0 1 0 1 1 0 0 1 0 1 0 0
arg axis ints 0,1
out bool 4 : 0 0 0 0
case bool/2x3x4-axes0+1+2
tol 0
in x bool 2,3,4 : 0 1 0 0 1 0 1 0 0 1 1 1 0 1 0 1 1 0 0 1 0 1 0 0
arg axis ints 0,1,2
out bool - : 0
case bool/2x3x4-axes
tol 0
in x bool 2,3,4 : 0 1 0 0 1 0 1 0 0 1 1 1 0 1 0 1 1 0 0 1 0 1 0 0
arg axis ints -
out bool 2,3,4 : 0 1 0 0 1 0 1 0 0 1 1 1 0 1 0 1 1 0 0 1 0 1 0 0
case bool/2x3x4-axis1-keepdims
tol 0
in x bool 2,3,4 : 0 1 0 0 1 0 1 0 0 1 1 1 0 1 0 1 1 0 0 1 0 1 0 0
arg axis int 1
arg keepdims bool 1
out bool 2,1,4 : 0 0 0 0 0 0 0 0
case bool/2x3x4-all-keepdims
tol 0
in x bool 2,3,4 : 0 1 0 0 1 0 1 0 0 1 1 1 0 1 0 1 1 0 0 1 0 1 0 0
arg keepdims bool 1
out bool 1,1,1 : 0
case bool/2x3x4-axes-keepdims
tol 0
in x bool 2,3,4 : 0 1 0 0 1 0 1 0 0 1 1 1 0 1 0 1 1 0 0 1 0 1 0 0
arg axis ints 0,2
arg keepdims bool 1
out bool 1,3,1 : 0 0 0
case bool/3x1-all
tol 0
in x bool 3,1 : 0 1 0
arg axis none
out bool - : 0
case bool/3x1-axis0
tol 0
in x bool 3,1 : 0 1 0
arg axis int 0
out bool 1 : 0
case bool/3x1-axis1
tol 0
in x bool 3,1 : 0 1 0
arg axis int 1
out bool 3 : 0 1 0
case bool/2x0x3-all
tol 0
in x bool 2,0,3 :
arg axis none
out bool - : 1
case bool/2x0x3-axis0
tol 0
in x bool 2,0,3 :
arg axis int 0
out bool 0,3 :
case bool/2x0x3-axis1
tol 0
in x bool 2,0,3 :
arg axis int 1
out bool 2,3 : 1 1 1 1 1 1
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
out bool 2,1,3 : 1 1 1 1 1 1
case bool/2x0x3-all-keepdims
tol 0
in x bool 2,0,3 :
arg keepdims bool 1
out bool 1,1,1 : 1
case bool/2x0x3-axes-keepdims
tol 0
in x bool 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out bool 1,0,1 :
case bool/scalar-all
tol 0
in x bool - : 1
arg axis none
out bool - : 1
case int8/n0
tol 0
in x int8 0 :
out bool - : 1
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
in x int8 9 : 127 -128 -21 -68 86 -40 -45 99 19
out bool - : 1
case int8/special
tol 0
in x int8 12 : 3 0 127 1 3 -128 0 2 127 1 2 3
out bool - : 0
case int8/3x4-all
tol 0
in x int8 3,4 : 127 -128 -98 -98 -24 87 95 16 31 2 -22 10
arg axis none
out bool - : 1
case int8/3x4-axis0
tol 0
in x int8 3,4 : 127 -128 -98 -98 -24 87 95 16 31 2 -22 10
arg axis int 0
out bool 4 : 1 1 1 1
case int8/3x4-axis1
tol 0
in x int8 3,4 : 127 -128 -98 -98 -24 87 95 16 31 2 -22 10
arg axis int 1
out bool 3 : 1 1 1
case int8/3x4-axis-1
tol 0
in x int8 3,4 : 127 -128 -98 -98 -24 87 95 16 31 2 -22 10
arg axis int -1
out bool 3 : 1 1 1
case int8/3x4-axis-2
tol 0
in x int8 3,4 : 127 -128 -98 -98 -24 87 95 16 31 2 -22 10
arg axis int -2
out bool 4 : 1 1 1 1
case int8/3x4-axes0+1
tol 0
in x int8 3,4 : 127 -128 -98 -98 -24 87 95 16 31 2 -22 10
arg axis ints 0,1
out bool - : 1
case int8/3x4-axes1+0
tol 0
in x int8 3,4 : 127 -128 -98 -98 -24 87 95 16 31 2 -22 10
arg axis ints 1,0
out bool - : 1
case int8/2x3x4-all
tol 0
in x int8 2,3,4 : 127 -128 88 77 88 96 18 -95 -89 8 -55 52 59 -54 42 78 24 -5 18 32 -88 74 -25 27
arg axis none
out bool - : 1
case int8/2x3x4-axis0
tol 0
in x int8 2,3,4 : 127 -128 88 77 88 96 18 -95 -89 8 -55 52 59 -54 42 78 24 -5 18 32 -88 74 -25 27
arg axis int 0
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case int8/2x3x4-axis1
tol 0
in x int8 2,3,4 : 127 -128 88 77 88 96 18 -95 -89 8 -55 52 59 -54 42 78 24 -5 18 32 -88 74 -25 27
arg axis int 1
out bool 2,4 : 1 1 1 1 1 1 1 1
case int8/2x3x4-axis2
tol 0
in x int8 2,3,4 : 127 -128 88 77 88 96 18 -95 -89 8 -55 52 59 -54 42 78 24 -5 18 32 -88 74 -25 27
arg axis int 2
out bool 2,3 : 1 1 1 1 1 1
case int8/2x3x4-axes0+2
tol 0
in x int8 2,3,4 : 127 -128 88 77 88 96 18 -95 -89 8 -55 52 59 -54 42 78 24 -5 18 32 -88 74 -25 27
arg axis ints 0,2
out bool 3 : 1 1 1
case int8/2x3x4-axes1+2
tol 0
in x int8 2,3,4 : 127 -128 88 77 88 96 18 -95 -89 8 -55 52 59 -54 42 78 24 -5 18 32 -88 74 -25 27
arg axis ints 1,2
out bool 2 : 1 1
case int8/2x3x4-axes0+1
tol 0
in x int8 2,3,4 : 127 -128 88 77 88 96 18 -95 -89 8 -55 52 59 -54 42 78 24 -5 18 32 -88 74 -25 27
arg axis ints 0,1
out bool 4 : 1 1 1 1
case int8/2x3x4-axes0+1+2
tol 0
in x int8 2,3,4 : 127 -128 88 77 88 96 18 -95 -89 8 -55 52 59 -54 42 78 24 -5 18 32 -88 74 -25 27
arg axis ints 0,1,2
out bool - : 1
case int8/2x3x4-axes
tol 0
in x int8 2,3,4 : 127 -128 88 77 88 96 18 -95 -89 8 -55 52 59 -54 42 78 24 -5 18 32 -88 74 -25 27
arg axis ints -
out bool 2,3,4 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case int8/2x3x4-axis1-keepdims
tol 0
in x int8 2,3,4 : 127 -128 88 77 88 96 18 -95 -89 8 -55 52 59 -54 42 78 24 -5 18 32 -88 74 -25 27
arg axis int 1
arg keepdims bool 1
out bool 2,1,4 : 1 1 1 1 1 1 1 1
case int8/2x3x4-all-keepdims
tol 0
in x int8 2,3,4 : 127 -128 88 77 88 96 18 -95 -89 8 -55 52 59 -54 42 78 24 -5 18 32 -88 74 -25 27
arg keepdims bool 1
out bool 1,1,1 : 1
case int8/2x3x4-axes-keepdims
tol 0
in x int8 2,3,4 : 127 -128 88 77 88 96 18 -95 -89 8 -55 52 59 -54 42 78 24 -5 18 32 -88 74 -25 27
arg axis ints 0,2
arg keepdims bool 1
out bool 1,3,1 : 1 1 1
case int8/3x1-all
tol 0
in x int8 3,1 : 127 -128 81
arg axis none
out bool - : 1
case int8/3x1-axis0
tol 0
in x int8 3,1 : 127 -128 81
arg axis int 0
out bool 1 : 1
case int8/3x1-axis1
tol 0
in x int8 3,1 : 127 -128 81
arg axis int 1
out bool 3 : 1 1 1
case int8/2x0x3-all
tol 0
in x int8 2,0,3 :
arg axis none
out bool - : 1
case int8/2x0x3-axis0
tol 0
in x int8 2,0,3 :
arg axis int 0
out bool 0,3 :
case int8/2x0x3-axis1
tol 0
in x int8 2,0,3 :
arg axis int 1
out bool 2,3 : 1 1 1 1 1 1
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
out bool 2,1,3 : 1 1 1 1 1 1
case int8/2x0x3-all-keepdims
tol 0
in x int8 2,0,3 :
arg keepdims bool 1
out bool 1,1,1 : 1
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
out bool - : 1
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
in x int64 9 : 9223372036854775807 -9223372036854775808 -38 -54 67 -92 89 66 72
out bool - : 1
case int64/special
tol 0
in x int64 12 : 3 0 9223372036854775807 1 3 -9223372036854775808 0 2 9223372036854775807 1 2 3
out bool - : 0
case int64/3x4-all
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -75 -40 59 -91 42 92 -95 43 55 -78
arg axis none
out bool - : 1
case int64/3x4-axis0
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -75 -40 59 -91 42 92 -95 43 55 -78
arg axis int 0
out bool 4 : 1 1 1 1
case int64/3x4-axis1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -75 -40 59 -91 42 92 -95 43 55 -78
arg axis int 1
out bool 3 : 1 1 1
case int64/3x4-axis-1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -75 -40 59 -91 42 92 -95 43 55 -78
arg axis int -1
out bool 3 : 1 1 1
case int64/3x4-axis-2
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -75 -40 59 -91 42 92 -95 43 55 -78
arg axis int -2
out bool 4 : 1 1 1 1
case int64/3x4-axes0+1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -75 -40 59 -91 42 92 -95 43 55 -78
arg axis ints 0,1
out bool - : 1
case int64/3x4-axes1+0
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -75 -40 59 -91 42 92 -95 43 55 -78
arg axis ints 1,0
out bool - : 1
case int64/2x3x4-all
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 7 -95 -87 -48 -48 90 55 45 99 94 41 10 -45 -8 85 -87 -40 85 91 44 27 -34
arg axis none
out bool - : 1
case int64/2x3x4-axis0
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 7 -95 -87 -48 -48 90 55 45 99 94 41 10 -45 -8 85 -87 -40 85 91 44 27 -34
arg axis int 0
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case int64/2x3x4-axis1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 7 -95 -87 -48 -48 90 55 45 99 94 41 10 -45 -8 85 -87 -40 85 91 44 27 -34
arg axis int 1
out bool 2,4 : 1 1 1 1 1 1 1 1
case int64/2x3x4-axis2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 7 -95 -87 -48 -48 90 55 45 99 94 41 10 -45 -8 85 -87 -40 85 91 44 27 -34
arg axis int 2
out bool 2,3 : 1 1 1 1 1 1
case int64/2x3x4-axes0+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 7 -95 -87 -48 -48 90 55 45 99 94 41 10 -45 -8 85 -87 -40 85 91 44 27 -34
arg axis ints 0,2
out bool 3 : 1 1 1
case int64/2x3x4-axes1+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 7 -95 -87 -48 -48 90 55 45 99 94 41 10 -45 -8 85 -87 -40 85 91 44 27 -34
arg axis ints 1,2
out bool 2 : 1 1
case int64/2x3x4-axes0+1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 7 -95 -87 -48 -48 90 55 45 99 94 41 10 -45 -8 85 -87 -40 85 91 44 27 -34
arg axis ints 0,1
out bool 4 : 1 1 1 1
case int64/2x3x4-axes0+1+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 7 -95 -87 -48 -48 90 55 45 99 94 41 10 -45 -8 85 -87 -40 85 91 44 27 -34
arg axis ints 0,1,2
out bool - : 1
case int64/2x3x4-axes
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 7 -95 -87 -48 -48 90 55 45 99 94 41 10 -45 -8 85 -87 -40 85 91 44 27 -34
arg axis ints -
out bool 2,3,4 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case int64/2x3x4-axis1-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 7 -95 -87 -48 -48 90 55 45 99 94 41 10 -45 -8 85 -87 -40 85 91 44 27 -34
arg axis int 1
arg keepdims bool 1
out bool 2,1,4 : 1 1 1 1 1 1 1 1
case int64/2x3x4-all-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 7 -95 -87 -48 -48 90 55 45 99 94 41 10 -45 -8 85 -87 -40 85 91 44 27 -34
arg keepdims bool 1
out bool 1,1,1 : 1
case int64/2x3x4-axes-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 7 -95 -87 -48 -48 90 55 45 99 94 41 10 -45 -8 85 -87 -40 85 91 44 27 -34
arg axis ints 0,2
arg keepdims bool 1
out bool 1,3,1 : 1 1 1
case int64/3x1-all
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 -85
arg axis none
out bool - : 1
case int64/3x1-axis0
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 -85
arg axis int 0
out bool 1 : 1
case int64/3x1-axis1
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 -85
arg axis int 1
out bool 3 : 1 1 1
case int64/2x0x3-all
tol 0
in x int64 2,0,3 :
arg axis none
out bool - : 1
case int64/2x0x3-axis0
tol 0
in x int64 2,0,3 :
arg axis int 0
out bool 0,3 :
case int64/2x0x3-axis1
tol 0
in x int64 2,0,3 :
arg axis int 1
out bool 2,3 : 1 1 1 1 1 1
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
out bool 2,1,3 : 1 1 1 1 1 1
case int64/2x0x3-all-keepdims
tol 0
in x int64 2,0,3 :
arg keepdims bool 1
out bool 1,1,1 : 1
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
out bool - : 1
case uint8/n1
tol 0
in x uint8 1 : 255
out bool - : 1
case uint8/n2
tol 0
in x uint8 2 : 255 0
out bool - : 0
case uint8/n9
tol 0
in x uint8 9 : 255 0 45 48 93 46 66 39 78
out bool - : 0
case uint8/special
tol 0
in x uint8 12 : 3 0 255 1 3 0 0 2 255 1 2 3
out bool - : 0
case uint8/3x4-all
tol 0
in x uint8 3,4 : 255 0 7 38 56 73 25 90 19 8 87 52
arg axis none
out bool - : 0
case uint8/3x4-axis0
tol 0
in x uint8 3,4 : 255 0 7 38 56 73 25 90 19 8 87 52
arg axis int 0
out bool 4 : 1 0 1 1
case uint8/3x4-axis1
tol 0
in x uint8 3,4 : 255 0 7 38 56 73 25 90 19 8 87 52
arg axis int 1
out bool 3 : 0 1 1
case uint8/3x4-axis-1
tol 0
in x uint8 3,4 : 255 0 7 38 56 73 25 90 19 8 87 52
arg axis int -1
out bool 3 : 0 1 1
case uint8/3x4-axis-2
tol 0
in x uint8 3,4 : 255 0 7 38 56 73 25 90 19 8 87 52
arg axis int -2
out bool 4 : 1 0 1 1
case uint8/3x4-axes0+1
tol 0
in x uint8 3,4 : 255 0 7 38 56 73 25 90 19 8 87 52
arg axis ints 0,1
out bool - : 0
case uint8/3x4-axes1+0
tol 0
in x uint8 3,4 : 255 0 7 38 56 73 25 90 19 8 87 52
arg axis ints 1,0
out bool - : 0
case uint8/2x3x4-all
tol 0
in x uint8 2,3,4 : 255 0 91 19 69 11 8 86 11 76 10 25 46 69 4 4 90 91 36 0 33 59 60 75
arg axis none
out bool - : 0
case uint8/2x3x4-axis0
tol 0
in x uint8 2,3,4 : 255 0 91 19 69 11 8 86 11 76 10 25 46 69 4 4 90 91 36 0 33 59 60 75
arg axis int 0
out bool 3,4 : 1 0 1 1 1 1 1 0 1 1 1 1
case uint8/2x3x4-axis1
tol 0
in x uint8 2,3,4 : 255 0 91 19 69 11 8 86 11 76 10 25 46 69 4 4 90 91 36 0 33 59 60 75
arg axis int 1
out bool 2,4 : 1 0 1 1 1 1 1 0
case uint8/2x3x4-axis2
tol 0
in x uint8 2,3,4 : 255 0 91 19 69 11 8 86 11 76 10 25 46 69 4 4 90 91 36 0 33 59 60 75
arg axis int 2
out bool 2,3 : 0 1 1 1 0 1
case uint8/2x3x4-axes0+2
tol 0
in x uint8 2,3,4 : 255 0 91 19 69 11 8 86 11 76 10 25 46 69 4 4 90 91 36 0 33 59 60 75
arg axis ints 0,2
out bool 3 : 0 0 1
case uint8/2x3x4-axes1+2
tol 0
in x uint8 2,3,4 : 255 0 91 19 69 11 8 86 11 76 10 25 46 69 4 4 90 91 36 0 33 59 60 75
arg axis ints 1,2
out bool 2 : 0 0
case uint8/2x3x4-axes0+1
tol 0
in x uint8 2,3,4 : 255 0 91 19 69 11 8 86 11 76 10 25 46 69 4 4 90 91 36 0 33 59 60 75
arg axis ints 0,1
out bool 4 : 1 0 1 0
case uint8/2x3x4-axes0+1+2
tol 0
in x uint8 2,3,4 : 255 0 91 19 69 11 8 86 11 76 10 25 46 69 4 4 90 91 36 0 33 59 60 75
arg axis ints 0,1,2
out bool - : 0
case uint8/2x3x4-axes
tol 0
in x uint8 2,3,4 : 255 0 91 19 69 11 8 86 11 76 10 25 46 69 4 4 90 91 36 0 33 59 60 75
arg axis ints -
out bool 2,3,4 : 1 0 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 0 1 1 1 1
case uint8/2x3x4-axis1-keepdims
tol 0
in x uint8 2,3,4 : 255 0 91 19 69 11 8 86 11 76 10 25 46 69 4 4 90 91 36 0 33 59 60 75
arg axis int 1
arg keepdims bool 1
out bool 2,1,4 : 1 0 1 1 1 1 1 0
case uint8/2x3x4-all-keepdims
tol 0
in x uint8 2,3,4 : 255 0 91 19 69 11 8 86 11 76 10 25 46 69 4 4 90 91 36 0 33 59 60 75
arg keepdims bool 1
out bool 1,1,1 : 0
case uint8/2x3x4-axes-keepdims
tol 0
in x uint8 2,3,4 : 255 0 91 19 69 11 8 86 11 76 10 25 46 69 4 4 90 91 36 0 33 59 60 75
arg axis ints 0,2
arg keepdims bool 1
out bool 1,3,1 : 0 0 1
case uint8/3x1-all
tol 0
in x uint8 3,1 : 255 0 0
arg axis none
out bool - : 0
case uint8/3x1-axis0
tol 0
in x uint8 3,1 : 255 0 0
arg axis int 0
out bool 1 : 0
case uint8/3x1-axis1
tol 0
in x uint8 3,1 : 255 0 0
arg axis int 1
out bool 3 : 1 0 0
case uint8/2x0x3-all
tol 0
in x uint8 2,0,3 :
arg axis none
out bool - : 1
case uint8/2x0x3-axis0
tol 0
in x uint8 2,0,3 :
arg axis int 0
out bool 0,3 :
case uint8/2x0x3-axis1
tol 0
in x uint8 2,0,3 :
arg axis int 1
out bool 2,3 : 1 1 1 1 1 1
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
out bool 2,1,3 : 1 1 1 1 1 1
case uint8/2x0x3-all-keepdims
tol 0
in x uint8 2,0,3 :
arg keepdims bool 1
out bool 1,1,1 : 1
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
out bool - : 1
case uint64/n1
tol 0
in x uint64 1 : 18446744073709551615
out bool - : 1
case uint64/n2
tol 0
in x uint64 2 : 18446744073709551615 0
out bool - : 0
case uint64/n9
tol 0
in x uint64 9 : 18446744073709551615 0 77 58 29 98 79 11 43
out bool - : 0
case uint64/special
tol 0
in x uint64 12 : 3 0 18446744073709551615 1 3 0 0 2 18446744073709551615 1 2 3
out bool - : 0
case uint64/3x4-all
tol 0
in x uint64 3,4 : 18446744073709551615 0 4 9 3 24 1 87 6 25 100 78
arg axis none
out bool - : 0
case uint64/3x4-axis0
tol 0
in x uint64 3,4 : 18446744073709551615 0 4 9 3 24 1 87 6 25 100 78
arg axis int 0
out bool 4 : 1 0 1 1
case uint64/3x4-axis1
tol 0
in x uint64 3,4 : 18446744073709551615 0 4 9 3 24 1 87 6 25 100 78
arg axis int 1
out bool 3 : 0 1 1
case uint64/3x4-axis-1
tol 0
in x uint64 3,4 : 18446744073709551615 0 4 9 3 24 1 87 6 25 100 78
arg axis int -1
out bool 3 : 0 1 1
case uint64/3x4-axis-2
tol 0
in x uint64 3,4 : 18446744073709551615 0 4 9 3 24 1 87 6 25 100 78
arg axis int -2
out bool 4 : 1 0 1 1
case uint64/3x4-axes0+1
tol 0
in x uint64 3,4 : 18446744073709551615 0 4 9 3 24 1 87 6 25 100 78
arg axis ints 0,1
out bool - : 0
case uint64/3x4-axes1+0
tol 0
in x uint64 3,4 : 18446744073709551615 0 4 9 3 24 1 87 6 25 100 78
arg axis ints 1,0
out bool - : 0
case uint64/2x3x4-all
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 83 2 2 9 50 62 39 77 20 11 41 77 49 35 47 64 9 4 17 28 83 75
arg axis none
out bool - : 0
case uint64/2x3x4-axis0
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 83 2 2 9 50 62 39 77 20 11 41 77 49 35 47 64 9 4 17 28 83 75
arg axis int 0
out bool 3,4 : 1 0 1 1 1 1 1 1 1 1 1 1
case uint64/2x3x4-axis1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 83 2 2 9 50 62 39 77 20 11 41 77 49 35 47 64 9 4 17 28 83 75
arg axis int 1
out bool 2,4 : 1 0 1 1 1 1 1 1
case uint64/2x3x4-axis2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 83 2 2 9 50 62 39 77 20 11 41 77 49 35 47 64 9 4 17 28 83 75
arg axis int 2
out bool 2,3 : 0 1 1 1 1 1
case uint64/2x3x4-axes0+2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 83 2 2 9 50 62 39 77 20 11 41 77 49 35 47 64 9 4 17 28 83 75
arg axis ints 0,2
out bool 3 : 0 1 1
case uint64/2x3x4-axes1+2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 83 2 2 9 50 62 39 77 20 11 41 77 49 35 47 64 9 4 17 28 83 75
arg axis ints 1,2
out bool 2 : 0 1
case uint64/2x3x4-axes0+1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 83 2 2 9 50 62 39 77 20 11 41 77 49 35 47 64 9 4 17 28 83 75
arg axis ints 0,1
out bool 4 : 1 0 1 1
case uint64/2x3x4-axes0+1+2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 83 2 2 9 50 62 39 77 20 11 41 77 49 35 47 64 9 4 17 28 83 75
arg axis ints 0,1,2
out bool - : 0
case uint64/2x3x4-axes
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 83 2 2 9 50 62 39 77 20 11 41 77 49 35 47 64 9 4 17 28 83 75
arg axis ints -
out bool 2,3,4 : 1 0 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case uint64/2x3x4-axis1-keepdims
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 83 2 2 9 50 62 39 77 20 11 41 77 49 35 47 64 9 4 17 28 83 75
arg axis int 1
arg keepdims bool 1
out bool 2,1,4 : 1 0 1 1 1 1 1 1
case uint64/2x3x4-all-keepdims
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 83 2 2 9 50 62 39 77 20 11 41 77 49 35 47 64 9 4 17 28 83 75
arg keepdims bool 1
out bool 1,1,1 : 0
case uint64/2x3x4-axes-keepdims
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 83 2 2 9 50 62 39 77 20 11 41 77 49 35 47 64 9 4 17 28 83 75
arg axis ints 0,2
arg keepdims bool 1
out bool 1,3,1 : 0 1 1
case uint64/3x1-all
tol 0
in x uint64 3,1 : 18446744073709551615 0 62
arg axis none
out bool - : 0
case uint64/3x1-axis0
tol 0
in x uint64 3,1 : 18446744073709551615 0 62
arg axis int 0
out bool 1 : 0
case uint64/3x1-axis1
tol 0
in x uint64 3,1 : 18446744073709551615 0 62
arg axis int 1
out bool 3 : 1 0 1
case uint64/2x0x3-all
tol 0
in x uint64 2,0,3 :
arg axis none
out bool - : 1
case uint64/2x0x3-axis0
tol 0
in x uint64 2,0,3 :
arg axis int 0
out bool 0,3 :
case uint64/2x0x3-axis1
tol 0
in x uint64 2,0,3 :
arg axis int 1
out bool 2,3 : 1 1 1 1 1 1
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
out bool 2,1,3 : 1 1 1 1 1 1
case uint64/2x0x3-all-keepdims
tol 0
in x uint64 2,0,3 :
arg keepdims bool 1
out bool 1,1,1 : 1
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
out bool - : 1
case float32/n1
tol 0
in x float32 1 : bf8518c6
out bool - : 1
case float32/n2
tol 0
in x float32 2 : 3d9a8194 3fec34fd
out bool - : 1
case float32/n9
tol 0
in x float32 9 : bfcc52bf 3f5881b4 bf50c7be 3ff8deb2 bfd8570e bf3e9f1b 3f39c71d 3f854eee 3f955bd4
out bool - : 1
case float32/special
tol 0
in x float32 14 : 40200000 80000000 00000000 7fc00000 bfc00000 7f800000 40200000 ff800000 00000000 80000000 7fc00000 3a83126f bfc00000 40e00000
out bool - : 0
case float32/zeros
tol 0
in x float32 10 : 40200000 80000000 00000000 bfc00000 40200000 00000000 80000000 3a83126f bfc00000 40e00000
out bool - : 0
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
in x float32 3,4 : bf372509 bfeac873 bf57d2ea 3d1f0b17 3e8a03dc bf285f21 bf1e9df3 bf9d0501 3f3d322f bea0c9d5 3fbd3d2a 3e844913
arg axis none
out bool - : 1
case float32/3x4-axis0
tol 0
in x float32 3,4 : bf372509 bfeac873 bf57d2ea 3d1f0b17 3e8a03dc bf285f21 bf1e9df3 bf9d0501 3f3d322f bea0c9d5 3fbd3d2a 3e844913
arg axis int 0
out bool 4 : 1 1 1 1
case float32/3x4-axis1
tol 0
in x float32 3,4 : bf372509 bfeac873 bf57d2ea 3d1f0b17 3e8a03dc bf285f21 bf1e9df3 bf9d0501 3f3d322f bea0c9d5 3fbd3d2a 3e844913
arg axis int 1
out bool 3 : 1 1 1
case float32/3x4-axis-1
tol 0
in x float32 3,4 : bf372509 bfeac873 bf57d2ea 3d1f0b17 3e8a03dc bf285f21 bf1e9df3 bf9d0501 3f3d322f bea0c9d5 3fbd3d2a 3e844913
arg axis int -1
out bool 3 : 1 1 1
case float32/3x4-axis-2
tol 0
in x float32 3,4 : bf372509 bfeac873 bf57d2ea 3d1f0b17 3e8a03dc bf285f21 bf1e9df3 bf9d0501 3f3d322f bea0c9d5 3fbd3d2a 3e844913
arg axis int -2
out bool 4 : 1 1 1 1
case float32/3x4-axes0+1
tol 0
in x float32 3,4 : bf372509 bfeac873 bf57d2ea 3d1f0b17 3e8a03dc bf285f21 bf1e9df3 bf9d0501 3f3d322f bea0c9d5 3fbd3d2a 3e844913
arg axis ints 0,1
out bool - : 1
case float32/3x4-axes1+0
tol 0
in x float32 3,4 : bf372509 bfeac873 bf57d2ea 3d1f0b17 3e8a03dc bf285f21 bf1e9df3 bf9d0501 3f3d322f bea0c9d5 3fbd3d2a 3e844913
arg axis ints 1,0
out bool - : 1
case float32/2x3x4-all
tol 0
in x float32 2,3,4 : 3fbe6934 bf9a51dc 3f88f515 3fff8270 3f8c3b9c 3ff77427 bf547984 3e0ae221 3fbf0e74 bf36f98f 3fe91c31 bfefa183 3f3db533 3f266743 bf84743c beedb04b 3fc3f1b8 3ff0d393 bfa36d1f bf1ea832 bffe2fa8 3f7abbc4 3ef855e0 3fcdd25e
arg axis none
out bool - : 1
case float32/2x3x4-axis0
tol 0
in x float32 2,3,4 : 3fbe6934 bf9a51dc 3f88f515 3fff8270 3f8c3b9c 3ff77427 bf547984 3e0ae221 3fbf0e74 bf36f98f 3fe91c31 bfefa183 3f3db533 3f266743 bf84743c beedb04b 3fc3f1b8 3ff0d393 bfa36d1f bf1ea832 bffe2fa8 3f7abbc4 3ef855e0 3fcdd25e
arg axis int 0
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case float32/2x3x4-axis1
tol 0
in x float32 2,3,4 : 3fbe6934 bf9a51dc 3f88f515 3fff8270 3f8c3b9c 3ff77427 bf547984 3e0ae221 3fbf0e74 bf36f98f 3fe91c31 bfefa183 3f3db533 3f266743 bf84743c beedb04b 3fc3f1b8 3ff0d393 bfa36d1f bf1ea832 bffe2fa8 3f7abbc4 3ef855e0 3fcdd25e
arg axis int 1
out bool 2,4 : 1 1 1 1 1 1 1 1
case float32/2x3x4-axis2
tol 0
in x float32 2,3,4 : 3fbe6934 bf9a51dc 3f88f515 3fff8270 3f8c3b9c 3ff77427 bf547984 3e0ae221 3fbf0e74 bf36f98f 3fe91c31 bfefa183 3f3db533 3f266743 bf84743c beedb04b 3fc3f1b8 3ff0d393 bfa36d1f bf1ea832 bffe2fa8 3f7abbc4 3ef855e0 3fcdd25e
arg axis int 2
out bool 2,3 : 1 1 1 1 1 1
case float32/2x3x4-axes0+2
tol 0
in x float32 2,3,4 : 3fbe6934 bf9a51dc 3f88f515 3fff8270 3f8c3b9c 3ff77427 bf547984 3e0ae221 3fbf0e74 bf36f98f 3fe91c31 bfefa183 3f3db533 3f266743 bf84743c beedb04b 3fc3f1b8 3ff0d393 bfa36d1f bf1ea832 bffe2fa8 3f7abbc4 3ef855e0 3fcdd25e
arg axis ints 0,2
out bool 3 : 1 1 1
case float32/2x3x4-axes1+2
tol 0
in x float32 2,3,4 : 3fbe6934 bf9a51dc 3f88f515 3fff8270 3f8c3b9c 3ff77427 bf547984 3e0ae221 3fbf0e74 bf36f98f 3fe91c31 bfefa183 3f3db533 3f266743 bf84743c beedb04b 3fc3f1b8 3ff0d393 bfa36d1f bf1ea832 bffe2fa8 3f7abbc4 3ef855e0 3fcdd25e
arg axis ints 1,2
out bool 2 : 1 1
case float32/2x3x4-axes0+1
tol 0
in x float32 2,3,4 : 3fbe6934 bf9a51dc 3f88f515 3fff8270 3f8c3b9c 3ff77427 bf547984 3e0ae221 3fbf0e74 bf36f98f 3fe91c31 bfefa183 3f3db533 3f266743 bf84743c beedb04b 3fc3f1b8 3ff0d393 bfa36d1f bf1ea832 bffe2fa8 3f7abbc4 3ef855e0 3fcdd25e
arg axis ints 0,1
out bool 4 : 1 1 1 1
case float32/2x3x4-axes0+1+2
tol 0
in x float32 2,3,4 : 3fbe6934 bf9a51dc 3f88f515 3fff8270 3f8c3b9c 3ff77427 bf547984 3e0ae221 3fbf0e74 bf36f98f 3fe91c31 bfefa183 3f3db533 3f266743 bf84743c beedb04b 3fc3f1b8 3ff0d393 bfa36d1f bf1ea832 bffe2fa8 3f7abbc4 3ef855e0 3fcdd25e
arg axis ints 0,1,2
out bool - : 1
case float32/2x3x4-axes
tol 0
in x float32 2,3,4 : 3fbe6934 bf9a51dc 3f88f515 3fff8270 3f8c3b9c 3ff77427 bf547984 3e0ae221 3fbf0e74 bf36f98f 3fe91c31 bfefa183 3f3db533 3f266743 bf84743c beedb04b 3fc3f1b8 3ff0d393 bfa36d1f bf1ea832 bffe2fa8 3f7abbc4 3ef855e0 3fcdd25e
arg axis ints -
out bool 2,3,4 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case float32/2x3x4-axis1-keepdims
tol 0
in x float32 2,3,4 : 3fbe6934 bf9a51dc 3f88f515 3fff8270 3f8c3b9c 3ff77427 bf547984 3e0ae221 3fbf0e74 bf36f98f 3fe91c31 bfefa183 3f3db533 3f266743 bf84743c beedb04b 3fc3f1b8 3ff0d393 bfa36d1f bf1ea832 bffe2fa8 3f7abbc4 3ef855e0 3fcdd25e
arg axis int 1
arg keepdims bool 1
out bool 2,1,4 : 1 1 1 1 1 1 1 1
case float32/2x3x4-all-keepdims
tol 0
in x float32 2,3,4 : 3fbe6934 bf9a51dc 3f88f515 3fff8270 3f8c3b9c 3ff77427 bf547984 3e0ae221 3fbf0e74 bf36f98f 3fe91c31 bfefa183 3f3db533 3f266743 bf84743c beedb04b 3fc3f1b8 3ff0d393 bfa36d1f bf1ea832 bffe2fa8 3f7abbc4 3ef855e0 3fcdd25e
arg keepdims bool 1
out bool 1,1,1 : 1
case float32/2x3x4-axes-keepdims
tol 0
in x float32 2,3,4 : 3fbe6934 bf9a51dc 3f88f515 3fff8270 3f8c3b9c 3ff77427 bf547984 3e0ae221 3fbf0e74 bf36f98f 3fe91c31 bfefa183 3f3db533 3f266743 bf84743c beedb04b 3fc3f1b8 3ff0d393 bfa36d1f bf1ea832 bffe2fa8 3f7abbc4 3ef855e0 3fcdd25e
arg axis ints 0,2
arg keepdims bool 1
out bool 1,3,1 : 1 1 1
case float32/3x1-all
tol 0
in x float32 3,1 : bf726c50 bfd94abd bff7e573
arg axis none
out bool - : 1
case float32/3x1-axis0
tol 0
in x float32 3,1 : bf726c50 bfd94abd bff7e573
arg axis int 0
out bool 1 : 1
case float32/3x1-axis1
tol 0
in x float32 3,1 : bf726c50 bfd94abd bff7e573
arg axis int 1
out bool 3 : 1 1 1
case float32/2x0x3-all
tol 0
in x float32 2,0,3 :
arg axis none
out bool - : 1
case float32/2x0x3-axis0
tol 0
in x float32 2,0,3 :
arg axis int 0
out bool 0,3 :
case float32/2x0x3-axis1
tol 0
in x float32 2,0,3 :
arg axis int 1
out bool 2,3 : 1 1 1 1 1 1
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
out bool 2,1,3 : 1 1 1 1 1 1
case float32/2x0x3-all-keepdims
tol 0
in x float32 2,0,3 :
arg keepdims bool 1
out bool 1,1,1 : 1
case float32/2x0x3-axes-keepdims
tol 0
in x float32 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out bool 1,0,1 :
case float32/scalar-all
tol 0
in x float32 - : 3fa063d8
arg axis none
out bool - : 1
case float64/n0
tol 0
in x float64 0 :
out bool - : 1
case float64/n1
tol 0
in x float64 1 : 3fff01aa0058b0a0
out bool - : 1
case float64/n2
tol 0
in x float64 2 : bfcf7b2ceee3b2d0 bff571925f2571cc
out bool - : 1
case float64/n9
tol 0
in x float64 9 : 3fe551267ac2e020 3fecaa096a5d79d8 3ff252e899fa11ac bfd9d3a7c98c2c38 bfc02abc0351b9d0 3fd5bc21f9874d58 bffc08b2c9d4da58 bff7ab7fdad7fbd6 3fe0f0d673ad1204
out bool - : 1
case float64/special
tol 0
in x float64 14 : 4004000000000000 8000000000000000 0000000000000000 7ff8000000000000 bff8000000000000 7ff0000000000000 4004000000000000 fff0000000000000 0000000000000000 8000000000000000 7ff8000000000000 3f50624dd2f1a9fc bff8000000000000 401c000000000000
out bool - : 0
case float64/zeros
tol 0
in x float64 10 : 4004000000000000 8000000000000000 0000000000000000 bff8000000000000 4004000000000000 0000000000000000 8000000000000000 3f50624dd2f1a9fc bff8000000000000 401c000000000000
out bool - : 0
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
in x float64 3,4 : 3fe8bf271fd7f94c bff6f1b58c3f9326 bffcf2010d7f4074 3ffcb760e717f89c 3ff6e2bd876e0c70 3fd1ccfd6c0f53f8 3ffc710c0778a402 3fe477bd4995d664 bff572b815decb0c bfe48b4ddd232c9c 3ffef320d02a0aee 3f90d867c5f34e80
arg axis none
out bool - : 1
case float64/3x4-axis0
tol 0
in x float64 3,4 : 3fe8bf271fd7f94c bff6f1b58c3f9326 bffcf2010d7f4074 3ffcb760e717f89c 3ff6e2bd876e0c70 3fd1ccfd6c0f53f8 3ffc710c0778a402 3fe477bd4995d664 bff572b815decb0c bfe48b4ddd232c9c 3ffef320d02a0aee 3f90d867c5f34e80
arg axis int 0
out bool 4 : 1 1 1 1
case float64/3x4-axis1
tol 0
in x float64 3,4 : 3fe8bf271fd7f94c bff6f1b58c3f9326 bffcf2010d7f4074 3ffcb760e717f89c 3ff6e2bd876e0c70 3fd1ccfd6c0f53f8 3ffc710c0778a402 3fe477bd4995d664 bff572b815decb0c bfe48b4ddd232c9c 3ffef320d02a0aee 3f90d867c5f34e80
arg axis int 1
out bool 3 : 1 1 1
case float64/3x4-axis-1
tol 0
in x float64 3,4 : 3fe8bf271fd7f94c bff6f1b58c3f9326 bffcf2010d7f4074 3ffcb760e717f89c 3ff6e2bd876e0c70 3fd1ccfd6c0f53f8 3ffc710c0778a402 3fe477bd4995d664 bff572b815decb0c bfe48b4ddd232c9c 3ffef320d02a0aee 3f90d867c5f34e80
arg axis int -1
out bool 3 : 1 1 1
case float64/3x4-axis-2
tol 0
in x float64 3,4 : 3fe8bf271fd7f94c bff6f1b58c3f9326 bffcf2010d7f4074 3ffcb760e717f89c 3ff6e2bd876e0c70 3fd1ccfd6c0f53f8 3ffc710c0778a402 3fe477bd4995d664 bff572b815decb0c bfe48b4ddd232c9c 3ffef320d02a0aee 3f90d867c5f34e80
arg axis int -2
out bool 4 : 1 1 1 1
case float64/3x4-axes0+1
tol 0
in x float64 3,4 : 3fe8bf271fd7f94c bff6f1b58c3f9326 bffcf2010d7f4074 3ffcb760e717f89c 3ff6e2bd876e0c70 3fd1ccfd6c0f53f8 3ffc710c0778a402 3fe477bd4995d664 bff572b815decb0c bfe48b4ddd232c9c 3ffef320d02a0aee 3f90d867c5f34e80
arg axis ints 0,1
out bool - : 1
case float64/3x4-axes1+0
tol 0
in x float64 3,4 : 3fe8bf271fd7f94c bff6f1b58c3f9326 bffcf2010d7f4074 3ffcb760e717f89c 3ff6e2bd876e0c70 3fd1ccfd6c0f53f8 3ffc710c0778a402 3fe477bd4995d664 bff572b815decb0c bfe48b4ddd232c9c 3ffef320d02a0aee 3f90d867c5f34e80
arg axis ints 1,0
out bool - : 1
case float64/2x3x4-all
tol 0
in x float64 2,3,4 : bffaf69f9a558f02 3fe4165952e1ac7c 3fec73c20d55fd6c 3fda3639b876d9a0 3fb0125f2848fc60 3fe2efce93ea0ca4 3ffa7a9fe7e16c5c 3fd1bb11dd77ff70 bfaed195d9477a40 bfe58b6ff907f848 3ff81c97a22b9612 3fe53b014c323d00 bff8e5bffee3ee52 bff4d28dfd512a76 3fedc8991b0e77f4 3fefd1d003a7e8d8 bffc4697239277f2 3fd4e30b228ac0f0 3ffaa4112f919b92 bfe6202a0bf809d4 3ff6e657d7c106c4 3ff857f293acdfbc 3fe27c85912bdd48 bfff5e0ad76ffc3e
arg axis none
out bool - : 1
case float64/2x3x4-axis0
tol 0
in x float64 2,3,4 : bffaf69f9a558f02 3fe4165952e1ac7c 3fec73c20d55fd6c 3fda3639b876d9a0 3fb0125f2848fc60 3fe2efce93ea0ca4 3ffa7a9fe7e16c5c 3fd1bb11dd77ff70 bfaed195d9477a40 bfe58b6ff907f848 3ff81c97a22b9612 3fe53b014c323d00 bff8e5bffee3ee52 bff4d28dfd512a76 3fedc8991b0e77f4 3fefd1d003a7e8d8 bffc4697239277f2 3fd4e30b228ac0f0 3ffaa4112f919b92 bfe6202a0bf809d4 3ff6e657d7c106c4 3ff857f293acdfbc 3fe27c85912bdd48 bfff5e0ad76ffc3e
arg axis int 0
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case float64/2x3x4-axis1
tol 0
in x float64 2,3,4 : bffaf69f9a558f02 3fe4165952e1ac7c 3fec73c20d55fd6c 3fda3639b876d9a0 3fb0125f2848fc60 3fe2efce93ea0ca4 3ffa7a9fe7e16c5c 3fd1bb11dd77ff70 bfaed195d9477a40 bfe58b6ff907f848 3ff81c97a22b9612 3fe53b014c323d00 bff8e5bffee3ee52 bff4d28dfd512a76 3fedc8991b0e77f4 3fefd1d003a7e8d8 bffc4697239277f2 3fd4e30b228ac0f0 3ffaa4112f919b92 bfe6202a0bf809d4 3ff6e657d7c106c4 3ff857f293acdfbc 3fe27c85912bdd48 bfff5e0ad76ffc3e
arg axis int 1
out bool 2,4 : 1 1 1 1 1 1 1 1
case float64/2x3x4-axis2
tol 0
in x float64 2,3,4 : bffaf69f9a558f02 3fe4165952e1ac7c 3fec73c20d55fd6c 3fda3639b876d9a0 3fb0125f2848fc60 3fe2efce93ea0ca4 3ffa7a9fe7e16c5c 3fd1bb11dd77ff70 bfaed195d9477a40 bfe58b6ff907f848 3ff81c97a22b9612 3fe53b014c323d00 bff8e5bffee3ee52 bff4d28dfd512a76 3fedc8991b0e77f4 3fefd1d003a7e8d8 bffc4697239277f2 3fd4e30b228ac0f0 3ffaa4112f919b92 bfe6202a0bf809d4 3ff6e657d7c106c4 3ff857f293acdfbc 3fe27c85912bdd48 bfff5e0ad76ffc3e
arg axis int 2
out bool 2,3 : 1 1 1 1 1 1
case float64/2x3x4-axes0+2
tol 0
in x float64 2,3,4 : bffaf69f9a558f02 3fe4165952e1ac7c 3fec73c20d55fd6c 3fda3639b876d9a0 3fb0125f2848fc60 3fe2efce93ea0ca4 3ffa7a9fe7e16c5c 3fd1bb11dd77ff70 bfaed195d9477a40 bfe58b6ff907f848 3ff81c97a22b9612 3fe53b014c323d00 bff8e5bffee3ee52 bff4d28dfd512a76 3fedc8991b0e77f4 3fefd1d003a7e8d8 bffc4697239277f2 3fd4e30b228ac0f0 3ffaa4112f919b92 bfe6202a0bf809d4 3ff6e657d7c106c4 3ff857f293acdfbc 3fe27c85912bdd48 bfff5e0ad76ffc3e
arg axis ints 0,2
out bool 3 : 1 1 1
case float64/2x3x4-axes1+2
tol 0
in x float64 2,3,4 : bffaf69f9a558f02 3fe4165952e1ac7c 3fec73c20d55fd6c 3fda3639b876d9a0 3fb0125f2848fc60 3fe2efce93ea0ca4 3ffa7a9fe7e16c5c 3fd1bb11dd77ff70 bfaed195d9477a40 bfe58b6ff907f848 3ff81c97a22b9612 3fe53b014c323d00 bff8e5bffee3ee52 bff4d28dfd512a76 3fedc8991b0e77f4 3fefd1d003a7e8d8 bffc4697239277f2 3fd4e30b228ac0f0 3ffaa4112f919b92 bfe6202a0bf809d4 3ff6e657d7c106c4 3ff857f293acdfbc 3fe27c85912bdd48 bfff5e0ad76ffc3e
arg axis ints 1,2
out bool 2 : 1 1
case float64/2x3x4-axes0+1
tol 0
in x float64 2,3,4 : bffaf69f9a558f02 3fe4165952e1ac7c 3fec73c20d55fd6c 3fda3639b876d9a0 3fb0125f2848fc60 3fe2efce93ea0ca4 3ffa7a9fe7e16c5c 3fd1bb11dd77ff70 bfaed195d9477a40 bfe58b6ff907f848 3ff81c97a22b9612 3fe53b014c323d00 bff8e5bffee3ee52 bff4d28dfd512a76 3fedc8991b0e77f4 3fefd1d003a7e8d8 bffc4697239277f2 3fd4e30b228ac0f0 3ffaa4112f919b92 bfe6202a0bf809d4 3ff6e657d7c106c4 3ff857f293acdfbc 3fe27c85912bdd48 bfff5e0ad76ffc3e
arg axis ints 0,1
out bool 4 : 1 1 1 1
case float64/2x3x4-axes0+1+2
tol 0
in x float64 2,3,4 : bffaf69f9a558f02 3fe4165952e1ac7c 3fec73c20d55fd6c 3fda3639b876d9a0 3fb0125f2848fc60 3fe2efce93ea0ca4 3ffa7a9fe7e16c5c 3fd1bb11dd77ff70 bfaed195d9477a40 bfe58b6ff907f848 3ff81c97a22b9612 3fe53b014c323d00 bff8e5bffee3ee52 bff4d28dfd512a76 3fedc8991b0e77f4 3fefd1d003a7e8d8 bffc4697239277f2 3fd4e30b228ac0f0 3ffaa4112f919b92 bfe6202a0bf809d4 3ff6e657d7c106c4 3ff857f293acdfbc 3fe27c85912bdd48 bfff5e0ad76ffc3e
arg axis ints 0,1,2
out bool - : 1
case float64/2x3x4-axes
tol 0
in x float64 2,3,4 : bffaf69f9a558f02 3fe4165952e1ac7c 3fec73c20d55fd6c 3fda3639b876d9a0 3fb0125f2848fc60 3fe2efce93ea0ca4 3ffa7a9fe7e16c5c 3fd1bb11dd77ff70 bfaed195d9477a40 bfe58b6ff907f848 3ff81c97a22b9612 3fe53b014c323d00 bff8e5bffee3ee52 bff4d28dfd512a76 3fedc8991b0e77f4 3fefd1d003a7e8d8 bffc4697239277f2 3fd4e30b228ac0f0 3ffaa4112f919b92 bfe6202a0bf809d4 3ff6e657d7c106c4 3ff857f293acdfbc 3fe27c85912bdd48 bfff5e0ad76ffc3e
arg axis ints -
out bool 2,3,4 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case float64/2x3x4-axis1-keepdims
tol 0
in x float64 2,3,4 : bffaf69f9a558f02 3fe4165952e1ac7c 3fec73c20d55fd6c 3fda3639b876d9a0 3fb0125f2848fc60 3fe2efce93ea0ca4 3ffa7a9fe7e16c5c 3fd1bb11dd77ff70 bfaed195d9477a40 bfe58b6ff907f848 3ff81c97a22b9612 3fe53b014c323d00 bff8e5bffee3ee52 bff4d28dfd512a76 3fedc8991b0e77f4 3fefd1d003a7e8d8 bffc4697239277f2 3fd4e30b228ac0f0 3ffaa4112f919b92 bfe6202a0bf809d4 3ff6e657d7c106c4 3ff857f293acdfbc 3fe27c85912bdd48 bfff5e0ad76ffc3e
arg axis int 1
arg keepdims bool 1
out bool 2,1,4 : 1 1 1 1 1 1 1 1
case float64/2x3x4-all-keepdims
tol 0
in x float64 2,3,4 : bffaf69f9a558f02 3fe4165952e1ac7c 3fec73c20d55fd6c 3fda3639b876d9a0 3fb0125f2848fc60 3fe2efce93ea0ca4 3ffa7a9fe7e16c5c 3fd1bb11dd77ff70 bfaed195d9477a40 bfe58b6ff907f848 3ff81c97a22b9612 3fe53b014c323d00 bff8e5bffee3ee52 bff4d28dfd512a76 3fedc8991b0e77f4 3fefd1d003a7e8d8 bffc4697239277f2 3fd4e30b228ac0f0 3ffaa4112f919b92 bfe6202a0bf809d4 3ff6e657d7c106c4 3ff857f293acdfbc 3fe27c85912bdd48 bfff5e0ad76ffc3e
arg keepdims bool 1
out bool 1,1,1 : 1
case float64/2x3x4-axes-keepdims
tol 0
in x float64 2,3,4 : bffaf69f9a558f02 3fe4165952e1ac7c 3fec73c20d55fd6c 3fda3639b876d9a0 3fb0125f2848fc60 3fe2efce93ea0ca4 3ffa7a9fe7e16c5c 3fd1bb11dd77ff70 bfaed195d9477a40 bfe58b6ff907f848 3ff81c97a22b9612 3fe53b014c323d00 bff8e5bffee3ee52 bff4d28dfd512a76 3fedc8991b0e77f4 3fefd1d003a7e8d8 bffc4697239277f2 3fd4e30b228ac0f0 3ffaa4112f919b92 bfe6202a0bf809d4 3ff6e657d7c106c4 3ff857f293acdfbc 3fe27c85912bdd48 bfff5e0ad76ffc3e
arg axis ints 0,2
arg keepdims bool 1
out bool 1,3,1 : 1 1 1
case float64/3x1-all
tol 0
in x float64 3,1 : bfdda1a5f0b80008 3ffa444e476241de bffbdc447d569edc
arg axis none
out bool - : 1
case float64/3x1-axis0
tol 0
in x float64 3,1 : bfdda1a5f0b80008 3ffa444e476241de bffbdc447d569edc
arg axis int 0
out bool 1 : 1
case float64/3x1-axis1
tol 0
in x float64 3,1 : bfdda1a5f0b80008 3ffa444e476241de bffbdc447d569edc
arg axis int 1
out bool 3 : 1 1 1
case float64/2x0x3-all
tol 0
in x float64 2,0,3 :
arg axis none
out bool - : 1
case float64/2x0x3-axis0
tol 0
in x float64 2,0,3 :
arg axis int 0
out bool 0,3 :
case float64/2x0x3-axis1
tol 0
in x float64 2,0,3 :
arg axis int 1
out bool 2,3 : 1 1 1 1 1 1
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
out bool 2,1,3 : 1 1 1 1 1 1
case float64/2x0x3-all-keepdims
tol 0
in x float64 2,0,3 :
arg keepdims bool 1
out bool 1,1,1 : 1
case float64/2x0x3-axes-keepdims
tol 0
in x float64 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out bool 1,0,1 :
case float64/scalar-all
tol 0
in x float64 - : bff056342e7c9954
arg axis none
out bool - : 1
case complex128/3x4/axis-all
tol 0
in x complex128 3,4 : 8000000000000000 3ff0000000000000 bff0000000000000 0000000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 8000000000000000 8000000000000000 0000000000000000 0000000000000000 8000000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 bff0000000000000
arg axis none
out bool - : 0
case complex128/3x4/axis-axis0
tol 0
in x complex128 3,4 : 8000000000000000 3ff0000000000000 bff0000000000000 0000000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 8000000000000000 8000000000000000 0000000000000000 0000000000000000 8000000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 bff0000000000000
arg axis int 0
out bool 4 : 0 0 1 0
case complex128/3x4/axis-axis1
tol 0
in x complex128 3,4 : 8000000000000000 3ff0000000000000 bff0000000000000 0000000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 8000000000000000 8000000000000000 0000000000000000 0000000000000000 8000000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 bff0000000000000
arg axis int 1
out bool 3 : 1 0 0
case complex128/3x4/axis-axis-1
tol 0
in x complex128 3,4 : 8000000000000000 3ff0000000000000 bff0000000000000 0000000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 8000000000000000 8000000000000000 0000000000000000 0000000000000000 8000000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 bff0000000000000
arg axis int -1
out bool 3 : 1 0 0
case complex128/3x4/axis-axes0+1
tol 0
in x complex128 3,4 : 8000000000000000 3ff0000000000000 bff0000000000000 0000000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 8000000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 8000000000000000 8000000000000000 0000000000000000 0000000000000000 8000000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 bff0000000000000
arg axis ints 0,1
out bool - : 0
case complex128/2x3x4/axis-all
tol 0
in x complex128 2,3,4 : 0000000000000000 bff0000000000000 0000000000000000 bff0000000000000 8000000000000000 8000000000000000 8000000000000000 0000000000000000 0000000000000000 bff0000000000000 3ff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 0000000000000000 0000000000000000 bff0000000000000 8000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 bff0000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 0000000000000000 bff0000000000000 3ff0000000000000 8000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000
arg axis none
out bool - : 0
case complex128/2x3x4/axis-axis0
tol 0
in x complex128 2,3,4 : 0000000000000000 bff0000000000000 0000000000000000 bff0000000000000 8000000000000000 8000000000000000 8000000000000000 0000000000000000 0000000000000000 bff0000000000000 3ff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 0000000000000000 0000000000000000 bff0000000000000 8000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 bff0000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 0000000000000000 bff0000000000000 3ff0000000000000 8000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000
arg axis int 0
out bool 3,4 : 0 1 0 0 1 1 1 1 0 0 0 1
case complex128/2x3x4/axis-axis1
tol 0
in x complex128 2,3,4 : 0000000000000000 bff0000000000000 0000000000000000 bff0000000000000 8000000000000000 8000000000000000 8000000000000000 0000000000000000 0000000000000000 bff0000000000000 3ff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 0000000000000000 0000000000000000 bff0000000000000 8000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 bff0000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 0000000000000000 bff0000000000000 3ff0000000000000 8000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000
arg axis int 1
out bool 2,4 : 0 0 0 0 0 0 0 0
case complex128/2x3x4/axis-axis2
tol 0
in x complex128 2,3,4 : 0000000000000000 bff0000000000000 0000000000000000 bff0000000000000 8000000000000000 8000000000000000 8000000000000000 0000000000000000 0000000000000000 bff0000000000000 3ff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 0000000000000000 0000000000000000 bff0000000000000 8000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 bff0000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 0000000000000000 bff0000000000000 3ff0000000000000 8000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000
arg axis int 2
out bool 2,3 : 0 1 0 0 1 0
case complex128/2x3x4/axis-axes0+2
tol 0
in x complex128 2,3,4 : 0000000000000000 bff0000000000000 0000000000000000 bff0000000000000 8000000000000000 8000000000000000 8000000000000000 0000000000000000 0000000000000000 bff0000000000000 3ff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 0000000000000000 0000000000000000 bff0000000000000 8000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 bff0000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 0000000000000000 bff0000000000000 3ff0000000000000 8000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000
arg axis ints 0,2
out bool 3 : 0 1 0
case complex128/2x3x4/axis-axes1+2
tol 0
in x complex128 2,3,4 : 0000000000000000 bff0000000000000 0000000000000000 bff0000000000000 8000000000000000 8000000000000000 8000000000000000 0000000000000000 0000000000000000 bff0000000000000 3ff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 0000000000000000 0000000000000000 bff0000000000000 8000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 bff0000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 0000000000000000 bff0000000000000 3ff0000000000000 8000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000
arg axis ints 1,2
out bool 2 : 0 0
case complex128/2x3x4/axis-axes0+1
tol 0
in x complex128 2,3,4 : 0000000000000000 bff0000000000000 0000000000000000 bff0000000000000 8000000000000000 8000000000000000 8000000000000000 0000000000000000 0000000000000000 bff0000000000000 3ff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 0000000000000000 0000000000000000 bff0000000000000 8000000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 bff0000000000000 8000000000000000 bff0000000000000 bff0000000000000 bff0000000000000 0000000000000000 0000000000000000 bff0000000000000 3ff0000000000000 8000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 8000000000000000 bff0000000000000
arg axis ints 0,1
out bool 4 : 0 0 0 0
case complex128/keepdims
tol 0
in x complex128 3,4 : bff7b17025bddcee bffe25d812503624 bffc98fefbda0cc0 3fff6ff8ba27a712 bff7f2f36fc20440 bffae05ea9b78eba bfd0f12aba160f68 bff90aa7ef16ac6a bfaf72a574ea4e40 3ff3d624ba3b84c8 bff0b7dd7af59c5e bfaf1dfd9df38340 3feed1c904e9c8a0 3feec73e97824e88 3ff22ca990758404 bff51ed5bb098570 3fd5fd9cf2943508 3ffcb2fa276e4d66 3fbf8fe5e9deccc0 bffe09db4ca3e4da bff2c54032d2b47e 3ff1aa569fb85cbe 3fe9c6e0da7a5aac 3ff5bb95139cc8e0
arg axis int 0
arg keepdims bool 1
out bool 1,4 : 1 1 1 1
case complex64/3x4/axis-all
tol 0
in x complex64 3,4 : bf800000 bf800000 00000000 3f800000 00000000 00000000 bf800000 00000000 80000000 80000000 00000000 3f800000 bf800000 00000000 3f800000 00000000 3f800000 3f800000 00000000 bf800000 80000000 bf800000 00000000 3f800000
arg axis none
out bool - : 0
case complex64/3x4/axis-axis0
tol 0
in x complex64 3,4 : bf800000 bf800000 00000000 3f800000 00000000 00000000 bf800000 00000000 80000000 80000000 00000000 3f800000 bf800000 00000000 3f800000 00000000 3f800000 3f800000 00000000 bf800000 80000000 bf800000 00000000 3f800000
arg axis int 0
out bool 4 : 0 1 0 1
case complex64/3x4/axis-axis1
tol 0
in x complex64 3,4 : bf800000 bf800000 00000000 3f800000 00000000 00000000 bf800000 00000000 80000000 80000000 00000000 3f800000 bf800000 00000000 3f800000 00000000 3f800000 3f800000 00000000 bf800000 80000000 bf800000 00000000 3f800000
arg axis int 1
out bool 3 : 0 0 1
case complex64/3x4/axis-axis-1
tol 0
in x complex64 3,4 : bf800000 bf800000 00000000 3f800000 00000000 00000000 bf800000 00000000 80000000 80000000 00000000 3f800000 bf800000 00000000 3f800000 00000000 3f800000 3f800000 00000000 bf800000 80000000 bf800000 00000000 3f800000
arg axis int -1
out bool 3 : 0 0 1
case complex64/3x4/axis-axes0+1
tol 0
in x complex64 3,4 : bf800000 bf800000 00000000 3f800000 00000000 00000000 bf800000 00000000 80000000 80000000 00000000 3f800000 bf800000 00000000 3f800000 00000000 3f800000 3f800000 00000000 bf800000 80000000 bf800000 00000000 3f800000
arg axis ints 0,1
out bool - : 0
case complex64/2x3x4/axis-all
tol 0
in x complex64 2,3,4 : 00000000 80000000 00000000 3f800000 3f800000 bf800000 bf800000 80000000 80000000 3f800000 bf800000 80000000 80000000 80000000 bf800000 80000000 bf800000 00000000 00000000 80000000 00000000 80000000 00000000 bf800000 3f800000 00000000 00000000 80000000 00000000 bf800000 80000000 3f800000 bf800000 80000000 00000000 bf800000 3f800000 00000000 00000000 3f800000 80000000 3f800000 00000000 00000000 80000000 00000000 3f800000 80000000
arg axis none
out bool - : 0
case complex64/2x3x4/axis-axis0
tol 0
in x complex64 2,3,4 : 00000000 80000000 00000000 3f800000 3f800000 bf800000 bf800000 80000000 80000000 3f800000 bf800000 80000000 80000000 80000000 bf800000 80000000 bf800000 00000000 00000000 80000000 00000000 80000000 00000000 bf800000 3f800000 00000000 00000000 80000000 00000000 bf800000 80000000 3f800000 bf800000 80000000 00000000 bf800000 3f800000 00000000 00000000 3f800000 80000000 3f800000 00000000 00000000 80000000 00000000 3f800000 80000000
arg axis int 0
out bool 3,4 : 0 0 1 1 1 1 0 1 1 0 0 1
case complex64/2x3x4/axis-axis1
tol 0
in x complex64 2,3,4 : 00000000 80000000 00000000 3f800000 3f800000 bf800000 bf800000 80000000 80000000 3f800000 bf800000 80000000 80000000 80000000 bf800000 80000000 bf800000 00000000 00000000 80000000 00000000 80000000 00000000 bf800000 3f800000 00000000 00000000 80000000 00000000 bf800000 80000000 3f800000 bf800000 80000000 00000000 bf800000 3f800000 00000000 00000000 3f800000 80000000 3f800000 00000000 00000000 80000000 00000000 3f800000 80000000
arg axis int 1
out bool 2,4 : 0 0 0 1 1 0 0 1
case complex64/2x3x4/axis-axis2
tol 0
in x complex64 2,3,4 : 00000000 80000000 00000000 3f800000 3f800000 bf800000 bf800000 80000000 80000000 3f800000 bf800000 80000000 80000000 80000000 bf800000 80000000 bf800000 00000000 00000000 80000000 00000000 80000000 00000000 bf800000 3f800000 00000000 00000000 80000000 00000000 bf800000 80000000 3f800000 bf800000 80000000 00000000 bf800000 3f800000 00000000 00000000 3f800000 80000000 3f800000 00000000 00000000 80000000 00000000 3f800000 80000000
arg axis int 2
out bool 2,3 : 0 0 0 0 1 0
case complex64/2x3x4/axis-axes0+2
tol 0
in x complex64 2,3,4 : 00000000 80000000 00000000 3f800000 3f800000 bf800000 bf800000 80000000 80000000 3f800000 bf800000 80000000 80000000 80000000 bf800000 80000000 bf800000 00000000 00000000 80000000 00000000 80000000 00000000 bf800000 3f800000 00000000 00000000 80000000 00000000 bf800000 80000000 3f800000 bf800000 80000000 00000000 bf800000 3f800000 00000000 00000000 3f800000 80000000 3f800000 00000000 00000000 80000000 00000000 3f800000 80000000
arg axis ints 0,2
out bool 3 : 0 0 0
case complex64/2x3x4/axis-axes1+2
tol 0
in x complex64 2,3,4 : 00000000 80000000 00000000 3f800000 3f800000 bf800000 bf800000 80000000 80000000 3f800000 bf800000 80000000 80000000 80000000 bf800000 80000000 bf800000 00000000 00000000 80000000 00000000 80000000 00000000 bf800000 3f800000 00000000 00000000 80000000 00000000 bf800000 80000000 3f800000 bf800000 80000000 00000000 bf800000 3f800000 00000000 00000000 3f800000 80000000 3f800000 00000000 00000000 80000000 00000000 3f800000 80000000
arg axis ints 1,2
out bool 2 : 0 0
case complex64/2x3x4/axis-axes0+1
tol 0
in x complex64 2,3,4 : 00000000 80000000 00000000 3f800000 3f800000 bf800000 bf800000 80000000 80000000 3f800000 bf800000 80000000 80000000 80000000 bf800000 80000000 bf800000 00000000 00000000 80000000 00000000 80000000 00000000 bf800000 3f800000 00000000 00000000 80000000 00000000 bf800000 80000000 3f800000 bf800000 80000000 00000000 bf800000 3f800000 00000000 00000000 3f800000 80000000 3f800000 00000000 00000000 80000000 00000000 3f800000 80000000
arg axis ints 0,1
out bool 4 : 0 0 0 1
case complex64/keepdims
tol 0
in x complex64 3,4 : 3f8720a8 3f0b6d07 3f3b0a7d 3faade9a 3febabb1 bfdca202 bfb4fb75 3fcbfef2 3fa98139 3f50e9ae be2b6d53 bf9c7fee bf5eab83 bfe77f08 bf9fea47 3e873597 3f207157 bf50530c 3ff19112 bf46f515 3ffb1644 bfaac437 3f505b92 3faffd43
arg axis int 0
arg keepdims bool 1
out bool 1,4 : 1 1 1 1
"""
