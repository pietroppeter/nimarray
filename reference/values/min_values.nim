## NumPy's values for `min`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const minCases* = """
nimarray-reference 1
numpy 2.5.5
function min
case bool/n1
tol 0
in x bool 1 : 1
out bool - : 1
case bool/n2
tol 0
in x bool 2 : 1 0
out bool - : 0
case bool/n9
tol 0
in x bool 9 : 1 0 0 1 0 0 0 1 1
out bool - : 0
case bool/special
tol 0
in x bool 6 : 1 0 0 1 1 0
out bool - : 0
case bool/3x4-all
tol 0
in x bool 3,4 : 1 1 1 1 0 0 1 1 0 1 0 1
arg axis none
out bool - : 0
case bool/3x4-axis0
tol 0
in x bool 3,4 : 1 1 1 1 0 0 1 1 0 1 0 1
arg axis int 0
out bool 4 : 0 0 0 1
case bool/3x4-axis1
tol 0
in x bool 3,4 : 1 1 1 1 0 0 1 1 0 1 0 1
arg axis int 1
out bool 3 : 1 0 0
case bool/3x4-axis-1
tol 0
in x bool 3,4 : 1 1 1 1 0 0 1 1 0 1 0 1
arg axis int -1
out bool 3 : 1 0 0
case bool/3x4-axis-2
tol 0
in x bool 3,4 : 1 1 1 1 0 0 1 1 0 1 0 1
arg axis int -2
out bool 4 : 0 0 0 1
case bool/3x4-axes0+1
tol 0
in x bool 3,4 : 1 1 1 1 0 0 1 1 0 1 0 1
arg axis ints 0,1
out bool - : 0
case bool/3x4-axes1+0
tol 0
in x bool 3,4 : 1 1 1 1 0 0 1 1 0 1 0 1
arg axis ints 1,0
out bool - : 0
case bool/2x3x4-all
tol 0
in x bool 2,3,4 : 1 1 0 0 1 1 0 1 1 0 0 1 1 0 1 1 1 1 0 0 1 1 1 1
arg axis none
out bool - : 0
case bool/2x3x4-axis0
tol 0
in x bool 2,3,4 : 1 1 0 0 1 1 0 1 1 0 0 1 1 0 1 1 1 1 0 0 1 1 1 1
arg axis int 0
out bool 3,4 : 1 0 0 0 1 1 0 0 1 0 0 1
case bool/2x3x4-axis1
tol 0
in x bool 2,3,4 : 1 1 0 0 1 1 0 1 1 0 0 1 1 0 1 1 1 1 0 0 1 1 1 1
arg axis int 1
out bool 2,4 : 1 0 0 0 1 0 0 0
case bool/2x3x4-axis2
tol 0
in x bool 2,3,4 : 1 1 0 0 1 1 0 1 1 0 0 1 1 0 1 1 1 1 0 0 1 1 1 1
arg axis int 2
out bool 2,3 : 0 0 0 0 0 1
case bool/2x3x4-axes0+2
tol 0
in x bool 2,3,4 : 1 1 0 0 1 1 0 1 1 0 0 1 1 0 1 1 1 1 0 0 1 1 1 1
arg axis ints 0,2
out bool 3 : 0 0 0
case bool/2x3x4-axes1+2
tol 0
in x bool 2,3,4 : 1 1 0 0 1 1 0 1 1 0 0 1 1 0 1 1 1 1 0 0 1 1 1 1
arg axis ints 1,2
out bool 2 : 0 0
case bool/2x3x4-axes0+1
tol 0
in x bool 2,3,4 : 1 1 0 0 1 1 0 1 1 0 0 1 1 0 1 1 1 1 0 0 1 1 1 1
arg axis ints 0,1
out bool 4 : 1 0 0 0
case bool/2x3x4-axes0+1+2
tol 0
in x bool 2,3,4 : 1 1 0 0 1 1 0 1 1 0 0 1 1 0 1 1 1 1 0 0 1 1 1 1
arg axis ints 0,1,2
out bool - : 0
case bool/2x3x4-axes
tol 0
in x bool 2,3,4 : 1 1 0 0 1 1 0 1 1 0 0 1 1 0 1 1 1 1 0 0 1 1 1 1
arg axis ints -
out bool 2,3,4 : 1 1 0 0 1 1 0 1 1 0 0 1 1 0 1 1 1 1 0 0 1 1 1 1
case bool/2x3x4-axis1-keepdims
tol 0
in x bool 2,3,4 : 1 1 0 0 1 1 0 1 1 0 0 1 1 0 1 1 1 1 0 0 1 1 1 1
arg axis int 1
arg keepdims bool 1
out bool 2,1,4 : 1 0 0 0 1 0 0 0
case bool/2x3x4-all-keepdims
tol 0
in x bool 2,3,4 : 1 1 0 0 1 1 0 1 1 0 0 1 1 0 1 1 1 1 0 0 1 1 1 1
arg keepdims bool 1
out bool 1,1,1 : 0
case bool/2x3x4-axes-keepdims
tol 0
in x bool 2,3,4 : 1 1 0 0 1 1 0 1 1 0 0 1 1 0 1 1 1 1 0 0 1 1 1 1
arg axis ints 0,2
arg keepdims bool 1
out bool 1,3,1 : 0 0 0
case bool/3x1-all
tol 0
in x bool 3,1 : 1 1 1
arg axis none
out bool - : 1
case bool/3x1-axis0
tol 0
in x bool 3,1 : 1 1 1
arg axis int 0
out bool 1 : 1
case bool/3x1-axis1
tol 0
in x bool 3,1 : 1 1 1
arg axis int 1
out bool 3 : 1 1 1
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
out int8 - : -128
case int8/n9
tol 0
in x int8 9 : 127 -128 -83 14 8 78 98 -79 -97
out int8 - : -128
case int8/special
tol 0
in x int8 12 : 3 0 127 1 3 -128 0 2 127 1 2 3
out int8 - : -128
case int8/3x4-all
tol 0
in x int8 3,4 : 127 -128 -23 17 69 -12 -34 -47 -39 -20 -4 -35
arg axis none
out int8 - : -128
case int8/3x4-axis0
tol 0
in x int8 3,4 : 127 -128 -23 17 69 -12 -34 -47 -39 -20 -4 -35
arg axis int 0
out int8 4 : -39 -128 -34 -47
case int8/3x4-axis1
tol 0
in x int8 3,4 : 127 -128 -23 17 69 -12 -34 -47 -39 -20 -4 -35
arg axis int 1
out int8 3 : -128 -47 -39
case int8/3x4-axis-1
tol 0
in x int8 3,4 : 127 -128 -23 17 69 -12 -34 -47 -39 -20 -4 -35
arg axis int -1
out int8 3 : -128 -47 -39
case int8/3x4-axis-2
tol 0
in x int8 3,4 : 127 -128 -23 17 69 -12 -34 -47 -39 -20 -4 -35
arg axis int -2
out int8 4 : -39 -128 -34 -47
case int8/3x4-axes0+1
tol 0
in x int8 3,4 : 127 -128 -23 17 69 -12 -34 -47 -39 -20 -4 -35
arg axis ints 0,1
out int8 - : -128
case int8/3x4-axes1+0
tol 0
in x int8 3,4 : 127 -128 -23 17 69 -12 -34 -47 -39 -20 -4 -35
arg axis ints 1,0
out int8 - : -128
case int8/2x3x4-all
tol 0
in x int8 2,3,4 : 127 -128 51 -93 -56 75 -55 95 69 36 -66 72 21 84 31 -86 -92 -8 95 73 -61 98 75 -4
arg axis none
out int8 - : -128
case int8/2x3x4-axis0
tol 0
in x int8 2,3,4 : 127 -128 51 -93 -56 75 -55 95 69 36 -66 72 21 84 31 -86 -92 -8 95 73 -61 98 75 -4
arg axis int 0
out int8 3,4 : 21 -128 31 -93 -92 -8 -55 73 -61 36 -66 -4
case int8/2x3x4-axis1
tol 0
in x int8 2,3,4 : 127 -128 51 -93 -56 75 -55 95 69 36 -66 72 21 84 31 -86 -92 -8 95 73 -61 98 75 -4
arg axis int 1
out int8 2,4 : -56 -128 -66 -93 -92 -8 31 -86
case int8/2x3x4-axis2
tol 0
in x int8 2,3,4 : 127 -128 51 -93 -56 75 -55 95 69 36 -66 72 21 84 31 -86 -92 -8 95 73 -61 98 75 -4
arg axis int 2
out int8 2,3 : -128 -56 -66 -86 -92 -61
case int8/2x3x4-axes0+2
tol 0
in x int8 2,3,4 : 127 -128 51 -93 -56 75 -55 95 69 36 -66 72 21 84 31 -86 -92 -8 95 73 -61 98 75 -4
arg axis ints 0,2
out int8 3 : -128 -92 -66
case int8/2x3x4-axes1+2
tol 0
in x int8 2,3,4 : 127 -128 51 -93 -56 75 -55 95 69 36 -66 72 21 84 31 -86 -92 -8 95 73 -61 98 75 -4
arg axis ints 1,2
out int8 2 : -128 -92
case int8/2x3x4-axes0+1
tol 0
in x int8 2,3,4 : 127 -128 51 -93 -56 75 -55 95 69 36 -66 72 21 84 31 -86 -92 -8 95 73 -61 98 75 -4
arg axis ints 0,1
out int8 4 : -92 -128 -66 -93
case int8/2x3x4-axes0+1+2
tol 0
in x int8 2,3,4 : 127 -128 51 -93 -56 75 -55 95 69 36 -66 72 21 84 31 -86 -92 -8 95 73 -61 98 75 -4
arg axis ints 0,1,2
out int8 - : -128
case int8/2x3x4-axes
tol 0
in x int8 2,3,4 : 127 -128 51 -93 -56 75 -55 95 69 36 -66 72 21 84 31 -86 -92 -8 95 73 -61 98 75 -4
arg axis ints -
out int8 2,3,4 : 127 -128 51 -93 -56 75 -55 95 69 36 -66 72 21 84 31 -86 -92 -8 95 73 -61 98 75 -4
case int8/2x3x4-axis1-keepdims
tol 0
in x int8 2,3,4 : 127 -128 51 -93 -56 75 -55 95 69 36 -66 72 21 84 31 -86 -92 -8 95 73 -61 98 75 -4
arg axis int 1
arg keepdims bool 1
out int8 2,1,4 : -56 -128 -66 -93 -92 -8 31 -86
case int8/2x3x4-all-keepdims
tol 0
in x int8 2,3,4 : 127 -128 51 -93 -56 75 -55 95 69 36 -66 72 21 84 31 -86 -92 -8 95 73 -61 98 75 -4
arg keepdims bool 1
out int8 1,1,1 : -128
case int8/2x3x4-axes-keepdims
tol 0
in x int8 2,3,4 : 127 -128 51 -93 -56 75 -55 95 69 36 -66 72 21 84 31 -86 -92 -8 95 73 -61 98 75 -4
arg axis ints 0,2
arg keepdims bool 1
out int8 1,3,1 : -128 -92 -66
case int8/3x1-all
tol 0
in x int8 3,1 : 127 -128 -37
arg axis none
out int8 - : -128
case int8/3x1-axis0
tol 0
in x int8 3,1 : 127 -128 -37
arg axis int 0
out int8 1 : -128
case int8/3x1-axis1
tol 0
in x int8 3,1 : 127 -128 -37
arg axis int 1
out int8 3 : 127 -128 -37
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
out int16 - : -32768
case int16/n9
tol 0
in x int16 9 : 32767 -32768 -36 68 -74 7 -14 -72 -40
out int16 - : -32768
case int16/special
tol 0
in x int16 12 : 3 0 32767 1 3 -32768 0 2 32767 1 2 3
out int16 - : -32768
case int16/3x4-all
tol 0
in x int16 3,4 : 32767 -32768 -37 -33 -25 96 13 58 -40 89 -84 3
arg axis none
out int16 - : -32768
case int16/3x4-axis0
tol 0
in x int16 3,4 : 32767 -32768 -37 -33 -25 96 13 58 -40 89 -84 3
arg axis int 0
out int16 4 : -40 -32768 -84 -33
case int16/3x4-axis1
tol 0
in x int16 3,4 : 32767 -32768 -37 -33 -25 96 13 58 -40 89 -84 3
arg axis int 1
out int16 3 : -32768 -25 -84
case int16/3x4-axis-1
tol 0
in x int16 3,4 : 32767 -32768 -37 -33 -25 96 13 58 -40 89 -84 3
arg axis int -1
out int16 3 : -32768 -25 -84
case int16/3x4-axis-2
tol 0
in x int16 3,4 : 32767 -32768 -37 -33 -25 96 13 58 -40 89 -84 3
arg axis int -2
out int16 4 : -40 -32768 -84 -33
case int16/3x4-axes0+1
tol 0
in x int16 3,4 : 32767 -32768 -37 -33 -25 96 13 58 -40 89 -84 3
arg axis ints 0,1
out int16 - : -32768
case int16/3x4-axes1+0
tol 0
in x int16 3,4 : 32767 -32768 -37 -33 -25 96 13 58 -40 89 -84 3
arg axis ints 1,0
out int16 - : -32768
case int16/2x3x4-all
tol 0
in x int16 2,3,4 : 32767 -32768 5 33 41 7 -17 11 93 67 -11 -54 3 45 40 87 60 -10 85 41 -47 71 70 80
arg axis none
out int16 - : -32768
case int16/2x3x4-axis0
tol 0
in x int16 2,3,4 : 32767 -32768 5 33 41 7 -17 11 93 67 -11 -54 3 45 40 87 60 -10 85 41 -47 71 70 80
arg axis int 0
out int16 3,4 : 3 -32768 5 33 41 -10 -17 11 -47 67 -11 -54
case int16/2x3x4-axis1
tol 0
in x int16 2,3,4 : 32767 -32768 5 33 41 7 -17 11 93 67 -11 -54 3 45 40 87 60 -10 85 41 -47 71 70 80
arg axis int 1
out int16 2,4 : 41 -32768 -17 -54 -47 -10 40 41
case int16/2x3x4-axis2
tol 0
in x int16 2,3,4 : 32767 -32768 5 33 41 7 -17 11 93 67 -11 -54 3 45 40 87 60 -10 85 41 -47 71 70 80
arg axis int 2
out int16 2,3 : -32768 -17 -54 3 -10 -47
case int16/2x3x4-axes0+2
tol 0
in x int16 2,3,4 : 32767 -32768 5 33 41 7 -17 11 93 67 -11 -54 3 45 40 87 60 -10 85 41 -47 71 70 80
arg axis ints 0,2
out int16 3 : -32768 -17 -54
case int16/2x3x4-axes1+2
tol 0
in x int16 2,3,4 : 32767 -32768 5 33 41 7 -17 11 93 67 -11 -54 3 45 40 87 60 -10 85 41 -47 71 70 80
arg axis ints 1,2
out int16 2 : -32768 -47
case int16/2x3x4-axes0+1
tol 0
in x int16 2,3,4 : 32767 -32768 5 33 41 7 -17 11 93 67 -11 -54 3 45 40 87 60 -10 85 41 -47 71 70 80
arg axis ints 0,1
out int16 4 : -47 -32768 -17 -54
case int16/2x3x4-axes0+1+2
tol 0
in x int16 2,3,4 : 32767 -32768 5 33 41 7 -17 11 93 67 -11 -54 3 45 40 87 60 -10 85 41 -47 71 70 80
arg axis ints 0,1,2
out int16 - : -32768
case int16/2x3x4-axes
tol 0
in x int16 2,3,4 : 32767 -32768 5 33 41 7 -17 11 93 67 -11 -54 3 45 40 87 60 -10 85 41 -47 71 70 80
arg axis ints -
out int16 2,3,4 : 32767 -32768 5 33 41 7 -17 11 93 67 -11 -54 3 45 40 87 60 -10 85 41 -47 71 70 80
case int16/2x3x4-axis1-keepdims
tol 0
in x int16 2,3,4 : 32767 -32768 5 33 41 7 -17 11 93 67 -11 -54 3 45 40 87 60 -10 85 41 -47 71 70 80
arg axis int 1
arg keepdims bool 1
out int16 2,1,4 : 41 -32768 -17 -54 -47 -10 40 41
case int16/2x3x4-all-keepdims
tol 0
in x int16 2,3,4 : 32767 -32768 5 33 41 7 -17 11 93 67 -11 -54 3 45 40 87 60 -10 85 41 -47 71 70 80
arg keepdims bool 1
out int16 1,1,1 : -32768
case int16/2x3x4-axes-keepdims
tol 0
in x int16 2,3,4 : 32767 -32768 5 33 41 7 -17 11 93 67 -11 -54 3 45 40 87 60 -10 85 41 -47 71 70 80
arg axis ints 0,2
arg keepdims bool 1
out int16 1,3,1 : -32768 -17 -54
case int16/3x1-all
tol 0
in x int16 3,1 : 32767 -32768 -34
arg axis none
out int16 - : -32768
case int16/3x1-axis0
tol 0
in x int16 3,1 : 32767 -32768 -34
arg axis int 0
out int16 1 : -32768
case int16/3x1-axis1
tol 0
in x int16 3,1 : 32767 -32768 -34
arg axis int 1
out int16 3 : 32767 -32768 -34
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
out int32 - : -2147483648
case int32/n9
tol 0
in x int32 9 : 2147483647 -2147483648 -55 -53 92 59 58 -89 -10
out int32 - : -2147483648
case int32/special
tol 0
in x int32 12 : 3 0 2147483647 1 3 -2147483648 0 2 2147483647 1 2 3
out int32 - : -2147483648
case int32/3x4-all
tol 0
in x int32 3,4 : 2147483647 -2147483648 8 65 -67 66 13 -38 56 -27 -17 -23
arg axis none
out int32 - : -2147483648
case int32/3x4-axis0
tol 0
in x int32 3,4 : 2147483647 -2147483648 8 65 -67 66 13 -38 56 -27 -17 -23
arg axis int 0
out int32 4 : -67 -2147483648 -17 -38
case int32/3x4-axis1
tol 0
in x int32 3,4 : 2147483647 -2147483648 8 65 -67 66 13 -38 56 -27 -17 -23
arg axis int 1
out int32 3 : -2147483648 -67 -27
case int32/3x4-axis-1
tol 0
in x int32 3,4 : 2147483647 -2147483648 8 65 -67 66 13 -38 56 -27 -17 -23
arg axis int -1
out int32 3 : -2147483648 -67 -27
case int32/3x4-axis-2
tol 0
in x int32 3,4 : 2147483647 -2147483648 8 65 -67 66 13 -38 56 -27 -17 -23
arg axis int -2
out int32 4 : -67 -2147483648 -17 -38
case int32/3x4-axes0+1
tol 0
in x int32 3,4 : 2147483647 -2147483648 8 65 -67 66 13 -38 56 -27 -17 -23
arg axis ints 0,1
out int32 - : -2147483648
case int32/3x4-axes1+0
tol 0
in x int32 3,4 : 2147483647 -2147483648 8 65 -67 66 13 -38 56 -27 -17 -23
arg axis ints 1,0
out int32 - : -2147483648
case int32/2x3x4-all
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 34 -66 -81 -26 -9 -72 20 -61 51 -71 57 0 -55 -32 35 12 -28 60 29 32 -95 59
arg axis none
out int32 - : -2147483648
case int32/2x3x4-axis0
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 34 -66 -81 -26 -9 -72 20 -61 51 -71 57 0 -55 -32 35 12 -28 60 29 32 -95 59
arg axis int 0
out int32 3,4 : 57 -2147483648 -55 -66 -81 -26 -28 -72 20 -61 -95 -71
case int32/2x3x4-axis1
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 34 -66 -81 -26 -9 -72 20 -61 51 -71 57 0 -55 -32 35 12 -28 60 29 32 -95 59
arg axis int 1
out int32 2,4 : -81 -2147483648 -9 -72 29 0 -95 -32
case int32/2x3x4-axis2
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 34 -66 -81 -26 -9 -72 20 -61 51 -71 57 0 -55 -32 35 12 -28 60 29 32 -95 59
arg axis int 2
out int32 2,3 : -2147483648 -81 -71 -55 -28 -95
case int32/2x3x4-axes0+2
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 34 -66 -81 -26 -9 -72 20 -61 51 -71 57 0 -55 -32 35 12 -28 60 29 32 -95 59
arg axis ints 0,2
out int32 3 : -2147483648 -81 -95
case int32/2x3x4-axes1+2
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 34 -66 -81 -26 -9 -72 20 -61 51 -71 57 0 -55 -32 35 12 -28 60 29 32 -95 59
arg axis ints 1,2
out int32 2 : -2147483648 -95
case int32/2x3x4-axes0+1
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 34 -66 -81 -26 -9 -72 20 -61 51 -71 57 0 -55 -32 35 12 -28 60 29 32 -95 59
arg axis ints 0,1
out int32 4 : -81 -2147483648 -95 -72
case int32/2x3x4-axes0+1+2
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 34 -66 -81 -26 -9 -72 20 -61 51 -71 57 0 -55 -32 35 12 -28 60 29 32 -95 59
arg axis ints 0,1,2
out int32 - : -2147483648
case int32/2x3x4-axes
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 34 -66 -81 -26 -9 -72 20 -61 51 -71 57 0 -55 -32 35 12 -28 60 29 32 -95 59
arg axis ints -
out int32 2,3,4 : 2147483647 -2147483648 34 -66 -81 -26 -9 -72 20 -61 51 -71 57 0 -55 -32 35 12 -28 60 29 32 -95 59
case int32/2x3x4-axis1-keepdims
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 34 -66 -81 -26 -9 -72 20 -61 51 -71 57 0 -55 -32 35 12 -28 60 29 32 -95 59
arg axis int 1
arg keepdims bool 1
out int32 2,1,4 : -81 -2147483648 -9 -72 29 0 -95 -32
case int32/2x3x4-all-keepdims
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 34 -66 -81 -26 -9 -72 20 -61 51 -71 57 0 -55 -32 35 12 -28 60 29 32 -95 59
arg keepdims bool 1
out int32 1,1,1 : -2147483648
case int32/2x3x4-axes-keepdims
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 34 -66 -81 -26 -9 -72 20 -61 51 -71 57 0 -55 -32 35 12 -28 60 29 32 -95 59
arg axis ints 0,2
arg keepdims bool 1
out int32 1,3,1 : -2147483648 -81 -95
case int32/3x1-all
tol 0
in x int32 3,1 : 2147483647 -2147483648 49
arg axis none
out int32 - : -2147483648
case int32/3x1-axis0
tol 0
in x int32 3,1 : 2147483647 -2147483648 49
arg axis int 0
out int32 1 : -2147483648
case int32/3x1-axis1
tol 0
in x int32 3,1 : 2147483647 -2147483648 49
arg axis int 1
out int32 3 : 2147483647 -2147483648 49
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
out int64 - : -9223372036854775808
case int64/n9
tol 0
in x int64 9 : 9223372036854775807 -9223372036854775808 39 -42 38 -99 -99 35 92
out int64 - : -9223372036854775808
case int64/special
tol 0
in x int64 12 : 3 0 9223372036854775807 1 3 -9223372036854775808 0 2 9223372036854775807 1 2 3
out int64 - : -9223372036854775808
case int64/3x4-all
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -39 -73 14 87 -34 -94 -92 -75 36 19
arg axis none
out int64 - : -9223372036854775808
case int64/3x4-axis0
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -39 -73 14 87 -34 -94 -92 -75 36 19
arg axis int 0
out int64 4 : -92 -9223372036854775808 -39 -94
case int64/3x4-axis1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -39 -73 14 87 -34 -94 -92 -75 36 19
arg axis int 1
out int64 3 : -9223372036854775808 -94 -92
case int64/3x4-axis-1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -39 -73 14 87 -34 -94 -92 -75 36 19
arg axis int -1
out int64 3 : -9223372036854775808 -94 -92
case int64/3x4-axis-2
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -39 -73 14 87 -34 -94 -92 -75 36 19
arg axis int -2
out int64 4 : -92 -9223372036854775808 -39 -94
case int64/3x4-axes0+1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -39 -73 14 87 -34 -94 -92 -75 36 19
arg axis ints 0,1
out int64 - : -9223372036854775808
case int64/3x4-axes1+0
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -39 -73 14 87 -34 -94 -92 -75 36 19
arg axis ints 1,0
out int64 - : -9223372036854775808
case int64/2x3x4-all
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -1 83 23 -68 -12 76 -2 10 53 37 50 -92 16 -62 75 -30 -4 -44 4 -14 -20 57
arg axis none
out int64 - : -9223372036854775808
case int64/2x3x4-axis0
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -1 83 23 -68 -12 76 -2 10 53 37 50 -92 16 -62 75 -30 -4 -44 4 -14 -20 57
arg axis int 0
out int64 3,4 : 50 -9223372036854775808 -1 -62 23 -68 -12 -44 -2 -14 -20 37
case int64/2x3x4-axis1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -1 83 23 -68 -12 76 -2 10 53 37 50 -92 16 -62 75 -30 -4 -44 4 -14 -20 57
arg axis int 1
out int64 2,4 : -2 -9223372036854775808 -12 37 4 -92 -20 -62
case int64/2x3x4-axis2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -1 83 23 -68 -12 76 -2 10 53 37 50 -92 16 -62 75 -30 -4 -44 4 -14 -20 57
arg axis int 2
out int64 2,3 : -9223372036854775808 -68 -2 -92 -44 -20
case int64/2x3x4-axes0+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -1 83 23 -68 -12 76 -2 10 53 37 50 -92 16 -62 75 -30 -4 -44 4 -14 -20 57
arg axis ints 0,2
out int64 3 : -9223372036854775808 -68 -20
case int64/2x3x4-axes1+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -1 83 23 -68 -12 76 -2 10 53 37 50 -92 16 -62 75 -30 -4 -44 4 -14 -20 57
arg axis ints 1,2
out int64 2 : -9223372036854775808 -92
case int64/2x3x4-axes0+1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -1 83 23 -68 -12 76 -2 10 53 37 50 -92 16 -62 75 -30 -4 -44 4 -14 -20 57
arg axis ints 0,1
out int64 4 : -2 -9223372036854775808 -20 -62
case int64/2x3x4-axes0+1+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -1 83 23 -68 -12 76 -2 10 53 37 50 -92 16 -62 75 -30 -4 -44 4 -14 -20 57
arg axis ints 0,1,2
out int64 - : -9223372036854775808
case int64/2x3x4-axes
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -1 83 23 -68 -12 76 -2 10 53 37 50 -92 16 -62 75 -30 -4 -44 4 -14 -20 57
arg axis ints -
out int64 2,3,4 : 9223372036854775807 -9223372036854775808 -1 83 23 -68 -12 76 -2 10 53 37 50 -92 16 -62 75 -30 -4 -44 4 -14 -20 57
case int64/2x3x4-axis1-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -1 83 23 -68 -12 76 -2 10 53 37 50 -92 16 -62 75 -30 -4 -44 4 -14 -20 57
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : -2 -9223372036854775808 -12 37 4 -92 -20 -62
case int64/2x3x4-all-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -1 83 23 -68 -12 76 -2 10 53 37 50 -92 16 -62 75 -30 -4 -44 4 -14 -20 57
arg keepdims bool 1
out int64 1,1,1 : -9223372036854775808
case int64/2x3x4-axes-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -1 83 23 -68 -12 76 -2 10 53 37 50 -92 16 -62 75 -30 -4 -44 4 -14 -20 57
arg axis ints 0,2
arg keepdims bool 1
out int64 1,3,1 : -9223372036854775808 -68 -20
case int64/3x1-all
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 99
arg axis none
out int64 - : -9223372036854775808
case int64/3x1-axis0
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 99
arg axis int 0
out int64 1 : -9223372036854775808
case int64/3x1-axis1
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 99
arg axis int 1
out int64 3 : 9223372036854775807 -9223372036854775808 99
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
out uint8 - : 0
case uint8/n9
tol 0
in x uint8 9 : 255 0 27 14 87 91 21 35 88
out uint8 - : 0
case uint8/special
tol 0
in x uint8 12 : 3 0 255 1 3 0 0 2 255 1 2 3
out uint8 - : 0
case uint8/3x4-all
tol 0
in x uint8 3,4 : 255 0 42 32 19 36 84 94 69 28 99 73
arg axis none
out uint8 - : 0
case uint8/3x4-axis0
tol 0
in x uint8 3,4 : 255 0 42 32 19 36 84 94 69 28 99 73
arg axis int 0
out uint8 4 : 19 0 42 32
case uint8/3x4-axis1
tol 0
in x uint8 3,4 : 255 0 42 32 19 36 84 94 69 28 99 73
arg axis int 1
out uint8 3 : 0 19 28
case uint8/3x4-axis-1
tol 0
in x uint8 3,4 : 255 0 42 32 19 36 84 94 69 28 99 73
arg axis int -1
out uint8 3 : 0 19 28
case uint8/3x4-axis-2
tol 0
in x uint8 3,4 : 255 0 42 32 19 36 84 94 69 28 99 73
arg axis int -2
out uint8 4 : 19 0 42 32
case uint8/3x4-axes0+1
tol 0
in x uint8 3,4 : 255 0 42 32 19 36 84 94 69 28 99 73
arg axis ints 0,1
out uint8 - : 0
case uint8/3x4-axes1+0
tol 0
in x uint8 3,4 : 255 0 42 32 19 36 84 94 69 28 99 73
arg axis ints 1,0
out uint8 - : 0
case uint8/2x3x4-all
tol 0
in x uint8 2,3,4 : 255 0 88 95 80 41 75 82 24 0 32 76 0 58 54 55 13 87 19 49 65 46 90 36
arg axis none
out uint8 - : 0
case uint8/2x3x4-axis0
tol 0
in x uint8 2,3,4 : 255 0 88 95 80 41 75 82 24 0 32 76 0 58 54 55 13 87 19 49 65 46 90 36
arg axis int 0
out uint8 3,4 : 0 0 54 55 13 41 19 49 24 0 32 36
case uint8/2x3x4-axis1
tol 0
in x uint8 2,3,4 : 255 0 88 95 80 41 75 82 24 0 32 76 0 58 54 55 13 87 19 49 65 46 90 36
arg axis int 1
out uint8 2,4 : 24 0 32 76 0 46 19 36
case uint8/2x3x4-axis2
tol 0
in x uint8 2,3,4 : 255 0 88 95 80 41 75 82 24 0 32 76 0 58 54 55 13 87 19 49 65 46 90 36
arg axis int 2
out uint8 2,3 : 0 41 0 0 13 36
case uint8/2x3x4-axes0+2
tol 0
in x uint8 2,3,4 : 255 0 88 95 80 41 75 82 24 0 32 76 0 58 54 55 13 87 19 49 65 46 90 36
arg axis ints 0,2
out uint8 3 : 0 13 0
case uint8/2x3x4-axes1+2
tol 0
in x uint8 2,3,4 : 255 0 88 95 80 41 75 82 24 0 32 76 0 58 54 55 13 87 19 49 65 46 90 36
arg axis ints 1,2
out uint8 2 : 0 0
case uint8/2x3x4-axes0+1
tol 0
in x uint8 2,3,4 : 255 0 88 95 80 41 75 82 24 0 32 76 0 58 54 55 13 87 19 49 65 46 90 36
arg axis ints 0,1
out uint8 4 : 0 0 19 36
case uint8/2x3x4-axes0+1+2
tol 0
in x uint8 2,3,4 : 255 0 88 95 80 41 75 82 24 0 32 76 0 58 54 55 13 87 19 49 65 46 90 36
arg axis ints 0,1,2
out uint8 - : 0
case uint8/2x3x4-axes
tol 0
in x uint8 2,3,4 : 255 0 88 95 80 41 75 82 24 0 32 76 0 58 54 55 13 87 19 49 65 46 90 36
arg axis ints -
out uint8 2,3,4 : 255 0 88 95 80 41 75 82 24 0 32 76 0 58 54 55 13 87 19 49 65 46 90 36
case uint8/2x3x4-axis1-keepdims
tol 0
in x uint8 2,3,4 : 255 0 88 95 80 41 75 82 24 0 32 76 0 58 54 55 13 87 19 49 65 46 90 36
arg axis int 1
arg keepdims bool 1
out uint8 2,1,4 : 24 0 32 76 0 46 19 36
case uint8/2x3x4-all-keepdims
tol 0
in x uint8 2,3,4 : 255 0 88 95 80 41 75 82 24 0 32 76 0 58 54 55 13 87 19 49 65 46 90 36
arg keepdims bool 1
out uint8 1,1,1 : 0
case uint8/2x3x4-axes-keepdims
tol 0
in x uint8 2,3,4 : 255 0 88 95 80 41 75 82 24 0 32 76 0 58 54 55 13 87 19 49 65 46 90 36
arg axis ints 0,2
arg keepdims bool 1
out uint8 1,3,1 : 0 13 0
case uint8/3x1-all
tol 0
in x uint8 3,1 : 255 0 51
arg axis none
out uint8 - : 0
case uint8/3x1-axis0
tol 0
in x uint8 3,1 : 255 0 51
arg axis int 0
out uint8 1 : 0
case uint8/3x1-axis1
tol 0
in x uint8 3,1 : 255 0 51
arg axis int 1
out uint8 3 : 255 0 51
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
out uint16 - : 0
case uint16/n9
tol 0
in x uint16 9 : 65535 0 40 2 57 43 71 29 54
out uint16 - : 0
case uint16/special
tol 0
in x uint16 12 : 3 0 65535 1 3 0 0 2 65535 1 2 3
out uint16 - : 0
case uint16/3x4-all
tol 0
in x uint16 3,4 : 65535 0 26 43 5 51 29 84 80 20 98 22
arg axis none
out uint16 - : 0
case uint16/3x4-axis0
tol 0
in x uint16 3,4 : 65535 0 26 43 5 51 29 84 80 20 98 22
arg axis int 0
out uint16 4 : 5 0 26 22
case uint16/3x4-axis1
tol 0
in x uint16 3,4 : 65535 0 26 43 5 51 29 84 80 20 98 22
arg axis int 1
out uint16 3 : 0 5 20
case uint16/3x4-axis-1
tol 0
in x uint16 3,4 : 65535 0 26 43 5 51 29 84 80 20 98 22
arg axis int -1
out uint16 3 : 0 5 20
case uint16/3x4-axis-2
tol 0
in x uint16 3,4 : 65535 0 26 43 5 51 29 84 80 20 98 22
arg axis int -2
out uint16 4 : 5 0 26 22
case uint16/3x4-axes0+1
tol 0
in x uint16 3,4 : 65535 0 26 43 5 51 29 84 80 20 98 22
arg axis ints 0,1
out uint16 - : 0
case uint16/3x4-axes1+0
tol 0
in x uint16 3,4 : 65535 0 26 43 5 51 29 84 80 20 98 22
arg axis ints 1,0
out uint16 - : 0
case uint16/2x3x4-all
tol 0
in x uint16 2,3,4 : 65535 0 67 71 9 63 45 51 86 69 27 81 95 25 92 34 3 75 84 51 30 29 30 77
arg axis none
out uint16 - : 0
case uint16/2x3x4-axis0
tol 0
in x uint16 2,3,4 : 65535 0 67 71 9 63 45 51 86 69 27 81 95 25 92 34 3 75 84 51 30 29 30 77
arg axis int 0
out uint16 3,4 : 95 0 67 34 3 63 45 51 30 29 27 77
case uint16/2x3x4-axis1
tol 0
in x uint16 2,3,4 : 65535 0 67 71 9 63 45 51 86 69 27 81 95 25 92 34 3 75 84 51 30 29 30 77
arg axis int 1
out uint16 2,4 : 9 0 27 51 3 25 30 34
case uint16/2x3x4-axis2
tol 0
in x uint16 2,3,4 : 65535 0 67 71 9 63 45 51 86 69 27 81 95 25 92 34 3 75 84 51 30 29 30 77
arg axis int 2
out uint16 2,3 : 0 9 27 25 3 29
case uint16/2x3x4-axes0+2
tol 0
in x uint16 2,3,4 : 65535 0 67 71 9 63 45 51 86 69 27 81 95 25 92 34 3 75 84 51 30 29 30 77
arg axis ints 0,2
out uint16 3 : 0 3 27
case uint16/2x3x4-axes1+2
tol 0
in x uint16 2,3,4 : 65535 0 67 71 9 63 45 51 86 69 27 81 95 25 92 34 3 75 84 51 30 29 30 77
arg axis ints 1,2
out uint16 2 : 0 3
case uint16/2x3x4-axes0+1
tol 0
in x uint16 2,3,4 : 65535 0 67 71 9 63 45 51 86 69 27 81 95 25 92 34 3 75 84 51 30 29 30 77
arg axis ints 0,1
out uint16 4 : 3 0 27 34
case uint16/2x3x4-axes0+1+2
tol 0
in x uint16 2,3,4 : 65535 0 67 71 9 63 45 51 86 69 27 81 95 25 92 34 3 75 84 51 30 29 30 77
arg axis ints 0,1,2
out uint16 - : 0
case uint16/2x3x4-axes
tol 0
in x uint16 2,3,4 : 65535 0 67 71 9 63 45 51 86 69 27 81 95 25 92 34 3 75 84 51 30 29 30 77
arg axis ints -
out uint16 2,3,4 : 65535 0 67 71 9 63 45 51 86 69 27 81 95 25 92 34 3 75 84 51 30 29 30 77
case uint16/2x3x4-axis1-keepdims
tol 0
in x uint16 2,3,4 : 65535 0 67 71 9 63 45 51 86 69 27 81 95 25 92 34 3 75 84 51 30 29 30 77
arg axis int 1
arg keepdims bool 1
out uint16 2,1,4 : 9 0 27 51 3 25 30 34
case uint16/2x3x4-all-keepdims
tol 0
in x uint16 2,3,4 : 65535 0 67 71 9 63 45 51 86 69 27 81 95 25 92 34 3 75 84 51 30 29 30 77
arg keepdims bool 1
out uint16 1,1,1 : 0
case uint16/2x3x4-axes-keepdims
tol 0
in x uint16 2,3,4 : 65535 0 67 71 9 63 45 51 86 69 27 81 95 25 92 34 3 75 84 51 30 29 30 77
arg axis ints 0,2
arg keepdims bool 1
out uint16 1,3,1 : 0 3 27
case uint16/3x1-all
tol 0
in x uint16 3,1 : 65535 0 25
arg axis none
out uint16 - : 0
case uint16/3x1-axis0
tol 0
in x uint16 3,1 : 65535 0 25
arg axis int 0
out uint16 1 : 0
case uint16/3x1-axis1
tol 0
in x uint16 3,1 : 65535 0 25
arg axis int 1
out uint16 3 : 65535 0 25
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
out uint32 - : 0
case uint32/n9
tol 0
in x uint32 9 : 4294967295 0 82 97 10 95 19 93 23
out uint32 - : 0
case uint32/special
tol 0
in x uint32 12 : 3 0 4294967295 1 3 0 0 2 4294967295 1 2 3
out uint32 - : 0
case uint32/3x4-all
tol 0
in x uint32 3,4 : 4294967295 0 83 78 51 99 41 73 21 92 10 65
arg axis none
out uint32 - : 0
case uint32/3x4-axis0
tol 0
in x uint32 3,4 : 4294967295 0 83 78 51 99 41 73 21 92 10 65
arg axis int 0
out uint32 4 : 21 0 10 65
case uint32/3x4-axis1
tol 0
in x uint32 3,4 : 4294967295 0 83 78 51 99 41 73 21 92 10 65
arg axis int 1
out uint32 3 : 0 41 10
case uint32/3x4-axis-1
tol 0
in x uint32 3,4 : 4294967295 0 83 78 51 99 41 73 21 92 10 65
arg axis int -1
out uint32 3 : 0 41 10
case uint32/3x4-axis-2
tol 0
in x uint32 3,4 : 4294967295 0 83 78 51 99 41 73 21 92 10 65
arg axis int -2
out uint32 4 : 21 0 10 65
case uint32/3x4-axes0+1
tol 0
in x uint32 3,4 : 4294967295 0 83 78 51 99 41 73 21 92 10 65
arg axis ints 0,1
out uint32 - : 0
case uint32/3x4-axes1+0
tol 0
in x uint32 3,4 : 4294967295 0 83 78 51 99 41 73 21 92 10 65
arg axis ints 1,0
out uint32 - : 0
case uint32/2x3x4-all
tol 0
in x uint32 2,3,4 : 4294967295 0 87 81 64 21 53 72 13 67 1 29 47 86 52 57 23 10 22 79 88 13 87 31
arg axis none
out uint32 - : 0
case uint32/2x3x4-axis0
tol 0
in x uint32 2,3,4 : 4294967295 0 87 81 64 21 53 72 13 67 1 29 47 86 52 57 23 10 22 79 88 13 87 31
arg axis int 0
out uint32 3,4 : 47 0 52 57 23 10 22 72 13 13 1 29
case uint32/2x3x4-axis1
tol 0
in x uint32 2,3,4 : 4294967295 0 87 81 64 21 53 72 13 67 1 29 47 86 52 57 23 10 22 79 88 13 87 31
arg axis int 1
out uint32 2,4 : 13 0 1 29 23 10 22 31
case uint32/2x3x4-axis2
tol 0
in x uint32 2,3,4 : 4294967295 0 87 81 64 21 53 72 13 67 1 29 47 86 52 57 23 10 22 79 88 13 87 31
arg axis int 2
out uint32 2,3 : 0 21 1 47 10 13
case uint32/2x3x4-axes0+2
tol 0
in x uint32 2,3,4 : 4294967295 0 87 81 64 21 53 72 13 67 1 29 47 86 52 57 23 10 22 79 88 13 87 31
arg axis ints 0,2
out uint32 3 : 0 10 1
case uint32/2x3x4-axes1+2
tol 0
in x uint32 2,3,4 : 4294967295 0 87 81 64 21 53 72 13 67 1 29 47 86 52 57 23 10 22 79 88 13 87 31
arg axis ints 1,2
out uint32 2 : 0 10
case uint32/2x3x4-axes0+1
tol 0
in x uint32 2,3,4 : 4294967295 0 87 81 64 21 53 72 13 67 1 29 47 86 52 57 23 10 22 79 88 13 87 31
arg axis ints 0,1
out uint32 4 : 13 0 1 29
case uint32/2x3x4-axes0+1+2
tol 0
in x uint32 2,3,4 : 4294967295 0 87 81 64 21 53 72 13 67 1 29 47 86 52 57 23 10 22 79 88 13 87 31
arg axis ints 0,1,2
out uint32 - : 0
case uint32/2x3x4-axes
tol 0
in x uint32 2,3,4 : 4294967295 0 87 81 64 21 53 72 13 67 1 29 47 86 52 57 23 10 22 79 88 13 87 31
arg axis ints -
out uint32 2,3,4 : 4294967295 0 87 81 64 21 53 72 13 67 1 29 47 86 52 57 23 10 22 79 88 13 87 31
case uint32/2x3x4-axis1-keepdims
tol 0
in x uint32 2,3,4 : 4294967295 0 87 81 64 21 53 72 13 67 1 29 47 86 52 57 23 10 22 79 88 13 87 31
arg axis int 1
arg keepdims bool 1
out uint32 2,1,4 : 13 0 1 29 23 10 22 31
case uint32/2x3x4-all-keepdims
tol 0
in x uint32 2,3,4 : 4294967295 0 87 81 64 21 53 72 13 67 1 29 47 86 52 57 23 10 22 79 88 13 87 31
arg keepdims bool 1
out uint32 1,1,1 : 0
case uint32/2x3x4-axes-keepdims
tol 0
in x uint32 2,3,4 : 4294967295 0 87 81 64 21 53 72 13 67 1 29 47 86 52 57 23 10 22 79 88 13 87 31
arg axis ints 0,2
arg keepdims bool 1
out uint32 1,3,1 : 0 10 1
case uint32/3x1-all
tol 0
in x uint32 3,1 : 4294967295 0 2
arg axis none
out uint32 - : 0
case uint32/3x1-axis0
tol 0
in x uint32 3,1 : 4294967295 0 2
arg axis int 0
out uint32 1 : 0
case uint32/3x1-axis1
tol 0
in x uint32 3,1 : 4294967295 0 2
arg axis int 1
out uint32 3 : 4294967295 0 2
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
out uint64 - : 0
case uint64/n9
tol 0
in x uint64 9 : 18446744073709551615 0 66 70 50 46 74 72 95
out uint64 - : 0
case uint64/special
tol 0
in x uint64 12 : 3 0 18446744073709551615 1 3 0 0 2 18446744073709551615 1 2 3
out uint64 - : 0
case uint64/3x4-all
tol 0
in x uint64 3,4 : 18446744073709551615 0 94 87 18 96 43 83 32 46 46 56
arg axis none
out uint64 - : 0
case uint64/3x4-axis0
tol 0
in x uint64 3,4 : 18446744073709551615 0 94 87 18 96 43 83 32 46 46 56
arg axis int 0
out uint64 4 : 18 0 43 56
case uint64/3x4-axis1
tol 0
in x uint64 3,4 : 18446744073709551615 0 94 87 18 96 43 83 32 46 46 56
arg axis int 1
out uint64 3 : 0 18 32
case uint64/3x4-axis-1
tol 0
in x uint64 3,4 : 18446744073709551615 0 94 87 18 96 43 83 32 46 46 56
arg axis int -1
out uint64 3 : 0 18 32
case uint64/3x4-axis-2
tol 0
in x uint64 3,4 : 18446744073709551615 0 94 87 18 96 43 83 32 46 46 56
arg axis int -2
out uint64 4 : 18 0 43 56
case uint64/3x4-axes0+1
tol 0
in x uint64 3,4 : 18446744073709551615 0 94 87 18 96 43 83 32 46 46 56
arg axis ints 0,1
out uint64 - : 0
case uint64/3x4-axes1+0
tol 0
in x uint64 3,4 : 18446744073709551615 0 94 87 18 96 43 83 32 46 46 56
arg axis ints 1,0
out uint64 - : 0
case uint64/2x3x4-all
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 95 41 40 77 19 54 29 86 22 73 88 96 8 88 8 49 71 73 92 26 78
arg axis none
out uint64 - : 0
case uint64/2x3x4-axis0
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 95 41 40 77 19 54 29 86 22 73 88 96 8 88 8 49 71 73 92 26 78
arg axis int 0
out uint64 3,4 : 73 0 72 8 41 8 49 19 54 29 26 22
case uint64/2x3x4-axis1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 95 41 40 77 19 54 29 86 22 73 88 96 8 88 8 49 71 73 92 26 78
arg axis int 1
out uint64 2,4 : 41 0 72 19 73 8 26 8
case uint64/2x3x4-axis2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 95 41 40 77 19 54 29 86 22 73 88 96 8 88 8 49 71 73 92 26 78
arg axis int 2
out uint64 2,3 : 0 19 22 8 8 26
case uint64/2x3x4-axes0+2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 95 41 40 77 19 54 29 86 22 73 88 96 8 88 8 49 71 73 92 26 78
arg axis ints 0,2
out uint64 3 : 0 8 22
case uint64/2x3x4-axes1+2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 95 41 40 77 19 54 29 86 22 73 88 96 8 88 8 49 71 73 92 26 78
arg axis ints 1,2
out uint64 2 : 0 8
case uint64/2x3x4-axes0+1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 95 41 40 77 19 54 29 86 22 73 88 96 8 88 8 49 71 73 92 26 78
arg axis ints 0,1
out uint64 4 : 41 0 26 8
case uint64/2x3x4-axes0+1+2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 95 41 40 77 19 54 29 86 22 73 88 96 8 88 8 49 71 73 92 26 78
arg axis ints 0,1,2
out uint64 - : 0
case uint64/2x3x4-axes
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 95 41 40 77 19 54 29 86 22 73 88 96 8 88 8 49 71 73 92 26 78
arg axis ints -
out uint64 2,3,4 : 18446744073709551615 0 72 95 41 40 77 19 54 29 86 22 73 88 96 8 88 8 49 71 73 92 26 78
case uint64/2x3x4-axis1-keepdims
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 95 41 40 77 19 54 29 86 22 73 88 96 8 88 8 49 71 73 92 26 78
arg axis int 1
arg keepdims bool 1
out uint64 2,1,4 : 41 0 72 19 73 8 26 8
case uint64/2x3x4-all-keepdims
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 95 41 40 77 19 54 29 86 22 73 88 96 8 88 8 49 71 73 92 26 78
arg keepdims bool 1
out uint64 1,1,1 : 0
case uint64/2x3x4-axes-keepdims
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 72 95 41 40 77 19 54 29 86 22 73 88 96 8 88 8 49 71 73 92 26 78
arg axis ints 0,2
arg keepdims bool 1
out uint64 1,3,1 : 0 8 22
case uint64/3x1-all
tol 0
in x uint64 3,1 : 18446744073709551615 0 96
arg axis none
out uint64 - : 0
case uint64/3x1-axis0
tol 0
in x uint64 3,1 : 18446744073709551615 0 96
arg axis int 0
out uint64 1 : 0
case uint64/3x1-axis1
tol 0
in x uint64 3,1 : 18446744073709551615 0 96
arg axis int 1
out uint64 3 : 18446744073709551615 0 96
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
in x float32 1 : 3fd4e30e
out float32 - : 3fd4e30e
case float32/n2
tol 0
in x float32 2 : 3e139f33 bfc4cfde
out float32 - : bfc4cfde
case float32/n9
tol 0
in x float32 9 : bfe505ff 3f20e199 bfb437e9 bd1cd4ae 3ff9d12f 3fd9c30b 3d20ed2f bfc107f6 be84428c
out float32 - : bfe505ff
case float32/special
tol 0
in x float32 14 : 40200000 80000000 00000000 7fc00000 bfc00000 7f800000 40200000 ff800000 00000000 80000000 7fc00000 3a83126f bfc00000 40e00000
out float32 - : 7fc00000
case float32/zeros
tol 0
in x float32 10 : 40200000 80000000 00000000 bfc00000 40200000 00000000 80000000 3a83126f bfc00000 40e00000
out float32 - : bfc00000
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
in x float32 3,4 : 3f5a1c95 bf92bd0a be4f960b 3fb23c8c bf1a398d 3e7ae234 3f916c4c bea2d4e9 bfbc8061 bfc9f31f 3f8d3180 3f002f9a
arg axis none
out float32 - : bfc9f31f
case float32/3x4-axis0
tol 0
in x float32 3,4 : 3f5a1c95 bf92bd0a be4f960b 3fb23c8c bf1a398d 3e7ae234 3f916c4c bea2d4e9 bfbc8061 bfc9f31f 3f8d3180 3f002f9a
arg axis int 0
out float32 4 : bfbc8061 bfc9f31f be4f960b bea2d4e9
case float32/3x4-axis1
tol 0
in x float32 3,4 : 3f5a1c95 bf92bd0a be4f960b 3fb23c8c bf1a398d 3e7ae234 3f916c4c bea2d4e9 bfbc8061 bfc9f31f 3f8d3180 3f002f9a
arg axis int 1
out float32 3 : bf92bd0a bf1a398d bfc9f31f
case float32/3x4-axis-1
tol 0
in x float32 3,4 : 3f5a1c95 bf92bd0a be4f960b 3fb23c8c bf1a398d 3e7ae234 3f916c4c bea2d4e9 bfbc8061 bfc9f31f 3f8d3180 3f002f9a
arg axis int -1
out float32 3 : bf92bd0a bf1a398d bfc9f31f
case float32/3x4-axis-2
tol 0
in x float32 3,4 : 3f5a1c95 bf92bd0a be4f960b 3fb23c8c bf1a398d 3e7ae234 3f916c4c bea2d4e9 bfbc8061 bfc9f31f 3f8d3180 3f002f9a
arg axis int -2
out float32 4 : bfbc8061 bfc9f31f be4f960b bea2d4e9
case float32/3x4-axes0+1
tol 0
in x float32 3,4 : 3f5a1c95 bf92bd0a be4f960b 3fb23c8c bf1a398d 3e7ae234 3f916c4c bea2d4e9 bfbc8061 bfc9f31f 3f8d3180 3f002f9a
arg axis ints 0,1
out float32 - : bfc9f31f
case float32/3x4-axes1+0
tol 0
in x float32 3,4 : 3f5a1c95 bf92bd0a be4f960b 3fb23c8c bf1a398d 3e7ae234 3f916c4c bea2d4e9 bfbc8061 bfc9f31f 3f8d3180 3f002f9a
arg axis ints 1,0
out float32 - : bfc9f31f
case float32/2x3x4-all
tol 0
in x float32 2,3,4 : 3fb9ca25 bffc5df8 3fe3dcf6 bfb4a0b7 bfe60a07 bfa23e33 bde894d5 3fc5d343 3fe337f2 3fe23852 bfe74035 bd8625cc 3fb82301 bf542635 3f6849f6 be44dc18 bf84b90c bfa612e6 be7de659 3f7ef78b bd2587d3 bfd30c24 bfdb7471 3fe21d0d
arg axis none
out float32 - : bffc5df8
case float32/2x3x4-axis0
tol 0
in x float32 2,3,4 : 3fb9ca25 bffc5df8 3fe3dcf6 bfb4a0b7 bfe60a07 bfa23e33 bde894d5 3fc5d343 3fe337f2 3fe23852 bfe74035 bd8625cc 3fb82301 bf542635 3f6849f6 be44dc18 bf84b90c bfa612e6 be7de659 3f7ef78b bd2587d3 bfd30c24 bfdb7471 3fe21d0d
arg axis int 0
out float32 3,4 : 3fb82301 bffc5df8 3f6849f6 bfb4a0b7 bfe60a07 bfa612e6 be7de659 3f7ef78b bd2587d3 bfd30c24 bfe74035 bd8625cc
case float32/2x3x4-axis1
tol 0
in x float32 2,3,4 : 3fb9ca25 bffc5df8 3fe3dcf6 bfb4a0b7 bfe60a07 bfa23e33 bde894d5 3fc5d343 3fe337f2 3fe23852 bfe74035 bd8625cc 3fb82301 bf542635 3f6849f6 be44dc18 bf84b90c bfa612e6 be7de659 3f7ef78b bd2587d3 bfd30c24 bfdb7471 3fe21d0d
arg axis int 1
out float32 2,4 : bfe60a07 bffc5df8 bfe74035 bfb4a0b7 bf84b90c bfd30c24 bfdb7471 be44dc18
case float32/2x3x4-axis2
tol 0
in x float32 2,3,4 : 3fb9ca25 bffc5df8 3fe3dcf6 bfb4a0b7 bfe60a07 bfa23e33 bde894d5 3fc5d343 3fe337f2 3fe23852 bfe74035 bd8625cc 3fb82301 bf542635 3f6849f6 be44dc18 bf84b90c bfa612e6 be7de659 3f7ef78b bd2587d3 bfd30c24 bfdb7471 3fe21d0d
arg axis int 2
out float32 2,3 : bffc5df8 bfe60a07 bfe74035 bf542635 bfa612e6 bfdb7471
case float32/2x3x4-axes0+2
tol 0
in x float32 2,3,4 : 3fb9ca25 bffc5df8 3fe3dcf6 bfb4a0b7 bfe60a07 bfa23e33 bde894d5 3fc5d343 3fe337f2 3fe23852 bfe74035 bd8625cc 3fb82301 bf542635 3f6849f6 be44dc18 bf84b90c bfa612e6 be7de659 3f7ef78b bd2587d3 bfd30c24 bfdb7471 3fe21d0d
arg axis ints 0,2
out float32 3 : bffc5df8 bfe60a07 bfe74035
case float32/2x3x4-axes1+2
tol 0
in x float32 2,3,4 : 3fb9ca25 bffc5df8 3fe3dcf6 bfb4a0b7 bfe60a07 bfa23e33 bde894d5 3fc5d343 3fe337f2 3fe23852 bfe74035 bd8625cc 3fb82301 bf542635 3f6849f6 be44dc18 bf84b90c bfa612e6 be7de659 3f7ef78b bd2587d3 bfd30c24 bfdb7471 3fe21d0d
arg axis ints 1,2
out float32 2 : bffc5df8 bfdb7471
case float32/2x3x4-axes0+1
tol 0
in x float32 2,3,4 : 3fb9ca25 bffc5df8 3fe3dcf6 bfb4a0b7 bfe60a07 bfa23e33 bde894d5 3fc5d343 3fe337f2 3fe23852 bfe74035 bd8625cc 3fb82301 bf542635 3f6849f6 be44dc18 bf84b90c bfa612e6 be7de659 3f7ef78b bd2587d3 bfd30c24 bfdb7471 3fe21d0d
arg axis ints 0,1
out float32 4 : bfe60a07 bffc5df8 bfe74035 bfb4a0b7
case float32/2x3x4-axes0+1+2
tol 0
in x float32 2,3,4 : 3fb9ca25 bffc5df8 3fe3dcf6 bfb4a0b7 bfe60a07 bfa23e33 bde894d5 3fc5d343 3fe337f2 3fe23852 bfe74035 bd8625cc 3fb82301 bf542635 3f6849f6 be44dc18 bf84b90c bfa612e6 be7de659 3f7ef78b bd2587d3 bfd30c24 bfdb7471 3fe21d0d
arg axis ints 0,1,2
out float32 - : bffc5df8
case float32/2x3x4-axes
tol 0
in x float32 2,3,4 : 3fb9ca25 bffc5df8 3fe3dcf6 bfb4a0b7 bfe60a07 bfa23e33 bde894d5 3fc5d343 3fe337f2 3fe23852 bfe74035 bd8625cc 3fb82301 bf542635 3f6849f6 be44dc18 bf84b90c bfa612e6 be7de659 3f7ef78b bd2587d3 bfd30c24 bfdb7471 3fe21d0d
arg axis ints -
out float32 2,3,4 : 3fb9ca25 bffc5df8 3fe3dcf6 bfb4a0b7 bfe60a07 bfa23e33 bde894d5 3fc5d343 3fe337f2 3fe23852 bfe74035 bd8625cc 3fb82301 bf542635 3f6849f6 be44dc18 bf84b90c bfa612e6 be7de659 3f7ef78b bd2587d3 bfd30c24 bfdb7471 3fe21d0d
case float32/2x3x4-axis1-keepdims
tol 0
in x float32 2,3,4 : 3fb9ca25 bffc5df8 3fe3dcf6 bfb4a0b7 bfe60a07 bfa23e33 bde894d5 3fc5d343 3fe337f2 3fe23852 bfe74035 bd8625cc 3fb82301 bf542635 3f6849f6 be44dc18 bf84b90c bfa612e6 be7de659 3f7ef78b bd2587d3 bfd30c24 bfdb7471 3fe21d0d
arg axis int 1
arg keepdims bool 1
out float32 2,1,4 : bfe60a07 bffc5df8 bfe74035 bfb4a0b7 bf84b90c bfd30c24 bfdb7471 be44dc18
case float32/2x3x4-all-keepdims
tol 0
in x float32 2,3,4 : 3fb9ca25 bffc5df8 3fe3dcf6 bfb4a0b7 bfe60a07 bfa23e33 bde894d5 3fc5d343 3fe337f2 3fe23852 bfe74035 bd8625cc 3fb82301 bf542635 3f6849f6 be44dc18 bf84b90c bfa612e6 be7de659 3f7ef78b bd2587d3 bfd30c24 bfdb7471 3fe21d0d
arg keepdims bool 1
out float32 1,1,1 : bffc5df8
case float32/2x3x4-axes-keepdims
tol 0
in x float32 2,3,4 : 3fb9ca25 bffc5df8 3fe3dcf6 bfb4a0b7 bfe60a07 bfa23e33 bde894d5 3fc5d343 3fe337f2 3fe23852 bfe74035 bd8625cc 3fb82301 bf542635 3f6849f6 be44dc18 bf84b90c bfa612e6 be7de659 3f7ef78b bd2587d3 bfd30c24 bfdb7471 3fe21d0d
arg axis ints 0,2
arg keepdims bool 1
out float32 1,3,1 : bffc5df8 bfe60a07 bfe74035
case float32/3x1-all
tol 0
in x float32 3,1 : bf777beb 3e3aea78 3f29411e
arg axis none
out float32 - : bf777beb
case float32/3x1-axis0
tol 0
in x float32 3,1 : bf777beb 3e3aea78 3f29411e
arg axis int 0
out float32 1 : bf777beb
case float32/3x1-axis1
tol 0
in x float32 3,1 : bf777beb 3e3aea78 3f29411e
arg axis int 1
out float32 3 : bf777beb 3e3aea78 3f29411e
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
in x float32 - : bff7184a
arg axis none
out float32 - : bff7184a
case float64/n1
tol 0
in x float64 1 : 3ffc764e1b14b2a4
out float64 - : 3ffc764e1b14b2a4
case float64/n2
tol 0
in x float64 2 : 3ff14bfbdd02178e 3ffc712325454eee
out float64 - : 3ff14bfbdd02178e
case float64/n9
tol 0
in x float64 9 : bffc02887101ad8c bfd375a05a283ab8 3fddd2a84789e098 bfe74ccd12f8cf60 bffb804ec17dfb08 bffe340b7342c2c6 3fe16abac1120a04 bfd6fedfef4ad5d0 3ff0e34e65b8c094
out float64 - : bffe340b7342c2c6
case float64/special
tol 0
in x float64 14 : 4004000000000000 8000000000000000 0000000000000000 7ff8000000000000 bff8000000000000 7ff0000000000000 4004000000000000 fff0000000000000 0000000000000000 8000000000000000 7ff8000000000000 3f50624dd2f1a9fc bff8000000000000 401c000000000000
out float64 - : 7ff8000000000000
case float64/zeros
tol 0
in x float64 10 : 4004000000000000 8000000000000000 0000000000000000 bff8000000000000 4004000000000000 0000000000000000 8000000000000000 3f50624dd2f1a9fc bff8000000000000 401c000000000000
out float64 - : bff8000000000000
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
in x float64 3,4 : bff4d03930baf23a 3ff8f6008fcba834 bfff633791d9643e 3ff481c949f18b12 bfa202a1bfd76100 bff180cf516110d8 bff7fe0086625136 bffb9d6b936e73c4 bff6493a62661a82 3fd5c7d35f01daf8 3fc398f788a09c50 bfff35730d12c906
arg axis none
out float64 - : bfff633791d9643e
case float64/3x4-axis0
tol 0
in x float64 3,4 : bff4d03930baf23a 3ff8f6008fcba834 bfff633791d9643e 3ff481c949f18b12 bfa202a1bfd76100 bff180cf516110d8 bff7fe0086625136 bffb9d6b936e73c4 bff6493a62661a82 3fd5c7d35f01daf8 3fc398f788a09c50 bfff35730d12c906
arg axis int 0
out float64 4 : bff6493a62661a82 bff180cf516110d8 bfff633791d9643e bfff35730d12c906
case float64/3x4-axis1
tol 0
in x float64 3,4 : bff4d03930baf23a 3ff8f6008fcba834 bfff633791d9643e 3ff481c949f18b12 bfa202a1bfd76100 bff180cf516110d8 bff7fe0086625136 bffb9d6b936e73c4 bff6493a62661a82 3fd5c7d35f01daf8 3fc398f788a09c50 bfff35730d12c906
arg axis int 1
out float64 3 : bfff633791d9643e bffb9d6b936e73c4 bfff35730d12c906
case float64/3x4-axis-1
tol 0
in x float64 3,4 : bff4d03930baf23a 3ff8f6008fcba834 bfff633791d9643e 3ff481c949f18b12 bfa202a1bfd76100 bff180cf516110d8 bff7fe0086625136 bffb9d6b936e73c4 bff6493a62661a82 3fd5c7d35f01daf8 3fc398f788a09c50 bfff35730d12c906
arg axis int -1
out float64 3 : bfff633791d9643e bffb9d6b936e73c4 bfff35730d12c906
case float64/3x4-axis-2
tol 0
in x float64 3,4 : bff4d03930baf23a 3ff8f6008fcba834 bfff633791d9643e 3ff481c949f18b12 bfa202a1bfd76100 bff180cf516110d8 bff7fe0086625136 bffb9d6b936e73c4 bff6493a62661a82 3fd5c7d35f01daf8 3fc398f788a09c50 bfff35730d12c906
arg axis int -2
out float64 4 : bff6493a62661a82 bff180cf516110d8 bfff633791d9643e bfff35730d12c906
case float64/3x4-axes0+1
tol 0
in x float64 3,4 : bff4d03930baf23a 3ff8f6008fcba834 bfff633791d9643e 3ff481c949f18b12 bfa202a1bfd76100 bff180cf516110d8 bff7fe0086625136 bffb9d6b936e73c4 bff6493a62661a82 3fd5c7d35f01daf8 3fc398f788a09c50 bfff35730d12c906
arg axis ints 0,1
out float64 - : bfff633791d9643e
case float64/3x4-axes1+0
tol 0
in x float64 3,4 : bff4d03930baf23a 3ff8f6008fcba834 bfff633791d9643e 3ff481c949f18b12 bfa202a1bfd76100 bff180cf516110d8 bff7fe0086625136 bffb9d6b936e73c4 bff6493a62661a82 3fd5c7d35f01daf8 3fc398f788a09c50 bfff35730d12c906
arg axis ints 1,0
out float64 - : bfff633791d9643e
case float64/2x3x4-all
tol 0
in x float64 2,3,4 : 3ff0a4e37ee5516c 3fe16385f0e37608 3ffa4677180f6228 3ff44e92d09e45b0 bf927c499a7ac580 bff0b919bb8eb5e6 3fcdb2fa482f26d0 3fee09a58eac09d4 bffad463211950f0 bff2efa9c70d05fc bfffd4706f04fd48 3ffa1311af9eb046 bff68c0ba1db9b3e bfdaf5dd12250068 bfef13db60585d4c bfff833d532165e4 3ff68a9e274ec494 3fd4f0f895b4c1c8 3fe8a3585089f524 bfdf25d166d6e3b0 bfd09fb5245e4318 3fa0dd7f9321be00 bfef73c4056e4a40 3fe58357e24b3fd8
arg axis none
out float64 - : bfffd4706f04fd48
case float64/2x3x4-axis0
tol 0
in x float64 2,3,4 : 3ff0a4e37ee5516c 3fe16385f0e37608 3ffa4677180f6228 3ff44e92d09e45b0 bf927c499a7ac580 bff0b919bb8eb5e6 3fcdb2fa482f26d0 3fee09a58eac09d4 bffad463211950f0 bff2efa9c70d05fc bfffd4706f04fd48 3ffa1311af9eb046 bff68c0ba1db9b3e bfdaf5dd12250068 bfef13db60585d4c bfff833d532165e4 3ff68a9e274ec494 3fd4f0f895b4c1c8 3fe8a3585089f524 bfdf25d166d6e3b0 bfd09fb5245e4318 3fa0dd7f9321be00 bfef73c4056e4a40 3fe58357e24b3fd8
arg axis int 0
out float64 3,4 : bff68c0ba1db9b3e bfdaf5dd12250068 bfef13db60585d4c bfff833d532165e4 bf927c499a7ac580 bff0b919bb8eb5e6 3fcdb2fa482f26d0 bfdf25d166d6e3b0 bffad463211950f0 bff2efa9c70d05fc bfffd4706f04fd48 3fe58357e24b3fd8
case float64/2x3x4-axis1
tol 0
in x float64 2,3,4 : 3ff0a4e37ee5516c 3fe16385f0e37608 3ffa4677180f6228 3ff44e92d09e45b0 bf927c499a7ac580 bff0b919bb8eb5e6 3fcdb2fa482f26d0 3fee09a58eac09d4 bffad463211950f0 bff2efa9c70d05fc bfffd4706f04fd48 3ffa1311af9eb046 bff68c0ba1db9b3e bfdaf5dd12250068 bfef13db60585d4c bfff833d532165e4 3ff68a9e274ec494 3fd4f0f895b4c1c8 3fe8a3585089f524 bfdf25d166d6e3b0 bfd09fb5245e4318 3fa0dd7f9321be00 bfef73c4056e4a40 3fe58357e24b3fd8
arg axis int 1
out float64 2,4 : bffad463211950f0 bff2efa9c70d05fc bfffd4706f04fd48 3fee09a58eac09d4 bff68c0ba1db9b3e bfdaf5dd12250068 bfef73c4056e4a40 bfff833d532165e4
case float64/2x3x4-axis2
tol 0
in x float64 2,3,4 : 3ff0a4e37ee5516c 3fe16385f0e37608 3ffa4677180f6228 3ff44e92d09e45b0 bf927c499a7ac580 bff0b919bb8eb5e6 3fcdb2fa482f26d0 3fee09a58eac09d4 bffad463211950f0 bff2efa9c70d05fc bfffd4706f04fd48 3ffa1311af9eb046 bff68c0ba1db9b3e bfdaf5dd12250068 bfef13db60585d4c bfff833d532165e4 3ff68a9e274ec494 3fd4f0f895b4c1c8 3fe8a3585089f524 bfdf25d166d6e3b0 bfd09fb5245e4318 3fa0dd7f9321be00 bfef73c4056e4a40 3fe58357e24b3fd8
arg axis int 2
out float64 2,3 : 3fe16385f0e37608 bff0b919bb8eb5e6 bfffd4706f04fd48 bfff833d532165e4 bfdf25d166d6e3b0 bfef73c4056e4a40
case float64/2x3x4-axes0+2
tol 0
in x float64 2,3,4 : 3ff0a4e37ee5516c 3fe16385f0e37608 3ffa4677180f6228 3ff44e92d09e45b0 bf927c499a7ac580 bff0b919bb8eb5e6 3fcdb2fa482f26d0 3fee09a58eac09d4 bffad463211950f0 bff2efa9c70d05fc bfffd4706f04fd48 3ffa1311af9eb046 bff68c0ba1db9b3e bfdaf5dd12250068 bfef13db60585d4c bfff833d532165e4 3ff68a9e274ec494 3fd4f0f895b4c1c8 3fe8a3585089f524 bfdf25d166d6e3b0 bfd09fb5245e4318 3fa0dd7f9321be00 bfef73c4056e4a40 3fe58357e24b3fd8
arg axis ints 0,2
out float64 3 : bfff833d532165e4 bff0b919bb8eb5e6 bfffd4706f04fd48
case float64/2x3x4-axes1+2
tol 0
in x float64 2,3,4 : 3ff0a4e37ee5516c 3fe16385f0e37608 3ffa4677180f6228 3ff44e92d09e45b0 bf927c499a7ac580 bff0b919bb8eb5e6 3fcdb2fa482f26d0 3fee09a58eac09d4 bffad463211950f0 bff2efa9c70d05fc bfffd4706f04fd48 3ffa1311af9eb046 bff68c0ba1db9b3e bfdaf5dd12250068 bfef13db60585d4c bfff833d532165e4 3ff68a9e274ec494 3fd4f0f895b4c1c8 3fe8a3585089f524 bfdf25d166d6e3b0 bfd09fb5245e4318 3fa0dd7f9321be00 bfef73c4056e4a40 3fe58357e24b3fd8
arg axis ints 1,2
out float64 2 : bfffd4706f04fd48 bfff833d532165e4
case float64/2x3x4-axes0+1
tol 0
in x float64 2,3,4 : 3ff0a4e37ee5516c 3fe16385f0e37608 3ffa4677180f6228 3ff44e92d09e45b0 bf927c499a7ac580 bff0b919bb8eb5e6 3fcdb2fa482f26d0 3fee09a58eac09d4 bffad463211950f0 bff2efa9c70d05fc bfffd4706f04fd48 3ffa1311af9eb046 bff68c0ba1db9b3e bfdaf5dd12250068 bfef13db60585d4c bfff833d532165e4 3ff68a9e274ec494 3fd4f0f895b4c1c8 3fe8a3585089f524 bfdf25d166d6e3b0 bfd09fb5245e4318 3fa0dd7f9321be00 bfef73c4056e4a40 3fe58357e24b3fd8
arg axis ints 0,1
out float64 4 : bffad463211950f0 bff2efa9c70d05fc bfffd4706f04fd48 bfff833d532165e4
case float64/2x3x4-axes0+1+2
tol 0
in x float64 2,3,4 : 3ff0a4e37ee5516c 3fe16385f0e37608 3ffa4677180f6228 3ff44e92d09e45b0 bf927c499a7ac580 bff0b919bb8eb5e6 3fcdb2fa482f26d0 3fee09a58eac09d4 bffad463211950f0 bff2efa9c70d05fc bfffd4706f04fd48 3ffa1311af9eb046 bff68c0ba1db9b3e bfdaf5dd12250068 bfef13db60585d4c bfff833d532165e4 3ff68a9e274ec494 3fd4f0f895b4c1c8 3fe8a3585089f524 bfdf25d166d6e3b0 bfd09fb5245e4318 3fa0dd7f9321be00 bfef73c4056e4a40 3fe58357e24b3fd8
arg axis ints 0,1,2
out float64 - : bfffd4706f04fd48
case float64/2x3x4-axes
tol 0
in x float64 2,3,4 : 3ff0a4e37ee5516c 3fe16385f0e37608 3ffa4677180f6228 3ff44e92d09e45b0 bf927c499a7ac580 bff0b919bb8eb5e6 3fcdb2fa482f26d0 3fee09a58eac09d4 bffad463211950f0 bff2efa9c70d05fc bfffd4706f04fd48 3ffa1311af9eb046 bff68c0ba1db9b3e bfdaf5dd12250068 bfef13db60585d4c bfff833d532165e4 3ff68a9e274ec494 3fd4f0f895b4c1c8 3fe8a3585089f524 bfdf25d166d6e3b0 bfd09fb5245e4318 3fa0dd7f9321be00 bfef73c4056e4a40 3fe58357e24b3fd8
arg axis ints -
out float64 2,3,4 : 3ff0a4e37ee5516c 3fe16385f0e37608 3ffa4677180f6228 3ff44e92d09e45b0 bf927c499a7ac580 bff0b919bb8eb5e6 3fcdb2fa482f26d0 3fee09a58eac09d4 bffad463211950f0 bff2efa9c70d05fc bfffd4706f04fd48 3ffa1311af9eb046 bff68c0ba1db9b3e bfdaf5dd12250068 bfef13db60585d4c bfff833d532165e4 3ff68a9e274ec494 3fd4f0f895b4c1c8 3fe8a3585089f524 bfdf25d166d6e3b0 bfd09fb5245e4318 3fa0dd7f9321be00 bfef73c4056e4a40 3fe58357e24b3fd8
case float64/2x3x4-axis1-keepdims
tol 0
in x float64 2,3,4 : 3ff0a4e37ee5516c 3fe16385f0e37608 3ffa4677180f6228 3ff44e92d09e45b0 bf927c499a7ac580 bff0b919bb8eb5e6 3fcdb2fa482f26d0 3fee09a58eac09d4 bffad463211950f0 bff2efa9c70d05fc bfffd4706f04fd48 3ffa1311af9eb046 bff68c0ba1db9b3e bfdaf5dd12250068 bfef13db60585d4c bfff833d532165e4 3ff68a9e274ec494 3fd4f0f895b4c1c8 3fe8a3585089f524 bfdf25d166d6e3b0 bfd09fb5245e4318 3fa0dd7f9321be00 bfef73c4056e4a40 3fe58357e24b3fd8
arg axis int 1
arg keepdims bool 1
out float64 2,1,4 : bffad463211950f0 bff2efa9c70d05fc bfffd4706f04fd48 3fee09a58eac09d4 bff68c0ba1db9b3e bfdaf5dd12250068 bfef73c4056e4a40 bfff833d532165e4
case float64/2x3x4-all-keepdims
tol 0
in x float64 2,3,4 : 3ff0a4e37ee5516c 3fe16385f0e37608 3ffa4677180f6228 3ff44e92d09e45b0 bf927c499a7ac580 bff0b919bb8eb5e6 3fcdb2fa482f26d0 3fee09a58eac09d4 bffad463211950f0 bff2efa9c70d05fc bfffd4706f04fd48 3ffa1311af9eb046 bff68c0ba1db9b3e bfdaf5dd12250068 bfef13db60585d4c bfff833d532165e4 3ff68a9e274ec494 3fd4f0f895b4c1c8 3fe8a3585089f524 bfdf25d166d6e3b0 bfd09fb5245e4318 3fa0dd7f9321be00 bfef73c4056e4a40 3fe58357e24b3fd8
arg keepdims bool 1
out float64 1,1,1 : bfffd4706f04fd48
case float64/2x3x4-axes-keepdims
tol 0
in x float64 2,3,4 : 3ff0a4e37ee5516c 3fe16385f0e37608 3ffa4677180f6228 3ff44e92d09e45b0 bf927c499a7ac580 bff0b919bb8eb5e6 3fcdb2fa482f26d0 3fee09a58eac09d4 bffad463211950f0 bff2efa9c70d05fc bfffd4706f04fd48 3ffa1311af9eb046 bff68c0ba1db9b3e bfdaf5dd12250068 bfef13db60585d4c bfff833d532165e4 3ff68a9e274ec494 3fd4f0f895b4c1c8 3fe8a3585089f524 bfdf25d166d6e3b0 bfd09fb5245e4318 3fa0dd7f9321be00 bfef73c4056e4a40 3fe58357e24b3fd8
arg axis ints 0,2
arg keepdims bool 1
out float64 1,3,1 : bfff833d532165e4 bff0b919bb8eb5e6 bfffd4706f04fd48
case float64/3x1-all
tol 0
in x float64 3,1 : 3ff7c86f819efaf6 bfd6d70333822ef0 bff583c787367fb0
arg axis none
out float64 - : bff583c787367fb0
case float64/3x1-axis0
tol 0
in x float64 3,1 : 3ff7c86f819efaf6 bfd6d70333822ef0 bff583c787367fb0
arg axis int 0
out float64 1 : bff583c787367fb0
case float64/3x1-axis1
tol 0
in x float64 3,1 : 3ff7c86f819efaf6 bfd6d70333822ef0 bff583c787367fb0
arg axis int 1
out float64 3 : 3ff7c86f819efaf6 bfd6d70333822ef0 bff583c787367fb0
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
in x float64 - : 3fd33b2486519cb0
arg axis none
out float64 - : 3fd33b2486519cb0
case float32/zeros-among-3
tol 0
in x float32 3 : 00000000 3f7eb531 3dd5baef
out float32 - : 00000000
case float32/nan-among-3
tol 0
in x float32 3 : 80000000 bf7eb531 7fc00000
out float32 - : 7fc00000
case float32/zeros-among-8
tol 0
in x float32 8 : 00000000 3ec461ed 3ee85a0a 3fa985d6 3ff343bf 00000000 3f0411ab 3d06ebc0
out float32 - : 00000000
case float32/nan-among-8
tol 0
in x float32 8 : 80000000 3ec461ed bee85a0a 3fa985d6 3ff343bf 00000000 7fc00000 3d06ebc0
out float32 - : 7fc00000
case float32/zeros-among-17
tol 0
in x float32 17 : 3fcde4fe 3f89533e 3e91e676 3f4939e7 00000000 3f9cdb21 3e3c300d 00000000 3ebaa178 00000000 3e38bb95 00000000 3f8c57cd 00000000 00000000 3ec57986 3f979b0c
out float32 - : 00000000
case float32/nan-among-17
tol 0
in x float32 17 : bfcde4fe 3f89533e 3e91e676 bf4939e7 00000000 3f9cdb21 be3c300d 80000000 bebaa178 80000000 3e38bb95 00000000 3f8c57cd 00000000 7fc00000 3ec57986 3f979b0c
out float32 - : 7fc00000
case float32/zeros-among-64
tol 0
in x float32 64 : 3f765fbf 00000000 00000000 3f825c7d 00000000 3feba74c 3f52a7ec 00000000 3f5f3581 3f1d784a 00000000 3fc51fee 00000000 00000000 00000000 3f0e4b35 3ced2a70 3e79ebb6 3fda2fa9 3eafab12 3f65d059 3e4752ae 3f8df382 3fa52882 3f8bdfbd 3f4740f7 3fb45524 3ff95605 3fb7dfc3 00000000 3ff14041 00000000 3fa42957 3fe9e234 3e356a2f 00000000 3fd2ebdf 00000000 3fd4fa85 3ff55a60 3f4e00fd 3f7e6c2c 00000000 00000000 3e0f452e 00000000 00000000 3fc35d86 3f09108b 3fd6466f 3d8a68a6 3dc93d17 3f88ddae 3f0fd352 3f9c29a2 00000000 00000000 00000000 3fd51fe6 00000000 3f1401db 00000000 00000000 3eb68a50
out float32 - : 00000000
case float32/nan-among-64
tol 0
in x float32 64 : bf765fbf 80000000 00000000 bf825c7d 00000000 3feba74c bf52a7ec 00000000 bf5f3581 3f1d784a 80000000 bfc51fee 80000000 00000000 00000000 bf0e4b35 3ced2a70 3e79ebb6 bfda2fa9 3eafab12 3f65d059 3e4752ae bf8df382 3fa52882 bf8bdfbd 3f4740f7 3fb45524 bff95605 3fb7dfc3 00000000 bff14041 00000000 bfa42957 bfe9e234 3e356a2f 80000000 3fd2ebdf 00000000 bfd4fa85 3ff55a60 7fc00000 bf7e6c2c 00000000 00000000 be0f452e 80000000 80000000 bfc35d86 3f09108b bfd6466f bd8a68a6 3dc93d17 bf88ddae 3f0fd352 bf9c29a2 00000000 80000000 80000000 3fd51fe6 00000000 bf1401db 00000000 00000000 3eb68a50
out float32 - : 7fc00000
case float32/zeros-among-200
tol 0
in x float32 200 : 3ff6c8fd 3f71e51c 00000000 3f2b8e19 3fa23702 00000000 3ffcffc9 00000000 3fb78073 00000000 00000000 3fc8e383 3eb7167b 00000000 00000000 3f8c014d 3f9cd96f 00000000 3f66263b 3fdef3fb 3f93691c 3f0f7feb 3f31d993 00000000 00000000 3fd4895a 3ee93ef4 3f1be441 3fea5b33 00000000 3fab81f2 00000000 00000000 3ffb38ed 3e9fa843 00000000 3fde7f2c 00000000 3fbaa52c 3fae747c 3f3c07bc 00000000 00000000 3fafc880 3f05ee01 00000000 3ea9d26d 3e1f9b27 00000000 3f940e1f 3e6e6423 00000000 3f33e99a 3f053283 00000000 00000000 00000000 3faf16ae 3fe1349c 3f35ba5c 00000000 3fdb5c9c 00000000 00000000 3f67a13d 00000000 3fc4cb60 00000000 3cb79b12 3f8fb96f 00000000 3fdb1821 3e5879de 3ffa5e9c 3fd9d4d3 3f037207 3ff1170e 3fe3b03d 00000000 3f0cb385 3fc2cea1 00000000 3f38f109 3f8c361a 00000000 3fba0992 00000000 3fc2c633 3f1e052d 00000000 3ca6d93a 3fe19c00 3e501914 00000000 00000000 3fd6806b 3f507652 3f3b64e5 00000000 00000000 00000000 00000000 00000000 3f80ac85 3e19f5aa 3d2fd067 3f856973 3f14ceaf 3ff0b845 3fd8eabb 00000000 00000000 00000000 3f5b2a4c 3eb715fb 00000000 3fe536e9 3f81d360 3fb6b73d 00000000 00000000 3f194fba 00000000 3f43aa8b 3fdd4738 00000000 00000000 3ffbeee1 00000000 3f26616d 3f7b1507 3d5ffdb5 3ff4450c 3f990fcf 3f6cafd3 3f952c32 3fa77208 3efb18ad 3f38b3a8 00000000 3f1e54db 00000000 3f03da62 3fe0b1df 3def6adf 3fd98a70 00000000 3e8871e7 3fd4db58 00000000 3fd701a0 3f6c95df 3f270470 3ece039a 3fe33812 3f4e7654 3fa9d66d 3f411964 3f749f2f 00000000 3e4d96aa 3f1bf41d 3b81cfa9 3f6dcb54 3fb11510 3f8c6366 3f459b5c 3e52e786 00000000 3fb34316 3f3768a2 00000000 3efbb897 00000000 3f9202df 3f41ecae 00000000 00000000 00000000 3fdf9a38 3f8dea8f 3f01ac9c 3f6c5f6f 3fe7589b 3f9b5b31 3fa31a23 3ffe0c96 00000000 3fb21a42 00000000 3fafa7df 3e87bff4 3fa8b21a 3f73dfa5 3fb90d65 00000000 00000000 3cad01af 3f5929d4 00000000
out float32 - : 00000000
case float32/nan-among-200
tol 0
in x float32 200 : bff6c8fd bf71e51c 00000000 bf2b8e19 bfa23702 00000000 bffcffc9 00000000 3fb78073 00000000 00000000 3fc8e383 beb7167b 80000000 00000000 bf8c014d 3f9cd96f 80000000 3f66263b bfdef3fb 3f93691c 3f0f7feb 3f31d993 00000000 00000000 bfd4895a bee93ef4 bf1be441 bfea5b33 00000000 3fab81f2 00000000 80000000 3ffb38ed 3e9fa843 00000000 bfde7f2c 00000000 3fbaa52c bfae747c 3f3c07bc 80000000 80000000 3fafc880 3f05ee01 00000000 3ea9d26d be1f9b27 80000000 3f940e1f be6e6423 80000000 bf33e99a bf053283 00000000 00000000 00000000 bfaf16ae 3fe1349c bf35ba5c 00000000 bfdb5c9c 80000000 00000000 bf67a13d 00000000 bfc4cb60 00000000 bcb79b12 3f8fb96f 80000000 3fdb1821 3e5879de bffa5e9c 3fd9d4d3 bf037207 bff1170e 3fe3b03d 80000000 bf0cb385 3fc2cea1 00000000 3f38f109 bf8c361a 00000000 3fba0992 00000000 3fc2c633 7fc00000 80000000 3ca6d93a bfe19c00 3e501914 00000000 80000000 3fd6806b bf507652 3f3b64e5 00000000 00000000 00000000 00000000 00000000 bf80ac85 be19f5aa bd2fd067 bf856973 3f14ceaf 3ff0b845 bfd8eabb 00000000 00000000 00000000 3f5b2a4c beb715fb 80000000 bfe536e9 bf81d360 3fb6b73d 00000000 00000000 bf194fba 80000000 3f43aa8b 3fdd4738 80000000 00000000 3ffbeee1 00000000 bf26616d 3f7b1507 bd5ffdb5 bff4450c 3f990fcf bf6cafd3 3f952c32 3fa77208 3efb18ad bf38b3a8 80000000 3f1e54db 80000000 3f03da62 bfe0b1df 3def6adf 3fd98a70 00000000 3e8871e7 3fd4db58 00000000 bfd701a0 3f6c95df bf270470 bece039a bfe33812 bf4e7654 3fa9d66d 3f411964 bf749f2f 80000000 be4d96aa bf1bf41d bb81cfa9 3f6dcb54 3fb11510 bf8c6366 3f459b5c 3e52e786 80000000 3fb34316 bf3768a2 80000000 3efbb897 80000000 bf9202df bf41ecae 80000000 00000000 80000000 3fdf9a38 bf8dea8f 3f01ac9c bf6c5f6f 3fe7589b 3f9b5b31 3fa31a23 bffe0c96 00000000 3fb21a42 00000000 bfafa7df be87bff4 3fa8b21a 3f73dfa5 3fb90d65 00000000 00000000 3cad01af bf5929d4 00000000
out float32 - : 7fc00000
case float64/zeros-among-3
tol 0
in x float64 3 : 0000000000000000 0000000000000000 3ffc7e19f181a650
out float64 - : 0000000000000000
case float64/nan-among-3
tol 0
in x float64 3 : 0000000000000000 7ff8000000000000 3ffc7e19f181a650
out float64 - : 7ff8000000000000
case float64/zeros-among-8
tol 0
in x float64 8 : 3fef62c6194286b4 3ff1aece8ce0af2c 3ff8cc08b35c1556 0000000000000000 0000000000000000 3fda7c2669befe70 0000000000000000 3ff472ead71ebd34
out float64 - : 0000000000000000
case float64/nan-among-8
tol 0
in x float64 8 : bfef62c6194286b4 bff1aece8ce0af2c 3ff8cc08b35c1556 8000000000000000 0000000000000000 7ff8000000000000 0000000000000000 3ff472ead71ebd34
out float64 - : 7ff8000000000000
case float64/zeros-among-17
tol 0
in x float64 17 : 0000000000000000 0000000000000000 0000000000000000 3ff98c2a72748400 3fc465b7ffa4a970 0000000000000000 0000000000000000 3fe752f0bd2eddac 3ff6286516019570 0000000000000000 3ff866b070809b2c 3ffc02afa35f79c6 3fdb2fa72fe7ff70 3ff671e565ec6ecc 3fd31f961a8c10e0 3ff10cc071a7998c 3ff50ab8b33cb044
out float64 - : 0000000000000000
case float64/nan-among-17
tol 0
in x float64 17 : 0000000000000000 8000000000000000 8000000000000000 bff98c2a72748400 bfc465b7ffa4a970 0000000000000000 0000000000000000 3fe752f0bd2eddac bff6286516019570 0000000000000000 3ff866b070809b2c 3ffc02afa35f79c6 3fdb2fa72fe7ff70 bff671e565ec6ecc 7ff8000000000000 3ff10cc071a7998c 3ff50ab8b33cb044
out float64 - : 7ff8000000000000
case float64/zeros-among-64
tol 0
in x float64 64 : 0000000000000000 3fdf5ca21e541bd0 0000000000000000 3ffbdfda6237ff74 0000000000000000 0000000000000000 3ff2fb7aa2c14304 3fe0847e438fe43c 0000000000000000 0000000000000000 3fe765ad86f0eebc 0000000000000000 3ff4faed15958970 3ff59379060a96c4 3fefbb376b9ed694 3fe0b7540fd7ae3c 0000000000000000 3ff0c38940c8c4ba 0000000000000000 3ff038bf97c55e86 3fe987fe988f4394 3ff8dbfce558ae92 3fee3d041fbe5d54 3ff75a0a69367244 3ffd987385a8dda2 0000000000000000 0000000000000000 0000000000000000 3fc92d4d271b4b30 0000000000000000 0000000000000000 3ff14210dee7f1b2 3ff1e3ce32fc38c6 3ff4c65bbf6d6098 3fde809019f965b8 3ff757ef5b66b8d4 3ffeaf83c54dd312 0000000000000000 0000000000000000 3ff084e5805b5384 3ffcbfe3636b5a1a 3fea19db865560b4 0000000000000000 3feddad6f4b48258 3fea44c55c200830 3ff0a520c71c2d44 0000000000000000 0000000000000000 3fb136f5e55e7160 3ffa113ca1478040 3fff5c026dddcd86 3ff07c320aeae352 3ff8462a4d6c8d2a 0000000000000000 3ff04fea774e05de 3fc977ce5a95c6a0 3fff62e929d40362 0000000000000000 3fead5e0b99b0840 0000000000000000 3fddb61f3b7bae58 3ffdfc76c023dcbe 3fdcdef584ec7878 3ff2d6f81ebf8124
out float64 - : 0000000000000000
case float64/nan-among-64
tol 0
in x float64 64 : 0000000000000000 bfdf5ca21e541bd0 0000000000000000 3ffbdfda6237ff74 8000000000000000 0000000000000000 bff2fb7aa2c14304 bfe0847e438fe43c 8000000000000000 0000000000000000 bfe765ad86f0eebc 0000000000000000 bff4faed15958970 bff59379060a96c4 bfefbb376b9ed694 3fe0b7540fd7ae3c 8000000000000000 3ff0c38940c8c4ba 8000000000000000 3ff038bf97c55e86 3fe987fe988f4394 3ff8dbfce558ae92 3fee3d041fbe5d54 3ff75a0a69367244 7ff8000000000000 8000000000000000 8000000000000000 0000000000000000 3fc92d4d271b4b30 0000000000000000 0000000000000000 3ff14210dee7f1b2 3ff1e3ce32fc38c6 bff4c65bbf6d6098 3fde809019f965b8 3ff757ef5b66b8d4 3ffeaf83c54dd312 0000000000000000 0000000000000000 3ff084e5805b5384 bffcbfe3636b5a1a bfea19db865560b4 0000000000000000 3feddad6f4b48258 bfea44c55c200830 bff0a520c71c2d44 8000000000000000 0000000000000000 bfb136f5e55e7160 bffa113ca1478040 bfff5c026dddcd86 bff07c320aeae352 3ff8462a4d6c8d2a 0000000000000000 bff04fea774e05de bfc977ce5a95c6a0 3fff62e929d40362 0000000000000000 3fead5e0b99b0840 8000000000000000 3fddb61f3b7bae58 bffdfc76c023dcbe 3fdcdef584ec7878 3ff2d6f81ebf8124
out float64 - : 7ff8000000000000
case float64/zeros-among-200
tol 0
in x float64 200 : 3fe61a18cc6475fc 3ffb7ed4319a8174 0000000000000000 0000000000000000 3ff2bdaf6e7f2bf2 3ff242f51f54f458 3ffaac3281993d22 3fb3895387cee540 3ffcdd6cf1b39f6c 3fcd825095d3bdd0 0000000000000000 0000000000000000 3ffc879252cf728e 0000000000000000 3ff2ab48a15ae0ae 3ffc4ed7dd4fabc2 3fffa005258b94e4 0000000000000000 0000000000000000 3ffd5568b053f9f0 3ffcfd527e4e0e4e 3ff861d20f69a93a 3fd2899f9d1c48c0 3ff0d564a657696a 3fe49680d84b457c 3fb04b9cbd493820 3fea44efe06d8134 0000000000000000 3fe4e6db67cc570c 3ff3dfbeb2e1b8c0 3ff988a3f1925c80 0000000000000000 3fe5c4d5908e6f80 3ff4462f96009e80 3fe6c7cb22abeac8 3ff022053a05855e 3fec67e4dd9ccc54 3ff91dd2c49225fc 3fe6650f7e76e208 0000000000000000 3fe0b794d6797bc8 3fd74a77c3779960 3ff75b7014ab4d5e 3fb7f232edbe0180 0000000000000000 3fe6a46fc927a474 0000000000000000 0000000000000000 3fb9f5111d02a760 3ffe7abd4c3a8f2a 0000000000000000 3fd4ba0e71ac27b8 3fdbb55b188e0498 3fff087530622942 0000000000000000 3fb037d81f145660 0000000000000000 0000000000000000 0000000000000000 3ff4a1bc1cc48bee 3ff5f89e55c89984 0000000000000000 3f97f961f6c53700 3fcf78c426ab5ee0 0000000000000000 0000000000000000 3fe848afc1f62edc 3fd14758992b6430 3ffd729947ec72cc 3fda49af600a2d90 0000000000000000 3ffbbccafb6c66a8 0000000000000000 3fdd0af27a016b70 0000000000000000 0000000000000000 3fe3971e81f1267c 3fdf51d3fd597020 3fea31c6b8b80664 3fc8a98110a145e0 3fbcbb45d3ea19e0 3fe5d54193d00328 3ff2674d3204d73e 3ff7a1ca00dcd7da 0000000000000000 3ffb301d80b812a8 3ff1541bdbf98bb2 3ff559d00ac47abc 3f7a7e338c3c8000 3ffb2a090b6fa6c0 3febf14f80cb4cf0 0000000000000000 0000000000000000 0000000000000000 3ffaaba632ad75a0 3fd48e7d3e9b9f28 0000000000000000 3fc1131e94f49610 3f7b7ad2c218ae00 3fe4aa1acc30760c 3ff64cbe12d5ab50 3fc9027d8bb747b0 3fff4e8baddba66c 0000000000000000 3ff2491801427ebe 3fd56d705b3cb4d8 3fe7dd10987177d0 3f99808d27b10a80 3f78179b9c580400 3ff6a02a36fa8630 3fdfbf99b6c16398 3ff9c51de7e8b204 0000000000000000 3ffa5cd22745be4c 3fda460a14ba9508 0000000000000000 3fecc3ff6d2c9ae8 3fe3a8ae53c48330 3fe6548c1eeb8290 0000000000000000 0000000000000000 0000000000000000 3fffcd5a81808ae6 0000000000000000 3ff1a4814c5ca334 3fc9c64f69d89a90 3fd52fe6d344bbb8 3fe66b5a477669d0 3ffafc237ef6daba 0000000000000000 3fda893673dda4f0 0000000000000000 3fe9149eef720f18 0000000000000000 3fe7cf0cf56a3ee0 3fecf9507688a6a0 3ff365d2678cf56e 0000000000000000 3fff39c5ec4a8816 3fb328194255aae0 3ff5b231cc1971f0 0000000000000000 0000000000000000 3ff56929aaff78d0 0000000000000000 3fc6f81f3f796380 3fe4e17b29a770c8 0000000000000000 3fda57a72a85dde0 3fe085636471773c 0000000000000000 3ff3b6906cb10224 3fddda9acf6290c8 3fdec050512960b0 0000000000000000 0000000000000000 3fb2a171b36431a0 3fdbd6a5f13b8a90 3ff973ac8cba03a0 3fe5f128cd068ab4 0000000000000000 3fa83e01787e0f80 0000000000000000 3ff3a5cb57cf4a0e 0000000000000000 3fd47ac1e67be468 3ffea2508f2245c8 0000000000000000 0000000000000000 3ffd9dc6606fdeda 0000000000000000 0000000000000000 3ff4e726aa5e10c8 3ff5e4adba257ccc 3ffd8dad97ebb194 0000000000000000 3ff5a5f57c305e24 3fece2e5837bf9c8 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 3fd351043cb6df10 3fd502a0452cb4f0 0000000000000000 3f7e70fcdea1aa00 3ffab0429511adf4 3ff0b1bab46d1e40 3ff3e577bc48d356 0000000000000000 3ff15c60ea17243e 0000000000000000 3febcd88b5f58d44 0000000000000000 3ff06398dc8d397e 0000000000000000 3ff90e592bd8041a 0000000000000000 0000000000000000
out float64 - : 0000000000000000
case float64/nan-among-200
tol 0
in x float64 200 : 3fe61a18cc6475fc 3ffb7ed4319a8174 8000000000000000 0000000000000000 bff2bdaf6e7f2bf2 bff242f51f54f458 bffaac3281993d22 bfb3895387cee540 3ffcdd6cf1b39f6c 3fcd825095d3bdd0 8000000000000000 8000000000000000 3ffc879252cf728e 0000000000000000 bff2ab48a15ae0ae 3ffc4ed7dd4fabc2 3fffa005258b94e4 8000000000000000 8000000000000000 3ffd5568b053f9f0 bffcfd527e4e0e4e 3ff861d20f69a93a bfd2899f9d1c48c0 3ff0d564a657696a 3fe49680d84b457c bfb04b9cbd493820 3fea44efe06d8134 0000000000000000 3fe4e6db67cc570c 3ff3dfbeb2e1b8c0 3ff988a3f1925c80 8000000000000000 3fe5c4d5908e6f80 3ff4462f96009e80 bfe6c7cb22abeac8 3ff022053a05855e bfec67e4dd9ccc54 bff91dd2c49225fc bfe6650f7e76e208 8000000000000000 bfe0b794d6797bc8 7ff8000000000000 3ff75b7014ab4d5e 3fb7f232edbe0180 0000000000000000 3fe6a46fc927a474 8000000000000000 0000000000000000 3fb9f5111d02a760 3ffe7abd4c3a8f2a 8000000000000000 3fd4ba0e71ac27b8 3fdbb55b188e0498 3fff087530622942 0000000000000000 bfb037d81f145660 8000000000000000 0000000000000000 0000000000000000 bff4a1bc1cc48bee bff5f89e55c89984 0000000000000000 3f97f961f6c53700 3fcf78c426ab5ee0 0000000000000000 0000000000000000 bfe848afc1f62edc bfd14758992b6430 bffd729947ec72cc 3fda49af600a2d90 0000000000000000 bffbbccafb6c66a8 0000000000000000 3fdd0af27a016b70 8000000000000000 8000000000000000 3fe3971e81f1267c 3fdf51d3fd597020 3fea31c6b8b80664 3fc8a98110a145e0 bfbcbb45d3ea19e0 bfe5d54193d00328 3ff2674d3204d73e bff7a1ca00dcd7da 0000000000000000 bffb301d80b812a8 3ff1541bdbf98bb2 bff559d00ac47abc 3f7a7e338c3c8000 3ffb2a090b6fa6c0 bfebf14f80cb4cf0 8000000000000000 0000000000000000 0000000000000000 3ffaaba632ad75a0 3fd48e7d3e9b9f28 8000000000000000 bfc1131e94f49610 bf7b7ad2c218ae00 bfe4aa1acc30760c bff64cbe12d5ab50 3fc9027d8bb747b0 bfff4e8baddba66c 8000000000000000 bff2491801427ebe bfd56d705b3cb4d8 bfe7dd10987177d0 3f99808d27b10a80 3f78179b9c580400 bff6a02a36fa8630 3fdfbf99b6c16398 bff9c51de7e8b204 0000000000000000 3ffa5cd22745be4c 3fda460a14ba9508 0000000000000000 bfecc3ff6d2c9ae8 3fe3a8ae53c48330 bfe6548c1eeb8290 0000000000000000 0000000000000000 0000000000000000 3fffcd5a81808ae6 0000000000000000 bff1a4814c5ca334 3fc9c64f69d89a90 3fd52fe6d344bbb8 3fe66b5a477669d0 bffafc237ef6daba 8000000000000000 bfda893673dda4f0 0000000000000000 3fe9149eef720f18 0000000000000000 3fe7cf0cf56a3ee0 3fecf9507688a6a0 3ff365d2678cf56e 0000000000000000 bfff39c5ec4a8816 bfb328194255aae0 3ff5b231cc1971f0 0000000000000000 8000000000000000 bff56929aaff78d0 0000000000000000 bfc6f81f3f796380 bfe4e17b29a770c8 0000000000000000 3fda57a72a85dde0 bfe085636471773c 0000000000000000 3ff3b6906cb10224 bfddda9acf6290c8 bfdec050512960b0 0000000000000000 8000000000000000 3fb2a171b36431a0 3fdbd6a5f13b8a90 bff973ac8cba03a0 3fe5f128cd068ab4 0000000000000000 3fa83e01787e0f80 0000000000000000 bff3a5cb57cf4a0e 0000000000000000 3fd47ac1e67be468 bffea2508f2245c8 0000000000000000 8000000000000000 3ffd9dc6606fdeda 0000000000000000 0000000000000000 3ff4e726aa5e10c8 bff5e4adba257ccc 3ffd8dad97ebb194 8000000000000000 3ff5a5f57c305e24 bfece2e5837bf9c8 8000000000000000 0000000000000000 8000000000000000 0000000000000000 0000000000000000 3fd351043cb6df10 bfd502a0452cb4f0 0000000000000000 bf7e70fcdea1aa00 bffab0429511adf4 3ff0b1bab46d1e40 bff3e577bc48d356 0000000000000000 3ff15c60ea17243e 0000000000000000 bfebcd88b5f58d44 0000000000000000 bff06398dc8d397e 8000000000000000 3ff90e592bd8041a 8000000000000000 0000000000000000
out float64 - : 7ff8000000000000
"""
