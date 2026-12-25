## NumPy's values for `prod`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const prodCases* = """
nimarray-reference 1
numpy 2.5.5
function prod
case bool/n0
tol 0
in x bool 0 :
out int64 - : 1
case bool/n1
tol 0
in x bool 1 : 0
out int64 - : 0
case bool/n2
tol 0
in x bool 2 : 1 1
out int64 - : 1
case bool/n9
tol 0
in x bool 9 : 1 1 1 1 0 0 1 0 0
out int64 - : 0
case bool/special
tol 0
in x bool 6 : 1 0 0 1 1 0
out int64 - : 0
case bool/3x4-all
tol 0
in x bool 3,4 : 0 1 0 0 0 0 1 0 1 1 0 1
arg axis none
out int64 - : 0
case bool/3x4-axis0
tol 0
in x bool 3,4 : 0 1 0 0 0 0 1 0 1 1 0 1
arg axis int 0
out int64 4 : 0 0 0 0
case bool/3x4-axis1
tol 0
in x bool 3,4 : 0 1 0 0 0 0 1 0 1 1 0 1
arg axis int 1
out int64 3 : 0 0 0
case bool/3x4-axis-1
tol 0
in x bool 3,4 : 0 1 0 0 0 0 1 0 1 1 0 1
arg axis int -1
out int64 3 : 0 0 0
case bool/3x4-axis-2
tol 0
in x bool 3,4 : 0 1 0 0 0 0 1 0 1 1 0 1
arg axis int -2
out int64 4 : 0 0 0 0
case bool/3x4-axes0+1
tol 0
in x bool 3,4 : 0 1 0 0 0 0 1 0 1 1 0 1
arg axis ints 0,1
out int64 - : 0
case bool/3x4-axes1+0
tol 0
in x bool 3,4 : 0 1 0 0 0 0 1 0 1 1 0 1
arg axis ints 1,0
out int64 - : 0
case bool/2x3x4-all
tol 0
in x bool 2,3,4 : 0 1 0 1 1 1 1 1 0 0 0 1 1 0 1 0 1 0 0 0 1 1 0 1
arg axis none
out int64 - : 0
case bool/2x3x4-axis0
tol 0
in x bool 2,3,4 : 0 1 0 1 1 1 1 1 0 0 0 1 1 0 1 0 1 0 0 0 1 1 0 1
arg axis int 0
out int64 3,4 : 0 0 0 0 1 0 0 0 0 0 0 1
case bool/2x3x4-axis1
tol 0
in x bool 2,3,4 : 0 1 0 1 1 1 1 1 0 0 0 1 1 0 1 0 1 0 0 0 1 1 0 1
arg axis int 1
out int64 2,4 : 0 0 0 1 1 0 0 0
case bool/2x3x4-axis2
tol 0
in x bool 2,3,4 : 0 1 0 1 1 1 1 1 0 0 0 1 1 0 1 0 1 0 0 0 1 1 0 1
arg axis int 2
out int64 2,3 : 0 1 0 0 0 0
case bool/2x3x4-axes0+2
tol 0
in x bool 2,3,4 : 0 1 0 1 1 1 1 1 0 0 0 1 1 0 1 0 1 0 0 0 1 1 0 1
arg axis ints 0,2
out int64 3 : 0 0 0
case bool/2x3x4-axes1+2
tol 0
in x bool 2,3,4 : 0 1 0 1 1 1 1 1 0 0 0 1 1 0 1 0 1 0 0 0 1 1 0 1
arg axis ints 1,2
out int64 2 : 0 0
case bool/2x3x4-axes0+1
tol 0
in x bool 2,3,4 : 0 1 0 1 1 1 1 1 0 0 0 1 1 0 1 0 1 0 0 0 1 1 0 1
arg axis ints 0,1
out int64 4 : 0 0 0 0
case bool/2x3x4-axes0+1+2
tol 0
in x bool 2,3,4 : 0 1 0 1 1 1 1 1 0 0 0 1 1 0 1 0 1 0 0 0 1 1 0 1
arg axis ints 0,1,2
out int64 - : 0
case bool/2x3x4-axes
tol 0
in x bool 2,3,4 : 0 1 0 1 1 1 1 1 0 0 0 1 1 0 1 0 1 0 0 0 1 1 0 1
arg axis ints -
out int64 2,3,4 : 0 1 0 1 1 1 1 1 0 0 0 1 1 0 1 0 1 0 0 0 1 1 0 1
case bool/2x3x4-axis1-keepdims
tol 0
in x bool 2,3,4 : 0 1 0 1 1 1 1 1 0 0 0 1 1 0 1 0 1 0 0 0 1 1 0 1
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 0 0 0 1 1 0 0 0
case bool/2x3x4-all-keepdims
tol 0
in x bool 2,3,4 : 0 1 0 1 1 1 1 1 0 0 0 1 1 0 1 0 1 0 0 0 1 1 0 1
arg keepdims bool 1
out int64 1,1,1 : 0
case bool/2x3x4-axes-keepdims
tol 0
in x bool 2,3,4 : 0 1 0 1 1 1 1 1 0 0 0 1 1 0 1 0 1 0 0 0 1 1 0 1
arg axis ints 0,2
arg keepdims bool 1
out int64 1,3,1 : 0 0 0
case bool/3x1-all
tol 0
in x bool 3,1 : 1 0 1
arg axis none
out int64 - : 0
case bool/3x1-axis0
tol 0
in x bool 3,1 : 1 0 1
arg axis int 0
out int64 1 : 0
case bool/3x1-axis1
tol 0
in x bool 3,1 : 1 0 1
arg axis int 1
out int64 3 : 1 0 1
case bool/2x0x3-all
tol 0
in x bool 2,0,3 :
arg axis none
out int64 - : 1
case bool/2x0x3-axis0
tol 0
in x bool 2,0,3 :
arg axis int 0
out int64 0,3 :
case bool/2x0x3-axis1
tol 0
in x bool 2,0,3 :
arg axis int 1
out int64 2,3 : 1 1 1 1 1 1
case bool/2x0x3-axis2
tol 0
in x bool 2,0,3 :
arg axis int 2
out int64 2,0 :
case bool/2x0x3-axis1-keepdims
tol 0
in x bool 2,0,3 :
arg axis int 1
arg keepdims bool 1
out int64 2,1,3 : 1 1 1 1 1 1
case bool/2x0x3-all-keepdims
tol 0
in x bool 2,0,3 :
arg keepdims bool 1
out int64 1,1,1 : 1
case bool/2x0x3-axes-keepdims
tol 0
in x bool 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out int64 1,0,1 :
case bool/scalar-all
tol 0
in x bool - : 1
arg axis none
out int64 - : 1
case int8/n0
tol 0
in x int8 0 :
out int64 - : 1
case int8/n1
tol 0
in x int8 1 : 127
out int64 - : 127
case int8/n2
tol 0
in x int8 2 : 127 -128
out int64 - : -16256
case int8/n9
tol 0
in x int8 9 : 127 -128 -65 -83 83 30 27 64 47
out int64 - : -17735608063180800
case int8/special
tol 0
in x int8 12 : 3 0 127 1 3 -128 0 2 127 1 2 3
out int64 - : 0
case int8/3x4-all
tol 0
in x int8 3,4 : 127 -128 84 -44 63 9 -94 -57 -53 -57 -47 85
arg axis none
out int64 - : -7758492012083900416
case int8/3x4-axis0
tol 0
in x int8 3,4 : 127 -128 84 -44 63 9 -94 -57 -53 -57 -47 85
arg axis int 0
out int64 4 : -424053 65664 371112 213180
case int8/3x4-axis1
tol 0
in x int8 3,4 : 127 -128 84 -44 63 9 -94 -57 -53 -57 -47 85
arg axis int 1
out int64 3 : 60082176 3037986 -12068895
case int8/3x4-axis-1
tol 0
in x int8 3,4 : 127 -128 84 -44 63 9 -94 -57 -53 -57 -47 85
arg axis int -1
out int64 3 : 60082176 3037986 -12068895
case int8/3x4-axis-2
tol 0
in x int8 3,4 : 127 -128 84 -44 63 9 -94 -57 -53 -57 -47 85
arg axis int -2
out int64 4 : -424053 65664 371112 213180
case int8/3x4-axes0+1
tol 0
in x int8 3,4 : 127 -128 84 -44 63 9 -94 -57 -53 -57 -47 85
arg axis ints 0,1
out int64 - : -7758492012083900416
case int8/3x4-axes1+0
tol 0
in x int8 3,4 : 127 -128 84 -44 63 9 -94 -57 -53 -57 -47 85
arg axis ints 1,0
out int64 - : -7758492012083900416
case int8/2x3x4-all
tol 0
in x int8 2,3,4 : 127 -128 -97 92 -67 67 72 -90 -28 52 -41 40 -39 56 -86 -59 81 80 -71 90 80 74 -7 -66
arg axis none
out int64 - : -8694519760076931072
case int8/2x3x4-axis0
tol 0
in x int8 2,3,4 : 127 -128 -97 92 -67 67 72 -90 -28 52 -41 40 -39 56 -86 -59 81 80 -71 90 80 74 -7 -66
arg axis int 0
out int64 3,4 : -4953 -7168 8342 -5428 -5427 5360 -5112 -8100 -2240 3848 287 -2640
case int8/2x3x4-axis1
tol 0
in x int8 2,3,4 : 127 -128 -97 92 -67 67 72 -90 -28 52 -41 40 -39 56 -86 -59 81 80 -71 90 80 74 -7 -66
arg axis int 1
out int64 2,4 : 238252 -445952 286344 -331200 -252720 331520 -42742 350460
case int8/2x3x4-axis2
tol 0
in x int8 2,3,4 : 127 -128 -97 92 -67 67 72 -90 -28 52 -41 40 -39 56 -86 -59 81 80 -71 90 80 74 -7 -66
arg axis int 2
out int64 2,3 : 145068544 29088720 2387840 -11081616 -41407200 2735040
case int8/2x3x4-axes0+2
tol 0
in x int8 2,3,4 : 127 -128 -97 92 -67 67 72 -90 -28 52 -41 40 -39 56 -86 -59 81 80 -71 90 80 74 -7 -66
arg axis ints 0,2
out int64 3 : -1607593898287104 -1204482446784000 6530837913600
case int8/2x3x4-axes1+2
tol 0
in x int8 2,3,4 : 127 -128 -97 92 -67 67 72 -90 -28 52 -41 40 -39 56 -86 -59 81 80 -71 90 80 74 -7 -66
arg axis ints 1,2
out int64 2 : 4424076683576868864 618274581623898112
case int8/2x3x4-axes0+1
tol 0
in x int8 2,3,4 : 127 -128 -97 92 -67 67 72 -90 -28 52 -41 40 -39 56 -86 -59 81 80 -71 90 80 74 -7 -66
arg axis ints 0,1
out int64 4 : -60211045440 -147842007040 -12238915248 -116072352000
case int8/2x3x4-axes0+1+2
tol 0
in x int8 2,3,4 : 127 -128 -97 92 -67 67 72 -90 -28 52 -41 40 -39 56 -86 -59 81 80 -71 90 80 74 -7 -66
arg axis ints 0,1,2
out int64 - : -8694519760076931072
case int8/2x3x4-axes
tol 0
in x int8 2,3,4 : 127 -128 -97 92 -67 67 72 -90 -28 52 -41 40 -39 56 -86 -59 81 80 -71 90 80 74 -7 -66
arg axis ints -
out int64 2,3,4 : 127 -128 -97 92 -67 67 72 -90 -28 52 -41 40 -39 56 -86 -59 81 80 -71 90 80 74 -7 -66
case int8/2x3x4-axis1-keepdims
tol 0
in x int8 2,3,4 : 127 -128 -97 92 -67 67 72 -90 -28 52 -41 40 -39 56 -86 -59 81 80 -71 90 80 74 -7 -66
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 238252 -445952 286344 -331200 -252720 331520 -42742 350460
case int8/2x3x4-all-keepdims
tol 0
in x int8 2,3,4 : 127 -128 -97 92 -67 67 72 -90 -28 52 -41 40 -39 56 -86 -59 81 80 -71 90 80 74 -7 -66
arg keepdims bool 1
out int64 1,1,1 : -8694519760076931072
case int8/2x3x4-axes-keepdims
tol 0
in x int8 2,3,4 : 127 -128 -97 92 -67 67 72 -90 -28 52 -41 40 -39 56 -86 -59 81 80 -71 90 80 74 -7 -66
arg axis ints 0,2
arg keepdims bool 1
out int64 1,3,1 : -1607593898287104 -1204482446784000 6530837913600
case int8/3x1-all
tol 0
in x int8 3,1 : 127 -128 -89
arg axis none
out int64 - : 1446784
case int8/3x1-axis0
tol 0
in x int8 3,1 : 127 -128 -89
arg axis int 0
out int64 1 : 1446784
case int8/3x1-axis1
tol 0
in x int8 3,1 : 127 -128 -89
arg axis int 1
out int64 3 : 127 -128 -89
case int8/2x0x3-all
tol 0
in x int8 2,0,3 :
arg axis none
out int64 - : 1
case int8/2x0x3-axis0
tol 0
in x int8 2,0,3 :
arg axis int 0
out int64 0,3 :
case int8/2x0x3-axis1
tol 0
in x int8 2,0,3 :
arg axis int 1
out int64 2,3 : 1 1 1 1 1 1
case int8/2x0x3-axis2
tol 0
in x int8 2,0,3 :
arg axis int 2
out int64 2,0 :
case int8/2x0x3-axis1-keepdims
tol 0
in x int8 2,0,3 :
arg axis int 1
arg keepdims bool 1
out int64 2,1,3 : 1 1 1 1 1 1
case int8/2x0x3-all-keepdims
tol 0
in x int8 2,0,3 :
arg keepdims bool 1
out int64 1,1,1 : 1
case int8/2x0x3-axes-keepdims
tol 0
in x int8 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out int64 1,0,1 :
case int8/scalar-all
tol 0
in x int8 - : 127
arg axis none
out int64 - : 127
case int64/n0
tol 0
in x int64 0 :
out int64 - : 1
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
in x int64 9 : 9223372036854775807 -9223372036854775808 -48 -42 -14 -50 -78 68 5
out int64 - : 0
case int64/special
tol 0
in x int64 12 : 3 0 9223372036854775807 1 3 -9223372036854775808 0 2 9223372036854775807 1 2 3
out int64 - : 0
case int64/3x4-all
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 43 -68 41 89 5 -37 -16 37 -15 72
arg axis none
out int64 - : 0
case int64/3x4-axis0
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 43 -68 41 89 5 -37 -16 37 -15 72
arg axis int 0
out int64 4 : 656 -9223372036854775808 -3225 181152
case int64/3x4-axis1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 43 -68 41 89 5 -37 -16 37 -15 72
arg axis int 1
out int64 3 : 0 -675065 639360
case int64/3x4-axis-1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 43 -68 41 89 5 -37 -16 37 -15 72
arg axis int -1
out int64 3 : 0 -675065 639360
case int64/3x4-axis-2
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 43 -68 41 89 5 -37 -16 37 -15 72
arg axis int -2
out int64 4 : 656 -9223372036854775808 -3225 181152
case int64/3x4-axes0+1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 43 -68 41 89 5 -37 -16 37 -15 72
arg axis ints 0,1
out int64 - : 0
case int64/3x4-axes1+0
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 43 -68 41 89 5 -37 -16 37 -15 72
arg axis ints 1,0
out int64 - : 0
case int64/2x3x4-all
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -27 -34 77 -67 6 -87 47 -67 94 42 14 -93 80 -81 39 15 30 61 78 -63 52 44
arg axis none
out int64 - : 0
case int64/2x3x4-axis0
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -27 -34 77 -67 6 -87 47 -67 94 42 14 -93 80 -81 39 15 30 61 78 -63 52 44
arg axis int 0
out int64 3,4 : -14 -9223372036854775808 -2160 2754 3003 -1005 180 -5307 3666 4221 4888 1848
case int64/2x3x4-axis1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -27 -34 77 -67 6 -87 47 -67 94 42 14 -93 80 -81 39 15 30 61 78 -63 52 44
arg axis int 1
out int64 2,4 : 9223372036854772189 -9223372036854775808 -15228 124236 42588 87885 124800 -217404
case int64/2x3x4-axis2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -27 -34 77 -67 6 -87 47 -67 94 42 14 -93 80 -81 39 15 30 61 78 -63 52 44
arg axis int 2
out int64 2,3 : 0 2692998 -12432252 8436960 1070550 -11243232
case int64/2x3x4-axes0+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -27 -34 77 -67 6 -87 47 -67 94 42 14 -93 80 -81 39 15 30 61 78 -63 52 44
arg axis ints 0,2
out int64 3 : 0 2882989008900 139778693518464
case int64/2x3x4-axes1+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -27 -34 77 -67 6 -87 47 -67 94 42 14 -93 80 -81 39 15 30 61 78 -63 52 44
arg axis ints 1,2
out int64 2 : 0 9129484597446813696
case int64/2x3x4-axes0+1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -27 -34 77 -67 6 -87 47 -67 94 42 14 -93 80 -81 39 15 30 61 78 -63 52 44
arg axis ints 0,1
out int64 4 : -154125972 -9223372036854775808 -1900454400 -27009403344
case int64/2x3x4-axes0+1+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -27 -34 77 -67 6 -87 47 -67 94 42 14 -93 80 -81 39 15 30 61 78 -63 52 44
arg axis ints 0,1,2
out int64 - : 0
case int64/2x3x4-axes
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -27 -34 77 -67 6 -87 47 -67 94 42 14 -93 80 -81 39 15 30 61 78 -63 52 44
arg axis ints -
out int64 2,3,4 : 9223372036854775807 -9223372036854775808 -27 -34 77 -67 6 -87 47 -67 94 42 14 -93 80 -81 39 15 30 61 78 -63 52 44
case int64/2x3x4-axis1-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -27 -34 77 -67 6 -87 47 -67 94 42 14 -93 80 -81 39 15 30 61 78 -63 52 44
arg axis int 1
arg keepdims bool 1
out int64 2,1,4 : 9223372036854772189 -9223372036854775808 -15228 124236 42588 87885 124800 -217404
case int64/2x3x4-all-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -27 -34 77 -67 6 -87 47 -67 94 42 14 -93 80 -81 39 15 30 61 78 -63 52 44
arg keepdims bool 1
out int64 1,1,1 : 0
case int64/2x3x4-axes-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -27 -34 77 -67 6 -87 47 -67 94 42 14 -93 80 -81 39 15 30 61 78 -63 52 44
arg axis ints 0,2
arg keepdims bool 1
out int64 1,3,1 : 0 2882989008900 139778693518464
case int64/3x1-all
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 70
arg axis none
out int64 - : 0
case int64/3x1-axis0
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 70
arg axis int 0
out int64 1 : 0
case int64/3x1-axis1
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 70
arg axis int 1
out int64 3 : 9223372036854775807 -9223372036854775808 70
case int64/2x0x3-all
tol 0
in x int64 2,0,3 :
arg axis none
out int64 - : 1
case int64/2x0x3-axis0
tol 0
in x int64 2,0,3 :
arg axis int 0
out int64 0,3 :
case int64/2x0x3-axis1
tol 0
in x int64 2,0,3 :
arg axis int 1
out int64 2,3 : 1 1 1 1 1 1
case int64/2x0x3-axis2
tol 0
in x int64 2,0,3 :
arg axis int 2
out int64 2,0 :
case int64/2x0x3-axis1-keepdims
tol 0
in x int64 2,0,3 :
arg axis int 1
arg keepdims bool 1
out int64 2,1,3 : 1 1 1 1 1 1
case int64/2x0x3-all-keepdims
tol 0
in x int64 2,0,3 :
arg keepdims bool 1
out int64 1,1,1 : 1
case int64/2x0x3-axes-keepdims
tol 0
in x int64 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out int64 1,0,1 :
case int64/scalar-all
tol 0
in x int64 - : 9223372036854775807
arg axis none
out int64 - : 9223372036854775807
case uint8/n0
tol 0
in x uint8 0 :
out uint64 - : 1
case uint8/n1
tol 0
in x uint8 1 : 255
out uint64 - : 255
case uint8/n2
tol 0
in x uint8 2 : 255 0
out uint64 - : 0
case uint8/n9
tol 0
in x uint8 9 : 255 0 25 2 30 18 76 74 33
out uint64 - : 0
case uint8/special
tol 0
in x uint8 12 : 3 0 255 1 3 0 0 2 255 1 2 3
out uint64 - : 0
case uint8/3x4-all
tol 0
in x uint8 3,4 : 255 0 8 82 53 22 55 69 13 13 49 18
arg axis none
out uint64 - : 0
case uint8/3x4-axis0
tol 0
in x uint8 3,4 : 255 0 8 82 53 22 55 69 13 13 49 18
arg axis int 0
out uint64 4 : 175695 0 21560 101844
case uint8/3x4-axis1
tol 0
in x uint8 3,4 : 255 0 8 82 53 22 55 69 13 13 49 18
arg axis int 1
out uint64 3 : 0 4424970 149058
case uint8/3x4-axis-1
tol 0
in x uint8 3,4 : 255 0 8 82 53 22 55 69 13 13 49 18
arg axis int -1
out uint64 3 : 0 4424970 149058
case uint8/3x4-axis-2
tol 0
in x uint8 3,4 : 255 0 8 82 53 22 55 69 13 13 49 18
arg axis int -2
out uint64 4 : 175695 0 21560 101844
case uint8/3x4-axes0+1
tol 0
in x uint8 3,4 : 255 0 8 82 53 22 55 69 13 13 49 18
arg axis ints 0,1
out uint64 - : 0
case uint8/3x4-axes1+0
tol 0
in x uint8 3,4 : 255 0 8 82 53 22 55 69 13 13 49 18
arg axis ints 1,0
out uint64 - : 0
case uint8/2x3x4-all
tol 0
in x uint8 2,3,4 : 255 0 22 1 8 10 81 97 84 52 19 62 83 82 96 71 85 3 20 64 2 81 83 66
arg axis none
out uint64 - : 0
case uint8/2x3x4-axis0
tol 0
in x uint8 2,3,4 : 255 0 22 1 8 10 81 97 84 52 19 62 83 82 96 71 85 3 20 64 2 81 83 66
arg axis int 0
out uint64 3,4 : 21165 0 2112 71 680 30 1620 6208 168 4212 1577 4092
case uint8/2x3x4-axis1
tol 0
in x uint8 2,3,4 : 255 0 22 1 8 10 81 97 84 52 19 62 83 82 96 71 85 3 20 64 2 81 83 66
arg axis int 1
out uint64 2,4 : 171360 0 33858 6014 14110 19926 159360 299904
case uint8/2x3x4-axis2
tol 0
in x uint8 2,3,4 : 255 0 22 1 8 10 81 97 84 52 19 62 83 82 96 71 85 3 20 64 2 81 83 66
arg axis int 2
out uint64 2,3 : 0 628560 5145504 46389696 326400 887436
case uint8/2x3x4-axes0+2
tol 0
in x uint8 2,3,4 : 255 0 22 1 8 10 81 97 84 52 19 62 83 82 96 71 85 3 20 64 2 81 83 66
arg axis ints 0,2
out uint64 3 : 0 205161984000 4566305487744
case uint8/2x3x4-axes1+2
tol 0
in x uint8 2,3,4 : 255 0 22 1 8 10 81 97 84 52 19 62 83 82 96 71 85 3 20 64 2 81 83 66
arg axis ints 1,2
out uint64 2 : 0 13437198075086438400
case uint8/2x3x4-axes0+1
tol 0
in x uint8 2,3,4 : 255 0 22 1 8 10 81 97 84 52 19 62 83 82 96 71 85 3 20 64 2 81 83 66
arg axis ints 0,1
out uint64 4 : 2417889600 0 5395610880 1803622656
case uint8/2x3x4-axes0+1+2
tol 0
in x uint8 2,3,4 : 255 0 22 1 8 10 81 97 84 52 19 62 83 82 96 71 85 3 20 64 2 81 83 66
arg axis ints 0,1,2
out uint64 - : 0
case uint8/2x3x4-axes
tol 0
in x uint8 2,3,4 : 255 0 22 1 8 10 81 97 84 52 19 62 83 82 96 71 85 3 20 64 2 81 83 66
arg axis ints -
out uint64 2,3,4 : 255 0 22 1 8 10 81 97 84 52 19 62 83 82 96 71 85 3 20 64 2 81 83 66
case uint8/2x3x4-axis1-keepdims
tol 0
in x uint8 2,3,4 : 255 0 22 1 8 10 81 97 84 52 19 62 83 82 96 71 85 3 20 64 2 81 83 66
arg axis int 1
arg keepdims bool 1
out uint64 2,1,4 : 171360 0 33858 6014 14110 19926 159360 299904
case uint8/2x3x4-all-keepdims
tol 0
in x uint8 2,3,4 : 255 0 22 1 8 10 81 97 84 52 19 62 83 82 96 71 85 3 20 64 2 81 83 66
arg keepdims bool 1
out uint64 1,1,1 : 0
case uint8/2x3x4-axes-keepdims
tol 0
in x uint8 2,3,4 : 255 0 22 1 8 10 81 97 84 52 19 62 83 82 96 71 85 3 20 64 2 81 83 66
arg axis ints 0,2
arg keepdims bool 1
out uint64 1,3,1 : 0 205161984000 4566305487744
case uint8/3x1-all
tol 0
in x uint8 3,1 : 255 0 4
arg axis none
out uint64 - : 0
case uint8/3x1-axis0
tol 0
in x uint8 3,1 : 255 0 4
arg axis int 0
out uint64 1 : 0
case uint8/3x1-axis1
tol 0
in x uint8 3,1 : 255 0 4
arg axis int 1
out uint64 3 : 255 0 4
case uint8/2x0x3-all
tol 0
in x uint8 2,0,3 :
arg axis none
out uint64 - : 1
case uint8/2x0x3-axis0
tol 0
in x uint8 2,0,3 :
arg axis int 0
out uint64 0,3 :
case uint8/2x0x3-axis1
tol 0
in x uint8 2,0,3 :
arg axis int 1
out uint64 2,3 : 1 1 1 1 1 1
case uint8/2x0x3-axis2
tol 0
in x uint8 2,0,3 :
arg axis int 2
out uint64 2,0 :
case uint8/2x0x3-axis1-keepdims
tol 0
in x uint8 2,0,3 :
arg axis int 1
arg keepdims bool 1
out uint64 2,1,3 : 1 1 1 1 1 1
case uint8/2x0x3-all-keepdims
tol 0
in x uint8 2,0,3 :
arg keepdims bool 1
out uint64 1,1,1 : 1
case uint8/2x0x3-axes-keepdims
tol 0
in x uint8 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out uint64 1,0,1 :
case uint8/scalar-all
tol 0
in x uint8 - : 255
arg axis none
out uint64 - : 255
case uint64/n0
tol 0
in x uint64 0 :
out uint64 - : 1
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
in x uint64 9 : 18446744073709551615 0 24 79 78 17 49 45 57
out uint64 - : 0
case uint64/special
tol 0
in x uint64 12 : 3 0 18446744073709551615 1 3 0 0 2 18446744073709551615 1 2 3
out uint64 - : 0
case uint64/3x4-all
tol 0
in x uint64 3,4 : 18446744073709551615 0 46 78 74 31 4 8 95 50 99 1
arg axis none
out uint64 - : 0
case uint64/3x4-axis0
tol 0
in x uint64 3,4 : 18446744073709551615 0 46 78 74 31 4 8 95 50 99 1
arg axis int 0
out uint64 4 : 18446744073709544586 0 18216 624
case uint64/3x4-axis1
tol 0
in x uint64 3,4 : 18446744073709551615 0 46 78 74 31 4 8 95 50 99 1
arg axis int 1
out uint64 3 : 0 73408 470250
case uint64/3x4-axis-1
tol 0
in x uint64 3,4 : 18446744073709551615 0 46 78 74 31 4 8 95 50 99 1
arg axis int -1
out uint64 3 : 0 73408 470250
case uint64/3x4-axis-2
tol 0
in x uint64 3,4 : 18446744073709551615 0 46 78 74 31 4 8 95 50 99 1
arg axis int -2
out uint64 4 : 18446744073709544586 0 18216 624
case uint64/3x4-axes0+1
tol 0
in x uint64 3,4 : 18446744073709551615 0 46 78 74 31 4 8 95 50 99 1
arg axis ints 0,1
out uint64 - : 0
case uint64/3x4-axes1+0
tol 0
in x uint64 3,4 : 18446744073709551615 0 46 78 74 31 4 8 95 50 99 1
arg axis ints 1,0
out uint64 - : 0
case uint64/2x3x4-all
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 2 26 95 19 14 32 9 86 23 57 91 93 88 13 9 8 29 74 84 91 53 66
arg axis none
out uint64 - : 0
case uint64/2x3x4-axis0
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 2 26 95 19 14 32 9 86 23 57 91 93 88 13 9 8 29 74 84 91 53 66
arg axis int 0
out uint64 3,4 : 18446744073709551525 0 176 338 855 152 406 2368 756 7826 1219 3762
case uint64/2x3x4-axis1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 2 26 95 19 14 32 9 86 23 57 91 93 88 13 9 8 29 74 84 91 53 66
arg axis int 1
out uint64 2,4 : 18446744073709550761 0 644 47424 68796 67704 135256 63492
case uint64/2x3x4-axis2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 2 26 95 19 14 32 9 86 23 57 91 93 88 13 9 8 29 74 84 91 53 66
arg axis int 2
out uint64 2,3 : 0 808640 1014714 9681672 154512 26738712
case uint64/2x3x4-axes0+2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 2 26 95 19 14 32 9 86 23 57 91 93 88 13 9 8 29 74 84 91 53 66
arg axis ints 0,2
out uint64 3 : 0 124944583680 27132145408368
case uint64/2x3x4-axes1+2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 2 26 95 19 14 32 9 86 23 57 91 93 88 13 9 8 29 74 84 91 53 66
arg axis ints 1,2
out uint64 2 : 0 3105873727611022336
case uint64/2x3x4-axes0+1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 2 26 95 19 14 32 9 86 23 57 91 93 88 13 9 8 29 74 84 91 53 66
arg axis ints 0,1
out uint64 4 : 18446744073650731036 0 87104864 3011044608
case uint64/2x3x4-axes0+1+2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 2 26 95 19 14 32 9 86 23 57 91 93 88 13 9 8 29 74 84 91 53 66
arg axis ints 0,1,2
out uint64 - : 0
case uint64/2x3x4-axes
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 2 26 95 19 14 32 9 86 23 57 91 93 88 13 9 8 29 74 84 91 53 66
arg axis ints -
out uint64 2,3,4 : 18446744073709551615 0 2 26 95 19 14 32 9 86 23 57 91 93 88 13 9 8 29 74 84 91 53 66
case uint64/2x3x4-axis1-keepdims
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 2 26 95 19 14 32 9 86 23 57 91 93 88 13 9 8 29 74 84 91 53 66
arg axis int 1
arg keepdims bool 1
out uint64 2,1,4 : 18446744073709550761 0 644 47424 68796 67704 135256 63492
case uint64/2x3x4-all-keepdims
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 2 26 95 19 14 32 9 86 23 57 91 93 88 13 9 8 29 74 84 91 53 66
arg keepdims bool 1
out uint64 1,1,1 : 0
case uint64/2x3x4-axes-keepdims
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 2 26 95 19 14 32 9 86 23 57 91 93 88 13 9 8 29 74 84 91 53 66
arg axis ints 0,2
arg keepdims bool 1
out uint64 1,3,1 : 0 124944583680 27132145408368
case uint64/3x1-all
tol 0
in x uint64 3,1 : 18446744073709551615 0 79
arg axis none
out uint64 - : 0
case uint64/3x1-axis0
tol 0
in x uint64 3,1 : 18446744073709551615 0 79
arg axis int 0
out uint64 1 : 0
case uint64/3x1-axis1
tol 0
in x uint64 3,1 : 18446744073709551615 0 79
arg axis int 1
out uint64 3 : 18446744073709551615 0 79
case uint64/2x0x3-all
tol 0
in x uint64 2,0,3 :
arg axis none
out uint64 - : 1
case uint64/2x0x3-axis0
tol 0
in x uint64 2,0,3 :
arg axis int 0
out uint64 0,3 :
case uint64/2x0x3-axis1
tol 0
in x uint64 2,0,3 :
arg axis int 1
out uint64 2,3 : 1 1 1 1 1 1
case uint64/2x0x3-axis2
tol 0
in x uint64 2,0,3 :
arg axis int 2
out uint64 2,0 :
case uint64/2x0x3-axis1-keepdims
tol 0
in x uint64 2,0,3 :
arg axis int 1
arg keepdims bool 1
out uint64 2,1,3 : 1 1 1 1 1 1
case uint64/2x0x3-all-keepdims
tol 0
in x uint64 2,0,3 :
arg keepdims bool 1
out uint64 1,1,1 : 1
case uint64/2x0x3-axes-keepdims
tol 0
in x uint64 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out uint64 1,0,1 :
case uint64/scalar-all
tol 0
in x uint64 - : 18446744073709551615
arg axis none
out uint64 - : 18446744073709551615
case float32/n0
tol 0
in x float32 0 :
out float32 - : 3f800000
case float32/n1
tol 0
in x float32 1 : 3fa882c6
out float32 - : 3fa882c6
case float32/n2
tol 0
in x float32 2 : bfdf2be5 be9a4f84
out float32 - : 3f0685b9
case float32/n7
tol 0
in x float32 7 : 3edda0e1 3ee54e39 3e7b14b6 bfba1559 3fdfa8f3 3fb99035 be24f3da
out float32 - : 3ce70137
case float32/n8
tol 0
in x float32 8 : 3fa41428 3f9473ec 3ff65577 3f7903c0 3dfe91eb bfee5d49 3f6e9ff1 bf0c75b7
out float32 - : 3ea8b054
case float32/n9
tol 0
in x float32 9 : bf9fdd42 3ffae9ec 3fd48db5 3fe6ff43 bf06d875 3d168c9e 3fd255ef 3fc3c7c5 bedc1a8a
out float32 - : be1d294d
case float32/n16
tol 0
in x float32 16 : 3e9a5197 3e166e00 3f6ebdde bff13d81 3e1591b8 3fe56f95 3fd1e65e 3f31195f befbc982 3f374c1f bef4147a bdd055c7 bf042f96 bfced7ca 3ee400a7 3f6760df
out float32 - : 390afd94
case float32/n100
tol 0
in x float32 100 : 3ffe8305 3f855f05 3fad9293 bf014f63 3fdce26a bf123b42 bf00c96e bfed49bc bfb77b42 bfb41b26 3fda7039 3fcf68d6 be87e6b7 bfd89237 bf017fd6 beb9675f 3f8c3dee be8ef080 bf456785 bfa3220c 3d99f7f7 bddc725b bf023d40 3fb91bcd 3fa79986 3f97d7f3 3f7c104f bf3ae90a bfb99cbf bf0af41c 3ccfaff0 bf83fda8 bfa50e52 bfa6ff43 3fd78f48 bfaca573 bf22f404 3f003be2 bf8ca4ad bda25cc9 bdcee872 bfef250e bf354ff0 3f8383e9 3fbed56d 3ff57784 bf0906d6 bf96a709 3f15aaa9 3f750549 3fc34144 3f12efd2 3f86fb6f 3f3f7857 bf8d6ef7 3eaf52e5 bfe7ef48 3f85ce78 3fc5ff5e 3eb88d6a be758834 bf2df744 3f44076c bf8727c3 3f8d8245 bfcbd213 3fc825fa bd05d477 3ff4555b bf4e0dcf beffd170 3ef16398 3f46f462 bfc13c55 bf0328b4 3f50c752 bf02219a bf642bdf 3f3b8408 bff7e860 bfb2c6be bfbc7d19 3fc7c2d5 bf4b17f5 bff9a5ba bf39d05c 3f9340ff bfdc6b3b bf217d49 bf55e05c bf8ef6d9 bfbdaace 3f34b141 3fc06f66 3fa507bc 3ed68dce bf98ed1d 3ff0e40d 3f44b5cd bfdf3c10
out float32 - : 30c77753
case float32/n129
tol 0
in x float32 129 : be7b0b3a bf956a71 bedf2aab bfeeb8de 3ebeb419 be1a2ed7 3ff4019c bfc4ee2e 3e103489 becb1fe1 bf0497a8 3f28e783 bf6587aa 3fe8c1dc bfb47cb6 bfb15c8f 3ecd27f3 3ecca3d0 bed489e7 3fc7dc97 bf6baf08 3f2e40e1 bf902e2b bfa8c6f9 3f76909e 3fcc667f bd596dd1 bfa891ee 3f61a8ab bd14e1d5 3f882578 3fa6f8ba bf53259e bf673b5a bfffddff bf7dd0f1 bed6f516 bfa5d5d2 3f9b05e8 bdbfbb3a bff592ef 3d11e0c3 3f8af68f bf774eb0 3de533d3 3fed74bf bf97984a bf3ec29e bf2da81a bf7cabb3 3ec7a182 3ffadff2 bf1537a9 bfd6e70d 3dd858fa be980ef6 3dd605dd 3f82b968 bfde9bce 3ffe6b0e be9c00e8 beec6b2d bf43d030 3fba3a8b 3f1de819 3ed5ec86 3ff4aee6 3f8301f0 bea8d3c4 3f8ee9b8 bde2e48b 3fcc1936 bf5e0728 bfc6352b 3fbd0a1f 3f4e77cc bfb21ea0 3f1525d2 bf7b75fe bfbaa63e 3f8b7a19 bf10798b 3f0e4892 be55bf93 3dde290a 3fc01230 bed262c2 bfb53936 bf78db0c 3fff48dc 3fa15196 bf7dda31 3fc65e17 bfac180c 3e9ea405 bf6f5c66 be29044c 3fc19ff3 3f80a0fb bee8a54c 3f6fb32d 3fe98b80 be5c4911 3fbf5c9d 3ed1003f bede16d5 3fd3b316 3e9aa1db 3fd08509 3f99df75 bfb75d7b bf5adb29 3ef7341c 3f199899 3fc84816 3fc68080 bed739e7 bfe5a15a bd8cc8c5 bfafbad9 3a145fa9 3e7b183c bfa6eb53 3ff5ec30 bfe26429 bfc70c19 bf02e61a bfe1769d bfd70efe
out float32 - : 9c4c15f0
case float32/n1000
tol 0
in x float32 1000 : bf445d67 bfea2ce4 3f15581d 3f561ce0 3ee24da9 3c3d1167 bfc35f04 3f4bd49a bf57ec3e 3fa33039 bfb3770d 3d8b4aff 3f53825e bff38138 becf0f8b 3f8fe06d bfc4a193 3ff96e58 bfc12692 3fec5e03 3ffedfd7 3f56ee95 bf9054eb bfa6beb7 3ff34e6f bf72f460 bfb85e9f bf3afd76 bebc5808 bf69c316 3f91709a 3f8c46b0 bfe0a379 bf4f30da 3fe336c2 bfb70107 3f66a74b bfb741b4 3e1a0f69 bf1cb43a 3ffa17be bfa932f3 bd01e330 bffcb626 3f12b5b5 bff70f1d 3eeb3f84 3f8875a8 3fd7bd45 3fdb1dce 3fc34392 3fcf4274 3f711ac0 3f6c290b 3f64c854 3ec3db40 bfce5508 beb1769e bf7d6e2b 3f3852a1 be77a9a5 3f4c526e bf309e3c 3cc99c2b 3ffb1561 3fc96b70 bf22b1a4 3f9ba526 3f8f53df 3f89437c bf88e40f bf19dbac 3e39eba9 3f816a16 3ebbaa39 3f819b80 3f710805 bf22e12c bff094a8 bf6fa641 3fb8c44e be888c75 bfe86c31 3fdea990 3e270efe 3e63c306 bf7abbf7 3f130b53 becd8ea3 bf20540a 3ed5e6f3 bf8203bf bf7168c5 bfe7ecc0 3faffeff bfd616a2 3f80da3a bf2bd72f 3e244c3a 3fbc862a 3fdb6136 bf1ddc85 bfae7dfc 3de736d6 bfea8a60 3f79d8d4 3ebc2027 bf7c6ec9 3f655e5e 3fc001e2 3fe47fff bfc4ee94 3ff24d12 3f2a825a 3ffe2c65 bf8c0f96 3fdf39c9 3ce61fc9 bfebc2a6 bf1e2fa2 bfe56880 3e8d695a bfe8d373 3f69c8d7 3f63d270 3febad01 3fbc012a bfdc2295 bfdd314c 3e2d1c57 bfcaa31b bf4bdfad bfd7cea6 3fee84d3 3f9c6610 3faccd7c 3fce3359 3fd099f5 3e0fa9ca bf00989c bec6e427 3ffad79f 3f0656cb 3fac88fd 3e5fc467 3fda327e 3d94c58e 3f955632 3f47ed92 3f2ade0f 3fbe1e65 3f3acccd 3fb5017b 3e0a1e1d 3f9d08af be893d1e bf9c5902 3fedcdfe bf5dce3c be1b3b93 3f63a6ef bf14f665 3fbcad14 bf9d00c2 3f2372b8 3f823b63 bf95ffab 3fc50330 3ee2e7f0 3eb3ab6e 3eba9f36 3e64352a bf9816c8 bfab7797 bfa7338a bf8b2f0c bee8100b be07066d 3f8cb461 bffe3635 3faa0552 bf9fa31a bf1e348b 3fc7cee9 3f88eb05 bfc30a09 3ee57f39 3ffbf6b1 3fecb3ed 3f1e85ed 3fecb7ca bd42d5f5 3f9e2e71 be615407 bfcce503 3f0fcfbf 3f85d66d bf127051 3f94a6f4 3faa1c8c 3ffe66e1 3f9cad88 3fcd9c0b bfd80421 3e9a4d5f 3f829637 3f7009ff 3c4267de 3fae7ff3 bfd29034 3fec1665 bfbf9c73 3f59b47e bf3e3c97 bfbe135c 3f8da75b 3f86adbe bf9b8000 3ff24394 bfd31563 bfcd8294 3fc83832 bff8d7be bf65bd11 bfb402ba 3f8981ee 3ed1fd63 bf8add0f 3d2e0662 3f92e486 bf3b7010 3fe757da 3f9bb413 3f723605 3f5e3823 3e9fbf07 3f921826 3eabb7bd bebbf403 be5b455b bfbbdcc7 3caaee12 bfe11c62 3fb3367a 3fc3388f bf0ddd10 3f7173e8 3fbd95c9 bf421916 be255041 3eb6f427 3f8b52cd bfcfef86 bf199443 bfd463de bfccf10b 3f3bba78 3fc51dd9 3d849240 3fa79f08 3fbdebd4 bfd4d8f0 bfa9fb47 3f6fb7ff bf4712d1 be4bfab0 3e9e6751 be4b97dc bfd367c1 3f97ce5e 3fac929c bf934bd1 bfabdc42 bff04869 bfdc186a 3f8dc6b8 3e8d5904 bee90a62 3e964ce5 3fa201c8 3f4d02a1 3fa159e5 3ee0cf42 3fbc792d bedf0b0d 3feb687a 3f560746 3f969d84 3fc632da 3faeb7e3 bfeb1fe1 3fd6ba68 bfc71307 be9fa1a7 3db087f0 3f779e59 be2fd160 3fdc17f2 bf66806c bf0f875a bfcb49b0 bf58b45e bff1f4ea 3e874590 3f837bc7 3fed3953 3f856f54 3f7270f5 3fde8d55 3ecabd91 bfa65c6d bf7f6589 beb1fcd5 be9d13a1 3fd273b9 3ffe16d5 3f863f83 bece3c25 bfd5ca90 bf05ca0f 3ff863e8 bdd6e3d8 be66f606 3fe367ec bf0bb737 3fa8545d 3ff9a029 3f644850 bfe373d4 bf46180e 3fdf655a 3da603f1 bf087d78 3e2f64bd 3f8ca983 bfa2c627 3f72732a 3e7df1d5 3e608480 3e4cd8a8 3fa3106f 3fdd10d1 bf8a95d5 3f8f82e6 bf451091 3edbaf4c bf0710e1 3e26a526 3ee61d64 3fd2aed2 3d1003dc 3e6d9703 3fa9ddac 3fdcea3a 3e8af0ba bf44b621 3ff43e3e 3f7aa2bc 3e9ef782 3fed31a9 3fd8cdf2 bfc0a538 3fd8c8d0 3fef294c bfa8d2ad bfef5691 bf93a18e bfc82940 bfe68ece 3bf2a431 3f83a808 3fa0a97b 3f73f22f bff023f3 bfa405b4 bffff384 3fbec9e1 bfe56db8 3ffed192 3eaa2ad4 bea005a7 3ea2d47a bfb7f71c 3f12b40e beee1ab0 3f3dba82 3f8ae58a bf6cea52 bfc9a385 bfd76ebb bf1983b3 3f2701b4 3f7a2dd4 bec11b67 3fc50152 3fc3f76a bf8ecdb3 bd212973 bfe8f1f8 3fa0e9ea 3fd54081 3cc8fa43 bf3a3c3e 3f13cb88 bfa4453f 3fb1b977 3f9981fe bf06b80b bc880333 bfcecbe1 3fe162d9 3fc601f8 3f7a10a3 bf5a6043 bfcd835f bf6a748b be0c5705 3fbb7f7e bf67a22e bdbcb329 3f6a233f 3f604c29 3f84894d bf012b17 bff85fae bfdf89bb be60dc75 bef2bf25 3e8c841a 3f856d4f 3ed4317a befa8efb bf3085c5 bf59c6d6 bf01524d 3e73f4f2 bf4b0b8b bfe082ab 3d402423 3fef16b6 bfbf8793 3ee56080 bf95f233 3f976965 3ec69f58 3f41eb0c bf8616cb bfc2a118 3fed8106 bd16148a 3fd8a77b bdf0fda1 3fc16f8a 3feb8853 3fce23ea bfb83582 3f15f81a bfcba934 3da2ca94 3fe443aa 3f5898c2 bf8e9bed 3e7f4fd3 bfe2f47d becdac8c bfcbbabd bfd3ab28 3ef19428 be621e19 bcda9246 3f77b3e0 3f1c24e7 bf803791 3fbfaac2 bfd8a0b6 3ff9d639 3fca5cd4 beb6ac7a 3ffe3c6f 3f03d5f8 3f5449bb 3fe4457b 3faa8f2c bf580a95 beab27d0 3fde07cd 3eb13d67 bed0af72 3edf9c24 3f618304 3d612f0f 3fd58f57 3ff558b6 3ff70495 3f8d7b0d 3f9c5a6a 3fe53104 bfd0e08e 3de9bcd2 3f819419 bf19133a 3fded03f 3f82c20b bfcef0f7 bf0c9118 bf33b3a5 bf7ad8ae bfa0062f bdc462ea bf2fe1a6 3f36d15f 3e933b5c bfa96ef6 3f960961 bfdcb4ca 3d93b988 3fe0ca9b 3f1aaf78 bee68fe6 3fd5bc71 3fda1623 3eca03ce bf7484f9 bf9aba2b be19e316 3ee53b11 bfa821e0 bf64d3a7 bf7ab51d bf3cbfd9 bfe3bc8c bfe95318 bf88d020 3f2bd628 bf86a56e 3f72951e 3f66efbe bf4e2f93 3fceec02 bec0e4c2 3fe35ed3 bf8f19b2 3fed7f7b 3f530352 be1c3bcf be1f8fa3 3d6d58cc 3f0dfcfc bfbdc8b7 3fc352c0 3fc9445a 3e18caf5 bc6e6e52 3e36ad2e be1547ca 3f15b37b bf43e2ff 3ec2781f 3d4746d6 bf968f3f 3fa7d14a bfeac4dd 3fbee97b 3fff77ed 3fd3fa7d bf1d89c0 be392c6d bff4ce71 bead99eb 3fce7820 bf9b4758 bef2acc2 bf198d86 3fc183c7 bf81e5a7 3ce05567 3fff00f7 bfe0da93 bfbeb629 3f15efd3 3f1b33a4 bf697e00 bf8e3853 bfeb0bf3 bf9fe715 bf74a30b be848c0d bf578110 bef07614 3eb64e30 bfb33710 be86d405 3f1273f9 bef85d36 bf43bb71 bee803d8 bff33793 bff46ca1 beec3281 be842e63 bf9ebcc4 be7b6ab1 3f99c1f3 3fc100f2 3f763ec9 bfc21623 bff799ef bead5c0d 3f263a00 bf5727e1 3f81a224 3f8b25dd bfd60878 3f2a4dde bef87a5f 3ff72f6a bff1a152 bdd659fc 3daa40a2 bf0720c1 3e9f84a8 bf7d5451 3f4c5ef6 bffc7be0 bc0ec745 bfdbb37b bf0716e6 bfa8f300 3fbacf75 bfb98eb6 3ffde7ea bfc58f4d bf4e15f9 3e9575df 3df88079 bfd3b5d0 bc9695a1 3f8059d6 bfdeef7e 3f44db9a 3f4ba408 3fa156b5 3f941bc9 bd5821e3 3f48dd20 bfcf98fc bfa53cfd bfdaba19 bfb066f5 3c3d98c5 bed5b951 3f518acd 3eb7963d 3dd2a990 3e89512a bf9d11a5 3fe162a4 3f1190dc bfbfd6b9 be8c7a7c bf820af5 3fe8e053 3ea427f5 bfb95d87 3f3bb4d9 bfba4a0a bfb9b665 3f71676e bf832431 3f906fc3 3fcf449f be93a8ab 3f572e88 3fad38a3 bf9df127 bfa8aef4 3f49bb1c 3e90e3c2 3eb47bae bf87a625 3f435bdd 3f9ad955 3f8767fa bf3ce266 3fcd91c1 3fe7f413 bfcac8b7 bfce338a 3fd28090 bfa54312 3f3eb462 3d99eee5 3fbe0f66 3f577496 bfa4c52c 3f970fb5 3f2401ee 3f832c4e 3d894b70 3f64f37b 3ff1a2ac bfe896c2 bdc70a19 3f109ba7 bf67ea7e 3f8b0db3 bf8d4231 bffb4383 3e2dd258 3fa189bd bf3ba11a bfbf8ad1 bef71073 3f8010a4 3e420e00 3fe18dcf bf0c77ba 3f8081fd 3fb4c835 3fa4fbb5 3f80bb01 3e4a5f45 3f11fa96 3fe45661 3f4e08b9 3f3522dc bfc498db 3fd366e0 bed7f69d 3f7ec310 bfefaa60 3fb91769 bf993ab5 3faeefb2 bf0024a2 3f057399 3f910c26 bf20396d 3f4879d2 bfdefbad bfdec852 bf64cd31 bfd354b7 bd108ca6 3fb0711e 3ebe3b7c 3f806241 bfa51ae6 3eb34468 be96de28 3f3cc98b bf82d6ec 3fe4fa1c 3d1ebdce bf2569e9 3e3053bf bf347bb4 3f7f0562 3d9c54d6 3fd202f8 bd8e67bd bdd3c25f bea3955e bfeded4e 3f96c93e 3fff3b5a 3fa09f99 beebcf34 3ff6d235 bfadf775 3f4fb317 bf7c7689 3f2dab70 bfa479da 3e9b09bf 3f3a2b9f 3da09391 3f65e5bb bfa0407f 3f18efb5 bfdef0ed 3fb528fa 3f07fb4a bfa3802a be02cc00 3fd6d168 bf9b37f8 3e00485a 3f2fc158 3f85ba64 bf392e7e 3f12376e 3f3576b4 3fffeb56 3f11faf8 bffda201 be133d47 bf4516c6 bf3b9c13 3ea3cede 3f2a0c1e 3fabb79b bff07133 3ff90aa3 bfd5dd0a bf8684f1 bff4b861 3fc65130 bff178c0 bfc8bba3 3f4a4dcb bfb95efb bf5f296e bf6df9f6 3fa23c47 bfad7813 bfff1af0 be842eee 3f6550e8 bf2295ab 3d935a7c 3ff7fdba 3ff61f4d 3f9e0420 bf93aadc bfa18b29 3fdc3bfd bf8e8902 bf433d86 bfd473d3 3f1435eb bfd8561f 3d8dbd66 3fd0afd5 bf873d4f bfcb80e8 3f83c12b 3fab561d 3f4ef239 bfbfd10e bff4108b bf592ea9 be9b2be6 bead0ce5 3f09083c 3f9c1839 3fef8137 3e2deac7 3edea709 3f9e94b0 3d777e19 bd33022a bbc072dd 3fcc8a95 3fe68904 3fd414db 3fa7c34c 3fa4f0e9 be4db4d1 bf462bbd bedfdec0 3fdc879d 3f802d35 bf201a4d 3fcb8a98 3fc55481 bee54712 3e96c8dd 3f3e41ba bfe8d48d 3fefc1ed bea5f5e7 3ebcf477 3e1a6d66 bf19a47d bfd72e77 bf045fea 3db4de4a bf530db9 be813ff7 bf119ab0 bf590f10 bf803bd3 3f9b5cd8 3fd86f10 bf0e3b6b bec9116d 3ea27b7b 3fbbb7e7 3fddee8e 3f5237a2 becd7736 3f3f1647 bf6963ea bfe4a288 bf8000df bfe206bf bf841d58 bec048df be4b77bf 3fe98366 3ffa3e61 3e30102f 3f2b9880 bf770b09 be43140f bd8f1ff5 3f956a14 3fb52df0 3f9d7881 3f9f66fd bfccf85f 3e32ca93 bffbf20e 3fb4b839 bfcca0ac bf863cdc bf14f276 bf4adf62 3f89d889 3f3be02f 3f97bfe9 3fd35ea6 bfd44ac6 be6c10b4 3fc75169 be39bec7 bfca0ecd 3ecf702d 3fb9595d 3f1d56e7 bfc6f2ed 3fb1af42 bff18ed0 3ed313de bf1bf2cb bf876249 3faadb44 bf9cea6a bf90c3cf bf998123 3f97913f 3f3972c8 3f796255 3f27aa33 bf0f3690 be4b9300 3ff60a95 bf7c87f1 3e880bdf 3eeb775c 3ff6b66d 3fdf8694 be3c2930 bf8f087d bf2642cb be921403 bf1fce5b 3f937320 bf8d296e 3f65a269 befcf122 3fac78a4 3f0bd313 3f91349e bff4aaec 3e8a10cc bf7c2a58 3f45b3c8 bf4a46b0 3fffb052 bffbb8fd 3faded60 3e88ebe1 3fdb6064 3f8b596b 3f32dc0a 3fe847c7 be92676b beb86845 bf800714 bf9ebd1d 3e55fc31 3f94c3a6 3f2fad48 bce959ff 3ead6a54 3f84060d 3fc76355 3fd0315c bf8728d5 bfde96f8 3fa30bc8 bee9f490 bf38c54f be599b7d 3fcaa4e9 3e1c0965 3fb8e2da 3fceb95d
out float32 - : 00000000
case float32/special
tol 0
in x float32 14 : 40200000 80000000 00000000 7fc00000 bfc00000 7f800000 40200000 ff800000 00000000 80000000 7fc00000 3a83126f bfc00000 40e00000
out float32 - : 7fc00000
case float32/zeros
tol 0
in x float32 10 : 40200000 80000000 00000000 bfc00000 40200000 00000000 80000000 3a83126f bfc00000 40e00000
out float32 - : 00000000
case float32/minus-zeros
tol 0
in x float32 2 : 80000000 80000000
out float32 - : 00000000
case float32/zeros-both
tol 0
in x float32 5 : 00000000 80000000 00000000 80000000 80000000
out float32 - : 80000000
case float32/3x4-all
tol 0
in x float32 3,4 : 3f7304d0 3f977ea5 3fb6483c bf631e1e 3e8a3877 3f95cfa7 bfbc7450 3f845c6a bf602db9 bf30d891 3fde336c 3f3855d9
arg axis none
out float32 - : 3f042e5c
case float32/3x4-axis0
tol 0
in x float32 3,4 : 3f7304d0 3f977ea5 3fb6483c bf631e1e 3e8a3877 3f95cfa7 bfbc7450 3f845c6a bf602db9 bf30d891 3fde336c 3f3855d9
arg axis int 0
out float32 4 : be65cdb6 bf74f8e2 c068f0ed bf291c30
case float32/3x4-axis1
tol 0
in x float32 3,4 : 3f7304d0 3f977ea5 3fb6483c bf631e1e 3e8a3877 3f95cfa7 bfbc7450 3f845c6a bf602db9 bf30d891 3fde336c 3f3855d9
arg axis int 1
out float32 3 : bfb5b1de bef64b26 3f4193b8
case float32/3x4-axis-1
tol 0
in x float32 3,4 : 3f7304d0 3f977ea5 3fb6483c bf631e1e 3e8a3877 3f95cfa7 bfbc7450 3f845c6a bf602db9 bf30d891 3fde336c 3f3855d9
arg axis int -1
out float32 3 : bfb5b1de bef64b26 3f4193b8
case float32/3x4-axis-2
tol 0
in x float32 3,4 : 3f7304d0 3f977ea5 3fb6483c bf631e1e 3e8a3877 3f95cfa7 bfbc7450 3f845c6a bf602db9 bf30d891 3fde336c 3f3855d9
arg axis int -2
out float32 4 : be65cdb6 bf74f8e2 c068f0ed bf291c30
case float32/3x4-axes0+1
tol 0
in x float32 3,4 : 3f7304d0 3f977ea5 3fb6483c bf631e1e 3e8a3877 3f95cfa7 bfbc7450 3f845c6a bf602db9 bf30d891 3fde336c 3f3855d9
arg axis ints 0,1
out float32 - : 3f042e5c
case float32/3x4-axes1+0
tol 0
in x float32 3,4 : 3f7304d0 3f977ea5 3fb6483c bf631e1e 3e8a3877 3f95cfa7 bfbc7450 3f845c6a bf602db9 bf30d891 3fde336c 3f3855d9
arg axis ints 1,0
out float32 - : 3f042e5c
case float32/2x3x4-all
tol 0
in x float32 2,3,4 : bf437757 3f7cb327 3f8ddfcf 3fc644af bf7e5ed7 bf339d4c bf3d034c be9fc8b6 3f2e81aa bfad638c bf94d9b7 bfe667c1 3f1729ec bf54240c 3df29d7d bff5d712 bf6a0a59 3e2e6639 bc1c4cf0 3ff49477 3f932aa8 3fc5b1ef bffae0bd be4bca90
arg axis none
out float32 - : 38b86b2c
case float32/2x3x4-axis0
tol 0
in x float32 2,3,4 : bf437757 3f7cb327 3f8ddfcf 3fc644af bf7e5ed7 bf339d4c bf3d034c be9fc8b6 3f2e81aa bfad638c bf94d9b7 bfe667c1 3f1729ec bf54240c 3df29d7d bff5d712 bf6a0a59 3e2e6639 bc1c4cf0 3ff49477 3f932aa8 3fc5b1ef bffae0bd be4bca90
arg axis int 0
out float32 3,4 : bee6d6cd bf5167f1 3e0674d9 c03e664d 3f688cf9 bdf4b945 3be6cda1 bf18a7f8 3f48a311 c005e61e 4011df49 3eb76a96
case float32/2x3x4-axis1
tol 0
in x float32 2,3,4 : bf437757 3f7cb327 3f8ddfcf 3fc644af bf7e5ed7 bf339d4c bf3d034c be9fc8b6 3f2e81aa bfad638c bf94d9b7 bfe667c1 3f1729ec bf54240c 3df29d7d bff5d712 bf6a0a59 3e2e6639 bc1c4cf0 3ff49477 3f932aa8 3fc5b1ef bffae0bd be4bca90
arg axis int 1
out float32 2,4 : 3f0464fe 3f702b54 3f73a07b 3f5ec181 bf1ee3f8 be5f35eb 3b112a27 3f3af920
case float32/2x3x4-axis2
tol 0
in x float32 2,3,4 : bf437757 3f7cb327 3f8ddfcf 3fc644af bf7e5ed7 bf339d4c bf3d034c be9fc8b6 3f2e81aa bfad638c bf94d9b7 bfe667c1 3f1729ec bf54240c 3df29d7d bff5d712 bf6a0a59 3e2e6639 bc1c4cf0 3ff49477 3f932aa8 3fc5b1ef bffae0bd be4bca90
arg axis int 2
out float32 2,3 : bfa5a1b8 3e247dc3 bff768b4 3de40268 3b3a018c 3f31527d
case float32/2x3x4-axes0+2
tol 0
in x float32 2,3,4 : bf437757 3f7cb327 3f8ddfcf 3fc644af bf7e5ed7 bf339d4c bf3d034c be9fc8b6 3f2e81aa bfad638c bf94d9b7 bfe667c1 3f1729ec bf54240c 3df29d7d bff5d712 bf6a0a59 3e2e6639 bc1c4cf0 3ff49477 3f932aa8 3fc5b1ef bffae0bd be4bca90
arg axis ints 0,2
out float32 3 : be138596 39ef08bb bfab5f1d
case float32/2x3x4-axes1+2
tol 0
in x float32 2,3,4 : bf437757 3f7cb327 3f8ddfcf 3fc644af bf7e5ed7 bf339d4c bf3d034c be9fc8b6 3f2e81aa bfad638c bf94d9b7 bfe667c1 3f1729ec bf54240c 3df29d7d bff5d712 bf6a0a59 3e2e6639 bc1c4cf0 3ff49477 3f932aa8 3fc5b1ef bffae0bd be4bca90
arg axis ints 1,2
out float32 2 : 3ecdb555 39658164
case float32/2x3x4-axes0+1
tol 0
in x float32 2,3,4 : bf437757 3f7cb327 3f8ddfcf 3fc644af bf7e5ed7 bf339d4c bf3d034c be9fc8b6 3f2e81aa bfad638c bf94d9b7 bfe667c1 3f1729ec bf54240c 3df29d7d bff5d712 bf6a0a59 3e2e6639 bc1c4cf0 3ff49477 3f932aa8 3fc5b1ef bffae0bd be4bca90
arg axis ints 0,1
out float32 4 : bea45875 be516853 3b0a2604 3f22b15e
case float32/2x3x4-axes0+1+2
tol 0
in x float32 2,3,4 : bf437757 3f7cb327 3f8ddfcf 3fc644af bf7e5ed7 bf339d4c bf3d034c be9fc8b6 3f2e81aa bfad638c bf94d9b7 bfe667c1 3f1729ec bf54240c 3df29d7d bff5d712 bf6a0a59 3e2e6639 bc1c4cf0 3ff49477 3f932aa8 3fc5b1ef bffae0bd be4bca90
arg axis ints 0,1,2
out float32 - : 38b86b2c
case float32/2x3x4-axes
tol 0
in x float32 2,3,4 : bf437757 3f7cb327 3f8ddfcf 3fc644af bf7e5ed7 bf339d4c bf3d034c be9fc8b6 3f2e81aa bfad638c bf94d9b7 bfe667c1 3f1729ec bf54240c 3df29d7d bff5d712 bf6a0a59 3e2e6639 bc1c4cf0 3ff49477 3f932aa8 3fc5b1ef bffae0bd be4bca90
arg axis ints -
out float32 2,3,4 : bf437757 3f7cb327 3f8ddfcf 3fc644af bf7e5ed7 bf339d4c bf3d034c be9fc8b6 3f2e81aa bfad638c bf94d9b7 bfe667c1 3f1729ec bf54240c 3df29d7d bff5d712 bf6a0a59 3e2e6639 bc1c4cf0 3ff49477 3f932aa8 3fc5b1ef bffae0bd be4bca90
case float32/2x3x4-axis1-keepdims
tol 0
in x float32 2,3,4 : bf437757 3f7cb327 3f8ddfcf 3fc644af bf7e5ed7 bf339d4c bf3d034c be9fc8b6 3f2e81aa bfad638c bf94d9b7 bfe667c1 3f1729ec bf54240c 3df29d7d bff5d712 bf6a0a59 3e2e6639 bc1c4cf0 3ff49477 3f932aa8 3fc5b1ef bffae0bd be4bca90
arg axis int 1
arg keepdims bool 1
out float32 2,1,4 : 3f0464fe 3f702b54 3f73a07b 3f5ec181 bf1ee3f8 be5f35eb 3b112a27 3f3af920
case float32/2x3x4-all-keepdims
tol 0
in x float32 2,3,4 : bf437757 3f7cb327 3f8ddfcf 3fc644af bf7e5ed7 bf339d4c bf3d034c be9fc8b6 3f2e81aa bfad638c bf94d9b7 bfe667c1 3f1729ec bf54240c 3df29d7d bff5d712 bf6a0a59 3e2e6639 bc1c4cf0 3ff49477 3f932aa8 3fc5b1ef bffae0bd be4bca90
arg keepdims bool 1
out float32 1,1,1 : 38b86b2c
case float32/2x3x4-axes-keepdims
tol 0
in x float32 2,3,4 : bf437757 3f7cb327 3f8ddfcf 3fc644af bf7e5ed7 bf339d4c bf3d034c be9fc8b6 3f2e81aa bfad638c bf94d9b7 bfe667c1 3f1729ec bf54240c 3df29d7d bff5d712 bf6a0a59 3e2e6639 bc1c4cf0 3ff49477 3f932aa8 3fc5b1ef bffae0bd be4bca90
arg axis ints 0,2
arg keepdims bool 1
out float32 1,3,1 : be138596 39ef08bb bfab5f1d
case float32/3x1-all
tol 0
in x float32 3,1 : 3f2e365b befbf7d7 bfe21073
arg axis none
out float32 - : 3f176aea
case float32/3x1-axis0
tol 0
in x float32 3,1 : 3f2e365b befbf7d7 bfe21073
arg axis int 0
out float32 1 : 3f176aea
case float32/3x1-axis1
tol 0
in x float32 3,1 : 3f2e365b befbf7d7 bfe21073
arg axis int 1
out float32 3 : 3f2e365b befbf7d7 bfe21073
case float32/2x0x3-all
tol 0
in x float32 2,0,3 :
arg axis none
out float32 - : 3f800000
case float32/2x0x3-axis0
tol 0
in x float32 2,0,3 :
arg axis int 0
out float32 0,3 :
case float32/2x0x3-axis1
tol 0
in x float32 2,0,3 :
arg axis int 1
out float32 2,3 : 3f800000 3f800000 3f800000 3f800000 3f800000 3f800000
case float32/2x0x3-axis2
tol 0
in x float32 2,0,3 :
arg axis int 2
out float32 2,0 :
case float32/2x0x3-axis1-keepdims
tol 0
in x float32 2,0,3 :
arg axis int 1
arg keepdims bool 1
out float32 2,1,3 : 3f800000 3f800000 3f800000 3f800000 3f800000 3f800000
case float32/2x0x3-all-keepdims
tol 0
in x float32 2,0,3 :
arg keepdims bool 1
out float32 1,1,1 : 3f800000
case float32/2x0x3-axes-keepdims
tol 0
in x float32 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out float32 1,0,1 :
case float32/scalar-all
tol 0
in x float32 - : bf26984c
arg axis none
out float32 - : bf26984c
case float32/3x9x20-whole-all
tol 0
in x float32 3,9,20 : bfdec2a8 bfea4d92 bd99898f bf93ca60 3f9d01e4 3f28112a 3eb6c762 3ef8eac0 3ff81fb8 3efb7143 bfcac81a 3e0084ff be5f584a bf5b9e6d bf8effa9 3ebfb657 3efafccc bfa3aa45 3f2adb58 bf7a6c50 3dd4f676 bfec8446 bfa741fc bf7cf19a bdee63b1 3faa8914 3fd7bebb 3f59c245 3fe452be 3fca57b0 3efbabea 3fa85ad0 3e811b34 3f411b1d 3fc48151 3ea56250 be7141a1 bfbb9dbe bfae3944 bf88cd35 3ef61f0b 3fdb1c42 3f6cd5ab ba2365f9 bffc6379 bf8bce83 bfe9c997 bfc483a2 bf073847 bf7ff5b7 be6ad455 3fac6b52 3f30ae52 bfb9d613 bf59f1bf bfce837f 3fa30aaa 3f2513fd 3fc8b9b2 3f7b55a2 bfca88d3 3de70d19 bf5befce 3f892818 bfe73a2e bee21f4c 3faf3af7 3f053c70 beefe6f1 bdd75e6c be70005e 3f2f4b37 3f7e1f71 3f537bee bd49cf23 bfa30c4a 3f3aaa46 be83b676 bec18577 bfd26d1d 3f3af877 bfd96ddb 3fb39693 beb5c918 3f96a0ea 3da62bc6 bf890e21 be4ceaff bf9f5704 bd8bfaf2 bfcf033d bf833122 bf362a78 3fc36d8f 3f1f1522 3e37131a 3fbb35dd bf3aa18f bff7a178 bf1d4618 3fc3fbb6 3d1ecb4a bf91b0de bf5c9e3a bfc49188 bc8a6eed 3ebc1b81 bffd79d6 bfdda9cb bfb1af8c 3fd32f47 becfe61e bffb97bf 3fe3a2b0 bf140fb2 bf939ea0 bf05795b bede3040 3f957e8d 3fcbad16 3fc5e935 3e781e07 bf8a4927 3fafcec5 bf067ec3 bf6ae142 3e6e5621 3f72473f 3e3c57cf bf883470 bf092b5d 3fdfd2b2 be84b10d 3fab0886 3f4d862c 3fcc19fd bf7495cd 3e9555d0 3e9be73e bfa67f49 bf8980dc 3f0ed8b9 3f258f7c bfd29762 3ed8420e bfbc53e3 be8d3e68 bf6847c4 bf09534d 3f86e12d 3f448980 3f4bf6d1 3d0a7e46 bfeb6b7c 3f8b09f2 3f69e2c5 3f018fe2 bffdaa9d bfc2e10f bf8491ee 3fe6823b 3f914a84 3f8685ec bf8da3ef 3fb3b107 3fc61634 bfeda82e bf23baff be82112b 3f97d279 3e8b216e bf1acc2f 3ea82791 bfac9bc9 3ff8b6a3 3fc26aa2 be5c25b9 3ed80019 3fc4cb21 3f89287f bfabc294 3fd94859 bd8b5818 bfa8b101 bfcf9a9f 3da31165 bec2fcf4 3f6f30ff 3f77c032 3ef4c151 3fa3a724 bfcf9b4d be942f96 bfa6d061 bdaa826c be8c2394 3fd250e2 3fab19c5 3f756c75 3fb97914 3fbe2e2b 3f8a33f0 3f4e68db bdd05578 bf6c021c bf85e67c bfe76649 bf945d8d bfe4864c bfb1ae20 3fc8f07a bf8402af 3fb59035 3f7a6457 bf908e93 be387d1b 3fd92bf1 bf255bd3 bfa00f33 3fd1ec51 3f2182f9 bfa90d5a bfffdab6 3fb7119d bfb325f4 3e4bd226 bfabad44 bfce3ed8 bf9f5fb1 bf2673d8 bdbe2e39 3ffd3f84 3f9c0a59 3fd55418 3e4fa320 be3ded43 3f2b4e47 3d262cb8 3edf5d19 bee3d2ad bfa6e155 3f8663f6 3f57569c 3f85a4dc 3eef61fe 3fd153de beec8b32 3fc1e346 3f91fc0f 3fc3d23d 3ee32100 bf63a349 bd68889f bfd3330c be2646ec bfeb1289 bed370fd 3ff44e23 bff839af 3fdc906a 3f0c7431 bf19b15e 3f9627ba 3f837c94 3fb2115a 3fb6811b 3ecaf5ee bf381a79 bfb30d93 3fb01366 bfec4cf6 3fc591c9 3eb24a35 3d89a92c 3fdaacee 3e62af7d 3fe9eecf 3fa46869 3f172aa9 3fade217 3f8d1ebd 3cc251c7 bee97492 bfb0564b 3db140f5 bf8a22dd 3f8b1513 bfbd6239 3f84cca4 bf2cbd81 3fe1fa39 3f0c9b22 bf3dc580 3eeff8db 3fdecf3a befcfc42 bfd2c31d bfd96afb 3f04f45c 3fb78780 bfe50b5f bfffc955 3fa14bb2 3fc0829b bf15819b bf2429be bf157d10 bfbf8ce7 3fd14af5 bfdaf8a4 3f78d9d9 3ff0f67f bf707b17 3f688fec bfc55bfb 3f850d6d 3f03ee9d 3e3d3f55 bebe1252 be570004 3fcac6b1 3fb9b9ad bf08e000 bdffb25e 3daa8b09 3ff64817 bf931e2b bfa268c9 3fe87980 3fd08dee 3fd20f0f bf24d23e 3f719ed6 3ff4d69b bf096a7e 3f07e0c5 bfa33a5e bded8757 bdd3c2d1 3e152946 3fd596e1 bfd8dfdd 3f945bf0 be92d4e9 3fc4effb 3fc605b4 3f3bd2d0 bc176b60 3ef39841 3fed4612 bfc87a9a 3cb504ef bf0919b0 3fcaaf2d 3fcfbcce bee3cca1 be928559 3f208804 3ce0cb36 bfa6dac4 3fca6581 be83cfea beca6baa bedfd4d2 bc4cb4dd 3f56d7f6 3fe7c4dd bf9f1042 3dd372cf 3e37a6f8 3f985248 bee6679b 3f1aec3e bfa956ff 3f24b38b 3fa732a7 bf2a95d1 beebac14 bfc256e2 3ff14e6d bfd6d3cd 3eaf1da6 be0137e1 3fc4c643 3fcb2e4e 3e1998eb 3f58d1c4 3ef3fa4d 3f7df2ac 3f1d9bbe 3fe484a7 3d9b92a6 3f88e49e beacd519 3fc54162 3e8a0a72 3e9a4803 bfd7ee18 3f95c234 3ffd8238 bff47fba be9de79d bf9a349f 3f8d6dcf 3feb1960 bfc4f863 bdd971f0 3f1f603b 3f847be0 3f9fa1c3 3f502ea7 3d31318c bfe98246 be8fc7dc bd2e844b bf88bb86 3fa932fa 3e3b9c78 bf7a157c 3f47af03 3fc621da 3fe1db2f be650542 bf49ecc2 3ff27981 3f3a67d5 bfc438f1 3fe7210b bf79a8a6 3f85e44e 3f93150a 3f54d166 3f63cecf be0fbec3 3f973b44 3f86db01 3f2c2eba 3e8017bf 3fe4aef1 bf0b0392 bff59199 bf277c09 3f22ee5b bfa52c67 bd269b87 3ef176a6 3f745549 3f43a976 3fd55459 bee48006 3f9128f6 3fad2d7a bfcf5a85 3fbd10a6 bf8763b4 be840d39 3f6477e8 be5f5d4e 3fa33c26 bf8c1b9c bfeee8fd bf1749af 3f8180f4 beb649de 3ff229f5 3fb4f4d9 3fcc23cc 3fa4df85 3f8e3c2d bfa331ea bf865cde bef6a342 bf632b94 3fff739a bfe587dc bfd8230a bfa78ee7 bfe17330 bf920fd3 bfd75402 be64729e 3f4fa901 3e5e8091 3eb20997 3f870359 3fac21c1 bfbf5d71 3fa5cfa8 bfaa4e21 3f88f13f 3fb95e50 bfe1e006 bf40d746 bf966994 3ea9cfbd bf9ed615 3fcd02af 3fd52b47 3fec3081 bee3c11a 3e9ec217 3fc4a900 3e204b9d bdfea0d6 bf886620 3fd083f8 3f7a7548 3f12ec47 bf32a19c bfdc2129 bf9ad290 3ff94a61 bef633ca 3fb0b7e6 3f78e63e 3fc8d758 bf46556d 3f6b1ef1 bf044fa2 3fa79d85 3fad7327 beba6132 bfa0307a bec1a13b bf9d14c5 3ffc2367 bfdc89d8 3fb2044c 3fb85866 3f173943 3b90e4e7 3bf8b0cf 3f87e697 3ff22476 3eb0fb6d bf76d32c 3f875bbb bfcd94ce bfecb991 3fe805bd
arg view str whole
arg axis none
out float32 - : 00000000
case float32/3x9x20-whole-axis0
tol 0
in x float32 3,9,20 : bfdec2a8 bfea4d92 bd99898f bf93ca60 3f9d01e4 3f28112a 3eb6c762 3ef8eac0 3ff81fb8 3efb7143 bfcac81a 3e0084ff be5f584a bf5b9e6d bf8effa9 3ebfb657 3efafccc bfa3aa45 3f2adb58 bf7a6c50 3dd4f676 bfec8446 bfa741fc bf7cf19a bdee63b1 3faa8914 3fd7bebb 3f59c245 3fe452be 3fca57b0 3efbabea 3fa85ad0 3e811b34 3f411b1d 3fc48151 3ea56250 be7141a1 bfbb9dbe bfae3944 bf88cd35 3ef61f0b 3fdb1c42 3f6cd5ab ba2365f9 bffc6379 bf8bce83 bfe9c997 bfc483a2 bf073847 bf7ff5b7 be6ad455 3fac6b52 3f30ae52 bfb9d613 bf59f1bf bfce837f 3fa30aaa 3f2513fd 3fc8b9b2 3f7b55a2 bfca88d3 3de70d19 bf5befce 3f892818 bfe73a2e bee21f4c 3faf3af7 3f053c70 beefe6f1 bdd75e6c be70005e 3f2f4b37 3f7e1f71 3f537bee bd49cf23 bfa30c4a 3f3aaa46 be83b676 bec18577 bfd26d1d 3f3af877 bfd96ddb 3fb39693 beb5c918 3f96a0ea 3da62bc6 bf890e21 be4ceaff bf9f5704 bd8bfaf2 bfcf033d bf833122 bf362a78 3fc36d8f 3f1f1522 3e37131a 3fbb35dd bf3aa18f bff7a178 bf1d4618 3fc3fbb6 3d1ecb4a bf91b0de bf5c9e3a bfc49188 bc8a6eed 3ebc1b81 bffd79d6 bfdda9cb bfb1af8c 3fd32f47 becfe61e bffb97bf 3fe3a2b0 bf140fb2 bf939ea0 bf05795b bede3040 3f957e8d 3fcbad16 3fc5e935 3e781e07 bf8a4927 3fafcec5 bf067ec3 bf6ae142 3e6e5621 3f72473f 3e3c57cf bf883470 bf092b5d 3fdfd2b2 be84b10d 3fab0886 3f4d862c 3fcc19fd bf7495cd 3e9555d0 3e9be73e bfa67f49 bf8980dc 3f0ed8b9 3f258f7c bfd29762 3ed8420e bfbc53e3 be8d3e68 bf6847c4 bf09534d 3f86e12d 3f448980 3f4bf6d1 3d0a7e46 bfeb6b7c 3f8b09f2 3f69e2c5 3f018fe2 bffdaa9d bfc2e10f bf8491ee 3fe6823b 3f914a84 3f8685ec bf8da3ef 3fb3b107 3fc61634 bfeda82e bf23baff be82112b 3f97d279 3e8b216e bf1acc2f 3ea82791 bfac9bc9 3ff8b6a3 3fc26aa2 be5c25b9 3ed80019 3fc4cb21 3f89287f bfabc294 3fd94859 bd8b5818 bfa8b101 bfcf9a9f 3da31165 bec2fcf4 3f6f30ff 3f77c032 3ef4c151 3fa3a724 bfcf9b4d be942f96 bfa6d061 bdaa826c be8c2394 3fd250e2 3fab19c5 3f756c75 3fb97914 3fbe2e2b 3f8a33f0 3f4e68db bdd05578 bf6c021c bf85e67c bfe76649 bf945d8d bfe4864c bfb1ae20 3fc8f07a bf8402af 3fb59035 3f7a6457 bf908e93 be387d1b 3fd92bf1 bf255bd3 bfa00f33 3fd1ec51 3f2182f9 bfa90d5a bfffdab6 3fb7119d bfb325f4 3e4bd226 bfabad44 bfce3ed8 bf9f5fb1 bf2673d8 bdbe2e39 3ffd3f84 3f9c0a59 3fd55418 3e4fa320 be3ded43 3f2b4e47 3d262cb8 3edf5d19 bee3d2ad bfa6e155 3f8663f6 3f57569c 3f85a4dc 3eef61fe 3fd153de beec8b32 3fc1e346 3f91fc0f 3fc3d23d 3ee32100 bf63a349 bd68889f bfd3330c be2646ec bfeb1289 bed370fd 3ff44e23 bff839af 3fdc906a 3f0c7431 bf19b15e 3f9627ba 3f837c94 3fb2115a 3fb6811b 3ecaf5ee bf381a79 bfb30d93 3fb01366 bfec4cf6 3fc591c9 3eb24a35 3d89a92c 3fdaacee 3e62af7d 3fe9eecf 3fa46869 3f172aa9 3fade217 3f8d1ebd 3cc251c7 bee97492 bfb0564b 3db140f5 bf8a22dd 3f8b1513 bfbd6239 3f84cca4 bf2cbd81 3fe1fa39 3f0c9b22 bf3dc580 3eeff8db 3fdecf3a befcfc42 bfd2c31d bfd96afb 3f04f45c 3fb78780 bfe50b5f bfffc955 3fa14bb2 3fc0829b bf15819b bf2429be bf157d10 bfbf8ce7 3fd14af5 bfdaf8a4 3f78d9d9 3ff0f67f bf707b17 3f688fec bfc55bfb 3f850d6d 3f03ee9d 3e3d3f55 bebe1252 be570004 3fcac6b1 3fb9b9ad bf08e000 bdffb25e 3daa8b09 3ff64817 bf931e2b bfa268c9 3fe87980 3fd08dee 3fd20f0f bf24d23e 3f719ed6 3ff4d69b bf096a7e 3f07e0c5 bfa33a5e bded8757 bdd3c2d1 3e152946 3fd596e1 bfd8dfdd 3f945bf0 be92d4e9 3fc4effb 3fc605b4 3f3bd2d0 bc176b60 3ef39841 3fed4612 bfc87a9a 3cb504ef bf0919b0 3fcaaf2d 3fcfbcce bee3cca1 be928559 3f208804 3ce0cb36 bfa6dac4 3fca6581 be83cfea beca6baa bedfd4d2 bc4cb4dd 3f56d7f6 3fe7c4dd bf9f1042 3dd372cf 3e37a6f8 3f985248 bee6679b 3f1aec3e bfa956ff 3f24b38b 3fa732a7 bf2a95d1 beebac14 bfc256e2 3ff14e6d bfd6d3cd 3eaf1da6 be0137e1 3fc4c643 3fcb2e4e 3e1998eb 3f58d1c4 3ef3fa4d 3f7df2ac 3f1d9bbe 3fe484a7 3d9b92a6 3f88e49e beacd519 3fc54162 3e8a0a72 3e9a4803 bfd7ee18 3f95c234 3ffd8238 bff47fba be9de79d bf9a349f 3f8d6dcf 3feb1960 bfc4f863 bdd971f0 3f1f603b 3f847be0 3f9fa1c3 3f502ea7 3d31318c bfe98246 be8fc7dc bd2e844b bf88bb86 3fa932fa 3e3b9c78 bf7a157c 3f47af03 3fc621da 3fe1db2f be650542 bf49ecc2 3ff27981 3f3a67d5 bfc438f1 3fe7210b bf79a8a6 3f85e44e 3f93150a 3f54d166 3f63cecf be0fbec3 3f973b44 3f86db01 3f2c2eba 3e8017bf 3fe4aef1 bf0b0392 bff59199 bf277c09 3f22ee5b bfa52c67 bd269b87 3ef176a6 3f745549 3f43a976 3fd55459 bee48006 3f9128f6 3fad2d7a bfcf5a85 3fbd10a6 bf8763b4 be840d39 3f6477e8 be5f5d4e 3fa33c26 bf8c1b9c bfeee8fd bf1749af 3f8180f4 beb649de 3ff229f5 3fb4f4d9 3fcc23cc 3fa4df85 3f8e3c2d bfa331ea bf865cde bef6a342 bf632b94 3fff739a bfe587dc bfd8230a bfa78ee7 bfe17330 bf920fd3 bfd75402 be64729e 3f4fa901 3e5e8091 3eb20997 3f870359 3fac21c1 bfbf5d71 3fa5cfa8 bfaa4e21 3f88f13f 3fb95e50 bfe1e006 bf40d746 bf966994 3ea9cfbd bf9ed615 3fcd02af 3fd52b47 3fec3081 bee3c11a 3e9ec217 3fc4a900 3e204b9d bdfea0d6 bf886620 3fd083f8 3f7a7548 3f12ec47 bf32a19c bfdc2129 bf9ad290 3ff94a61 bef633ca 3fb0b7e6 3f78e63e 3fc8d758 bf46556d 3f6b1ef1 bf044fa2 3fa79d85 3fad7327 beba6132 bfa0307a bec1a13b bf9d14c5 3ffc2367 bfdc89d8 3fb2044c 3fb85866 3f173943 3b90e4e7 3bf8b0cf 3f87e697 3ff22476 3eb0fb6d bf76d32c 3f875bbb bfcd94ce bfecb991 3fe805bd
arg view str whole
arg axis int 0
out float32 9,20 : 406c53b3 3f4cca32 bb042988 bf2a4c63 3ccba0c4 3d33b09d be7c14a3 bf1081f2 3e4656cc 3d2c7595 c01a4379 3dbb9bb1 3d1c79e8 bfbd5391 3d751bad be0915bc bf096652 3f496733 bf78b0d5 c02b04cf be84c379 bf2eaf3a 3e082432 3e1e395f 3e2e6da8 be561275 c0252a95 bef08d4b c04a2f39 bfacec91 3fb055e8 bdd3081b 3ec3db21 be7f07ac c02aff91 bc8088ec bdf6afba bfcc6ffd 3ffee4f3 c05e2cae bf144d91 3f327f05 400e9470 ba811b6e 40a23370 3eab49c5 be852b37 3fc52117 3f2e42d7 3f4f8deb 3c8dde09 3dec1e4f bfc47678 3f2df3c2 3bf102f9 bea3aa59 3f9037bf 3b9d0f21 bf2b16a3 beae776f 404c5dbc 3e5605aa 3e258186 bf61e907 bfcccb65 bf06a1d5 3f7835c9 3fb63645 3f056a82 be2c530b bdf4adc7 bf019496 bd4d688f 3e43ef8e 3c1ade8c 401dbce1 be4f6463 bdfb92db 3fa79f18 3fc4e61a bf44cd62 bf2acda1 3f86151e 3ef0f811 bd886036 3d5f79b9 becf6a33 3de14473 4039bda0 3d2bdf00 4058b32f c008fbd3 3ecd8546 3e1b394c bf8fbbbe bc273dfe 4018acc0 3e5127fc bfba79f2 3f69dc3a c049a5b3 ba0e76bf 3f066be3 bed86b1d be80bf5b 3cd33439 3f22fcf0 407188d6 bfff8ce3 bf98dcfa c043af3d 3ddc0590 bfa58041 3fd4ed24 3fe714fe bf7654a6 bf8fd935 bfa62ee4 bf313135 c075a373 3f1e03ab bec9191a be977491 3f37e34a 3ea5b326 3f4a8cd8 3e501218 bfead591 beccdf21 3ff94929 bf41199b c0b9e272 be3bca50 bfb69484 bed233ca c003a25c bf49e2de 3db7d9e5 be55974e bdf8ce89 bf07167d 3f9f393b bd5db550 bcd136fc bd198558 c093927c 3e9ed34c 3f292584 3f2e08b1 c03cf873 bfc30f87 bf7fc118 bc7b6c37 c09b6d1b bf11206f 3f42c901 3f0000ae 3e582adf bda6a1b5 be4a4cb4 40824e11 3f333952 bfc32163 bdf5c97f c029a401 4096e9e0 4016364a 3c06af97 be323eb9 3fa63f50 baf6ac60 b8d4aa8f be3f3a18 c0814341 3f8b875b 3f26ccaa 3d853e7e bed98b5d bd9fcb1f c0220beb
case float32/3x9x20-whole-axis2
tol 0
in x float32 3,9,20 : bfdec2a8 bfea4d92 bd99898f bf93ca60 3f9d01e4 3f28112a 3eb6c762 3ef8eac0 3ff81fb8 3efb7143 bfcac81a 3e0084ff be5f584a bf5b9e6d bf8effa9 3ebfb657 3efafccc bfa3aa45 3f2adb58 bf7a6c50 3dd4f676 bfec8446 bfa741fc bf7cf19a bdee63b1 3faa8914 3fd7bebb 3f59c245 3fe452be 3fca57b0 3efbabea 3fa85ad0 3e811b34 3f411b1d 3fc48151 3ea56250 be7141a1 bfbb9dbe bfae3944 bf88cd35 3ef61f0b 3fdb1c42 3f6cd5ab ba2365f9 bffc6379 bf8bce83 bfe9c997 bfc483a2 bf073847 bf7ff5b7 be6ad455 3fac6b52 3f30ae52 bfb9d613 bf59f1bf bfce837f 3fa30aaa 3f2513fd 3fc8b9b2 3f7b55a2 bfca88d3 3de70d19 bf5befce 3f892818 bfe73a2e bee21f4c 3faf3af7 3f053c70 beefe6f1 bdd75e6c be70005e 3f2f4b37 3f7e1f71 3f537bee bd49cf23 bfa30c4a 3f3aaa46 be83b676 bec18577 bfd26d1d 3f3af877 bfd96ddb 3fb39693 beb5c918 3f96a0ea 3da62bc6 bf890e21 be4ceaff bf9f5704 bd8bfaf2 bfcf033d bf833122 bf362a78 3fc36d8f 3f1f1522 3e37131a 3fbb35dd bf3aa18f bff7a178 bf1d4618 3fc3fbb6 3d1ecb4a bf91b0de bf5c9e3a bfc49188 bc8a6eed 3ebc1b81 bffd79d6 bfdda9cb bfb1af8c 3fd32f47 becfe61e bffb97bf 3fe3a2b0 bf140fb2 bf939ea0 bf05795b bede3040 3f957e8d 3fcbad16 3fc5e935 3e781e07 bf8a4927 3fafcec5 bf067ec3 bf6ae142 3e6e5621 3f72473f 3e3c57cf bf883470 bf092b5d 3fdfd2b2 be84b10d 3fab0886 3f4d862c 3fcc19fd bf7495cd 3e9555d0 3e9be73e bfa67f49 bf8980dc 3f0ed8b9 3f258f7c bfd29762 3ed8420e bfbc53e3 be8d3e68 bf6847c4 bf09534d 3f86e12d 3f448980 3f4bf6d1 3d0a7e46 bfeb6b7c 3f8b09f2 3f69e2c5 3f018fe2 bffdaa9d bfc2e10f bf8491ee 3fe6823b 3f914a84 3f8685ec bf8da3ef 3fb3b107 3fc61634 bfeda82e bf23baff be82112b 3f97d279 3e8b216e bf1acc2f 3ea82791 bfac9bc9 3ff8b6a3 3fc26aa2 be5c25b9 3ed80019 3fc4cb21 3f89287f bfabc294 3fd94859 bd8b5818 bfa8b101 bfcf9a9f 3da31165 bec2fcf4 3f6f30ff 3f77c032 3ef4c151 3fa3a724 bfcf9b4d be942f96 bfa6d061 bdaa826c be8c2394 3fd250e2 3fab19c5 3f756c75 3fb97914 3fbe2e2b 3f8a33f0 3f4e68db bdd05578 bf6c021c bf85e67c bfe76649 bf945d8d bfe4864c bfb1ae20 3fc8f07a bf8402af 3fb59035 3f7a6457 bf908e93 be387d1b 3fd92bf1 bf255bd3 bfa00f33 3fd1ec51 3f2182f9 bfa90d5a bfffdab6 3fb7119d bfb325f4 3e4bd226 bfabad44 bfce3ed8 bf9f5fb1 bf2673d8 bdbe2e39 3ffd3f84 3f9c0a59 3fd55418 3e4fa320 be3ded43 3f2b4e47 3d262cb8 3edf5d19 bee3d2ad bfa6e155 3f8663f6 3f57569c 3f85a4dc 3eef61fe 3fd153de beec8b32 3fc1e346 3f91fc0f 3fc3d23d 3ee32100 bf63a349 bd68889f bfd3330c be2646ec bfeb1289 bed370fd 3ff44e23 bff839af 3fdc906a 3f0c7431 bf19b15e 3f9627ba 3f837c94 3fb2115a 3fb6811b 3ecaf5ee bf381a79 bfb30d93 3fb01366 bfec4cf6 3fc591c9 3eb24a35 3d89a92c 3fdaacee 3e62af7d 3fe9eecf 3fa46869 3f172aa9 3fade217 3f8d1ebd 3cc251c7 bee97492 bfb0564b 3db140f5 bf8a22dd 3f8b1513 bfbd6239 3f84cca4 bf2cbd81 3fe1fa39 3f0c9b22 bf3dc580 3eeff8db 3fdecf3a befcfc42 bfd2c31d bfd96afb 3f04f45c 3fb78780 bfe50b5f bfffc955 3fa14bb2 3fc0829b bf15819b bf2429be bf157d10 bfbf8ce7 3fd14af5 bfdaf8a4 3f78d9d9 3ff0f67f bf707b17 3f688fec bfc55bfb 3f850d6d 3f03ee9d 3e3d3f55 bebe1252 be570004 3fcac6b1 3fb9b9ad bf08e000 bdffb25e 3daa8b09 3ff64817 bf931e2b bfa268c9 3fe87980 3fd08dee 3fd20f0f bf24d23e 3f719ed6 3ff4d69b bf096a7e 3f07e0c5 bfa33a5e bded8757 bdd3c2d1 3e152946 3fd596e1 bfd8dfdd 3f945bf0 be92d4e9 3fc4effb 3fc605b4 3f3bd2d0 bc176b60 3ef39841 3fed4612 bfc87a9a 3cb504ef bf0919b0 3fcaaf2d 3fcfbcce bee3cca1 be928559 3f208804 3ce0cb36 bfa6dac4 3fca6581 be83cfea beca6baa bedfd4d2 bc4cb4dd 3f56d7f6 3fe7c4dd bf9f1042 3dd372cf 3e37a6f8 3f985248 bee6679b 3f1aec3e bfa956ff 3f24b38b 3fa732a7 bf2a95d1 beebac14 bfc256e2 3ff14e6d bfd6d3cd 3eaf1da6 be0137e1 3fc4c643 3fcb2e4e 3e1998eb 3f58d1c4 3ef3fa4d 3f7df2ac 3f1d9bbe 3fe484a7 3d9b92a6 3f88e49e beacd519 3fc54162 3e8a0a72 3e9a4803 bfd7ee18 3f95c234 3ffd8238 bff47fba be9de79d bf9a349f 3f8d6dcf 3feb1960 bfc4f863 bdd971f0 3f1f603b 3f847be0 3f9fa1c3 3f502ea7 3d31318c bfe98246 be8fc7dc bd2e844b bf88bb86 3fa932fa 3e3b9c78 bf7a157c 3f47af03 3fc621da 3fe1db2f be650542 bf49ecc2 3ff27981 3f3a67d5 bfc438f1 3fe7210b bf79a8a6 3f85e44e 3f93150a 3f54d166 3f63cecf be0fbec3 3f973b44 3f86db01 3f2c2eba 3e8017bf 3fe4aef1 bf0b0392 bff59199 bf277c09 3f22ee5b bfa52c67 bd269b87 3ef176a6 3f745549 3f43a976 3fd55459 bee48006 3f9128f6 3fad2d7a bfcf5a85 3fbd10a6 bf8763b4 be840d39 3f6477e8 be5f5d4e 3fa33c26 bf8c1b9c bfeee8fd bf1749af 3f8180f4 beb649de 3ff229f5 3fb4f4d9 3fcc23cc 3fa4df85 3f8e3c2d bfa331ea bf865cde bef6a342 bf632b94 3fff739a bfe587dc bfd8230a bfa78ee7 bfe17330 bf920fd3 bfd75402 be64729e 3f4fa901 3e5e8091 3eb20997 3f870359 3fac21c1 bfbf5d71 3fa5cfa8 bfaa4e21 3f88f13f 3fb95e50 bfe1e006 bf40d746 bf966994 3ea9cfbd bf9ed615 3fcd02af 3fd52b47 3fec3081 bee3c11a 3e9ec217 3fc4a900 3e204b9d bdfea0d6 bf886620 3fd083f8 3f7a7548 3f12ec47 bf32a19c bfdc2129 bf9ad290 3ff94a61 bef633ca 3fb0b7e6 3f78e63e 3fc8d758 bf46556d 3f6b1ef1 bf044fa2 3fa79d85 3fad7327 beba6132 bfa0307a bec1a13b bf9d14c5 3ffc2367 bfdc89d8 3fb2044c 3fb85866 3f173943 3b90e4e7 3bf8b0cf 3f87e697 3ff22476 3eb0fb6d bf76d32c 3f875bbb bfcd94ce bfecb991 3fe805bd
arg view str whole
arg axis int 2
out float32 3,9 : 39750315 3b9c2274 ba554adf 3694b086 398f03d3 bae382d1 3a0ad600 3b5b6bbb bd72e7c0 39779d69 3f2d48f6 38b42432 bd056d78 3ca80c94 ba889a0c bdec12cd b906af8a 35f43eab 372320d6 39243275 37f02167 3d3a65a5 3b3f5f7f c21479e5 3ddf34ce 3c4c277c 391a4e52
case float32/3x9x20-transposed-all
tol 0
in x float32 3,9,20 : bfdec2a8 bfea4d92 bd99898f bf93ca60 3f9d01e4 3f28112a 3eb6c762 3ef8eac0 3ff81fb8 3efb7143 bfcac81a 3e0084ff be5f584a bf5b9e6d bf8effa9 3ebfb657 3efafccc bfa3aa45 3f2adb58 bf7a6c50 3dd4f676 bfec8446 bfa741fc bf7cf19a bdee63b1 3faa8914 3fd7bebb 3f59c245 3fe452be 3fca57b0 3efbabea 3fa85ad0 3e811b34 3f411b1d 3fc48151 3ea56250 be7141a1 bfbb9dbe bfae3944 bf88cd35 3ef61f0b 3fdb1c42 3f6cd5ab ba2365f9 bffc6379 bf8bce83 bfe9c997 bfc483a2 bf073847 bf7ff5b7 be6ad455 3fac6b52 3f30ae52 bfb9d613 bf59f1bf bfce837f 3fa30aaa 3f2513fd 3fc8b9b2 3f7b55a2 bfca88d3 3de70d19 bf5befce 3f892818 bfe73a2e bee21f4c 3faf3af7 3f053c70 beefe6f1 bdd75e6c be70005e 3f2f4b37 3f7e1f71 3f537bee bd49cf23 bfa30c4a 3f3aaa46 be83b676 bec18577 bfd26d1d 3f3af877 bfd96ddb 3fb39693 beb5c918 3f96a0ea 3da62bc6 bf890e21 be4ceaff bf9f5704 bd8bfaf2 bfcf033d bf833122 bf362a78 3fc36d8f 3f1f1522 3e37131a 3fbb35dd bf3aa18f bff7a178 bf1d4618 3fc3fbb6 3d1ecb4a bf91b0de bf5c9e3a bfc49188 bc8a6eed 3ebc1b81 bffd79d6 bfdda9cb bfb1af8c 3fd32f47 becfe61e bffb97bf 3fe3a2b0 bf140fb2 bf939ea0 bf05795b bede3040 3f957e8d 3fcbad16 3fc5e935 3e781e07 bf8a4927 3fafcec5 bf067ec3 bf6ae142 3e6e5621 3f72473f 3e3c57cf bf883470 bf092b5d 3fdfd2b2 be84b10d 3fab0886 3f4d862c 3fcc19fd bf7495cd 3e9555d0 3e9be73e bfa67f49 bf8980dc 3f0ed8b9 3f258f7c bfd29762 3ed8420e bfbc53e3 be8d3e68 bf6847c4 bf09534d 3f86e12d 3f448980 3f4bf6d1 3d0a7e46 bfeb6b7c 3f8b09f2 3f69e2c5 3f018fe2 bffdaa9d bfc2e10f bf8491ee 3fe6823b 3f914a84 3f8685ec bf8da3ef 3fb3b107 3fc61634 bfeda82e bf23baff be82112b 3f97d279 3e8b216e bf1acc2f 3ea82791 bfac9bc9 3ff8b6a3 3fc26aa2 be5c25b9 3ed80019 3fc4cb21 3f89287f bfabc294 3fd94859 bd8b5818 bfa8b101 bfcf9a9f 3da31165 bec2fcf4 3f6f30ff 3f77c032 3ef4c151 3fa3a724 bfcf9b4d be942f96 bfa6d061 bdaa826c be8c2394 3fd250e2 3fab19c5 3f756c75 3fb97914 3fbe2e2b 3f8a33f0 3f4e68db bdd05578 bf6c021c bf85e67c bfe76649 bf945d8d bfe4864c bfb1ae20 3fc8f07a bf8402af 3fb59035 3f7a6457 bf908e93 be387d1b 3fd92bf1 bf255bd3 bfa00f33 3fd1ec51 3f2182f9 bfa90d5a bfffdab6 3fb7119d bfb325f4 3e4bd226 bfabad44 bfce3ed8 bf9f5fb1 bf2673d8 bdbe2e39 3ffd3f84 3f9c0a59 3fd55418 3e4fa320 be3ded43 3f2b4e47 3d262cb8 3edf5d19 bee3d2ad bfa6e155 3f8663f6 3f57569c 3f85a4dc 3eef61fe 3fd153de beec8b32 3fc1e346 3f91fc0f 3fc3d23d 3ee32100 bf63a349 bd68889f bfd3330c be2646ec bfeb1289 bed370fd 3ff44e23 bff839af 3fdc906a 3f0c7431 bf19b15e 3f9627ba 3f837c94 3fb2115a 3fb6811b 3ecaf5ee bf381a79 bfb30d93 3fb01366 bfec4cf6 3fc591c9 3eb24a35 3d89a92c 3fdaacee 3e62af7d 3fe9eecf 3fa46869 3f172aa9 3fade217 3f8d1ebd 3cc251c7 bee97492 bfb0564b 3db140f5 bf8a22dd 3f8b1513 bfbd6239 3f84cca4 bf2cbd81 3fe1fa39 3f0c9b22 bf3dc580 3eeff8db 3fdecf3a befcfc42 bfd2c31d bfd96afb 3f04f45c 3fb78780 bfe50b5f bfffc955 3fa14bb2 3fc0829b bf15819b bf2429be bf157d10 bfbf8ce7 3fd14af5 bfdaf8a4 3f78d9d9 3ff0f67f bf707b17 3f688fec bfc55bfb 3f850d6d 3f03ee9d 3e3d3f55 bebe1252 be570004 3fcac6b1 3fb9b9ad bf08e000 bdffb25e 3daa8b09 3ff64817 bf931e2b bfa268c9 3fe87980 3fd08dee 3fd20f0f bf24d23e 3f719ed6 3ff4d69b bf096a7e 3f07e0c5 bfa33a5e bded8757 bdd3c2d1 3e152946 3fd596e1 bfd8dfdd 3f945bf0 be92d4e9 3fc4effb 3fc605b4 3f3bd2d0 bc176b60 3ef39841 3fed4612 bfc87a9a 3cb504ef bf0919b0 3fcaaf2d 3fcfbcce bee3cca1 be928559 3f208804 3ce0cb36 bfa6dac4 3fca6581 be83cfea beca6baa bedfd4d2 bc4cb4dd 3f56d7f6 3fe7c4dd bf9f1042 3dd372cf 3e37a6f8 3f985248 bee6679b 3f1aec3e bfa956ff 3f24b38b 3fa732a7 bf2a95d1 beebac14 bfc256e2 3ff14e6d bfd6d3cd 3eaf1da6 be0137e1 3fc4c643 3fcb2e4e 3e1998eb 3f58d1c4 3ef3fa4d 3f7df2ac 3f1d9bbe 3fe484a7 3d9b92a6 3f88e49e beacd519 3fc54162 3e8a0a72 3e9a4803 bfd7ee18 3f95c234 3ffd8238 bff47fba be9de79d bf9a349f 3f8d6dcf 3feb1960 bfc4f863 bdd971f0 3f1f603b 3f847be0 3f9fa1c3 3f502ea7 3d31318c bfe98246 be8fc7dc bd2e844b bf88bb86 3fa932fa 3e3b9c78 bf7a157c 3f47af03 3fc621da 3fe1db2f be650542 bf49ecc2 3ff27981 3f3a67d5 bfc438f1 3fe7210b bf79a8a6 3f85e44e 3f93150a 3f54d166 3f63cecf be0fbec3 3f973b44 3f86db01 3f2c2eba 3e8017bf 3fe4aef1 bf0b0392 bff59199 bf277c09 3f22ee5b bfa52c67 bd269b87 3ef176a6 3f745549 3f43a976 3fd55459 bee48006 3f9128f6 3fad2d7a bfcf5a85 3fbd10a6 bf8763b4 be840d39 3f6477e8 be5f5d4e 3fa33c26 bf8c1b9c bfeee8fd bf1749af 3f8180f4 beb649de 3ff229f5 3fb4f4d9 3fcc23cc 3fa4df85 3f8e3c2d bfa331ea bf865cde bef6a342 bf632b94 3fff739a bfe587dc bfd8230a bfa78ee7 bfe17330 bf920fd3 bfd75402 be64729e 3f4fa901 3e5e8091 3eb20997 3f870359 3fac21c1 bfbf5d71 3fa5cfa8 bfaa4e21 3f88f13f 3fb95e50 bfe1e006 bf40d746 bf966994 3ea9cfbd bf9ed615 3fcd02af 3fd52b47 3fec3081 bee3c11a 3e9ec217 3fc4a900 3e204b9d bdfea0d6 bf886620 3fd083f8 3f7a7548 3f12ec47 bf32a19c bfdc2129 bf9ad290 3ff94a61 bef633ca 3fb0b7e6 3f78e63e 3fc8d758 bf46556d 3f6b1ef1 bf044fa2 3fa79d85 3fad7327 beba6132 bfa0307a bec1a13b bf9d14c5 3ffc2367 bfdc89d8 3fb2044c 3fb85866 3f173943 3b90e4e7 3bf8b0cf 3f87e697 3ff22476 3eb0fb6d bf76d32c 3f875bbb bfcd94ce bfecb991 3fe805bd
arg view str transposed
arg axis none
out float32 - : 00000000
case float32/3x9x20-transposed-axis0
tol 0
in x float32 3,9,20 : bfdec2a8 bfea4d92 bd99898f bf93ca60 3f9d01e4 3f28112a 3eb6c762 3ef8eac0 3ff81fb8 3efb7143 bfcac81a 3e0084ff be5f584a bf5b9e6d bf8effa9 3ebfb657 3efafccc bfa3aa45 3f2adb58 bf7a6c50 3dd4f676 bfec8446 bfa741fc bf7cf19a bdee63b1 3faa8914 3fd7bebb 3f59c245 3fe452be 3fca57b0 3efbabea 3fa85ad0 3e811b34 3f411b1d 3fc48151 3ea56250 be7141a1 bfbb9dbe bfae3944 bf88cd35 3ef61f0b 3fdb1c42 3f6cd5ab ba2365f9 bffc6379 bf8bce83 bfe9c997 bfc483a2 bf073847 bf7ff5b7 be6ad455 3fac6b52 3f30ae52 bfb9d613 bf59f1bf bfce837f 3fa30aaa 3f2513fd 3fc8b9b2 3f7b55a2 bfca88d3 3de70d19 bf5befce 3f892818 bfe73a2e bee21f4c 3faf3af7 3f053c70 beefe6f1 bdd75e6c be70005e 3f2f4b37 3f7e1f71 3f537bee bd49cf23 bfa30c4a 3f3aaa46 be83b676 bec18577 bfd26d1d 3f3af877 bfd96ddb 3fb39693 beb5c918 3f96a0ea 3da62bc6 bf890e21 be4ceaff bf9f5704 bd8bfaf2 bfcf033d bf833122 bf362a78 3fc36d8f 3f1f1522 3e37131a 3fbb35dd bf3aa18f bff7a178 bf1d4618 3fc3fbb6 3d1ecb4a bf91b0de bf5c9e3a bfc49188 bc8a6eed 3ebc1b81 bffd79d6 bfdda9cb bfb1af8c 3fd32f47 becfe61e bffb97bf 3fe3a2b0 bf140fb2 bf939ea0 bf05795b bede3040 3f957e8d 3fcbad16 3fc5e935 3e781e07 bf8a4927 3fafcec5 bf067ec3 bf6ae142 3e6e5621 3f72473f 3e3c57cf bf883470 bf092b5d 3fdfd2b2 be84b10d 3fab0886 3f4d862c 3fcc19fd bf7495cd 3e9555d0 3e9be73e bfa67f49 bf8980dc 3f0ed8b9 3f258f7c bfd29762 3ed8420e bfbc53e3 be8d3e68 bf6847c4 bf09534d 3f86e12d 3f448980 3f4bf6d1 3d0a7e46 bfeb6b7c 3f8b09f2 3f69e2c5 3f018fe2 bffdaa9d bfc2e10f bf8491ee 3fe6823b 3f914a84 3f8685ec bf8da3ef 3fb3b107 3fc61634 bfeda82e bf23baff be82112b 3f97d279 3e8b216e bf1acc2f 3ea82791 bfac9bc9 3ff8b6a3 3fc26aa2 be5c25b9 3ed80019 3fc4cb21 3f89287f bfabc294 3fd94859 bd8b5818 bfa8b101 bfcf9a9f 3da31165 bec2fcf4 3f6f30ff 3f77c032 3ef4c151 3fa3a724 bfcf9b4d be942f96 bfa6d061 bdaa826c be8c2394 3fd250e2 3fab19c5 3f756c75 3fb97914 3fbe2e2b 3f8a33f0 3f4e68db bdd05578 bf6c021c bf85e67c bfe76649 bf945d8d bfe4864c bfb1ae20 3fc8f07a bf8402af 3fb59035 3f7a6457 bf908e93 be387d1b 3fd92bf1 bf255bd3 bfa00f33 3fd1ec51 3f2182f9 bfa90d5a bfffdab6 3fb7119d bfb325f4 3e4bd226 bfabad44 bfce3ed8 bf9f5fb1 bf2673d8 bdbe2e39 3ffd3f84 3f9c0a59 3fd55418 3e4fa320 be3ded43 3f2b4e47 3d262cb8 3edf5d19 bee3d2ad bfa6e155 3f8663f6 3f57569c 3f85a4dc 3eef61fe 3fd153de beec8b32 3fc1e346 3f91fc0f 3fc3d23d 3ee32100 bf63a349 bd68889f bfd3330c be2646ec bfeb1289 bed370fd 3ff44e23 bff839af 3fdc906a 3f0c7431 bf19b15e 3f9627ba 3f837c94 3fb2115a 3fb6811b 3ecaf5ee bf381a79 bfb30d93 3fb01366 bfec4cf6 3fc591c9 3eb24a35 3d89a92c 3fdaacee 3e62af7d 3fe9eecf 3fa46869 3f172aa9 3fade217 3f8d1ebd 3cc251c7 bee97492 bfb0564b 3db140f5 bf8a22dd 3f8b1513 bfbd6239 3f84cca4 bf2cbd81 3fe1fa39 3f0c9b22 bf3dc580 3eeff8db 3fdecf3a befcfc42 bfd2c31d bfd96afb 3f04f45c 3fb78780 bfe50b5f bfffc955 3fa14bb2 3fc0829b bf15819b bf2429be bf157d10 bfbf8ce7 3fd14af5 bfdaf8a4 3f78d9d9 3ff0f67f bf707b17 3f688fec bfc55bfb 3f850d6d 3f03ee9d 3e3d3f55 bebe1252 be570004 3fcac6b1 3fb9b9ad bf08e000 bdffb25e 3daa8b09 3ff64817 bf931e2b bfa268c9 3fe87980 3fd08dee 3fd20f0f bf24d23e 3f719ed6 3ff4d69b bf096a7e 3f07e0c5 bfa33a5e bded8757 bdd3c2d1 3e152946 3fd596e1 bfd8dfdd 3f945bf0 be92d4e9 3fc4effb 3fc605b4 3f3bd2d0 bc176b60 3ef39841 3fed4612 bfc87a9a 3cb504ef bf0919b0 3fcaaf2d 3fcfbcce bee3cca1 be928559 3f208804 3ce0cb36 bfa6dac4 3fca6581 be83cfea beca6baa bedfd4d2 bc4cb4dd 3f56d7f6 3fe7c4dd bf9f1042 3dd372cf 3e37a6f8 3f985248 bee6679b 3f1aec3e bfa956ff 3f24b38b 3fa732a7 bf2a95d1 beebac14 bfc256e2 3ff14e6d bfd6d3cd 3eaf1da6 be0137e1 3fc4c643 3fcb2e4e 3e1998eb 3f58d1c4 3ef3fa4d 3f7df2ac 3f1d9bbe 3fe484a7 3d9b92a6 3f88e49e beacd519 3fc54162 3e8a0a72 3e9a4803 bfd7ee18 3f95c234 3ffd8238 bff47fba be9de79d bf9a349f 3f8d6dcf 3feb1960 bfc4f863 bdd971f0 3f1f603b 3f847be0 3f9fa1c3 3f502ea7 3d31318c bfe98246 be8fc7dc bd2e844b bf88bb86 3fa932fa 3e3b9c78 bf7a157c 3f47af03 3fc621da 3fe1db2f be650542 bf49ecc2 3ff27981 3f3a67d5 bfc438f1 3fe7210b bf79a8a6 3f85e44e 3f93150a 3f54d166 3f63cecf be0fbec3 3f973b44 3f86db01 3f2c2eba 3e8017bf 3fe4aef1 bf0b0392 bff59199 bf277c09 3f22ee5b bfa52c67 bd269b87 3ef176a6 3f745549 3f43a976 3fd55459 bee48006 3f9128f6 3fad2d7a bfcf5a85 3fbd10a6 bf8763b4 be840d39 3f6477e8 be5f5d4e 3fa33c26 bf8c1b9c bfeee8fd bf1749af 3f8180f4 beb649de 3ff229f5 3fb4f4d9 3fcc23cc 3fa4df85 3f8e3c2d bfa331ea bf865cde bef6a342 bf632b94 3fff739a bfe587dc bfd8230a bfa78ee7 bfe17330 bf920fd3 bfd75402 be64729e 3f4fa901 3e5e8091 3eb20997 3f870359 3fac21c1 bfbf5d71 3fa5cfa8 bfaa4e21 3f88f13f 3fb95e50 bfe1e006 bf40d746 bf966994 3ea9cfbd bf9ed615 3fcd02af 3fd52b47 3fec3081 bee3c11a 3e9ec217 3fc4a900 3e204b9d bdfea0d6 bf886620 3fd083f8 3f7a7548 3f12ec47 bf32a19c bfdc2129 bf9ad290 3ff94a61 bef633ca 3fb0b7e6 3f78e63e 3fc8d758 bf46556d 3f6b1ef1 bf044fa2 3fa79d85 3fad7327 beba6132 bfa0307a bec1a13b bf9d14c5 3ffc2367 bfdc89d8 3fb2044c 3fb85866 3f173943 3b90e4e7 3bf8b0cf 3f87e697 3ff22476 3eb0fb6d bf76d32c 3f875bbb bfcd94ce bfecb991 3fe805bd
arg view str transposed
arg axis int 0
out float32 9,3 : 39750315 39779d69 372320d6 3b9c2274 3f2d48f6 39243275 ba554adf 38b42432 37f02167 3694b086 bd056d78 3d3a65a5 398f03d3 3ca80c94 3b3f5f7f bae382d1 ba889a0c c21479e5 3a0ad600 bdec12cd 3ddf34ce 3b5b6bbb b906af8a 3c4c277c bd72e7c0 35f43eab 391a4e52
case float32/3x9x20-transposed-axis2
tol 0
in x float32 3,9,20 : bfdec2a8 bfea4d92 bd99898f bf93ca60 3f9d01e4 3f28112a 3eb6c762 3ef8eac0 3ff81fb8 3efb7143 bfcac81a 3e0084ff be5f584a bf5b9e6d bf8effa9 3ebfb657 3efafccc bfa3aa45 3f2adb58 bf7a6c50 3dd4f676 bfec8446 bfa741fc bf7cf19a bdee63b1 3faa8914 3fd7bebb 3f59c245 3fe452be 3fca57b0 3efbabea 3fa85ad0 3e811b34 3f411b1d 3fc48151 3ea56250 be7141a1 bfbb9dbe bfae3944 bf88cd35 3ef61f0b 3fdb1c42 3f6cd5ab ba2365f9 bffc6379 bf8bce83 bfe9c997 bfc483a2 bf073847 bf7ff5b7 be6ad455 3fac6b52 3f30ae52 bfb9d613 bf59f1bf bfce837f 3fa30aaa 3f2513fd 3fc8b9b2 3f7b55a2 bfca88d3 3de70d19 bf5befce 3f892818 bfe73a2e bee21f4c 3faf3af7 3f053c70 beefe6f1 bdd75e6c be70005e 3f2f4b37 3f7e1f71 3f537bee bd49cf23 bfa30c4a 3f3aaa46 be83b676 bec18577 bfd26d1d 3f3af877 bfd96ddb 3fb39693 beb5c918 3f96a0ea 3da62bc6 bf890e21 be4ceaff bf9f5704 bd8bfaf2 bfcf033d bf833122 bf362a78 3fc36d8f 3f1f1522 3e37131a 3fbb35dd bf3aa18f bff7a178 bf1d4618 3fc3fbb6 3d1ecb4a bf91b0de bf5c9e3a bfc49188 bc8a6eed 3ebc1b81 bffd79d6 bfdda9cb bfb1af8c 3fd32f47 becfe61e bffb97bf 3fe3a2b0 bf140fb2 bf939ea0 bf05795b bede3040 3f957e8d 3fcbad16 3fc5e935 3e781e07 bf8a4927 3fafcec5 bf067ec3 bf6ae142 3e6e5621 3f72473f 3e3c57cf bf883470 bf092b5d 3fdfd2b2 be84b10d 3fab0886 3f4d862c 3fcc19fd bf7495cd 3e9555d0 3e9be73e bfa67f49 bf8980dc 3f0ed8b9 3f258f7c bfd29762 3ed8420e bfbc53e3 be8d3e68 bf6847c4 bf09534d 3f86e12d 3f448980 3f4bf6d1 3d0a7e46 bfeb6b7c 3f8b09f2 3f69e2c5 3f018fe2 bffdaa9d bfc2e10f bf8491ee 3fe6823b 3f914a84 3f8685ec bf8da3ef 3fb3b107 3fc61634 bfeda82e bf23baff be82112b 3f97d279 3e8b216e bf1acc2f 3ea82791 bfac9bc9 3ff8b6a3 3fc26aa2 be5c25b9 3ed80019 3fc4cb21 3f89287f bfabc294 3fd94859 bd8b5818 bfa8b101 bfcf9a9f 3da31165 bec2fcf4 3f6f30ff 3f77c032 3ef4c151 3fa3a724 bfcf9b4d be942f96 bfa6d061 bdaa826c be8c2394 3fd250e2 3fab19c5 3f756c75 3fb97914 3fbe2e2b 3f8a33f0 3f4e68db bdd05578 bf6c021c bf85e67c bfe76649 bf945d8d bfe4864c bfb1ae20 3fc8f07a bf8402af 3fb59035 3f7a6457 bf908e93 be387d1b 3fd92bf1 bf255bd3 bfa00f33 3fd1ec51 3f2182f9 bfa90d5a bfffdab6 3fb7119d bfb325f4 3e4bd226 bfabad44 bfce3ed8 bf9f5fb1 bf2673d8 bdbe2e39 3ffd3f84 3f9c0a59 3fd55418 3e4fa320 be3ded43 3f2b4e47 3d262cb8 3edf5d19 bee3d2ad bfa6e155 3f8663f6 3f57569c 3f85a4dc 3eef61fe 3fd153de beec8b32 3fc1e346 3f91fc0f 3fc3d23d 3ee32100 bf63a349 bd68889f bfd3330c be2646ec bfeb1289 bed370fd 3ff44e23 bff839af 3fdc906a 3f0c7431 bf19b15e 3f9627ba 3f837c94 3fb2115a 3fb6811b 3ecaf5ee bf381a79 bfb30d93 3fb01366 bfec4cf6 3fc591c9 3eb24a35 3d89a92c 3fdaacee 3e62af7d 3fe9eecf 3fa46869 3f172aa9 3fade217 3f8d1ebd 3cc251c7 bee97492 bfb0564b 3db140f5 bf8a22dd 3f8b1513 bfbd6239 3f84cca4 bf2cbd81 3fe1fa39 3f0c9b22 bf3dc580 3eeff8db 3fdecf3a befcfc42 bfd2c31d bfd96afb 3f04f45c 3fb78780 bfe50b5f bfffc955 3fa14bb2 3fc0829b bf15819b bf2429be bf157d10 bfbf8ce7 3fd14af5 bfdaf8a4 3f78d9d9 3ff0f67f bf707b17 3f688fec bfc55bfb 3f850d6d 3f03ee9d 3e3d3f55 bebe1252 be570004 3fcac6b1 3fb9b9ad bf08e000 bdffb25e 3daa8b09 3ff64817 bf931e2b bfa268c9 3fe87980 3fd08dee 3fd20f0f bf24d23e 3f719ed6 3ff4d69b bf096a7e 3f07e0c5 bfa33a5e bded8757 bdd3c2d1 3e152946 3fd596e1 bfd8dfdd 3f945bf0 be92d4e9 3fc4effb 3fc605b4 3f3bd2d0 bc176b60 3ef39841 3fed4612 bfc87a9a 3cb504ef bf0919b0 3fcaaf2d 3fcfbcce bee3cca1 be928559 3f208804 3ce0cb36 bfa6dac4 3fca6581 be83cfea beca6baa bedfd4d2 bc4cb4dd 3f56d7f6 3fe7c4dd bf9f1042 3dd372cf 3e37a6f8 3f985248 bee6679b 3f1aec3e bfa956ff 3f24b38b 3fa732a7 bf2a95d1 beebac14 bfc256e2 3ff14e6d bfd6d3cd 3eaf1da6 be0137e1 3fc4c643 3fcb2e4e 3e1998eb 3f58d1c4 3ef3fa4d 3f7df2ac 3f1d9bbe 3fe484a7 3d9b92a6 3f88e49e beacd519 3fc54162 3e8a0a72 3e9a4803 bfd7ee18 3f95c234 3ffd8238 bff47fba be9de79d bf9a349f 3f8d6dcf 3feb1960 bfc4f863 bdd971f0 3f1f603b 3f847be0 3f9fa1c3 3f502ea7 3d31318c bfe98246 be8fc7dc bd2e844b bf88bb86 3fa932fa 3e3b9c78 bf7a157c 3f47af03 3fc621da 3fe1db2f be650542 bf49ecc2 3ff27981 3f3a67d5 bfc438f1 3fe7210b bf79a8a6 3f85e44e 3f93150a 3f54d166 3f63cecf be0fbec3 3f973b44 3f86db01 3f2c2eba 3e8017bf 3fe4aef1 bf0b0392 bff59199 bf277c09 3f22ee5b bfa52c67 bd269b87 3ef176a6 3f745549 3f43a976 3fd55459 bee48006 3f9128f6 3fad2d7a bfcf5a85 3fbd10a6 bf8763b4 be840d39 3f6477e8 be5f5d4e 3fa33c26 bf8c1b9c bfeee8fd bf1749af 3f8180f4 beb649de 3ff229f5 3fb4f4d9 3fcc23cc 3fa4df85 3f8e3c2d bfa331ea bf865cde bef6a342 bf632b94 3fff739a bfe587dc bfd8230a bfa78ee7 bfe17330 bf920fd3 bfd75402 be64729e 3f4fa901 3e5e8091 3eb20997 3f870359 3fac21c1 bfbf5d71 3fa5cfa8 bfaa4e21 3f88f13f 3fb95e50 bfe1e006 bf40d746 bf966994 3ea9cfbd bf9ed615 3fcd02af 3fd52b47 3fec3081 bee3c11a 3e9ec217 3fc4a900 3e204b9d bdfea0d6 bf886620 3fd083f8 3f7a7548 3f12ec47 bf32a19c bfdc2129 bf9ad290 3ff94a61 bef633ca 3fb0b7e6 3f78e63e 3fc8d758 bf46556d 3f6b1ef1 bf044fa2 3fa79d85 3fad7327 beba6132 bfa0307a bec1a13b bf9d14c5 3ffc2367 bfdc89d8 3fb2044c 3fb85866 3f173943 3b90e4e7 3bf8b0cf 3f87e697 3ff22476 3eb0fb6d bf76d32c 3f875bbb bfcd94ce bfecb991 3fe805bd
arg view str transposed
arg axis int 2
out float32 20,9 : 406c53b3 be84c379 bf144d91 404c5dbc bf44cd62 c049a5b3 3f1e03ab bf07167d 40824e11 3f4cca32 bf2eaf3a 3f327f05 3e5605aa bf2acda1 ba0e76bf bec9191a 3f9f393b 3f333952 bb042988 3e082432 400e9470 3e258186 3f86151e 3f066be3 be977491 bd5db550 bfc32163 bf2a4c63 3e1e395f ba811b6e bf61e907 3ef0f811 bed86b1d 3f37e34a bcd136fc bdf5c97f 3ccba0c4 3e2e6da8 40a23370 bfcccb65 bd886036 be80bf5b 3ea5b326 bd198558 c029a401 3d33b09d be561275 3eab49c5 bf06a1d5 3d5f79b9 3cd33439 3f4a8cd8 c093927c 4096e9e0 be7c14a3 c0252a95 be852b37 3f7835c9 becf6a33 3f22fcf0 3e501218 3e9ed34c 4016364a bf1081f2 bef08d4b 3fc52117 3fb63645 3de14473 407188d6 bfead591 3f292584 3c06af97 3e4656cc c04a2f39 3f2e42d7 3f056a82 4039bda0 bfff8ce3 beccdf21 3f2e08b1 be323eb9 3d2c7595 bfacec91 3f4f8deb be2c530b 3d2bdf00 bf98dcfa 3ff94929 c03cf873 3fa63f50 c01a4379 3fb055e8 3c8dde09 bdf4adc7 4058b32f c043af3d bf41199b bfc30f87 baf6ac60 3dbb9bb1 bdd3081b 3dec1e4f bf019496 c008fbd3 3ddc0590 c0b9e272 bf7fc118 b8d4aa8f 3d1c79e8 3ec3db21 bfc47678 bd4d688f 3ecd8546 bfa58041 be3bca50 bc7b6c37 be3f3a18 bfbd5391 be7f07ac 3f2df3c2 3e43ef8e 3e1b394c 3fd4ed24 bfb69484 c09b6d1b c0814341 3d751bad c02aff91 3bf102f9 3c1ade8c bf8fbbbe 3fe714fe bed233ca bf11206f 3f8b875b be0915bc bc8088ec bea3aa59 401dbce1 bc273dfe bf7654a6 c003a25c 3f42c901 3f26ccaa bf096652 bdf6afba 3f9037bf be4f6463 4018acc0 bf8fd935 bf49e2de 3f0000ae 3d853e7e 3f496733 bfcc6ffd 3b9d0f21 bdfb92db 3e5127fc bfa62ee4 3db7d9e5 3e582adf bed98b5d bf78b0d5 3ffee4f3 bf2b16a3 3fa79f18 bfba79f2 bf313135 be55974e bda6a1b5 bd9fcb1f c02b04cf c05e2cae beae776f 3fc4e61a 3f69dc3a c075a373 bdf8ce89 be4a4cb4 c0220beb
case float32/300-reversed
tol 0
in x float32 300 : be15dbdf 3cc6c0bf bf0ef811 bf47613f 3fa7b1bc 3e8d0d20 3f69254f beeba4f8 3fd1514b bf75bf8c bf41d2f2 3f28ba9c be67041a 3f0dc7a5 bfb21c9a 3fecda04 3fe88eaa bef4f120 3faca196 3f569f46 3e48ef7e be600ba2 3f894e20 3f9f8c30 bfcc77bf bf715db1 3fd8bf7d bfb6b244 bfea77cf bf1373b0 3ce7e9a1 3fa580bc bfe55fd8 3eafe530 3ed0601b bdc9b8fb 3fbd8e0f 3da81df1 3ffd8072 3fa71cf9 bdc3b12a 3f655643 bfb98033 bf684440 bf7c6144 3ecf3ca7 3f8fb151 becf70b4 3fae284f bff04e56 3d03edce 3f8dffce bfb23385 bf49ecbc bfc9809c 3f46d5fc bfd28780 bfb02930 bedce573 3f69c7a9 3fd5010d bf2a4760 3f6f88b8 3ffc1f91 3feb729b 3eabf979 3f47fd7d 3dbdce54 3f1ac0bc bf8785cf bfa5f32f bfa5f431 bebb25b4 bf6efbb2 bfc1495b bf98ae64 3febc1b0 3f036229 be7b9f3f bf90d6f3 3f9bbfff bf67822a bf058270 3f575352 3ed65543 bff793da bfc5d023 3fa1c01e 3efa8f91 3f34f81e bfeb71d8 3ee1b9d3 3f2bd20f becf4378 bfb9d880 3f67f64b bfc4b494 3faea844 3fb4c565 befe3257 bf4828db 3f2722ed bf54ce69 3fcb0429 3f535c84 3fe48e58 3eefb4c5 3ff0f1b9 be9a67c4 bfcf9e1e be999a64 3f93cd7c bde74f31 bfa8c1a5 bfd55c6b 3fbb0985 bfebffd6 bf6d6126 3eb1ddae 3ee08ba2 3f9ed488 bfe6e776 be092b1e 3f9f35c6 bef90a4c 3f9fd80c be104d57 3f522e6e bf5e322c be304f1f bfe2b719 3ec0492f 3fd0a3a9 3fbc207f bd57754a 3f8e619d bee2bef7 bf320890 3fb078e6 bf63a856 3fc0fa93 3ffa8921 bf174a73 3fd8ee1d bf16d8bf 3d48d7e7 bfaf79fd bf94ebe0 be1728ce be12cf56 bfc89c56 3fcd89a8 3e82364b be1924c5 bfb83357 bf807483 bfe34134 3effdd90 bfb9536f 3fa067cd 3dbdd02c bf9f981b bf30a385 3f82b794 3f2d3d9b bff8bb92 bfe6088c bf857cc4 bf98d1a0 3fb91852 3fdb5776 3fc77a5e 3f009093 bfe250a7 3fc15eb7 bcec8f43 3db51565 bf9f3022 3fcf94e0 bf8524c1 bf8957a9 bfd92374 bff84bce 3f91ee00 3fc56bc3 3fbf9d55 bf7111eb bfad0ec1 bf8477c0 3fa4a3ed 3fda46aa bed1f3df bf937f3c bfc65bea bff22fec 3fc2769e 3f80d895 bf92edab bfe83bb7 3ff9e1d5 3f0cfa17 3f96cfd8 3e58c079 3eadf2ab 3fb01ad9 3ff403bb 3edb4be9 3fbba992 bf993c2f 3fa1f1f5 3fc95376 3f806d31 3de75807 bf8764a0 bfefbfe2 3f7c145a be86f298 bf00ad75 bf95f77f bf86b27e bf80f04a 3fc0e0b6 bf763a12 3e974be9 3fa4ef9a 3f8bbe52 3fc8eeba 3e07b4cd 3fc0af26 3f571976 3f1c6bae bffce6d2 bfe11c31 3f5d28af bf144976 3ff04a39 bfcdf041 3fa2c451 3f95ed74 3fe22fef bf1596bb bff88374 bddcdec3 3fa043a3 3f71fa7a bf306e56 bffc358b bf97c8a8 3ff099ba 3d9e7dfa be70e678 3f67f0fb bfd73494 bf258b61 bfa1a18b 3c97b1ba bf74ca39 be788d08 bfe83d30 bd9e708f be3e7f7c 3f61faf3 3f00ba71 3f9d8cdc bff74588 be0fd506 be6220b1 3f8d5c3c 3f06fe8d 3f6e8315 be89781d bffdcfe1 bfa7827b bff899dd bfb9d372 bfb11027 3b95de3b bf8870e4 bfcc6b5a 3ff5f728 bfa45d2f 3e61b51a 3f614d4c bf50cf45 bfdb87ad bfd69d4e 3f26f7c6 bc37bb4a 3f9556c2 3f16abb5 bf8ee6d8 bfac61b8 bfa312bf bfdfbbf1 bf878137 3fdeef60 3fc1d94d 3f9ff4bc 3ff3a153 bca466c3
arg view str reversed
arg axis none
out float32 - : 82afd53f
case float32/300-every-second
tol 0
in x float32 300 : be15dbdf 3cc6c0bf bf0ef811 bf47613f 3fa7b1bc 3e8d0d20 3f69254f beeba4f8 3fd1514b bf75bf8c bf41d2f2 3f28ba9c be67041a 3f0dc7a5 bfb21c9a 3fecda04 3fe88eaa bef4f120 3faca196 3f569f46 3e48ef7e be600ba2 3f894e20 3f9f8c30 bfcc77bf bf715db1 3fd8bf7d bfb6b244 bfea77cf bf1373b0 3ce7e9a1 3fa580bc bfe55fd8 3eafe530 3ed0601b bdc9b8fb 3fbd8e0f 3da81df1 3ffd8072 3fa71cf9 bdc3b12a 3f655643 bfb98033 bf684440 bf7c6144 3ecf3ca7 3f8fb151 becf70b4 3fae284f bff04e56 3d03edce 3f8dffce bfb23385 bf49ecbc bfc9809c 3f46d5fc bfd28780 bfb02930 bedce573 3f69c7a9 3fd5010d bf2a4760 3f6f88b8 3ffc1f91 3feb729b 3eabf979 3f47fd7d 3dbdce54 3f1ac0bc bf8785cf bfa5f32f bfa5f431 bebb25b4 bf6efbb2 bfc1495b bf98ae64 3febc1b0 3f036229 be7b9f3f bf90d6f3 3f9bbfff bf67822a bf058270 3f575352 3ed65543 bff793da bfc5d023 3fa1c01e 3efa8f91 3f34f81e bfeb71d8 3ee1b9d3 3f2bd20f becf4378 bfb9d880 3f67f64b bfc4b494 3faea844 3fb4c565 befe3257 bf4828db 3f2722ed bf54ce69 3fcb0429 3f535c84 3fe48e58 3eefb4c5 3ff0f1b9 be9a67c4 bfcf9e1e be999a64 3f93cd7c bde74f31 bfa8c1a5 bfd55c6b 3fbb0985 bfebffd6 bf6d6126 3eb1ddae 3ee08ba2 3f9ed488 bfe6e776 be092b1e 3f9f35c6 bef90a4c 3f9fd80c be104d57 3f522e6e bf5e322c be304f1f bfe2b719 3ec0492f 3fd0a3a9 3fbc207f bd57754a 3f8e619d bee2bef7 bf320890 3fb078e6 bf63a856 3fc0fa93 3ffa8921 bf174a73 3fd8ee1d bf16d8bf 3d48d7e7 bfaf79fd bf94ebe0 be1728ce be12cf56 bfc89c56 3fcd89a8 3e82364b be1924c5 bfb83357 bf807483 bfe34134 3effdd90 bfb9536f 3fa067cd 3dbdd02c bf9f981b bf30a385 3f82b794 3f2d3d9b bff8bb92 bfe6088c bf857cc4 bf98d1a0 3fb91852 3fdb5776 3fc77a5e 3f009093 bfe250a7 3fc15eb7 bcec8f43 3db51565 bf9f3022 3fcf94e0 bf8524c1 bf8957a9 bfd92374 bff84bce 3f91ee00 3fc56bc3 3fbf9d55 bf7111eb bfad0ec1 bf8477c0 3fa4a3ed 3fda46aa bed1f3df bf937f3c bfc65bea bff22fec 3fc2769e 3f80d895 bf92edab bfe83bb7 3ff9e1d5 3f0cfa17 3f96cfd8 3e58c079 3eadf2ab 3fb01ad9 3ff403bb 3edb4be9 3fbba992 bf993c2f 3fa1f1f5 3fc95376 3f806d31 3de75807 bf8764a0 bfefbfe2 3f7c145a be86f298 bf00ad75 bf95f77f bf86b27e bf80f04a 3fc0e0b6 bf763a12 3e974be9 3fa4ef9a 3f8bbe52 3fc8eeba 3e07b4cd 3fc0af26 3f571976 3f1c6bae bffce6d2 bfe11c31 3f5d28af bf144976 3ff04a39 bfcdf041 3fa2c451 3f95ed74 3fe22fef bf1596bb bff88374 bddcdec3 3fa043a3 3f71fa7a bf306e56 bffc358b bf97c8a8 3ff099ba 3d9e7dfa be70e678 3f67f0fb bfd73494 bf258b61 bfa1a18b 3c97b1ba bf74ca39 be788d08 bfe83d30 bd9e708f be3e7f7c 3f61faf3 3f00ba71 3f9d8cdc bff74588 be0fd506 be6220b1 3f8d5c3c 3f06fe8d 3f6e8315 be89781d bffdcfe1 bfa7827b bff899dd bfb9d372 bfb11027 3b95de3b bf8870e4 bfcc6b5a 3ff5f728 bfa45d2f 3e61b51a 3f614d4c bf50cf45 bfdb87ad bfd69d4e 3f26f7c6 bc37bb4a 3f9556c2 3f16abb5 bf8ee6d8 bfac61b8 bfa312bf bfdfbbf1 bf878137 3fdeef60 3fc1d94d 3f9ff4bc 3ff3a153 bca466c3
arg view str every-second
arg axis none
out float32 - : a31d334d
case float64/n0
tol 0
in x float64 0 :
out float64 - : 3ff0000000000000
case float64/n1
tol 0
in x float64 1 : bfd57ca39bb1e3f0
out float64 - : bfd57ca39bb1e3f0
case float64/n2
tol 0
in x float64 2 : bfe62319b65826b0 bfcc6eda2287ac20
out float64 - : 3fc3ab660ef24191
case float64/n7
tol 0
in x float64 7 : 3fe91467eaae6794 bfef2b7db3f94668 bff044d24d792d62 bfef69feb8ade644 3ff4240a8e11eac8 3ff0061f312a5332 bfd53996f99de178
out float64 - : 3fd463df9bf7453d
case float64/n8
tol 0
in x float64 8 : bff4c7d537ef7cfa 3fc1e3b6654d3930 3ffa1a1df0dfaeca bfe6a83c48e02b90 bfc20bdfc9a3f590 bf959d01b02c9e80 bfecf36f2a91baf4 3fea3ab93b0db038
out float64 - : bf3e529d472c43eb
case float64/n9
tol 0
in x float64 9 : bff297428e729d6c 3feed6e00f374070 3fec82e4043762f0 3fd2011caf1be100 3ff5cd43a629ba8c 3fff3f9f2898432c 3ffb6ea534bfed40 bff39cd20b40dc9a 3fee12eaa1aef238
out float64 - : 3ff79ac61abe7ac2
case float64/n16
tol 0
in x float64 16 : bffee8b1089a1dde bffb5365d7ad2642 bffa778f94650f7e bfe88874c59cb2c0 3f73f4e6088b0e00 3ffacafe4e315336 bfffe2ee02dd60a8 bffb093598b27a74 bfc52e5f19ba19a0 3ff35f4c9c305fe2 3ffdac59af61cef4 3fdaaab99cf5c310 3fe452148ea06860 3fe5c91f4fb7c26c bffbdd947ea9daca 3ff998929dba1d3e
out float64 - : 3f95f3d498df9633
case float64/n100
tol 0
in x float64 100 : bffbc31e4420d260 3ffc3268d7f83098 3fe12bcced374480 3fe9fa14276123cc 3ff1aae0c2c34a28 3fb78703f143eba0 bfc6220de47b1460 bfe75d874d881400 bfdd6f0ebc8171d0 bfa819738f102140 3feb86134fca51a4 bff19404802941ea 3feaddd20201bf98 bf9f662867387800 3ff470b31008305a bffc611930818202 3ffcc9e0c4da7824 3ffa40d53b8b7386 bfe72da642057100 bfd97365141ac378 bf866fb8201d0b00 bfce21e1d44dc470 bfeb40516ab97eb4 3ff111722523dddc 3fec7b4cf7692860 bfe908e174dcc758 bfd068fee3610ae8 3fb852484001f3c0 3fe6e15697f48710 bfb46bb8c60ac3c0 3ff0a76f7edb0d2c bfcba9ea80e616c0 3fc29837ec64d5c0 3ffa653f89d7f044 3fe704aa7eeb6fe0 3fedf3ef39843064 bfe3026cab59854c 3fe7c3460b6ec2b4 bfed4302747eb954 3fee5d4d11756778 bfe222f1803ca22c bfdd7bccdea02840 3fc4dde207e80900 bfe76304b15bcb6c 3ffe12c6907c96d4 3ffbe45921ab6330 bff155210e50f546 bfdef5a090403738 bff7584a988928d8 bfecc66dde98b7cc bff79c056080d0e2 bfe87da3a2212cf4 bffe249d890ca26e 3fff4a410a04d128 bff9dd6e7099ca86 3ff89530677c6da4 3ffcb5b34b89e4ea bfd49324f703b1a0 bfd663f5424d5b68 bff2beca757a997e 3ff435a5f5a5ba3a 3fe8e45064c7f154 bff60ba565cb4ab2 3ff29c1dcaf29332 3fd0e6fe55d08040 3fe031c07cab311c bfc48e1619521b40 bfab89cfad923fc0 bff9f17f8f22211a bfec579c3b76ed20 bffd7519819ec858 3fff6d7fef310700 bff9c81825c6a2da 3ffb27bdd510bb1c bfcaa720c4c6bc10 3ff8f11b9f4833a0 bfee483e57f28568 3fed559ac0a2d95c bff95dd0f57fcf36 bfea7d042b027f58 3fb4313730d05c20 bfe8f0457127b8d8 bff8ae442a0fbd26 bffca795de168860 3ffc8a739c3f1d12 bff79a5c2335aca4 bfe459fa95780818 bfe445ad30af75d8 3ff9b0b50bcd51dc 3ff8fd06b5329764 3fefa3417fbf1f48 3ff09d319b6a1c28 bffa96e0fcaa58d8 bfeac5f2c6110b98 3ffa64167b52c248 bfdb0921faab21c8 bffdbef0631db0ec 3ffb566ffe43d682 bfedd04da8feac9c 3feee54945b37824
out float64 - : bcd4979671b9a7de
case float64/n129
tol 0
in x float64 129 : 3ffa9be7d7600816 bfd564e15d866f40 bfdc11cc8c398330 3ff741dc11a9485a 3fdbea5747bdac68 bffeb77e989e28a8 3ffe2ef5c4d4b886 3ffe3aa4bd1218d6 bfe842add2414e1c 3fee5463564a2d94 3ff1da46468185a6 3ff24bf15a96dad2 bfa88df68d492180 bfeca2e945dc8afc 3fe64fd98668e8b4 3ffda0a9b0473066 bfe961dd3f3db298 bff33633f94a6390 3fe9827eeabfd614 3ff25c71a07788fa bfdb5b3df8ad28c0 3fdb4a70047409e0 3ffe968c77451e12 bff4a010661f7daa bfefb5aa410cb4b4 3ff68ed0f2b3c0f4 bffee4e4425a3e4e bfd7160af3298d28 bff3cdad38687ade 3ff486975e9e8360 bfe1f596b0907338 3fe86924bfce8590 bff0c57eb14090a8 bfc8d3557346fc00 bffc694d1b009a50 bfe93bf2bc68da40 3fe07c91123336b0 bff061753ff8ab9e bfc7614b14e3f9c0 3fed4308d135f7bc bfeb14088e2dfcb0 bfe4872504d9a48c bfd4ca4c23e50cd0 bfe039fc7bfa5118 3fec3cabc66bb154 bffbd9a466e193c0 bfe1954bf3447944 bfd7535517b09e10 3fe47dd5247fd670 3fe3198a8aba8094 3ffa325bc038055e 3fde5c12eb783000 bff9063f49be5f68 bfe5285a319677d0 3fdbe6553524a0c0 bffbc04b27da37de bffa28a8aaa6a8b4 bfdec20e745d26f0 3fe72018a3ebd528 bfeea9b3d3457dbc 3ff29c73ce12f924 3ff4cba65ee23316 3fe424de5aab1114 3ff31bfb6b4cc482 3ffe993b7ee3564a 3ff718f7e1737764 3ff924f15433a1aa 3ff03e9eff176ffe 3fe13bc734cb21e8 3ff3f956c92a92fe bfeaccaa683e9740 3fff7d609bfa4254 3fe1c46475453848 bfeca639817c4e2c bffe1f3987d4078a 3ff53bd3ecea0f2e bfe1dfec1d63bac0 bffa64e2ee72a376 bff8aac888ef4b4c 3fe3cc11d6c163a0 3fe7c1b7bb2dab48 bfd01c6e7e965bc8 bfe1ab5db73aa510 bfc8ee76cfcbfee0 bfeed10ecee7b090 bffec34badd248e8 bfc59ca295285d50 bff9d16a904f2adc bfda559946618aa8 bfeec5cd26723834 bfc657e3a4b8d790 3ffdc641be8237a8 bffc0f4e0a61996e bfc5bf12d4d5ba90 3ff2ca0b8e2fde34 3ff54003ecc712f8 bfd5878498dc9620 3ff80186e14d12ac bff67a93066a1628 bff6bb51b8488686 3ff991a20fae430a bff2c38709245678 bffde5956ec1df86 3ff9b37dc0b9946e 3fde555642dc1dc8 bffad7688849ecae 3ffff8793e03e4f2 bfa58433c6794f40 3ffe72ad0ef1a0f8 3fe9ad09dc56228c 3fe708918232d308 3fed14c038f1363c bffb70f9e38e3f5e 3fd1a6be737ed3b8 bfe5e4ad1b3fc434 3fff95d1213b829e bfe71de1e3251020 3fe970f4965283e4 3fd9f145bec428e0 3fcd97886ae812c0 bfecefd99e734dcc bff518be26d1a252 3ff655551bce11e0 bfe1a150aadc9d48 bfe54fc5aa61f520 bffc27730d562cf2 bf9b806164d8cf00 bfe8e92fb4d9ced8 bffd1a6eeddf25b6
out float64 - : 3d84c2dafe811f64
case float64/n1000
tol 0
in x float64 1000 : 3fdd46d09580e000 bfdf37c92ba45b78 bff66cb8a6b56c70 3fc9c504684c73a0 3fec0e36c4d67774 3ffa74dac9b0cae6 bfd82322460a85d8 3fd49ca7e524cb18 bffabf229b55019c bff66adaa19104e8 3febdf4cc260dc00 bfe3301797cdc774 3ffe77cbf9a9576a 3fe6dce1c85bb0bc 3fff1bc8b67b9e46 bfe749f4d0077514 3fb609f4b9bc5140 bff1af1e1c1c8c28 bfed3ba7026f49bc 3ff664f3d9a9dd66 bff8e915cb3c27e0 3ff1703930137cc0 bfd35ebbd93de888 bfbf62cf794e67e0 bffe5babb60fbea6 3fd85edf3f318e38 3fffa7972b80894e bfeef1a5a1a0ea24 bfddc2e50dd05560 3fff1049d5ec5156 bffed3ee6eef7ca4 bffc69d0fb1109da 3ffda44b17c18d32 bfffefaf17f45aca bfefebfbb99d1084 bff50bad1e4149bc bff38eef8f4d6330 bff26c380d6eeece bffe58d286e84a3a 3ff3746a069ec47a bffcc04992aa87dc 3ff443617f26bdca 3fff530fb3e32e06 bff05804223a887c 3ff1dfb7477d14b6 3fe6589580d1cc34 bfee31ae6a95fe84 bff4d41695e7f354 bfd20e6417da5268 bfd0eccb6f1a7c78 3fff483df39d8792 3ff54d7760f93fb4 bfca44c29c4936d0 bfeee635259d7e38 3fc16792d48675a0 bf9448463f0e1100 3fd55ce2d1ad7890 3fe886bc5974918c bfde2fabf40ae428 bffaaca782a13c48 3ff933cfc0df46c6 bfbb36bb2339f480 bff7a8b596d04cac 3ffe6e18e2f5dec4 3ff4b3fcdccb4db2 bffc5bdf3b854b38 bffc37a0a3d93dec bfe07076d5eb93e0 bfffa3774e70e722 bffff5772f17e162 3fec7901582c71e8 3fb42865fc3d3dc0 bffc67b8f50397fe bfc87fe3aa71f940 bfd232637025b108 bfef7287d3cb9114 bff6b71f487f3436 3ff74bcab3fd999e bff3110212acc4d4 bfc5828e91f836e0 bfd35478370c3ad8 bff5f77cf606365a bfc03a76528e1110 3fcf900c699d9d10 bfd014d78cb2bd48 bff21103d19f5a02 3f76fd21cbf34600 3fe512f2a3d30790 bfe1ff320b769b1c bfe9c370302ae72c 3fff825a44a4a932 3ffbd9dcdeb53936 bfb8c58ec0f5b0e0 bfe36b86dd2c73c4 bfefaf6cd17e9a74 bff55efe8cd66f1e bfdb26698f6cee10 bfdacae96eb777f0 3ffb507c026309b2 bffc5489b9f355a8 3ffcf0f0014a7d2a bffbac692d4f5f34 bffdc6ef11e79a7c 3fd77a9fc2c6e4c0 3fda1f4096ee6c58 bfe85ac1fd20ae88 bfe7845cc69c5dc4 3feddd3cebd78a2c 3fe323825b5d5230 3fd3beb9bfa2aaa0 3ff771c6f1b34f1e bfec43bf06610f24 bff927ed09c9be44 bfe38d9d0f7b1dcc bfe3bfb87c483168 3fc03a35e01e2f60 bfe813eeb051c040 bfffe5df371758c2 3fe1ce3c06e8d6a4 3ffd49bad19e9976 bfdd77f6619d8fa0 3ffa4203b6838e56 3fa136fbd4b41f00 bfeb358e5a9c0d8c bfb05ea16d2db3c0 3ffaea606e7fe640 3ffbbecdbcd8dd1c bfed9610f07e60ac 3f99248575f4cb00 3fe5967584ef6e3c bfce1b8f5f6ca780 3fdd9489134bf3f8 bfd38ba4409c9c60 3ffd0efa40c0a3f6 bfb2c139d7bf7320 bfdd4216f0565738 3ff675d4cb4f5e04 bff71f96ac330e76 bff8c87c1023332c 3fe092de324046c4 bfeac6b202e6ea04 bffd4d67086d4328 3fb94c926f252420 bfdf7fb0f037a2e0 3fcf56ad6fea4900 3ff087b24863eb5c 3ff744d7f2172dfc bfe3058846e2ad60 3fff3e4e991090bc 3ffd556e30080282 bfff4638acaacb00 3ffb325db15df178 bffa5476b163dcb2 bfea5ed0596b657c 3ff8d2597f5c71b6 3fe2a6b85b105e68 3fe9382cbfefeccc 3ff2df62b371524c bff97cdf3edb9a3e bfe94977c4b9fe0c bfee19b9ac5f4874 bfe8904afc60b2dc 3ff05b6ebc437118 3feb05b4de58ca8c 3fff2692b1a9e3a4 bffd9c12bebffc76 bff36b703a4da076 3f9e26e89f071680 3ffb3676ddaf4904 bfedcedff2230790 bff57beb676467f4 bff39ba399b9485a bffe768a21a418e6 3fffe122f4bd7b8a bff3f4525d654090 3fdb4bac1c53a8f0 3fde91f2bd679fe0 bff41209ba30ee8a 3fe28204a2aa1a98 bfd3dec56bc04fd0 bffcb438dba72434 3fe6c160d3f63504 3ff7188408a8344a bfb222f99b718740 bfc03ae7a0b76730 3fe56a4bbc1b8360 3ff98d833f6419a8 3fed3753e516dea0 bfdf3c4e8c437480 3ff9fbd350b10b10 bfe2a3112f8fa970 bff3432a49a808e4 bffa893d4d196590 bff380bddaf1ca26 3fe4b84a282d4124 3ff4acc3e4b2d37c 3ff3990daf2c3b22 3ff8a743a5db0690 3ff27e0dcf959706 bff17d23ac7ec898 bff12c0efbb168cc bfe2a54873237654 bff0886388e871e0 bfe18fdf936cd2f8 bff13e30e1455100 bff876322485448a 3fe569dbfff2db98 bff9dfa2b3347a24 bff175fb781d6d20 3fe0d28820ea669c bffbae0701259b94 bff87615aa3ae1d0 3fe87abbf75ed974 3ff17db3cdf269e0 bffa038612bb1894 bff211925577e356 3ff81889fdd37ebc bff88d1b96940680 3ff3b27327da6c2c 3ff022bed1e63280 3ff16231b6aa7ede 3fafc450e7a33a40 3fa75057d468c580 bfbb85b4c0ff0e80 bff40366718710f8 3fe46ded121c649c 3fdb1439e64bfc28 bff14d1aaad422d4 3fe405b73a6a7ad4 3fec9e76e734efd4 3fcfd49afc7973d0 bff509d8adc0d80c 3ff6d76bdb3ec3c4 3ffc027825076f9e 3fe7cad86e3c7164 bff25ced390262ce bff329c06cbea6ca 3fe2ae6ade7c3060 3ff621d3ef669ef4 3feab0385a6159f8 3ff16dbdca13d232 3fc056fe952bc3b0 3fefd3fdd9cacbd0 3fd2b93a1226ba10 3fe5e68ddd841af0 bfce8b7712920fa0 3ffa0d29d154c610 3ff8a7ea9ad72b28 bffeaee1030f098c bff660f99805a3d2 bff0dad4ab80165c 3fed4e4555185410 3ffd8a0a71d16ed4 bffc696e50159066 bfe6620ff8157d2c bfe7cec8cf2bb5a4 bfee2da25a8158dc 3fcb705cbba326e0 3ffc4155df072a14 bff8e33aa77be352 3fd938d8f50a4298 3ffc2fb8434a6300 bffc38c5b1cd4752 3ffce295f4be338c 3ff50264fbfdf490 3fc0c27a865d27d0 bfe4a0cd82540acc 3fe66bc04c71a680 3ff41087e0340a4a bfeeb51228e76780 3ff8d021aacccbe8 3fea67dfa9657cec bffbde97546890d8 3fea81ba23b35f98 bfe8b502b3b125f8 bff3469d554f89ae 3feef4fee7a05eec bffd4fbc55f5baca 3ffcf59d92de4582 3fd31e389b04a320 bff50342b78da6a6 3ff87fe17584759e bfe244223ab5bb2c 3fbff8c8ff280380 bff0da6b2aed6b5a bfe5ce8ee8739e6c 3ff6c3853d23dc0c bff64392196440c8 bfe3ca7f17ade584 bff466f33dcd520a 3f96b967132b1480 3fce27e6293dfeb0 3fea7934b1466600 bff4ac5bc8fcb932 3ff6e47027a965ec bffe7cd10d39a7e8 3ff2e341912ae1fe bfd0c0b141e8af30 bfd9e294f4a1f7d0 3fb4d03df611f0c0 bfd38568c148b8b8 3ff0ccfcbc319846 bff4e82fdc4aa5d4 3fd2749b67705ea0 bfd81635605141a0 3ffe7a8a7bf64b14 bfe341c5f17ef50c 3ffa72fbff34af04 3ffbf47062128aba 3ffea92e1d16eef8 3fc04a4bc9088960 3ff86520d04887ea 3ffcab380f943de6 bff46467d0d51dda 3ff859896f33c3a6 3ff9a2e2abd9578a 3ff3b3965e262dd4 3fe7159e6818c450 3fef2805e32eb9d4 3ff13ea440e96634 bffff9f547c2b6da 3fcd31b609469490 3fc227902c1c03c0 3ffec097799cffb4 3ff60a3d387fab2a 3fe344b8ae368bd8 3fa96f76c2d21f80 3fdd66c1f1de7bc0 bfb5da4363d515e0 3fe158df6a42c96c bfee66dfd089538c 3ffdb9189ef765f8 bff404fe8e98de4c 3fecbb58245d2290 bfe84aa6416c1cc0 bfdcbfedd0d472f0 3fe245139630051c 3ff97b6084a51662 3fedfd6183c76540 bff249b70d319cda 3ff95bba5b0b7f5c bff3d9b021678f8c bfcd9dc59bea40e0 bfb467b2257f4ee0 3fac5918a31f8300 3feb6620dd4bd744 3fb8a42c04d28140 bfd393d5475e6758 3fc4db057d4eb0e0 3ff912a84db99c82 3ff51be52e088568 bfe3881994d56368 3fe82bbba25e3c10 3ff272de4d0553f4 bfed500176d0f624 bff291d5a46dfd0e 3f9828908fd10c80 3ff1a3e850364e4e bfec304d03a0390c bff06b62e1337d82 bfedcb5edf4f57c4 bfe03808f8021df0 bff58f93b86ea716 bff116078f43a5c6 3ff233c8c82d7efe bff598bf91f30ade bfb894947751faa0 3fff8bb66e90f99c bffc89924e274648 3ff08a6e4216cb80 3ffc34aaf107c35e bfb09b3af6821d20 3fe7159b119644fc bfd3ac15fdd24390 bfc8f0c0394d60b0 bffcb2ff07122c02 bfe21094063fa0e8 3ffa0a75facdf116 bff172f47b7dc03a bfca23ccb6b3d0f0 3ff9fcacf87a574e bfc0f7599f99b890 3fe1d103d0bc3fc0 3ffe467b79d4ec16 3fb5ea12820dd700 3fe7baf5ef3f9d18 bff309f6806050de bff9249a3b6d7b1a 3fefbd5ee150a9d0 bfdcfb872a556f70 bfea8f7b943e2280 3ffc5ff5e52ebb08 3fe25c5f743ca020 bfd71c3f81296388 3ffa6fc33fcd0888 3ff740b6ca019224 3fd3c6e0c59132c0 bf6eab6ed4299800 bfe0bad96ee476c0 3fcf11f63b8579b0 3ff85c1d82157148 3ff3cb7a74c6c37e 3ff7a86401a75b6c 3fec06d0ed3b31e8 bfeb9628fc30852c 3fc3468a8a580f60 bff8aa536ab93622 bfe8a0d9494ea748 3ff4bc4e859b14ae bff4a643789155aa 3ff27e84894334f8 bff9139ff878bd1c 3fcaec25b430e140 bfecc48f89a55da8 3ff825e581751b0c bffdac3e3a03f942 3ffd119f87e52096 bff66924aded0508 bfffb5741ea6938a 3fffbd6d039cc52c bff501fdd1a0e120 3fca22e6023558f0 bfe2f622930d62bc bff1bf48eec9ec96 bfd3231b063273d8 bff15558e7d7379c 3fe94dab9429c2b4 bfa8bb1f0f6cc000 bfc963250a0e1420 bfec44c2850087b8 bfd7c67ec027a998 3fff8ec7c368e3fc 3fb1ebbc89ec2560 bff6ee346afbb7d8 bff9740761568832 3ff95b84b503921e bfe3086fcd3173e4 3fe19bfdca854cf4 bfe6747559dec11c bff67f38dce8be0a 3fa7dcf5dd671440 bfe40851291594b4 bffb98d54cbfd0c4 3fdaed116bfd57f0 3fb307987147bce0 3fe60129b20e0808 3fefe9701253423c bfe3c89a8847c738 bff1483d819323ce bff5adbf0cafe760 3fe2b1afb8f98af0 bfce96d869547b70 3fee4ad07d13957c bffda34c7e973198 bfff7027a46bddb2 bfca391d9e60cd70 bfc61f9e7c548480 3fe6a0ee721e09f4 3fff80c3da561dbc 3fefcd061bfc6068 3ff07c2af384dc56 bfe5131999903908 bff6f2e03d4b4be8 bfe77b8c1b92a5a8 3fe18d05e8af09ac 3ff78e49f53d0ca4 bff4a3bbc0cf23ea bff2251e16bd82dc bfeb68ae130dfb04 bfd6b87e4fb73088 3fea63d9d532468c 3fc5d1856e158040 bffca58262d3eae8 bffeb8fb6b2f6d96 3ff198c9396ccd4c bff12af0f2541058 3fc3be9fe67252f0 3ffc630f8c0c85e0 3f91808f1823c480 bff29ce2dc477898 bff7ce08942b427e bffa0f7b5e861d04 3ff39dbe0bc43aae bfffd2ce0e2134a8 bffd9d9acdb46486 bff7a918517cf2f6 bff9d92a789e372c 3fe1f372bcdba1f4 bff05e506f7e6078 3fb6cde4c108fa00 3ff7fda272fcd6dc bfd7f151708d1950 bfe5380b1259c7dc bfc08e831dd8b630 3f972ad0c7d15800 3ff2c0ccbc700e24 bffa6879bb94102e bff48f66b552d04c 3ffde04d0db33068 3fe37b6d7b71b804 3ff78463ae45a62c 3fea383379d87c18 3ff5298b467120b8 bfd63543036a0248 3ff2ca773ed3b494 bffe8fe6e178d7b6 bfbab0ae168c08c0 3fff10f335c6eb96 bffef438baddbd6e bfcf425b92c7a570 3fc86dc9800a1f20 3ffbf425731b8a1e 3ff2a73d45bb9e86 3ff6cf40e6dd5ddc bfe65eec4e3c271c bffe390b9131cfde bff99f3cdb2e1936 3ff376729508a076 3ffce3ae07ffdd0a bfcd447fdaf19010 bffe5353b8a816f8 3ff040d67ad2ebb6 bff49652227aa64c bfd3954da2a9a318 bfb70d1562a78c20 bffc435e4c0c9f02 3fde5a48b75b8ed0 bfd37955bf4e1ec8 bfdf1fc5f610a258 bff7e00cb42f5088 3ff23bdbf21bbcc2 bff1167447904710 3ff6c451303609bc 3febf42e1c388c28 bff11a538d11a15a bffe78ae501f7856 3ff7cc371cd80ec0 3f882192f63d1b00 3fdd1222a6b9ff40 3ff69afa3e1e200e 3ffcb34b5231759c bff3c1a6a54baaf0 bfb5945f3bdb3260 bfe6a3cb423ac240 3fd0ad1117dec618 bfb50732c53cc6c0 bffae9769434574c bff05a9415318a8e 3fc8076389a59020 3ffd8e24333e6814 bff7bcaaea160c24 bffcc18fe5500b42 bfd9fef6ebdc9d30 bfc17e782e49eac0 bff51ed1944dc7d0 bff7b7affbb0fb60 bff3ae2289e830ac 3ff1ef96b2d54f7e 3fea4014df80f6fc 3ff35e26a0c6086e 3fd0dc17ec31e328 3fdfc96d3b46d138 bffc1153d216ac72 bfec74f7c164e5d4 bfef2246329ae100 3ff80eb4b36ad470 3fb32afa4c0d9fe0 bff965ef74f65a52 bfdb27e945da5920 3fec2bc82b771dcc bff746abf1fc83e2 bffae7ff39e76aee bff9fed7d476ce3a bfe86072f0500e6c 3fb8805448cbd080 3ff7146bfd3dd326 3ff477e4055b9032 3feca04df3bd8404 bfef705ab18264b0 3ffb33b68765d3ac bffa0208473bd81c bfe3acc82aa91ecc bffa56128a997df8 3fd3192e8b4175e0 3ff5c33e7af94e5c bfd6cc94b2ceafb0 3fe3d403eb299294 3ff9052f0fbae8ca 3fb78d8ce878baa0 bff76e281f1db270 bfef268220e2ffe4 bfee15c009a80e5c 3fc92ccce51f8fd0 3ff5f13ef832cd3c bfc3f540e1dea3e0 bfdb4a579ec92430 bfafb7013b971f80 3fbf87196a82a5e0 bfd2b4b09abfd698 3fffe630f91cc2b8 bff045849e02090a 3ff88d1bc91e7a76 3fd88a26e6c5ab18 bfd355a136df2820 3ff1399480c935d2 bffe34886d50502a 3ff09cca118c6e1c 3ff55a36b3d4e806 3fff0eaf0c126e9c bff50c5bdd4ac5d4 3fff30d65d2853c6 3ff81e86869093ba bfd0c5861d4d3c30 bff43a121ffdeac0 bff6b4623d25d504 3fdf02306ede8c08 3fee54f850f413a0 3ffdf546e126f73e 3fffa75e28354f52 3ffa129d87925f18 bfe988f6162e6788 bfe78296a82a722c bfe5c9a96a99fe54 bfc6ec85827653e0 bff20d15a4924e36 3fd66ff832993610 bffa886201cb1b32 bfe801bf027e72a8 bff878bd063b87da bff4fae81ca471ea bffa39532fab4c62 3fed2c6019b7a7fc 3fd22364a0320f28 bfc99a707a59e3b0 3ff327547dd68670 bff51069018ac064 3fe49cd59730924c bff6720418a3951c bff88aecd529f1bc bffe5d536d9cac00 bfe6785bc4c44b50 bfe15f9b243f12f8 bffa09236b325c92 3ff44b61538ea5d8 3ffe0bf809bfdb32 bfedf6014f004040 bff00cfe5b9ee58e 3ff5704e7e9e52ec bfde759140bebe50 bff0f6b2b9b97ff0 bff92566bf98ead8 3ff35250e17a4a56 3ff20caf073b3974 bffae844e913078c 3ff894408cf73766 bff07fa241f86f30 bffa5b06d7e3dda4 bfea71ffd09fbb74 bfe01a4d71b429f0 3fc8e07ced378170 bf5f57b4f5011000 bfa9bf59735ef400 3ff5e8ad8a34ca6a 3fee353baa87a7f0 3fe21a4023a45c9c bfa975cf872de400 bff9efb0eada7af8 3fe0ec3ad49b68c4 3fcc41d5b7b8eab0 bfef02d0b896cd10 bfe310761959fee8 3fdc0a8307f6ba70 bfdf5e4f80e903a0 3ff701b2f844ea2a 3fd2f518a86ec628 3fe440e66658ab74 3ff06e5548912022 bfe8901be1624e14 bff89b8daa250d8c 3fdb57802a7719b0 3ff3790cbd8521e6 3ff6cc02e9830986 bfeba2ab7552ab04 bffb85a5f409f57a bfefc9e4df55b664 bffff647adfcc648 3fe8bd4a3dfc4378 bf69ef8f0ddce000 3fdd88441108c6a0 bff47f57b68ee5a6 bfecdde4f8d58344 bff045155d11e81c bfe5df731981ae20 3ffbe0df8327cd02 3fc166665efc0d90 bfed568b3f4f393c bfedec995bd30220 bff03e05e7b4bcaa 3ff200fcb054c672 bff30e8a9680bdb8 bffc75dc73b1c34a 3ff0be05a820d932 bffdfcbfe352fec6 bfef6175c525d208 bfe2bff4447a0438 3fb519f2af331e60 3fc1ebbc75c95140 bff781dee9f399bc 3ffd9d4075305038 bfe32346eea1df34 3fec0b2bc892a948 3ff71975f2bd239a bfeaea96670dee88 3fe520fa72fb1724 bff0a66d39ee9152 bff32d7b38ffb08e bfb84152760a22c0 bfef5d6840e4a9b0 bff982d05b556f54 bff35add7e869b38 3ffbd6454d1b2776 3fc130224256e940 3fdb440700d21698 3fc6e1373bc1f430 3feaed66967e83a0 bffd105a4f698312 bfe3fd37f96555b4 3fb3a3571f461880 3fe457faca00048c bff6b5db5bb1ab0c bff80101f290bbd8 bfed2e6ed4ccba10 bff35c3c8e4b4020 3fb404d8b12c7d80 3fd7d93204888a70 bff018cf52910dbe 3fd2f8c6a9fb43d8 bfea17cb3451059c bffe6c912d24c8c8 3ffcc08dc542f7ea 3ff246ecee1ee6f2 3fed2623db1b074c bfcea89553e579c0 3ff9424df8b4cec0 3fef51c0259e21a0 bfde9b48fb9335b8 bfd17ad30a1b0b58 bfea3580bff86d78 3fe87d5e9fe12220 bfeee86ed702b698 3fae87db17f728c0 3ffccbe351de237c 3fc3c41b361a3130 3fd98b9ab7e23f90 bfe4c173f4db4e40 bffe28d02e59485a 3ff50be2a8bd7584 bfdf5904abe59970 bff0f92ba85a62ee 3fff64c6233fa0b6 3ffe710c60dc61fa 3ff3fc8337d7d6d4 3fdb1a9f3f45a778 bfeca91e3fa46dbc bfcc7e801e7c7710 3fd9776c55baa9a8 bff9925959437690 3ffafd88c5fa12d2 3fe8df3ae16acea0 3ff76e73e42f8d8e bfda6dea8cc02ff8 bfe049e875e41560 3ff00d2fe4a434e6 3fc54022339a13c0 3ff86724bfc2e86a bff2d04a8098c0b2 bff43fc758fa3792 bff7a93f7cbcb3e6 bfe7e5bef7eb6aec 3fe11d781fe90e9c 3fe25427a3db1c78 3fdf88396de15d80 bfd4c56f993a43c0 3ffa3c69afb07d72 bfc9cb289faf71b0 bff518e722359c7e bffec2c7f01f0764 bfe05329fd31e400 bffdb536e925c1f8 bfe58067d5b3a7f8 bfe490d15b702864 3ff5439d13f392da 3fe4a22a716e8240 bff792f932eba080 bfd8f22ba9f19a88 3ff66a335af1bb70 3ff9efaaafa8dabe 3fe4e2e9e99f5a48 bff1b95098ede026 3fe4349d7617e554 3ffaca6125269c76 bff2d3f640813f8c bf8bd529f4ccba00 bfc51a9f57fcc8d0 3ff9723e3a05c28c bfe858126696a35c 3fd704457ea90000 bff6ed01003a7160 bfe063b45689f048 bff0eef3f7c156be bfe5df8c109e0ddc bfe405e6b0a09434 3fb66b5a750637e0 bff8a3aa792cc4a6 bffcf068f621bd10 bfab59a84d090c00 bff9869d5ab1743c bfeaf393d9c610f0 3fd4d25e19d45c40 bfe3603ce73c38a4 3ff896cb571d1172 3ff28dfa08efb84c bff5b2f3507c2fce 3ff1c136500c1d1e 3f9aed52d2f18200 bfe71e9d7f0cc4c8 bfe6bacb7ceced88 3ff9d0204d42cebc 3fd3f732c842c978 bffa24b2f93af938 bfe5f63348d63280 bfd94d434f3366e8 bff01dfe5bc47388 bfb9c8389806b620 bfe77f3c6b0bcdf4 3fe60135596b0aec 3ffbbaa281b58c70 bffdb58bb088cd56 bff058bfa8c16536 3ff1ec8335932496 bfe6bb93f8a819dc bff40b1de04cef5c 3fb4f62645de2e40 3ffc6ed78d713b4e bfcccdef743063a0 3ff0e149efebc7ee bfd2409169558560 bff101effd578722 3ff440550f8eb378 3ff7bfa17b36c500 bff3cb9e65497c9a 3fe18e68e96576b0 bfc2c49c5cb4cce0 bfff7ab3ede7bf0c bfc851185c51c2f0 3fe8b1647ab37a18 3ff4b796e34723d2 bfea07bfb790ebc8 3fd4f14c46e0ee70 3ffa68713fba6698 3ffddb03e55bc88e 3fc133a62c8ecd90 3ff5adfa8d53d444 3fde3c0eab4756b0 bff43e62b6662e86 bffccde5d61f9e96 bfff14f17165173a bfe5525153659cc4 bfe65b1d1db34e54 3ff458ac72ca1d7e 3faacb6ca755cb80 bffe1acc8a91c892 3ff61fe437482548 bff5f9f622fe412e bffe5033213915d4 bfd8401b4c103130 3fdbc759c6267340 bffc07fbd15ecb80 bfcc8c2a10c79830 3fde968ec9963938 bfd47fda7b90a4a0 bffd4a47019c3664 bfd373578724e290 3fe8dc7ea74dd4f8 3fedc0cf27f83234 3fa7d581df40a6c0 bfeaec9fd1735230 3fd2f8e35b186ed8 3fd8c1fe47f12218 bff9107c7208c2a8 bfe052877c226e7c 3ff91456a4179770 3fb424140fa6bbc0 3fee1a910909d76c bfdb701fb4552880 bfee702a112aaf20 3fee2c77a5b32824 3ff604740682bc68 3fe3b3717b8ba490 3ffd550b4e444a32 bfba74434b064a60 bfe323cee0b05114 3ff2b3249f3404f2 3ff8a9dd5aae3efc 3fdf045d98ea9cf8 3fe237cbdfadd100 3ff8b023bba67436 3ffab7ae17cd34b6 bfdcf5e5ab357658 bff04b46cd794ffc 3fc8dd69021ba810 3fdd990a45286cb8 bffc35849bf9f2e6 bfc34643710fd6e0 3ff1e6580b72aa56 3ff509f48586f1c4 3ff03b6fd09d7134 bff354ec26697b00 bfcd9478e896c4a0 bfdb3bb359190de8 3ff9b25a00b42292 3f7c9886e2962e00 3fe3084d717e00a8 bfb44525017f8780 3feef4dc23f4637c bff5608a3a1fb6e4 bff450d561190972 3fd46b12deec1da0 3ff8f01526911a7c 3fcd02d864fd9380 bff3feb539c4febc bfe508aca41eb924 bfd2120cabef0030 bffcb0058a93b310 bfeaf62ab80adebc bfb8b8f2c2d99780 bfe8ed65901578f8 bffab3c19f58d098 bfc6e159891c6050 bfe9e8368eb61394 bff38d9a0fa87cfe 3fdcd63398976fb0 bfc2e5b275099300 3ff35150186cf118 3fc82f758442d720 3fca21c0367ee6c0 bfbdb39dafff50c0 3fed0cb3568bd11c 3fb96d4becb338a0 3ff2bb38b73da04e bfdd9e73d08ae6f0 bffe459053621abe bff6e0e153b3e336 bfba66f4cd3bfe40 3fdd8f1c9d8504b0 bfb52f9eca3f45e0 bfe7e5cad78e3764 bff71c7b9c800aee bff897920b5bddd2 bfe83fdb89bf748c 3fe24b442d63b378 3ffa8f8378ac9e8e bfe4159dc50c1eac bff4c21d2f644892 3fe2beaff8b88fe4 3ff30ae411b0e62e bfd71b369dc57fc8 3fef7f9c6442ece8 bfe806cf1c7b1ec8 bfdd9f0b3a04a380 bff3a179cd95b6cc 3fe05fdb9fed3958 bfe2487b1005063c 3ff782caeb1381f6 bfbcbee4d3e69080 3fac13e765d6e380 3ff61e03f5dc00be 3fc292b03279cc00 3fe3a8b3859d5f2c 3fdd2463c8ea3948 bff13fefe8b7559e 3fe785dbedd1b098 bfe244a5393bbc28 3fddf64d397f2d68 3fd12ab4c5abb030 3ff42442098c060c bff8defa900db832 3ff6122cc4b9ff88 3fc554895c819230 3ff63b4a6fef53d4 3fd39743d0fafbb8 3fffc6dfe9999cd0 bff10a5538810fda 3fe4b0c30676a164 3fd61935a00f28d8 bff75ffc56de94a0 bfe664fc7fae40f4 3ffb4ee5e1ded776 bfca02351e3b4550 3fd3f30d494e8bb8
out float64 - : 1fbdf6280adc2872
case float64/special
tol 0
in x float64 14 : 4004000000000000 8000000000000000 0000000000000000 7ff8000000000000 bff8000000000000 7ff0000000000000 4004000000000000 fff0000000000000 0000000000000000 8000000000000000 7ff8000000000000 3f50624dd2f1a9fc bff8000000000000 401c000000000000
out float64 - : 7ff8000000000000
case float64/zeros
tol 0
in x float64 10 : 4004000000000000 8000000000000000 0000000000000000 bff8000000000000 4004000000000000 0000000000000000 8000000000000000 3f50624dd2f1a9fc bff8000000000000 401c000000000000
out float64 - : 0000000000000000
case float64/minus-zeros
tol 0
in x float64 2 : 8000000000000000 8000000000000000
out float64 - : 0000000000000000
case float64/zeros-both
tol 0
in x float64 5 : 0000000000000000 8000000000000000 0000000000000000 8000000000000000 8000000000000000
out float64 - : 8000000000000000
case float64/3x4-all
tol 0
in x float64 3,4 : 3fe5ff2997404b20 3fc2f48c22932b80 bfdb83013016c6e0 3ff0ab92dfd534de bff67d475ef65868 3fe738f6e73c7bf8 3ff3cf12d4b666aa 3fe0f81c7f857710 3ff8ed2faaea0660 bff75e8997283030 3fe11f4a16dc45f8 3ff88edb22e13ba6
arg axis none
out float64 - : bfad3683a459582e
case float64/3x4-axis0
tol 0
in x float64 3,4 : 3fe5ff2997404b20 3fc2f48c22932b80 bfdb83013016c6e0 3ff0ab92dfd534de bff67d475ef65868 3fe738f6e73c7bf8 3ff3cf12d4b666aa 3fe0f81c7f857710 3ff8ed2faaea0660 bff75e8997283030 3fe11f4a16dc45f8 3ff88edb22e13ba6
arg axis int 0
out float64 4 : bff8157ab3006c69 bfc4177363b8f6e0 bfd2399b5a37e93f 3feb22f9069fabab
case float64/3x4-axis1
tol 0
in x float64 3,4 : 3fe5ff2997404b20 3fc2f48c22932b80 bfdb83013016c6e0 3ff0ab92dfd534de bff67d475ef65868 3fe738f6e73c7bf8 3ff3cf12d4b666aa 3fe0f81c7f857710 3ff8ed2faaea0660 bff75e8997283030 3fe11f4a16dc45f8 3ff88edb22e13ba6
arg axis int 1
out float64 3 : bfa757d02c6abe64 bfe56e059dc1c947 bffde66430f85fc2
case float64/3x4-axis-1
tol 0
in x float64 3,4 : 3fe5ff2997404b20 3fc2f48c22932b80 bfdb83013016c6e0 3ff0ab92dfd534de bff67d475ef65868 3fe738f6e73c7bf8 3ff3cf12d4b666aa 3fe0f81c7f857710 3ff8ed2faaea0660 bff75e8997283030 3fe11f4a16dc45f8 3ff88edb22e13ba6
arg axis int -1
out float64 3 : bfa757d02c6abe64 bfe56e059dc1c947 bffde66430f85fc2
case float64/3x4-axis-2
tol 0
in x float64 3,4 : 3fe5ff2997404b20 3fc2f48c22932b80 bfdb83013016c6e0 3ff0ab92dfd534de bff67d475ef65868 3fe738f6e73c7bf8 3ff3cf12d4b666aa 3fe0f81c7f857710 3ff8ed2faaea0660 bff75e8997283030 3fe11f4a16dc45f8 3ff88edb22e13ba6
arg axis int -2
out float64 4 : bff8157ab3006c69 bfc4177363b8f6e0 bfd2399b5a37e93f 3feb22f9069fabab
case float64/3x4-axes0+1
tol 0
in x float64 3,4 : 3fe5ff2997404b20 3fc2f48c22932b80 bfdb83013016c6e0 3ff0ab92dfd534de bff67d475ef65868 3fe738f6e73c7bf8 3ff3cf12d4b666aa 3fe0f81c7f857710 3ff8ed2faaea0660 bff75e8997283030 3fe11f4a16dc45f8 3ff88edb22e13ba6
arg axis ints 0,1
out float64 - : bfad3683a459582e
case float64/3x4-axes1+0
tol 0
in x float64 3,4 : 3fe5ff2997404b20 3fc2f48c22932b80 bfdb83013016c6e0 3ff0ab92dfd534de bff67d475ef65868 3fe738f6e73c7bf8 3ff3cf12d4b666aa 3fe0f81c7f857710 3ff8ed2faaea0660 bff75e8997283030 3fe11f4a16dc45f8 3ff88edb22e13ba6
arg axis ints 1,0
out float64 - : bfad3683a459582e
case float64/2x3x4-all
tol 0
in x float64 2,3,4 : 3ff32f8504141b96 bfe51bf7c782cae8 bfccd6868c1469b0 bffee46e752ed264 bffe99531297131a 3ffcdc6ead6bcf3c bfdc4b9ffbe94e30 bfed0e74fd33d0b4 bfe119951bc22060 3ffe8b30d1c05b1c 3feb87ecce778e3c 3fefa669dd0f2eb4 bfc3ca748e51edd0 3ffd58234517689e bfda3538c83ac5d0 3fe86741512b63d0 bf75e2888e264400 bffdcaa4a97dca94 3fea0de60e7d9d08 bfe1da8e90710f78 3fed55ed4bb81cd8 bff3d64164e9399c bfd7735415e9ce40 bfe5561c55084b34
arg axis none
out float64 - : bf081964e68f7197
case float64/2x3x4-axis0
tol 0
in x float64 2,3,4 : 3ff32f8504141b96 bfe51bf7c782cae8 bfccd6868c1469b0 bffee46e752ed264 bffe99531297131a 3ffcdc6ead6bcf3c bfdc4b9ffbe94e30 bfed0e74fd33d0b4 bfe119951bc22060 3ffe8b30d1c05b1c 3feb87ecce778e3c 3fefa669dd0f2eb4 bfc3ca748e51edd0 3ffd58234517689e bfda3538c83ac5d0 3fe86741512b63d0 bf75e2888e264400 bffdcaa4a97dca94 3fea0de60e7d9d08 bfe1da8e90710f78 3fed55ed4bb81cd8 bff3d64164e9399c bfd7735415e9ce40 bfe5561c55084b34
arg axis int 0
out float64 3,4 : bfc7bb31a757b66f bff35b7cba5df12b 3fb79e43cc85ccd5 bff78f0129c8c570 3f84ed3bf274763d c00ade884a65416c bfd709bc2209f12d 3fe0362216cf5300 bfdf5a33c650ad1e c002ef263e11ab90 bfd42ceb0713e46a bfe51a60bb4aee10
case float64/2x3x4-axis1
tol 0
in x float64 2,3,4 : 3ff32f8504141b96 bfe51bf7c782cae8 bfccd6868c1469b0 bffee46e752ed264 bffe99531297131a 3ffcdc6ead6bcf3c bfdc4b9ffbe94e30 bfed0e74fd33d0b4 bfe119951bc22060 3ffe8b30d1c05b1c 3feb87ecce778e3c 3fefa669dd0f2eb4 bfc3ca748e51edd0 3ffd58234517689e bfda3538c83ac5d0 3fe86741512b63d0 bf75e2888e264400 bffdcaa4a97dca94 3fea0de60e7d9d08 bfe1da8e90710f78 3fed55ed4bb81cd8 bff3d64164e9399c bfd7735415e9ce40 bfe5561c55084b34
arg axis int 1
out float64 2,4 : 3ff39b568785fc23 c0022c13f0c79a06 3fb5f032557de9c9 3ffbbe714b1c07a8 3f48d0efa80d02cf 4010ef6cad79c4a4 3fbf465502b86134 3fd22807cce73976
case float64/2x3x4-axis2
tol 0
in x float64 2,3,4 : 3ff32f8504141b96 bfe51bf7c782cae8 bfccd6868c1469b0 bffee46e752ed264 bffe99531297131a 3ffcdc6ead6bcf3c bfdc4b9ffbe94e30 bfed0e74fd33d0b4 bfe119951bc22060 3ffe8b30d1c05b1c 3feb87ecce778e3c 3fefa669dd0f2eb4 bfc3ca748e51edd0 3ffd58234517689e bfda3538c83ac5d0 3fe86741512b63d0 bf75e2888e264400 bffdcaa4a97dca94 3fea0de60e7d9d08 bfe1da8e90710f78 3fed55ed4bb81cd8 bff3d64164e9399c bfd7735415e9ce40 bfe5561c55084b34
arg axis int 2
out float64 2,3 : bfd60577e9d28cd7 bff628683d6aef11 bfebc7057a2dcd22 3fb6ab7db3f0b2b6 bf7282c748808a10 bfd1c57e428e2b80
case float64/2x3x4-axes0+2
tol 0
in x float64 2,3,4 : 3ff32f8504141b96 bfe51bf7c782cae8 bfccd6868c1469b0 bffee46e752ed264 bffe99531297131a 3ffcdc6ead6bcf3c bfdc4b9ffbe94e30 bfed0e74fd33d0b4 bfe119951bc22060 3ffe8b30d1c05b1c 3feb87ecce778e3c 3fefa669dd0f2eb4 bfc3ca748e51edd0 3ffd58234517689e bfda3538c83ac5d0 3fe86741512b63d0 bf75e2888e264400 bffdcaa4a97dca94 3fea0de60e7d9d08 bfe1da8e90710f78 3fed55ed4bb81cd8 bff3d64164e9399c bfd7735415e9ce40 bfe5561c55084b34
arg axis ints 0,2
out float64 3 : bf9f338c5575c42c 3f79a2918f03a535 3fceda537817e876
case float64/2x3x4-axes1+2
tol 0
in x float64 2,3,4 : 3ff32f8504141b96 bfe51bf7c782cae8 bfccd6868c1469b0 bffee46e752ed264 bffe99531297131a 3ffcdc6ead6bcf3c bfdc4b9ffbe94e30 bfed0e74fd33d0b4 bfe119951bc22060 3ffe8b30d1c05b1c 3feb87ecce778e3c 3fefa669dd0f2eb4 bfc3ca748e51edd0 3ffd58234517689e bfda3538c83ac5d0 3fe86741512b63d0 bf75e2888e264400 bffdcaa4a97dca94 3fea0de60e7d9d08 bfe1da8e90710f78 3fed55ed4bb81cd8 bff3d64164e9399c bfd7735415e9ce40 bfe5561c55084b34
arg axis ints 1,2
out float64 2 : bfda78f08865efc1 3f1d21988cbfe970
case float64/2x3x4-axes0+1
tol 0
in x float64 2,3,4 : 3ff32f8504141b96 bfe51bf7c782cae8 bfccd6868c1469b0 bffee46e752ed264 bffe99531297131a 3ffcdc6ead6bcf3c bfdc4b9ffbe94e30 bfed0e74fd33d0b4 bfe119951bc22060 3ffe8b30d1c05b1c 3feb87ecce778e3c 3fefa669dd0f2eb4 bfc3ca748e51edd0 3ffd58234517689e bfda3538c83ac5d0 3fe86741512b63d0 bf75e2888e264400 bffdcaa4a97dca94 3fea0de60e7d9d08 bfe1da8e90710f78 3fed55ed4bb81cd8 bff3d64164e9399c bfd7735415e9ce40 bfe5561c55084b34
arg axis ints 0,1
out float64 4 : 3f4e690ade764e9a c0233c01c931bd1e 3f8570e878d01beb 3fdf7ba91659f530
case float64/2x3x4-axes0+1+2
tol 0
in x float64 2,3,4 : 3ff32f8504141b96 bfe51bf7c782cae8 bfccd6868c1469b0 bffee46e752ed264 bffe99531297131a 3ffcdc6ead6bcf3c bfdc4b9ffbe94e30 bfed0e74fd33d0b4 bfe119951bc22060 3ffe8b30d1c05b1c 3feb87ecce778e3c 3fefa669dd0f2eb4 bfc3ca748e51edd0 3ffd58234517689e bfda3538c83ac5d0 3fe86741512b63d0 bf75e2888e264400 bffdcaa4a97dca94 3fea0de60e7d9d08 bfe1da8e90710f78 3fed55ed4bb81cd8 bff3d64164e9399c bfd7735415e9ce40 bfe5561c55084b34
arg axis ints 0,1,2
out float64 - : bf081964e68f7197
case float64/2x3x4-axes
tol 0
in x float64 2,3,4 : 3ff32f8504141b96 bfe51bf7c782cae8 bfccd6868c1469b0 bffee46e752ed264 bffe99531297131a 3ffcdc6ead6bcf3c bfdc4b9ffbe94e30 bfed0e74fd33d0b4 bfe119951bc22060 3ffe8b30d1c05b1c 3feb87ecce778e3c 3fefa669dd0f2eb4 bfc3ca748e51edd0 3ffd58234517689e bfda3538c83ac5d0 3fe86741512b63d0 bf75e2888e264400 bffdcaa4a97dca94 3fea0de60e7d9d08 bfe1da8e90710f78 3fed55ed4bb81cd8 bff3d64164e9399c bfd7735415e9ce40 bfe5561c55084b34
arg axis ints -
out float64 2,3,4 : 3ff32f8504141b96 bfe51bf7c782cae8 bfccd6868c1469b0 bffee46e752ed264 bffe99531297131a 3ffcdc6ead6bcf3c bfdc4b9ffbe94e30 bfed0e74fd33d0b4 bfe119951bc22060 3ffe8b30d1c05b1c 3feb87ecce778e3c 3fefa669dd0f2eb4 bfc3ca748e51edd0 3ffd58234517689e bfda3538c83ac5d0 3fe86741512b63d0 bf75e2888e264400 bffdcaa4a97dca94 3fea0de60e7d9d08 bfe1da8e90710f78 3fed55ed4bb81cd8 bff3d64164e9399c bfd7735415e9ce40 bfe5561c55084b34
case float64/2x3x4-axis1-keepdims
tol 0
in x float64 2,3,4 : 3ff32f8504141b96 bfe51bf7c782cae8 bfccd6868c1469b0 bffee46e752ed264 bffe99531297131a 3ffcdc6ead6bcf3c bfdc4b9ffbe94e30 bfed0e74fd33d0b4 bfe119951bc22060 3ffe8b30d1c05b1c 3feb87ecce778e3c 3fefa669dd0f2eb4 bfc3ca748e51edd0 3ffd58234517689e bfda3538c83ac5d0 3fe86741512b63d0 bf75e2888e264400 bffdcaa4a97dca94 3fea0de60e7d9d08 bfe1da8e90710f78 3fed55ed4bb81cd8 bff3d64164e9399c bfd7735415e9ce40 bfe5561c55084b34
arg axis int 1
arg keepdims bool 1
out float64 2,1,4 : 3ff39b568785fc23 c0022c13f0c79a06 3fb5f032557de9c9 3ffbbe714b1c07a8 3f48d0efa80d02cf 4010ef6cad79c4a4 3fbf465502b86134 3fd22807cce73976
case float64/2x3x4-all-keepdims
tol 0
in x float64 2,3,4 : 3ff32f8504141b96 bfe51bf7c782cae8 bfccd6868c1469b0 bffee46e752ed264 bffe99531297131a 3ffcdc6ead6bcf3c bfdc4b9ffbe94e30 bfed0e74fd33d0b4 bfe119951bc22060 3ffe8b30d1c05b1c 3feb87ecce778e3c 3fefa669dd0f2eb4 bfc3ca748e51edd0 3ffd58234517689e bfda3538c83ac5d0 3fe86741512b63d0 bf75e2888e264400 bffdcaa4a97dca94 3fea0de60e7d9d08 bfe1da8e90710f78 3fed55ed4bb81cd8 bff3d64164e9399c bfd7735415e9ce40 bfe5561c55084b34
arg keepdims bool 1
out float64 1,1,1 : bf081964e68f7197
case float64/2x3x4-axes-keepdims
tol 0
in x float64 2,3,4 : 3ff32f8504141b96 bfe51bf7c782cae8 bfccd6868c1469b0 bffee46e752ed264 bffe99531297131a 3ffcdc6ead6bcf3c bfdc4b9ffbe94e30 bfed0e74fd33d0b4 bfe119951bc22060 3ffe8b30d1c05b1c 3feb87ecce778e3c 3fefa669dd0f2eb4 bfc3ca748e51edd0 3ffd58234517689e bfda3538c83ac5d0 3fe86741512b63d0 bf75e2888e264400 bffdcaa4a97dca94 3fea0de60e7d9d08 bfe1da8e90710f78 3fed55ed4bb81cd8 bff3d64164e9399c bfd7735415e9ce40 bfe5561c55084b34
arg axis ints 0,2
arg keepdims bool 1
out float64 1,3,1 : bf9f338c5575c42c 3f79a2918f03a535 3fceda537817e876
case float64/3x1-all
tol 0
in x float64 3,1 : 3fb7561c4d7700e0 3ff8ce5c23ebb2c0 bfe37b7985227a08
arg axis none
out float64 - : bfb607010baab9a7
case float64/3x1-axis0
tol 0
in x float64 3,1 : 3fb7561c4d7700e0 3ff8ce5c23ebb2c0 bfe37b7985227a08
arg axis int 0
out float64 1 : bfb607010baab9a7
case float64/3x1-axis1
tol 0
in x float64 3,1 : 3fb7561c4d7700e0 3ff8ce5c23ebb2c0 bfe37b7985227a08
arg axis int 1
out float64 3 : 3fb7561c4d7700e0 3ff8ce5c23ebb2c0 bfe37b7985227a08
case float64/2x0x3-all
tol 0
in x float64 2,0,3 :
arg axis none
out float64 - : 3ff0000000000000
case float64/2x0x3-axis0
tol 0
in x float64 2,0,3 :
arg axis int 0
out float64 0,3 :
case float64/2x0x3-axis1
tol 0
in x float64 2,0,3 :
arg axis int 1
out float64 2,3 : 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000
case float64/2x0x3-axis2
tol 0
in x float64 2,0,3 :
arg axis int 2
out float64 2,0 :
case float64/2x0x3-axis1-keepdims
tol 0
in x float64 2,0,3 :
arg axis int 1
arg keepdims bool 1
out float64 2,1,3 : 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000
case float64/2x0x3-all-keepdims
tol 0
in x float64 2,0,3 :
arg keepdims bool 1
out float64 1,1,1 : 3ff0000000000000
case float64/2x0x3-axes-keepdims
tol 0
in x float64 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out float64 1,0,1 :
case float64/scalar-all
tol 0
in x float64 - : 3fda7e416f1eac48
arg axis none
out float64 - : 3fda7e416f1eac48
case float64/3x9x20-whole-all
tol 0
in x float64 3,9,20 : 3ff75376c66af9e8 bffa1a410b2ebf5c bfe018900157e4b4 3ff48027a9c59470 3fe424160db3ec50 3fc665211de61120 bff45496c824b8ec 3fe2c9106983bc84 3ff3ade8e2055198 3fc40cd1989e5c50 3ff8ea773ae28a36 3ff47bf4b763de88 bfe79931acbc6df8 bff2c2a842bc8512 bfe061d75647f810 3ff2cd649bb20c9a 3ffd9b27c736251a 3ff296d245af05ce 3fe6c8f5d61cd8a0 bffd8fecac533a5a bf8ff194d2cec600 bff9479bb70b86fc 3fff6d563cc3ede4 3ff1979dbb6fc8e4 bff31c4361122fce 3ff25c4f20f78b76 bffe027852604c04 3fea0afa45d4dd10 bfced73b87857410 bff1593debce5516 bff3e1d8146d7bce bfeb51231c388af0 3fa0f7147c1a7f00 3ffb2c256c958ace 3ffe2c8fe86ef66c 3fcc20edb4e591d0 bfe0d2db98b70958 bffee9f195d4046c 3ffbc9fd7fbb23e2 bffb35b7ef2fd4f6 bfebf12f50919c80 bff31f0eaae99d74 bfeac204c69079d0 bfd155597a456510 3fa1ee93371d2300 bfceb12e534f62e0 bfec936434ee33c4 bfff570dd99a4646 3ff442ead63102d2 bfc194b947641fc0 bfeab762fb514c30 3ffcedecdaf374a4 3ffa076e6ddb45f4 bfe90f8b78105ef4 3fe2034774ebf728 bff37b33187b17be 3ffb81b2e24eaa90 3fe368ef703e4a4c bff2a5298f942f1c 3fe33b568ffb94f8 bfc524b15c6da3d0 bfa143d527f11100 bfc48b2bb2dfaf40 bff55adf23f751d2 3ff9d8e6500f2c56 3fe409b2ce05bd40 bfe5cbcd6a368598 3ffedf81e0c90a0a bfee09be429e92b4 3ff04395474b679a 3ff1890f45cd4f08 bff5c2bac66bda76 bffbf6693729f202 bff6b93778b2c79e bfdcf4348e64ff90 bff3425291148956 bff46bf70b5c5bf8 bfff0681803d6b96 bffc9972a0c23fc0 bfe35c41288c7f34 bfd063d3b09f16d8 bfdaed146912bec0 bfe08c477f72d3d8 bff87ba4cf68454a 3fff0687d2c65468 bffa8913bc4011a8 bfde8a6e2bfa6a18 bffbff73cf5b3d0a 3f6188cbc9090c00 3ffdb61cce4717b6 bfc829ca8e7309e0 3fef6650715d9060 3ff037d16260444a bfff0f4935b52f66 bffb2307005d59c6 3ffcbd865efd4d02 3ff274a023653730 bff2aca0d17f8342 bfec3a1861e9cfdc 3fd745a6a2008370 3ff2a19d82c223ee bfefcfbcb8242930 3ffbcf456569935a bffc8ee4233f5b12 3ff06975f77ce6aa bff98513155bf01c 3fd43c2d8eb018b0 bfe463c673c9c9ac 3ff00990b3fd435a 3fbf1c971192ec00 bfe0ad70ea0318e8 bfeb023f39b44c64 bff345763a0237d6 3ff9733200dfdbbe bf8c702ff017a500 3fe22b522ccfe304 bfd64ec03fc61508 3ff80245971385aa bfa24417186ad640 bff6733f9739670e bff0695ca8d93d4e bfe09fcc8edec99c bff32b3372571002 3ffd9340816015c4 bff88135e4b7dab0 bfd13e0b27d7e870 3ff81e839aba79b6 bf8cf2b52b7f6300 bfdf13f84cdbeea8 bfe3b906a041d20c bfddd4150a9165b8 bfebb9a7519b6b9c bff9574f6e509c9c 3ffd23dfdfacf8a6 3ff1025cd9615cea 3ff4d517943824f8 bffbeb498a07cf00 bff7ce60e7e8af00 3ff9819fb690d558 3fe3539cc59885f4 bff87f4c127e2fb8 bf9b9ad6e9d68200 3fd4a3ed63002bf0 bff13e7a5306996a 3fda76d2c89bb888 bffef7ea7dbb877a 3fe4867a1a548948 3fce4336bebea460 3feb0194dc330ea4 3fff68b0e40fd846 3fd5fe835ba59598 bfb34cc2615a7d20 3fce4f1b7a728a10 3fe58d4bde6ed958 bff496ff45c486f8 3fe75cdbb5f44eb4 bfe98508347b1bfc 3ff974d0dfaaf68c 3ff24e36c8366fb4 bfdfe8f8f71345f0 3fdbc28e4b23e3a0 bff075194e3b7392 3ffd7de2e4d4a3d2 3fa7898ceea35cc0 3ffdf651f073f7f4 bff09a2580de6f66 3ff34616467a964c 3fea7081ab4617f0 3fcd6b45a7c11b10 bff29f6480e25a72 bfe5533352f4f228 3fe56b199a3a6484 bffdd34cdbb8f33a bfe999c10e5fedd8 bfeb0ff00d0729ec 3ffa0e9b603e3098 3fecc1bf4cb9713c bff0e9acd9ef3e94 bfeff3517b820f20 bfcc1c9e16972940 bff31919c2c8faca 3ff5cba2f533156c 3fdd0898bb434aa8 3ffa3eff5965277e bff4203f820eea08 bfee7741fa06095c bff5cf481a5fd5b6 bfeb822cb75181c4 3fe5c7254e45bec8 bff4fa2cac636b2c bfeb978c891a603c 3ff848de7ac40788 3fe7ae86e5bafd78 3fff7b9eb4fb625a bfc5f05926e15280 3fdb4b1a57bd33f8 3ff98656dc7ae62c 3fe4a5f4a890b374 bffbef1e42a86b78 3ff570d8a1ce733a 3f98b8024ae4bc80 3ff712b5f6196afe bfb58f99ff1ec480 3ffc56c61295fda2 3fdca44528cf8b30 bfe6c9946bdc3ef0 3fd7df0141f76730 bf7d12d6f5e36200 3fe30dd319e7ba74 bfe00cf3cd4472dc bff76845665d4406 bfad9ff51953b540 bfe0c70501f7b108 bff341dde243ca12 bff37d10805bbc86 3fead4367635c3f8 3fc486df1ce05010 3ffb8d1ab5e53b48 3ff58edd9729dd2a 3fb515984a6cf940 3ff2aeffa746a38a 3fe83db7e28df31c 3ff7741840ac0aa2 bffeecf258442c18 3fe80faed1a544e4 3ff0d29fb1e238ce bffd2650d458ea92 bff880c3c0d77774 3fe48ef1ec556250 3feafeba6cc2bb00 3fb6ea3516f65ba0 bfffb6df9d868c64 3ff7bea82cd62142 bff4af6fcfcda662 3ff050156fd711ae bff5887fd65155ce bfdeb0d33fe8af70 3fe40a2055e8523c bffdf04dc6b15a36 bffa8f7b94ba2062 3ff217f8a7a76166 3fe9f93c59abadf4 bfe0f8eb3a8ad2d4 bfe8e872804aff00 3ffc73cdff17ee54 3ff54cf3463a898e 3ff9923ba1ae1a54 bfe2698404776208 bffcc9adbd38b326 3ff335ae936d48f8 bfdc68a60f4ddf70 3fe2848f73c741d4 bfea3a261ea84c14 bfdf26948fa2b9c0 3fd12e16e1bccff0 3ff948b29416095a 3fedf96cefab0a58 3ff5290ed44ce5fc bffe6952775d758a 3ff9749abbd0731c bfff8181d1d0a27a 3ff9493a4f720fe2 3fcca4d6bb8111c0 bfe5658f1ad94998 bfd23f30730ec5a0 bff9f91e3797c51a bff4495f6f0072da bffe83b9d9bbbce2 3ff7f84a71193d14 3fa9bf0d68f43a40 3ffd674fce6fc514 bfe7b02735e6f004 bff13ee8c54c7674 bfeec45a78288538 3ff353f27cd4778c 3fe9bd68b611ad0c 3ff0d83c49301742 bfc3d45910b9cf20 bff53b51d1e35832 bff9d674aee35bec 3fe6b38be3508eb0 3ffd6822213a79a2 3fdab2deda8fc550 bfb989ddee6a2380 3fec3d74f4909bf8 3ffbb0da85a2de7c 3fe3b5c98ba04080 bfd752674ead6108 3fe101fbf463bbac 3ff095a18095091c bff0e0b7030f80d0 bff9df1fe81e666a bff1897e2b080c5a 3fe1cb66955c0610 3ff6408afb31b808 3fe727cd244f0620 bfeaac84336dc1b4 3ff1292b89118d0c bffaf7fe87dfabdc 3fc413fde6ca24e0 3fed85e649692fec 3ff0a2cdf5f06222 bff0beddd65eb854 3f927e02d8e97e00 bfe683c794dd854c 3ff0e059b5487404 3fca993293e0d8b0 3ff6abaf90197bf6 3fca1b3a2c99fe60 bfdf466e52d13598 bfd2e46ca49237e0 3ff747268c02eda6 3fe72cfd945ee154 bfbca27337f1f7a0 3fde0d82e017cd20 bfdfe13060227c18 bffddfabe04cad7c 3ff41f710e887068 3fe9fd8de4a944cc 3ff722bc39914f68 bffff4256d33dd1e bfddbb9946a89690 bffce0687d4d2672 bfe4e6e5670c9000 bff5416236f95e08 3fecf8b734e5d22c 3ffeba523e79335c 3ffed8a3520b06ae bffd87fcbf5a1dc0 3f7ca66cb6fce000 bfe05620e8fbb2d4 bfff425e26d13d16 bff16eeeb0bcf170 3fc5b3a62924b9c0 bfe1ce4fc7fec328 3ff36642dda8b6aa 3fe40d6b81611508 3ff975d82e7358c4 3ff57b3571fa5e60 bfddbddbdd0bd5c8 3fe1d37d79c114b8 bfdb9f41e519c450 3fea1ab6f01d6394 3fe4247b56dca23c bff3c060bf4097ee bfe924d94ebb02a0 bfbe3586d7d2ed80 bfedc5d4cc28e1f0 3ffad673ab0e8034 3ff821af9423b6d6 3fe9570a738adf38 bffc30b6f46b0aa2 3ffc86f850a83b4a bff5fce443fef1a6 3fd47ac712935650 3fe6e0aac26cf230 3ff7aad696703b4a bfdb15e586a98fb8 3ff41e34340e2082 3ff5d314d961d3b2 3fe85c934b8a9354 bfddce8f6ef25be8 bfd3064b987545e0 bffc06c840d1585e 3f91870c78995100 bff05e6c217bc4a4 3fc5f3d83482ae20 3ff159d41622fc58 bff6eec6b36e8d3a 3fe0e2d2af7eb448 3fd6ebe590a14908 bff639f0dae9a5c8 bffe0164466534aa 3ff60b6cf19bb378 3fcb4059030d39c0 bfaf73688c895ec0 bffb622cfcdb46ae 3ff45dd05865a638 3ff2312516893fc6 3ffd73e07369cdf2 3ff080eea9792400 bff60d1fb0a197cc 3fbb64502f15a6a0 3fec37ec8378bbd4 bff30078b8d3fc38 bfe238d406f6dd98 bff78606d336937e bff92487abac9918 3feaa7bcc6674ac0 bff44e462260e7ec bff68114b0b5df34 bff70cd4f8f0711c 3ff6a9874c83ecb6 3ff914ca0f03fb72 bfdf534c617348f0 bff8e36822e40978 3fc978784750a0f0 3ff0f417d0ba2d9c 3ffc9fe0906f0d4e 3fe7ffb2123149e0 3ffae5708e2fd4ae 3ffc5a6fdde52d94 bfdcb12c3cadd530 3fd9d2059bcf2700 bfc91eacc9a021e0 bfe61bbd499ff854 3ff6d83d2406d290 3ffdf5ccebcb9b14 3ffaf3cf6e062a28 3fd97fdcc4d586c8 bfdde7acfe416560 bff78e733bb5501c 3ff6d6f7d17b2dc2 3ff28935998045e0 3fd19ade063639b0 3fa0c314f3ce0080 3fcddb0a85a166a0 bfd3c5d011942a68 3fbfb7e96af1da60 3ff1352a29455cec bff1752fbda3567a 3fe033af596647e0 bfd871cc757d84e8 bffc1c4c0f09b950 bff95ccdf5830222 3fe036344e6c6888 bff53dc8d37f25b0 bff3f092969c43da 3ff30d9b14a2628a bfe2d51715b352dc bffe85c4c9ea2cbe bf8a16be6af29800 3fd9ea17aa345378 bfb1aeb64d2c7d80 3ffee758358a4c66 bfddc98bdfa71030 3fe2fc220faeb408 bfe3703234f237c4 bfe8e96f097f7db0 bff5698550b03fd0 bff6a648092e7470 bff059374b4bce2e 3ff78501a3dc9ade 3ffa03e426ccd72c bff9995de90ae076 3ff74adae030a7bc 3ffd3402801c19a6 bff3fc17ef7f0a36 3fe1b5d9861f5df0 bfff79f1a4f99370 3ff2b291307c3958 3ffb58ea027055d6 bffd085913fc73b0 3fe698204b41c2ac 3fcbeaef3c4e2ba0 bff7d849002ac658 bffd4a94c0f1e40e 3ff44a667026ee92 bff88dc02f7c12c2 3ffa1681813fb034 bfc0f527c0b57130 bffd979cb0170a7e 3fa6df7543ca4680 bfe0674f3f0fadb4 3fddd8f3987198b8 3ff810681173a23c 3ff2b2c1d2c423c0 3ffd266a1168f0da bff2d7edd8bc77be bfe900d2077eeb90 3fe224f40323be08 3ff1c8063c929ce6 bfb7935070407820 bffda047558b2022 3ff0c0f157749a1e 3ffc0bc914d259c2 3fd4dcc18ca2b0e8 bfd226f8f96414d8 3fdd56ece9cfe5a8 bff332f73d1dd254 bfec6de9fa8e1bb4 3fe6b8241a604f70 3ff45e163e80078c bfd23aa86268b778 3ffe7f9b9882089a 3fdf452670cc0110 bff4d0c3a583d03c 3fed323ac5f95ac8 bff1908d61751c32 3ff2fbc72bfff324 3fd4183163a8ea98 3fc97a9d75781620 bfff82776ab4d71c 3fd0721bf8cbcdb8 bfd82e04e78cc428 3fff729b28272dc4 3ffbcd7502ee2338 bfe86b3bfafe4fd0 3fd3153ba60d77e8 bffe4c66431e276a 3ff892bd31518554 bff07c973232f9d2 3fe00c8bebeeb2fc bff69b38de95d71e 3fec17dcb971c3ec bfe826e5bcd31164 3ff7a9a59d28ad3e 3fc6bae085e64190 3ffcfafc8169d6ba bff0d1ce81a59958 bff6019be6b56dc4 bff98332b9835240 3fee4ce7fef91c5c bfbdde8338d34fa0 3ff926f791449e76 bff153975c57d8c6 bfede2b7e84dd3fc 3ff3129c4f9b59ba 3ff93d8b867db034 3fe5d2980feba578 3f69d7638c647400 3fe57689555e7ae4 3fd967db189a8430 3fdc248df6f94bf0 bfe32c0eb779a618 3fd07abe6c9eee20 bfebe333bf2b88e0 3ff28e47146d1674 3ffca620a47298c4 3fef04da7cd44600 bfda5597cf6467b0 3fc6f42353f63da0 bfeb348a56379654 bfe2e85d76274850 3ffcd13dd985bfae 3fea18b735674cac bfecfc895144a2a4 bfe9744164fe4ae8 3fc3602d3a866430 bfb50036cc5aa020
arg view str whole
arg axis none
out float64 - : b038ef7f4ca54eb3
case float64/3x9x20-whole-axis0
tol 0
in x float64 3,9,20 : 3ff75376c66af9e8 bffa1a410b2ebf5c bfe018900157e4b4 3ff48027a9c59470 3fe424160db3ec50 3fc665211de61120 bff45496c824b8ec 3fe2c9106983bc84 3ff3ade8e2055198 3fc40cd1989e5c50 3ff8ea773ae28a36 3ff47bf4b763de88 bfe79931acbc6df8 bff2c2a842bc8512 bfe061d75647f810 3ff2cd649bb20c9a 3ffd9b27c736251a 3ff296d245af05ce 3fe6c8f5d61cd8a0 bffd8fecac533a5a bf8ff194d2cec600 bff9479bb70b86fc 3fff6d563cc3ede4 3ff1979dbb6fc8e4 bff31c4361122fce 3ff25c4f20f78b76 bffe027852604c04 3fea0afa45d4dd10 bfced73b87857410 bff1593debce5516 bff3e1d8146d7bce bfeb51231c388af0 3fa0f7147c1a7f00 3ffb2c256c958ace 3ffe2c8fe86ef66c 3fcc20edb4e591d0 bfe0d2db98b70958 bffee9f195d4046c 3ffbc9fd7fbb23e2 bffb35b7ef2fd4f6 bfebf12f50919c80 bff31f0eaae99d74 bfeac204c69079d0 bfd155597a456510 3fa1ee93371d2300 bfceb12e534f62e0 bfec936434ee33c4 bfff570dd99a4646 3ff442ead63102d2 bfc194b947641fc0 bfeab762fb514c30 3ffcedecdaf374a4 3ffa076e6ddb45f4 bfe90f8b78105ef4 3fe2034774ebf728 bff37b33187b17be 3ffb81b2e24eaa90 3fe368ef703e4a4c bff2a5298f942f1c 3fe33b568ffb94f8 bfc524b15c6da3d0 bfa143d527f11100 bfc48b2bb2dfaf40 bff55adf23f751d2 3ff9d8e6500f2c56 3fe409b2ce05bd40 bfe5cbcd6a368598 3ffedf81e0c90a0a bfee09be429e92b4 3ff04395474b679a 3ff1890f45cd4f08 bff5c2bac66bda76 bffbf6693729f202 bff6b93778b2c79e bfdcf4348e64ff90 bff3425291148956 bff46bf70b5c5bf8 bfff0681803d6b96 bffc9972a0c23fc0 bfe35c41288c7f34 bfd063d3b09f16d8 bfdaed146912bec0 bfe08c477f72d3d8 bff87ba4cf68454a 3fff0687d2c65468 bffa8913bc4011a8 bfde8a6e2bfa6a18 bffbff73cf5b3d0a 3f6188cbc9090c00 3ffdb61cce4717b6 bfc829ca8e7309e0 3fef6650715d9060 3ff037d16260444a bfff0f4935b52f66 bffb2307005d59c6 3ffcbd865efd4d02 3ff274a023653730 bff2aca0d17f8342 bfec3a1861e9cfdc 3fd745a6a2008370 3ff2a19d82c223ee bfefcfbcb8242930 3ffbcf456569935a bffc8ee4233f5b12 3ff06975f77ce6aa bff98513155bf01c 3fd43c2d8eb018b0 bfe463c673c9c9ac 3ff00990b3fd435a 3fbf1c971192ec00 bfe0ad70ea0318e8 bfeb023f39b44c64 bff345763a0237d6 3ff9733200dfdbbe bf8c702ff017a500 3fe22b522ccfe304 bfd64ec03fc61508 3ff80245971385aa bfa24417186ad640 bff6733f9739670e bff0695ca8d93d4e bfe09fcc8edec99c bff32b3372571002 3ffd9340816015c4 bff88135e4b7dab0 bfd13e0b27d7e870 3ff81e839aba79b6 bf8cf2b52b7f6300 bfdf13f84cdbeea8 bfe3b906a041d20c bfddd4150a9165b8 bfebb9a7519b6b9c bff9574f6e509c9c 3ffd23dfdfacf8a6 3ff1025cd9615cea 3ff4d517943824f8 bffbeb498a07cf00 bff7ce60e7e8af00 3ff9819fb690d558 3fe3539cc59885f4 bff87f4c127e2fb8 bf9b9ad6e9d68200 3fd4a3ed63002bf0 bff13e7a5306996a 3fda76d2c89bb888 bffef7ea7dbb877a 3fe4867a1a548948 3fce4336bebea460 3feb0194dc330ea4 3fff68b0e40fd846 3fd5fe835ba59598 bfb34cc2615a7d20 3fce4f1b7a728a10 3fe58d4bde6ed958 bff496ff45c486f8 3fe75cdbb5f44eb4 bfe98508347b1bfc 3ff974d0dfaaf68c 3ff24e36c8366fb4 bfdfe8f8f71345f0 3fdbc28e4b23e3a0 bff075194e3b7392 3ffd7de2e4d4a3d2 3fa7898ceea35cc0 3ffdf651f073f7f4 bff09a2580de6f66 3ff34616467a964c 3fea7081ab4617f0 3fcd6b45a7c11b10 bff29f6480e25a72 bfe5533352f4f228 3fe56b199a3a6484 bffdd34cdbb8f33a bfe999c10e5fedd8 bfeb0ff00d0729ec 3ffa0e9b603e3098 3fecc1bf4cb9713c bff0e9acd9ef3e94 bfeff3517b820f20 bfcc1c9e16972940 bff31919c2c8faca 3ff5cba2f533156c 3fdd0898bb434aa8 3ffa3eff5965277e bff4203f820eea08 bfee7741fa06095c bff5cf481a5fd5b6 bfeb822cb75181c4 3fe5c7254e45bec8 bff4fa2cac636b2c bfeb978c891a603c 3ff848de7ac40788 3fe7ae86e5bafd78 3fff7b9eb4fb625a bfc5f05926e15280 3fdb4b1a57bd33f8 3ff98656dc7ae62c 3fe4a5f4a890b374 bffbef1e42a86b78 3ff570d8a1ce733a 3f98b8024ae4bc80 3ff712b5f6196afe bfb58f99ff1ec480 3ffc56c61295fda2 3fdca44528cf8b30 bfe6c9946bdc3ef0 3fd7df0141f76730 bf7d12d6f5e36200 3fe30dd319e7ba74 bfe00cf3cd4472dc bff76845665d4406 bfad9ff51953b540 bfe0c70501f7b108 bff341dde243ca12 bff37d10805bbc86 3fead4367635c3f8 3fc486df1ce05010 3ffb8d1ab5e53b48 3ff58edd9729dd2a 3fb515984a6cf940 3ff2aeffa746a38a 3fe83db7e28df31c 3ff7741840ac0aa2 bffeecf258442c18 3fe80faed1a544e4 3ff0d29fb1e238ce bffd2650d458ea92 bff880c3c0d77774 3fe48ef1ec556250 3feafeba6cc2bb00 3fb6ea3516f65ba0 bfffb6df9d868c64 3ff7bea82cd62142 bff4af6fcfcda662 3ff050156fd711ae bff5887fd65155ce bfdeb0d33fe8af70 3fe40a2055e8523c bffdf04dc6b15a36 bffa8f7b94ba2062 3ff217f8a7a76166 3fe9f93c59abadf4 bfe0f8eb3a8ad2d4 bfe8e872804aff00 3ffc73cdff17ee54 3ff54cf3463a898e 3ff9923ba1ae1a54 bfe2698404776208 bffcc9adbd38b326 3ff335ae936d48f8 bfdc68a60f4ddf70 3fe2848f73c741d4 bfea3a261ea84c14 bfdf26948fa2b9c0 3fd12e16e1bccff0 3ff948b29416095a 3fedf96cefab0a58 3ff5290ed44ce5fc bffe6952775d758a 3ff9749abbd0731c bfff8181d1d0a27a 3ff9493a4f720fe2 3fcca4d6bb8111c0 bfe5658f1ad94998 bfd23f30730ec5a0 bff9f91e3797c51a bff4495f6f0072da bffe83b9d9bbbce2 3ff7f84a71193d14 3fa9bf0d68f43a40 3ffd674fce6fc514 bfe7b02735e6f004 bff13ee8c54c7674 bfeec45a78288538 3ff353f27cd4778c 3fe9bd68b611ad0c 3ff0d83c49301742 bfc3d45910b9cf20 bff53b51d1e35832 bff9d674aee35bec 3fe6b38be3508eb0 3ffd6822213a79a2 3fdab2deda8fc550 bfb989ddee6a2380 3fec3d74f4909bf8 3ffbb0da85a2de7c 3fe3b5c98ba04080 bfd752674ead6108 3fe101fbf463bbac 3ff095a18095091c bff0e0b7030f80d0 bff9df1fe81e666a bff1897e2b080c5a 3fe1cb66955c0610 3ff6408afb31b808 3fe727cd244f0620 bfeaac84336dc1b4 3ff1292b89118d0c bffaf7fe87dfabdc 3fc413fde6ca24e0 3fed85e649692fec 3ff0a2cdf5f06222 bff0beddd65eb854 3f927e02d8e97e00 bfe683c794dd854c 3ff0e059b5487404 3fca993293e0d8b0 3ff6abaf90197bf6 3fca1b3a2c99fe60 bfdf466e52d13598 bfd2e46ca49237e0 3ff747268c02eda6 3fe72cfd945ee154 bfbca27337f1f7a0 3fde0d82e017cd20 bfdfe13060227c18 bffddfabe04cad7c 3ff41f710e887068 3fe9fd8de4a944cc 3ff722bc39914f68 bffff4256d33dd1e bfddbb9946a89690 bffce0687d4d2672 bfe4e6e5670c9000 bff5416236f95e08 3fecf8b734e5d22c 3ffeba523e79335c 3ffed8a3520b06ae bffd87fcbf5a1dc0 3f7ca66cb6fce000 bfe05620e8fbb2d4 bfff425e26d13d16 bff16eeeb0bcf170 3fc5b3a62924b9c0 bfe1ce4fc7fec328 3ff36642dda8b6aa 3fe40d6b81611508 3ff975d82e7358c4 3ff57b3571fa5e60 bfddbddbdd0bd5c8 3fe1d37d79c114b8 bfdb9f41e519c450 3fea1ab6f01d6394 3fe4247b56dca23c bff3c060bf4097ee bfe924d94ebb02a0 bfbe3586d7d2ed80 bfedc5d4cc28e1f0 3ffad673ab0e8034 3ff821af9423b6d6 3fe9570a738adf38 bffc30b6f46b0aa2 3ffc86f850a83b4a bff5fce443fef1a6 3fd47ac712935650 3fe6e0aac26cf230 3ff7aad696703b4a bfdb15e586a98fb8 3ff41e34340e2082 3ff5d314d961d3b2 3fe85c934b8a9354 bfddce8f6ef25be8 bfd3064b987545e0 bffc06c840d1585e 3f91870c78995100 bff05e6c217bc4a4 3fc5f3d83482ae20 3ff159d41622fc58 bff6eec6b36e8d3a 3fe0e2d2af7eb448 3fd6ebe590a14908 bff639f0dae9a5c8 bffe0164466534aa 3ff60b6cf19bb378 3fcb4059030d39c0 bfaf73688c895ec0 bffb622cfcdb46ae 3ff45dd05865a638 3ff2312516893fc6 3ffd73e07369cdf2 3ff080eea9792400 bff60d1fb0a197cc 3fbb64502f15a6a0 3fec37ec8378bbd4 bff30078b8d3fc38 bfe238d406f6dd98 bff78606d336937e bff92487abac9918 3feaa7bcc6674ac0 bff44e462260e7ec bff68114b0b5df34 bff70cd4f8f0711c 3ff6a9874c83ecb6 3ff914ca0f03fb72 bfdf534c617348f0 bff8e36822e40978 3fc978784750a0f0 3ff0f417d0ba2d9c 3ffc9fe0906f0d4e 3fe7ffb2123149e0 3ffae5708e2fd4ae 3ffc5a6fdde52d94 bfdcb12c3cadd530 3fd9d2059bcf2700 bfc91eacc9a021e0 bfe61bbd499ff854 3ff6d83d2406d290 3ffdf5ccebcb9b14 3ffaf3cf6e062a28 3fd97fdcc4d586c8 bfdde7acfe416560 bff78e733bb5501c 3ff6d6f7d17b2dc2 3ff28935998045e0 3fd19ade063639b0 3fa0c314f3ce0080 3fcddb0a85a166a0 bfd3c5d011942a68 3fbfb7e96af1da60 3ff1352a29455cec bff1752fbda3567a 3fe033af596647e0 bfd871cc757d84e8 bffc1c4c0f09b950 bff95ccdf5830222 3fe036344e6c6888 bff53dc8d37f25b0 bff3f092969c43da 3ff30d9b14a2628a bfe2d51715b352dc bffe85c4c9ea2cbe bf8a16be6af29800 3fd9ea17aa345378 bfb1aeb64d2c7d80 3ffee758358a4c66 bfddc98bdfa71030 3fe2fc220faeb408 bfe3703234f237c4 bfe8e96f097f7db0 bff5698550b03fd0 bff6a648092e7470 bff059374b4bce2e 3ff78501a3dc9ade 3ffa03e426ccd72c bff9995de90ae076 3ff74adae030a7bc 3ffd3402801c19a6 bff3fc17ef7f0a36 3fe1b5d9861f5df0 bfff79f1a4f99370 3ff2b291307c3958 3ffb58ea027055d6 bffd085913fc73b0 3fe698204b41c2ac 3fcbeaef3c4e2ba0 bff7d849002ac658 bffd4a94c0f1e40e 3ff44a667026ee92 bff88dc02f7c12c2 3ffa1681813fb034 bfc0f527c0b57130 bffd979cb0170a7e 3fa6df7543ca4680 bfe0674f3f0fadb4 3fddd8f3987198b8 3ff810681173a23c 3ff2b2c1d2c423c0 3ffd266a1168f0da bff2d7edd8bc77be bfe900d2077eeb90 3fe224f40323be08 3ff1c8063c929ce6 bfb7935070407820 bffda047558b2022 3ff0c0f157749a1e 3ffc0bc914d259c2 3fd4dcc18ca2b0e8 bfd226f8f96414d8 3fdd56ece9cfe5a8 bff332f73d1dd254 bfec6de9fa8e1bb4 3fe6b8241a604f70 3ff45e163e80078c bfd23aa86268b778 3ffe7f9b9882089a 3fdf452670cc0110 bff4d0c3a583d03c 3fed323ac5f95ac8 bff1908d61751c32 3ff2fbc72bfff324 3fd4183163a8ea98 3fc97a9d75781620 bfff82776ab4d71c 3fd0721bf8cbcdb8 bfd82e04e78cc428 3fff729b28272dc4 3ffbcd7502ee2338 bfe86b3bfafe4fd0 3fd3153ba60d77e8 bffe4c66431e276a 3ff892bd31518554 bff07c973232f9d2 3fe00c8bebeeb2fc bff69b38de95d71e 3fec17dcb971c3ec bfe826e5bcd31164 3ff7a9a59d28ad3e 3fc6bae085e64190 3ffcfafc8169d6ba bff0d1ce81a59958 bff6019be6b56dc4 bff98332b9835240 3fee4ce7fef91c5c bfbdde8338d34fa0 3ff926f791449e76 bff153975c57d8c6 bfede2b7e84dd3fc 3ff3129c4f9b59ba 3ff93d8b867db034 3fe5d2980feba578 3f69d7638c647400 3fe57689555e7ae4 3fd967db189a8430 3fdc248df6f94bf0 bfe32c0eb779a618 3fd07abe6c9eee20 bfebe333bf2b88e0 3ff28e47146d1674 3ffca620a47298c4 3fef04da7cd44600 bfda5597cf6467b0 3fc6f42353f63da0 bfeb348a56379654 bfe2e85d76274850 3ffcd13dd985bfae 3fea18b735674cac bfecfc895144a2a4 bfe9744164fe4ae8 3fc3602d3a866430 bfb50036cc5aa020
arg view str whole
arg axis int 0
out float64 9,20 : bff5325413bdbc6f 3ff08f6900207fbe 3fb15d50766aaa52 c00d73f9d3fb3285 bf8bc0e5c54d08fa 3fc5d018baa2d440 3fd302e08efa6489 bfe1831bc75bf2f5 bff332317afd57cd bfbbbe2ef2e280ab bfdec7030e6e931c c00598430e5e2b67 3ff060259a912f46 c0096e1f00d39047 3f932128c8feea9c bf9f85f136206876 c014355887c0ac2d 3fee8954f396b211 bff69d63eed5475f c0123b0c24559515 bf3973b60883022e 40091f0b5b9e6628 bf92202a1ec1d9c8 3ffb7a197951741a 3fe4505e1f92d5bf 3fddc7e6fae9f0ca 3ff074da5634726e 3f829742f3a0e92f bfbe97d5b84413af bfe6163f4f5c1246 c004749b777c9259 bfb237629ba28346 bf99326215f5bd3d c009a217e7dd96fe 3ff1fd35d8b6fe1c bfd257902b09bc5d bf912df6b149d6e2 c00c33c112930e40 4010bf13f299b6bb bfbae414dc315a54 bffb6cb7a580ff17 bff9ab2ce3452152 3fe1958b0df71274 3fcb087352277cfa bf752b296836905b 3fc64b8e851da58c 40029541334560f6 401677c9cea90587 3ff5ed647ff7d050 bfa7a30069f0e971 3fa1e0f8b6ffaad8 40151b1fc2d3515b 400b9213b4af8961 3ff2c46b187ebef6 3fc4350929a28de8 3fab779180b729a8 bfc89d050e84f7a6 bfbe0ae84a804fb5 3fd14a6593c65c29 bff12ae34a9020c2 3fca16a30151f214 bf8c6177113aeeb6 bfa0a594729050bd bffd3421465d1dfa c01236ffa1474cb6 3fdb0778d615ba95 3ff71f76bf7a58dc 3ff623467c268a8d 400016f4d9209d98 bfe6fbbbeac9eeb0 3fedb289eebb55b4 3f848860f6ca7188 3fe28f43c5f90958 bfa8724ba2250fa8 bfce063430661668 3fec546647fa648a bfe6b29701d9b33e 3ff8ecb44ecc32ae c00528c2a75bddee 3ff49c4262b6dd58 bfe6d7e1ec605752 3fe5bd79665cc277 bfc5c61d6cdef014 3ffa9e1a0c6b87bf 3fec4e0b2c054b30 400f5aa9500c824e 3ff1ab56887c2e88 c010ac73b68f8e65 3f5d139999b9b3ce bfc783851f8bf8a0 bfd9f22952b3f6e0 bff3dd3916ed73b1 3fffb830c445fc42 3ff515d8679f760f bfdc9965b8ec034d c00139f1d074aec6 c001c903ca457228 3fcd59aa5b315169 bffcbd98fb0ebcb3 bfeea34bb6125504 bfbc04556d13d04d 400b08ae9410ba84 3fa095acf51e7ec0 bfb75dd5a1efaaa7 3fdb04c5f63d0676 c0109b503092a0dd 3fcd2188242c74fd 3fdb12d347f50989 bfe413bc7530edd8 bfb9327886f7226b 3fd3f342e40d2eb0 3ff84471b8402023 bfbf1fa0bf8d8109 bffa346448e20f32 bf94b4f4fbeaf4f7 3fe70bb8c4059b82 3fb83eddea6af8f8 bfdd36f062637108 3f9c3a7b1fee8dd5 3fd0e70f92dd3ed2 3feae749b6eef968 bfd88b3e3377129a 3ff989cee74b84fc bf8378dc5c0b16be 40006ea3cc955dfe bfc1c59edf511d68 bfda14e839bae2e3 bf92b6293f93ec28 3fbbd565d6342f8a 3fd6ded05ffbbbf7 3fa61de6edb451d7 bfd00ef05b0b0b44 400212628fea051b bfaacd49ae4d3975 bfc8240a44e1f767 bff46554ae503931 4016a5296f1a3540 3ff6d8e60c5fc7c6 3fd8b53e60891d26 bffa75bc687fee64 4012c8d6c1857f69 bf8a6de1ea5cf421 bfd2aec99f1998b0 bfefd41879663aae bfdedd4dea06eba0 3ff5294c9753ee6e 3ffd25fff747590f 3fb4b8882a2ac2cd c00692267badebc2 bf8d8fb3df3bafaf 3fcee301f40297f7 bfce0fd3259fe85e bfcf452c43d6d87e bf8b4921dbcac821 3ff202a8fce45b37 bfeeaccd80c6929a 3fdddeb28c1e9285 400824c1b1c7f4d7 400362983de5ec9c 3fc439bb1f00737d 3f48f9d7149b01a9 3fd30e6c500961d5 3fe319b9574b3134 3f8a0f40f8c5a6d6 3ff628ffeddb678c 3fcadf3d7c1360a7 3fbfb6a822ee8849 bfec87560677f944 3fe616dd528695af bffb39dc0c727bf5 3fcbcb383d645572 bfcb11981731a15d 40069acbe5152535 bfe4c9969241c881 bfdf31a2e3b5fb1a 3fee626079e7512a bff3440792fc8d65 bfd6c62a6221c6c7 bfc853246b95ee05 3f992a4988d2057e
case float64/3x9x20-whole-axis2
tol 0
in x float64 3,9,20 : 3ff75376c66af9e8 bffa1a410b2ebf5c bfe018900157e4b4 3ff48027a9c59470 3fe424160db3ec50 3fc665211de61120 bff45496c824b8ec 3fe2c9106983bc84 3ff3ade8e2055198 3fc40cd1989e5c50 3ff8ea773ae28a36 3ff47bf4b763de88 bfe79931acbc6df8 bff2c2a842bc8512 bfe061d75647f810 3ff2cd649bb20c9a 3ffd9b27c736251a 3ff296d245af05ce 3fe6c8f5d61cd8a0 bffd8fecac533a5a bf8ff194d2cec600 bff9479bb70b86fc 3fff6d563cc3ede4 3ff1979dbb6fc8e4 bff31c4361122fce 3ff25c4f20f78b76 bffe027852604c04 3fea0afa45d4dd10 bfced73b87857410 bff1593debce5516 bff3e1d8146d7bce bfeb51231c388af0 3fa0f7147c1a7f00 3ffb2c256c958ace 3ffe2c8fe86ef66c 3fcc20edb4e591d0 bfe0d2db98b70958 bffee9f195d4046c 3ffbc9fd7fbb23e2 bffb35b7ef2fd4f6 bfebf12f50919c80 bff31f0eaae99d74 bfeac204c69079d0 bfd155597a456510 3fa1ee93371d2300 bfceb12e534f62e0 bfec936434ee33c4 bfff570dd99a4646 3ff442ead63102d2 bfc194b947641fc0 bfeab762fb514c30 3ffcedecdaf374a4 3ffa076e6ddb45f4 bfe90f8b78105ef4 3fe2034774ebf728 bff37b33187b17be 3ffb81b2e24eaa90 3fe368ef703e4a4c bff2a5298f942f1c 3fe33b568ffb94f8 bfc524b15c6da3d0 bfa143d527f11100 bfc48b2bb2dfaf40 bff55adf23f751d2 3ff9d8e6500f2c56 3fe409b2ce05bd40 bfe5cbcd6a368598 3ffedf81e0c90a0a bfee09be429e92b4 3ff04395474b679a 3ff1890f45cd4f08 bff5c2bac66bda76 bffbf6693729f202 bff6b93778b2c79e bfdcf4348e64ff90 bff3425291148956 bff46bf70b5c5bf8 bfff0681803d6b96 bffc9972a0c23fc0 bfe35c41288c7f34 bfd063d3b09f16d8 bfdaed146912bec0 bfe08c477f72d3d8 bff87ba4cf68454a 3fff0687d2c65468 bffa8913bc4011a8 bfde8a6e2bfa6a18 bffbff73cf5b3d0a 3f6188cbc9090c00 3ffdb61cce4717b6 bfc829ca8e7309e0 3fef6650715d9060 3ff037d16260444a bfff0f4935b52f66 bffb2307005d59c6 3ffcbd865efd4d02 3ff274a023653730 bff2aca0d17f8342 bfec3a1861e9cfdc 3fd745a6a2008370 3ff2a19d82c223ee bfefcfbcb8242930 3ffbcf456569935a bffc8ee4233f5b12 3ff06975f77ce6aa bff98513155bf01c 3fd43c2d8eb018b0 bfe463c673c9c9ac 3ff00990b3fd435a 3fbf1c971192ec00 bfe0ad70ea0318e8 bfeb023f39b44c64 bff345763a0237d6 3ff9733200dfdbbe bf8c702ff017a500 3fe22b522ccfe304 bfd64ec03fc61508 3ff80245971385aa bfa24417186ad640 bff6733f9739670e bff0695ca8d93d4e bfe09fcc8edec99c bff32b3372571002 3ffd9340816015c4 bff88135e4b7dab0 bfd13e0b27d7e870 3ff81e839aba79b6 bf8cf2b52b7f6300 bfdf13f84cdbeea8 bfe3b906a041d20c bfddd4150a9165b8 bfebb9a7519b6b9c bff9574f6e509c9c 3ffd23dfdfacf8a6 3ff1025cd9615cea 3ff4d517943824f8 bffbeb498a07cf00 bff7ce60e7e8af00 3ff9819fb690d558 3fe3539cc59885f4 bff87f4c127e2fb8 bf9b9ad6e9d68200 3fd4a3ed63002bf0 bff13e7a5306996a 3fda76d2c89bb888 bffef7ea7dbb877a 3fe4867a1a548948 3fce4336bebea460 3feb0194dc330ea4 3fff68b0e40fd846 3fd5fe835ba59598 bfb34cc2615a7d20 3fce4f1b7a728a10 3fe58d4bde6ed958 bff496ff45c486f8 3fe75cdbb5f44eb4 bfe98508347b1bfc 3ff974d0dfaaf68c 3ff24e36c8366fb4 bfdfe8f8f71345f0 3fdbc28e4b23e3a0 bff075194e3b7392 3ffd7de2e4d4a3d2 3fa7898ceea35cc0 3ffdf651f073f7f4 bff09a2580de6f66 3ff34616467a964c 3fea7081ab4617f0 3fcd6b45a7c11b10 bff29f6480e25a72 bfe5533352f4f228 3fe56b199a3a6484 bffdd34cdbb8f33a bfe999c10e5fedd8 bfeb0ff00d0729ec 3ffa0e9b603e3098 3fecc1bf4cb9713c bff0e9acd9ef3e94 bfeff3517b820f20 bfcc1c9e16972940 bff31919c2c8faca 3ff5cba2f533156c 3fdd0898bb434aa8 3ffa3eff5965277e bff4203f820eea08 bfee7741fa06095c bff5cf481a5fd5b6 bfeb822cb75181c4 3fe5c7254e45bec8 bff4fa2cac636b2c bfeb978c891a603c 3ff848de7ac40788 3fe7ae86e5bafd78 3fff7b9eb4fb625a bfc5f05926e15280 3fdb4b1a57bd33f8 3ff98656dc7ae62c 3fe4a5f4a890b374 bffbef1e42a86b78 3ff570d8a1ce733a 3f98b8024ae4bc80 3ff712b5f6196afe bfb58f99ff1ec480 3ffc56c61295fda2 3fdca44528cf8b30 bfe6c9946bdc3ef0 3fd7df0141f76730 bf7d12d6f5e36200 3fe30dd319e7ba74 bfe00cf3cd4472dc bff76845665d4406 bfad9ff51953b540 bfe0c70501f7b108 bff341dde243ca12 bff37d10805bbc86 3fead4367635c3f8 3fc486df1ce05010 3ffb8d1ab5e53b48 3ff58edd9729dd2a 3fb515984a6cf940 3ff2aeffa746a38a 3fe83db7e28df31c 3ff7741840ac0aa2 bffeecf258442c18 3fe80faed1a544e4 3ff0d29fb1e238ce bffd2650d458ea92 bff880c3c0d77774 3fe48ef1ec556250 3feafeba6cc2bb00 3fb6ea3516f65ba0 bfffb6df9d868c64 3ff7bea82cd62142 bff4af6fcfcda662 3ff050156fd711ae bff5887fd65155ce bfdeb0d33fe8af70 3fe40a2055e8523c bffdf04dc6b15a36 bffa8f7b94ba2062 3ff217f8a7a76166 3fe9f93c59abadf4 bfe0f8eb3a8ad2d4 bfe8e872804aff00 3ffc73cdff17ee54 3ff54cf3463a898e 3ff9923ba1ae1a54 bfe2698404776208 bffcc9adbd38b326 3ff335ae936d48f8 bfdc68a60f4ddf70 3fe2848f73c741d4 bfea3a261ea84c14 bfdf26948fa2b9c0 3fd12e16e1bccff0 3ff948b29416095a 3fedf96cefab0a58 3ff5290ed44ce5fc bffe6952775d758a 3ff9749abbd0731c bfff8181d1d0a27a 3ff9493a4f720fe2 3fcca4d6bb8111c0 bfe5658f1ad94998 bfd23f30730ec5a0 bff9f91e3797c51a bff4495f6f0072da bffe83b9d9bbbce2 3ff7f84a71193d14 3fa9bf0d68f43a40 3ffd674fce6fc514 bfe7b02735e6f004 bff13ee8c54c7674 bfeec45a78288538 3ff353f27cd4778c 3fe9bd68b611ad0c 3ff0d83c49301742 bfc3d45910b9cf20 bff53b51d1e35832 bff9d674aee35bec 3fe6b38be3508eb0 3ffd6822213a79a2 3fdab2deda8fc550 bfb989ddee6a2380 3fec3d74f4909bf8 3ffbb0da85a2de7c 3fe3b5c98ba04080 bfd752674ead6108 3fe101fbf463bbac 3ff095a18095091c bff0e0b7030f80d0 bff9df1fe81e666a bff1897e2b080c5a 3fe1cb66955c0610 3ff6408afb31b808 3fe727cd244f0620 bfeaac84336dc1b4 3ff1292b89118d0c bffaf7fe87dfabdc 3fc413fde6ca24e0 3fed85e649692fec 3ff0a2cdf5f06222 bff0beddd65eb854 3f927e02d8e97e00 bfe683c794dd854c 3ff0e059b5487404 3fca993293e0d8b0 3ff6abaf90197bf6 3fca1b3a2c99fe60 bfdf466e52d13598 bfd2e46ca49237e0 3ff747268c02eda6 3fe72cfd945ee154 bfbca27337f1f7a0 3fde0d82e017cd20 bfdfe13060227c18 bffddfabe04cad7c 3ff41f710e887068 3fe9fd8de4a944cc 3ff722bc39914f68 bffff4256d33dd1e bfddbb9946a89690 bffce0687d4d2672 bfe4e6e5670c9000 bff5416236f95e08 3fecf8b734e5d22c 3ffeba523e79335c 3ffed8a3520b06ae bffd87fcbf5a1dc0 3f7ca66cb6fce000 bfe05620e8fbb2d4 bfff425e26d13d16 bff16eeeb0bcf170 3fc5b3a62924b9c0 bfe1ce4fc7fec328 3ff36642dda8b6aa 3fe40d6b81611508 3ff975d82e7358c4 3ff57b3571fa5e60 bfddbddbdd0bd5c8 3fe1d37d79c114b8 bfdb9f41e519c450 3fea1ab6f01d6394 3fe4247b56dca23c bff3c060bf4097ee bfe924d94ebb02a0 bfbe3586d7d2ed80 bfedc5d4cc28e1f0 3ffad673ab0e8034 3ff821af9423b6d6 3fe9570a738adf38 bffc30b6f46b0aa2 3ffc86f850a83b4a bff5fce443fef1a6 3fd47ac712935650 3fe6e0aac26cf230 3ff7aad696703b4a bfdb15e586a98fb8 3ff41e34340e2082 3ff5d314d961d3b2 3fe85c934b8a9354 bfddce8f6ef25be8 bfd3064b987545e0 bffc06c840d1585e 3f91870c78995100 bff05e6c217bc4a4 3fc5f3d83482ae20 3ff159d41622fc58 bff6eec6b36e8d3a 3fe0e2d2af7eb448 3fd6ebe590a14908 bff639f0dae9a5c8 bffe0164466534aa 3ff60b6cf19bb378 3fcb4059030d39c0 bfaf73688c895ec0 bffb622cfcdb46ae 3ff45dd05865a638 3ff2312516893fc6 3ffd73e07369cdf2 3ff080eea9792400 bff60d1fb0a197cc 3fbb64502f15a6a0 3fec37ec8378bbd4 bff30078b8d3fc38 bfe238d406f6dd98 bff78606d336937e bff92487abac9918 3feaa7bcc6674ac0 bff44e462260e7ec bff68114b0b5df34 bff70cd4f8f0711c 3ff6a9874c83ecb6 3ff914ca0f03fb72 bfdf534c617348f0 bff8e36822e40978 3fc978784750a0f0 3ff0f417d0ba2d9c 3ffc9fe0906f0d4e 3fe7ffb2123149e0 3ffae5708e2fd4ae 3ffc5a6fdde52d94 bfdcb12c3cadd530 3fd9d2059bcf2700 bfc91eacc9a021e0 bfe61bbd499ff854 3ff6d83d2406d290 3ffdf5ccebcb9b14 3ffaf3cf6e062a28 3fd97fdcc4d586c8 bfdde7acfe416560 bff78e733bb5501c 3ff6d6f7d17b2dc2 3ff28935998045e0 3fd19ade063639b0 3fa0c314f3ce0080 3fcddb0a85a166a0 bfd3c5d011942a68 3fbfb7e96af1da60 3ff1352a29455cec bff1752fbda3567a 3fe033af596647e0 bfd871cc757d84e8 bffc1c4c0f09b950 bff95ccdf5830222 3fe036344e6c6888 bff53dc8d37f25b0 bff3f092969c43da 3ff30d9b14a2628a bfe2d51715b352dc bffe85c4c9ea2cbe bf8a16be6af29800 3fd9ea17aa345378 bfb1aeb64d2c7d80 3ffee758358a4c66 bfddc98bdfa71030 3fe2fc220faeb408 bfe3703234f237c4 bfe8e96f097f7db0 bff5698550b03fd0 bff6a648092e7470 bff059374b4bce2e 3ff78501a3dc9ade 3ffa03e426ccd72c bff9995de90ae076 3ff74adae030a7bc 3ffd3402801c19a6 bff3fc17ef7f0a36 3fe1b5d9861f5df0 bfff79f1a4f99370 3ff2b291307c3958 3ffb58ea027055d6 bffd085913fc73b0 3fe698204b41c2ac 3fcbeaef3c4e2ba0 bff7d849002ac658 bffd4a94c0f1e40e 3ff44a667026ee92 bff88dc02f7c12c2 3ffa1681813fb034 bfc0f527c0b57130 bffd979cb0170a7e 3fa6df7543ca4680 bfe0674f3f0fadb4 3fddd8f3987198b8 3ff810681173a23c 3ff2b2c1d2c423c0 3ffd266a1168f0da bff2d7edd8bc77be bfe900d2077eeb90 3fe224f40323be08 3ff1c8063c929ce6 bfb7935070407820 bffda047558b2022 3ff0c0f157749a1e 3ffc0bc914d259c2 3fd4dcc18ca2b0e8 bfd226f8f96414d8 3fdd56ece9cfe5a8 bff332f73d1dd254 bfec6de9fa8e1bb4 3fe6b8241a604f70 3ff45e163e80078c bfd23aa86268b778 3ffe7f9b9882089a 3fdf452670cc0110 bff4d0c3a583d03c 3fed323ac5f95ac8 bff1908d61751c32 3ff2fbc72bfff324 3fd4183163a8ea98 3fc97a9d75781620 bfff82776ab4d71c 3fd0721bf8cbcdb8 bfd82e04e78cc428 3fff729b28272dc4 3ffbcd7502ee2338 bfe86b3bfafe4fd0 3fd3153ba60d77e8 bffe4c66431e276a 3ff892bd31518554 bff07c973232f9d2 3fe00c8bebeeb2fc bff69b38de95d71e 3fec17dcb971c3ec bfe826e5bcd31164 3ff7a9a59d28ad3e 3fc6bae085e64190 3ffcfafc8169d6ba bff0d1ce81a59958 bff6019be6b56dc4 bff98332b9835240 3fee4ce7fef91c5c bfbdde8338d34fa0 3ff926f791449e76 bff153975c57d8c6 bfede2b7e84dd3fc 3ff3129c4f9b59ba 3ff93d8b867db034 3fe5d2980feba578 3f69d7638c647400 3fe57689555e7ae4 3fd967db189a8430 3fdc248df6f94bf0 bfe32c0eb779a618 3fd07abe6c9eee20 bfebe333bf2b88e0 3ff28e47146d1674 3ffca620a47298c4 3fef04da7cd44600 bfda5597cf6467b0 3fc6f42353f63da0 bfeb348a56379654 bfe2e85d76274850 3ffcd13dd985bfae 3fea18b735674cac bfecfc895144a2a4 bfe9744164fe4ae8 3fc3602d3a866430 bfb50036cc5aa020
arg view str whole
arg axis int 2
out float64 3,9 : bfb2372e095c5c8e bf61b01d03c557b6 3f430bd6710084b6 bf80b73544da6ed3 3f3c98ac36a71357 befa4d1fae122934 bf89a0e5adbd2a03 3ee0ff59f7a6e5c1 3f6e9367e2ca4bc4 bfe04392e70850f4 be22c9d710360630 bff4e309ac11fd54 3fd29249af6343cd 3f933f1eacf14b3e bf64c2e450deea53 bee2955ae5a5b787 bf73eb1781113e04 3f9c994f399cd942 bf0246d2b4f00009 3fcb7aa27fedc2b9 3eeb0b882d1e120c 3f14c209fb0b9105 c05824e434a89e8d bf1446937d255fa9 3f77b7a393fc36ca bfc77e9a508b0c36 3e6a23796ab95a23
case float64/3x9x20-transposed-all
tol 0
in x float64 3,9,20 : 3ff75376c66af9e8 bffa1a410b2ebf5c bfe018900157e4b4 3ff48027a9c59470 3fe424160db3ec50 3fc665211de61120 bff45496c824b8ec 3fe2c9106983bc84 3ff3ade8e2055198 3fc40cd1989e5c50 3ff8ea773ae28a36 3ff47bf4b763de88 bfe79931acbc6df8 bff2c2a842bc8512 bfe061d75647f810 3ff2cd649bb20c9a 3ffd9b27c736251a 3ff296d245af05ce 3fe6c8f5d61cd8a0 bffd8fecac533a5a bf8ff194d2cec600 bff9479bb70b86fc 3fff6d563cc3ede4 3ff1979dbb6fc8e4 bff31c4361122fce 3ff25c4f20f78b76 bffe027852604c04 3fea0afa45d4dd10 bfced73b87857410 bff1593debce5516 bff3e1d8146d7bce bfeb51231c388af0 3fa0f7147c1a7f00 3ffb2c256c958ace 3ffe2c8fe86ef66c 3fcc20edb4e591d0 bfe0d2db98b70958 bffee9f195d4046c 3ffbc9fd7fbb23e2 bffb35b7ef2fd4f6 bfebf12f50919c80 bff31f0eaae99d74 bfeac204c69079d0 bfd155597a456510 3fa1ee93371d2300 bfceb12e534f62e0 bfec936434ee33c4 bfff570dd99a4646 3ff442ead63102d2 bfc194b947641fc0 bfeab762fb514c30 3ffcedecdaf374a4 3ffa076e6ddb45f4 bfe90f8b78105ef4 3fe2034774ebf728 bff37b33187b17be 3ffb81b2e24eaa90 3fe368ef703e4a4c bff2a5298f942f1c 3fe33b568ffb94f8 bfc524b15c6da3d0 bfa143d527f11100 bfc48b2bb2dfaf40 bff55adf23f751d2 3ff9d8e6500f2c56 3fe409b2ce05bd40 bfe5cbcd6a368598 3ffedf81e0c90a0a bfee09be429e92b4 3ff04395474b679a 3ff1890f45cd4f08 bff5c2bac66bda76 bffbf6693729f202 bff6b93778b2c79e bfdcf4348e64ff90 bff3425291148956 bff46bf70b5c5bf8 bfff0681803d6b96 bffc9972a0c23fc0 bfe35c41288c7f34 bfd063d3b09f16d8 bfdaed146912bec0 bfe08c477f72d3d8 bff87ba4cf68454a 3fff0687d2c65468 bffa8913bc4011a8 bfde8a6e2bfa6a18 bffbff73cf5b3d0a 3f6188cbc9090c00 3ffdb61cce4717b6 bfc829ca8e7309e0 3fef6650715d9060 3ff037d16260444a bfff0f4935b52f66 bffb2307005d59c6 3ffcbd865efd4d02 3ff274a023653730 bff2aca0d17f8342 bfec3a1861e9cfdc 3fd745a6a2008370 3ff2a19d82c223ee bfefcfbcb8242930 3ffbcf456569935a bffc8ee4233f5b12 3ff06975f77ce6aa bff98513155bf01c 3fd43c2d8eb018b0 bfe463c673c9c9ac 3ff00990b3fd435a 3fbf1c971192ec00 bfe0ad70ea0318e8 bfeb023f39b44c64 bff345763a0237d6 3ff9733200dfdbbe bf8c702ff017a500 3fe22b522ccfe304 bfd64ec03fc61508 3ff80245971385aa bfa24417186ad640 bff6733f9739670e bff0695ca8d93d4e bfe09fcc8edec99c bff32b3372571002 3ffd9340816015c4 bff88135e4b7dab0 bfd13e0b27d7e870 3ff81e839aba79b6 bf8cf2b52b7f6300 bfdf13f84cdbeea8 bfe3b906a041d20c bfddd4150a9165b8 bfebb9a7519b6b9c bff9574f6e509c9c 3ffd23dfdfacf8a6 3ff1025cd9615cea 3ff4d517943824f8 bffbeb498a07cf00 bff7ce60e7e8af00 3ff9819fb690d558 3fe3539cc59885f4 bff87f4c127e2fb8 bf9b9ad6e9d68200 3fd4a3ed63002bf0 bff13e7a5306996a 3fda76d2c89bb888 bffef7ea7dbb877a 3fe4867a1a548948 3fce4336bebea460 3feb0194dc330ea4 3fff68b0e40fd846 3fd5fe835ba59598 bfb34cc2615a7d20 3fce4f1b7a728a10 3fe58d4bde6ed958 bff496ff45c486f8 3fe75cdbb5f44eb4 bfe98508347b1bfc 3ff974d0dfaaf68c 3ff24e36c8366fb4 bfdfe8f8f71345f0 3fdbc28e4b23e3a0 bff075194e3b7392 3ffd7de2e4d4a3d2 3fa7898ceea35cc0 3ffdf651f073f7f4 bff09a2580de6f66 3ff34616467a964c 3fea7081ab4617f0 3fcd6b45a7c11b10 bff29f6480e25a72 bfe5533352f4f228 3fe56b199a3a6484 bffdd34cdbb8f33a bfe999c10e5fedd8 bfeb0ff00d0729ec 3ffa0e9b603e3098 3fecc1bf4cb9713c bff0e9acd9ef3e94 bfeff3517b820f20 bfcc1c9e16972940 bff31919c2c8faca 3ff5cba2f533156c 3fdd0898bb434aa8 3ffa3eff5965277e bff4203f820eea08 bfee7741fa06095c bff5cf481a5fd5b6 bfeb822cb75181c4 3fe5c7254e45bec8 bff4fa2cac636b2c bfeb978c891a603c 3ff848de7ac40788 3fe7ae86e5bafd78 3fff7b9eb4fb625a bfc5f05926e15280 3fdb4b1a57bd33f8 3ff98656dc7ae62c 3fe4a5f4a890b374 bffbef1e42a86b78 3ff570d8a1ce733a 3f98b8024ae4bc80 3ff712b5f6196afe bfb58f99ff1ec480 3ffc56c61295fda2 3fdca44528cf8b30 bfe6c9946bdc3ef0 3fd7df0141f76730 bf7d12d6f5e36200 3fe30dd319e7ba74 bfe00cf3cd4472dc bff76845665d4406 bfad9ff51953b540 bfe0c70501f7b108 bff341dde243ca12 bff37d10805bbc86 3fead4367635c3f8 3fc486df1ce05010 3ffb8d1ab5e53b48 3ff58edd9729dd2a 3fb515984a6cf940 3ff2aeffa746a38a 3fe83db7e28df31c 3ff7741840ac0aa2 bffeecf258442c18 3fe80faed1a544e4 3ff0d29fb1e238ce bffd2650d458ea92 bff880c3c0d77774 3fe48ef1ec556250 3feafeba6cc2bb00 3fb6ea3516f65ba0 bfffb6df9d868c64 3ff7bea82cd62142 bff4af6fcfcda662 3ff050156fd711ae bff5887fd65155ce bfdeb0d33fe8af70 3fe40a2055e8523c bffdf04dc6b15a36 bffa8f7b94ba2062 3ff217f8a7a76166 3fe9f93c59abadf4 bfe0f8eb3a8ad2d4 bfe8e872804aff00 3ffc73cdff17ee54 3ff54cf3463a898e 3ff9923ba1ae1a54 bfe2698404776208 bffcc9adbd38b326 3ff335ae936d48f8 bfdc68a60f4ddf70 3fe2848f73c741d4 bfea3a261ea84c14 bfdf26948fa2b9c0 3fd12e16e1bccff0 3ff948b29416095a 3fedf96cefab0a58 3ff5290ed44ce5fc bffe6952775d758a 3ff9749abbd0731c bfff8181d1d0a27a 3ff9493a4f720fe2 3fcca4d6bb8111c0 bfe5658f1ad94998 bfd23f30730ec5a0 bff9f91e3797c51a bff4495f6f0072da bffe83b9d9bbbce2 3ff7f84a71193d14 3fa9bf0d68f43a40 3ffd674fce6fc514 bfe7b02735e6f004 bff13ee8c54c7674 bfeec45a78288538 3ff353f27cd4778c 3fe9bd68b611ad0c 3ff0d83c49301742 bfc3d45910b9cf20 bff53b51d1e35832 bff9d674aee35bec 3fe6b38be3508eb0 3ffd6822213a79a2 3fdab2deda8fc550 bfb989ddee6a2380 3fec3d74f4909bf8 3ffbb0da85a2de7c 3fe3b5c98ba04080 bfd752674ead6108 3fe101fbf463bbac 3ff095a18095091c bff0e0b7030f80d0 bff9df1fe81e666a bff1897e2b080c5a 3fe1cb66955c0610 3ff6408afb31b808 3fe727cd244f0620 bfeaac84336dc1b4 3ff1292b89118d0c bffaf7fe87dfabdc 3fc413fde6ca24e0 3fed85e649692fec 3ff0a2cdf5f06222 bff0beddd65eb854 3f927e02d8e97e00 bfe683c794dd854c 3ff0e059b5487404 3fca993293e0d8b0 3ff6abaf90197bf6 3fca1b3a2c99fe60 bfdf466e52d13598 bfd2e46ca49237e0 3ff747268c02eda6 3fe72cfd945ee154 bfbca27337f1f7a0 3fde0d82e017cd20 bfdfe13060227c18 bffddfabe04cad7c 3ff41f710e887068 3fe9fd8de4a944cc 3ff722bc39914f68 bffff4256d33dd1e bfddbb9946a89690 bffce0687d4d2672 bfe4e6e5670c9000 bff5416236f95e08 3fecf8b734e5d22c 3ffeba523e79335c 3ffed8a3520b06ae bffd87fcbf5a1dc0 3f7ca66cb6fce000 bfe05620e8fbb2d4 bfff425e26d13d16 bff16eeeb0bcf170 3fc5b3a62924b9c0 bfe1ce4fc7fec328 3ff36642dda8b6aa 3fe40d6b81611508 3ff975d82e7358c4 3ff57b3571fa5e60 bfddbddbdd0bd5c8 3fe1d37d79c114b8 bfdb9f41e519c450 3fea1ab6f01d6394 3fe4247b56dca23c bff3c060bf4097ee bfe924d94ebb02a0 bfbe3586d7d2ed80 bfedc5d4cc28e1f0 3ffad673ab0e8034 3ff821af9423b6d6 3fe9570a738adf38 bffc30b6f46b0aa2 3ffc86f850a83b4a bff5fce443fef1a6 3fd47ac712935650 3fe6e0aac26cf230 3ff7aad696703b4a bfdb15e586a98fb8 3ff41e34340e2082 3ff5d314d961d3b2 3fe85c934b8a9354 bfddce8f6ef25be8 bfd3064b987545e0 bffc06c840d1585e 3f91870c78995100 bff05e6c217bc4a4 3fc5f3d83482ae20 3ff159d41622fc58 bff6eec6b36e8d3a 3fe0e2d2af7eb448 3fd6ebe590a14908 bff639f0dae9a5c8 bffe0164466534aa 3ff60b6cf19bb378 3fcb4059030d39c0 bfaf73688c895ec0 bffb622cfcdb46ae 3ff45dd05865a638 3ff2312516893fc6 3ffd73e07369cdf2 3ff080eea9792400 bff60d1fb0a197cc 3fbb64502f15a6a0 3fec37ec8378bbd4 bff30078b8d3fc38 bfe238d406f6dd98 bff78606d336937e bff92487abac9918 3feaa7bcc6674ac0 bff44e462260e7ec bff68114b0b5df34 bff70cd4f8f0711c 3ff6a9874c83ecb6 3ff914ca0f03fb72 bfdf534c617348f0 bff8e36822e40978 3fc978784750a0f0 3ff0f417d0ba2d9c 3ffc9fe0906f0d4e 3fe7ffb2123149e0 3ffae5708e2fd4ae 3ffc5a6fdde52d94 bfdcb12c3cadd530 3fd9d2059bcf2700 bfc91eacc9a021e0 bfe61bbd499ff854 3ff6d83d2406d290 3ffdf5ccebcb9b14 3ffaf3cf6e062a28 3fd97fdcc4d586c8 bfdde7acfe416560 bff78e733bb5501c 3ff6d6f7d17b2dc2 3ff28935998045e0 3fd19ade063639b0 3fa0c314f3ce0080 3fcddb0a85a166a0 bfd3c5d011942a68 3fbfb7e96af1da60 3ff1352a29455cec bff1752fbda3567a 3fe033af596647e0 bfd871cc757d84e8 bffc1c4c0f09b950 bff95ccdf5830222 3fe036344e6c6888 bff53dc8d37f25b0 bff3f092969c43da 3ff30d9b14a2628a bfe2d51715b352dc bffe85c4c9ea2cbe bf8a16be6af29800 3fd9ea17aa345378 bfb1aeb64d2c7d80 3ffee758358a4c66 bfddc98bdfa71030 3fe2fc220faeb408 bfe3703234f237c4 bfe8e96f097f7db0 bff5698550b03fd0 bff6a648092e7470 bff059374b4bce2e 3ff78501a3dc9ade 3ffa03e426ccd72c bff9995de90ae076 3ff74adae030a7bc 3ffd3402801c19a6 bff3fc17ef7f0a36 3fe1b5d9861f5df0 bfff79f1a4f99370 3ff2b291307c3958 3ffb58ea027055d6 bffd085913fc73b0 3fe698204b41c2ac 3fcbeaef3c4e2ba0 bff7d849002ac658 bffd4a94c0f1e40e 3ff44a667026ee92 bff88dc02f7c12c2 3ffa1681813fb034 bfc0f527c0b57130 bffd979cb0170a7e 3fa6df7543ca4680 bfe0674f3f0fadb4 3fddd8f3987198b8 3ff810681173a23c 3ff2b2c1d2c423c0 3ffd266a1168f0da bff2d7edd8bc77be bfe900d2077eeb90 3fe224f40323be08 3ff1c8063c929ce6 bfb7935070407820 bffda047558b2022 3ff0c0f157749a1e 3ffc0bc914d259c2 3fd4dcc18ca2b0e8 bfd226f8f96414d8 3fdd56ece9cfe5a8 bff332f73d1dd254 bfec6de9fa8e1bb4 3fe6b8241a604f70 3ff45e163e80078c bfd23aa86268b778 3ffe7f9b9882089a 3fdf452670cc0110 bff4d0c3a583d03c 3fed323ac5f95ac8 bff1908d61751c32 3ff2fbc72bfff324 3fd4183163a8ea98 3fc97a9d75781620 bfff82776ab4d71c 3fd0721bf8cbcdb8 bfd82e04e78cc428 3fff729b28272dc4 3ffbcd7502ee2338 bfe86b3bfafe4fd0 3fd3153ba60d77e8 bffe4c66431e276a 3ff892bd31518554 bff07c973232f9d2 3fe00c8bebeeb2fc bff69b38de95d71e 3fec17dcb971c3ec bfe826e5bcd31164 3ff7a9a59d28ad3e 3fc6bae085e64190 3ffcfafc8169d6ba bff0d1ce81a59958 bff6019be6b56dc4 bff98332b9835240 3fee4ce7fef91c5c bfbdde8338d34fa0 3ff926f791449e76 bff153975c57d8c6 bfede2b7e84dd3fc 3ff3129c4f9b59ba 3ff93d8b867db034 3fe5d2980feba578 3f69d7638c647400 3fe57689555e7ae4 3fd967db189a8430 3fdc248df6f94bf0 bfe32c0eb779a618 3fd07abe6c9eee20 bfebe333bf2b88e0 3ff28e47146d1674 3ffca620a47298c4 3fef04da7cd44600 bfda5597cf6467b0 3fc6f42353f63da0 bfeb348a56379654 bfe2e85d76274850 3ffcd13dd985bfae 3fea18b735674cac bfecfc895144a2a4 bfe9744164fe4ae8 3fc3602d3a866430 bfb50036cc5aa020
arg view str transposed
arg axis none
out float64 - : b038ef7f4ca54eb3
case float64/3x9x20-transposed-axis0
tol 0
in x float64 3,9,20 : 3ff75376c66af9e8 bffa1a410b2ebf5c bfe018900157e4b4 3ff48027a9c59470 3fe424160db3ec50 3fc665211de61120 bff45496c824b8ec 3fe2c9106983bc84 3ff3ade8e2055198 3fc40cd1989e5c50 3ff8ea773ae28a36 3ff47bf4b763de88 bfe79931acbc6df8 bff2c2a842bc8512 bfe061d75647f810 3ff2cd649bb20c9a 3ffd9b27c736251a 3ff296d245af05ce 3fe6c8f5d61cd8a0 bffd8fecac533a5a bf8ff194d2cec600 bff9479bb70b86fc 3fff6d563cc3ede4 3ff1979dbb6fc8e4 bff31c4361122fce 3ff25c4f20f78b76 bffe027852604c04 3fea0afa45d4dd10 bfced73b87857410 bff1593debce5516 bff3e1d8146d7bce bfeb51231c388af0 3fa0f7147c1a7f00 3ffb2c256c958ace 3ffe2c8fe86ef66c 3fcc20edb4e591d0 bfe0d2db98b70958 bffee9f195d4046c 3ffbc9fd7fbb23e2 bffb35b7ef2fd4f6 bfebf12f50919c80 bff31f0eaae99d74 bfeac204c69079d0 bfd155597a456510 3fa1ee93371d2300 bfceb12e534f62e0 bfec936434ee33c4 bfff570dd99a4646 3ff442ead63102d2 bfc194b947641fc0 bfeab762fb514c30 3ffcedecdaf374a4 3ffa076e6ddb45f4 bfe90f8b78105ef4 3fe2034774ebf728 bff37b33187b17be 3ffb81b2e24eaa90 3fe368ef703e4a4c bff2a5298f942f1c 3fe33b568ffb94f8 bfc524b15c6da3d0 bfa143d527f11100 bfc48b2bb2dfaf40 bff55adf23f751d2 3ff9d8e6500f2c56 3fe409b2ce05bd40 bfe5cbcd6a368598 3ffedf81e0c90a0a bfee09be429e92b4 3ff04395474b679a 3ff1890f45cd4f08 bff5c2bac66bda76 bffbf6693729f202 bff6b93778b2c79e bfdcf4348e64ff90 bff3425291148956 bff46bf70b5c5bf8 bfff0681803d6b96 bffc9972a0c23fc0 bfe35c41288c7f34 bfd063d3b09f16d8 bfdaed146912bec0 bfe08c477f72d3d8 bff87ba4cf68454a 3fff0687d2c65468 bffa8913bc4011a8 bfde8a6e2bfa6a18 bffbff73cf5b3d0a 3f6188cbc9090c00 3ffdb61cce4717b6 bfc829ca8e7309e0 3fef6650715d9060 3ff037d16260444a bfff0f4935b52f66 bffb2307005d59c6 3ffcbd865efd4d02 3ff274a023653730 bff2aca0d17f8342 bfec3a1861e9cfdc 3fd745a6a2008370 3ff2a19d82c223ee bfefcfbcb8242930 3ffbcf456569935a bffc8ee4233f5b12 3ff06975f77ce6aa bff98513155bf01c 3fd43c2d8eb018b0 bfe463c673c9c9ac 3ff00990b3fd435a 3fbf1c971192ec00 bfe0ad70ea0318e8 bfeb023f39b44c64 bff345763a0237d6 3ff9733200dfdbbe bf8c702ff017a500 3fe22b522ccfe304 bfd64ec03fc61508 3ff80245971385aa bfa24417186ad640 bff6733f9739670e bff0695ca8d93d4e bfe09fcc8edec99c bff32b3372571002 3ffd9340816015c4 bff88135e4b7dab0 bfd13e0b27d7e870 3ff81e839aba79b6 bf8cf2b52b7f6300 bfdf13f84cdbeea8 bfe3b906a041d20c bfddd4150a9165b8 bfebb9a7519b6b9c bff9574f6e509c9c 3ffd23dfdfacf8a6 3ff1025cd9615cea 3ff4d517943824f8 bffbeb498a07cf00 bff7ce60e7e8af00 3ff9819fb690d558 3fe3539cc59885f4 bff87f4c127e2fb8 bf9b9ad6e9d68200 3fd4a3ed63002bf0 bff13e7a5306996a 3fda76d2c89bb888 bffef7ea7dbb877a 3fe4867a1a548948 3fce4336bebea460 3feb0194dc330ea4 3fff68b0e40fd846 3fd5fe835ba59598 bfb34cc2615a7d20 3fce4f1b7a728a10 3fe58d4bde6ed958 bff496ff45c486f8 3fe75cdbb5f44eb4 bfe98508347b1bfc 3ff974d0dfaaf68c 3ff24e36c8366fb4 bfdfe8f8f71345f0 3fdbc28e4b23e3a0 bff075194e3b7392 3ffd7de2e4d4a3d2 3fa7898ceea35cc0 3ffdf651f073f7f4 bff09a2580de6f66 3ff34616467a964c 3fea7081ab4617f0 3fcd6b45a7c11b10 bff29f6480e25a72 bfe5533352f4f228 3fe56b199a3a6484 bffdd34cdbb8f33a bfe999c10e5fedd8 bfeb0ff00d0729ec 3ffa0e9b603e3098 3fecc1bf4cb9713c bff0e9acd9ef3e94 bfeff3517b820f20 bfcc1c9e16972940 bff31919c2c8faca 3ff5cba2f533156c 3fdd0898bb434aa8 3ffa3eff5965277e bff4203f820eea08 bfee7741fa06095c bff5cf481a5fd5b6 bfeb822cb75181c4 3fe5c7254e45bec8 bff4fa2cac636b2c bfeb978c891a603c 3ff848de7ac40788 3fe7ae86e5bafd78 3fff7b9eb4fb625a bfc5f05926e15280 3fdb4b1a57bd33f8 3ff98656dc7ae62c 3fe4a5f4a890b374 bffbef1e42a86b78 3ff570d8a1ce733a 3f98b8024ae4bc80 3ff712b5f6196afe bfb58f99ff1ec480 3ffc56c61295fda2 3fdca44528cf8b30 bfe6c9946bdc3ef0 3fd7df0141f76730 bf7d12d6f5e36200 3fe30dd319e7ba74 bfe00cf3cd4472dc bff76845665d4406 bfad9ff51953b540 bfe0c70501f7b108 bff341dde243ca12 bff37d10805bbc86 3fead4367635c3f8 3fc486df1ce05010 3ffb8d1ab5e53b48 3ff58edd9729dd2a 3fb515984a6cf940 3ff2aeffa746a38a 3fe83db7e28df31c 3ff7741840ac0aa2 bffeecf258442c18 3fe80faed1a544e4 3ff0d29fb1e238ce bffd2650d458ea92 bff880c3c0d77774 3fe48ef1ec556250 3feafeba6cc2bb00 3fb6ea3516f65ba0 bfffb6df9d868c64 3ff7bea82cd62142 bff4af6fcfcda662 3ff050156fd711ae bff5887fd65155ce bfdeb0d33fe8af70 3fe40a2055e8523c bffdf04dc6b15a36 bffa8f7b94ba2062 3ff217f8a7a76166 3fe9f93c59abadf4 bfe0f8eb3a8ad2d4 bfe8e872804aff00 3ffc73cdff17ee54 3ff54cf3463a898e 3ff9923ba1ae1a54 bfe2698404776208 bffcc9adbd38b326 3ff335ae936d48f8 bfdc68a60f4ddf70 3fe2848f73c741d4 bfea3a261ea84c14 bfdf26948fa2b9c0 3fd12e16e1bccff0 3ff948b29416095a 3fedf96cefab0a58 3ff5290ed44ce5fc bffe6952775d758a 3ff9749abbd0731c bfff8181d1d0a27a 3ff9493a4f720fe2 3fcca4d6bb8111c0 bfe5658f1ad94998 bfd23f30730ec5a0 bff9f91e3797c51a bff4495f6f0072da bffe83b9d9bbbce2 3ff7f84a71193d14 3fa9bf0d68f43a40 3ffd674fce6fc514 bfe7b02735e6f004 bff13ee8c54c7674 bfeec45a78288538 3ff353f27cd4778c 3fe9bd68b611ad0c 3ff0d83c49301742 bfc3d45910b9cf20 bff53b51d1e35832 bff9d674aee35bec 3fe6b38be3508eb0 3ffd6822213a79a2 3fdab2deda8fc550 bfb989ddee6a2380 3fec3d74f4909bf8 3ffbb0da85a2de7c 3fe3b5c98ba04080 bfd752674ead6108 3fe101fbf463bbac 3ff095a18095091c bff0e0b7030f80d0 bff9df1fe81e666a bff1897e2b080c5a 3fe1cb66955c0610 3ff6408afb31b808 3fe727cd244f0620 bfeaac84336dc1b4 3ff1292b89118d0c bffaf7fe87dfabdc 3fc413fde6ca24e0 3fed85e649692fec 3ff0a2cdf5f06222 bff0beddd65eb854 3f927e02d8e97e00 bfe683c794dd854c 3ff0e059b5487404 3fca993293e0d8b0 3ff6abaf90197bf6 3fca1b3a2c99fe60 bfdf466e52d13598 bfd2e46ca49237e0 3ff747268c02eda6 3fe72cfd945ee154 bfbca27337f1f7a0 3fde0d82e017cd20 bfdfe13060227c18 bffddfabe04cad7c 3ff41f710e887068 3fe9fd8de4a944cc 3ff722bc39914f68 bffff4256d33dd1e bfddbb9946a89690 bffce0687d4d2672 bfe4e6e5670c9000 bff5416236f95e08 3fecf8b734e5d22c 3ffeba523e79335c 3ffed8a3520b06ae bffd87fcbf5a1dc0 3f7ca66cb6fce000 bfe05620e8fbb2d4 bfff425e26d13d16 bff16eeeb0bcf170 3fc5b3a62924b9c0 bfe1ce4fc7fec328 3ff36642dda8b6aa 3fe40d6b81611508 3ff975d82e7358c4 3ff57b3571fa5e60 bfddbddbdd0bd5c8 3fe1d37d79c114b8 bfdb9f41e519c450 3fea1ab6f01d6394 3fe4247b56dca23c bff3c060bf4097ee bfe924d94ebb02a0 bfbe3586d7d2ed80 bfedc5d4cc28e1f0 3ffad673ab0e8034 3ff821af9423b6d6 3fe9570a738adf38 bffc30b6f46b0aa2 3ffc86f850a83b4a bff5fce443fef1a6 3fd47ac712935650 3fe6e0aac26cf230 3ff7aad696703b4a bfdb15e586a98fb8 3ff41e34340e2082 3ff5d314d961d3b2 3fe85c934b8a9354 bfddce8f6ef25be8 bfd3064b987545e0 bffc06c840d1585e 3f91870c78995100 bff05e6c217bc4a4 3fc5f3d83482ae20 3ff159d41622fc58 bff6eec6b36e8d3a 3fe0e2d2af7eb448 3fd6ebe590a14908 bff639f0dae9a5c8 bffe0164466534aa 3ff60b6cf19bb378 3fcb4059030d39c0 bfaf73688c895ec0 bffb622cfcdb46ae 3ff45dd05865a638 3ff2312516893fc6 3ffd73e07369cdf2 3ff080eea9792400 bff60d1fb0a197cc 3fbb64502f15a6a0 3fec37ec8378bbd4 bff30078b8d3fc38 bfe238d406f6dd98 bff78606d336937e bff92487abac9918 3feaa7bcc6674ac0 bff44e462260e7ec bff68114b0b5df34 bff70cd4f8f0711c 3ff6a9874c83ecb6 3ff914ca0f03fb72 bfdf534c617348f0 bff8e36822e40978 3fc978784750a0f0 3ff0f417d0ba2d9c 3ffc9fe0906f0d4e 3fe7ffb2123149e0 3ffae5708e2fd4ae 3ffc5a6fdde52d94 bfdcb12c3cadd530 3fd9d2059bcf2700 bfc91eacc9a021e0 bfe61bbd499ff854 3ff6d83d2406d290 3ffdf5ccebcb9b14 3ffaf3cf6e062a28 3fd97fdcc4d586c8 bfdde7acfe416560 bff78e733bb5501c 3ff6d6f7d17b2dc2 3ff28935998045e0 3fd19ade063639b0 3fa0c314f3ce0080 3fcddb0a85a166a0 bfd3c5d011942a68 3fbfb7e96af1da60 3ff1352a29455cec bff1752fbda3567a 3fe033af596647e0 bfd871cc757d84e8 bffc1c4c0f09b950 bff95ccdf5830222 3fe036344e6c6888 bff53dc8d37f25b0 bff3f092969c43da 3ff30d9b14a2628a bfe2d51715b352dc bffe85c4c9ea2cbe bf8a16be6af29800 3fd9ea17aa345378 bfb1aeb64d2c7d80 3ffee758358a4c66 bfddc98bdfa71030 3fe2fc220faeb408 bfe3703234f237c4 bfe8e96f097f7db0 bff5698550b03fd0 bff6a648092e7470 bff059374b4bce2e 3ff78501a3dc9ade 3ffa03e426ccd72c bff9995de90ae076 3ff74adae030a7bc 3ffd3402801c19a6 bff3fc17ef7f0a36 3fe1b5d9861f5df0 bfff79f1a4f99370 3ff2b291307c3958 3ffb58ea027055d6 bffd085913fc73b0 3fe698204b41c2ac 3fcbeaef3c4e2ba0 bff7d849002ac658 bffd4a94c0f1e40e 3ff44a667026ee92 bff88dc02f7c12c2 3ffa1681813fb034 bfc0f527c0b57130 bffd979cb0170a7e 3fa6df7543ca4680 bfe0674f3f0fadb4 3fddd8f3987198b8 3ff810681173a23c 3ff2b2c1d2c423c0 3ffd266a1168f0da bff2d7edd8bc77be bfe900d2077eeb90 3fe224f40323be08 3ff1c8063c929ce6 bfb7935070407820 bffda047558b2022 3ff0c0f157749a1e 3ffc0bc914d259c2 3fd4dcc18ca2b0e8 bfd226f8f96414d8 3fdd56ece9cfe5a8 bff332f73d1dd254 bfec6de9fa8e1bb4 3fe6b8241a604f70 3ff45e163e80078c bfd23aa86268b778 3ffe7f9b9882089a 3fdf452670cc0110 bff4d0c3a583d03c 3fed323ac5f95ac8 bff1908d61751c32 3ff2fbc72bfff324 3fd4183163a8ea98 3fc97a9d75781620 bfff82776ab4d71c 3fd0721bf8cbcdb8 bfd82e04e78cc428 3fff729b28272dc4 3ffbcd7502ee2338 bfe86b3bfafe4fd0 3fd3153ba60d77e8 bffe4c66431e276a 3ff892bd31518554 bff07c973232f9d2 3fe00c8bebeeb2fc bff69b38de95d71e 3fec17dcb971c3ec bfe826e5bcd31164 3ff7a9a59d28ad3e 3fc6bae085e64190 3ffcfafc8169d6ba bff0d1ce81a59958 bff6019be6b56dc4 bff98332b9835240 3fee4ce7fef91c5c bfbdde8338d34fa0 3ff926f791449e76 bff153975c57d8c6 bfede2b7e84dd3fc 3ff3129c4f9b59ba 3ff93d8b867db034 3fe5d2980feba578 3f69d7638c647400 3fe57689555e7ae4 3fd967db189a8430 3fdc248df6f94bf0 bfe32c0eb779a618 3fd07abe6c9eee20 bfebe333bf2b88e0 3ff28e47146d1674 3ffca620a47298c4 3fef04da7cd44600 bfda5597cf6467b0 3fc6f42353f63da0 bfeb348a56379654 bfe2e85d76274850 3ffcd13dd985bfae 3fea18b735674cac bfecfc895144a2a4 bfe9744164fe4ae8 3fc3602d3a866430 bfb50036cc5aa020
arg view str transposed
arg axis int 0
out float64 9,3 : bfb2372e095c5c8e bfe04392e70850f4 bf0246d2b4f00009 bf61b01d03c557b6 be22c9d710360630 3fcb7aa27fedc2b9 3f430bd6710084b6 bff4e309ac11fd54 3eeb0b882d1e120c bf80b73544da6ed3 3fd29249af6343cd 3f14c209fb0b9105 3f3c98ac36a71357 3f933f1eacf14b3e c05824e434a89e8d befa4d1fae122934 bf64c2e450deea53 bf1446937d255fa9 bf89a0e5adbd2a03 bee2955ae5a5b787 3f77b7a393fc36ca 3ee0ff59f7a6e5c1 bf73eb1781113e04 bfc77e9a508b0c36 3f6e9367e2ca4bc4 3f9c994f399cd942 3e6a23796ab95a23
case float64/3x9x20-transposed-axis2
tol 0
in x float64 3,9,20 : 3ff75376c66af9e8 bffa1a410b2ebf5c bfe018900157e4b4 3ff48027a9c59470 3fe424160db3ec50 3fc665211de61120 bff45496c824b8ec 3fe2c9106983bc84 3ff3ade8e2055198 3fc40cd1989e5c50 3ff8ea773ae28a36 3ff47bf4b763de88 bfe79931acbc6df8 bff2c2a842bc8512 bfe061d75647f810 3ff2cd649bb20c9a 3ffd9b27c736251a 3ff296d245af05ce 3fe6c8f5d61cd8a0 bffd8fecac533a5a bf8ff194d2cec600 bff9479bb70b86fc 3fff6d563cc3ede4 3ff1979dbb6fc8e4 bff31c4361122fce 3ff25c4f20f78b76 bffe027852604c04 3fea0afa45d4dd10 bfced73b87857410 bff1593debce5516 bff3e1d8146d7bce bfeb51231c388af0 3fa0f7147c1a7f00 3ffb2c256c958ace 3ffe2c8fe86ef66c 3fcc20edb4e591d0 bfe0d2db98b70958 bffee9f195d4046c 3ffbc9fd7fbb23e2 bffb35b7ef2fd4f6 bfebf12f50919c80 bff31f0eaae99d74 bfeac204c69079d0 bfd155597a456510 3fa1ee93371d2300 bfceb12e534f62e0 bfec936434ee33c4 bfff570dd99a4646 3ff442ead63102d2 bfc194b947641fc0 bfeab762fb514c30 3ffcedecdaf374a4 3ffa076e6ddb45f4 bfe90f8b78105ef4 3fe2034774ebf728 bff37b33187b17be 3ffb81b2e24eaa90 3fe368ef703e4a4c bff2a5298f942f1c 3fe33b568ffb94f8 bfc524b15c6da3d0 bfa143d527f11100 bfc48b2bb2dfaf40 bff55adf23f751d2 3ff9d8e6500f2c56 3fe409b2ce05bd40 bfe5cbcd6a368598 3ffedf81e0c90a0a bfee09be429e92b4 3ff04395474b679a 3ff1890f45cd4f08 bff5c2bac66bda76 bffbf6693729f202 bff6b93778b2c79e bfdcf4348e64ff90 bff3425291148956 bff46bf70b5c5bf8 bfff0681803d6b96 bffc9972a0c23fc0 bfe35c41288c7f34 bfd063d3b09f16d8 bfdaed146912bec0 bfe08c477f72d3d8 bff87ba4cf68454a 3fff0687d2c65468 bffa8913bc4011a8 bfde8a6e2bfa6a18 bffbff73cf5b3d0a 3f6188cbc9090c00 3ffdb61cce4717b6 bfc829ca8e7309e0 3fef6650715d9060 3ff037d16260444a bfff0f4935b52f66 bffb2307005d59c6 3ffcbd865efd4d02 3ff274a023653730 bff2aca0d17f8342 bfec3a1861e9cfdc 3fd745a6a2008370 3ff2a19d82c223ee bfefcfbcb8242930 3ffbcf456569935a bffc8ee4233f5b12 3ff06975f77ce6aa bff98513155bf01c 3fd43c2d8eb018b0 bfe463c673c9c9ac 3ff00990b3fd435a 3fbf1c971192ec00 bfe0ad70ea0318e8 bfeb023f39b44c64 bff345763a0237d6 3ff9733200dfdbbe bf8c702ff017a500 3fe22b522ccfe304 bfd64ec03fc61508 3ff80245971385aa bfa24417186ad640 bff6733f9739670e bff0695ca8d93d4e bfe09fcc8edec99c bff32b3372571002 3ffd9340816015c4 bff88135e4b7dab0 bfd13e0b27d7e870 3ff81e839aba79b6 bf8cf2b52b7f6300 bfdf13f84cdbeea8 bfe3b906a041d20c bfddd4150a9165b8 bfebb9a7519b6b9c bff9574f6e509c9c 3ffd23dfdfacf8a6 3ff1025cd9615cea 3ff4d517943824f8 bffbeb498a07cf00 bff7ce60e7e8af00 3ff9819fb690d558 3fe3539cc59885f4 bff87f4c127e2fb8 bf9b9ad6e9d68200 3fd4a3ed63002bf0 bff13e7a5306996a 3fda76d2c89bb888 bffef7ea7dbb877a 3fe4867a1a548948 3fce4336bebea460 3feb0194dc330ea4 3fff68b0e40fd846 3fd5fe835ba59598 bfb34cc2615a7d20 3fce4f1b7a728a10 3fe58d4bde6ed958 bff496ff45c486f8 3fe75cdbb5f44eb4 bfe98508347b1bfc 3ff974d0dfaaf68c 3ff24e36c8366fb4 bfdfe8f8f71345f0 3fdbc28e4b23e3a0 bff075194e3b7392 3ffd7de2e4d4a3d2 3fa7898ceea35cc0 3ffdf651f073f7f4 bff09a2580de6f66 3ff34616467a964c 3fea7081ab4617f0 3fcd6b45a7c11b10 bff29f6480e25a72 bfe5533352f4f228 3fe56b199a3a6484 bffdd34cdbb8f33a bfe999c10e5fedd8 bfeb0ff00d0729ec 3ffa0e9b603e3098 3fecc1bf4cb9713c bff0e9acd9ef3e94 bfeff3517b820f20 bfcc1c9e16972940 bff31919c2c8faca 3ff5cba2f533156c 3fdd0898bb434aa8 3ffa3eff5965277e bff4203f820eea08 bfee7741fa06095c bff5cf481a5fd5b6 bfeb822cb75181c4 3fe5c7254e45bec8 bff4fa2cac636b2c bfeb978c891a603c 3ff848de7ac40788 3fe7ae86e5bafd78 3fff7b9eb4fb625a bfc5f05926e15280 3fdb4b1a57bd33f8 3ff98656dc7ae62c 3fe4a5f4a890b374 bffbef1e42a86b78 3ff570d8a1ce733a 3f98b8024ae4bc80 3ff712b5f6196afe bfb58f99ff1ec480 3ffc56c61295fda2 3fdca44528cf8b30 bfe6c9946bdc3ef0 3fd7df0141f76730 bf7d12d6f5e36200 3fe30dd319e7ba74 bfe00cf3cd4472dc bff76845665d4406 bfad9ff51953b540 bfe0c70501f7b108 bff341dde243ca12 bff37d10805bbc86 3fead4367635c3f8 3fc486df1ce05010 3ffb8d1ab5e53b48 3ff58edd9729dd2a 3fb515984a6cf940 3ff2aeffa746a38a 3fe83db7e28df31c 3ff7741840ac0aa2 bffeecf258442c18 3fe80faed1a544e4 3ff0d29fb1e238ce bffd2650d458ea92 bff880c3c0d77774 3fe48ef1ec556250 3feafeba6cc2bb00 3fb6ea3516f65ba0 bfffb6df9d868c64 3ff7bea82cd62142 bff4af6fcfcda662 3ff050156fd711ae bff5887fd65155ce bfdeb0d33fe8af70 3fe40a2055e8523c bffdf04dc6b15a36 bffa8f7b94ba2062 3ff217f8a7a76166 3fe9f93c59abadf4 bfe0f8eb3a8ad2d4 bfe8e872804aff00 3ffc73cdff17ee54 3ff54cf3463a898e 3ff9923ba1ae1a54 bfe2698404776208 bffcc9adbd38b326 3ff335ae936d48f8 bfdc68a60f4ddf70 3fe2848f73c741d4 bfea3a261ea84c14 bfdf26948fa2b9c0 3fd12e16e1bccff0 3ff948b29416095a 3fedf96cefab0a58 3ff5290ed44ce5fc bffe6952775d758a 3ff9749abbd0731c bfff8181d1d0a27a 3ff9493a4f720fe2 3fcca4d6bb8111c0 bfe5658f1ad94998 bfd23f30730ec5a0 bff9f91e3797c51a bff4495f6f0072da bffe83b9d9bbbce2 3ff7f84a71193d14 3fa9bf0d68f43a40 3ffd674fce6fc514 bfe7b02735e6f004 bff13ee8c54c7674 bfeec45a78288538 3ff353f27cd4778c 3fe9bd68b611ad0c 3ff0d83c49301742 bfc3d45910b9cf20 bff53b51d1e35832 bff9d674aee35bec 3fe6b38be3508eb0 3ffd6822213a79a2 3fdab2deda8fc550 bfb989ddee6a2380 3fec3d74f4909bf8 3ffbb0da85a2de7c 3fe3b5c98ba04080 bfd752674ead6108 3fe101fbf463bbac 3ff095a18095091c bff0e0b7030f80d0 bff9df1fe81e666a bff1897e2b080c5a 3fe1cb66955c0610 3ff6408afb31b808 3fe727cd244f0620 bfeaac84336dc1b4 3ff1292b89118d0c bffaf7fe87dfabdc 3fc413fde6ca24e0 3fed85e649692fec 3ff0a2cdf5f06222 bff0beddd65eb854 3f927e02d8e97e00 bfe683c794dd854c 3ff0e059b5487404 3fca993293e0d8b0 3ff6abaf90197bf6 3fca1b3a2c99fe60 bfdf466e52d13598 bfd2e46ca49237e0 3ff747268c02eda6 3fe72cfd945ee154 bfbca27337f1f7a0 3fde0d82e017cd20 bfdfe13060227c18 bffddfabe04cad7c 3ff41f710e887068 3fe9fd8de4a944cc 3ff722bc39914f68 bffff4256d33dd1e bfddbb9946a89690 bffce0687d4d2672 bfe4e6e5670c9000 bff5416236f95e08 3fecf8b734e5d22c 3ffeba523e79335c 3ffed8a3520b06ae bffd87fcbf5a1dc0 3f7ca66cb6fce000 bfe05620e8fbb2d4 bfff425e26d13d16 bff16eeeb0bcf170 3fc5b3a62924b9c0 bfe1ce4fc7fec328 3ff36642dda8b6aa 3fe40d6b81611508 3ff975d82e7358c4 3ff57b3571fa5e60 bfddbddbdd0bd5c8 3fe1d37d79c114b8 bfdb9f41e519c450 3fea1ab6f01d6394 3fe4247b56dca23c bff3c060bf4097ee bfe924d94ebb02a0 bfbe3586d7d2ed80 bfedc5d4cc28e1f0 3ffad673ab0e8034 3ff821af9423b6d6 3fe9570a738adf38 bffc30b6f46b0aa2 3ffc86f850a83b4a bff5fce443fef1a6 3fd47ac712935650 3fe6e0aac26cf230 3ff7aad696703b4a bfdb15e586a98fb8 3ff41e34340e2082 3ff5d314d961d3b2 3fe85c934b8a9354 bfddce8f6ef25be8 bfd3064b987545e0 bffc06c840d1585e 3f91870c78995100 bff05e6c217bc4a4 3fc5f3d83482ae20 3ff159d41622fc58 bff6eec6b36e8d3a 3fe0e2d2af7eb448 3fd6ebe590a14908 bff639f0dae9a5c8 bffe0164466534aa 3ff60b6cf19bb378 3fcb4059030d39c0 bfaf73688c895ec0 bffb622cfcdb46ae 3ff45dd05865a638 3ff2312516893fc6 3ffd73e07369cdf2 3ff080eea9792400 bff60d1fb0a197cc 3fbb64502f15a6a0 3fec37ec8378bbd4 bff30078b8d3fc38 bfe238d406f6dd98 bff78606d336937e bff92487abac9918 3feaa7bcc6674ac0 bff44e462260e7ec bff68114b0b5df34 bff70cd4f8f0711c 3ff6a9874c83ecb6 3ff914ca0f03fb72 bfdf534c617348f0 bff8e36822e40978 3fc978784750a0f0 3ff0f417d0ba2d9c 3ffc9fe0906f0d4e 3fe7ffb2123149e0 3ffae5708e2fd4ae 3ffc5a6fdde52d94 bfdcb12c3cadd530 3fd9d2059bcf2700 bfc91eacc9a021e0 bfe61bbd499ff854 3ff6d83d2406d290 3ffdf5ccebcb9b14 3ffaf3cf6e062a28 3fd97fdcc4d586c8 bfdde7acfe416560 bff78e733bb5501c 3ff6d6f7d17b2dc2 3ff28935998045e0 3fd19ade063639b0 3fa0c314f3ce0080 3fcddb0a85a166a0 bfd3c5d011942a68 3fbfb7e96af1da60 3ff1352a29455cec bff1752fbda3567a 3fe033af596647e0 bfd871cc757d84e8 bffc1c4c0f09b950 bff95ccdf5830222 3fe036344e6c6888 bff53dc8d37f25b0 bff3f092969c43da 3ff30d9b14a2628a bfe2d51715b352dc bffe85c4c9ea2cbe bf8a16be6af29800 3fd9ea17aa345378 bfb1aeb64d2c7d80 3ffee758358a4c66 bfddc98bdfa71030 3fe2fc220faeb408 bfe3703234f237c4 bfe8e96f097f7db0 bff5698550b03fd0 bff6a648092e7470 bff059374b4bce2e 3ff78501a3dc9ade 3ffa03e426ccd72c bff9995de90ae076 3ff74adae030a7bc 3ffd3402801c19a6 bff3fc17ef7f0a36 3fe1b5d9861f5df0 bfff79f1a4f99370 3ff2b291307c3958 3ffb58ea027055d6 bffd085913fc73b0 3fe698204b41c2ac 3fcbeaef3c4e2ba0 bff7d849002ac658 bffd4a94c0f1e40e 3ff44a667026ee92 bff88dc02f7c12c2 3ffa1681813fb034 bfc0f527c0b57130 bffd979cb0170a7e 3fa6df7543ca4680 bfe0674f3f0fadb4 3fddd8f3987198b8 3ff810681173a23c 3ff2b2c1d2c423c0 3ffd266a1168f0da bff2d7edd8bc77be bfe900d2077eeb90 3fe224f40323be08 3ff1c8063c929ce6 bfb7935070407820 bffda047558b2022 3ff0c0f157749a1e 3ffc0bc914d259c2 3fd4dcc18ca2b0e8 bfd226f8f96414d8 3fdd56ece9cfe5a8 bff332f73d1dd254 bfec6de9fa8e1bb4 3fe6b8241a604f70 3ff45e163e80078c bfd23aa86268b778 3ffe7f9b9882089a 3fdf452670cc0110 bff4d0c3a583d03c 3fed323ac5f95ac8 bff1908d61751c32 3ff2fbc72bfff324 3fd4183163a8ea98 3fc97a9d75781620 bfff82776ab4d71c 3fd0721bf8cbcdb8 bfd82e04e78cc428 3fff729b28272dc4 3ffbcd7502ee2338 bfe86b3bfafe4fd0 3fd3153ba60d77e8 bffe4c66431e276a 3ff892bd31518554 bff07c973232f9d2 3fe00c8bebeeb2fc bff69b38de95d71e 3fec17dcb971c3ec bfe826e5bcd31164 3ff7a9a59d28ad3e 3fc6bae085e64190 3ffcfafc8169d6ba bff0d1ce81a59958 bff6019be6b56dc4 bff98332b9835240 3fee4ce7fef91c5c bfbdde8338d34fa0 3ff926f791449e76 bff153975c57d8c6 bfede2b7e84dd3fc 3ff3129c4f9b59ba 3ff93d8b867db034 3fe5d2980feba578 3f69d7638c647400 3fe57689555e7ae4 3fd967db189a8430 3fdc248df6f94bf0 bfe32c0eb779a618 3fd07abe6c9eee20 bfebe333bf2b88e0 3ff28e47146d1674 3ffca620a47298c4 3fef04da7cd44600 bfda5597cf6467b0 3fc6f42353f63da0 bfeb348a56379654 bfe2e85d76274850 3ffcd13dd985bfae 3fea18b735674cac bfecfc895144a2a4 bfe9744164fe4ae8 3fc3602d3a866430 bfb50036cc5aa020
arg view str transposed
arg axis int 2
out float64 20,9 : bff5325413bdbc6f bf3973b60883022e bffb6cb7a580ff17 3fca16a30151f214 bfe6d7e1ec605752 bfbc04556d13d04d 3feae749b6eef968 4012c8d6c1857f69 3f48f9d7149b01a9 3ff08f6900207fbe 40091f0b5b9e6628 bff9ab2ce3452152 bf8c6177113aeeb6 3fe5bd79665cc277 400b08ae9410ba84 bfd88b3e3377129a bf8a6de1ea5cf421 3fd30e6c500961d5 3fb15d50766aaa52 bf92202a1ec1d9c8 3fe1958b0df71274 bfa0a594729050bd bfc5c61d6cdef014 3fa095acf51e7ec0 3ff989cee74b84fc bfd2aec99f1998b0 3fe319b9574b3134 c00d73f9d3fb3285 3ffb7a197951741a 3fcb087352277cfa bffd3421465d1dfa 3ffa9e1a0c6b87bf bfb75dd5a1efaaa7 bf8378dc5c0b16be bfefd41879663aae 3f8a0f40f8c5a6d6 bf8bc0e5c54d08fa 3fe4505e1f92d5bf bf752b296836905b c01236ffa1474cb6 3fec4e0b2c054b30 3fdb04c5f63d0676 40006ea3cc955dfe bfdedd4dea06eba0 3ff628ffeddb678c 3fc5d018baa2d440 3fddc7e6fae9f0ca 3fc64b8e851da58c 3fdb0778d615ba95 400f5aa9500c824e c0109b503092a0dd bfc1c59edf511d68 3ff5294c9753ee6e 3fcadf3d7c1360a7 3fd302e08efa6489 3ff074da5634726e 40029541334560f6 3ff71f76bf7a58dc 3ff1ab56887c2e88 3fcd2188242c74fd bfda14e839bae2e3 3ffd25fff747590f 3fbfb6a822ee8849 bfe1831bc75bf2f5 3f829742f3a0e92f 401677c9cea90587 3ff623467c268a8d c010ac73b68f8e65 3fdb12d347f50989 bf92b6293f93ec28 3fb4b8882a2ac2cd bfec87560677f944 bff332317afd57cd bfbe97d5b84413af 3ff5ed647ff7d050 400016f4d9209d98 3f5d139999b9b3ce bfe413bc7530edd8 3fbbd565d6342f8a c00692267badebc2 3fe616dd528695af bfbbbe2ef2e280ab bfe6163f4f5c1246 bfa7a30069f0e971 bfe6fbbbeac9eeb0 bfc783851f8bf8a0 bfb9327886f7226b 3fd6ded05ffbbbf7 bf8d8fb3df3bafaf bffb39dc0c727bf5 bfdec7030e6e931c c004749b777c9259 3fa1e0f8b6ffaad8 3fedb289eebb55b4 bfd9f22952b3f6e0 3fd3f342e40d2eb0 3fa61de6edb451d7 3fcee301f40297f7 3fcbcb383d645572 c00598430e5e2b67 bfb237629ba28346 40151b1fc2d3515b 3f848860f6ca7188 bff3dd3916ed73b1 3ff84471b8402023 bfd00ef05b0b0b44 bfce0fd3259fe85e bfcb11981731a15d 3ff060259a912f46 bf99326215f5bd3d 400b9213b4af8961 3fe28f43c5f90958 3fffb830c445fc42 bfbf1fa0bf8d8109 400212628fea051b bfcf452c43d6d87e 40069acbe5152535 c0096e1f00d39047 c009a217e7dd96fe 3ff2c46b187ebef6 bfa8724ba2250fa8 3ff515d8679f760f bffa346448e20f32 bfaacd49ae4d3975 bf8b4921dbcac821 bfe4c9969241c881 3f932128c8feea9c 3ff1fd35d8b6fe1c 3fc4350929a28de8 bfce063430661668 bfdc9965b8ec034d bf94b4f4fbeaf4f7 bfc8240a44e1f767 3ff202a8fce45b37 bfdf31a2e3b5fb1a bf9f85f136206876 bfd257902b09bc5d 3fab779180b729a8 3fec546647fa648a c00139f1d074aec6 3fe70bb8c4059b82 bff46554ae503931 bfeeaccd80c6929a 3fee626079e7512a c014355887c0ac2d bf912df6b149d6e2 bfc89d050e84f7a6 bfe6b29701d9b33e c001c903ca457228 3fb83eddea6af8f8 4016a5296f1a3540 3fdddeb28c1e9285 bff3440792fc8d65 3fee8954f396b211 c00c33c112930e40 bfbe0ae84a804fb5 3ff8ecb44ecc32ae 3fcd59aa5b315169 bfdd36f062637108 3ff6d8e60c5fc7c6 400824c1b1c7f4d7 bfd6c62a6221c6c7 bff69d63eed5475f 4010bf13f299b6bb 3fd14a6593c65c29 c00528c2a75bddee bffcbd98fb0ebcb3 3f9c3a7b1fee8dd5 3fd8b53e60891d26 400362983de5ec9c bfc853246b95ee05 c0123b0c24559515 bfbae414dc315a54 bff12ae34a9020c2 3ff49c4262b6dd58 bfeea34bb6125504 3fd0e70f92dd3ed2 bffa75bc687fee64 3fc439bb1f00737d 3f992a4988d2057e
case float64/300-reversed
tol 0
in x float64 300 : 3ffcdfb5851b03e8 3fab800bfea85840 bfee4ac21f2c64a4 bff935dd1b6511a8 3fe19377b3754024 bfeefbadb52e8038 bfe391da1212b8f4 3fc52ebdebbe7fb0 3fea61fc9202d398 bff7cf5a650a1bec 3ffc27b22bb0f6aa 3fe3d63461d979d0 bff926b92a06ad08 bfe799038b48d784 bffe5b37fe27538a 3fed0ca4b7afcf98 bfe3363587e15f6c 3fcdcb2cd767c1b0 bffb2c75c1f6b9e6 3ffd5984f7b1a0f8 bff28ffe3e43f900 bff3d76ab402aa42 3ff4fb121786db58 bfd8d8b9c8923690 3ff60a6166e3d31a 3ff753e4b35218fe 3ff3a08c0f98d5bc 3fe36b034edd7258 bffc59272fd1f1a6 bfe6fa4d3e9b021c 3fa23e5b76e38580 bffc2814f80e64b6 3ffa17daabca551a bfbacb22f666c800 bff6d56736193c70 bff0b14d7b2a23e4 bffc64d538e15186 3fab24b8d326acc0 3fbbbd20b7a518a0 3ff842209c6f8ade bfe9df75015d7038 3fe087ca61f939dc 3ffb1a602cb60616 3fffff01ae54d2ca 3ff02ceffc23de5a bfed37d1d23640e4 3ffd440ccfde44a4 bff70c3f6f8efeea 3feec7aa151bb1a4 bff7c0b5eff91aae 3fdb01c2e79c89a8 bff184ed40583e30 bff6251de88a24f0 bff3747672ee3de8 bff9e2121e4c620c bfd4c021cc0540a0 3fe2391296deb720 bfeedae2235898d4 3ff2f03cf77d77ac 3ffd7145f23ebe72 bf9d9a26fdee8880 3ffe5cb306746c26 3ffdc6f3db109056 3fa933fa09cfc8c0 bfde00f962d61110 bfe2c8618ccdc69c bfd0e46171f748c8 3fdeac921cc288c0 bfead67ace240080 bfccca2358cfab50 bff4bbf2f59263bc bfe6fb610051fbb0 bff1ed1ed02e9236 3fd7e0ed889167e8 bfe9edc0e4a9315c bfe127866a62a4dc bffc0fdccb23cad0 bff952988f2c6f90 bfeff6348c8aa944 bfa0887cca7e36c0 3fd881a7be21e880 3fef2e40fd220224 bff377c03ce0c3dc 3ffc3a6b33caee7a bfe26c6df2600a24 3fe056f6e715a0f0 bffc2ed61e2ca69c bf7be251fc153e00 bff5467979c045b8 3ff994722e65d194 bfe5fa4fb1023da8 3ffb93ac8edf3d16 3ff1337da15974fa 3feaadbcdd7db5c4 bffa4fec68dae2fc bfd4a1e21a950300 bffd490d9bc1dfd0 3fff347f40be1b60 3fff2f4614ee0470 3ff943a6397f5864 3fd5508ac8fd04c0 bff4f892bb407a9a 3ff78ff97b1390ec 3ffa6646e5b7fa34 3ff8437f28040e6e bffd8a5b00c5f74c 3feac5be5be8d2c4 3ff69b2f3afa3630 bfe27bcccd708bec 3fecd2ed9e838b80 3ff1fce432d7a420 3fe1fb3b43f98e94 3fc7b370185b0d30 3fd51ff8254eaff8 bfe5563752396a38 3ff28d6c3755a836 bff2cdfe5c8d71fa bff640b44f99c4f6 3ff8308074514a08 bfe774e86ca4c608 3ff6e2cc16603f34 bfdb4182aabd5858 3fa76ea40812ed40 bfd2ab073397b748 bfea78c97bb3f944 3ffd5ef3c912341c bff9ca9a236f1aa0 3fee2dd9d82f4f50 bfa500efba3ba600 3fecb59e12d57350 bfe31a58859ed350 3fd61b6d4e447148 3fee4d20938f361c 3ffb45aebbf1b58a 3feb51e9515c9900 3fe683d231ee2f04 bfff692b6912e996 bf74dbe6ba884400 bff2d2d1d17478a6 3ff5ad2a270b3e2a 3ff7e76a61d15ac6 3ff4048a113a3a6a 3fef7469138eea00 bff76aa1c9082a12 bfe8b022ff5ca288 3fecbfd7ec7386e0 3ffba556caea1afa bfef4cde9afdd1e4 3fde7e1fbc7fd878 3ff23910c334b39a bfb71e0d58796a60 3fc6aa0c10ebb8a0 bff5751d2e365f10 bfe11729b1043f68 bfd648f3fcb4ced8 3fd80353fc644df0 3ffe6c4316c251c2 bffdb3947555ce32 3ffc3b42636a30c2 bfecf702922af354 3ffe9a4f012a87ca bfe7fc197581bbf8 3fde77e1438520c0 3fe5422eaa19d874 bfe7220c0e8d5fbc 3ffa64dbe0301af0 3ff7f835c7781c20 3ff506cddcca2a30 3ff88175d4c47d22 bfce703ea4bda430 bff84eff0a32c3e6 3fe6919d3a135858 bff3311ca550e208 bffe863cfe704d4a 3feab2844a218854 3ff822dadc00dfc2 bfe75cd29b425a98 bfb39f71fd7392c0 bf96eba29894b600 3ffe9f88dc7403c8 bff64a07e4305192 3fc472c9d7fe33f0 bfd6c30ff49596e0 bfde23d91ddeeb70 3ff8158cd8a0936a 3fe029df5ac9dd88 3ff82296ef68837e bff1d2f187184442 3fddb754a30fca68 bfc0f80604da6c20 3fd1486517f1e3d0 3fe0ae8ee7a926dc bff3c4153e301162 bfe595bb32844ecc 3ffa16e4684f9478 bf907c9bb8cffc80 bfe6e23ced3ef574 3fc9d9a4f00406f0 bffbd8e3a438e1c0 bff4ab65c25a4986 3fb3ac7748123a60 bfe83de19e5ffe84 bfff957079841f76 bff2dca9d567edca 3fe15b6b78b0bbd0 3fda3df0bce9cf08 bfacc7cd15d66400 3f9a282761049700 bfda3d948145fdb8 3feb5fdcce6e4ce0 3ff52f31cdfde5ec bff842c414388520 bff8c7d7c03172a0 3fd2425e9e863db8 bff73203e4d7f2c0 bfee18145a198808 3ff0e76585abca5e bfe6187335344418 bfb7c32ff5b09460 3ff574aaeb781c6e 3fde96fcbf431fc0 bff7402893ae134c 3ff2bc741904d8a4 bffcf86a5b8aa21a 3ffa186e0e44595e bff86b471b7a4c52 3ff52cf8b4787904 3fe502efad94de90 3ff2d913af733976 3fae015060b06a40 bff289c0b028af06 bff133167955cc1c bfd5c6707e410d50 bff4e929232414ea 3ffaba87c5e15428 3fc511d8408cd7d0 bfe3f64020b36bbc bff18a53524c85e2 3ff7451cfecdc1b2 bfe4cb8d66b880bc bff2de1dc373e2c4 bff3b35e8049ba08 bffb4fa8085d3fae bfeab461cb7a0ccc 3ff86322709bc504 3ff0356427cc141c bfe46336f30530cc 3ffcd563a6fccdd0 3ffe917389258546 bfe27e368b965e38 3fdce35c836c6950 3fe908ef4ce1ed60 bff8a96feff0e026 bff5b8e02d17203a 3ff22d492f941622 3ff68f484c4eba48 3f8482c1bbfae900 3ffdd4596a06ae50 3ff0a64c5b256dd2 bfef07421f02eeb4 bffb9b8cffbde292 bfd23738d51f5960 bfddf78e138c9880 3fd839d6fcfd6c70 bfc10ca897a08a90 bff063bfc4e27404 bfdf443bc7c90de0 3fe7274791c1120c 3fdacd1e199d1c50 3ff6caaccc84cca0 3ff995d88d85a12c bff437a94244373c bfd4eb03a3562ef8 3fed730bd560edc4 3fea757a9b75a83c bff2b4a404cd6fba 3ff181d3092c83a8 3ff6155666f74796 bfc234f299509830 bfc1facb72131920 bfa16c7f7e68a8c0 3ff36672359efc80 3fd79a690f4660e8 3faa857da5fe1500 bff91ac6343f6adc bff3e8b1a698f3be 3fec47b2486f0098 bfc78e46718fb980 bfdf8c40b261e508 3f8b873033c36300 bfc247e40e57d350 3fed3505ea045560 bfdbe2a857e05960 bfa70e0b36d77a80 bff024cdb8be376a 3ff9473f313b0920 3fec36842c2a30d8 3ff78d69ea947980 3fe5cbc534ce0328 bfe1278135a7e828
arg view str reversed
arg axis none
out float64 - : 3564252ab321bfee
case float64/300-every-second
tol 0
in x float64 300 : 3ffcdfb5851b03e8 3fab800bfea85840 bfee4ac21f2c64a4 bff935dd1b6511a8 3fe19377b3754024 bfeefbadb52e8038 bfe391da1212b8f4 3fc52ebdebbe7fb0 3fea61fc9202d398 bff7cf5a650a1bec 3ffc27b22bb0f6aa 3fe3d63461d979d0 bff926b92a06ad08 bfe799038b48d784 bffe5b37fe27538a 3fed0ca4b7afcf98 bfe3363587e15f6c 3fcdcb2cd767c1b0 bffb2c75c1f6b9e6 3ffd5984f7b1a0f8 bff28ffe3e43f900 bff3d76ab402aa42 3ff4fb121786db58 bfd8d8b9c8923690 3ff60a6166e3d31a 3ff753e4b35218fe 3ff3a08c0f98d5bc 3fe36b034edd7258 bffc59272fd1f1a6 bfe6fa4d3e9b021c 3fa23e5b76e38580 bffc2814f80e64b6 3ffa17daabca551a bfbacb22f666c800 bff6d56736193c70 bff0b14d7b2a23e4 bffc64d538e15186 3fab24b8d326acc0 3fbbbd20b7a518a0 3ff842209c6f8ade bfe9df75015d7038 3fe087ca61f939dc 3ffb1a602cb60616 3fffff01ae54d2ca 3ff02ceffc23de5a bfed37d1d23640e4 3ffd440ccfde44a4 bff70c3f6f8efeea 3feec7aa151bb1a4 bff7c0b5eff91aae 3fdb01c2e79c89a8 bff184ed40583e30 bff6251de88a24f0 bff3747672ee3de8 bff9e2121e4c620c bfd4c021cc0540a0 3fe2391296deb720 bfeedae2235898d4 3ff2f03cf77d77ac 3ffd7145f23ebe72 bf9d9a26fdee8880 3ffe5cb306746c26 3ffdc6f3db109056 3fa933fa09cfc8c0 bfde00f962d61110 bfe2c8618ccdc69c bfd0e46171f748c8 3fdeac921cc288c0 bfead67ace240080 bfccca2358cfab50 bff4bbf2f59263bc bfe6fb610051fbb0 bff1ed1ed02e9236 3fd7e0ed889167e8 bfe9edc0e4a9315c bfe127866a62a4dc bffc0fdccb23cad0 bff952988f2c6f90 bfeff6348c8aa944 bfa0887cca7e36c0 3fd881a7be21e880 3fef2e40fd220224 bff377c03ce0c3dc 3ffc3a6b33caee7a bfe26c6df2600a24 3fe056f6e715a0f0 bffc2ed61e2ca69c bf7be251fc153e00 bff5467979c045b8 3ff994722e65d194 bfe5fa4fb1023da8 3ffb93ac8edf3d16 3ff1337da15974fa 3feaadbcdd7db5c4 bffa4fec68dae2fc bfd4a1e21a950300 bffd490d9bc1dfd0 3fff347f40be1b60 3fff2f4614ee0470 3ff943a6397f5864 3fd5508ac8fd04c0 bff4f892bb407a9a 3ff78ff97b1390ec 3ffa6646e5b7fa34 3ff8437f28040e6e bffd8a5b00c5f74c 3feac5be5be8d2c4 3ff69b2f3afa3630 bfe27bcccd708bec 3fecd2ed9e838b80 3ff1fce432d7a420 3fe1fb3b43f98e94 3fc7b370185b0d30 3fd51ff8254eaff8 bfe5563752396a38 3ff28d6c3755a836 bff2cdfe5c8d71fa bff640b44f99c4f6 3ff8308074514a08 bfe774e86ca4c608 3ff6e2cc16603f34 bfdb4182aabd5858 3fa76ea40812ed40 bfd2ab073397b748 bfea78c97bb3f944 3ffd5ef3c912341c bff9ca9a236f1aa0 3fee2dd9d82f4f50 bfa500efba3ba600 3fecb59e12d57350 bfe31a58859ed350 3fd61b6d4e447148 3fee4d20938f361c 3ffb45aebbf1b58a 3feb51e9515c9900 3fe683d231ee2f04 bfff692b6912e996 bf74dbe6ba884400 bff2d2d1d17478a6 3ff5ad2a270b3e2a 3ff7e76a61d15ac6 3ff4048a113a3a6a 3fef7469138eea00 bff76aa1c9082a12 bfe8b022ff5ca288 3fecbfd7ec7386e0 3ffba556caea1afa bfef4cde9afdd1e4 3fde7e1fbc7fd878 3ff23910c334b39a bfb71e0d58796a60 3fc6aa0c10ebb8a0 bff5751d2e365f10 bfe11729b1043f68 bfd648f3fcb4ced8 3fd80353fc644df0 3ffe6c4316c251c2 bffdb3947555ce32 3ffc3b42636a30c2 bfecf702922af354 3ffe9a4f012a87ca bfe7fc197581bbf8 3fde77e1438520c0 3fe5422eaa19d874 bfe7220c0e8d5fbc 3ffa64dbe0301af0 3ff7f835c7781c20 3ff506cddcca2a30 3ff88175d4c47d22 bfce703ea4bda430 bff84eff0a32c3e6 3fe6919d3a135858 bff3311ca550e208 bffe863cfe704d4a 3feab2844a218854 3ff822dadc00dfc2 bfe75cd29b425a98 bfb39f71fd7392c0 bf96eba29894b600 3ffe9f88dc7403c8 bff64a07e4305192 3fc472c9d7fe33f0 bfd6c30ff49596e0 bfde23d91ddeeb70 3ff8158cd8a0936a 3fe029df5ac9dd88 3ff82296ef68837e bff1d2f187184442 3fddb754a30fca68 bfc0f80604da6c20 3fd1486517f1e3d0 3fe0ae8ee7a926dc bff3c4153e301162 bfe595bb32844ecc 3ffa16e4684f9478 bf907c9bb8cffc80 bfe6e23ced3ef574 3fc9d9a4f00406f0 bffbd8e3a438e1c0 bff4ab65c25a4986 3fb3ac7748123a60 bfe83de19e5ffe84 bfff957079841f76 bff2dca9d567edca 3fe15b6b78b0bbd0 3fda3df0bce9cf08 bfacc7cd15d66400 3f9a282761049700 bfda3d948145fdb8 3feb5fdcce6e4ce0 3ff52f31cdfde5ec bff842c414388520 bff8c7d7c03172a0 3fd2425e9e863db8 bff73203e4d7f2c0 bfee18145a198808 3ff0e76585abca5e bfe6187335344418 bfb7c32ff5b09460 3ff574aaeb781c6e 3fde96fcbf431fc0 bff7402893ae134c 3ff2bc741904d8a4 bffcf86a5b8aa21a 3ffa186e0e44595e bff86b471b7a4c52 3ff52cf8b4787904 3fe502efad94de90 3ff2d913af733976 3fae015060b06a40 bff289c0b028af06 bff133167955cc1c bfd5c6707e410d50 bff4e929232414ea 3ffaba87c5e15428 3fc511d8408cd7d0 bfe3f64020b36bbc bff18a53524c85e2 3ff7451cfecdc1b2 bfe4cb8d66b880bc bff2de1dc373e2c4 bff3b35e8049ba08 bffb4fa8085d3fae bfeab461cb7a0ccc 3ff86322709bc504 3ff0356427cc141c bfe46336f30530cc 3ffcd563a6fccdd0 3ffe917389258546 bfe27e368b965e38 3fdce35c836c6950 3fe908ef4ce1ed60 bff8a96feff0e026 bff5b8e02d17203a 3ff22d492f941622 3ff68f484c4eba48 3f8482c1bbfae900 3ffdd4596a06ae50 3ff0a64c5b256dd2 bfef07421f02eeb4 bffb9b8cffbde292 bfd23738d51f5960 bfddf78e138c9880 3fd839d6fcfd6c70 bfc10ca897a08a90 bff063bfc4e27404 bfdf443bc7c90de0 3fe7274791c1120c 3fdacd1e199d1c50 3ff6caaccc84cca0 3ff995d88d85a12c bff437a94244373c bfd4eb03a3562ef8 3fed730bd560edc4 3fea757a9b75a83c bff2b4a404cd6fba 3ff181d3092c83a8 3ff6155666f74796 bfc234f299509830 bfc1facb72131920 bfa16c7f7e68a8c0 3ff36672359efc80 3fd79a690f4660e8 3faa857da5fe1500 bff91ac6343f6adc bff3e8b1a698f3be 3fec47b2486f0098 bfc78e46718fb980 bfdf8c40b261e508 3f8b873033c36300 bfc247e40e57d350 3fed3505ea045560 bfdbe2a857e05960 bfa70e0b36d77a80 bff024cdb8be376a 3ff9473f313b0920 3fec36842c2a30d8 3ff78d69ea947980 3fe5cbc534ce0328 bfe1278135a7e828
arg view str every-second
arg axis none
out float64 - : bbe6a120f0aac95e
case float64-as-float32/3x4-all
tol 0
in x float64 3,4 : bffb3311938b6376 3ff21d541d9554a8 3fbbe6a670661d40 3fe02b86b5a78f30 3fe112da5787ed58 bffc86a9408d121e 3ff7e4f470ad6970 3fd7eea4f74f2a28 3ff13d36d8e6af4c bffd67227bd82aa8 bf7b9ab8824d3c00 bff2e1d85baeb6d0
arg axis none
arg dtype str float32
out float32 - : ba6871e0
case float64-as-float32/3x4-axis0
tol 0
in x float64 3,4 : bffb3311938b6376 3ff21d541d9554a8 3fbbe6a670661d40 3fe02b86b5a78f30 3fe112da5787ed58 bffc86a9408d121e 3ff7e4f470ad6970 3fd7eea4f74f2a28 3ff13d36d8e6af4c bffd67227bd82aa8 bf7b9ab8824d3c00 bff2e1d85baeb6d0
arg axis int 0
arg dtype str float32
out float32 4 : bf7a2e00 406d6624 ba8fc659 be6458f3
case float64-as-float32/3x4-axis1
tol 0
in x float64 3,4 : bffb3311938b6376 3ff21d541d9554a8 3fbbe6a670661d40 3fe02b86b5a78f30 3fe112da5787ed58 bffc86a9408d121e 3ff7e4f470ad6970 3fd7eea4f74f2a28 3ff13d36d8e6af4c bffd67227bd82aa8 bf7b9ab8824d3c00 bff2e1d85baeb6d0
arg axis int 1
arg dtype str float32
out float32 3 : bdd91459 bf07fe20 bc810135
case float64-as-float32/3x4-axes0+1
tol 0
in x float64 3,4 : bffb3311938b6376 3ff21d541d9554a8 3fbbe6a670661d40 3fe02b86b5a78f30 3fe112da5787ed58 bffc86a9408d121e 3ff7e4f470ad6970 3fd7eea4f74f2a28 3ff13d36d8e6af4c bffd67227bd82aa8 bf7b9ab8824d3c00 bff2e1d85baeb6d0
arg axis ints 0,1
arg dtype str float32
out float32 - : ba6871e0
case float64-as-float32/3x4-axis1-keepdims
tol 0
in x float64 3,4 : bffb3311938b6376 3ff21d541d9554a8 3fbbe6a670661d40 3fe02b86b5a78f30 3fe112da5787ed58 bffc86a9408d121e 3ff7e4f470ad6970 3fd7eea4f74f2a28 3ff13d36d8e6af4c bffd67227bd82aa8 bf7b9ab8824d3c00 bff2e1d85baeb6d0
arg axis int 1
arg dtype str float32
arg keepdims bool 1
out float32 3,1 : bdd91459 bf07fe20 bc810135
case float32-as-float64/3x4-all
tol 0
in x float32 3,4 : 3feb6eb5 3f92301e bff01818 3fed39b5 bffba1eb beb3e1b3 bf269cf2 3fe94fac 3e7b8d20 bf1adfd2 3ea7dbb9 3f4be5fa
arg axis none
arg dtype str float64
out float64 - : bfcdb8b84ef16f5a
case float32-as-float64/3x4-axis0
tol 0
in x float32 3,4 : 3feb6eb5 3f92301e bff01818 3fed39b5 bffba1eb beb3e1b3 bf269cf2 3fe94fac 3e7b8d20 bf1adfd2 3ea7dbb9 3f4be5fa
arg axis int 0
arg dtype str float64
out float64 4 : bfec6c9e4ff73aae 3fcf126840fefa5b 3fd99d6d23c5f6d0 4005865e2c3a348d
case float32-as-float64/3x4-axis1
tol 0
in x float32 3,4 : 3feb6eb5 3f92301e bff01818 3fed39b5 bffba1eb beb3e1b3 bf269cf2 3fe94fac 3e7b8d20 bf1adfd2 3ea7dbb9 3f4be5fa
arg axis int 1
arg dtype str float64
out float64 3 : c01d35eb2c5173e4 bfea38192d4c8950 bfa3de8a2e22df16
case float32-as-float64/3x4-axes0+1
tol 0
in x float32 3,4 : 3feb6eb5 3f92301e bff01818 3fed39b5 bffba1eb beb3e1b3 bf269cf2 3fe94fac 3e7b8d20 bf1adfd2 3ea7dbb9 3f4be5fa
arg axis ints 0,1
arg dtype str float64
out float64 - : bfcdb8b84ef16f5a
case float32-as-float64/3x4-axis1-keepdims
tol 0
in x float32 3,4 : 3feb6eb5 3f92301e bff01818 3fed39b5 bffba1eb beb3e1b3 bf269cf2 3fe94fac 3e7b8d20 bf1adfd2 3ea7dbb9 3f4be5fa
arg axis int 1
arg dtype str float64
arg keepdims bool 1
out float64 3,1 : c01d35eb2c5173e4 bfea38192d4c8950 bfa3de8a2e22df16
case int8-as-int8/3x4-all
tol 0
in x int8 3,4 : 127 -128 22 -75 11 60 20 87 -37 -13 96 -64
arg axis none
arg dtype str int8
out int8 - : 0
case int8-as-int8/3x4-axis0
tol 0
in x int8 3,4 : 127 -128 22 -75 11 60 20 87 -37 -13 96 -64
arg axis int 0
arg dtype str int8
out int8 4 : 23 0 0 64
case int8-as-int8/3x4-axis1
tol 0
in x int8 3,4 : 127 -128 22 -75 11 60 20 87 -37 -13 96 -64
arg axis int 1
arg dtype str int8
out int8 3 : 0 -16 0
case int8-as-int8/3x4-axes0+1
tol 0
in x int8 3,4 : 127 -128 22 -75 11 60 20 87 -37 -13 96 -64
arg axis ints 0,1
arg dtype str int8
out int8 - : 0
case int8-as-int8/3x4-axis1-keepdims
tol 0
in x int8 3,4 : 127 -128 22 -75 11 60 20 87 -37 -13 96 -64
arg axis int 1
arg dtype str int8
arg keepdims bool 1
out int8 3,1 : 0 -16 0
case int8-as-float32/3x4-all
tol 0
in x int8 3,4 : 127 -128 -48 37 48 96 -91 21 79 60 -15 93
arg axis none
arg dtype str float32
out float32 - : 62b642b2
case int8-as-float32/3x4-axis0
tol 0
in x int8 3,4 : 127 -128 -48 37 48 96 -91 21 79 60 -15 93
arg axis int 0
arg dtype str float32
out float32 4 : 48eb2600 c9340000 c77ff000 478d2280
case int8-as-float32/3x4-axis1
tol 0
in x int8 3,4 : 127 -128 -48 37 48 96 -91 21 79 60 -15 93
arg axis int 1
arg dtype str float32
out float32 3 : 4bdc4400 cb065e00 cac9ca98
case int8-as-float32/3x4-axes0+1
tol 0
in x int8 3,4 : 127 -128 -48 37 48 96 -91 21 79 60 -15 93
arg axis ints 0,1
arg dtype str float32
out float32 - : 62b642b2
case int8-as-float32/3x4-axis1-keepdims
tol 0
in x int8 3,4 : 127 -128 -48 37 48 96 -91 21 79 60 -15 93
arg axis int 1
arg dtype str float32
arg keepdims bool 1
out float32 3,1 : 4bdc4400 cb065e00 cac9ca98
case int64-as-int16/3x4-all
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 5 -98 2 -83 -31 62 -77 -4 -3 -75
arg axis none
arg dtype str int16
out int16 - : 0
case int64-as-int16/3x4-axis0
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 5 -98 2 -83 -31 62 -77 -4 -3 -75
arg axis int 0
arg dtype str int16
out int16 4 : 154 0 465 -3052
case int64-as-int16/3x4-axis1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 5 -98 2 -83 -31 62 -77 -4 -3 -75
arg axis int 1
arg dtype str int16
out int16 3 : 0 -8628 3764
case int64-as-int16/3x4-axes0+1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 5 -98 2 -83 -31 62 -77 -4 -3 -75
arg axis ints 0,1
arg dtype str int16
out int16 - : 0
case int64-as-int16/3x4-axis1-keepdims
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 5 -98 2 -83 -31 62 -77 -4 -3 -75
arg axis int 1
arg dtype str int16
arg keepdims bool 1
out int16 3,1 : 0 -8628 3764
case uint8-as-uint8/3x4-all
tol 0
in x uint8 3,4 : 255 0 63 37 44 29 68 67 37 93 62 36
arg axis none
arg dtype str uint8
out uint8 - : 0
case uint8-as-uint8/3x4-axis0
tol 0
in x uint8 3,4 : 255 0 63 37 44 29 68 67 37 93 62 36
arg axis int 0
arg dtype str uint8
out uint8 4 : 164 0 136 156
case uint8-as-uint8/3x4-axis1
tol 0
in x uint8 3,4 : 255 0 63 37 44 29 68 67 37 93 62 36
arg axis int 1
arg dtype str uint8
out uint8 3 : 0 208 56
case uint8-as-uint8/3x4-axes0+1
tol 0
in x uint8 3,4 : 255 0 63 37 44 29 68 67 37 93 62 36
arg axis ints 0,1
arg dtype str uint8
out uint8 - : 0
case uint8-as-uint8/3x4-axis1-keepdims
tol 0
in x uint8 3,4 : 255 0 63 37 44 29 68 67 37 93 62 36
arg axis int 1
arg dtype str uint8
arg keepdims bool 1
out uint8 3,1 : 0 208 56
case uint8-as-int32/3x4-all
tol 0
in x uint8 3,4 : 255 0 91 9 18 83 62 27 49 51 26 16
arg axis none
arg dtype str int32
out int32 - : 0
case uint8-as-int32/3x4-axis0
tol 0
in x uint8 3,4 : 255 0 91 9 18 83 62 27 49 51 26 16
arg axis int 0
arg dtype str int32
out int32 4 : 224910 0 146692 3888
case uint8-as-int32/3x4-axis1
tol 0
in x uint8 3,4 : 255 0 91 9 18 83 62 27 49 51 26 16
arg axis int 1
arg dtype str int32
out int32 3 : 0 2500956 1039584
case uint8-as-int32/3x4-axes0+1
tol 0
in x uint8 3,4 : 255 0 91 9 18 83 62 27 49 51 26 16
arg axis ints 0,1
arg dtype str int32
out int32 - : 0
case uint8-as-int32/3x4-axis1-keepdims
tol 0
in x uint8 3,4 : 255 0 91 9 18 83 62 27 49 51 26 16
arg axis int 1
arg dtype str int32
arg keepdims bool 1
out int32 3,1 : 0 2500956 1039584
case bool-as-bool/3x4-all
tol 0
in x bool 3,4 : 1 1 1 0 0 0 0 0 0 1 1 0
arg axis none
arg dtype str bool
out bool - : 0
case bool-as-bool/3x4-axis0
tol 0
in x bool 3,4 : 1 1 1 0 0 0 0 0 0 1 1 0
arg axis int 0
arg dtype str bool
out bool 4 : 0 0 0 0
case bool-as-bool/3x4-axis1
tol 0
in x bool 3,4 : 1 1 1 0 0 0 0 0 0 1 1 0
arg axis int 1
arg dtype str bool
out bool 3 : 0 0 0
case bool-as-bool/3x4-axes0+1
tol 0
in x bool 3,4 : 1 1 1 0 0 0 0 0 0 1 1 0
arg axis ints 0,1
arg dtype str bool
out bool - : 0
case bool-as-bool/3x4-axis1-keepdims
tol 0
in x bool 3,4 : 1 1 1 0 0 0 0 0 0 1 1 0
arg axis int 1
arg dtype str bool
arg keepdims bool 1
out bool 3,1 : 0 0 0
case bool-as-uint8/3x4-all
tol 0
in x bool 3,4 : 0 1 1 0 1 1 1 0 1 1 1 1
arg axis none
arg dtype str uint8
out uint8 - : 0
case bool-as-uint8/3x4-axis0
tol 0
in x bool 3,4 : 0 1 1 0 1 1 1 0 1 1 1 1
arg axis int 0
arg dtype str uint8
out uint8 4 : 0 1 1 0
case bool-as-uint8/3x4-axis1
tol 0
in x bool 3,4 : 0 1 1 0 1 1 1 0 1 1 1 1
arg axis int 1
arg dtype str uint8
out uint8 3 : 0 0 1
case bool-as-uint8/3x4-axes0+1
tol 0
in x bool 3,4 : 0 1 1 0 1 1 1 0 1 1 1 1
arg axis ints 0,1
arg dtype str uint8
out uint8 - : 0
case bool-as-uint8/3x4-axis1-keepdims
tol 0
in x bool 3,4 : 0 1 1 0 1 1 1 0 1 1 1 1
arg axis int 1
arg dtype str uint8
arg keepdims bool 1
out uint8 3,1 : 0 0 1
case int8-as-uint64/3x4-all
tol 0
in x int8 3,4 : 127 -128 98 -47 13 -33 58 -33 7 24 -67 12
arg axis none
arg dtype str uint64
out uint64 - : 10142460321467121664
case int8-as-uint64/3x4-axis0
tol 0
in x int8 3,4 : 127 -128 98 -47 13 -33 58 -33 7 24 -67 12
arg axis int 0
arg dtype str uint64
out uint64 4 : 11557 101376 18446744073709170788 18612
case int8-as-uint64/3x4-axis1
tol 0
in x int8 3,4 : 127 -128 98 -47 13 -33 58 -33 7 24 -67 12
arg axis int 1
arg dtype str uint64
out uint64 3 : 74875136 821106 18446744073709416544
case int8-as-uint64/3x4-axes0+1
tol 0
in x int8 3,4 : 127 -128 98 -47 13 -33 58 -33 7 24 -67 12
arg axis ints 0,1
arg dtype str uint64
out uint64 - : 10142460321467121664
case int8-as-uint64/3x4-axis1-keepdims
tol 0
in x int8 3,4 : 127 -128 98 -47 13 -33 58 -33 7 24 -67 12
arg axis int 1
arg dtype str uint64
arg keepdims bool 1
out uint64 3,1 : 74875136 821106 18446744073709416544
case float64-as-int64/3x4-all
tol 0
in x float64 3,4 : 3ff9e7f5d7061160 3fe431fc5993314c 3fe75c4652faa884 bfea9bfd9e233138 bffe5b46b418d81a bfe3f4a0fbc4fed4 bfed1ad5797b9974 bfc67538163bdbe0 bff5c0f24a279694 3ff7f36caba039cc bfcfb467a23ae760 3ff8f6b7cc0af31a
arg axis none
arg dtype str int64
out int64 - : 0
case float64-as-int64/3x4-axis0
tol 0
in x float64 3,4 : 3ff9e7f5d7061160 3fe431fc5993314c 3fe75c4652faa884 bfea9bfd9e233138 bffe5b46b418d81a bfe3f4a0fbc4fed4 bfed1ad5797b9974 bfc67538163bdbe0 bff5c0f24a279694 3ff7f36caba039cc bfcfb467a23ae760 3ff8f6b7cc0af31a
arg axis int 0
arg dtype str int64
out int64 4 : 1 0 0 0
case float64-as-int64/3x4-axis1
tol 0
in x float64 3,4 : 3ff9e7f5d7061160 3fe431fc5993314c 3fe75c4652faa884 bfea9bfd9e233138 bffe5b46b418d81a bfe3f4a0fbc4fed4 bfed1ad5797b9974 bfc67538163bdbe0 bff5c0f24a279694 3ff7f36caba039cc bfcfb467a23ae760 3ff8f6b7cc0af31a
arg axis int 1
arg dtype str int64
out int64 3 : 0 0 0
case float64-as-int64/3x4-axes0+1
tol 0
in x float64 3,4 : 3ff9e7f5d7061160 3fe431fc5993314c 3fe75c4652faa884 bfea9bfd9e233138 bffe5b46b418d81a bfe3f4a0fbc4fed4 bfed1ad5797b9974 bfc67538163bdbe0 bff5c0f24a279694 3ff7f36caba039cc bfcfb467a23ae760 3ff8f6b7cc0af31a
arg axis ints 0,1
arg dtype str int64
out int64 - : 0
case float64-as-int64/3x4-axis1-keepdims
tol 0
in x float64 3,4 : 3ff9e7f5d7061160 3fe431fc5993314c 3fe75c4652faa884 bfea9bfd9e233138 bffe5b46b418d81a bfe3f4a0fbc4fed4 bfed1ad5797b9974 bfc67538163bdbe0 bff5c0f24a279694 3ff7f36caba039cc bfcfb467a23ae760 3ff8f6b7cc0af31a
arg axis int 1
arg dtype str int64
arg keepdims bool 1
out int64 3,1 : 0 0 0
case float32-as-bool/3x4-all
tol 0
in x float32 3,4 : be24ee30 3f2c8efd be219d89 3ff61e9e 3f435d6a be158088 bf16d202 bf0cb52d 3e26f8c0 3f855da8 bfdfad0c 3d711d4b
arg axis none
arg dtype str bool
out bool - : 1
case float32-as-bool/3x4-axis0
tol 0
in x float32 3,4 : be24ee30 3f2c8efd be219d89 3ff61e9e 3f435d6a be158088 bf16d202 bf0cb52d 3e26f8c0 3f855da8 bfdfad0c 3d711d4b
arg axis int 0
arg dtype str bool
out bool 4 : 1 1 1 1
case float32-as-bool/3x4-axis1
tol 0
in x float32 3,4 : be24ee30 3f2c8efd be219d89 3ff61e9e 3f435d6a be158088 bf16d202 bf0cb52d 3e26f8c0 3f855da8 bfdfad0c 3d711d4b
arg axis int 1
arg dtype str bool
out bool 3 : 1 1 1
case float32-as-bool/3x4-axes0+1
tol 0
in x float32 3,4 : be24ee30 3f2c8efd be219d89 3ff61e9e 3f435d6a be158088 bf16d202 bf0cb52d 3e26f8c0 3f855da8 bfdfad0c 3d711d4b
arg axis ints 0,1
arg dtype str bool
out bool - : 1
case float32-as-bool/3x4-axis1-keepdims
tol 0
in x float32 3,4 : be24ee30 3f2c8efd be219d89 3ff61e9e 3f435d6a be158088 bf16d202 bf0cb52d 3e26f8c0 3f855da8 bfdfad0c 3d711d4b
arg axis int 1
arg dtype str bool
arg keepdims bool 1
out bool 3,1 : 1 1 1
case int32-as-bool/3x4-all
tol 0
in x int32 3,4 : 2147483647 -2147483648 -6 3 34 63 78 -19 1 21 100 28
arg axis none
arg dtype str bool
out bool - : 1
case int32-as-bool/3x4-axis0
tol 0
in x int32 3,4 : 2147483647 -2147483648 -6 3 34 63 78 -19 1 21 100 28
arg axis int 0
arg dtype str bool
out bool 4 : 1 1 1 1
case int32-as-bool/3x4-axis1
tol 0
in x int32 3,4 : 2147483647 -2147483648 -6 3 34 63 78 -19 1 21 100 28
arg axis int 1
arg dtype str bool
out bool 3 : 1 1 1
case int32-as-bool/3x4-axes0+1
tol 0
in x int32 3,4 : 2147483647 -2147483648 -6 3 34 63 78 -19 1 21 100 28
arg axis ints 0,1
arg dtype str bool
out bool - : 1
case int32-as-bool/3x4-axis1-keepdims
tol 0
in x int32 3,4 : 2147483647 -2147483648 -6 3 34 63 78 -19 1 21 100 28
arg axis int 1
arg dtype str bool
arg keepdims bool 1
out bool 3,1 : 1 1 1
case complex128/n1
tol 0
in x complex128 1 : bff88aa77bde1a40 bfdb8df25c319578
out complex128 - : bff88aa77bde1a40 bfdb8df25c319578
case complex128/n2
tol 0
in x complex128 2 : bff209cbf2510d68 3fd982d2dbe4f788 bfdf9b98502c00e0 bff1adc01d86f242
out complex128 - : 3fefe93753980530 3ff0c7f24985169b
case complex128/n9
tol 0
in x complex128 9 : bfe29f006147db44 3fd9b8dfc3217568 bff9c4fa06615294 bfed5b6ff68436e0 bff3830c0b6e8322 bfe8cfd1b3904abc bfef91fd8fb50558 3fe07ea12851840c bfe020e4b6661558 3fffd49c1bcb6dbc bff0a49a7fd634a0 bfd7593b0f4413e8 3fd10916326e18a0 bff06598b271a2f0 3ff97660c468ce56 3ff5c0322c67108a 3fe8d5c296f5029c bfe022c84ad637a4
out complex128 - : c0162b6c69c5a908 c0201fe88d7993ad
case complex128/n0
tol 0
in x complex128 0 :
out complex128 - : 3ff0000000000000 0000000000000000
case complex128/3x4/axis-all
tol 0
in x complex128 3,4 : bff6a255620187fa 3ffa13f03c65bce0 bfe014682ef433e0 bffc2d94df59b5e8 3feded45851430f8 bfd848707e3454a8 3ff492414ba75d76 bfc314d7988a8530 3ffd54e9661a0588 3ffbbb5f59f36500 bfb693d5748d6a00 3ffe390605567638 bfdcc5da1ff89e50 bff63be40b40d406 3fa03dd296274d40 3ffe224227ab3428 3ff2770d260590e2 bffffe307c715c10 3ff60af25aa6cd42 bfec6b73d1ed3814 3ffc1d8b2e5b3e48 3fef91a1e29c777c 3ff0cbaedda8dd78 3fedf7f64520590c
arg axis none
out complex128 - : c0361a13a997a760 4086b5204eef66ae
case complex128/3x4/axis-axis0
tol 0
in x complex128 3,4 : bff6a255620187fa 3ffa13f03c65bce0 bfe014682ef433e0 bffc2d94df59b5e8 3feded45851430f8 bfd848707e3454a8 3ff492414ba75d76 bfc314d7988a8530 3ffd54e9661a0588 3ffbbb5f59f36500 bfb693d5748d6a00 3ffe390605567638 bfdcc5da1ff89e50 bff63be40b40d406 3fa03dd296274d40 3ffe224227ab3428 3ff2770d260590e2 bffffe307c715c10 3ff60af25aa6cd42 bfec6b73d1ed3814 3ffc1d8b2e5b3e48 3fef91a1e29c777c 3ff0cbaedda8dd78 3fedf7f64520590c
arg axis int 0
out complex128 4 : c014b9a1777273dc 4026e7d8066f9730 400f832597eb43db c010598e8cf73293 bfe1a5f7bf812d4a c00759cf9a1166c8 bffecff8a2349c38 4006b44b7a3fe8f1
case complex128/3x4/axis-axis1
tol 0
in x complex128 3,4 : bff6a255620187fa 3ffa13f03c65bce0 bfe014682ef433e0 bffc2d94df59b5e8 3feded45851430f8 bfd848707e3454a8 3ff492414ba75d76 bfc314d7988a8530 3ffd54e9661a0588 3ffbbb5f59f36500 bfb693d5748d6a00 3ffe390605567638 bfdcc5da1ff89e50 bff63be40b40d406 3fa03dd296274d40 3ffe224227ab3428 3ff2770d260590e2 bffffe307c715c10 3ff60af25aa6cd42 bfec6b73d1ed3814 3ffc1d8b2e5b3e48 3fef91a1e29c777c 3ff0cbaedda8dd78 3fedf7f64520590c
arg axis int 1
out complex128 3 : 40149c3269da7e49 bfd51f4e0967ce36 c017f9fec9641dd1 40275a1a38567c16 4023ed19d05eeb8a c00fd3cad6834537
case complex128/3x4/axis-axis-1
tol 0
in x complex128 3,4 : bff6a255620187fa 3ffa13f03c65bce0 bfe014682ef433e0 bffc2d94df59b5e8 3feded45851430f8 bfd848707e3454a8 3ff492414ba75d76 bfc314d7988a8530 3ffd54e9661a0588 3ffbbb5f59f36500 bfb693d5748d6a00 3ffe390605567638 bfdcc5da1ff89e50 bff63be40b40d406 3fa03dd296274d40 3ffe224227ab3428 3ff2770d260590e2 bffffe307c715c10 3ff60af25aa6cd42 bfec6b73d1ed3814 3ffc1d8b2e5b3e48 3fef91a1e29c777c 3ff0cbaedda8dd78 3fedf7f64520590c
arg axis int -1
out complex128 3 : 40149c3269da7e49 bfd51f4e0967ce36 c017f9fec9641dd1 40275a1a38567c16 4023ed19d05eeb8a c00fd3cad6834537
case complex128/3x4/axis-axes0+1
tol 0
in x complex128 3,4 : bff6a255620187fa 3ffa13f03c65bce0 bfe014682ef433e0 bffc2d94df59b5e8 3feded45851430f8 bfd848707e3454a8 3ff492414ba75d76 bfc314d7988a8530 3ffd54e9661a0588 3ffbbb5f59f36500 bfb693d5748d6a00 3ffe390605567638 bfdcc5da1ff89e50 bff63be40b40d406 3fa03dd296274d40 3ffe224227ab3428 3ff2770d260590e2 bffffe307c715c10 3ff60af25aa6cd42 bfec6b73d1ed3814 3ffc1d8b2e5b3e48 3fef91a1e29c777c 3ff0cbaedda8dd78 3fedf7f64520590c
arg axis ints 0,1
out complex128 - : c0361a13a997a760 4086b5204eef66ae
case complex128/2x3x4/axis-all
tol 0
in x complex128 2,3,4 : bff4ac3df438ddf0 bfc6c69100c3a200 3ffca9df33a5ef30 bffa0f9065c29696 bfdc2dcc6692a018 3fd3bb18ba083ed0 3f8198dc8a1b1700 3fed30073aaca740 bff3f77cbdecacd8 bff1fc3831310790 bff68ecc2f020b4c bf9da11717472480 3fc1b9699268da30 bfdd2e68a3a67d38 3feeaa0e408d4dc0 3ff82c8afbc3cf5a bff473f86a1ae4c2 bffcb59852d06482 bff9371db9ad7e1a 3fcd9ecd7ce9f730 3ffcbd5187861b6e 3fee261c426f7e9c 3ffbfa915c734d32 3ff3c4515d9288d8 3fd341801cdfe100 bffa06216da63df0 bfc0d0a6daad4590 bffe55912c68c77e bff8a99d0260017c 3ffe4ff5f558ff62 bffcc71f8a75eed4 3ff941b93c35def8 bffb1e8a47231ac6 bfe8385234bb815c 3fd0de9ff0813798 bfde8d6261b9b880 bfeeb7462e72f404 3fe1b0d86a841a28 bfd46a191e16b9c8 3fd08cd9c0212bd8 bfb5d6fe56fda1a0 3ffdde48abf89474 bfed8cad102962ec bff0f8ba255c24a4 3fbf5e34de0f9540 3ffa8fac4286bb50 3ffd0cedf372a75c 3ff3db64d51f750a
arg axis none
out complex128 - : 40a4b2fac0e01272 40a61ebb0192bce0
case complex128/2x3x4/axis-axis0
tol 0
in x complex128 2,3,4 : bff4ac3df438ddf0 bfc6c69100c3a200 3ffca9df33a5ef30 bffa0f9065c29696 bfdc2dcc6692a018 3fd3bb18ba083ed0 3f8198dc8a1b1700 3fed30073aaca740 bff3f77cbdecacd8 bff1fc3831310790 bff68ecc2f020b4c bf9da11717472480 3fc1b9699268da30 bfdd2e68a3a67d38 3feeaa0e408d4dc0 3ff82c8afbc3cf5a bff473f86a1ae4c2 bffcb59852d06482 bff9371db9ad7e1a 3fcd9ecd7ce9f730 3ffcbd5187861b6e 3fee261c426f7e9c 3ffbfa915c734d32 3ff3c4515d9288d8 3fd341801cdfe100 bffa06216da63df0 bfc0d0a6daad4590 bffe55912c68c77e bff8a99d0260017c 3ffe4ff5f558ff62 bffcc71f8a75eed4 3ff941b93c35def8 bffb1e8a47231ac6 bfe8385234bb815c 3fd0de9ff0813798 bfde8d6261b9b880 bfeeb7462e72f404 3fe1b0d86a841a28 bfd46a191e16b9c8 3fd08cd9c0212bd8 bfb5d6fe56fda1a0 3ffdde48abf89474 bfed8cad102962ec bff0f8ba255c24a4 3fbf5e34de0f9540 3ffa8fac4286bb50 3ffd0cedf372a75c 3ff3db64d51f750a
arg axis int 0
out complex128 3,4 : bfe5b36ed5c8a8a2 40006244159384e9 c00a964198dce2aa c00975afdac632a6 3fb83805a0324280 bff4f3205e7ec226 bff748c52ccd3e1c bffa0817827ad1ca 3ff43aed5e8f566a 4006cc5a8fc78029 bfd8aafa728aa137 3fe54b0f452a63a4 3fbe81046ac2b33e 3fe0746eae176d5a bfe648a701c16a48 bfcdf7f5fd33c542 400bab5760dbd26b c001ddab355a8e0e 3ffb3634e22d884c 3ff753d53c4f540e bff580d33d0d6be9 4008c74860dc6871 3ffa449732bdd047 4011a73fd15f708a
case complex128/2x3x4/axis-axis1
tol 0
in x complex128 2,3,4 : bff4ac3df438ddf0 bfc6c69100c3a200 3ffca9df33a5ef30 bffa0f9065c29696 bfdc2dcc6692a018 3fd3bb18ba083ed0 3f8198dc8a1b1700 3fed30073aaca740 bff3f77cbdecacd8 bff1fc3831310790 bff68ecc2f020b4c bf9da11717472480 3fc1b9699268da30 bfdd2e68a3a67d38 3feeaa0e408d4dc0 3ff82c8afbc3cf5a bff473f86a1ae4c2 bffcb59852d06482 bff9371db9ad7e1a 3fcd9ecd7ce9f730 3ffcbd5187861b6e 3fee261c426f7e9c 3ffbfa915c734d32 3ff3c4515d9288d8 3fd341801cdfe100 bffa06216da63df0 bfc0d0a6daad4590 bffe55912c68c77e bff8a99d0260017c 3ffe4ff5f558ff62 bffcc71f8a75eed4 3ff941b93c35def8 bffb1e8a47231ac6 bfe8385234bb815c 3fd0de9ff0813798 bfde8d6261b9b880 bfeeb7462e72f404 3fe1b0d86a841a28 bfd46a191e16b9c8 3fd08cd9c0212bd8 bfb5d6fe56fda1a0 3ffdde48abf89474 bfed8cad102962ec bff0f8ba255c24a4 3fbf5e34de0f9540 3ffa8fac4286bb50 3ffd0cedf372a75c 3ff3db64d51f750a
arg axis int 1
out complex128 2,4 : 3ff32f2791f9873e c012b2e026da466a 400c484e2f7c00f2 c01087e04c6d6dde bfb61d1dcc6c5f62 3fe0649625a9ad38 c00bee250c346578 bfc21459a1e4e678 c0124a7e34439e07 c00bba0e03647d04 3fd9dde13818aa5c 3ff667a48a73c775 4011f21c85f05e13 3fd8f9a2ccef3918 3ff80acff4dfa0d2 bff8da5263812a33
case complex128/2x3x4/axis-axis2
tol 0
in x complex128 2,3,4 : bff4ac3df438ddf0 bfc6c69100c3a200 3ffca9df33a5ef30 bffa0f9065c29696 bfdc2dcc6692a018 3fd3bb18ba083ed0 3f8198dc8a1b1700 3fed30073aaca740 bff3f77cbdecacd8 bff1fc3831310790 bff68ecc2f020b4c bf9da11717472480 3fc1b9699268da30 bfdd2e68a3a67d38 3feeaa0e408d4dc0 3ff82c8afbc3cf5a bff473f86a1ae4c2 bffcb59852d06482 bff9371db9ad7e1a 3fcd9ecd7ce9f730 3ffcbd5187861b6e 3fee261c426f7e9c 3ffbfa915c734d32 3ff3c4515d9288d8 3fd341801cdfe100 bffa06216da63df0 bfc0d0a6daad4590 bffe55912c68c77e bff8a99d0260017c 3ffe4ff5f558ff62 bffcc71f8a75eed4 3ff941b93c35def8 bffb1e8a47231ac6 bfe8385234bb815c 3fd0de9ff0813798 bfde8d6261b9b880 bfeeb7462e72f404 3fe1b0d86a841a28 bfd46a191e16b9c8 3fd08cd9c0212bd8 bfb5d6fe56fda1a0 3ffdde48abf89474 bfed8cad102962ec bff0f8ba255c24a4 3fbf5e34de0f9540 3ffa8fac4286bb50 3ffd0cedf372a75c 3ff3db64d51f750a
arg axis int 2
out complex128 2,3 : 3ff74640a2ba18d1 3fe0f716729e6938 3ffc9b23224e8b2e 3fee0803ff47203d c013f21502c8fbde 402ccd431bf5c602 bff66f97bb3d1d28 403251c5732480ff 3fc03f729e7f839c 3fdc5349369a0528 3ff6339bad1a4872 40230a8c0198de48
case complex128/2x3x4/axis-axes0+2
tol 0
in x complex128 2,3,4 : bff4ac3df438ddf0 bfc6c69100c3a200 3ffca9df33a5ef30 bffa0f9065c29696 bfdc2dcc6692a018 3fd3bb18ba083ed0 3f8198dc8a1b1700 3fed30073aaca740 bff3f77cbdecacd8 bff1fc3831310790 bff68ecc2f020b4c bf9da11717472480 3fc1b9699268da30 bfdd2e68a3a67d38 3feeaa0e408d4dc0 3ff82c8afbc3cf5a bff473f86a1ae4c2 bffcb59852d06482 bff9371db9ad7e1a 3fcd9ecd7ce9f730 3ffcbd5187861b6e 3fee261c426f7e9c 3ffbfa915c734d32 3ff3c4515d9288d8 3fd341801cdfe100 bffa06216da63df0 bfc0d0a6daad4590 bffe55912c68c77e bff8a99d0260017c 3ffe4ff5f558ff62 bffcc71f8a75eed4 3ff941b93c35def8 bffb1e8a47231ac6 bfe8385234bb815c 3fd0de9ff0813798 bfde8d6261b9b880 bfeeb7462e72f404 3fe1b0d86a841a28 bfd46a191e16b9c8 3fd08cd9c0212bd8 bfb5d6fe56fda1a0 3ffdde48abf89474 bfed8cad102962ec bff0f8ba255c24a4 3fbf5e34de0f9540 3ffa8fac4286bb50 3ffd0cedf372a75c 3ff3db64d51f750a
arg axis ints 0,2
out complex128 3 : c027810b1de29a76 4039e7ab0764fc1f bfc81dc715272fde 3fed2215ea113e6d c06200c795c65e42 c03b7dac2d13f478
case complex128/2x3x4/axis-axes1+2
tol 0
in x complex128 2,3,4 : bff4ac3df438ddf0 bfc6c69100c3a200 3ffca9df33a5ef30 bffa0f9065c29696 bfdc2dcc6692a018 3fd3bb18ba083ed0 3f8198dc8a1b1700 3fed30073aaca740 bff3f77cbdecacd8 bff1fc3831310790 bff68ecc2f020b4c bf9da11717472480 3fc1b9699268da30 bfdd2e68a3a67d38 3feeaa0e408d4dc0 3ff82c8afbc3cf5a bff473f86a1ae4c2 bffcb59852d06482 bff9371db9ad7e1a 3fcd9ecd7ce9f730 3ffcbd5187861b6e 3fee261c426f7e9c 3ffbfa915c734d32 3ff3c4515d9288d8 3fd341801cdfe100 bffa06216da63df0 bfc0d0a6daad4590 bffe55912c68c77e bff8a99d0260017c 3ffe4ff5f558ff62 bffcc71f8a75eed4 3ff941b93c35def8 bffb1e8a47231ac6 bfe8385234bb815c 3fd0de9ff0813798 bfde8d6261b9b880 bfeeb7462e72f404 3fe1b0d86a841a28 bfd46a191e16b9c8 3fd08cd9c0212bd8 bfb5d6fe56fda1a0 3ffdde48abf89474 bfed8cad102962ec bff0f8ba255c24a4 3fbf5e34de0f9540 3ffa8fac4286bb50 3ffd0cedf372a75c 3ff3db64d51f750a
arg axis ints 1,2
out complex128 2 : c045e6036530e66c 4032c1105236cc14 c03bba6322ab4ade c05321558c39f7d2
case complex128/2x3x4/axis-axes0+1
tol 0
in x complex128 2,3,4 : bff4ac3df438ddf0 bfc6c69100c3a200 3ffca9df33a5ef30 bffa0f9065c29696 bfdc2dcc6692a018 3fd3bb18ba083ed0 3f8198dc8a1b1700 3fed30073aaca740 bff3f77cbdecacd8 bff1fc3831310790 bff68ecc2f020b4c bf9da11717472480 3fc1b9699268da30 bfdd2e68a3a67d38 3feeaa0e408d4dc0 3ff82c8afbc3cf5a bff473f86a1ae4c2 bffcb59852d06482 bff9371db9ad7e1a 3fcd9ecd7ce9f730 3ffcbd5187861b6e 3fee261c426f7e9c 3ffbfa915c734d32 3ff3c4515d9288d8 3fd341801cdfe100 bffa06216da63df0 bfc0d0a6daad4590 bffe55912c68c77e bff8a99d0260017c 3ffe4ff5f558ff62 bffcc71f8a75eed4 3ff941b93c35def8 bffb1e8a47231ac6 bfe8385234bb815c 3fd0de9ff0813798 bfde8d6261b9b880 bfeeb7462e72f404 3fe1b0d86a841a28 bfd46a191e16b9c8 3fd08cd9c0212bd8 bfb5d6fe56fda1a0 3ffdde48abf89474 bfed8cad102962ec bff0f8ba255c24a4 3fbf5e34de0f9540 3ffa8fac4286bb50 3ffd0cedf372a75c 3ff3db64d51f750a
arg axis ints 0,1
out complex128 4 : c035af3c83370103 40313875fe2d9155 401cdd0efc8bcd50 400a3dd9d958ef81 bfe2cc711560d5a0 40021de4ba963ea5 c015dcb57d7c50ff 4014d7d41d6c2650
case complex128/keepdims
tol 0
in x complex128 3,4 : 3fe2b410c61eb778 bfff9f2f4a4344b8 3ff48e14aaaff33a bff4ae4c87f874c4 3ff1293292391b70 3ff0a03b1901e1ba 3fd26e65ce388f30 bfd914ab06616378 3ffae955832f21d0 3ff63712ac524c8c 3fdf4006d2723370 bffcfef737dce648 bfff74e9f86dea08 bffceaa49ecc84ee bfe60b51ff784b24 3fbe17e9c74251a0 3fcc1c5feb6ba1b0 bfb45c2a8cb92e60 3fc08d298463cfc0 bff3b43d5a105e1a bffeb1b4d7b3c6b8 3ff06030a6782546 bffd3d36107d618a bfe0d575d0a6a924
arg axis int 0
arg keepdims bool 1
out complex128 1,4 : 3fe3cc71796ac784 bfeb24d23b41db5b c00eedece64a1967 3ffbac2caed2dee1 401211e18f592718 401d9b5118d886f3 3fdc0b3e77011ffc bfde67afc6f80cf8
case complex64/n1
tol 0
in x complex64 1 : 3fe78521 beba8f78
out complex64 - : 3fe78521 beba8f78
case complex64/n2
tol 0
in x complex64 2 : 3fb9630b 3f80a01d be969235 3e9ae013
out complex64 - : bf3adad0 3e120248
case complex64/n9
tol 0
in x complex64 9 : bfb5ddbe bf8523cd 3da41cff bfc3d870 3fac4c27 be6abda6 bf813820 3f3ab2d5 bf61a1e3 3fb7c305 bffa5abd bfc2216e bf997f7d 3fe51db4 3ef54e2d 3fb3c788 3fcf1904 3fd74a3d
out complex64 - : c2a02baa 42ec5003
case complex64/n0
tol 0
in x complex64 0 :
out complex64 - : 3f800000 00000000
case complex64/3x4/axis-all
tol 0
in x complex64 3,4 : 3dc4fe1b 3fc24ecf 3faf9584 3f532a0b bfdba19f be89cb94 3f07d754 3f1a40bd 3f47b6a1 3fb9f853 bf7171a3 3f86f3d0 beb0eb09 bfacc8d6 3e1bdd4b be7ae7d4 bfe23079 3fcc2792 3fefb96d be45d777 3e10050a bfc8e60c 3d76c88e bd1ab942
arg axis none
out complex64 - : 3f9a3fff 3f867f10
case complex64/3x4/axis-axis0
tol 0
in x complex64 3,4 : 3dc4fe1b 3fc24ecf 3faf9584 3f532a0b bfdba19f be89cb94 3f07d754 3f1a40bd 3f47b6a1 3fb9f853 bf7171a3 3f86f3d0 beb0eb09 bfacc8d6 3e1bdd4b be7ae7d4 bfe23079 3fcc2792 3fefb96d be45d777 3e10050a bfc8e60c 3d76c88e bd1ab942
arg axis int 0
out complex64 4 : 3fd39778 c0b79b57 c07b0c52 3fd5b58f 40741213 bcb07360 3c49c386 bc332b82
case complex64/3x4/axis-axis1
tol 0
in x complex64 3,4 : 3dc4fe1b 3fc24ecf 3faf9584 3f532a0b bfdba19f be89cb94 3f07d754 3f1a40bd 3f47b6a1 3fb9f853 bf7171a3 3f86f3d0 beb0eb09 bfacc8d6 3e1bdd4b be7ae7d4 bfe23079 3fcc2792 3fefb96d be45d777 3e10050a bfc8e60c 3d76c88e bd1ab942
arg axis int 1
out complex64 3 : 40587244 be995690 3f4d9835 3ef7c386 3ef84b72 3e05c3b8
case complex64/3x4/axis-axis-1
tol 0
in x complex64 3,4 : 3dc4fe1b 3fc24ecf 3faf9584 3f532a0b bfdba19f be89cb94 3f07d754 3f1a40bd 3f47b6a1 3fb9f853 bf7171a3 3f86f3d0 beb0eb09 bfacc8d6 3e1bdd4b be7ae7d4 bfe23079 3fcc2792 3fefb96d be45d777 3e10050a bfc8e60c 3d76c88e bd1ab942
arg axis int -1
out complex64 3 : 40587244 be995690 3f4d9835 3ef7c386 3ef84b72 3e05c3b8
case complex64/3x4/axis-axes0+1
tol 0
in x complex64 3,4 : 3dc4fe1b 3fc24ecf 3faf9584 3f532a0b bfdba19f be89cb94 3f07d754 3f1a40bd 3f47b6a1 3fb9f853 bf7171a3 3f86f3d0 beb0eb09 bfacc8d6 3e1bdd4b be7ae7d4 bfe23079 3fcc2792 3fefb96d be45d777 3e10050a bfc8e60c 3d76c88e bd1ab942
arg axis ints 0,1
out complex64 - : 3f9a3fff 3f867f10
case complex64/2x3x4/axis-all
tol 0
in x complex64 2,3,4 : 3f5c6fc4 3f5812a5 3fe45820 bf42ca5c bfbf2f5b be9502cf 3f046683 3ffdc853 bdf428e0 3fd688f4 bc65c3ac bfe391f2 bd565d7c 3f47473b bf915df1 bcb450aa bf92e8f2 3e7d2829 bfdc2dc5 3eb3d6db 3fb57a26 3f8f86c9 bf8a9c1c bfb5ff62 3f46fc4f bf81177b bf7c4625 be8f59e4 3fb7dcf6 bec8e131 bfefa3c5 bfbdc461 3cbdc528 bf07ff70 bf41193e 3dc6ad14 bfff82c8 3ff74e79 bfa53f7c bf8dbe7a bf5bbbb2 3f52720c 3f334cdb bfb1eeab beef2fa0 3fd05bb5 3e1280f2 bfeeea72
arg axis none
out complex64 - : c4d373a2 c5ca06e1
case complex64/2x3x4/axis-axis0
tol 0
in x complex64 2,3,4 : 3f5c6fc4 3f5812a5 3fe45820 bf42ca5c bfbf2f5b be9502cf 3f046683 3ffdc853 bdf428e0 3fd688f4 bc65c3ac bfe391f2 bd565d7c 3f47473b bf915df1 bcb450aa bf92e8f2 3e7d2829 bfdc2dc5 3eb3d6db 3fb57a26 3f8f86c9 bf8a9c1c bfb5ff62 3f46fc4f bf81177b bf7c4625 be8f59e4 3fb7dcf6 bec8e131 bfefa3c5 bfbdc461 3cbdc528 bf07ff70 bf41193e 3dc6ad14 bfff82c8 3ff74e79 bfa53f7c bf8dbe7a bf5bbbb2 3f52720c 3f334cdb bfb1eeab beef2fa0 3fd05bb5 3e1280f2 bfeeea72
arg axis int 0
out complex64 3,4 : 3fc2a110 be5976c8 bffc4a2d 3e802e54 c0109eb2 3e2bfe32 3ffc4ebe c08f517f 3f633b94 3dd13958 3e3b71b0 3fab7ae4 bfb32386 bfd3d720 3fb88c7d 3fa49cf3 3f482b0d bf93ede8 bf376cfe 4028c792 c01f34a0 3fe45bc0 c033c475 3fe8ae50
case complex64/2x3x4/axis-axis1
tol 0
in x complex64 2,3,4 : 3f5c6fc4 3f5812a5 3fe45820 bf42ca5c bfbf2f5b be9502cf 3f046683 3ffdc853 bdf428e0 3fd688f4 bc65c3ac bfe391f2 bd565d7c 3f47473b bf915df1 bcb450aa bf92e8f2 3e7d2829 bfdc2dc5 3eb3d6db 3fb57a26 3f8f86c9 bf8a9c1c bfb5ff62 3f46fc4f bf81177b bf7c4625 be8f59e4 3fb7dcf6 bec8e131 bfefa3c5 bfbdc461 3cbdc528 bf07ff70 bf41193e 3dc6ad14 bfff82c8 3ff74e79 bfa53f7c bf8dbe7a bf5bbbb2 3f52720c 3f334cdb bfb1eeab beef2fa0 3fd05bb5 3e1280f2 bfeeea72
arg axis int 1
out complex64 2,4 : 3fb46bda bff54139 405ebdcc 409e8233 3fdbfd9c bfa48072 c0284106 404e51d2 3f4d95f2 bd5181b0 3f3347e2 bf7d7580 c099d3d4 c0a3120e 40f1b332 bf6066fc
case complex64/2x3x4/axis-axis2
tol 0
in x complex64 2,3,4 : 3f5c6fc4 3f5812a5 3fe45820 bf42ca5c bfbf2f5b be9502cf 3f046683 3ffdc853 bdf428e0 3fd688f4 bc65c3ac bfe391f2 bd565d7c 3f47473b bf915df1 bcb450aa bf92e8f2 3e7d2829 bfdc2dc5 3eb3d6db 3fb57a26 3f8f86c9 bf8a9c1c bfb5ff62 3f46fc4f bf81177b bf7c4625 be8f59e4 3fb7dcf6 bec8e131 bfefa3c5 bfbdc461 3cbdc528 bf07ff70 bf41193e 3dc6ad14 bfff82c8 3ff74e79 bfa53f7c bf8dbe7a bf5bbbb2 3f52720c 3f334cdb bfb1eeab beef2fa0 3fd05bb5 3e1280f2 bfeeea72
arg axis int 2
out complex64 2,3 : 400e23d0 c0de3dcb 3eca1375 c0278c46 c0242004 c0c4a875 409061cc bf89ca30 3e8ccf12 3ff209f0 beb0b814 40bb59bb
case complex64/2x3x4/axis-axes0+2
tol 0
in x complex64 2,3,4 : 3f5c6fc4 3f5812a5 3fe45820 bf42ca5c bfbf2f5b be9502cf 3f046683 3ffdc853 bdf428e0 3fd688f4 bc65c3ac bfe391f2 bd565d7c 3f47473b bf915df1 bcb450aa bf92e8f2 3e7d2829 bfdc2dc5 3eb3d6db 3fb57a26 3f8f86c9 bf8a9c1c bfb5ff62 3f46fc4f bf81177b bf7c4625 be8f59e4 3fb7dcf6 bec8e131 bfefa3c5 bfbdc461 3cbdc528 bf07ff70 bf41193e 3dc6ad14 bfff82c8 3ff74e79 bfa53f7c bf8dbe7a bf5bbbb2 3f52720c 3f334cdb bfb1eeab beef2fa0 3fd05bb5 3e1280f2 bfeeea72
arg axis ints 0,2
out complex64 3 : 4022d92c c206e7d5 40a1e24b 3cd7b880 4213765d c14e4983
case complex64/2x3x4/axis-axes1+2
tol 0
in x complex64 2,3,4 : 3f5c6fc4 3f5812a5 3fe45820 bf42ca5c bfbf2f5b be9502cf 3f046683 3ffdc853 bdf428e0 3fd688f4 bc65c3ac bfe391f2 bd565d7c 3f47473b bf915df1 bcb450aa bf92e8f2 3e7d2829 bfdc2dc5 3eb3d6db 3fb57a26 3f8f86c9 bf8a9c1c bfb5ff62 3f46fc4f bf81177b bf7c4625 be8f59e4 3fb7dcf6 bec8e131 bfefa3c5 bfbdc461 3cbdc528 bf07ff70 bf41193e 3dc6ad14 bfff82c8 3ff74e79 bfa53f7c bf8dbe7a bf5bbbb2 3f52720c 3f334cdb bfb1eeab beef2fa0 3fd05bb5 3e1280f2 bfeeea72
arg axis ints 1,2
out complex64 2 : c1032fcc 43004a1d c24564cd 4182b7fb
case complex64/2x3x4/axis-axes0+1
tol 0
in x complex64 2,3,4 : 3f5c6fc4 3f5812a5 3fe45820 bf42ca5c bfbf2f5b be9502cf 3f046683 3ffdc853 bdf428e0 3fd688f4 bc65c3ac bfe391f2 bd565d7c 3f47473b bf915df1 bcb450aa bf92e8f2 3e7d2829 bfdc2dc5 3eb3d6db 3fb57a26 3f8f86c9 bf8a9c1c bfb5ff62 3f46fc4f bf81177b bf7c4625 be8f59e4 3fb7dcf6 bec8e131 bfefa3c5 bfbdc461 3cbdc528 bf07ff70 bf41193e 3dc6ad14 bfff82c8 3ff74e79 bfa53f7c bf8dbe7a bf5bbbb2 3f52720c 3f334cdb bfb1eeab beef2fa0 3fd05bb5 3e1280f2 bfeeea72
arg axis ints 0,1
out complex64 4 : 3f8458a2 bfce2f5a 40eaee0e 3cbda400 c16cf9fe c0252478 c1883faa 41d53b06
case complex64/keepdims
tol 0
in x complex64 3,4 : 3f3287ed 3f3370fc 3f36ea0d 3fc942b9 3fbb9f13 bfdc88f3 3acb9413 3facc3bc bff0c8c8 bfd66471 3f9fd7bd 3f86d597 3e8058f0 3f6ba79b 3dce70ff 3fe9c47e bf94c48f 3f8bbdd4 3ed06ce3 be0c2e7a bf36bc35 bef9efa4 bfddeac9 be1399a2
arg axis int 0
arg keepdims bool 1
out complex64 1,4 : 4037ff15 402f55e6 3d790e38 3f9aead9 bf725146 bfcde12a 40896398 3dea786e
"""
