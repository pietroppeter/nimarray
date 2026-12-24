## NumPy's values for `argmax`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const argmaxCases* = """
nimarray-reference 1
numpy 2.5.5
function argmax
case bool/n1
tol 0
in x bool 1 : 1
out int64 - : 0
case bool/n2
tol 0
in x bool 2 : 1 0
out int64 - : 0
case bool/n9
tol 0
in x bool 9 : 1 0 1 0 0 0 0 1 1
out int64 - : 0
case bool/n100
tol 0
in x bool 100 : 0 0 1 1 1 1 1 0 0 1 0 1 1 1 1 0 0 1 1 0 0 0 0 1 0 0 0 1 1 1 0 1 0 1 0 1 0 1 1 0 0 1 1 0 0 1 0 1 1 1 1 1 0 1 1 0 0 1 1 0 0 1 0 0 0 1 0 1 0 1 0 0 0 0 0 0 1 0 1 0 1 0 0 0 0 1 1 1 0 0 0 0 1 1 0 0 1 1 0 0
out int64 - : 2
case bool/special
tol 0
in x bool 6 : 1 0 0 1 1 0
out int64 - : 0
case bool/all-equal
tol 0
in x bool 5 : 1 1 1 1 1
out int64 - : 0
case bool/3x4-all
tol 0
in x bool 3,4 : 1 1 0 0 0 1 0 1 1 0 0 1
arg axis none
out int64 - : 0
case bool/3x4-axis0
tol 0
in x bool 3,4 : 1 1 0 0 0 1 0 1 1 0 0 1
arg axis int 0
out int64 4 : 0 0 0 1
case bool/3x4-axis1
tol 0
in x bool 3,4 : 1 1 0 0 0 1 0 1 1 0 0 1
arg axis int 1
out int64 3 : 0 1 0
case bool/3x4-axis-1
tol 0
in x bool 3,4 : 1 1 0 0 0 1 0 1 1 0 0 1
arg axis int -1
out int64 3 : 0 1 0
case bool/2x3x4-all
tol 0
in x bool 2,3,4 : 1 0 0 1 1 1 1 1 0 1 1 0 0 0 1 1 0 1 1 0 0 0 0 0
arg axis none
out int64 - : 0
case bool/2x3x4-axis0
tol 0
in x bool 2,3,4 : 1 0 0 1 1 1 1 1 0 1 1 0 0 0 1 1 0 1 1 0 0 0 0 0
arg axis int 0
out int64 3,4 : 0 0 1 0 0 0 0 0 0 0 0 0
case bool/2x3x4-axis1
tol 0
in x bool 2,3,4 : 1 0 0 1 1 1 1 1 0 1 1 0 0 0 1 1 0 1 1 0 0 0 0 0
arg axis int 1
out int64 2,4 : 0 1 1 0 0 1 0 0
case bool/2x3x4-axis2
tol 0
in x bool 2,3,4 : 1 0 0 1 1 1 1 1 0 1 1 0 0 0 1 1 0 1 1 0 0 0 0 0
arg axis int 2
out int64 2,3 : 0 0 1 2 1 0
case bool/3x1-all
tol 0
in x bool 3,1 : 1 0 0
arg axis none
out int64 - : 0
case bool/3x1-axis0
tol 0
in x bool 3,1 : 1 0 0
arg axis int 0
out int64 1 : 0
case bool/3x1-axis1
tol 0
in x bool 3,1 : 1 0 0
arg axis int 1
out int64 3 : 0 0 0
case bool/2x0x3-axis0
tol 0
in x bool 2,0,3 :
arg axis int 0
out int64 0,3 :
case bool/2x0x3-axis2
tol 0
in x bool 2,0,3 :
arg axis int 2
out int64 2,0 :
case bool/scalar-all
tol 0
in x bool - : 1
arg axis none
out int64 - : 0
case bool/2x3x4-axis1-keepdims
tol 0
in x bool 2,3,4 : 1 1 1 0 1 1 1 1 1 1 1 0 1 0 1 1 0 0 0 1 0 1 0 1
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 0 0 0 1 0 2 0 0
case bool/2x3x4-all-keepdims
tol 0
in x bool 2,3,4 : 1 1 1 0 1 1 1 1 1 1 1 0 1 0 1 1 0 0 0 1 0 1 0 1
arg keepdims bool 1
out int64 1,1,1 : 0
case bool/2x3x4-whole-all
tol 0
in x bool 2,3,4 : 1 1 1 0 1 1 1 1 1 1 1 0 1 0 1 1 0 0 0 1 0 1 0 1
arg view str whole
arg axis none
out int64 - : 0
case bool/2x3x4-whole-axis0
tol 0
in x bool 2,3,4 : 1 1 1 0 1 1 1 1 1 1 1 0 1 0 1 1 0 0 0 1 0 1 0 1
arg view str whole
arg axis int 0
out int64 3,4 : 0 0 0 1 0 0 0 0 0 0 0 1
case bool/2x3x4-reversed-all
tol 0
in x bool 2,3,4 : 1 1 1 0 1 1 1 1 1 1 1 0 1 0 1 1 0 0 0 1 0 1 0 1
arg view str reversed
arg axis none
out int64 - : 0
case bool/2x3x4-reversed-axis0
tol 0
in x bool 2,3,4 : 1 1 1 0 1 1 1 1 1 1 1 0 1 0 1 1 0 0 0 1 0 1 0 1
arg view str reversed
arg axis int 0
out int64 3,4 : 0 1 0 0 1 1 1 0 1 0 1 0
case bool/2x3x4-every-second-all
tol 0
in x bool 2,3,4 : 1 1 1 0 1 1 1 1 1 1 1 0 1 0 1 1 0 0 0 1 0 1 0 1
arg view str every-second
arg axis none
out int64 - : 0
case bool/2x3x4-every-second-axis0
tol 0
in x bool 2,3,4 : 1 1 1 0 1 1 1 1 1 1 1 0 1 0 1 1 0 0 0 1 0 1 0 1
arg view str every-second
arg axis int 0
out int64 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
case bool/2x3x4-transposed-all
tol 0
in x bool 2,3,4 : 1 1 1 0 1 1 1 1 1 1 1 0 1 0 1 1 0 0 0 1 0 1 0 1
arg view str transposed
arg axis none
out int64 - : 0
case bool/2x3x4-transposed-axis0
tol 0
in x bool 2,3,4 : 1 1 1 0 1 1 1 1 1 1 1 0 1 0 1 1 0 0 0 1 0 1 0 1
arg view str transposed
arg axis int 0
out int64 3,2 : 0 0 0 3 0 1
case int8/n1
tol 0
in x int8 1 : 127
out int64 - : 0
case int8/n2
tol 0
in x int8 2 : 127 -128
out int64 - : 0
case int8/n9
tol 0
in x int8 9 : 127 -128 87 56 -64 -28 -65 -57 -5
out int64 - : 0
case int8/n100
tol 0
in x int8 100 : 127 -128 68 -91 87 -18 36 2 -49 -26 24 -41 -71 -81 53 91 93 61 28 -69 51 -14 -60 -46 96 -36 30 62 29 -23 -1 -95 31 -71 23 50 -18 92 -92 91 60 73 84 -71 20 -91 -85 46 -7 -18 -4 -65 51 -30 41 -60 61 87 40 -1 47 -56 16 -15 -67 -100 13 83 -54 -17 -63 -58 -50 74 83 -29 -34 -53 -84 0 2 -45 -56 -41 -29 -95 23 97 2 -36 3 -66 100 3 38 96 -47 -25 -27 -99
out int64 - : 0
case int8/special
tol 0
in x int8 12 : 3 0 127 1 3 -128 0 2 127 1 2 3
out int64 - : 2
case int8/all-equal
tol 0
in x int8 5 : 1 1 1 1 1
out int64 - : 0
case int8/3x4-all
tol 0
in x int8 3,4 : 127 -128 75 -9 -90 55 98 87 -36 -97 65 -38
arg axis none
out int64 - : 0
case int8/3x4-axis0
tol 0
in x int8 3,4 : 127 -128 75 -9 -90 55 98 87 -36 -97 65 -38
arg axis int 0
out int64 4 : 0 1 1 1
case int8/3x4-axis1
tol 0
in x int8 3,4 : 127 -128 75 -9 -90 55 98 87 -36 -97 65 -38
arg axis int 1
out int64 3 : 0 2 2
case int8/3x4-axis-1
tol 0
in x int8 3,4 : 127 -128 75 -9 -90 55 98 87 -36 -97 65 -38
arg axis int -1
out int64 3 : 0 2 2
case int8/2x3x4-all
tol 0
in x int8 2,3,4 : 127 -128 45 -72 10 -72 -78 98 96 -34 -58 -89 41 76 79 -12 48 69 59 -63 86 -24 -1 -2
arg axis none
out int64 - : 0
case int8/2x3x4-axis0
tol 0
in x int8 2,3,4 : 127 -128 45 -72 10 -72 -78 98 96 -34 -58 -89 41 76 79 -12 48 69 59 -63 86 -24 -1 -2
arg axis int 0
out int64 3,4 : 0 1 1 1 1 1 1 0 0 1 1 1
case int8/2x3x4-axis1
tol 0
in x int8 2,3,4 : 127 -128 45 -72 10 -72 -78 98 96 -34 -58 -89 41 76 79 -12 48 69 59 -63 86 -24 -1 -2
arg axis int 1
out int64 2,4 : 0 2 0 1 2 0 0 2
case int8/2x3x4-axis2
tol 0
in x int8 2,3,4 : 127 -128 45 -72 10 -72 -78 98 96 -34 -58 -89 41 76 79 -12 48 69 59 -63 86 -24 -1 -2
arg axis int 2
out int64 2,3 : 0 3 0 2 1 0
case int8/3x1-all
tol 0
in x int8 3,1 : 127 -128 55
arg axis none
out int64 - : 0
case int8/3x1-axis0
tol 0
in x int8 3,1 : 127 -128 55
arg axis int 0
out int64 1 : 0
case int8/3x1-axis1
tol 0
in x int8 3,1 : 127 -128 55
arg axis int 1
out int64 3 : 0 0 0
case int8/2x0x3-axis0
tol 0
in x int8 2,0,3 :
arg axis int 0
out int64 0,3 :
case int8/2x0x3-axis2
tol 0
in x int8 2,0,3 :
arg axis int 2
out int64 2,0 :
case int8/scalar-all
tol 0
in x int8 - : 127
arg axis none
out int64 - : 0
case int8/2x3x4-axis1-keepdims
tol 0
in x int8 2,3,4 : 127 -128 81 26 -36 -84 66 -39 52 80 -32 -42 96 14 -97 -20 75 -81 -18 65 -16 23 -1 53
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 0 2 0 0 0 2 2 1
case int8/2x3x4-all-keepdims
tol 0
in x int8 2,3,4 : 127 -128 81 26 -36 -84 66 -39 52 80 -32 -42 96 14 -97 -20 75 -81 -18 65 -16 23 -1 53
arg keepdims bool 1
out int64 1,1,1 : 0
case int8/2x3x4-whole-all
tol 0
in x int8 2,3,4 : 127 -128 81 26 -36 -84 66 -39 52 80 -32 -42 96 14 -97 -20 75 -81 -18 65 -16 23 -1 53
arg view str whole
arg axis none
out int64 - : 0
case int8/2x3x4-whole-axis0
tol 0
in x int8 2,3,4 : 127 -128 81 26 -36 -84 66 -39 52 80 -32 -42 96 14 -97 -20 75 -81 -18 65 -16 23 -1 53
arg view str whole
arg axis int 0
out int64 3,4 : 0 1 0 0 1 1 0 1 0 0 1 1
case int8/2x3x4-reversed-all
tol 0
in x int8 2,3,4 : 127 -128 81 26 -36 -84 66 -39 52 80 -32 -42 96 14 -97 -20 75 -81 -18 65 -16 23 -1 53
arg view str reversed
arg axis none
out int64 - : 12
case int8/2x3x4-reversed-axis0
tol 0
in x int8 2,3,4 : 127 -128 81 26 -36 -84 66 -39 52 80 -32 -42 96 14 -97 -20 75 -81 -18 65 -16 23 -1 53
arg view str reversed
arg axis int 0
out int64 3,4 : 1 0 1 1 0 0 1 0 1 1 0 0
case int8/2x3x4-every-second-all
tol 0
in x int8 2,3,4 : 127 -128 81 26 -36 -84 66 -39 52 80 -32 -42 96 14 -97 -20 75 -81 -18 65 -16 23 -1 53
arg view str every-second
arg axis none
out int64 - : 0
case int8/2x3x4-every-second-axis0
tol 0
in x int8 2,3,4 : 127 -128 81 26 -36 -84 66 -39 52 80 -32 -42 96 14 -97 -20 75 -81 -18 65 -16 23 -1 53
arg view str every-second
arg axis int 0
out int64 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
case int8/2x3x4-transposed-all
tol 0
in x int8 2,3,4 : 127 -128 81 26 -36 -84 66 -39 52 80 -32 -42 96 14 -97 -20 75 -81 -18 65 -16 23 -1 53
arg view str transposed
arg axis none
out int64 - : 0
case int8/2x3x4-transposed-axis0
tol 0
in x int8 2,3,4 : 127 -128 81 26 -36 -84 66 -39 52 80 -32 -42 96 14 -97 -20 75 -81 -18 65 -16 23 -1 53
arg view str transposed
arg axis int 0
out int64 3,2 : 0 0 2 0 1 3
case int16/n1
tol 0
in x int16 1 : 32767
out int64 - : 0
case int16/n2
tol 0
in x int16 2 : 32767 -32768
out int64 - : 0
case int16/n9
tol 0
in x int16 9 : 32767 -32768 34 -29 76 69 25 87 -99
out int64 - : 0
case int16/n100
tol 0
in x int16 100 : 32767 -32768 -17 22 89 -37 -25 -24 -18 68 -91 73 24 98 5 45 9 -28 71 15 -67 15 -59 -81 11 -50 -92 39 12 9 -39 11 -25 -9 18 22 -90 85 -33 -32 79 92 -71 97 -82 -21 9 -34 -4 20 -93 -45 50 -93 54 -24 -18 -16 41 89 16 68 -27 -82 -51 9 92 68 -39 71 65 4 -91 -38 -74 -24 -100 34 -94 14 -6 98 -91 -49 -95 15 85 59 17 36 -78 -23 9 -20 -51 -15 26 44 4 -6
out int64 - : 0
case int16/special
tol 0
in x int16 12 : 3 0 32767 1 3 -32768 0 2 32767 1 2 3
out int64 - : 2
case int16/all-equal
tol 0
in x int16 5 : 1 1 1 1 1
out int64 - : 0
case int16/3x4-all
tol 0
in x int16 3,4 : 32767 -32768 52 44 27 -12 -5 59 95 -70 -25 9
arg axis none
out int64 - : 0
case int16/3x4-axis0
tol 0
in x int16 3,4 : 32767 -32768 52 44 27 -12 -5 59 95 -70 -25 9
arg axis int 0
out int64 4 : 0 1 0 1
case int16/3x4-axis1
tol 0
in x int16 3,4 : 32767 -32768 52 44 27 -12 -5 59 95 -70 -25 9
arg axis int 1
out int64 3 : 0 3 0
case int16/3x4-axis-1
tol 0
in x int16 3,4 : 32767 -32768 52 44 27 -12 -5 59 95 -70 -25 9
arg axis int -1
out int64 3 : 0 3 0
case int16/2x3x4-all
tol 0
in x int16 2,3,4 : 32767 -32768 24 97 28 -75 20 52 83 -19 -93 -31 28 -12 -18 -34 -6 29 -87 -21 -18 36 39 -14
arg axis none
out int64 - : 0
case int16/2x3x4-axis0
tol 0
in x int16 2,3,4 : 32767 -32768 24 97 28 -75 20 52 83 -19 -93 -31 28 -12 -18 -34 -6 29 -87 -21 -18 36 39 -14
arg axis int 0
out int64 3,4 : 0 1 0 0 0 1 0 0 0 1 1 1
case int16/2x3x4-axis1
tol 0
in x int16 2,3,4 : 32767 -32768 24 97 28 -75 20 52 83 -19 -93 -31 28 -12 -18 -34 -6 29 -87 -21 -18 36 39 -14
arg axis int 1
out int64 2,4 : 0 2 0 0 0 2 2 2
case int16/2x3x4-axis2
tol 0
in x int16 2,3,4 : 32767 -32768 24 97 28 -75 20 52 83 -19 -93 -31 28 -12 -18 -34 -6 29 -87 -21 -18 36 39 -14
arg axis int 2
out int64 2,3 : 0 3 0 0 1 2
case int16/3x1-all
tol 0
in x int16 3,1 : 32767 -32768 -41
arg axis none
out int64 - : 0
case int16/3x1-axis0
tol 0
in x int16 3,1 : 32767 -32768 -41
arg axis int 0
out int64 1 : 0
case int16/3x1-axis1
tol 0
in x int16 3,1 : 32767 -32768 -41
arg axis int 1
out int64 3 : 0 0 0
case int16/2x0x3-axis0
tol 0
in x int16 2,0,3 :
arg axis int 0
out int64 0,3 :
case int16/2x0x3-axis2
tol 0
in x int16 2,0,3 :
arg axis int 2
out int64 2,0 :
case int16/scalar-all
tol 0
in x int16 - : 32767
arg axis none
out int64 - : 0
case int16/2x3x4-axis1-keepdims
tol 0
in x int16 2,3,4 : 32767 -32768 5 32 76 -39 34 29 35 -73 89 54 26 99 -72 91 -100 48 -47 7 -51 38 -89 24
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 0 1 2 2 0 0 1 0
case int16/2x3x4-all-keepdims
tol 0
in x int16 2,3,4 : 32767 -32768 5 32 76 -39 34 29 35 -73 89 54 26 99 -72 91 -100 48 -47 7 -51 38 -89 24
arg keepdims bool 1
out int64 1,1,1 : 0
case int16/2x3x4-whole-all
tol 0
in x int16 2,3,4 : 32767 -32768 5 32 76 -39 34 29 35 -73 89 54 26 99 -72 91 -100 48 -47 7 -51 38 -89 24
arg view str whole
arg axis none
out int64 - : 0
case int16/2x3x4-whole-axis0
tol 0
in x int16 2,3,4 : 32767 -32768 5 32 76 -39 34 29 35 -73 89 54 26 99 -72 91 -100 48 -47 7 -51 38 -89 24
arg view str whole
arg axis int 0
out int64 3,4 : 0 1 0 1 0 1 0 0 0 1 0 0
case int16/2x3x4-reversed-all
tol 0
in x int16 2,3,4 : 32767 -32768 5 32 76 -39 34 29 35 -73 89 54 26 99 -72 91 -100 48 -47 7 -51 38 -89 24
arg view str reversed
arg axis none
out int64 - : 12
case int16/2x3x4-reversed-axis0
tol 0
in x int16 2,3,4 : 32767 -32768 5 32 76 -39 34 29 35 -73 89 54 26 99 -72 91 -100 48 -47 7 -51 38 -89 24
arg view str reversed
arg axis int 0
out int64 3,4 : 1 0 1 0 1 0 1 1 1 0 1 1
case int16/2x3x4-every-second-all
tol 0
in x int16 2,3,4 : 32767 -32768 5 32 76 -39 34 29 35 -73 89 54 26 99 -72 91 -100 48 -47 7 -51 38 -89 24
arg view str every-second
arg axis none
out int64 - : 0
case int16/2x3x4-every-second-axis0
tol 0
in x int16 2,3,4 : 32767 -32768 5 32 76 -39 34 29 35 -73 89 54 26 99 -72 91 -100 48 -47 7 -51 38 -89 24
arg view str every-second
arg axis int 0
out int64 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
case int16/2x3x4-transposed-all
tol 0
in x int16 2,3,4 : 32767 -32768 5 32 76 -39 34 29 35 -73 89 54 26 99 -72 91 -100 48 -47 7 -51 38 -89 24
arg view str transposed
arg axis none
out int64 - : 0
case int16/2x3x4-transposed-axis0
tol 0
in x int16 2,3,4 : 32767 -32768 5 32 76 -39 34 29 35 -73 89 54 26 99 -72 91 -100 48 -47 7 -51 38 -89 24
arg view str transposed
arg axis int 0
out int64 3,2 : 0 1 0 1 2 1
case int32/n1
tol 0
in x int32 1 : 2147483647
out int64 - : 0
case int32/n2
tol 0
in x int32 2 : 2147483647 -2147483648
out int64 - : 0
case int32/n9
tol 0
in x int32 9 : 2147483647 -2147483648 75 64 -2 -17 55 78 -50
out int64 - : 0
case int32/n100
tol 0
in x int32 100 : 2147483647 -2147483648 12 -26 72 96 -39 37 -56 18 -4 67 87 17 67 89 94 -91 70 98 -82 53 100 83 24 -90 -35 66 -59 51 -91 48 9 -85 -8 9 -83 -50 -92 3 42 32 -14 64 31 31 36 16 -10 -10 -48 -62 -21 22 53 13 83 47 -1 55 -76 -91 -62 -98 -18 -75 -7 -11 -16 -49 -79 21 -66 -9 -12 88 4 -83 -87 -46 89 58 -5 -78 -42 85 -4 -53 -79 -3 0 84 83 66 -3 -41 -70 94 -62 -100
out int64 - : 0
case int32/special
tol 0
in x int32 12 : 3 0 2147483647 1 3 -2147483648 0 2 2147483647 1 2 3
out int64 - : 2
case int32/all-equal
tol 0
in x int32 5 : 1 1 1 1 1
out int64 - : 0
case int32/3x4-all
tol 0
in x int32 3,4 : 2147483647 -2147483648 -2 89 37 90 -41 67 50 -95 -97 -8
arg axis none
out int64 - : 0
case int32/3x4-axis0
tol 0
in x int32 3,4 : 2147483647 -2147483648 -2 89 37 90 -41 67 50 -95 -97 -8
arg axis int 0
out int64 4 : 0 1 0 0
case int32/3x4-axis1
tol 0
in x int32 3,4 : 2147483647 -2147483648 -2 89 37 90 -41 67 50 -95 -97 -8
arg axis int 1
out int64 3 : 0 1 0
case int32/3x4-axis-1
tol 0
in x int32 3,4 : 2147483647 -2147483648 -2 89 37 90 -41 67 50 -95 -97 -8
arg axis int -1
out int64 3 : 0 1 0
case int32/2x3x4-all
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 -90 -23 91 40 -37 -42 -49 -78 -26 56 69 97 86 3 96 87 -82 96 67 19 89 -3
arg axis none
out int64 - : 0
case int32/2x3x4-axis0
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 -90 -23 91 40 -37 -42 -49 -78 -26 56 69 97 86 3 96 87 -82 96 67 19 89 -3
arg axis int 0
out int64 3,4 : 0 1 1 1 1 1 0 1 1 1 1 0
case int32/2x3x4-axis1
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 -90 -23 91 40 -37 -42 -49 -78 -26 56 69 97 86 3 96 87 -82 96 67 19 89 -3
arg axis int 1
out int64 2,4 : 0 1 2 2 1 0 2 1
case int32/2x3x4-axis2
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 -90 -23 91 40 -37 -42 -49 -78 -26 56 69 97 86 3 96 87 -82 96 67 19 89 -3
arg axis int 2
out int64 2,3 : 0 0 3 1 0 2
case int32/3x1-all
tol 0
in x int32 3,1 : 2147483647 -2147483648 -26
arg axis none
out int64 - : 0
case int32/3x1-axis0
tol 0
in x int32 3,1 : 2147483647 -2147483648 -26
arg axis int 0
out int64 1 : 0
case int32/3x1-axis1
tol 0
in x int32 3,1 : 2147483647 -2147483648 -26
arg axis int 1
out int64 3 : 0 0 0
case int32/2x0x3-axis0
tol 0
in x int32 2,0,3 :
arg axis int 0
out int64 0,3 :
case int32/2x0x3-axis2
tol 0
in x int32 2,0,3 :
arg axis int 2
out int64 2,0 :
case int32/scalar-all
tol 0
in x int32 - : 2147483647
arg axis none
out int64 - : 0
case int32/2x3x4-axis1-keepdims
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 22 -97 -66 96 44 -7 56 93 -26 40 -16 -40 -54 -14 58 -65 -56 -5 -71 44 25 53
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 0 1 1 2 1 2 2 2
case int32/2x3x4-all-keepdims
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 22 -97 -66 96 44 -7 56 93 -26 40 -16 -40 -54 -14 58 -65 -56 -5 -71 44 25 53
arg keepdims bool 1
out int64 1,1,1 : 0
case int32/2x3x4-whole-all
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 22 -97 -66 96 44 -7 56 93 -26 40 -16 -40 -54 -14 58 -65 -56 -5 -71 44 25 53
arg view str whole
arg axis none
out int64 - : 0
case int32/2x3x4-whole-axis0
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 22 -97 -66 96 44 -7 56 93 -26 40 -16 -40 -54 -14 58 -65 -56 -5 -71 44 25 53
arg view str whole
arg axis int 0
out int64 3,4 : 0 1 0 1 1 0 0 1 0 0 1 1
case int32/2x3x4-reversed-all
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 22 -97 -66 96 44 -7 56 93 -26 40 -16 -40 -54 -14 58 -65 -56 -5 -71 44 25 53
arg view str reversed
arg axis none
out int64 - : 12
case int32/2x3x4-reversed-axis0
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 22 -97 -66 96 44 -7 56 93 -26 40 -16 -40 -54 -14 58 -65 -56 -5 -71 44 25 53
arg view str reversed
arg axis int 0
out int64 3,4 : 1 0 1 0 0 1 1 0 1 1 0 0
case int32/2x3x4-every-second-all
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 22 -97 -66 96 44 -7 56 93 -26 40 -16 -40 -54 -14 58 -65 -56 -5 -71 44 25 53
arg view str every-second
arg axis none
out int64 - : 0
case int32/2x3x4-every-second-axis0
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 22 -97 -66 96 44 -7 56 93 -26 40 -16 -40 -54 -14 58 -65 -56 -5 -71 44 25 53
arg view str every-second
arg axis int 0
out int64 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
case int32/2x3x4-transposed-all
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 22 -97 -66 96 44 -7 56 93 -26 40 -16 -40 -54 -14 58 -65 -56 -5 -71 44 25 53
arg view str transposed
arg axis none
out int64 - : 0
case int32/2x3x4-transposed-axis0
tol 0
in x int32 2,3,4 : 2147483647 -2147483648 22 -97 -66 96 44 -7 56 93 -26 40 -16 -40 -54 -14 58 -65 -56 -5 -71 44 25 53
arg view str transposed
arg axis int 0
out int64 3,2 : 0 3 1 0 1 3
case int64/n1
tol 0
in x int64 1 : 9223372036854775807
out int64 - : 0
case int64/n2
tol 0
in x int64 2 : 9223372036854775807 -9223372036854775808
out int64 - : 0
case int64/n9
tol 0
in x int64 9 : 9223372036854775807 -9223372036854775808 79 62 -10 11 59 64 54
out int64 - : 0
case int64/n100
tol 0
in x int64 100 : 9223372036854775807 -9223372036854775808 -85 74 -34 87 -98 -20 -30 -5 5 90 -42 -70 -32 -55 -90 -97 98 -52 -27 73 -83 -16 54 -7 67 -8 63 32 66 81 98 84 33 22 -68 48 -33 24 -95 -82 37 17 90 8 27 -66 -24 48 77 86 89 -46 12 12 57 17 -40 88 -82 10 -80 -25 15 63 -28 35 -4 19 44 82 -14 -26 58 -77 56 36 -84 -68 -45 65 31 -90 -65 -47 -59 71 41 -24 15 18 -19 -27 -72 -28 11 92 -29 -28
out int64 - : 0
case int64/special
tol 0
in x int64 12 : 3 0 9223372036854775807 1 3 -9223372036854775808 0 2 9223372036854775807 1 2 3
out int64 - : 2
case int64/all-equal
tol 0
in x int64 5 : 1 1 1 1 1
out int64 - : 0
case int64/3x4-all
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 74 76 100 10 -89 49 -12 35 0 -9
arg axis none
out int64 - : 0
case int64/3x4-axis0
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 74 76 100 10 -89 49 -12 35 0 -9
arg axis int 0
out int64 4 : 0 2 0 0
case int64/3x4-axis1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 74 76 100 10 -89 49 -12 35 0 -9
arg axis int 1
out int64 3 : 0 0 1
case int64/3x4-axis-1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 74 76 100 10 -89 49 -12 35 0 -9
arg axis int -1
out int64 3 : 0 0 1
case int64/2x3x4-all
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -18 11 2 67 11 -98 -33 2 -49 65 -19 13 66 -58 -67 25 50 35 89 59 97 -5
arg axis none
out int64 - : 0
case int64/2x3x4-axis0
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -18 11 2 67 11 -98 -33 2 -49 65 -19 13 66 -58 -67 25 50 35 89 59 97 -5
arg axis int 0
out int64 3,4 : 0 1 1 0 0 0 1 1 1 1 1 0
case int64/2x3x4-axis1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -18 11 2 67 11 -98 -33 2 -49 65 -19 13 66 -58 -67 25 50 35 89 59 97 -5
arg axis int 1
out int64 2,4 : 0 1 1 2 2 2 2 1
case int64/2x3x4-axis2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -18 11 2 67 11 -98 -33 2 -49 65 -19 13 66 -58 -67 25 50 35 89 59 97 -5
arg axis int 2
out int64 2,3 : 0 1 3 2 2 2
case int64/3x1-all
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 98
arg axis none
out int64 - : 0
case int64/3x1-axis0
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 98
arg axis int 0
out int64 1 : 0
case int64/3x1-axis1
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 98
arg axis int 1
out int64 3 : 0 0 0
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
out int64 - : 0
case int64/2x3x4-axis1-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 -70 78 78 73 79 7 -96 -52 95 -83 87 -58 45 -33 63 69 -4 75 92 -58 -9
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 0 1 1 2 2 2 1 0
case int64/2x3x4-all-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 -70 78 78 73 79 7 -96 -52 95 -83 87 -58 45 -33 63 69 -4 75 92 -58 -9
arg keepdims bool 1
out int64 1,1,1 : 0
case int64/2x3x4-whole-all
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 -70 78 78 73 79 7 -96 -52 95 -83 87 -58 45 -33 63 69 -4 75 92 -58 -9
arg view str whole
arg axis none
out int64 - : 0
case int64/2x3x4-whole-axis0
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 -70 78 78 73 79 7 -96 -52 95 -83 87 -58 45 -33 63 69 -4 75 92 -58 -9
arg view str whole
arg axis int 0
out int64 3,4 : 0 1 0 1 0 0 0 0 1 1 0 0
case int64/2x3x4-reversed-all
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 -70 78 78 73 79 7 -96 -52 95 -83 87 -58 45 -33 63 69 -4 75 92 -58 -9
arg view str reversed
arg axis none
out int64 - : 12
case int64/2x3x4-reversed-axis0
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 -70 78 78 73 79 7 -96 -52 95 -83 87 -58 45 -33 63 69 -4 75 92 -58 -9
arg view str reversed
arg axis int 0
out int64 3,4 : 1 0 1 0 1 1 1 1 0 0 1 1
case int64/2x3x4-every-second-all
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 -70 78 78 73 79 7 -96 -52 95 -83 87 -58 45 -33 63 69 -4 75 92 -58 -9
arg view str every-second
arg axis none
out int64 - : 0
case int64/2x3x4-every-second-axis0
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 -70 78 78 73 79 7 -96 -52 95 -83 87 -58 45 -33 63 69 -4 75 92 -58 -9
arg view str every-second
arg axis int 0
out int64 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
case int64/2x3x4-transposed-all
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 -70 78 78 73 79 7 -96 -52 95 -83 87 -58 45 -33 63 69 -4 75 92 -58 -9
arg view str transposed
arg axis none
out int64 - : 0
case int64/2x3x4-transposed-axis0
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 -70 78 78 73 79 7 -96 -52 95 -83 87 -58 45 -33 63 69 -4 75 92 -58 -9
arg view str transposed
arg axis int 0
out int64 3,2 : 0 1 3 2 3 1
case uint8/n1
tol 0
in x uint8 1 : 255
out int64 - : 0
case uint8/n2
tol 0
in x uint8 2 : 255 0
out int64 - : 0
case uint8/n9
tol 0
in x uint8 9 : 255 0 45 3 69 6 52 99 6
out int64 - : 0
case uint8/n100
tol 0
in x uint8 100 : 255 0 45 82 74 72 75 80 89 61 13 87 50 69 85 97 80 82 46 51 8 13 4 79 54 5 16 81 98 99 19 33 99 37 92 9 74 13 14 83 43 2 20 33 1 1 8 52 47 23 0 55 45 58 33 36 85 10 52 95 70 31 97 64 22 22 2 58 58 0 44 4 46 92 38 7 26 37 65 62 20 26 21 97 9 1 46 0 16 80 69 75 57 95 38 84 16 91 55 9
out int64 - : 0
case uint8/special
tol 0
in x uint8 12 : 3 0 255 1 3 0 0 2 255 1 2 3
out int64 - : 2
case uint8/all-equal
tol 0
in x uint8 5 : 1 1 1 1 1
out int64 - : 0
case uint8/3x4-all
tol 0
in x uint8 3,4 : 255 0 68 92 43 56 41 83 17 89 72 11
arg axis none
out int64 - : 0
case uint8/3x4-axis0
tol 0
in x uint8 3,4 : 255 0 68 92 43 56 41 83 17 89 72 11
arg axis int 0
out int64 4 : 0 2 2 0
case uint8/3x4-axis1
tol 0
in x uint8 3,4 : 255 0 68 92 43 56 41 83 17 89 72 11
arg axis int 1
out int64 3 : 0 3 1
case uint8/3x4-axis-1
tol 0
in x uint8 3,4 : 255 0 68 92 43 56 41 83 17 89 72 11
arg axis int -1
out int64 3 : 0 3 1
case uint8/2x3x4-all
tol 0
in x uint8 2,3,4 : 255 0 28 6 70 38 92 30 68 28 98 46 11 7 59 35 93 61 77 31 45 81 26 1
arg axis none
out int64 - : 0
case uint8/2x3x4-axis0
tol 0
in x uint8 2,3,4 : 255 0 28 6 70 38 92 30 68 28 98 46 11 7 59 35 93 61 77 31 45 81 26 1
arg axis int 0
out int64 3,4 : 0 1 1 1 1 1 0 1 0 1 0 0
case uint8/2x3x4-axis1
tol 0
in x uint8 2,3,4 : 255 0 28 6 70 38 92 30 68 28 98 46 11 7 59 35 93 61 77 31 45 81 26 1
arg axis int 1
out int64 2,4 : 0 1 2 2 1 2 1 0
case uint8/2x3x4-axis2
tol 0
in x uint8 2,3,4 : 255 0 28 6 70 38 92 30 68 28 98 46 11 7 59 35 93 61 77 31 45 81 26 1
arg axis int 2
out int64 2,3 : 0 2 2 2 0 1
case uint8/3x1-all
tol 0
in x uint8 3,1 : 255 0 17
arg axis none
out int64 - : 0
case uint8/3x1-axis0
tol 0
in x uint8 3,1 : 255 0 17
arg axis int 0
out int64 1 : 0
case uint8/3x1-axis1
tol 0
in x uint8 3,1 : 255 0 17
arg axis int 1
out int64 3 : 0 0 0
case uint8/2x0x3-axis0
tol 0
in x uint8 2,0,3 :
arg axis int 0
out int64 0,3 :
case uint8/2x0x3-axis2
tol 0
in x uint8 2,0,3 :
arg axis int 2
out int64 2,0 :
case uint8/scalar-all
tol 0
in x uint8 - : 255
arg axis none
out int64 - : 0
case uint8/2x3x4-axis1-keepdims
tol 0
in x uint8 2,3,4 : 255 0 39 85 60 16 76 81 40 43 92 41 1 8 48 89 16 7 20 94 3 45 60 97
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 0 2 2 0 1 2 2 2
case uint8/2x3x4-all-keepdims
tol 0
in x uint8 2,3,4 : 255 0 39 85 60 16 76 81 40 43 92 41 1 8 48 89 16 7 20 94 3 45 60 97
arg keepdims bool 1
out int64 1,1,1 : 0
case uint8/2x3x4-whole-all
tol 0
in x uint8 2,3,4 : 255 0 39 85 60 16 76 81 40 43 92 41 1 8 48 89 16 7 20 94 3 45 60 97
arg view str whole
arg axis none
out int64 - : 0
case uint8/2x3x4-whole-axis0
tol 0
in x uint8 2,3,4 : 255 0 39 85 60 16 76 81 40 43 92 41 1 8 48 89 16 7 20 94 3 45 60 97
arg view str whole
arg axis int 0
out int64 3,4 : 0 1 1 1 0 0 0 1 0 1 0 1
case uint8/2x3x4-reversed-all
tol 0
in x uint8 2,3,4 : 255 0 39 85 60 16 76 81 40 43 92 41 1 8 48 89 16 7 20 94 3 45 60 97
arg view str reversed
arg axis none
out int64 - : 12
case uint8/2x3x4-reversed-axis0
tol 0
in x uint8 2,3,4 : 255 0 39 85 60 16 76 81 40 43 92 41 1 8 48 89 16 7 20 94 3 45 60 97
arg view str reversed
arg axis int 0
out int64 3,4 : 1 0 0 0 1 1 1 0 1 0 1 0
case uint8/2x3x4-every-second-all
tol 0
in x uint8 2,3,4 : 255 0 39 85 60 16 76 81 40 43 92 41 1 8 48 89 16 7 20 94 3 45 60 97
arg view str every-second
arg axis none
out int64 - : 0
case uint8/2x3x4-every-second-axis0
tol 0
in x uint8 2,3,4 : 255 0 39 85 60 16 76 81 40 43 92 41 1 8 48 89 16 7 20 94 3 45 60 97
arg view str every-second
arg axis int 0
out int64 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
case uint8/2x3x4-transposed-all
tol 0
in x uint8 2,3,4 : 255 0 39 85 60 16 76 81 40 43 92 41 1 8 48 89 16 7 20 94 3 45 60 97
arg view str transposed
arg axis none
out int64 - : 0
case uint8/2x3x4-transposed-axis0
tol 0
in x uint8 2,3,4 : 255 0 39 85 60 16 76 81 40 43 92 41 1 8 48 89 16 7 20 94 3 45 60 97
arg view str transposed
arg axis int 0
out int64 3,2 : 0 3 3 3 2 3
case uint16/n1
tol 0
in x uint16 1 : 65535
out int64 - : 0
case uint16/n2
tol 0
in x uint16 2 : 65535 0
out int64 - : 0
case uint16/n9
tol 0
in x uint16 9 : 65535 0 8 83 15 67 25 91 97
out int64 - : 0
case uint16/n100
tol 0
in x uint16 100 : 65535 0 29 62 83 93 96 51 51 40 0 21 88 81 44 83 28 100 87 82 4 95 65 4 63 7 11 45 68 8 70 7 83 29 43 24 62 86 15 15 8 100 10 55 22 3 1 61 34 65 55 33 16 45 46 63 33 64 86 38 12 81 87 11 61 62 8 38 88 18 9 55 43 47 14 48 56 16 76 25 67 50 97 52 61 95 45 48 44 11 19 84 86 28 38 38 30 83 61 5
out int64 - : 0
case uint16/special
tol 0
in x uint16 12 : 3 0 65535 1 3 0 0 2 65535 1 2 3
out int64 - : 2
case uint16/all-equal
tol 0
in x uint16 5 : 1 1 1 1 1
out int64 - : 0
case uint16/3x4-all
tol 0
in x uint16 3,4 : 65535 0 12 28 61 72 45 53 69 90 32 95
arg axis none
out int64 - : 0
case uint16/3x4-axis0
tol 0
in x uint16 3,4 : 65535 0 12 28 61 72 45 53 69 90 32 95
arg axis int 0
out int64 4 : 0 2 1 2
case uint16/3x4-axis1
tol 0
in x uint16 3,4 : 65535 0 12 28 61 72 45 53 69 90 32 95
arg axis int 1
out int64 3 : 0 1 3
case uint16/3x4-axis-1
tol 0
in x uint16 3,4 : 65535 0 12 28 61 72 45 53 69 90 32 95
arg axis int -1
out int64 3 : 0 1 3
case uint16/2x3x4-all
tol 0
in x uint16 2,3,4 : 65535 0 19 16 8 5 40 98 64 18 71 87 64 74 88 84 39 10 4 27 36 46 94 91
arg axis none
out int64 - : 0
case uint16/2x3x4-axis0
tol 0
in x uint16 2,3,4 : 65535 0 19 16 8 5 40 98 64 18 71 87 64 74 88 84 39 10 4 27 36 46 94 91
arg axis int 0
out int64 3,4 : 0 1 1 1 1 1 0 0 0 1 1 1
case uint16/2x3x4-axis1
tol 0
in x uint16 2,3,4 : 65535 0 19 16 8 5 40 98 64 18 71 87 64 74 88 84 39 10 4 27 36 46 94 91
arg axis int 1
out int64 2,4 : 0 2 2 1 0 0 2 2
case uint16/2x3x4-axis2
tol 0
in x uint16 2,3,4 : 65535 0 19 16 8 5 40 98 64 18 71 87 64 74 88 84 39 10 4 27 36 46 94 91
arg axis int 2
out int64 2,3 : 0 3 3 2 0 2
case uint16/3x1-all
tol 0
in x uint16 3,1 : 65535 0 42
arg axis none
out int64 - : 0
case uint16/3x1-axis0
tol 0
in x uint16 3,1 : 65535 0 42
arg axis int 0
out int64 1 : 0
case uint16/3x1-axis1
tol 0
in x uint16 3,1 : 65535 0 42
arg axis int 1
out int64 3 : 0 0 0
case uint16/2x0x3-axis0
tol 0
in x uint16 2,0,3 :
arg axis int 0
out int64 0,3 :
case uint16/2x0x3-axis2
tol 0
in x uint16 2,0,3 :
arg axis int 2
out int64 2,0 :
case uint16/scalar-all
tol 0
in x uint16 - : 65535
arg axis none
out int64 - : 0
case uint16/2x3x4-axis1-keepdims
tol 0
in x uint16 2,3,4 : 65535 0 79 36 96 81 54 68 83 3 7 88 52 26 49 11 23 84 53 32 85 10 77 6
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 0 1 0 2 2 1 2 1
case uint16/2x3x4-all-keepdims
tol 0
in x uint16 2,3,4 : 65535 0 79 36 96 81 54 68 83 3 7 88 52 26 49 11 23 84 53 32 85 10 77 6
arg keepdims bool 1
out int64 1,1,1 : 0
case uint16/2x3x4-whole-all
tol 0
in x uint16 2,3,4 : 65535 0 79 36 96 81 54 68 83 3 7 88 52 26 49 11 23 84 53 32 85 10 77 6
arg view str whole
arg axis none
out int64 - : 0
case uint16/2x3x4-whole-axis0
tol 0
in x uint16 2,3,4 : 65535 0 79 36 96 81 54 68 83 3 7 88 52 26 49 11 23 84 53 32 85 10 77 6
arg view str whole
arg axis int 0
out int64 3,4 : 0 1 0 0 0 1 0 0 1 1 1 0
case uint16/2x3x4-reversed-all
tol 0
in x uint16 2,3,4 : 65535 0 79 36 96 81 54 68 83 3 7 88 52 26 49 11 23 84 53 32 85 10 77 6
arg view str reversed
arg axis none
out int64 - : 12
case uint16/2x3x4-reversed-axis0
tol 0
in x uint16 2,3,4 : 65535 0 79 36 96 81 54 68 83 3 7 88 52 26 49 11 23 84 53 32 85 10 77 6
arg view str reversed
arg axis int 0
out int64 3,4 : 1 0 1 1 1 0 1 1 0 0 0 1
case uint16/2x3x4-every-second-all
tol 0
in x uint16 2,3,4 : 65535 0 79 36 96 81 54 68 83 3 7 88 52 26 49 11 23 84 53 32 85 10 77 6
arg view str every-second
arg axis none
out int64 - : 0
case uint16/2x3x4-every-second-axis0
tol 0
in x uint16 2,3,4 : 65535 0 79 36 96 81 54 68 83 3 7 88 52 26 49 11 23 84 53 32 85 10 77 6
arg view str every-second
arg axis int 0
out int64 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
case uint16/2x3x4-transposed-all
tol 0
in x uint16 2,3,4 : 65535 0 79 36 96 81 54 68 83 3 7 88 52 26 49 11 23 84 53 32 85 10 77 6
arg view str transposed
arg axis none
out int64 - : 0
case uint16/2x3x4-transposed-axis0
tol 0
in x uint16 2,3,4 : 65535 0 79 36 96 81 54 68 83 3 7 88 52 26 49 11 23 84 53 32 85 10 77 6
arg view str transposed
arg axis int 0
out int64 3,2 : 0 0 0 1 3 0
case uint32/n1
tol 0
in x uint32 1 : 4294967295
out int64 - : 0
case uint32/n2
tol 0
in x uint32 2 : 4294967295 0
out int64 - : 0
case uint32/n9
tol 0
in x uint32 9 : 4294967295 0 72 55 40 58 60 80 42
out int64 - : 0
case uint32/n100
tol 0
in x uint32 100 : 4294967295 0 95 30 34 18 3 58 68 63 51 96 40 6 36 94 49 68 16 36 97 58 80 24 80 96 32 18 44 21 31 53 3 65 31 32 36 31 28 46 92 12 28 37 51 23 15 45 24 35 84 62 41 87 79 67 51 56 55 30 30 83 81 88 94 30 36 53 33 18 74 79 38 11 87 27 28 80 23 68 17 41 90 68 96 83 60 21 74 16 27 27 87 26 47 21 69 77 56 35
out int64 - : 0
case uint32/special
tol 0
in x uint32 12 : 3 0 4294967295 1 3 0 0 2 4294967295 1 2 3
out int64 - : 2
case uint32/all-equal
tol 0
in x uint32 5 : 1 1 1 1 1
out int64 - : 0
case uint32/3x4-all
tol 0
in x uint32 3,4 : 4294967295 0 68 75 14 94 15 10 56 7 87 83
arg axis none
out int64 - : 0
case uint32/3x4-axis0
tol 0
in x uint32 3,4 : 4294967295 0 68 75 14 94 15 10 56 7 87 83
arg axis int 0
out int64 4 : 0 1 2 2
case uint32/3x4-axis1
tol 0
in x uint32 3,4 : 4294967295 0 68 75 14 94 15 10 56 7 87 83
arg axis int 1
out int64 3 : 0 1 2
case uint32/3x4-axis-1
tol 0
in x uint32 3,4 : 4294967295 0 68 75 14 94 15 10 56 7 87 83
arg axis int -1
out int64 3 : 0 1 2
case uint32/2x3x4-all
tol 0
in x uint32 2,3,4 : 4294967295 0 1 7 41 92 16 86 75 91 97 15 80 56 54 97 41 44 88 38 29 52 52 27
arg axis none
out int64 - : 0
case uint32/2x3x4-axis0
tol 0
in x uint32 2,3,4 : 4294967295 0 1 7 41 92 16 86 75 91 97 15 80 56 54 97 41 44 88 38 29 52 52 27
arg axis int 0
out int64 3,4 : 0 1 1 1 0 0 1 0 0 0 0 1
case uint32/2x3x4-axis1
tol 0
in x uint32 2,3,4 : 4294967295 0 1 7 41 92 16 86 75 91 97 15 80 56 54 97 41 44 88 38 29 52 52 27
arg axis int 1
out int64 2,4 : 0 1 2 1 0 0 1 0
case uint32/2x3x4-axis2
tol 0
in x uint32 2,3,4 : 4294967295 0 1 7 41 92 16 86 75 91 97 15 80 56 54 97 41 44 88 38 29 52 52 27
arg axis int 2
out int64 2,3 : 0 1 2 3 2 1
case uint32/3x1-all
tol 0
in x uint32 3,1 : 4294967295 0 66
arg axis none
out int64 - : 0
case uint32/3x1-axis0
tol 0
in x uint32 3,1 : 4294967295 0 66
arg axis int 0
out int64 1 : 0
case uint32/3x1-axis1
tol 0
in x uint32 3,1 : 4294967295 0 66
arg axis int 1
out int64 3 : 0 0 0
case uint32/2x0x3-axis0
tol 0
in x uint32 2,0,3 :
arg axis int 0
out int64 0,3 :
case uint32/2x0x3-axis2
tol 0
in x uint32 2,0,3 :
arg axis int 2
out int64 2,0 :
case uint32/scalar-all
tol 0
in x uint32 - : 4294967295
arg axis none
out int64 - : 0
case uint32/2x3x4-axis1-keepdims
tol 0
in x uint32 2,3,4 : 4294967295 0 64 29 18 95 25 77 1 38 91 37 63 32 56 18 67 69 93 96 90 63 4 47
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 0 1 2 1 2 1 1 1
case uint32/2x3x4-all-keepdims
tol 0
in x uint32 2,3,4 : 4294967295 0 64 29 18 95 25 77 1 38 91 37 63 32 56 18 67 69 93 96 90 63 4 47
arg keepdims bool 1
out int64 1,1,1 : 0
case uint32/2x3x4-whole-all
tol 0
in x uint32 2,3,4 : 4294967295 0 64 29 18 95 25 77 1 38 91 37 63 32 56 18 67 69 93 96 90 63 4 47
arg view str whole
arg axis none
out int64 - : 0
case uint32/2x3x4-whole-axis0
tol 0
in x uint32 2,3,4 : 4294967295 0 64 29 18 95 25 77 1 38 91 37 63 32 56 18 67 69 93 96 90 63 4 47
arg view str whole
arg axis int 0
out int64 3,4 : 0 1 0 0 1 0 1 1 1 1 0 1
case uint32/2x3x4-reversed-all
tol 0
in x uint32 2,3,4 : 4294967295 0 64 29 18 95 25 77 1 38 91 37 63 32 56 18 67 69 93 96 90 63 4 47
arg view str reversed
arg axis none
out int64 - : 12
case uint32/2x3x4-reversed-axis0
tol 0
in x uint32 2,3,4 : 4294967295 0 64 29 18 95 25 77 1 38 91 37 63 32 56 18 67 69 93 96 90 63 4 47
arg view str reversed
arg axis int 0
out int64 3,4 : 1 0 1 1 0 1 0 0 0 0 1 0
case uint32/2x3x4-every-second-all
tol 0
in x uint32 2,3,4 : 4294967295 0 64 29 18 95 25 77 1 38 91 37 63 32 56 18 67 69 93 96 90 63 4 47
arg view str every-second
arg axis none
out int64 - : 0
case uint32/2x3x4-every-second-axis0
tol 0
in x uint32 2,3,4 : 4294967295 0 64 29 18 95 25 77 1 38 91 37 63 32 56 18 67 69 93 96 90 63 4 47
arg view str every-second
arg axis int 0
out int64 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
case uint32/2x3x4-transposed-all
tol 0
in x uint32 2,3,4 : 4294967295 0 64 29 18 95 25 77 1 38 91 37 63 32 56 18 67 69 93 96 90 63 4 47
arg view str transposed
arg axis none
out int64 - : 0
case uint32/2x3x4-transposed-axis0
tol 0
in x uint32 2,3,4 : 4294967295 0 64 29 18 95 25 77 1 38 91 37 63 32 56 18 67 69 93 96 90 63 4 47
arg view str transposed
arg axis int 0
out int64 3,2 : 0 0 1 3 2 0
case uint64/n1
tol 0
in x uint64 1 : 18446744073709551615
out int64 - : 0
case uint64/n2
tol 0
in x uint64 2 : 18446744073709551615 0
out int64 - : 0
case uint64/n9
tol 0
in x uint64 9 : 18446744073709551615 0 34 56 1 44 3 72 67
out int64 - : 0
case uint64/n100
tol 0
in x uint64 100 : 18446744073709551615 0 20 7 33 19 26 18 95 51 93 65 85 69 27 82 11 79 20 56 29 83 42 56 13 83 31 36 2 59 80 90 74 58 21 72 66 49 73 64 68 45 12 91 69 45 39 33 26 38 78 70 62 22 91 60 20 19 79 63 71 53 94 57 37 31 98 18 100 5 52 48 12 8 72 64 13 58 60 87 56 52 62 96 50 63 28 57 77 100 13 20 39 79 95 88 68 80 22 15
out int64 - : 0
case uint64/special
tol 0
in x uint64 12 : 3 0 18446744073709551615 1 3 0 0 2 18446744073709551615 1 2 3
out int64 - : 2
case uint64/all-equal
tol 0
in x uint64 5 : 1 1 1 1 1
out int64 - : 0
case uint64/3x4-all
tol 0
in x uint64 3,4 : 18446744073709551615 0 32 43 40 38 71 22 42 54 14 87
arg axis none
out int64 - : 0
case uint64/3x4-axis0
tol 0
in x uint64 3,4 : 18446744073709551615 0 32 43 40 38 71 22 42 54 14 87
arg axis int 0
out int64 4 : 0 2 1 2
case uint64/3x4-axis1
tol 0
in x uint64 3,4 : 18446744073709551615 0 32 43 40 38 71 22 42 54 14 87
arg axis int 1
out int64 3 : 0 2 3
case uint64/3x4-axis-1
tol 0
in x uint64 3,4 : 18446744073709551615 0 32 43 40 38 71 22 42 54 14 87
arg axis int -1
out int64 3 : 0 2 3
case uint64/2x3x4-all
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 3 38 58 83 55 40 2 5 81 71 6 82 29 35 70 15 59 6 34 68 38 18
arg axis none
out int64 - : 0
case uint64/2x3x4-axis0
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 3 38 58 83 55 40 2 5 81 71 6 82 29 35 70 15 59 6 34 68 38 18
arg axis int 0
out int64 3,4 : 0 1 1 0 1 0 1 0 1 1 0 0
case uint64/2x3x4-axis1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 3 38 58 83 55 40 2 5 81 71 6 82 29 35 70 15 59 6 34 68 38 18
arg axis int 1
out int64 2,4 : 0 1 2 2 1 0 1 0
case uint64/2x3x4-axis2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 3 38 58 83 55 40 2 5 81 71 6 82 29 35 70 15 59 6 34 68 38 18
arg axis int 2
out int64 2,3 : 0 1 2 1 0 1
case uint64/3x1-all
tol 0
in x uint64 3,1 : 18446744073709551615 0 46
arg axis none
out int64 - : 0
case uint64/3x1-axis0
tol 0
in x uint64 3,1 : 18446744073709551615 0 46
arg axis int 0
out int64 1 : 0
case uint64/3x1-axis1
tol 0
in x uint64 3,1 : 18446744073709551615 0 46
arg axis int 1
out int64 3 : 0 0 0
case uint64/2x0x3-axis0
tol 0
in x uint64 2,0,3 :
arg axis int 0
out int64 0,3 :
case uint64/2x0x3-axis2
tol 0
in x uint64 2,0,3 :
arg axis int 2
out int64 2,0 :
case uint64/scalar-all
tol 0
in x uint64 - : 18446744073709551615
arg axis none
out int64 - : 0
case uint64/2x3x4-axis1-keepdims
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 80 13 38 1 56 77 20 16 48 45 91 54 70 30 93 73 48 54 95 5 64 42
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 0 2 0 1 2 1 0 1
case uint64/2x3x4-all-keepdims
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 80 13 38 1 56 77 20 16 48 45 91 54 70 30 93 73 48 54 95 5 64 42
arg keepdims bool 1
out int64 1,1,1 : 0
case uint64/2x3x4-whole-all
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 80 13 38 1 56 77 20 16 48 45 91 54 70 30 93 73 48 54 95 5 64 42
arg view str whole
arg axis none
out int64 - : 0
case uint64/2x3x4-whole-axis0
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 80 13 38 1 56 77 20 16 48 45 91 54 70 30 93 73 48 54 95 5 64 42
arg view str whole
arg axis int 0
out int64 3,4 : 0 1 0 1 1 1 0 0 1 0 1 0
case uint64/2x3x4-reversed-all
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 80 13 38 1 56 77 20 16 48 45 91 54 70 30 93 73 48 54 95 5 64 42
arg view str reversed
arg axis none
out int64 - : 12
case uint64/2x3x4-reversed-axis0
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 80 13 38 1 56 77 20 16 48 45 91 54 70 30 93 73 48 54 95 5 64 42
arg view str reversed
arg axis int 0
out int64 3,4 : 1 0 1 0 0 0 1 1 0 1 0 1
case uint64/2x3x4-every-second-all
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 80 13 38 1 56 77 20 16 48 45 91 54 70 30 93 73 48 54 95 5 64 42
arg view str every-second
arg axis none
out int64 - : 0
case uint64/2x3x4-every-second-axis0
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 80 13 38 1 56 77 20 16 48 45 91 54 70 30 93 73 48 54 95 5 64 42
arg view str every-second
arg axis int 0
out int64 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
case uint64/2x3x4-transposed-all
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 80 13 38 1 56 77 20 16 48 45 91 54 70 30 93 73 48 54 95 5 64 42
arg view str transposed
arg axis none
out int64 - : 0
case uint64/2x3x4-transposed-axis0
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 80 13 38 1 56 77 20 16 48 45 91 54 70 30 93 73 48 54 95 5 64 42
arg view str transposed
arg axis int 0
out int64 3,2 : 0 0 3 0 2 0
case float32/n1
tol 0
in x float32 1 : bbc31212
out int64 - : 0
case float32/n2
tol 0
in x float32 2 : 3fec1a0f 3c94defb
out int64 - : 0
case float32/n9
tol 0
in x float32 9 : 3f521ed8 bfc7a7b9 3fca2def be98f6e2 bf47e790 3bf47022 3faa669a 3f6259a4 3eceb869
out int64 - : 2
case float32/n100
tol 0
in x float32 100 : 3efea83b 3f05a199 3f06539a 3e9fbfb7 bd8707b5 bc400178 bfedfbc4 be58c3c0 3f96f2d9 3ff0f70e 3efa0d40 3f24a773 bfd6b926 bf880599 bfa7cd1c 3fbc3181 bfd6772d bfab9f2f be90b09e 3ec7aece bf8b3da4 3d851660 3f95e72e 3fd4b152 bebb0588 bf91a1f3 3f7785b3 3e9212cd bf91ac67 bf093c91 3fe27b6c 3f191c23 3e8201bb bfa45eb2 bfd81af0 be747fdd bfa27b15 bf6e9d5c bf6070a3 3e80cc6d becafa76 3e2b3f04 3f895ee6 bdaa9066 bfe3b4f6 be96d5d1 bed175f4 3ffd1922 3e6cf67a 3fa50ae2 bfcbf56e bf41130f bf7af4cc bfe3827c bf9cae6d 3d91d2d1 bfb125b4 3fb2bf49 bf08f6e1 be1c7ab4 bf708323 bf598c76 bf61f867 bf6c52a4 bff81498 beee4152 bf9ede32 bfff896b 3ec555ba 3fac393b bf70c1ec 3fcf8963 3feaefdc bf7c9e94 3ff47ec6 3ff5e2a2 bf2bec45 3f2c8643 bf5a1c17 bd670ba1 bf8e5cd1 be64f6bc 3c299ceb bf3cec74 be7a3037 bf92532a beeb1093 3ffd7cda 3fe53dc6 3bed9097 bf97448f bfc72939 bfeeb0ae bc32fb52 bfafbbba 3f669457 bf8b10df bfb89825 bfcfd3b2 bfcd0e35
out int64 - : 87
case float32/special
tol 0
in x float32 14 : 40200000 80000000 00000000 7fc00000 bfc00000 7f800000 40200000 ff800000 00000000 80000000 7fc00000 3a83126f bfc00000 40e00000
out int64 - : 3
case float32/all-equal
tol 0
in x float32 5 : 3f800000 3f800000 3f800000 3f800000 3f800000
out int64 - : 0
case float32/3x4-all
tol 0
in x float32 3,4 : 3fb51ee7 bf3f0cea 3fd3f2d3 bfd5e646 3fdd949e bd8a31a8 bf8d1195 3f94cd69 3fff45e6 3d605d01 bfb0f7ac 3ef8d77b
arg axis none
out int64 - : 8
case float32/3x4-axis0
tol 0
in x float32 3,4 : 3fb51ee7 bf3f0cea 3fd3f2d3 bfd5e646 3fdd949e bd8a31a8 bf8d1195 3f94cd69 3fff45e6 3d605d01 bfb0f7ac 3ef8d77b
arg axis int 0
out int64 4 : 2 2 0 1
case float32/3x4-axis1
tol 0
in x float32 3,4 : 3fb51ee7 bf3f0cea 3fd3f2d3 bfd5e646 3fdd949e bd8a31a8 bf8d1195 3f94cd69 3fff45e6 3d605d01 bfb0f7ac 3ef8d77b
arg axis int 1
out int64 3 : 2 0 0
case float32/3x4-axis-1
tol 0
in x float32 3,4 : 3fb51ee7 bf3f0cea 3fd3f2d3 bfd5e646 3fdd949e bd8a31a8 bf8d1195 3f94cd69 3fff45e6 3d605d01 bfb0f7ac 3ef8d77b
arg axis int -1
out int64 3 : 2 0 0
case float32/2x3x4-all
tol 0
in x float32 2,3,4 : 3faced71 3f9ac4c4 bfebc37d bfefdcbf 3f428622 3f6d0c57 bf9e9580 bf9eedd1 bf70bed9 3fd9194f 3f481fb6 3f87bea2 3e80df4c 3ff9fcd9 bf852d12 bf800f9b bf962561 3f0c83c9 3fcce264 bf208671 bfb5259c bef09a01 bf05eb46 bf25c08c
arg axis none
out int64 - : 13
case float32/2x3x4-axis0
tol 0
in x float32 2,3,4 : 3faced71 3f9ac4c4 bfebc37d bfefdcbf 3f428622 3f6d0c57 bf9e9580 bf9eedd1 bf70bed9 3fd9194f 3f481fb6 3f87bea2 3e80df4c 3ff9fcd9 bf852d12 bf800f9b bf962561 3f0c83c9 3fcce264 bf208671 bfb5259c bef09a01 bf05eb46 bf25c08c
arg axis int 0
out int64 3,4 : 0 1 1 1 0 0 1 1 0 0 0 0
case float32/2x3x4-axis1
tol 0
in x float32 2,3,4 : 3faced71 3f9ac4c4 bfebc37d bfefdcbf 3f428622 3f6d0c57 bf9e9580 bf9eedd1 bf70bed9 3fd9194f 3f481fb6 3f87bea2 3e80df4c 3ff9fcd9 bf852d12 bf800f9b bf962561 3f0c83c9 3fcce264 bf208671 bfb5259c bef09a01 bf05eb46 bf25c08c
arg axis int 1
out int64 2,4 : 0 2 2 2 0 0 1 1
case float32/2x3x4-axis2
tol 0
in x float32 2,3,4 : 3faced71 3f9ac4c4 bfebc37d bfefdcbf 3f428622 3f6d0c57 bf9e9580 bf9eedd1 bf70bed9 3fd9194f 3f481fb6 3f87bea2 3e80df4c 3ff9fcd9 bf852d12 bf800f9b bf962561 3f0c83c9 3fcce264 bf208671 bfb5259c bef09a01 bf05eb46 bf25c08c
arg axis int 2
out int64 2,3 : 0 1 1 1 2 1
case float32/3x1-all
tol 0
in x float32 3,1 : 3facb55a bfa427cd 3efb1e8b
arg axis none
out int64 - : 0
case float32/3x1-axis0
tol 0
in x float32 3,1 : 3facb55a bfa427cd 3efb1e8b
arg axis int 0
out int64 1 : 0
case float32/3x1-axis1
tol 0
in x float32 3,1 : 3facb55a bfa427cd 3efb1e8b
arg axis int 1
out int64 3 : 0 0 0
case float32/2x0x3-axis0
tol 0
in x float32 2,0,3 :
arg axis int 0
out int64 0,3 :
case float32/2x0x3-axis2
tol 0
in x float32 2,0,3 :
arg axis int 2
out int64 2,0 :
case float32/scalar-all
tol 0
in x float32 - : bf58a7a0
arg axis none
out int64 - : 0
case float32/2x3x4-axis1-keepdims
tol 0
in x float32 2,3,4 : be849165 bf107251 3e5bd35c 3e4ef105 3f93ff65 3f808d78 bfe1dab3 3f8ef939 bf0c703f 3f85a99e bfb1f730 bf9940d3 bfefb152 3da2e957 3fa398dc 3ea84ee0 bfc5098a bfeea692 3fbd5f0e 3e39955a bf8c7be7 3fc5d057 3e9b6da9 bf82116b
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 1 2 0 1 2 2 1 0
case float32/2x3x4-all-keepdims
tol 0
in x float32 2,3,4 : be849165 bf107251 3e5bd35c 3e4ef105 3f93ff65 3f808d78 bfe1dab3 3f8ef939 bf0c703f 3f85a99e bfb1f730 bf9940d3 bfefb152 3da2e957 3fa398dc 3ea84ee0 bfc5098a bfeea692 3fbd5f0e 3e39955a bf8c7be7 3fc5d057 3e9b6da9 bf82116b
arg keepdims bool 1
out int64 1,1,1 : 21
case float32/2x3x4-whole-all
tol 0
in x float32 2,3,4 : be849165 bf107251 3e5bd35c 3e4ef105 3f93ff65 3f808d78 bfe1dab3 3f8ef939 bf0c703f 3f85a99e bfb1f730 bf9940d3 bfefb152 3da2e957 3fa398dc 3ea84ee0 bfc5098a bfeea692 3fbd5f0e 3e39955a bf8c7be7 3fc5d057 3e9b6da9 bf82116b
arg view str whole
arg axis none
out int64 - : 21
case float32/2x3x4-whole-axis0
tol 0
in x float32 2,3,4 : be849165 bf107251 3e5bd35c 3e4ef105 3f93ff65 3f808d78 bfe1dab3 3f8ef939 bf0c703f 3f85a99e bfb1f730 bf9940d3 bfefb152 3da2e957 3fa398dc 3ea84ee0 bfc5098a bfeea692 3fbd5f0e 3e39955a bf8c7be7 3fc5d057 3e9b6da9 bf82116b
arg view str whole
arg axis int 0
out int64 3,4 : 0 1 1 1 0 0 1 0 0 1 1 1
case float32/2x3x4-reversed-all
tol 0
in x float32 2,3,4 : be849165 bf107251 3e5bd35c 3e4ef105 3f93ff65 3f808d78 bfe1dab3 3f8ef939 bf0c703f 3f85a99e bfb1f730 bf9940d3 bfefb152 3da2e957 3fa398dc 3ea84ee0 bfc5098a bfeea692 3fbd5f0e 3e39955a bf8c7be7 3fc5d057 3e9b6da9 bf82116b
arg view str reversed
arg axis none
out int64 - : 9
case float32/2x3x4-reversed-axis0
tol 0
in x float32 2,3,4 : be849165 bf107251 3e5bd35c 3e4ef105 3f93ff65 3f808d78 bfe1dab3 3f8ef939 bf0c703f 3f85a99e bfb1f730 bf9940d3 bfefb152 3da2e957 3fa398dc 3ea84ee0 bfc5098a bfeea692 3fbd5f0e 3e39955a bf8c7be7 3fc5d057 3e9b6da9 bf82116b
arg view str reversed
arg axis int 0
out int64 3,4 : 1 0 0 0 1 1 0 1 1 0 0 0
case float32/2x3x4-every-second-all
tol 0
in x float32 2,3,4 : be849165 bf107251 3e5bd35c 3e4ef105 3f93ff65 3f808d78 bfe1dab3 3f8ef939 bf0c703f 3f85a99e bfb1f730 bf9940d3 bfefb152 3da2e957 3fa398dc 3ea84ee0 bfc5098a bfeea692 3fbd5f0e 3e39955a bf8c7be7 3fc5d057 3e9b6da9 bf82116b
arg view str every-second
arg axis none
out int64 - : 4
case float32/2x3x4-every-second-axis0
tol 0
in x float32 2,3,4 : be849165 bf107251 3e5bd35c 3e4ef105 3f93ff65 3f808d78 bfe1dab3 3f8ef939 bf0c703f 3f85a99e bfb1f730 bf9940d3 bfefb152 3da2e957 3fa398dc 3ea84ee0 bfc5098a bfeea692 3fbd5f0e 3e39955a bf8c7be7 3fc5d057 3e9b6da9 bf82116b
arg view str every-second
arg axis int 0
out int64 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
case float32/2x3x4-transposed-all
tol 0
in x float32 2,3,4 : be849165 bf107251 3e5bd35c 3e4ef105 3f93ff65 3f808d78 bfe1dab3 3f8ef939 bf0c703f 3f85a99e bfb1f730 bf9940d3 bfefb152 3da2e957 3fa398dc 3ea84ee0 bfc5098a bfeea692 3fbd5f0e 3e39955a bf8c7be7 3fc5d057 3e9b6da9 bf82116b
arg view str transposed
arg axis none
out int64 - : 11
case float32/2x3x4-transposed-axis0
tol 0
in x float32 2,3,4 : be849165 bf107251 3e5bd35c 3e4ef105 3f93ff65 3f808d78 bfe1dab3 3f8ef939 bf0c703f 3f85a99e bfb1f730 bf9940d3 bfefb152 3da2e957 3fa398dc 3ea84ee0 bfc5098a bfeea692 3fbd5f0e 3e39955a bf8c7be7 3fc5d057 3e9b6da9 bf82116b
arg view str transposed
arg axis int 0
out int64 3,2 : 2 2 0 2 1 1
case float64/n1
tol 0
in x float64 1 : 3fed2ebd66a66ca0
out int64 - : 0
case float64/n2
tol 0
in x float64 2 : bffacfd28dbdfc2c bfe39faebf463970
out int64 - : 1
case float64/n9
tol 0
in x float64 9 : 3ffeb8dd4a241a6c 3fe3026052f623d8 3ff33ff402cef0a6 3fd5967253427f50 3ffd87295790a98c bfd4083797c0b9e8 3ff1dde4ab16390c 3ffafaed8cfef948 bff981f6ed633c9a
out int64 - : 0
case float64/n100
tol 0
in x float64 100 : 3fae2dcb4af7c940 3ff0c0de7b82d358 3ff0d5021a4d8054 3fef5439a3627064 3ff58bed3ac10398 bfee1fee1f27b074 bfb7db461debbbc0 3fe83bfcf935aba8 bff73a8120b583cc 3ffbd1fbf86529e2 bff4de8bc8c2083a bfeb4d0e12b068ac 3fe987c2213aa094 bfec47df5c1a0fe0 3ff4ca6337c49b94 bffc58e644edceb2 bfcd2b15eccd7350 bfec5d99d9356740 bff37dc8afdc08f4 3ff11813fcdd540c bfff6fbd65027d0e bff06e55c592e948 3fc1f8deefac43a0 bfe0afe63562fc78 3ff594e6056667e6 bfcf17ae4a3dfac0 3fedeb4b484408c0 3ff70034d008ca44 bfe547d6c127d4f4 bff0d80553b8f7e8 bfdcdbce73c44568 bff9386df39c26de bff292a01917f0c0 3ff74e21179f3cd2 3ff5e575c4acf89a bff47d929ced44aa 3ff0da309db7b994 bff8a3d8609c567a bfef4e0d196183d8 3fd1e648a5f73970 bf9d8f4e8168c780 3fd60ad526e8a648 3ff2be605c5b3440 bfed850fd25fd5f8 bfdab859b566ee60 bff4e1c5d864c190 bff1e413ce8a5ec0 3ff86be26e61ee4e 3fe905dee58e986c bfe590ea9ce8df88 bff59803a39ba0e8 bff9b6592716aaa6 bffdd5b2fc09509c 3ff2f5231dd4ab1a 3ff69331f93fd2c0 bff050e65f03b36a bfe9a0cdb8cd7958 3feae73070b96fe8 bfee43d4f2640424 bfd0d48dd5f8d968 bffc8dc94f4ae41a bfed6e34a25d35dc bfbd5a4304b4ac80 bfe881b6d582b3e0 3fd83de0a30aeee8 3fd5c087f99dde68 3fc3748f657c1280 bff36aa7c7e9eb14 bfebddab608c9428 3fe80429ab126db4 bfd7455e5be0db00 bffdc91c78ca73c2 bfe9241bf8d0f440 bff10811c8ed1d38 bfe7ddd2af731ca0 bff73d774cbab1ca 3fdf34c278277ea0 3fd41e912432f7f0 bff1637d31311e06 bfd80b0f56b4f968 bff35bdb86564efa bff26e86a0f86b74 bffb455100eea316 bfff13828784e6da 3ff46c8ea2ff33be bff364ed1f421e96 3fe53275cbec3fec bfd0e607c66e0928 bff69d6b706b1212 3fe07092232bf63c bff3814c98b8d960 bfd10cfd126cce20 bfbdb5d004aa33e0 3fc056700c756850 3febdf5a6ad54e48 bfe64d21fbcaf180 bfe954531d1c89b0 bfd5c86e59923a80 3fdaf6410aff1698 3ff784c0664908c6
out int64 - : 9
case float64/special
tol 0
in x float64 14 : 4004000000000000 8000000000000000 0000000000000000 7ff8000000000000 bff8000000000000 7ff0000000000000 4004000000000000 fff0000000000000 0000000000000000 8000000000000000 7ff8000000000000 3f50624dd2f1a9fc bff8000000000000 401c000000000000
out int64 - : 3
case float64/all-equal
tol 0
in x float64 5 : 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000
out int64 - : 0
case float64/3x4-all
tol 0
in x float64 3,4 : 3fb961a83019cba0 bfd09fc339498138 3ff5710dc5e3d9a0 bff3a06ecf8f8b34 bff1479ef148905e bfd1b80ace608e80 bffd79438098f206 bfd2d7aad9033598 bff509366cf083e0 3fd265f9049ea100 3fd8c7c53e4cbac0 3ff8b5ea6d01577a
arg axis none
out int64 - : 11
case float64/3x4-axis0
tol 0
in x float64 3,4 : 3fb961a83019cba0 bfd09fc339498138 3ff5710dc5e3d9a0 bff3a06ecf8f8b34 bff1479ef148905e bfd1b80ace608e80 bffd79438098f206 bfd2d7aad9033598 bff509366cf083e0 3fd265f9049ea100 3fd8c7c53e4cbac0 3ff8b5ea6d01577a
arg axis int 0
out int64 4 : 0 2 0 2
case float64/3x4-axis1
tol 0
in x float64 3,4 : 3fb961a83019cba0 bfd09fc339498138 3ff5710dc5e3d9a0 bff3a06ecf8f8b34 bff1479ef148905e bfd1b80ace608e80 bffd79438098f206 bfd2d7aad9033598 bff509366cf083e0 3fd265f9049ea100 3fd8c7c53e4cbac0 3ff8b5ea6d01577a
arg axis int 1
out int64 3 : 2 1 3
case float64/3x4-axis-1
tol 0
in x float64 3,4 : 3fb961a83019cba0 bfd09fc339498138 3ff5710dc5e3d9a0 bff3a06ecf8f8b34 bff1479ef148905e bfd1b80ace608e80 bffd79438098f206 bfd2d7aad9033598 bff509366cf083e0 3fd265f9049ea100 3fd8c7c53e4cbac0 3ff8b5ea6d01577a
arg axis int -1
out int64 3 : 2 1 3
case float64/2x3x4-all
tol 0
in x float64 2,3,4 : 3fc5d011d813b760 3fef81d4e64646bc bffc8f1567ca15c6 bffbf3ad636eb7a2 bffbbda55ba86c96 3ff8b4d7cceb2368 bfe833d5faf44864 3faea8190d2d7140 3ff298227543d7ac bfb7f880818621a0 bfe6c52846bdc720 3ff03eb15c2b8d40 bff8c25c2acc7990 bfdcc20a7593ce60 bffa1c926e086166 3ff3e7a1f70bbbbc bfef0be437910d08 3ff677b0e349bbae bff1ddb2e81f8498 3fff695c382dfbea 3ffb92fff307c87a 3ff9eedfd6722732 bff0f8c906a97e94 bf7342d41ceb5800
arg axis none
out int64 - : 19
case float64/2x3x4-axis0
tol 0
in x float64 2,3,4 : 3fc5d011d813b760 3fef81d4e64646bc bffc8f1567ca15c6 bffbf3ad636eb7a2 bffbbda55ba86c96 3ff8b4d7cceb2368 bfe833d5faf44864 3faea8190d2d7140 3ff298227543d7ac bfb7f880818621a0 bfe6c52846bdc720 3ff03eb15c2b8d40 bff8c25c2acc7990 bfdcc20a7593ce60 bffa1c926e086166 3ff3e7a1f70bbbbc bfef0be437910d08 3ff677b0e349bbae bff1ddb2e81f8498 3fff695c382dfbea 3ffb92fff307c87a 3ff9eedfd6722732 bff0f8c906a97e94 bf7342d41ceb5800
arg axis int 0
out int64 3,4 : 0 0 1 1 1 0 0 1 1 1 0 0
case float64/2x3x4-axis1
tol 0
in x float64 2,3,4 : 3fc5d011d813b760 3fef81d4e64646bc bffc8f1567ca15c6 bffbf3ad636eb7a2 bffbbda55ba86c96 3ff8b4d7cceb2368 bfe833d5faf44864 3faea8190d2d7140 3ff298227543d7ac bfb7f880818621a0 bfe6c52846bdc720 3ff03eb15c2b8d40 bff8c25c2acc7990 bfdcc20a7593ce60 bffa1c926e086166 3ff3e7a1f70bbbbc bfef0be437910d08 3ff677b0e349bbae bff1ddb2e81f8498 3fff695c382dfbea 3ffb92fff307c87a 3ff9eedfd6722732 bff0f8c906a97e94 bf7342d41ceb5800
arg axis int 1
out int64 2,4 : 2 1 2 2 2 2 2 1
case float64/2x3x4-axis2
tol 0
in x float64 2,3,4 : 3fc5d011d813b760 3fef81d4e64646bc bffc8f1567ca15c6 bffbf3ad636eb7a2 bffbbda55ba86c96 3ff8b4d7cceb2368 bfe833d5faf44864 3faea8190d2d7140 3ff298227543d7ac bfb7f880818621a0 bfe6c52846bdc720 3ff03eb15c2b8d40 bff8c25c2acc7990 bfdcc20a7593ce60 bffa1c926e086166 3ff3e7a1f70bbbbc bfef0be437910d08 3ff677b0e349bbae bff1ddb2e81f8498 3fff695c382dfbea 3ffb92fff307c87a 3ff9eedfd6722732 bff0f8c906a97e94 bf7342d41ceb5800
arg axis int 2
out int64 2,3 : 1 1 0 3 3 0
case float64/3x1-all
tol 0
in x float64 3,1 : bfdc290aa8cb4e80 bfe6e59b0f4e5b64 3ffb09163663c5be
arg axis none
out int64 - : 2
case float64/3x1-axis0
tol 0
in x float64 3,1 : bfdc290aa8cb4e80 bfe6e59b0f4e5b64 3ffb09163663c5be
arg axis int 0
out int64 1 : 2
case float64/3x1-axis1
tol 0
in x float64 3,1 : bfdc290aa8cb4e80 bfe6e59b0f4e5b64 3ffb09163663c5be
arg axis int 1
out int64 3 : 0 0 0
case float64/2x0x3-axis0
tol 0
in x float64 2,0,3 :
arg axis int 0
out int64 0,3 :
case float64/2x0x3-axis2
tol 0
in x float64 2,0,3 :
arg axis int 2
out int64 2,0 :
case float64/scalar-all
tol 0
in x float64 - : bffb0b54cbf109f8
arg axis none
out int64 - : 0
case float64/2x3x4-axis1-keepdims
tol 0
in x float64 2,3,4 : 3fd73a0d4f47bff8 bffdf722857640a0 3fffc3cc0f82a0ae bff77ca6ae818f2c 3ff30368cd9a1c32 3fed2fa29224cc8c 3fc504668ec4f9e0 3fefed58c88bd06c 3fc81d50bf371f70 bff239f653bf0048 bfd47af901f70d50 bfe4b805199e751c 3ff14ded0158132c bff05835165cb736 bfa826047f6d3180 bff53e220e46184c bffbaa6ddb191b16 3fe6074a619bb4bc bfd59b46be0f5bc0 3fd3e9606a8c6cf0 bfcfb64a2619abf0 3fbb904549618c40 bfe30c87683ea910 3ffa7b55f4494f88
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 1 1 0 1 0 1 0 2
case float64/2x3x4-all-keepdims
tol 0
in x float64 2,3,4 : 3fd73a0d4f47bff8 bffdf722857640a0 3fffc3cc0f82a0ae bff77ca6ae818f2c 3ff30368cd9a1c32 3fed2fa29224cc8c 3fc504668ec4f9e0 3fefed58c88bd06c 3fc81d50bf371f70 bff239f653bf0048 bfd47af901f70d50 bfe4b805199e751c 3ff14ded0158132c bff05835165cb736 bfa826047f6d3180 bff53e220e46184c bffbaa6ddb191b16 3fe6074a619bb4bc bfd59b46be0f5bc0 3fd3e9606a8c6cf0 bfcfb64a2619abf0 3fbb904549618c40 bfe30c87683ea910 3ffa7b55f4494f88
arg keepdims bool 1
out int64 1,1,1 : 2
case float64/2x3x4-whole-all
tol 0
in x float64 2,3,4 : 3fd73a0d4f47bff8 bffdf722857640a0 3fffc3cc0f82a0ae bff77ca6ae818f2c 3ff30368cd9a1c32 3fed2fa29224cc8c 3fc504668ec4f9e0 3fefed58c88bd06c 3fc81d50bf371f70 bff239f653bf0048 bfd47af901f70d50 bfe4b805199e751c 3ff14ded0158132c bff05835165cb736 bfa826047f6d3180 bff53e220e46184c bffbaa6ddb191b16 3fe6074a619bb4bc bfd59b46be0f5bc0 3fd3e9606a8c6cf0 bfcfb64a2619abf0 3fbb904549618c40 bfe30c87683ea910 3ffa7b55f4494f88
arg view str whole
arg axis none
out int64 - : 2
case float64/2x3x4-whole-axis0
tol 0
in x float64 2,3,4 : 3fd73a0d4f47bff8 bffdf722857640a0 3fffc3cc0f82a0ae bff77ca6ae818f2c 3ff30368cd9a1c32 3fed2fa29224cc8c 3fc504668ec4f9e0 3fefed58c88bd06c 3fc81d50bf371f70 bff239f653bf0048 bfd47af901f70d50 bfe4b805199e751c 3ff14ded0158132c bff05835165cb736 bfa826047f6d3180 bff53e220e46184c bffbaa6ddb191b16 3fe6074a619bb4bc bfd59b46be0f5bc0 3fd3e9606a8c6cf0 bfcfb64a2619abf0 3fbb904549618c40 bfe30c87683ea910 3ffa7b55f4494f88
arg view str whole
arg axis int 0
out int64 3,4 : 1 1 0 1 0 0 0 0 0 1 0 1
case float64/2x3x4-reversed-all
tol 0
in x float64 2,3,4 : 3fd73a0d4f47bff8 bffdf722857640a0 3fffc3cc0f82a0ae bff77ca6ae818f2c 3ff30368cd9a1c32 3fed2fa29224cc8c 3fc504668ec4f9e0 3fefed58c88bd06c 3fc81d50bf371f70 bff239f653bf0048 bfd47af901f70d50 bfe4b805199e751c 3ff14ded0158132c bff05835165cb736 bfa826047f6d3180 bff53e220e46184c bffbaa6ddb191b16 3fe6074a619bb4bc bfd59b46be0f5bc0 3fd3e9606a8c6cf0 bfcfb64a2619abf0 3fbb904549618c40 bfe30c87683ea910 3ffa7b55f4494f88
arg view str reversed
arg axis none
out int64 - : 14
case float64/2x3x4-reversed-axis0
tol 0
in x float64 2,3,4 : 3fd73a0d4f47bff8 bffdf722857640a0 3fffc3cc0f82a0ae bff77ca6ae818f2c 3ff30368cd9a1c32 3fed2fa29224cc8c 3fc504668ec4f9e0 3fefed58c88bd06c 3fc81d50bf371f70 bff239f653bf0048 bfd47af901f70d50 bfe4b805199e751c 3ff14ded0158132c bff05835165cb736 bfa826047f6d3180 bff53e220e46184c bffbaa6ddb191b16 3fe6074a619bb4bc bfd59b46be0f5bc0 3fd3e9606a8c6cf0 bfcfb64a2619abf0 3fbb904549618c40 bfe30c87683ea910 3ffa7b55f4494f88
arg view str reversed
arg axis int 0
out int64 3,4 : 0 0 1 0 1 1 1 1 1 0 1 0
case float64/2x3x4-every-second-all
tol 0
in x float64 2,3,4 : 3fd73a0d4f47bff8 bffdf722857640a0 3fffc3cc0f82a0ae bff77ca6ae818f2c 3ff30368cd9a1c32 3fed2fa29224cc8c 3fc504668ec4f9e0 3fefed58c88bd06c 3fc81d50bf371f70 bff239f653bf0048 bfd47af901f70d50 bfe4b805199e751c 3ff14ded0158132c bff05835165cb736 bfa826047f6d3180 bff53e220e46184c bffbaa6ddb191b16 3fe6074a619bb4bc bfd59b46be0f5bc0 3fd3e9606a8c6cf0 bfcfb64a2619abf0 3fbb904549618c40 bfe30c87683ea910 3ffa7b55f4494f88
arg view str every-second
arg axis none
out int64 - : 2
case float64/2x3x4-every-second-axis0
tol 0
in x float64 2,3,4 : 3fd73a0d4f47bff8 bffdf722857640a0 3fffc3cc0f82a0ae bff77ca6ae818f2c 3ff30368cd9a1c32 3fed2fa29224cc8c 3fc504668ec4f9e0 3fefed58c88bd06c 3fc81d50bf371f70 bff239f653bf0048 bfd47af901f70d50 bfe4b805199e751c 3ff14ded0158132c bff05835165cb736 bfa826047f6d3180 bff53e220e46184c bffbaa6ddb191b16 3fe6074a619bb4bc bfd59b46be0f5bc0 3fd3e9606a8c6cf0 bfcfb64a2619abf0 3fbb904549618c40 bfe30c87683ea910 3ffa7b55f4494f88
arg view str every-second
arg axis int 0
out int64 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
case float64/2x3x4-transposed-all
tol 0
in x float64 2,3,4 : 3fd73a0d4f47bff8 bffdf722857640a0 3fffc3cc0f82a0ae bff77ca6ae818f2c 3ff30368cd9a1c32 3fed2fa29224cc8c 3fc504668ec4f9e0 3fefed58c88bd06c 3fc81d50bf371f70 bff239f653bf0048 bfd47af901f70d50 bfe4b805199e751c 3ff14ded0158132c bff05835165cb736 bfa826047f6d3180 bff53e220e46184c bffbaa6ddb191b16 3fe6074a619bb4bc bfd59b46be0f5bc0 3fd3e9606a8c6cf0 bfcfb64a2619abf0 3fbb904549618c40 bfe30c87683ea910 3ffa7b55f4494f88
arg view str transposed
arg axis none
out int64 - : 12
case float64/2x3x4-transposed-axis0
tol 0
in x float64 2,3,4 : 3fd73a0d4f47bff8 bffdf722857640a0 3fffc3cc0f82a0ae bff77ca6ae818f2c 3ff30368cd9a1c32 3fed2fa29224cc8c 3fc504668ec4f9e0 3fefed58c88bd06c 3fc81d50bf371f70 bff239f653bf0048 bfd47af901f70d50 bfe4b805199e751c 3ff14ded0158132c bff05835165cb736 bfa826047f6d3180 bff53e220e46184c bffbaa6ddb191b16 3fe6074a619bb4bc bfd59b46be0f5bc0 3fd3e9606a8c6cf0 bfcfb64a2619abf0 3fbb904549618c40 bfe30c87683ea910 3ffa7b55f4494f88
arg view str transposed
arg axis int 0
out int64 3,2 : 2 0 0 1 0 3
case float64/zeros-both
tol 0
in x float64 3 : 8000000000000000 0000000000000000 8000000000000000
out int64 - : 0
case float64/infinities
tol 0
in x float64 4 : 7ff0000000000000 fff0000000000000 7ff0000000000000 fff0000000000000
out int64 - : 0
case float64/two-nans
tol 0
in x float64 5 : 3ff0000000000000 7ff0000000000000 7ff8000000000000 fff0000000000000 7ff8000000000000
out int64 - : 2
case float64/nans-all
tol 0
in x float64 3,3 : 3ff0000000000000 7ff8000000000000 4008000000000000 7ff8000000000000 4000000000000000 4008000000000000 0000000000000000 4014000000000000 4008000000000000
arg axis none
out int64 - : 1
case float64/nans-axis0
tol 0
in x float64 3,3 : 3ff0000000000000 7ff8000000000000 4008000000000000 7ff8000000000000 4000000000000000 4008000000000000 0000000000000000 4014000000000000 4008000000000000
arg axis int 0
out int64 3 : 1 0 0
case float64/nans-axis1
tol 0
in x float64 3,3 : 3ff0000000000000 7ff8000000000000 4008000000000000 7ff8000000000000 4000000000000000 4008000000000000 0000000000000000 4014000000000000 4008000000000000
arg axis int 1
out int64 3 : 1 0 1
case float32/zeros-both
tol 0
in x float32 3 : 80000000 00000000 80000000
out int64 - : 0
case float32/infinities
tol 0
in x float32 4 : 7f800000 ff800000 7f800000 ff800000
out int64 - : 0
case float32/two-nans
tol 0
in x float32 5 : 3f800000 7f800000 7fc00000 ff800000 7fc00000
out int64 - : 2
case float32/nans-all
tol 0
in x float32 3,3 : 3f800000 7fc00000 40400000 7fc00000 40000000 40400000 00000000 40a00000 40400000
arg axis none
out int64 - : 1
case float32/nans-axis0
tol 0
in x float32 3,3 : 3f800000 7fc00000 40400000 7fc00000 40000000 40400000 00000000 40a00000 40400000
arg axis int 0
out int64 3 : 1 0 0
case float32/nans-axis1
tol 0
in x float32 3,3 : 3f800000 7fc00000 40400000 7fc00000 40000000 40400000 00000000 40a00000 40400000
arg axis int 1
out int64 3 : 1 0 1
"""
