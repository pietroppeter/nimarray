## NumPy's values for `max`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const maxCases* = """
nimarray-reference 1
numpy 2.5.5
function max
case bool/n1
tol 0
in x bool 1 : 0
out bool - : 0
case bool/n2
tol 0
in x bool 2 : 0 1
out bool - : 1
case bool/n9
tol 0
in x bool 9 : 1 0 0 1 0 0 0 0 0
out bool - : 1
case bool/special
tol 0
in x bool 6 : 1 0 0 1 1 0
out bool - : 1
case bool/3x4-all
tol 0
in x bool 3,4 : 0 0 0 0 1 0 0 0 1 1 0 0
arg axis none
out bool - : 1
case bool/3x4-axis0
tol 0
in x bool 3,4 : 0 0 0 0 1 0 0 0 1 1 0 0
arg axis int 0
out bool 4 : 1 1 0 0
case bool/3x4-axis1
tol 0
in x bool 3,4 : 0 0 0 0 1 0 0 0 1 1 0 0
arg axis int 1
out bool 3 : 0 1 1
case bool/3x4-axis-1
tol 0
in x bool 3,4 : 0 0 0 0 1 0 0 0 1 1 0 0
arg axis int -1
out bool 3 : 0 1 1
case bool/3x4-axis-2
tol 0
in x bool 3,4 : 0 0 0 0 1 0 0 0 1 1 0 0
arg axis int -2
out bool 4 : 1 1 0 0
case bool/3x4-axes0+1
tol 0
in x bool 3,4 : 0 0 0 0 1 0 0 0 1 1 0 0
arg axis ints 0,1
out bool - : 1
case bool/3x4-axes1+0
tol 0
in x bool 3,4 : 0 0 0 0 1 0 0 0 1 1 0 0
arg axis ints 1,0
out bool - : 1
case bool/2x3x4-all
tol 0
in x bool 2,3,4 : 0 1 1 1 0 1 1 1 1 1 0 0 1 0 1 1 1 1 1 0 0 1 1 0
arg axis none
out bool - : 1
case bool/2x3x4-axis0
tol 0
in x bool 2,3,4 : 0 1 1 1 0 1 1 1 1 1 0 0 1 0 1 1 1 1 1 0 0 1 1 0
arg axis int 0
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 0
case bool/2x3x4-axis1
tol 0
in x bool 2,3,4 : 0 1 1 1 0 1 1 1 1 1 0 0 1 0 1 1 1 1 1 0 0 1 1 0
arg axis int 1
out bool 2,4 : 1 1 1 1 1 1 1 1
case bool/2x3x4-axis2
tol 0
in x bool 2,3,4 : 0 1 1 1 0 1 1 1 1 1 0 0 1 0 1 1 1 1 1 0 0 1 1 0
arg axis int 2
out bool 2,3 : 1 1 1 1 1 1
case bool/2x3x4-axes0+2
tol 0
in x bool 2,3,4 : 0 1 1 1 0 1 1 1 1 1 0 0 1 0 1 1 1 1 1 0 0 1 1 0
arg axis ints 0,2
out bool 3 : 1 1 1
case bool/2x3x4-axes1+2
tol 0
in x bool 2,3,4 : 0 1 1 1 0 1 1 1 1 1 0 0 1 0 1 1 1 1 1 0 0 1 1 0
arg axis ints 1,2
out bool 2 : 1 1
case bool/2x3x4-axes0+1
tol 0
in x bool 2,3,4 : 0 1 1 1 0 1 1 1 1 1 0 0 1 0 1 1 1 1 1 0 0 1 1 0
arg axis ints 0,1
out bool 4 : 1 1 1 1
case bool/2x3x4-axes0+1+2
tol 0
in x bool 2,3,4 : 0 1 1 1 0 1 1 1 1 1 0 0 1 0 1 1 1 1 1 0 0 1 1 0
arg axis ints 0,1,2
out bool - : 1
case bool/2x3x4-axes
tol 0
in x bool 2,3,4 : 0 1 1 1 0 1 1 1 1 1 0 0 1 0 1 1 1 1 1 0 0 1 1 0
arg axis ints -
out bool 2,3,4 : 0 1 1 1 0 1 1 1 1 1 0 0 1 0 1 1 1 1 1 0 0 1 1 0
case bool/2x3x4-axis1-keepdims
tol 0
in x bool 2,3,4 : 0 1 1 1 0 1 1 1 1 1 0 0 1 0 1 1 1 1 1 0 0 1 1 0
arg axis int 1
arg keepdims bool 1
out bool 2,1,4 : 1 1 1 1 1 1 1 1
case bool/2x3x4-all-keepdims
tol 0
in x bool 2,3,4 : 0 1 1 1 0 1 1 1 1 1 0 0 1 0 1 1 1 1 1 0 0 1 1 0
arg keepdims bool 1
out bool 1,1,1 : 1
case bool/2x3x4-axes-keepdims
tol 0
in x bool 2,3,4 : 0 1 1 1 0 1 1 1 1 1 0 0 1 0 1 1 1 1 1 0 0 1 1 0
arg axis ints 0,2
arg keepdims bool 1
out bool 1,3,1 : 1 1 1
case bool/3x1-all
tol 0
in x bool 3,1 : 1 0 0
arg axis none
out bool - : 1
case bool/3x1-axis0
tol 0
in x bool 3,1 : 1 0 0
arg axis int 0
out bool 1 : 1
case bool/3x1-axis1
tol 0
in x bool 3,1 : 1 0 0
arg axis int 1
out bool 3 : 1 0 0
case bool/2x0x3-axis0
tol 0
in x bool 2,0,3 :
arg axis int 0
out bool 0,3 :
case bool/2x0x3-axis2
tol 0
in x bool 2,0,3 :
arg axis int 2
out bool 2,0 :
case bool/scalar-all
tol 0
in x bool - : 1
arg axis none
out bool - : 1
case int8/n1
tol 0
in x int8 1 : 127
out int8 - : 127
case int8/n2
tol 0
in x int8 2 : 127 -128
out int8 - : 127
case int8/n9
tol 0
in x int8 9 : 127 -128 49 49 8 -21 6 -43 -8
out int8 - : 127
case int8/special
tol 0
in x int8 12 : 3 0 127 1 3 -128 0 2 127 1 2 3
out int8 - : 127
case int8/3x4-all
tol 0
in x int8 3,4 : 127 -128 -58 36 -57 -11 22 42 67 -4 -11 -47
arg axis none
out int8 - : 127
case int8/3x4-axis0
tol 0
in x int8 3,4 : 127 -128 -58 36 -57 -11 22 42 67 -4 -11 -47
arg axis int 0
out int8 4 : 127 -4 22 42
case int8/3x4-axis1
tol 0
in x int8 3,4 : 127 -128 -58 36 -57 -11 22 42 67 -4 -11 -47
arg axis int 1
out int8 3 : 127 42 67
case int8/3x4-axis-1
tol 0
in x int8 3,4 : 127 -128 -58 36 -57 -11 22 42 67 -4 -11 -47
arg axis int -1
out int8 3 : 127 42 67
case int8/3x4-axis-2
tol 0
in x int8 3,4 : 127 -128 -58 36 -57 -11 22 42 67 -4 -11 -47
arg axis int -2
out int8 4 : 127 -4 22 42
case int8/3x4-axes0+1
tol 0
in x int8 3,4 : 127 -128 -58 36 -57 -11 22 42 67 -4 -11 -47
arg axis ints 0,1
out int8 - : 127
case int8/3x4-axes1+0
tol 0
in x int8 3,4 : 127 -128 -58 36 -57 -11 22 42 67 -4 -11 -47
arg axis ints 1,0
out int8 - : 127
case int8/2x3x4-all
tol 0
in x int8 2,3,4 : 127 -128 17 37 -19 100 -89 93 54 -14 18 75 -87 55 -24 -6 6 -65 27 84 -35 -86 62 -43
arg axis none
out int8 - : 127
case int8/2x3x4-axis0
tol 0
in x int8 2,3,4 : 127 -128 17 37 -19 100 -89 93 54 -14 18 75 -87 55 -24 -6 6 -65 27 84 -35 -86 62 -43
arg axis int 0
out int8 3,4 : 127 55 17 37 6 100 27 93 54 -14 62 75
case int8/2x3x4-axis1
tol 0
in x int8 2,3,4 : 127 -128 17 37 -19 100 -89 93 54 -14 18 75 -87 55 -24 -6 6 -65 27 84 -35 -86 62 -43
arg axis int 1
out int8 2,4 : 127 100 18 93 6 55 62 84
case int8/2x3x4-axis2
tol 0
in x int8 2,3,4 : 127 -128 17 37 -19 100 -89 93 54 -14 18 75 -87 55 -24 -6 6 -65 27 84 -35 -86 62 -43
arg axis int 2
out int8 2,3 : 127 100 75 55 84 62
case int8/2x3x4-axes0+2
tol 0
in x int8 2,3,4 : 127 -128 17 37 -19 100 -89 93 54 -14 18 75 -87 55 -24 -6 6 -65 27 84 -35 -86 62 -43
arg axis ints 0,2
out int8 3 : 127 100 75
case int8/2x3x4-axes1+2
tol 0
in x int8 2,3,4 : 127 -128 17 37 -19 100 -89 93 54 -14 18 75 -87 55 -24 -6 6 -65 27 84 -35 -86 62 -43
arg axis ints 1,2
out int8 2 : 127 84
case int8/2x3x4-axes0+1
tol 0
in x int8 2,3,4 : 127 -128 17 37 -19 100 -89 93 54 -14 18 75 -87 55 -24 -6 6 -65 27 84 -35 -86 62 -43
arg axis ints 0,1
out int8 4 : 127 100 62 93
case int8/2x3x4-axes0+1+2
tol 0
in x int8 2,3,4 : 127 -128 17 37 -19 100 -89 93 54 -14 18 75 -87 55 -24 -6 6 -65 27 84 -35 -86 62 -43
arg axis ints 0,1,2
out int8 - : 127
case int8/2x3x4-axes
tol 0
in x int8 2,3,4 : 127 -128 17 37 -19 100 -89 93 54 -14 18 75 -87 55 -24 -6 6 -65 27 84 -35 -86 62 -43
arg axis ints -
out int8 2,3,4 : 127 -128 17 37 -19 100 -89 93 54 -14 18 75 -87 55 -24 -6 6 -65 27 84 -35 -86 62 -43
case int8/2x3x4-axis1-keepdims
tol 0
in x int8 2,3,4 : 127 -128 17 37 -19 100 -89 93 54 -14 18 75 -87 55 -24 -6 6 -65 27 84 -35 -86 62 -43
arg axis int 1
arg keepdims bool 1
out int8 2,1,4 : 127 100 18 93 6 55 62 84
case int8/2x3x4-all-keepdims
tol 0
in x int8 2,3,4 : 127 -128 17 37 -19 100 -89 93 54 -14 18 75 -87 55 -24 -6 6 -65 27 84 -35 -86 62 -43
arg keepdims bool 1
out int8 1,1,1 : 127
case int8/2x3x4-axes-keepdims
tol 0
in x int8 2,3,4 : 127 -128 17 37 -19 100 -89 93 54 -14 18 75 -87 55 -24 -6 6 -65 27 84 -35 -86 62 -43
arg axis ints 0,2
arg keepdims bool 1
out int8 1,3,1 : 127 100 75
case int8/3x1-all
tol 0
in x int8 3,1 : 127 -128 -3
arg axis none
out int8 - : 127
case int8/3x1-axis0
tol 0
in x int8 3,1 : 127 -128 -3
arg axis int 0
out int8 1 : 127
case int8/3x1-axis1
tol 0
in x int8 3,1 : 127 -128 -3
arg axis int 1
out int8 3 : 127 -128 -3
case int8/2x0x3-axis0
tol 0
in x int8 2,0,3 :
arg axis int 0
out int8 0,3 :
case int8/2x0x3-axis2
tol 0
in x int8 2,0,3 :
arg axis int 2
out int8 2,0 :
case int8/scalar-all
tol 0
in x int8 - : 127
arg axis none
out int8 - : 127
case int16/n1
tol 0
in x int16 1 : 32767
out int16 - : 32767
case int16/n2
tol 0
in x int16 2 : 32767 -32768
out int16 - : 32767
case int16/n9
tol 0
in x int16 9 : 32767 -32768 73 -73 -70 17 -38 18 61
out int16 - : 32767
case int16/special
tol 0
in x int16 12 : 3 0 32767 1 3 -32768 0 2 32767 1 2 3
out int16 - : 32767
case int16/3x4-all
tol 0
in x int16 3,4 : 32767 -32768 -17 -55 9 -64 -30 -41 -5 19 27 -13
arg axis none
out int16 - : 32767
case int16/3x4-axis0
tol 0
in x int16 3,4 : 32767 -32768 -17 -55 9 -64 -30 -41 -5 19 27 -13
arg axis int 0
out int16 4 : 32767 19 27 -13
case int16/3x4-axis1
tol 0
in x int16 3,4 : 32767 -32768 -17 -55 9 -64 -30 -41 -5 19 27 -13
arg axis int 1
out int16 3 : 32767 9 27
case int16/3x4-axis-1
tol 0
in x int16 3,4 : 32767 -32768 -17 -55 9 -64 -30 -41 -5 19 27 -13
arg axis int -1
out int16 3 : 32767 9 27
case int16/3x4-axis-2
tol 0
in x int16 3,4 : 32767 -32768 -17 -55 9 -64 -30 -41 -5 19 27 -13
arg axis int -2
out int16 4 : 32767 19 27 -13
case int16/3x4-axes0+1
tol 0
in x int16 3,4 : 32767 -32768 -17 -55 9 -64 -30 -41 -5 19 27 -13
arg axis ints 0,1
out int16 - : 32767
case int16/3x4-axes1+0
tol 0
in x int16 3,4 : 32767 -32768 -17 -55 9 -64 -30 -41 -5 19 27 -13
arg axis ints 1,0
out int16 - : 32767
case int16/2x3x4-all
tol 0
in x int16 2,3,4 : 32767 -32768 -65 77 2 -97 94 -10 82 -22 83 25 27 82 -25 -6 -97 17 54 -89 -89 31 -8 -72
arg axis none
out int16 - : 32767
case int16/2x3x4-axis0
tol 0
in x int16 2,3,4 : 32767 -32768 -65 77 2 -97 94 -10 82 -22 83 25 27 82 -25 -6 -97 17 54 -89 -89 31 -8 -72
arg axis int 0
out int16 3,4 : 32767 82 -25 77 2 17 94 -10 82 31 83 25
case int16/2x3x4-axis1
tol 0
in x int16 2,3,4 : 32767 -32768 -65 77 2 -97 94 -10 82 -22 83 25 27 82 -25 -6 -97 17 54 -89 -89 31 -8 -72
arg axis int 1
out int16 2,4 : 32767 -22 94 77 27 82 54 -6
case int16/2x3x4-axis2
tol 0
in x int16 2,3,4 : 32767 -32768 -65 77 2 -97 94 -10 82 -22 83 25 27 82 -25 -6 -97 17 54 -89 -89 31 -8 -72
arg axis int 2
out int16 2,3 : 32767 94 83 82 54 31
case int16/2x3x4-axes0+2
tol 0
in x int16 2,3,4 : 32767 -32768 -65 77 2 -97 94 -10 82 -22 83 25 27 82 -25 -6 -97 17 54 -89 -89 31 -8 -72
arg axis ints 0,2
out int16 3 : 32767 94 83
case int16/2x3x4-axes1+2
tol 0
in x int16 2,3,4 : 32767 -32768 -65 77 2 -97 94 -10 82 -22 83 25 27 82 -25 -6 -97 17 54 -89 -89 31 -8 -72
arg axis ints 1,2
out int16 2 : 32767 82
case int16/2x3x4-axes0+1
tol 0
in x int16 2,3,4 : 32767 -32768 -65 77 2 -97 94 -10 82 -22 83 25 27 82 -25 -6 -97 17 54 -89 -89 31 -8 -72
arg axis ints 0,1
out int16 4 : 32767 82 94 77
case int16/2x3x4-axes0+1+2
tol 0
in x int16 2,3,4 : 32767 -32768 -65 77 2 -97 94 -10 82 -22 83 25 27 82 -25 -6 -97 17 54 -89 -89 31 -8 -72
arg axis ints 0,1,2
out int16 - : 32767
case int16/2x3x4-axes
tol 0
in x int16 2,3,4 : 32767 -32768 -65 77 2 -97 94 -10 82 -22 83 25 27 82 -25 -6 -97 17 54 -89 -89 31 -8 -72
arg axis ints -
out int16 2,3,4 : 32767 -32768 -65 77 2 -97 94 -10 82 -22 83 25 27 82 -25 -6 -97 17 54 -89 -89 31 -8 -72
case int16/2x3x4-axis1-keepdims
tol 0
in x int16 2,3,4 : 32767 -32768 -65 77 2 -97 94 -10 82 -22 83 25 27 82 -25 -6 -97 17 54 -89 -89 31 -8 -72
arg axis int 1
arg keepdims bool 1
out int16 2,1,4 : 32767 -22 94 77 27 82 54 -6
case int16/2x3x4-all-keepdims
tol 0
in x int16 2,3,4 : 32767 -32768 -65 77 2 -97 94 -10 82 -22 83 25 27 82 -25 -6 -97 17 54 -89 -89 31 -8 -72
arg keepdims bool 1
out int16 1,1,1 : 32767
case int16/2x3x4-axes-keepdims
tol 0
in x int16 2,3,4 : 32767 -32768 -65 77 2 -97 94 -10 82 -22 83 25 27 82 -25 -6 -97 17 54 -89 -89 31 -8 -72
arg axis ints 0,2
arg keepdims bool 1
out int16 1,3,1 : 32767 94 83
case int16/3x1-all
tol 0
in x int16 3,1 : 32767 -32768 -74
arg axis none
out int16 - : 32767
case int16/3x1-axis0
tol 0
in x int16 3,1 : 32767 -32768 -74
arg axis int 0
out int16 1 : 32767
case int16/3x1-axis1
tol 0
in x int16 3,1 : 32767 -32768 -74
arg axis int 1
out int16 3 : 32767 -32768 -74
case int16/2x0x3-axis0
tol 0
in x int16 2,0,3 :
arg axis int 0
out int16 0,3 :
case int16/2x0x3-axis2
tol 0
in x int16 2,0,3 :
arg axis int 2
out int16 2,0 :
case int16/scalar-all
tol 0
in x int16 - : 32767
arg axis none
out int16 - : 32767
case int32/n1
tol 0
in x int32 1 : 2147483647
out int32 - : 2147483647
case int32/n2
tol 0
in x int32 2 : 2147483647 -2147483648
out int32 - : 2147483647
case int32/n9
tol 0
in x int32 9 : 2147483647 -2147483648 -11 -78 -13 -88 5 -6 -85
out int32 - : 2147483647
case int32/special
tol 0
in x int32 12 : 3 0 2147483647 1 3 -2147483648 0 2 2147483647 1 2 3
out int32 - : 2147483647
case int32/3x4-all
tol 0
in x int32 3,4 : 2147483647 -2147483648 67 61 -75 88 35 30 97 -86 -54 -63
arg axis none
out int32 - : 2147483647
case int32/3x4-axis0
tol 0
in x int32 3,4 : 2147483647 -2147483648 67 61 -75 88 35 30 97 -86 -54 -63
arg axis int 0
out int32 4 : 2147483647 88 67 61
case int32/3x4-axis1
tol 0
in x int32 3,4 : 2147483647 -2147483648 67 61 -75 88 35 30 97 -86 -54 -63
arg axis int 1
out int32 3 : 2147483647 88 97
case int32/3x4-axis-1
tol 0
in x int32 3,4 : 2147483647 -2147483648 67 61 -75 88 35 30 97 -86 -54 -63
arg axis int -1
out int32 3 : 2147483647 88 97
case int32/3x4-axis-2
tol 0
in x int32 3,4 : 2147483647 -2147483648 67 61 -75 88 35 30 97 -86 -54 -63
arg axis int -2
out int32 4 : 2147483647 88 67 61
case int32/3x4-axes0+1
tol 0
in x int32 3,4 : 2147483647 -2147483648 67 61 -75 88 35 30 97 -86 -54 -63
arg axis ints 0,1
out int32 - : 2147483647
case int32/3x4-axes1+0
tol 0
in x int32 3,4 : 2147483647 -2147483648 67 61 -75 88 35 30 97 -86 -54 -63
arg axis ints 1,0
out int32 - : 2147483647
case int32/2x3x4-all
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 11 24 -74 43 6 -68 -70 39 -61 71 -66 49 -73 99 92 87 -67 -65 68 -41 -43 69
arg axis none
out int32 - : 2147483647
case int32/2x3x4-axis0
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 11 24 -74 43 6 -68 -70 39 -61 71 -66 49 -73 99 92 87 -67 -65 68 -41 -43 69
arg axis int 0
out int32 3,4 : 2147483647 49 11 99 92 87 6 -65 68 39 -43 71
case int32/2x3x4-axis1
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 11 24 -74 43 6 -68 -70 39 -61 71 -66 49 -73 99 92 87 -67 -65 68 -41 -43 69
arg axis int 1
out int32 2,4 : 2147483647 43 11 71 92 87 -43 99
case int32/2x3x4-axis2
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 11 24 -74 43 6 -68 -70 39 -61 71 -66 49 -73 99 92 87 -67 -65 68 -41 -43 69
arg axis int 2
out int32 2,3 : 2147483647 43 71 99 92 69
case int32/2x3x4-axes0+2
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 11 24 -74 43 6 -68 -70 39 -61 71 -66 49 -73 99 92 87 -67 -65 68 -41 -43 69
arg axis ints 0,2
out int32 3 : 2147483647 92 71
case int32/2x3x4-axes1+2
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 11 24 -74 43 6 -68 -70 39 -61 71 -66 49 -73 99 92 87 -67 -65 68 -41 -43 69
arg axis ints 1,2
out int32 2 : 2147483647 99
case int32/2x3x4-axes0+1
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 11 24 -74 43 6 -68 -70 39 -61 71 -66 49 -73 99 92 87 -67 -65 68 -41 -43 69
arg axis ints 0,1
out int32 4 : 2147483647 87 11 99
case int32/2x3x4-axes0+1+2
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 11 24 -74 43 6 -68 -70 39 -61 71 -66 49 -73 99 92 87 -67 -65 68 -41 -43 69
arg axis ints 0,1,2
out int32 - : 2147483647
case int32/2x3x4-axes
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 11 24 -74 43 6 -68 -70 39 -61 71 -66 49 -73 99 92 87 -67 -65 68 -41 -43 69
arg axis ints -
out int32 2,3,4 : 2147483647 -2147483648 11 24 -74 43 6 -68 -70 39 -61 71 -66 49 -73 99 92 87 -67 -65 68 -41 -43 69
case int32/2x3x4-axis1-keepdims
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 11 24 -74 43 6 -68 -70 39 -61 71 -66 49 -73 99 92 87 -67 -65 68 -41 -43 69
arg axis int 1
arg keepdims bool 1
out int32 2,1,4 : 2147483647 43 11 71 92 87 -43 99
case int32/2x3x4-all-keepdims
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 11 24 -74 43 6 -68 -70 39 -61 71 -66 49 -73 99 92 87 -67 -65 68 -41 -43 69
arg keepdims bool 1
out int32 1,1,1 : 2147483647
case int32/2x3x4-axes-keepdims
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 11 24 -74 43 6 -68 -70 39 -61 71 -66 49 -73 99 92 87 -67 -65 68 -41 -43 69
arg axis ints 0,2
arg keepdims bool 1
out int32 1,3,1 : 2147483647 92 71
case int32/3x1-all
tol 0
in x int32 3,1 : 2147483647 -2147483648 -86
arg axis none
out int32 - : 2147483647
case int32/3x1-axis0
tol 0
in x int32 3,1 : 2147483647 -2147483648 -86
arg axis int 0
out int32 1 : 2147483647
case int32/3x1-axis1
tol 0
in x int32 3,1 : 2147483647 -2147483648 -86
arg axis int 1
out int32 3 : 2147483647 -2147483648 -86
case int32/2x0x3-axis0
tol 0
in x int32 2,0,3 :
arg axis int 0
out int32 0,3 :
case int32/2x0x3-axis2
tol 0
in x int32 2,0,3 :
arg axis int 2
out int32 2,0 :
case int32/scalar-all
tol 0
in x int32 - : 2147483647
arg axis none
out int32 - : 2147483647
case int64/n1
tol 0
in x int64 1 : 9223372036854775807
out int64 - : 9223372036854775807
case int64/n2
tol 0
in x int64 2 : 9223372036854775807 -9223372036854775808
out int64 - : 9223372036854775807
case int64/n9
tol 0
in x int64 9 : 9223372036854775807 -9223372036854775808 84 -87 28 96 -29 75 -7
out int64 - : 9223372036854775807
case int64/special
tol 0
in x int64 12 : 3 0 9223372036854775807 1 3 -9223372036854775808 0 2 9223372036854775807 1 2 3
out int64 - : 9223372036854775807
case int64/3x4-all
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 53 78 86 -76 62 25 -39 30 -57 -40
arg axis none
out int64 - : 9223372036854775807
case int64/3x4-axis0
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 53 78 86 -76 62 25 -39 30 -57 -40
arg axis int 0
out int64 4 : 9223372036854775807 30 62 78
case int64/3x4-axis1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 53 78 86 -76 62 25 -39 30 -57 -40
arg axis int 1
out int64 3 : 9223372036854775807 86 30
case int64/3x4-axis-1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 53 78 86 -76 62 25 -39 30 -57 -40
arg axis int -1
out int64 3 : 9223372036854775807 86 30
case int64/3x4-axis-2
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 53 78 86 -76 62 25 -39 30 -57 -40
arg axis int -2
out int64 4 : 9223372036854775807 30 62 78
case int64/3x4-axes0+1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 53 78 86 -76 62 25 -39 30 -57 -40
arg axis ints 0,1
out int64 - : 9223372036854775807
case int64/3x4-axes1+0
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 53 78 86 -76 62 25 -39 30 -57 -40
arg axis ints 1,0
out int64 - : 9223372036854775807
case int64/2x3x4-all
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 43 -38 6 -57 54 77 45 -22 57 -61 44 -69 48 -8 -27 99 33 35 37 88 77 -97
arg axis none
out int64 - : 9223372036854775807
case int64/2x3x4-axis0
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 43 -38 6 -57 54 77 45 -22 57 -61 44 -69 48 -8 -27 99 33 35 37 88 77 -97
arg axis int 0
out int64 3,4 : 9223372036854775807 -69 48 -8 6 99 54 77 45 88 77 -61
case int64/2x3x4-axis1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 43 -38 6 -57 54 77 45 -22 57 -61 44 -69 48 -8 -27 99 33 35 37 88 77 -97
arg axis int 1
out int64 2,4 : 9223372036854775807 -22 57 77 44 99 77 35
case int64/2x3x4-axis2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 43 -38 6 -57 54 77 45 -22 57 -61 44 -69 48 -8 -27 99 33 35 37 88 77 -97
arg axis int 2
out int64 2,3 : 9223372036854775807 77 57 48 99 88
case int64/2x3x4-axes0+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 43 -38 6 -57 54 77 45 -22 57 -61 44 -69 48 -8 -27 99 33 35 37 88 77 -97
arg axis ints 0,2
out int64 3 : 9223372036854775807 99 88
case int64/2x3x4-axes1+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 43 -38 6 -57 54 77 45 -22 57 -61 44 -69 48 -8 -27 99 33 35 37 88 77 -97
arg axis ints 1,2
out int64 2 : 9223372036854775807 99
case int64/2x3x4-axes0+1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 43 -38 6 -57 54 77 45 -22 57 -61 44 -69 48 -8 -27 99 33 35 37 88 77 -97
arg axis ints 0,1
out int64 4 : 9223372036854775807 99 77 77
case int64/2x3x4-axes0+1+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 43 -38 6 -57 54 77 45 -22 57 -61 44 -69 48 -8 -27 99 33 35 37 88 77 -97
arg axis ints 0,1,2
out int64 - : 9223372036854775807
case int64/2x3x4-axes
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 43 -38 6 -57 54 77 45 -22 57 -61 44 -69 48 -8 -27 99 33 35 37 88 77 -97
arg axis ints -
out int64 2,3,4 : 9223372036854775807 -9223372036854775808 43 -38 6 -57 54 77 45 -22 57 -61 44 -69 48 -8 -27 99 33 35 37 88 77 -97
case int64/2x3x4-axis1-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 43 -38 6 -57 54 77 45 -22 57 -61 44 -69 48 -8 -27 99 33 35 37 88 77 -97
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 9223372036854775807 -22 57 77 44 99 77 35
case int64/2x3x4-all-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 43 -38 6 -57 54 77 45 -22 57 -61 44 -69 48 -8 -27 99 33 35 37 88 77 -97
arg keepdims bool 1
out int64 1,1,1 : 9223372036854775807
case int64/2x3x4-axes-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 43 -38 6 -57 54 77 45 -22 57 -61 44 -69 48 -8 -27 99 33 35 37 88 77 -97
arg axis ints 0,2
arg keepdims bool 1
out int64 1,3,1 : 9223372036854775807 99 88
case int64/3x1-all
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 -30
arg axis none
out int64 - : 9223372036854775807
case int64/3x1-axis0
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 -30
arg axis int 0
out int64 1 : 9223372036854775807
case int64/3x1-axis1
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 -30
arg axis int 1
out int64 3 : 9223372036854775807 -9223372036854775808 -30
case int64/2x0x3-axis0
tol 0
in x int64 2,0,3 :
arg axis int 0
out int64 0,3 :
case int64/2x0x3-axis2
tol 0
in x int64 2,0,3 :
arg axis int 2
out int64 2,0 :
case int64/scalar-all
tol 0
in x int64 - : 9223372036854775807
arg axis none
out int64 - : 9223372036854775807
case uint8/n1
tol 0
in x uint8 1 : 255
out uint8 - : 255
case uint8/n2
tol 0
in x uint8 2 : 255 0
out uint8 - : 255
case uint8/n9
tol 0
in x uint8 9 : 255 0 12 64 38 77 51 14 97
out uint8 - : 255
case uint8/special
tol 0
in x uint8 12 : 3 0 255 1 3 0 0 2 255 1 2 3
out uint8 - : 255
case uint8/3x4-all
tol 0
in x uint8 3,4 : 255 0 18 46 35 100 67 93 11 88 53 97
arg axis none
out uint8 - : 255
case uint8/3x4-axis0
tol 0
in x uint8 3,4 : 255 0 18 46 35 100 67 93 11 88 53 97
arg axis int 0
out uint8 4 : 255 100 67 97
case uint8/3x4-axis1
tol 0
in x uint8 3,4 : 255 0 18 46 35 100 67 93 11 88 53 97
arg axis int 1
out uint8 3 : 255 100 97
case uint8/3x4-axis-1
tol 0
in x uint8 3,4 : 255 0 18 46 35 100 67 93 11 88 53 97
arg axis int -1
out uint8 3 : 255 100 97
case uint8/3x4-axis-2
tol 0
in x uint8 3,4 : 255 0 18 46 35 100 67 93 11 88 53 97
arg axis int -2
out uint8 4 : 255 100 67 97
case uint8/3x4-axes0+1
tol 0
in x uint8 3,4 : 255 0 18 46 35 100 67 93 11 88 53 97
arg axis ints 0,1
out uint8 - : 255
case uint8/3x4-axes1+0
tol 0
in x uint8 3,4 : 255 0 18 46 35 100 67 93 11 88 53 97
arg axis ints 1,0
out uint8 - : 255
case uint8/2x3x4-all
tol 0
in x uint8 2,3,4 : 255 0 4 5 25 67 12 67 5 80 42 16 40 45 60 9 4 26 70 85 34 97 100 61
arg axis none
out uint8 - : 255
case uint8/2x3x4-axis0
tol 0
in x uint8 2,3,4 : 255 0 4 5 25 67 12 67 5 80 42 16 40 45 60 9 4 26 70 85 34 97 100 61
arg axis int 0
out uint8 3,4 : 255 45 60 9 25 67 70 85 34 97 100 61
case uint8/2x3x4-axis1
tol 0
in x uint8 2,3,4 : 255 0 4 5 25 67 12 67 5 80 42 16 40 45 60 9 4 26 70 85 34 97 100 61
arg axis int 1
out uint8 2,4 : 255 80 42 67 40 97 100 85
case uint8/2x3x4-axis2
tol 0
in x uint8 2,3,4 : 255 0 4 5 25 67 12 67 5 80 42 16 40 45 60 9 4 26 70 85 34 97 100 61
arg axis int 2
out uint8 2,3 : 255 67 80 60 85 100
case uint8/2x3x4-axes0+2
tol 0
in x uint8 2,3,4 : 255 0 4 5 25 67 12 67 5 80 42 16 40 45 60 9 4 26 70 85 34 97 100 61
arg axis ints 0,2
out uint8 3 : 255 85 100
case uint8/2x3x4-axes1+2
tol 0
in x uint8 2,3,4 : 255 0 4 5 25 67 12 67 5 80 42 16 40 45 60 9 4 26 70 85 34 97 100 61
arg axis ints 1,2
out uint8 2 : 255 100
case uint8/2x3x4-axes0+1
tol 0
in x uint8 2,3,4 : 255 0 4 5 25 67 12 67 5 80 42 16 40 45 60 9 4 26 70 85 34 97 100 61
arg axis ints 0,1
out uint8 4 : 255 97 100 85
case uint8/2x3x4-axes0+1+2
tol 0
in x uint8 2,3,4 : 255 0 4 5 25 67 12 67 5 80 42 16 40 45 60 9 4 26 70 85 34 97 100 61
arg axis ints 0,1,2
out uint8 - : 255
case uint8/2x3x4-axes
tol 0
in x uint8 2,3,4 : 255 0 4 5 25 67 12 67 5 80 42 16 40 45 60 9 4 26 70 85 34 97 100 61
arg axis ints -
out uint8 2,3,4 : 255 0 4 5 25 67 12 67 5 80 42 16 40 45 60 9 4 26 70 85 34 97 100 61
case uint8/2x3x4-axis1-keepdims
tol 0
in x uint8 2,3,4 : 255 0 4 5 25 67 12 67 5 80 42 16 40 45 60 9 4 26 70 85 34 97 100 61
arg axis int 1
arg keepdims bool 1
out uint8 2,1,4 : 255 80 42 67 40 97 100 85
case uint8/2x3x4-all-keepdims
tol 0
in x uint8 2,3,4 : 255 0 4 5 25 67 12 67 5 80 42 16 40 45 60 9 4 26 70 85 34 97 100 61
arg keepdims bool 1
out uint8 1,1,1 : 255
case uint8/2x3x4-axes-keepdims
tol 0
in x uint8 2,3,4 : 255 0 4 5 25 67 12 67 5 80 42 16 40 45 60 9 4 26 70 85 34 97 100 61
arg axis ints 0,2
arg keepdims bool 1
out uint8 1,3,1 : 255 85 100
case uint8/3x1-all
tol 0
in x uint8 3,1 : 255 0 36
arg axis none
out uint8 - : 255
case uint8/3x1-axis0
tol 0
in x uint8 3,1 : 255 0 36
arg axis int 0
out uint8 1 : 255
case uint8/3x1-axis1
tol 0
in x uint8 3,1 : 255 0 36
arg axis int 1
out uint8 3 : 255 0 36
case uint8/2x0x3-axis0
tol 0
in x uint8 2,0,3 :
arg axis int 0
out uint8 0,3 :
case uint8/2x0x3-axis2
tol 0
in x uint8 2,0,3 :
arg axis int 2
out uint8 2,0 :
case uint8/scalar-all
tol 0
in x uint8 - : 255
arg axis none
out uint8 - : 255
case uint16/n1
tol 0
in x uint16 1 : 65535
out uint16 - : 65535
case uint16/n2
tol 0
in x uint16 2 : 65535 0
out uint16 - : 65535
case uint16/n9
tol 0
in x uint16 9 : 65535 0 71 22 55 71 0 30 66
out uint16 - : 65535
case uint16/special
tol 0
in x uint16 12 : 3 0 65535 1 3 0 0 2 65535 1 2 3
out uint16 - : 65535
case uint16/3x4-all
tol 0
in x uint16 3,4 : 65535 0 62 50 86 63 58 32 42 74 33 26
arg axis none
out uint16 - : 65535
case uint16/3x4-axis0
tol 0
in x uint16 3,4 : 65535 0 62 50 86 63 58 32 42 74 33 26
arg axis int 0
out uint16 4 : 65535 74 62 50
case uint16/3x4-axis1
tol 0
in x uint16 3,4 : 65535 0 62 50 86 63 58 32 42 74 33 26
arg axis int 1
out uint16 3 : 65535 86 74
case uint16/3x4-axis-1
tol 0
in x uint16 3,4 : 65535 0 62 50 86 63 58 32 42 74 33 26
arg axis int -1
out uint16 3 : 65535 86 74
case uint16/3x4-axis-2
tol 0
in x uint16 3,4 : 65535 0 62 50 86 63 58 32 42 74 33 26
arg axis int -2
out uint16 4 : 65535 74 62 50
case uint16/3x4-axes0+1
tol 0
in x uint16 3,4 : 65535 0 62 50 86 63 58 32 42 74 33 26
arg axis ints 0,1
out uint16 - : 65535
case uint16/3x4-axes1+0
tol 0
in x uint16 3,4 : 65535 0 62 50 86 63 58 32 42 74 33 26
arg axis ints 1,0
out uint16 - : 65535
case uint16/2x3x4-all
tol 0
in x uint16 2,3,4 : 65535 0 100 87 91 93 74 98 83 17 23 6 89 17 94 92 89 8 41 17 24 55 27 76
arg axis none
out uint16 - : 65535
case uint16/2x3x4-axis0
tol 0
in x uint16 2,3,4 : 65535 0 100 87 91 93 74 98 83 17 23 6 89 17 94 92 89 8 41 17 24 55 27 76
arg axis int 0
out uint16 3,4 : 65535 17 100 92 91 93 74 98 83 55 27 76
case uint16/2x3x4-axis1
tol 0
in x uint16 2,3,4 : 65535 0 100 87 91 93 74 98 83 17 23 6 89 17 94 92 89 8 41 17 24 55 27 76
arg axis int 1
out uint16 2,4 : 65535 93 100 98 89 55 94 92
case uint16/2x3x4-axis2
tol 0
in x uint16 2,3,4 : 65535 0 100 87 91 93 74 98 83 17 23 6 89 17 94 92 89 8 41 17 24 55 27 76
arg axis int 2
out uint16 2,3 : 65535 98 83 94 89 76
case uint16/2x3x4-axes0+2
tol 0
in x uint16 2,3,4 : 65535 0 100 87 91 93 74 98 83 17 23 6 89 17 94 92 89 8 41 17 24 55 27 76
arg axis ints 0,2
out uint16 3 : 65535 98 83
case uint16/2x3x4-axes1+2
tol 0
in x uint16 2,3,4 : 65535 0 100 87 91 93 74 98 83 17 23 6 89 17 94 92 89 8 41 17 24 55 27 76
arg axis ints 1,2
out uint16 2 : 65535 94
case uint16/2x3x4-axes0+1
tol 0
in x uint16 2,3,4 : 65535 0 100 87 91 93 74 98 83 17 23 6 89 17 94 92 89 8 41 17 24 55 27 76
arg axis ints 0,1
out uint16 4 : 65535 93 100 98
case uint16/2x3x4-axes0+1+2
tol 0
in x uint16 2,3,4 : 65535 0 100 87 91 93 74 98 83 17 23 6 89 17 94 92 89 8 41 17 24 55 27 76
arg axis ints 0,1,2
out uint16 - : 65535
case uint16/2x3x4-axes
tol 0
in x uint16 2,3,4 : 65535 0 100 87 91 93 74 98 83 17 23 6 89 17 94 92 89 8 41 17 24 55 27 76
arg axis ints -
out uint16 2,3,4 : 65535 0 100 87 91 93 74 98 83 17 23 6 89 17 94 92 89 8 41 17 24 55 27 76
case uint16/2x3x4-axis1-keepdims
tol 0
in x uint16 2,3,4 : 65535 0 100 87 91 93 74 98 83 17 23 6 89 17 94 92 89 8 41 17 24 55 27 76
arg axis int 1
arg keepdims bool 1
out uint16 2,1,4 : 65535 93 100 98 89 55 94 92
case uint16/2x3x4-all-keepdims
tol 0
in x uint16 2,3,4 : 65535 0 100 87 91 93 74 98 83 17 23 6 89 17 94 92 89 8 41 17 24 55 27 76
arg keepdims bool 1
out uint16 1,1,1 : 65535
case uint16/2x3x4-axes-keepdims
tol 0
in x uint16 2,3,4 : 65535 0 100 87 91 93 74 98 83 17 23 6 89 17 94 92 89 8 41 17 24 55 27 76
arg axis ints 0,2
arg keepdims bool 1
out uint16 1,3,1 : 65535 98 83
case uint16/3x1-all
tol 0
in x uint16 3,1 : 65535 0 47
arg axis none
out uint16 - : 65535
case uint16/3x1-axis0
tol 0
in x uint16 3,1 : 65535 0 47
arg axis int 0
out uint16 1 : 65535
case uint16/3x1-axis1
tol 0
in x uint16 3,1 : 65535 0 47
arg axis int 1
out uint16 3 : 65535 0 47
case uint16/2x0x3-axis0
tol 0
in x uint16 2,0,3 :
arg axis int 0
out uint16 0,3 :
case uint16/2x0x3-axis2
tol 0
in x uint16 2,0,3 :
arg axis int 2
out uint16 2,0 :
case uint16/scalar-all
tol 0
in x uint16 - : 65535
arg axis none
out uint16 - : 65535
case uint32/n1
tol 0
in x uint32 1 : 4294967295
out uint32 - : 4294967295
case uint32/n2
tol 0
in x uint32 2 : 4294967295 0
out uint32 - : 4294967295
case uint32/n9
tol 0
in x uint32 9 : 4294967295 0 59 22 77 20 13 1 64
out uint32 - : 4294967295
case uint32/special
tol 0
in x uint32 12 : 3 0 4294967295 1 3 0 0 2 4294967295 1 2 3
out uint32 - : 4294967295
case uint32/3x4-all
tol 0
in x uint32 3,4 : 4294967295 0 93 13 49 51 23 73 94 90 76 52
arg axis none
out uint32 - : 4294967295
case uint32/3x4-axis0
tol 0
in x uint32 3,4 : 4294967295 0 93 13 49 51 23 73 94 90 76 52
arg axis int 0
out uint32 4 : 4294967295 90 93 73
case uint32/3x4-axis1
tol 0
in x uint32 3,4 : 4294967295 0 93 13 49 51 23 73 94 90 76 52
arg axis int 1
out uint32 3 : 4294967295 73 94
case uint32/3x4-axis-1
tol 0
in x uint32 3,4 : 4294967295 0 93 13 49 51 23 73 94 90 76 52
arg axis int -1
out uint32 3 : 4294967295 73 94
case uint32/3x4-axis-2
tol 0
in x uint32 3,4 : 4294967295 0 93 13 49 51 23 73 94 90 76 52
arg axis int -2
out uint32 4 : 4294967295 90 93 73
case uint32/3x4-axes0+1
tol 0
in x uint32 3,4 : 4294967295 0 93 13 49 51 23 73 94 90 76 52
arg axis ints 0,1
out uint32 - : 4294967295
case uint32/3x4-axes1+0
tol 0
in x uint32 3,4 : 4294967295 0 93 13 49 51 23 73 94 90 76 52
arg axis ints 1,0
out uint32 - : 4294967295
case uint32/2x3x4-all
tol 0
in x uint32 2,3,4 : 4294967295 0 13 15 88 99 48 77 93 100 94 8 26 72 81 11 71 16 42 84 59 81 42 29
arg axis none
out uint32 - : 4294967295
case uint32/2x3x4-axis0
tol 0
in x uint32 2,3,4 : 4294967295 0 13 15 88 99 48 77 93 100 94 8 26 72 81 11 71 16 42 84 59 81 42 29
arg axis int 0
out uint32 3,4 : 4294967295 72 81 15 88 99 48 84 93 100 94 29
case uint32/2x3x4-axis1
tol 0
in x uint32 2,3,4 : 4294967295 0 13 15 88 99 48 77 93 100 94 8 26 72 81 11 71 16 42 84 59 81 42 29
arg axis int 1
out uint32 2,4 : 4294967295 100 94 77 71 81 81 84
case uint32/2x3x4-axis2
tol 0
in x uint32 2,3,4 : 4294967295 0 13 15 88 99 48 77 93 100 94 8 26 72 81 11 71 16 42 84 59 81 42 29
arg axis int 2
out uint32 2,3 : 4294967295 99 100 81 84 81
case uint32/2x3x4-axes0+2
tol 0
in x uint32 2,3,4 : 4294967295 0 13 15 88 99 48 77 93 100 94 8 26 72 81 11 71 16 42 84 59 81 42 29
arg axis ints 0,2
out uint32 3 : 4294967295 99 100
case uint32/2x3x4-axes1+2
tol 0
in x uint32 2,3,4 : 4294967295 0 13 15 88 99 48 77 93 100 94 8 26 72 81 11 71 16 42 84 59 81 42 29
arg axis ints 1,2
out uint32 2 : 4294967295 84
case uint32/2x3x4-axes0+1
tol 0
in x uint32 2,3,4 : 4294967295 0 13 15 88 99 48 77 93 100 94 8 26 72 81 11 71 16 42 84 59 81 42 29
arg axis ints 0,1
out uint32 4 : 4294967295 100 94 84
case uint32/2x3x4-axes0+1+2
tol 0
in x uint32 2,3,4 : 4294967295 0 13 15 88 99 48 77 93 100 94 8 26 72 81 11 71 16 42 84 59 81 42 29
arg axis ints 0,1,2
out uint32 - : 4294967295
case uint32/2x3x4-axes
tol 0
in x uint32 2,3,4 : 4294967295 0 13 15 88 99 48 77 93 100 94 8 26 72 81 11 71 16 42 84 59 81 42 29
arg axis ints -
out uint32 2,3,4 : 4294967295 0 13 15 88 99 48 77 93 100 94 8 26 72 81 11 71 16 42 84 59 81 42 29
case uint32/2x3x4-axis1-keepdims
tol 0
in x uint32 2,3,4 : 4294967295 0 13 15 88 99 48 77 93 100 94 8 26 72 81 11 71 16 42 84 59 81 42 29
arg axis int 1
arg keepdims bool 1
out uint32 2,1,4 : 4294967295 100 94 77 71 81 81 84
case uint32/2x3x4-all-keepdims
tol 0
in x uint32 2,3,4 : 4294967295 0 13 15 88 99 48 77 93 100 94 8 26 72 81 11 71 16 42 84 59 81 42 29
arg keepdims bool 1
out uint32 1,1,1 : 4294967295
case uint32/2x3x4-axes-keepdims
tol 0
in x uint32 2,3,4 : 4294967295 0 13 15 88 99 48 77 93 100 94 8 26 72 81 11 71 16 42 84 59 81 42 29
arg axis ints 0,2
arg keepdims bool 1
out uint32 1,3,1 : 4294967295 99 100
case uint32/3x1-all
tol 0
in x uint32 3,1 : 4294967295 0 87
arg axis none
out uint32 - : 4294967295
case uint32/3x1-axis0
tol 0
in x uint32 3,1 : 4294967295 0 87
arg axis int 0
out uint32 1 : 4294967295
case uint32/3x1-axis1
tol 0
in x uint32 3,1 : 4294967295 0 87
arg axis int 1
out uint32 3 : 4294967295 0 87
case uint32/2x0x3-axis0
tol 0
in x uint32 2,0,3 :
arg axis int 0
out uint32 0,3 :
case uint32/2x0x3-axis2
tol 0
in x uint32 2,0,3 :
arg axis int 2
out uint32 2,0 :
case uint32/scalar-all
tol 0
in x uint32 - : 4294967295
arg axis none
out uint32 - : 4294967295
case uint64/n1
tol 0
in x uint64 1 : 18446744073709551615
out uint64 - : 18446744073709551615
case uint64/n2
tol 0
in x uint64 2 : 18446744073709551615 0
out uint64 - : 18446744073709551615
case uint64/n9
tol 0
in x uint64 9 : 18446744073709551615 0 48 47 48 80 28 60 75
out uint64 - : 18446744073709551615
case uint64/special
tol 0
in x uint64 12 : 3 0 18446744073709551615 1 3 0 0 2 18446744073709551615 1 2 3
out uint64 - : 18446744073709551615
case uint64/3x4-all
tol 0
in x uint64 3,4 : 18446744073709551615 0 86 0 97 82 69 98 100 100 74 53
arg axis none
out uint64 - : 18446744073709551615
case uint64/3x4-axis0
tol 0
in x uint64 3,4 : 18446744073709551615 0 86 0 97 82 69 98 100 100 74 53
arg axis int 0
out uint64 4 : 18446744073709551615 100 86 98
case uint64/3x4-axis1
tol 0
in x uint64 3,4 : 18446744073709551615 0 86 0 97 82 69 98 100 100 74 53
arg axis int 1
out uint64 3 : 18446744073709551615 98 100
case uint64/3x4-axis-1
tol 0
in x uint64 3,4 : 18446744073709551615 0 86 0 97 82 69 98 100 100 74 53
arg axis int -1
out uint64 3 : 18446744073709551615 98 100
case uint64/3x4-axis-2
tol 0
in x uint64 3,4 : 18446744073709551615 0 86 0 97 82 69 98 100 100 74 53
arg axis int -2
out uint64 4 : 18446744073709551615 100 86 98
case uint64/3x4-axes0+1
tol 0
in x uint64 3,4 : 18446744073709551615 0 86 0 97 82 69 98 100 100 74 53
arg axis ints 0,1
out uint64 - : 18446744073709551615
case uint64/3x4-axes1+0
tol 0
in x uint64 3,4 : 18446744073709551615 0 86 0 97 82 69 98 100 100 74 53
arg axis ints 1,0
out uint64 - : 18446744073709551615
case uint64/2x3x4-all
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 8 76 78 7 25 19 24 30 40 41 91 47 41 80 68 28 58 44 62 75 41 66
arg axis none
out uint64 - : 18446744073709551615
case uint64/2x3x4-axis0
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 8 76 78 7 25 19 24 30 40 41 91 47 41 80 68 28 58 44 62 75 41 66
arg axis int 0
out uint64 3,4 : 18446744073709551615 47 41 80 78 28 58 44 62 75 41 66
case uint64/2x3x4-axis1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 8 76 78 7 25 19 24 30 40 41 91 47 41 80 68 28 58 44 62 75 41 66
arg axis int 1
out uint64 2,4 : 18446744073709551615 30 40 76 91 75 58 80
case uint64/2x3x4-axis2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 8 76 78 7 25 19 24 30 40 41 91 47 41 80 68 28 58 44 62 75 41 66
arg axis int 2
out uint64 2,3 : 18446744073709551615 78 41 91 68 75
case uint64/2x3x4-axes0+2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 8 76 78 7 25 19 24 30 40 41 91 47 41 80 68 28 58 44 62 75 41 66
arg axis ints 0,2
out uint64 3 : 18446744073709551615 78 75
case uint64/2x3x4-axes1+2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 8 76 78 7 25 19 24 30 40 41 91 47 41 80 68 28 58 44 62 75 41 66
arg axis ints 1,2
out uint64 2 : 18446744073709551615 91
case uint64/2x3x4-axes0+1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 8 76 78 7 25 19 24 30 40 41 91 47 41 80 68 28 58 44 62 75 41 66
arg axis ints 0,1
out uint64 4 : 18446744073709551615 75 58 80
case uint64/2x3x4-axes0+1+2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 8 76 78 7 25 19 24 30 40 41 91 47 41 80 68 28 58 44 62 75 41 66
arg axis ints 0,1,2
out uint64 - : 18446744073709551615
case uint64/2x3x4-axes
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 8 76 78 7 25 19 24 30 40 41 91 47 41 80 68 28 58 44 62 75 41 66
arg axis ints -
out uint64 2,3,4 : 18446744073709551615 0 8 76 78 7 25 19 24 30 40 41 91 47 41 80 68 28 58 44 62 75 41 66
case uint64/2x3x4-axis1-keepdims
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 8 76 78 7 25 19 24 30 40 41 91 47 41 80 68 28 58 44 62 75 41 66
arg axis int 1
arg keepdims bool 1
out uint64 2,1,4 : 18446744073709551615 30 40 76 91 75 58 80
case uint64/2x3x4-all-keepdims
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 8 76 78 7 25 19 24 30 40 41 91 47 41 80 68 28 58 44 62 75 41 66
arg keepdims bool 1
out uint64 1,1,1 : 18446744073709551615
case uint64/2x3x4-axes-keepdims
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 8 76 78 7 25 19 24 30 40 41 91 47 41 80 68 28 58 44 62 75 41 66
arg axis ints 0,2
arg keepdims bool 1
out uint64 1,3,1 : 18446744073709551615 78 75
case uint64/3x1-all
tol 0
in x uint64 3,1 : 18446744073709551615 0 48
arg axis none
out uint64 - : 18446744073709551615
case uint64/3x1-axis0
tol 0
in x uint64 3,1 : 18446744073709551615 0 48
arg axis int 0
out uint64 1 : 18446744073709551615
case uint64/3x1-axis1
tol 0
in x uint64 3,1 : 18446744073709551615 0 48
arg axis int 1
out uint64 3 : 18446744073709551615 0 48
case uint64/2x0x3-axis0
tol 0
in x uint64 2,0,3 :
arg axis int 0
out uint64 0,3 :
case uint64/2x0x3-axis2
tol 0
in x uint64 2,0,3 :
arg axis int 2
out uint64 2,0 :
case uint64/scalar-all
tol 0
in x uint64 - : 18446744073709551615
arg axis none
out uint64 - : 18446744073709551615
case float32/n1
tol 0
in x float32 1 : 3eb6cfb6
out float32 - : 3eb6cfb6
case float32/n2
tol 0
in x float32 2 : bede004d 3f34bf6b
out float32 - : 3f34bf6b
case float32/n9
tol 0
in x float32 9 : beb43eef 3fbff0d9 bf4999f4 3ff99bd7 3fe427ee bd762a6c 3e7d6a27 3fe78711 3f7d96cf
out float32 - : 3ff99bd7
case float32/special
tol 0
in x float32 14 : 40200000 80000000 00000000 7fc00000 bfc00000 7f800000 40200000 ff800000 00000000 80000000 7fc00000 3a83126f bfc00000 40e00000
out float32 - : 7fc00000
case float32/zeros
tol 0
in x float32 10 : 40200000 80000000 00000000 bfc00000 40200000 00000000 80000000 3a83126f bfc00000 40e00000
out float32 - : 40e00000
case float32/minus-zeros
tol 0
in x float32 2 : 80000000 80000000
out float32 - : 80000000
case float32/zeros-both
tol 0
in x float32 5 : 00000000 80000000 00000000 80000000 80000000
out float32 - : 80000000
case float32/3x4-all
tol 0
in x float32 3,4 : bf7d79e8 3d9daaa7 bfbbd8ed 3fc60827 3f477d44 bff6b2ce be82037c bf33c516 beab2734 bf2e1b32 bfc09629 3f8f9a1b
arg axis none
out float32 - : 3fc60827
case float32/3x4-axis0
tol 0
in x float32 3,4 : bf7d79e8 3d9daaa7 bfbbd8ed 3fc60827 3f477d44 bff6b2ce be82037c bf33c516 beab2734 bf2e1b32 bfc09629 3f8f9a1b
arg axis int 0
out float32 4 : 3f477d44 3d9daaa7 be82037c 3fc60827
case float32/3x4-axis1
tol 0
in x float32 3,4 : bf7d79e8 3d9daaa7 bfbbd8ed 3fc60827 3f477d44 bff6b2ce be82037c bf33c516 beab2734 bf2e1b32 bfc09629 3f8f9a1b
arg axis int 1
out float32 3 : 3fc60827 3f477d44 3f8f9a1b
case float32/3x4-axis-1
tol 0
in x float32 3,4 : bf7d79e8 3d9daaa7 bfbbd8ed 3fc60827 3f477d44 bff6b2ce be82037c bf33c516 beab2734 bf2e1b32 bfc09629 3f8f9a1b
arg axis int -1
out float32 3 : 3fc60827 3f477d44 3f8f9a1b
case float32/3x4-axis-2
tol 0
in x float32 3,4 : bf7d79e8 3d9daaa7 bfbbd8ed 3fc60827 3f477d44 bff6b2ce be82037c bf33c516 beab2734 bf2e1b32 bfc09629 3f8f9a1b
arg axis int -2
out float32 4 : 3f477d44 3d9daaa7 be82037c 3fc60827
case float32/3x4-axes0+1
tol 0
in x float32 3,4 : bf7d79e8 3d9daaa7 bfbbd8ed 3fc60827 3f477d44 bff6b2ce be82037c bf33c516 beab2734 bf2e1b32 bfc09629 3f8f9a1b
arg axis ints 0,1
out float32 - : 3fc60827
case float32/3x4-axes1+0
tol 0
in x float32 3,4 : bf7d79e8 3d9daaa7 bfbbd8ed 3fc60827 3f477d44 bff6b2ce be82037c bf33c516 beab2734 bf2e1b32 bfc09629 3f8f9a1b
arg axis ints 1,0
out float32 - : 3fc60827
case float32/2x3x4-all
tol 0
in x float32 2,3,4 : 3fa9f242 3fb4cd19 3f953b1d 3f9bbfd0 3edb3d4f 3f794ea0 bfc89ade 3eaa6fc2 bf0f4c52 3eaf8fca bfda8e1c 3f953392 3fb849cb 3fe45876 3fec0e9b be651525 be7af245 bfedad1c bfa92459 be819d8e 3ef53b34 bfc149dd 3fd5e9c5 3fc850d1
arg axis none
out float32 - : 3fec0e9b
case float32/2x3x4-axis0
tol 0
in x float32 2,3,4 : 3fa9f242 3fb4cd19 3f953b1d 3f9bbfd0 3edb3d4f 3f794ea0 bfc89ade 3eaa6fc2 bf0f4c52 3eaf8fca bfda8e1c 3f953392 3fb849cb 3fe45876 3fec0e9b be651525 be7af245 bfedad1c bfa92459 be819d8e 3ef53b34 bfc149dd 3fd5e9c5 3fc850d1
arg axis int 0
out float32 3,4 : 3fb849cb 3fe45876 3fec0e9b 3f9bbfd0 3edb3d4f 3f794ea0 bfa92459 3eaa6fc2 3ef53b34 3eaf8fca 3fd5e9c5 3fc850d1
case float32/2x3x4-axis1
tol 0
in x float32 2,3,4 : 3fa9f242 3fb4cd19 3f953b1d 3f9bbfd0 3edb3d4f 3f794ea0 bfc89ade 3eaa6fc2 bf0f4c52 3eaf8fca bfda8e1c 3f953392 3fb849cb 3fe45876 3fec0e9b be651525 be7af245 bfedad1c bfa92459 be819d8e 3ef53b34 bfc149dd 3fd5e9c5 3fc850d1
arg axis int 1
out float32 2,4 : 3fa9f242 3fb4cd19 3f953b1d 3f9bbfd0 3fb849cb 3fe45876 3fec0e9b 3fc850d1
case float32/2x3x4-axis2
tol 0
in x float32 2,3,4 : 3fa9f242 3fb4cd19 3f953b1d 3f9bbfd0 3edb3d4f 3f794ea0 bfc89ade 3eaa6fc2 bf0f4c52 3eaf8fca bfda8e1c 3f953392 3fb849cb 3fe45876 3fec0e9b be651525 be7af245 bfedad1c bfa92459 be819d8e 3ef53b34 bfc149dd 3fd5e9c5 3fc850d1
arg axis int 2
out float32 2,3 : 3fb4cd19 3f794ea0 3f953392 3fec0e9b be7af245 3fd5e9c5
case float32/2x3x4-axes0+2
tol 0
in x float32 2,3,4 : 3fa9f242 3fb4cd19 3f953b1d 3f9bbfd0 3edb3d4f 3f794ea0 bfc89ade 3eaa6fc2 bf0f4c52 3eaf8fca bfda8e1c 3f953392 3fb849cb 3fe45876 3fec0e9b be651525 be7af245 bfedad1c bfa92459 be819d8e 3ef53b34 bfc149dd 3fd5e9c5 3fc850d1
arg axis ints 0,2
out float32 3 : 3fec0e9b 3f794ea0 3fd5e9c5
case float32/2x3x4-axes1+2
tol 0
in x float32 2,3,4 : 3fa9f242 3fb4cd19 3f953b1d 3f9bbfd0 3edb3d4f 3f794ea0 bfc89ade 3eaa6fc2 bf0f4c52 3eaf8fca bfda8e1c 3f953392 3fb849cb 3fe45876 3fec0e9b be651525 be7af245 bfedad1c bfa92459 be819d8e 3ef53b34 bfc149dd 3fd5e9c5 3fc850d1
arg axis ints 1,2
out float32 2 : 3fb4cd19 3fec0e9b
case float32/2x3x4-axes0+1
tol 0
in x float32 2,3,4 : 3fa9f242 3fb4cd19 3f953b1d 3f9bbfd0 3edb3d4f 3f794ea0 bfc89ade 3eaa6fc2 bf0f4c52 3eaf8fca bfda8e1c 3f953392 3fb849cb 3fe45876 3fec0e9b be651525 be7af245 bfedad1c bfa92459 be819d8e 3ef53b34 bfc149dd 3fd5e9c5 3fc850d1
arg axis ints 0,1
out float32 4 : 3fb849cb 3fe45876 3fec0e9b 3fc850d1
case float32/2x3x4-axes0+1+2
tol 0
in x float32 2,3,4 : 3fa9f242 3fb4cd19 3f953b1d 3f9bbfd0 3edb3d4f 3f794ea0 bfc89ade 3eaa6fc2 bf0f4c52 3eaf8fca bfda8e1c 3f953392 3fb849cb 3fe45876 3fec0e9b be651525 be7af245 bfedad1c bfa92459 be819d8e 3ef53b34 bfc149dd 3fd5e9c5 3fc850d1
arg axis ints 0,1,2
out float32 - : 3fec0e9b
case float32/2x3x4-axes
tol 0
in x float32 2,3,4 : 3fa9f242 3fb4cd19 3f953b1d 3f9bbfd0 3edb3d4f 3f794ea0 bfc89ade 3eaa6fc2 bf0f4c52 3eaf8fca bfda8e1c 3f953392 3fb849cb 3fe45876 3fec0e9b be651525 be7af245 bfedad1c bfa92459 be819d8e 3ef53b34 bfc149dd 3fd5e9c5 3fc850d1
arg axis ints -
out float32 2,3,4 : 3fa9f242 3fb4cd19 3f953b1d 3f9bbfd0 3edb3d4f 3f794ea0 bfc89ade 3eaa6fc2 bf0f4c52 3eaf8fca bfda8e1c 3f953392 3fb849cb 3fe45876 3fec0e9b be651525 be7af245 bfedad1c bfa92459 be819d8e 3ef53b34 bfc149dd 3fd5e9c5 3fc850d1
case float32/2x3x4-axis1-keepdims
tol 0
in x float32 2,3,4 : 3fa9f242 3fb4cd19 3f953b1d 3f9bbfd0 3edb3d4f 3f794ea0 bfc89ade 3eaa6fc2 bf0f4c52 3eaf8fca bfda8e1c 3f953392 3fb849cb 3fe45876 3fec0e9b be651525 be7af245 bfedad1c bfa92459 be819d8e 3ef53b34 bfc149dd 3fd5e9c5 3fc850d1
arg axis int 1
arg keepdims bool 1
out float32 2,1,4 : 3fa9f242 3fb4cd19 3f953b1d 3f9bbfd0 3fb849cb 3fe45876 3fec0e9b 3fc850d1
case float32/2x3x4-all-keepdims
tol 0
in x float32 2,3,4 : 3fa9f242 3fb4cd19 3f953b1d 3f9bbfd0 3edb3d4f 3f794ea0 bfc89ade 3eaa6fc2 bf0f4c52 3eaf8fca bfda8e1c 3f953392 3fb849cb 3fe45876 3fec0e9b be651525 be7af245 bfedad1c bfa92459 be819d8e 3ef53b34 bfc149dd 3fd5e9c5 3fc850d1
arg keepdims bool 1
out float32 1,1,1 : 3fec0e9b
case float32/2x3x4-axes-keepdims
tol 0
in x float32 2,3,4 : 3fa9f242 3fb4cd19 3f953b1d 3f9bbfd0 3edb3d4f 3f794ea0 bfc89ade 3eaa6fc2 bf0f4c52 3eaf8fca bfda8e1c 3f953392 3fb849cb 3fe45876 3fec0e9b be651525 be7af245 bfedad1c bfa92459 be819d8e 3ef53b34 bfc149dd 3fd5e9c5 3fc850d1
arg axis ints 0,2
arg keepdims bool 1
out float32 1,3,1 : 3fec0e9b 3f794ea0 3fd5e9c5
case float32/3x1-all
tol 0
in x float32 3,1 : 3f410c4a bf8ffc4e 3f31cf7a
arg axis none
out float32 - : 3f410c4a
case float32/3x1-axis0
tol 0
in x float32 3,1 : 3f410c4a bf8ffc4e 3f31cf7a
arg axis int 0
out float32 1 : 3f410c4a
case float32/3x1-axis1
tol 0
in x float32 3,1 : 3f410c4a bf8ffc4e 3f31cf7a
arg axis int 1
out float32 3 : 3f410c4a bf8ffc4e 3f31cf7a
case float32/2x0x3-axis0
tol 0
in x float32 2,0,3 :
arg axis int 0
out float32 0,3 :
case float32/2x0x3-axis2
tol 0
in x float32 2,0,3 :
arg axis int 2
out float32 2,0 :
case float32/scalar-all
tol 0
in x float32 - : 3ff95ee7
arg axis none
out float32 - : 3ff95ee7
case float64/n1
tol 0
in x float64 1 : bff646bf55525ebe
out float64 - : bff646bf55525ebe
case float64/n2
tol 0
in x float64 2 : 3fe0a7fc2edf6120 bfe9a9832ef63ab8
out float64 - : 3fe0a7fc2edf6120
case float64/n9
tol 0
in x float64 9 : bfe0c368c4741bf0 bfff065e75f9e5da 3fe463ce51cd2e40 3ffdb9a2b35a5404 3fe7abbe044e4008 3fd64562c12057f8 3fd2b87050f7e530 3fd7ab89d1cab8e8 bff7d6e571089270
out float64 - : 3ffdb9a2b35a5404
case float64/special
tol 0
in x float64 14 : 4004000000000000 8000000000000000 0000000000000000 7ff8000000000000 bff8000000000000 7ff0000000000000 4004000000000000 fff0000000000000 0000000000000000 8000000000000000 7ff8000000000000 3f50624dd2f1a9fc bff8000000000000 401c000000000000
out float64 - : 7ff8000000000000
case float64/zeros
tol 0
in x float64 10 : 4004000000000000 8000000000000000 0000000000000000 bff8000000000000 4004000000000000 0000000000000000 8000000000000000 3f50624dd2f1a9fc bff8000000000000 401c000000000000
out float64 - : 401c000000000000
case float64/minus-zeros
tol 0
in x float64 2 : 8000000000000000 8000000000000000
out float64 - : 8000000000000000
case float64/zeros-both
tol 0
in x float64 5 : 0000000000000000 8000000000000000 0000000000000000 8000000000000000 8000000000000000
out float64 - : 8000000000000000
case float64/3x4-all
tol 0
in x float64 3,4 : 3ffec2d61ac8c610 bffcd9fc77818982 3ff83c6bf7d2f654 3fea451a2489462c 3ff7c23d1eaf4880 3ff6eaa276767fd2 bffc8a57424d3e92 bff99f97c5c56470 bfe19d1bc1d9c7e4 bfd8e6f381b400c0 3fd7e98702f2b158 bff522a1ec2bd584
arg axis none
out float64 - : 3ffec2d61ac8c610
case float64/3x4-axis0
tol 0
in x float64 3,4 : 3ffec2d61ac8c610 bffcd9fc77818982 3ff83c6bf7d2f654 3fea451a2489462c 3ff7c23d1eaf4880 3ff6eaa276767fd2 bffc8a57424d3e92 bff99f97c5c56470 bfe19d1bc1d9c7e4 bfd8e6f381b400c0 3fd7e98702f2b158 bff522a1ec2bd584
arg axis int 0
out float64 4 : 3ffec2d61ac8c610 3ff6eaa276767fd2 3ff83c6bf7d2f654 3fea451a2489462c
case float64/3x4-axis1
tol 0
in x float64 3,4 : 3ffec2d61ac8c610 bffcd9fc77818982 3ff83c6bf7d2f654 3fea451a2489462c 3ff7c23d1eaf4880 3ff6eaa276767fd2 bffc8a57424d3e92 bff99f97c5c56470 bfe19d1bc1d9c7e4 bfd8e6f381b400c0 3fd7e98702f2b158 bff522a1ec2bd584
arg axis int 1
out float64 3 : 3ffec2d61ac8c610 3ff7c23d1eaf4880 3fd7e98702f2b158
case float64/3x4-axis-1
tol 0
in x float64 3,4 : 3ffec2d61ac8c610 bffcd9fc77818982 3ff83c6bf7d2f654 3fea451a2489462c 3ff7c23d1eaf4880 3ff6eaa276767fd2 bffc8a57424d3e92 bff99f97c5c56470 bfe19d1bc1d9c7e4 bfd8e6f381b400c0 3fd7e98702f2b158 bff522a1ec2bd584
arg axis int -1
out float64 3 : 3ffec2d61ac8c610 3ff7c23d1eaf4880 3fd7e98702f2b158
case float64/3x4-axis-2
tol 0
in x float64 3,4 : 3ffec2d61ac8c610 bffcd9fc77818982 3ff83c6bf7d2f654 3fea451a2489462c 3ff7c23d1eaf4880 3ff6eaa276767fd2 bffc8a57424d3e92 bff99f97c5c56470 bfe19d1bc1d9c7e4 bfd8e6f381b400c0 3fd7e98702f2b158 bff522a1ec2bd584
arg axis int -2
out float64 4 : 3ffec2d61ac8c610 3ff6eaa276767fd2 3ff83c6bf7d2f654 3fea451a2489462c
case float64/3x4-axes0+1
tol 0
in x float64 3,4 : 3ffec2d61ac8c610 bffcd9fc77818982 3ff83c6bf7d2f654 3fea451a2489462c 3ff7c23d1eaf4880 3ff6eaa276767fd2 bffc8a57424d3e92 bff99f97c5c56470 bfe19d1bc1d9c7e4 bfd8e6f381b400c0 3fd7e98702f2b158 bff522a1ec2bd584
arg axis ints 0,1
out float64 - : 3ffec2d61ac8c610
case float64/3x4-axes1+0
tol 0
in x float64 3,4 : 3ffec2d61ac8c610 bffcd9fc77818982 3ff83c6bf7d2f654 3fea451a2489462c 3ff7c23d1eaf4880 3ff6eaa276767fd2 bffc8a57424d3e92 bff99f97c5c56470 bfe19d1bc1d9c7e4 bfd8e6f381b400c0 3fd7e98702f2b158 bff522a1ec2bd584
arg axis ints 1,0
out float64 - : 3ffec2d61ac8c610
case float64/2x3x4-all
tol 0
in x float64 2,3,4 : 3fe7329db242b8dc 3ff29de49b04e2d4 3ff01689de91161a bff610aefff17b16 bff642be9b67ba76 bff337b39d0ff0d4 3fdca02168465720 3ffad7900c3e2b56 3fef7d68c2829ed0 bfe15e7cd71bfd28 bfd17f20ec61bbc0 bffcf601b3519216 bffa6b65c6bd778e bfb96e4f68853c40 bffcedd7376e522e 3ff831f8e61c6a02 bff84d721ff3ece8 bfe356884653a290 bffac3cda9650790 bffaaeeba156afac bff5566338b2c610 3ff077976e7c6b6c 3fdc013d4d597130 bfec070c7ed41bd8
arg axis none
out float64 - : 3ffad7900c3e2b56
case float64/2x3x4-axis0
tol 0
in x float64 2,3,4 : 3fe7329db242b8dc 3ff29de49b04e2d4 3ff01689de91161a bff610aefff17b16 bff642be9b67ba76 bff337b39d0ff0d4 3fdca02168465720 3ffad7900c3e2b56 3fef7d68c2829ed0 bfe15e7cd71bfd28 bfd17f20ec61bbc0 bffcf601b3519216 bffa6b65c6bd778e bfb96e4f68853c40 bffcedd7376e522e 3ff831f8e61c6a02 bff84d721ff3ece8 bfe356884653a290 bffac3cda9650790 bffaaeeba156afac bff5566338b2c610 3ff077976e7c6b6c 3fdc013d4d597130 bfec070c7ed41bd8
arg axis int 0
out float64 3,4 : 3fe7329db242b8dc 3ff29de49b04e2d4 3ff01689de91161a 3ff831f8e61c6a02 bff642be9b67ba76 bfe356884653a290 3fdca02168465720 3ffad7900c3e2b56 3fef7d68c2829ed0 3ff077976e7c6b6c 3fdc013d4d597130 bfec070c7ed41bd8
case float64/2x3x4-axis1
tol 0
in x float64 2,3,4 : 3fe7329db242b8dc 3ff29de49b04e2d4 3ff01689de91161a bff610aefff17b16 bff642be9b67ba76 bff337b39d0ff0d4 3fdca02168465720 3ffad7900c3e2b56 3fef7d68c2829ed0 bfe15e7cd71bfd28 bfd17f20ec61bbc0 bffcf601b3519216 bffa6b65c6bd778e bfb96e4f68853c40 bffcedd7376e522e 3ff831f8e61c6a02 bff84d721ff3ece8 bfe356884653a290 bffac3cda9650790 bffaaeeba156afac bff5566338b2c610 3ff077976e7c6b6c 3fdc013d4d597130 bfec070c7ed41bd8
arg axis int 1
out float64 2,4 : 3fef7d68c2829ed0 3ff29de49b04e2d4 3ff01689de91161a 3ffad7900c3e2b56 bff5566338b2c610 3ff077976e7c6b6c 3fdc013d4d597130 3ff831f8e61c6a02
case float64/2x3x4-axis2
tol 0
in x float64 2,3,4 : 3fe7329db242b8dc 3ff29de49b04e2d4 3ff01689de91161a bff610aefff17b16 bff642be9b67ba76 bff337b39d0ff0d4 3fdca02168465720 3ffad7900c3e2b56 3fef7d68c2829ed0 bfe15e7cd71bfd28 bfd17f20ec61bbc0 bffcf601b3519216 bffa6b65c6bd778e bfb96e4f68853c40 bffcedd7376e522e 3ff831f8e61c6a02 bff84d721ff3ece8 bfe356884653a290 bffac3cda9650790 bffaaeeba156afac bff5566338b2c610 3ff077976e7c6b6c 3fdc013d4d597130 bfec070c7ed41bd8
arg axis int 2
out float64 2,3 : 3ff29de49b04e2d4 3ffad7900c3e2b56 3fef7d68c2829ed0 3ff831f8e61c6a02 bfe356884653a290 3ff077976e7c6b6c
case float64/2x3x4-axes0+2
tol 0
in x float64 2,3,4 : 3fe7329db242b8dc 3ff29de49b04e2d4 3ff01689de91161a bff610aefff17b16 bff642be9b67ba76 bff337b39d0ff0d4 3fdca02168465720 3ffad7900c3e2b56 3fef7d68c2829ed0 bfe15e7cd71bfd28 bfd17f20ec61bbc0 bffcf601b3519216 bffa6b65c6bd778e bfb96e4f68853c40 bffcedd7376e522e 3ff831f8e61c6a02 bff84d721ff3ece8 bfe356884653a290 bffac3cda9650790 bffaaeeba156afac bff5566338b2c610 3ff077976e7c6b6c 3fdc013d4d597130 bfec070c7ed41bd8
arg axis ints 0,2
out float64 3 : 3ff831f8e61c6a02 3ffad7900c3e2b56 3ff077976e7c6b6c
case float64/2x3x4-axes1+2
tol 0
in x float64 2,3,4 : 3fe7329db242b8dc 3ff29de49b04e2d4 3ff01689de91161a bff610aefff17b16 bff642be9b67ba76 bff337b39d0ff0d4 3fdca02168465720 3ffad7900c3e2b56 3fef7d68c2829ed0 bfe15e7cd71bfd28 bfd17f20ec61bbc0 bffcf601b3519216 bffa6b65c6bd778e bfb96e4f68853c40 bffcedd7376e522e 3ff831f8e61c6a02 bff84d721ff3ece8 bfe356884653a290 bffac3cda9650790 bffaaeeba156afac bff5566338b2c610 3ff077976e7c6b6c 3fdc013d4d597130 bfec070c7ed41bd8
arg axis ints 1,2
out float64 2 : 3ffad7900c3e2b56 3ff831f8e61c6a02
case float64/2x3x4-axes0+1
tol 0
in x float64 2,3,4 : 3fe7329db242b8dc 3ff29de49b04e2d4 3ff01689de91161a bff610aefff17b16 bff642be9b67ba76 bff337b39d0ff0d4 3fdca02168465720 3ffad7900c3e2b56 3fef7d68c2829ed0 bfe15e7cd71bfd28 bfd17f20ec61bbc0 bffcf601b3519216 bffa6b65c6bd778e bfb96e4f68853c40 bffcedd7376e522e 3ff831f8e61c6a02 bff84d721ff3ece8 bfe356884653a290 bffac3cda9650790 bffaaeeba156afac bff5566338b2c610 3ff077976e7c6b6c 3fdc013d4d597130 bfec070c7ed41bd8
arg axis ints 0,1
out float64 4 : 3fef7d68c2829ed0 3ff29de49b04e2d4 3ff01689de91161a 3ffad7900c3e2b56
case float64/2x3x4-axes0+1+2
tol 0
in x float64 2,3,4 : 3fe7329db242b8dc 3ff29de49b04e2d4 3ff01689de91161a bff610aefff17b16 bff642be9b67ba76 bff337b39d0ff0d4 3fdca02168465720 3ffad7900c3e2b56 3fef7d68c2829ed0 bfe15e7cd71bfd28 bfd17f20ec61bbc0 bffcf601b3519216 bffa6b65c6bd778e bfb96e4f68853c40 bffcedd7376e522e 3ff831f8e61c6a02 bff84d721ff3ece8 bfe356884653a290 bffac3cda9650790 bffaaeeba156afac bff5566338b2c610 3ff077976e7c6b6c 3fdc013d4d597130 bfec070c7ed41bd8
arg axis ints 0,1,2
out float64 - : 3ffad7900c3e2b56
case float64/2x3x4-axes
tol 0
in x float64 2,3,4 : 3fe7329db242b8dc 3ff29de49b04e2d4 3ff01689de91161a bff610aefff17b16 bff642be9b67ba76 bff337b39d0ff0d4 3fdca02168465720 3ffad7900c3e2b56 3fef7d68c2829ed0 bfe15e7cd71bfd28 bfd17f20ec61bbc0 bffcf601b3519216 bffa6b65c6bd778e bfb96e4f68853c40 bffcedd7376e522e 3ff831f8e61c6a02 bff84d721ff3ece8 bfe356884653a290 bffac3cda9650790 bffaaeeba156afac bff5566338b2c610 3ff077976e7c6b6c 3fdc013d4d597130 bfec070c7ed41bd8
arg axis ints -
out float64 2,3,4 : 3fe7329db242b8dc 3ff29de49b04e2d4 3ff01689de91161a bff610aefff17b16 bff642be9b67ba76 bff337b39d0ff0d4 3fdca02168465720 3ffad7900c3e2b56 3fef7d68c2829ed0 bfe15e7cd71bfd28 bfd17f20ec61bbc0 bffcf601b3519216 bffa6b65c6bd778e bfb96e4f68853c40 bffcedd7376e522e 3ff831f8e61c6a02 bff84d721ff3ece8 bfe356884653a290 bffac3cda9650790 bffaaeeba156afac bff5566338b2c610 3ff077976e7c6b6c 3fdc013d4d597130 bfec070c7ed41bd8
case float64/2x3x4-axis1-keepdims
tol 0
in x float64 2,3,4 : 3fe7329db242b8dc 3ff29de49b04e2d4 3ff01689de91161a bff610aefff17b16 bff642be9b67ba76 bff337b39d0ff0d4 3fdca02168465720 3ffad7900c3e2b56 3fef7d68c2829ed0 bfe15e7cd71bfd28 bfd17f20ec61bbc0 bffcf601b3519216 bffa6b65c6bd778e bfb96e4f68853c40 bffcedd7376e522e 3ff831f8e61c6a02 bff84d721ff3ece8 bfe356884653a290 bffac3cda9650790 bffaaeeba156afac bff5566338b2c610 3ff077976e7c6b6c 3fdc013d4d597130 bfec070c7ed41bd8
arg axis int 1
arg keepdims bool 1
out float64 2,1,4 : 3fef7d68c2829ed0 3ff29de49b04e2d4 3ff01689de91161a 3ffad7900c3e2b56 bff5566338b2c610 3ff077976e7c6b6c 3fdc013d4d597130 3ff831f8e61c6a02
case float64/2x3x4-all-keepdims
tol 0
in x float64 2,3,4 : 3fe7329db242b8dc 3ff29de49b04e2d4 3ff01689de91161a bff610aefff17b16 bff642be9b67ba76 bff337b39d0ff0d4 3fdca02168465720 3ffad7900c3e2b56 3fef7d68c2829ed0 bfe15e7cd71bfd28 bfd17f20ec61bbc0 bffcf601b3519216 bffa6b65c6bd778e bfb96e4f68853c40 bffcedd7376e522e 3ff831f8e61c6a02 bff84d721ff3ece8 bfe356884653a290 bffac3cda9650790 bffaaeeba156afac bff5566338b2c610 3ff077976e7c6b6c 3fdc013d4d597130 bfec070c7ed41bd8
arg keepdims bool 1
out float64 1,1,1 : 3ffad7900c3e2b56
case float64/2x3x4-axes-keepdims
tol 0
in x float64 2,3,4 : 3fe7329db242b8dc 3ff29de49b04e2d4 3ff01689de91161a bff610aefff17b16 bff642be9b67ba76 bff337b39d0ff0d4 3fdca02168465720 3ffad7900c3e2b56 3fef7d68c2829ed0 bfe15e7cd71bfd28 bfd17f20ec61bbc0 bffcf601b3519216 bffa6b65c6bd778e bfb96e4f68853c40 bffcedd7376e522e 3ff831f8e61c6a02 bff84d721ff3ece8 bfe356884653a290 bffac3cda9650790 bffaaeeba156afac bff5566338b2c610 3ff077976e7c6b6c 3fdc013d4d597130 bfec070c7ed41bd8
arg axis ints 0,2
arg keepdims bool 1
out float64 1,3,1 : 3ff831f8e61c6a02 3ffad7900c3e2b56 3ff077976e7c6b6c
case float64/3x1-all
tol 0
in x float64 3,1 : 3fd3d9385048d538 3fe1f8c198647548 3ffbfb9fc2a9ccb2
arg axis none
out float64 - : 3ffbfb9fc2a9ccb2
case float64/3x1-axis0
tol 0
in x float64 3,1 : 3fd3d9385048d538 3fe1f8c198647548 3ffbfb9fc2a9ccb2
arg axis int 0
out float64 1 : 3ffbfb9fc2a9ccb2
case float64/3x1-axis1
tol 0
in x float64 3,1 : 3fd3d9385048d538 3fe1f8c198647548 3ffbfb9fc2a9ccb2
arg axis int 1
out float64 3 : 3fd3d9385048d538 3fe1f8c198647548 3ffbfb9fc2a9ccb2
case float64/2x0x3-axis0
tol 0
in x float64 2,0,3 :
arg axis int 0
out float64 0,3 :
case float64/2x0x3-axis2
tol 0
in x float64 2,0,3 :
arg axis int 2
out float64 2,0 :
case float64/scalar-all
tol 0
in x float64 - : bffada0e6bf26554
arg axis none
out float64 - : bffada0e6bf26554
case float32/zeros-among-3
tol 0
in x float32 3 : 80000000 bf7eb531 bdd5baef
out float32 - : 80000000
case float32/nan-among-3
tol 0
in x float32 3 : 80000000 bf7eb531 7fc00000
out float32 - : 7fc00000
case float32/zeros-among-8
tol 0
in x float32 8 : 80000000 bec461ed bee85a0a bfa985d6 bff343bf 80000000 bf0411ab bd06ebc0
out float32 - : 80000000
case float32/nan-among-8
tol 0
in x float32 8 : 80000000 3ec461ed bee85a0a 3fa985d6 3ff343bf 00000000 7fc00000 3d06ebc0
out float32 - : 7fc00000
case float32/zeros-among-17
tol 0
in x float32 17 : bfcde4fe bf89533e be91e676 bf4939e7 80000000 bf9cdb21 be3c300d 80000000 bebaa178 80000000 be38bb95 80000000 bf8c57cd 80000000 80000000 bec57986 bf979b0c
out float32 - : 80000000
case float32/nan-among-17
tol 0
in x float32 17 : bfcde4fe 3f89533e 3e91e676 bf4939e7 00000000 3f9cdb21 be3c300d 80000000 bebaa178 80000000 3e38bb95 00000000 3f8c57cd 7fc00000 00000000 3ec57986 3f979b0c
out float32 - : 7fc00000
case float32/zeros-among-64
tol 0
in x float32 64 : bf765fbf 80000000 80000000 bf825c7d 80000000 bfeba74c bf52a7ec 80000000 bf5f3581 bf1d784a 80000000 bfc51fee 80000000 80000000 80000000 bf0e4b35 bced2a70 be79ebb6 bfda2fa9 beafab12 bf65d059 be4752ae bf8df382 bfa52882 bf8bdfbd bf4740f7 bfb45524 bff95605 bfb7dfc3 80000000 bff14041 80000000 bfa42957 bfe9e234 be356a2f 80000000 bfd2ebdf 80000000 bfd4fa85 bff55a60 bf4e00fd bf7e6c2c 80000000 80000000 be0f452e 80000000 80000000 bfc35d86 bf09108b bfd6466f bd8a68a6 bdc93d17 bf88ddae bf0fd352 bf9c29a2 80000000 80000000 80000000 bfd51fe6 80000000 bf1401db 80000000 80000000 beb68a50
out float32 - : 80000000
case float32/nan-among-64
tol 0
in x float32 64 : bf765fbf 80000000 00000000 bf825c7d 00000000 3feba74c bf52a7ec 00000000 bf5f3581 3f1d784a 80000000 bfc51fee 80000000 00000000 00000000 bf0e4b35 3ced2a70 3e79ebb6 bfda2fa9 3eafab12 3f65d059 3e4752ae bf8df382 3fa52882 bf8bdfbd 3f4740f7 3fb45524 bff95605 3fb7dfc3 00000000 bff14041 7fc00000 bfa42957 bfe9e234 3e356a2f 80000000 3fd2ebdf 00000000 bfd4fa85 3ff55a60 3f4e00fd bf7e6c2c 00000000 00000000 be0f452e 80000000 80000000 bfc35d86 3f09108b bfd6466f bd8a68a6 3dc93d17 bf88ddae 3f0fd352 bf9c29a2 00000000 80000000 80000000 3fd51fe6 00000000 bf1401db 00000000 00000000 3eb68a50
out float32 - : 7fc00000
case float32/zeros-among-200
tol 0
in x float32 200 : bff6c8fd bf71e51c 80000000 bf2b8e19 bfa23702 80000000 bffcffc9 80000000 bfb78073 80000000 80000000 bfc8e383 beb7167b 80000000 80000000 bf8c014d bf9cd96f 80000000 bf66263b bfdef3fb bf93691c bf0f7feb bf31d993 80000000 80000000 bfd4895a bee93ef4 bf1be441 bfea5b33 80000000 bfab81f2 80000000 80000000 bffb38ed be9fa843 80000000 bfde7f2c 80000000 bfbaa52c bfae747c bf3c07bc 80000000 80000000 bfafc880 bf05ee01 80000000 bea9d26d be1f9b27 80000000 bf940e1f be6e6423 80000000 bf33e99a bf053283 80000000 80000000 80000000 bfaf16ae bfe1349c bf35ba5c 80000000 bfdb5c9c 80000000 80000000 bf67a13d 80000000 bfc4cb60 80000000 bcb79b12 bf8fb96f 80000000 bfdb1821 be5879de bffa5e9c bfd9d4d3 bf037207 bff1170e bfe3b03d 80000000 bf0cb385 bfc2cea1 80000000 bf38f109 bf8c361a 80000000 bfba0992 80000000 bfc2c633 bf1e052d 80000000 bca6d93a bfe19c00 be501914 80000000 80000000 bfd6806b bf507652 bf3b64e5 80000000 80000000 80000000 80000000 80000000 bf80ac85 be19f5aa bd2fd067 bf856973 bf14ceaf bff0b845 bfd8eabb 80000000 80000000 80000000 bf5b2a4c beb715fb 80000000 bfe536e9 bf81d360 bfb6b73d 80000000 80000000 bf194fba 80000000 bf43aa8b bfdd4738 80000000 80000000 bffbeee1 80000000 bf26616d bf7b1507 bd5ffdb5 bff4450c bf990fcf bf6cafd3 bf952c32 bfa77208 befb18ad bf38b3a8 80000000 bf1e54db 80000000 bf03da62 bfe0b1df bdef6adf bfd98a70 80000000 be8871e7 bfd4db58 80000000 bfd701a0 bf6c95df bf270470 bece039a bfe33812 bf4e7654 bfa9d66d bf411964 bf749f2f 80000000 be4d96aa bf1bf41d bb81cfa9 bf6dcb54 bfb11510 bf8c6366 bf459b5c be52e786 80000000 bfb34316 bf3768a2 80000000 befbb897 80000000 bf9202df bf41ecae 80000000 80000000 80000000 bfdf9a38 bf8dea8f bf01ac9c bf6c5f6f bfe7589b bf9b5b31 bfa31a23 bffe0c96 80000000 bfb21a42 80000000 bfafa7df be87bff4 bfa8b21a bf73dfa5 bfb90d65 80000000 80000000 bcad01af bf5929d4 80000000
out float32 - : 80000000
case float32/nan-among-200
tol 0
in x float32 200 : bff6c8fd bf71e51c 00000000 bf2b8e19 bfa23702 00000000 bffcffc9 00000000 3fb78073 00000000 00000000 3fc8e383 beb7167b 80000000 00000000 bf8c014d 3f9cd96f 80000000 3f66263b bfdef3fb 3f93691c 3f0f7feb 3f31d993 00000000 00000000 bfd4895a bee93ef4 bf1be441 bfea5b33 00000000 3fab81f2 00000000 80000000 3ffb38ed 3e9fa843 00000000 bfde7f2c 00000000 3fbaa52c bfae747c 3f3c07bc 80000000 80000000 3fafc880 3f05ee01 00000000 3ea9d26d be1f9b27 80000000 3f940e1f be6e6423 80000000 bf33e99a bf053283 00000000 00000000 00000000 bfaf16ae 3fe1349c bf35ba5c 00000000 bfdb5c9c 80000000 00000000 bf67a13d 00000000 bfc4cb60 00000000 bcb79b12 3f8fb96f 80000000 3fdb1821 3e5879de bffa5e9c 3fd9d4d3 bf037207 bff1170e 3fe3b03d 80000000 bf0cb385 3fc2cea1 00000000 3f38f109 bf8c361a 00000000 3fba0992 00000000 3fc2c633 3f1e052d 80000000 3ca6d93a bfe19c00 3e501914 00000000 80000000 3fd6806b bf507652 3f3b64e5 00000000 00000000 00000000 00000000 00000000 bf80ac85 be19f5aa bd2fd067 bf856973 3f14ceaf 3ff0b845 bfd8eabb 00000000 00000000 00000000 3f5b2a4c beb715fb 80000000 bfe536e9 bf81d360 3fb6b73d 00000000 00000000 bf194fba 80000000 3f43aa8b 3fdd4738 80000000 00000000 3ffbeee1 00000000 bf26616d 3f7b1507 bd5ffdb5 bff4450c 3f990fcf bf6cafd3 3f952c32 3fa77208 3efb18ad bf38b3a8 80000000 3f1e54db 80000000 3f03da62 bfe0b1df 3def6adf 3fd98a70 00000000 3e8871e7 3fd4db58 00000000 bfd701a0 3f6c95df bf270470 bece039a bfe33812 bf4e7654 3fa9d66d 3f411964 bf749f2f 80000000 be4d96aa bf1bf41d bb81cfa9 3f6dcb54 3fb11510 bf8c6366 3f459b5c 3e52e786 80000000 3fb34316 bf3768a2 80000000 3efbb897 80000000 7fc00000 bf41ecae 80000000 00000000 80000000 3fdf9a38 bf8dea8f 3f01ac9c bf6c5f6f 3fe7589b 3f9b5b31 3fa31a23 bffe0c96 00000000 3fb21a42 00000000 bfafa7df be87bff4 3fa8b21a 3f73dfa5 3fb90d65 00000000 00000000 3cad01af bf5929d4 00000000
out float32 - : 7fc00000
case float64/zeros-among-3
tol 0
in x float64 3 : 8000000000000000 8000000000000000 bffc7e19f181a650
out float64 - : 8000000000000000
case float64/nan-among-3
tol 0
in x float64 3 : 7ff8000000000000 8000000000000000 3ffc7e19f181a650
out float64 - : 7ff8000000000000
case float64/zeros-among-8
tol 0
in x float64 8 : bfef62c6194286b4 bff1aece8ce0af2c bff8cc08b35c1556 8000000000000000 8000000000000000 bfda7c2669befe70 8000000000000000 bff472ead71ebd34
out float64 - : 8000000000000000
case float64/nan-among-8
tol 0
in x float64 8 : bfef62c6194286b4 bff1aece8ce0af2c 7ff8000000000000 8000000000000000 0000000000000000 3fda7c2669befe70 0000000000000000 3ff472ead71ebd34
out float64 - : 7ff8000000000000
case float64/zeros-among-17
tol 0
in x float64 17 : 8000000000000000 8000000000000000 8000000000000000 bff98c2a72748400 bfc465b7ffa4a970 8000000000000000 8000000000000000 bfe752f0bd2eddac bff6286516019570 8000000000000000 bff866b070809b2c bffc02afa35f79c6 bfdb2fa72fe7ff70 bff671e565ec6ecc bfd31f961a8c10e0 bff10cc071a7998c bff50ab8b33cb044
out float64 - : 8000000000000000
case float64/nan-among-17
tol 0
in x float64 17 : 0000000000000000 8000000000000000 8000000000000000 bff98c2a72748400 bfc465b7ffa4a970 0000000000000000 0000000000000000 3fe752f0bd2eddac bff6286516019570 0000000000000000 3ff866b070809b2c 3ffc02afa35f79c6 3fdb2fa72fe7ff70 bff671e565ec6ecc 7ff8000000000000 3ff10cc071a7998c 3ff50ab8b33cb044
out float64 - : 7ff8000000000000
case float64/zeros-among-64
tol 0
in x float64 64 : 8000000000000000 bfdf5ca21e541bd0 8000000000000000 bffbdfda6237ff74 8000000000000000 8000000000000000 bff2fb7aa2c14304 bfe0847e438fe43c 8000000000000000 8000000000000000 bfe765ad86f0eebc 8000000000000000 bff4faed15958970 bff59379060a96c4 bfefbb376b9ed694 bfe0b7540fd7ae3c 8000000000000000 bff0c38940c8c4ba 8000000000000000 bff038bf97c55e86 bfe987fe988f4394 bff8dbfce558ae92 bfee3d041fbe5d54 bff75a0a69367244 bffd987385a8dda2 8000000000000000 8000000000000000 8000000000000000 bfc92d4d271b4b30 8000000000000000 8000000000000000 bff14210dee7f1b2 bff1e3ce32fc38c6 bff4c65bbf6d6098 bfde809019f965b8 bff757ef5b66b8d4 bffeaf83c54dd312 8000000000000000 8000000000000000 bff084e5805b5384 bffcbfe3636b5a1a bfea19db865560b4 8000000000000000 bfeddad6f4b48258 bfea44c55c200830 bff0a520c71c2d44 8000000000000000 8000000000000000 bfb136f5e55e7160 bffa113ca1478040 bfff5c026dddcd86 bff07c320aeae352 bff8462a4d6c8d2a 8000000000000000 bff04fea774e05de bfc977ce5a95c6a0 bfff62e929d40362 8000000000000000 bfead5e0b99b0840 8000000000000000 bfddb61f3b7bae58 bffdfc76c023dcbe bfdcdef584ec7878 bff2d6f81ebf8124
out float64 - : 8000000000000000
case float64/nan-among-64
tol 0
in x float64 64 : 0000000000000000 bfdf5ca21e541bd0 0000000000000000 3ffbdfda6237ff74 8000000000000000 0000000000000000 bff2fb7aa2c14304 bfe0847e438fe43c 8000000000000000 0000000000000000 bfe765ad86f0eebc 0000000000000000 bff4faed15958970 bff59379060a96c4 bfefbb376b9ed694 3fe0b7540fd7ae3c 8000000000000000 3ff0c38940c8c4ba 8000000000000000 3ff038bf97c55e86 3fe987fe988f4394 3ff8dbfce558ae92 3fee3d041fbe5d54 7ff8000000000000 3ffd987385a8dda2 8000000000000000 8000000000000000 0000000000000000 3fc92d4d271b4b30 0000000000000000 0000000000000000 3ff14210dee7f1b2 3ff1e3ce32fc38c6 bff4c65bbf6d6098 3fde809019f965b8 3ff757ef5b66b8d4 3ffeaf83c54dd312 0000000000000000 0000000000000000 3ff084e5805b5384 bffcbfe3636b5a1a bfea19db865560b4 0000000000000000 3feddad6f4b48258 bfea44c55c200830 bff0a520c71c2d44 8000000000000000 0000000000000000 bfb136f5e55e7160 bffa113ca1478040 bfff5c026dddcd86 bff07c320aeae352 3ff8462a4d6c8d2a 0000000000000000 bff04fea774e05de bfc977ce5a95c6a0 3fff62e929d40362 0000000000000000 3fead5e0b99b0840 8000000000000000 3fddb61f3b7bae58 bffdfc76c023dcbe 3fdcdef584ec7878 3ff2d6f81ebf8124
out float64 - : 7ff8000000000000
case float64/zeros-among-200
tol 0
in x float64 200 : bfe61a18cc6475fc bffb7ed4319a8174 8000000000000000 8000000000000000 bff2bdaf6e7f2bf2 bff242f51f54f458 bffaac3281993d22 bfb3895387cee540 bffcdd6cf1b39f6c bfcd825095d3bdd0 8000000000000000 8000000000000000 bffc879252cf728e 8000000000000000 bff2ab48a15ae0ae bffc4ed7dd4fabc2 bfffa005258b94e4 8000000000000000 8000000000000000 bffd5568b053f9f0 bffcfd527e4e0e4e bff861d20f69a93a bfd2899f9d1c48c0 bff0d564a657696a bfe49680d84b457c bfb04b9cbd493820 bfea44efe06d8134 8000000000000000 bfe4e6db67cc570c bff3dfbeb2e1b8c0 bff988a3f1925c80 8000000000000000 bfe5c4d5908e6f80 bff4462f96009e80 bfe6c7cb22abeac8 bff022053a05855e bfec67e4dd9ccc54 bff91dd2c49225fc bfe6650f7e76e208 8000000000000000 bfe0b794d6797bc8 bfd74a77c3779960 bff75b7014ab4d5e bfb7f232edbe0180 8000000000000000 bfe6a46fc927a474 8000000000000000 8000000000000000 bfb9f5111d02a760 bffe7abd4c3a8f2a 8000000000000000 bfd4ba0e71ac27b8 bfdbb55b188e0498 bfff087530622942 8000000000000000 bfb037d81f145660 8000000000000000 8000000000000000 8000000000000000 bff4a1bc1cc48bee bff5f89e55c89984 8000000000000000 bf97f961f6c53700 bfcf78c426ab5ee0 8000000000000000 8000000000000000 bfe848afc1f62edc bfd14758992b6430 bffd729947ec72cc bfda49af600a2d90 8000000000000000 bffbbccafb6c66a8 8000000000000000 bfdd0af27a016b70 8000000000000000 8000000000000000 bfe3971e81f1267c bfdf51d3fd597020 bfea31c6b8b80664 bfc8a98110a145e0 bfbcbb45d3ea19e0 bfe5d54193d00328 bff2674d3204d73e bff7a1ca00dcd7da 8000000000000000 bffb301d80b812a8 bff1541bdbf98bb2 bff559d00ac47abc bf7a7e338c3c8000 bffb2a090b6fa6c0 bfebf14f80cb4cf0 8000000000000000 8000000000000000 8000000000000000 bffaaba632ad75a0 bfd48e7d3e9b9f28 8000000000000000 bfc1131e94f49610 bf7b7ad2c218ae00 bfe4aa1acc30760c bff64cbe12d5ab50 bfc9027d8bb747b0 bfff4e8baddba66c 8000000000000000 bff2491801427ebe bfd56d705b3cb4d8 bfe7dd10987177d0 bf99808d27b10a80 bf78179b9c580400 bff6a02a36fa8630 bfdfbf99b6c16398 bff9c51de7e8b204 8000000000000000 bffa5cd22745be4c bfda460a14ba9508 8000000000000000 bfecc3ff6d2c9ae8 bfe3a8ae53c48330 bfe6548c1eeb8290 8000000000000000 8000000000000000 8000000000000000 bfffcd5a81808ae6 8000000000000000 bff1a4814c5ca334 bfc9c64f69d89a90 bfd52fe6d344bbb8 bfe66b5a477669d0 bffafc237ef6daba 8000000000000000 bfda893673dda4f0 8000000000000000 bfe9149eef720f18 8000000000000000 bfe7cf0cf56a3ee0 bfecf9507688a6a0 bff365d2678cf56e 8000000000000000 bfff39c5ec4a8816 bfb328194255aae0 bff5b231cc1971f0 8000000000000000 8000000000000000 bff56929aaff78d0 8000000000000000 bfc6f81f3f796380 bfe4e17b29a770c8 8000000000000000 bfda57a72a85dde0 bfe085636471773c 8000000000000000 bff3b6906cb10224 bfddda9acf6290c8 bfdec050512960b0 8000000000000000 8000000000000000 bfb2a171b36431a0 bfdbd6a5f13b8a90 bff973ac8cba03a0 bfe5f128cd068ab4 8000000000000000 bfa83e01787e0f80 8000000000000000 bff3a5cb57cf4a0e 8000000000000000 bfd47ac1e67be468 bffea2508f2245c8 8000000000000000 8000000000000000 bffd9dc6606fdeda 8000000000000000 8000000000000000 bff4e726aa5e10c8 bff5e4adba257ccc bffd8dad97ebb194 8000000000000000 bff5a5f57c305e24 bfece2e5837bf9c8 8000000000000000 8000000000000000 8000000000000000 8000000000000000 8000000000000000 bfd351043cb6df10 bfd502a0452cb4f0 8000000000000000 bf7e70fcdea1aa00 bffab0429511adf4 bff0b1bab46d1e40 bff3e577bc48d356 8000000000000000 bff15c60ea17243e 8000000000000000 bfebcd88b5f58d44 8000000000000000 bff06398dc8d397e 8000000000000000 bff90e592bd8041a 8000000000000000 8000000000000000
out float64 - : 8000000000000000
case float64/nan-among-200
tol 0
in x float64 200 : 3fe61a18cc6475fc 3ffb7ed4319a8174 8000000000000000 0000000000000000 bff2bdaf6e7f2bf2 bff242f51f54f458 bffaac3281993d22 bfb3895387cee540 3ffcdd6cf1b39f6c 3fcd825095d3bdd0 8000000000000000 8000000000000000 3ffc879252cf728e 0000000000000000 bff2ab48a15ae0ae 3ffc4ed7dd4fabc2 3fffa005258b94e4 8000000000000000 8000000000000000 3ffd5568b053f9f0 bffcfd527e4e0e4e 3ff861d20f69a93a bfd2899f9d1c48c0 3ff0d564a657696a 3fe49680d84b457c bfb04b9cbd493820 3fea44efe06d8134 0000000000000000 3fe4e6db67cc570c 3ff3dfbeb2e1b8c0 3ff988a3f1925c80 8000000000000000 3fe5c4d5908e6f80 3ff4462f96009e80 bfe6c7cb22abeac8 3ff022053a05855e bfec67e4dd9ccc54 bff91dd2c49225fc bfe6650f7e76e208 8000000000000000 bfe0b794d6797bc8 3fd74a77c3779960 3ff75b7014ab4d5e 3fb7f232edbe0180 0000000000000000 3fe6a46fc927a474 8000000000000000 0000000000000000 3fb9f5111d02a760 3ffe7abd4c3a8f2a 8000000000000000 3fd4ba0e71ac27b8 3fdbb55b188e0498 3fff087530622942 0000000000000000 bfb037d81f145660 8000000000000000 0000000000000000 0000000000000000 bff4a1bc1cc48bee bff5f89e55c89984 0000000000000000 3f97f961f6c53700 3fcf78c426ab5ee0 0000000000000000 0000000000000000 bfe848afc1f62edc bfd14758992b6430 bffd729947ec72cc 3fda49af600a2d90 0000000000000000 bffbbccafb6c66a8 0000000000000000 3fdd0af27a016b70 8000000000000000 8000000000000000 3fe3971e81f1267c 3fdf51d3fd597020 3fea31c6b8b80664 3fc8a98110a145e0 bfbcbb45d3ea19e0 bfe5d54193d00328 3ff2674d3204d73e bff7a1ca00dcd7da 0000000000000000 bffb301d80b812a8 3ff1541bdbf98bb2 bff559d00ac47abc 3f7a7e338c3c8000 3ffb2a090b6fa6c0 bfebf14f80cb4cf0 8000000000000000 0000000000000000 0000000000000000 3ffaaba632ad75a0 3fd48e7d3e9b9f28 8000000000000000 bfc1131e94f49610 bf7b7ad2c218ae00 bfe4aa1acc30760c bff64cbe12d5ab50 3fc9027d8bb747b0 bfff4e8baddba66c 8000000000000000 bff2491801427ebe bfd56d705b3cb4d8 bfe7dd10987177d0 3f99808d27b10a80 3f78179b9c580400 bff6a02a36fa8630 3fdfbf99b6c16398 bff9c51de7e8b204 0000000000000000 3ffa5cd22745be4c 3fda460a14ba9508 0000000000000000 bfecc3ff6d2c9ae8 3fe3a8ae53c48330 bfe6548c1eeb8290 0000000000000000 0000000000000000 0000000000000000 3fffcd5a81808ae6 0000000000000000 bff1a4814c5ca334 3fc9c64f69d89a90 3fd52fe6d344bbb8 3fe66b5a477669d0 bffafc237ef6daba 8000000000000000 bfda893673dda4f0 0000000000000000 3fe9149eef720f18 0000000000000000 3fe7cf0cf56a3ee0 3fecf9507688a6a0 3ff365d2678cf56e 0000000000000000 bfff39c5ec4a8816 bfb328194255aae0 3ff5b231cc1971f0 0000000000000000 8000000000000000 bff56929aaff78d0 0000000000000000 bfc6f81f3f796380 bfe4e17b29a770c8 0000000000000000 3fda57a72a85dde0 bfe085636471773c 7ff8000000000000 3ff3b6906cb10224 bfddda9acf6290c8 bfdec050512960b0 0000000000000000 8000000000000000 3fb2a171b36431a0 3fdbd6a5f13b8a90 bff973ac8cba03a0 3fe5f128cd068ab4 0000000000000000 3fa83e01787e0f80 0000000000000000 bff3a5cb57cf4a0e 0000000000000000 3fd47ac1e67be468 bffea2508f2245c8 0000000000000000 8000000000000000 3ffd9dc6606fdeda 0000000000000000 0000000000000000 3ff4e726aa5e10c8 bff5e4adba257ccc 3ffd8dad97ebb194 8000000000000000 3ff5a5f57c305e24 bfece2e5837bf9c8 8000000000000000 0000000000000000 8000000000000000 0000000000000000 0000000000000000 3fd351043cb6df10 bfd502a0452cb4f0 0000000000000000 bf7e70fcdea1aa00 bffab0429511adf4 3ff0b1bab46d1e40 bff3e577bc48d356 0000000000000000 3ff15c60ea17243e 0000000000000000 bfebcd88b5f58d44 0000000000000000 bff06398dc8d397e 8000000000000000 3ff90e592bd8041a 8000000000000000 0000000000000000
out float64 - : 7ff8000000000000
"""
