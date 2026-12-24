## NumPy's values for `roll`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const rollCases* = """
nimarray-reference 1
numpy 2.5.5
function roll
case bool/7/0
tol 0
in x bool 7 : 0 0 1 1 1 1 0
arg shift int 0
out bool 7 : 0 0 1 1 1 1 0
case bool/2x3x4/0
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift int 0
out bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
case bool/2x3x4/0-axis1
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift int 0
arg axis int 1
out bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
case bool/7/1
tol 0
in x bool 7 : 0 0 1 1 1 1 0
arg shift int 1
out bool 7 : 0 0 0 1 1 1 1
case bool/2x3x4/1
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift int 1
out bool 2,3,4 : 1 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1
case bool/2x3x4/1-axis1
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift int 1
arg axis int 1
out bool 2,3,4 : 0 0 1 0 0 1 1 1 1 1 0 1 0 1 1 1 1 1 1 1 0 0 1 0
case bool/7/3
tol 0
in x bool 7 : 0 0 1 1 1 1 0
arg shift int 3
out bool 7 : 1 1 0 0 0 1 1
case bool/2x3x4/3
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift int 3
out bool 2,3,4 : 1 1 1 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0
case bool/2x3x4/3-axis1
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift int 3
arg axis int 1
out bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
case bool/7/-1
tol 0
in x bool 7 : 0 0 1 1 1 1 0
arg shift int -1
out bool 7 : 0 1 1 1 1 0 0
case bool/2x3x4/-1
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift int -1
out bool 2,3,4 : 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1 0
case bool/2x3x4/-1-axis1
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift int -1
arg axis int 1
out bool 2,3,4 : 1 1 0 1 0 0 1 0 0 1 1 1 0 0 1 0 0 1 1 1 1 1 1 1
case bool/7/-9
tol 0
in x bool 7 : 0 0 1 1 1 1 0
arg shift int -9
out bool 7 : 1 1 1 1 0 0 0
case bool/2x3x4/-9
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift int -9
out bool 2,3,4 : 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1 0 1 1 1 1 1 0 1 0
case bool/2x3x4/-9-axis1
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift int -9
arg axis int 1
out bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
case bool/7/7
tol 0
in x bool 7 : 0 0 1 1 1 1 0
arg shift int 7
out bool 7 : 0 0 1 1 1 1 0
case bool/2x3x4/7
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift int 7
out bool 2,3,4 : 0 1 0 0 1 1 1 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0
case bool/2x3x4/7-axis1
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift int 7
arg axis int 1
out bool 2,3,4 : 0 0 1 0 0 1 1 1 1 1 0 1 0 1 1 1 1 1 1 1 0 0 1 0
case bool/7/100
tol 0
in x bool 7 : 0 0 1 1 1 1 0
arg shift int 100
out bool 7 : 1 0 0 0 1 1 1
case bool/2x3x4/100
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift int 100
out bool 2,3,4 : 0 1 1 1 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0
case bool/2x3x4/100-axis1
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift int 100
arg axis int 1
out bool 2,3,4 : 0 0 1 0 0 1 1 1 1 1 0 1 0 1 1 1 1 1 1 1 0 0 1 0
case bool/2x3x4/(1,2)-axes(0,2)
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift ints 1,2
arg axis ints 0,2
out bool 2,3,4 : 1 1 1 1 1 0 0 0 1 1 0 1 1 1 0 1 0 1 1 1 1 0 0 0
case bool/2x3x4/(1,-1)-axes(-1,-2)
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift ints 1,-1
arg axis ints -1,-2
out bool 2,3,4 : 1 1 1 0 0 0 0 1 1 0 1 1 0 0 0 1 1 0 1 1 1 1 1 1
case bool/2x3x4/1-axes(0,1)
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift int 1
arg axis ints 0,1
out bool 2,3,4 : 0 1 1 1 1 1 1 1 0 0 1 0 0 0 1 0 0 1 1 1 1 1 0 1
case bool/2x3x4/(1,1)-axes(2,2)
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift ints 1,1
arg axis ints 2,2
out bool 2,3,4 : 1 1 0 1 0 1 1 1 1 0 0 0 1 1 1 1 1 0 0 0 1 1 0 1
case bool/2x3x4/(1,2,3)-axes(0,1,2)
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg shift ints 1,2,3
arg axis ints 0,1,2
out bool 2,3,4 : 0 1 0 0 1 1 1 0 1 1 1 1 1 0 1 1 0 1 0 0 1 1 1 0
case bool/2x0x4/1
tol 0
in x bool 2,0,4 :
arg shift int 1
out bool 2,0,4 :
case bool/2x0x4/1-axis1
tol 0
in x bool 2,0,4 :
arg shift int 1
arg axis int 1
out bool 2,0,4 :
case bool/transposed
tol 0
in x bool 3,4 : 0 1 1 1 1 1 0 1 0 0 1 0
arg view str transposed
arg shift int 1
arg axis int 0
out bool 4,3 : 1 1 0 0 1 0 1 1 0 1 0 1
case bool/transposed-all
tol 0
in x bool 3,4 : 0 1 1 1 1 1 0 1 0 0 1 0
arg view str transposed
arg shift int 5
out bool 4,3 : 0 1 1 1 0 0 1 0 1 1 0 1
case int8/7/0
tol 0
in x int8 7 : 127 -128 10 -39 -20 -20 -50
arg shift int 0
out int8 7 : 127 -128 10 -39 -20 -20 -50
case int8/2x3x4/0
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift int 0
out int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
case int8/2x3x4/0-axis1
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift int 0
arg axis int 1
out int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
case int8/7/1
tol 0
in x int8 7 : 127 -128 10 -39 -20 -20 -50
arg shift int 1
out int8 7 : -50 127 -128 10 -39 -20 -20
case int8/2x3x4/1
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift int 1
out int8 2,3,4 : -63 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45
case int8/2x3x4/1-axis1
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift int 1
arg axis int 1
out int8 2,3,4 : -74 40 -85 -83 127 -128 79 -17 -80 -56 -28 67 -72 -82 -45 -63 62 66 -33 58 22 -72 7 13
case int8/7/3
tol 0
in x int8 7 : 127 -128 10 -39 -20 -20 -50
arg shift int 3
out int8 7 : -20 -20 -50 127 -128 10 -39
case int8/2x3x4/3
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift int 3
out int8 2,3,4 : -82 -45 -63 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72
case int8/2x3x4/3-axis1
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift int 3
arg axis int 1
out int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
case int8/7/-1
tol 0
in x int8 7 : 127 -128 10 -39 -20 -20 -50
arg shift int -1
out int8 7 : -128 10 -39 -20 -20 -50 127
case int8/2x3x4/-1
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift int -1
out int8 2,3,4 : -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63 127
case int8/2x3x4/-1-axis1
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift int -1
arg axis int 1
out int8 2,3,4 : -80 -56 -28 67 -74 40 -85 -83 127 -128 79 -17 22 -72 7 13 -72 -82 -45 -63 62 66 -33 58
case int8/7/-9
tol 0
in x int8 7 : 127 -128 10 -39 -20 -20 -50
arg shift int -9
out int8 7 : 10 -39 -20 -20 -50 127 -128
case int8/2x3x4/-9
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift int -9
out int8 2,3,4 : 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63 127 -128 79 -17 -80 -56 -28 67 -74
case int8/2x3x4/-9-axis1
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift int -9
arg axis int 1
out int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
case int8/7/7
tol 0
in x int8 7 : 127 -128 10 -39 -20 -20 -50
arg shift int 7
out int8 7 : 127 -128 10 -39 -20 -20 -50
case int8/2x3x4/7
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift int 7
out int8 2,3,4 : -72 7 13 -72 -82 -45 -63 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22
case int8/2x3x4/7-axis1
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift int 7
arg axis int 1
out int8 2,3,4 : -74 40 -85 -83 127 -128 79 -17 -80 -56 -28 67 -72 -82 -45 -63 62 66 -33 58 22 -72 7 13
case int8/7/100
tol 0
in x int8 7 : 127 -128 10 -39 -20 -20 -50
arg shift int 100
out int8 7 : -20 -50 127 -128 10 -39 -20
case int8/2x3x4/100
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift int 100
out int8 2,3,4 : -72 -82 -45 -63 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13
case int8/2x3x4/100-axis1
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift int 100
arg axis int 1
out int8 2,3,4 : -74 40 -85 -83 127 -128 79 -17 -80 -56 -28 67 -72 -82 -45 -63 62 66 -33 58 22 -72 7 13
case int8/2x3x4/(1,2)-axes(0,2)
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift ints 1,2
arg axis ints 0,2
out int8 2,3,4 : -33 58 62 66 7 13 22 -72 -45 -63 -72 -82 79 -17 127 -128 -28 67 -80 -56 -85 -83 -74 40
case int8/2x3x4/(1,-1)-axes(-1,-2)
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift ints 1,-1
arg axis ints -1,-2
out int8 2,3,4 : 67 -80 -56 -28 -83 -74 40 -85 -17 127 -128 79 13 22 -72 7 -63 -72 -82 -45 58 62 66 -33
case int8/2x3x4/1-axes(0,1)
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift int 1
arg axis ints 0,1
out int8 2,3,4 : -72 -82 -45 -63 62 66 -33 58 22 -72 7 13 -74 40 -85 -83 127 -128 79 -17 -80 -56 -28 67
case int8/2x3x4/(1,1)-axes(2,2)
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift ints 1,1
arg axis ints 2,2
out int8 2,3,4 : 79 -17 127 -128 -28 67 -80 -56 -85 -83 -74 40 -33 58 62 66 7 13 22 -72 -45 -63 -72 -82
case int8/2x3x4/(1,2,3)-axes(0,1,2)
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg shift ints 1,2,3
arg axis ints 0,1,2
out int8 2,3,4 : -72 7 13 22 -82 -45 -63 -72 66 -33 58 62 -56 -28 67 -80 40 -85 -83 -74 -128 79 -17 127
case int8/2x0x4/1
tol 0
in x int8 2,0,4 :
arg shift int 1
out int8 2,0,4 :
case int8/2x0x4/1-axis1
tol 0
in x int8 2,0,4 :
arg shift int 1
arg axis int 1
out int8 2,0,4 :
case int8/transposed
tol 0
in x int8 3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83
arg view str transposed
arg shift int 1
arg axis int 0
out int8 4,3 : -17 67 -83 127 -80 -74 -128 -56 40 79 -28 -85
case int8/transposed-all
tol 0
in x int8 3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83
arg view str transposed
arg shift int 5
out int8 4,3 : -28 -85 -17 67 -83 127 -80 -74 -128 -56 40 79
case int64/7/0
tol 0
in x int64 7 : 9223372036854775807 -9223372036854775808 -18 -95 -78 -58 -20
arg shift int 0
out int64 7 : 9223372036854775807 -9223372036854775808 -18 -95 -78 -58 -20
case int64/2x3x4/0
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift int 0
out int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
case int64/2x3x4/0-axis1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift int 0
arg axis int 1
out int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
case int64/7/1
tol 0
in x int64 7 : 9223372036854775807 -9223372036854775808 -18 -95 -78 -58 -20
arg shift int 1
out int64 7 : -20 9223372036854775807 -9223372036854775808 -18 -95 -78 -58
case int64/2x3x4/1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift int 1
out int64 2,3,4 : 68 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13
case int64/2x3x4/1-axis1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift int 1
arg axis int 1
out int64 2,3,4 : 40 -96 74 65 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 -27 18 -13 68 -68 -7 -77 -16 10 -10 -34 61
case int64/7/3
tol 0
in x int64 7 : 9223372036854775807 -9223372036854775808 -18 -95 -78 -58 -20
arg shift int 3
out int64 7 : -78 -58 -20 9223372036854775807 -9223372036854775808 -18 -95
case int64/2x3x4/3
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift int 3
out int64 2,3,4 : 18 -13 68 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27
case int64/2x3x4/3-axis1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift int 3
arg axis int 1
out int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
case int64/7/-1
tol 0
in x int64 7 : 9223372036854775807 -9223372036854775808 -18 -95 -78 -58 -20
arg shift int -1
out int64 7 : -9223372036854775808 -18 -95 -78 -58 -20 9223372036854775807
case int64/2x3x4/-1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift int -1
out int64 2,3,4 : -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68 9223372036854775807
case int64/2x3x4/-1-axis1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift int -1
arg axis int 1
out int64 2,3,4 : -81 38 -35 29 40 -96 74 65 9223372036854775807 -9223372036854775808 -55 86 10 -10 -34 61 -27 18 -13 68 -68 -7 -77 -16
case int64/7/-9
tol 0
in x int64 7 : 9223372036854775807 -9223372036854775808 -18 -95 -78 -58 -20
arg shift int -9
out int64 7 : -18 -95 -78 -58 -20 9223372036854775807 -9223372036854775808
case int64/2x3x4/-9
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift int -9
out int64 2,3,4 : -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40
case int64/2x3x4/-9-axis1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift int -9
arg axis int 1
out int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
case int64/7/7
tol 0
in x int64 7 : 9223372036854775807 -9223372036854775808 -18 -95 -78 -58 -20
arg shift int 7
out int64 7 : 9223372036854775807 -9223372036854775808 -18 -95 -78 -58 -20
case int64/2x3x4/7
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift int 7
out int64 2,3,4 : -10 -34 61 -27 18 -13 68 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10
case int64/2x3x4/7-axis1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift int 7
arg axis int 1
out int64 2,3,4 : 40 -96 74 65 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 -27 18 -13 68 -68 -7 -77 -16 10 -10 -34 61
case int64/7/100
tol 0
in x int64 7 : 9223372036854775807 -9223372036854775808 -18 -95 -78 -58 -20
arg shift int 100
out int64 7 : -58 -20 9223372036854775807 -9223372036854775808 -18 -95 -78
case int64/2x3x4/100
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift int 100
out int64 2,3,4 : -27 18 -13 68 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61
case int64/2x3x4/100-axis1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift int 100
arg axis int 1
out int64 2,3,4 : 40 -96 74 65 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 -27 18 -13 68 -68 -7 -77 -16 10 -10 -34 61
case int64/2x3x4/(1,2)-axes(0,2)
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift ints 1,2
arg axis ints 0,2
out int64 2,3,4 : -77 -16 -68 -7 -34 61 10 -10 -13 68 -27 18 -55 86 9223372036854775807 -9223372036854775808 -35 29 -81 38 74 65 40 -96
case int64/2x3x4/(1,-1)-axes(-1,-2)
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift ints 1,-1
arg axis ints -1,-2
out int64 2,3,4 : 29 -81 38 -35 65 40 -96 74 86 9223372036854775807 -9223372036854775808 -55 61 10 -10 -34 68 -27 18 -13 -16 -68 -7 -77
case int64/2x3x4/1-axes(0,1)
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift int 1
arg axis ints 0,1
out int64 2,3,4 : -27 18 -13 68 -68 -7 -77 -16 10 -10 -34 61 40 -96 74 65 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29
case int64/2x3x4/(1,1)-axes(2,2)
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift ints 1,1
arg axis ints 2,2
out int64 2,3,4 : -55 86 9223372036854775807 -9223372036854775808 -35 29 -81 38 74 65 40 -96 -77 -16 -68 -7 -34 61 10 -10 -13 68 -27 18
case int64/2x3x4/(1,2,3)-axes(0,1,2)
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg shift ints 1,2,3
arg axis ints 0,1,2
out int64 2,3,4 : -10 -34 61 10 18 -13 68 -27 -7 -77 -16 -68 38 -35 29 -81 -96 74 65 40 -9223372036854775808 -55 86 9223372036854775807
case int64/2x0x4/1
tol 0
in x int64 2,0,4 :
arg shift int 1
out int64 2,0,4 :
case int64/2x0x4/1-axis1
tol 0
in x int64 2,0,4 :
arg shift int 1
arg axis int 1
out int64 2,0,4 :
case int64/transposed
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65
arg view str transposed
arg shift int 1
arg axis int 0
out int64 4,3 : 86 29 65 9223372036854775807 -81 40 -9223372036854775808 38 -96 -55 -35 74
case int64/transposed-all
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65
arg view str transposed
arg shift int 5
out int64 4,3 : -35 74 86 29 65 9223372036854775807 -81 40 -9223372036854775808 38 -96 -55
case uint8/7/0
tol 0
in x uint8 7 : 255 0 54 61 47 60 3
arg shift int 0
out uint8 7 : 255 0 54 61 47 60 3
case uint8/2x3x4/0
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift int 0
out uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
case uint8/2x3x4/0-axis1
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift int 0
arg axis int 1
out uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
case uint8/7/1
tol 0
in x uint8 7 : 255 0 54 61 47 60 3
arg shift int 1
out uint8 7 : 3 255 0 54 61 47 60
case uint8/2x3x4/1
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift int 1
out uint8 2,3,4 : 27 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28
case uint8/2x3x4/1-axis1
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift int 1
arg axis int 1
out uint8 2,3,4 : 86 47 84 30 255 0 58 49 82 61 32 35 67 34 28 27 61 54 51 42 36 40 16 92
case uint8/7/3
tol 0
in x uint8 7 : 255 0 54 61 47 60 3
arg shift int 3
out uint8 7 : 47 60 3 255 0 54 61
case uint8/2x3x4/3
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift int 3
out uint8 2,3,4 : 34 28 27 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67
case uint8/2x3x4/3-axis1
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift int 3
arg axis int 1
out uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
case uint8/7/-1
tol 0
in x uint8 7 : 255 0 54 61 47 60 3
arg shift int -1
out uint8 7 : 0 54 61 47 60 3 255
case uint8/2x3x4/-1
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift int -1
out uint8 2,3,4 : 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27 255
case uint8/2x3x4/-1-axis1
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift int -1
arg axis int 1
out uint8 2,3,4 : 82 61 32 35 86 47 84 30 255 0 58 49 36 40 16 92 67 34 28 27 61 54 51 42
case uint8/7/-9
tol 0
in x uint8 7 : 255 0 54 61 47 60 3
arg shift int -9
out uint8 7 : 54 61 47 60 3 255 0
case uint8/2x3x4/-9
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift int -9
out uint8 2,3,4 : 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27 255 0 58 49 82 61 32 35 86
case uint8/2x3x4/-9-axis1
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift int -9
arg axis int 1
out uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
case uint8/7/7
tol 0
in x uint8 7 : 255 0 54 61 47 60 3
arg shift int 7
out uint8 7 : 255 0 54 61 47 60 3
case uint8/2x3x4/7
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift int 7
out uint8 2,3,4 : 40 16 92 67 34 28 27 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36
case uint8/2x3x4/7-axis1
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift int 7
arg axis int 1
out uint8 2,3,4 : 86 47 84 30 255 0 58 49 82 61 32 35 67 34 28 27 61 54 51 42 36 40 16 92
case uint8/7/100
tol 0
in x uint8 7 : 255 0 54 61 47 60 3
arg shift int 100
out uint8 7 : 60 3 255 0 54 61 47
case uint8/2x3x4/100
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift int 100
out uint8 2,3,4 : 67 34 28 27 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92
case uint8/2x3x4/100-axis1
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift int 100
arg axis int 1
out uint8 2,3,4 : 86 47 84 30 255 0 58 49 82 61 32 35 67 34 28 27 61 54 51 42 36 40 16 92
case uint8/2x3x4/(1,2)-axes(0,2)
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift ints 1,2
arg axis ints 0,2
out uint8 2,3,4 : 51 42 61 54 16 92 36 40 28 27 67 34 58 49 255 0 32 35 82 61 84 30 86 47
case uint8/2x3x4/(1,-1)-axes(-1,-2)
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift ints 1,-1
arg axis ints -1,-2
out uint8 2,3,4 : 35 82 61 32 30 86 47 84 49 255 0 58 92 36 40 16 27 67 34 28 42 61 54 51
case uint8/2x3x4/1-axes(0,1)
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift int 1
arg axis ints 0,1
out uint8 2,3,4 : 67 34 28 27 61 54 51 42 36 40 16 92 86 47 84 30 255 0 58 49 82 61 32 35
case uint8/2x3x4/(1,1)-axes(2,2)
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift ints 1,1
arg axis ints 2,2
out uint8 2,3,4 : 58 49 255 0 32 35 82 61 84 30 86 47 51 42 61 54 16 92 36 40 28 27 67 34
case uint8/2x3x4/(1,2,3)-axes(0,1,2)
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg shift ints 1,2,3
arg axis ints 0,1,2
out uint8 2,3,4 : 40 16 92 36 34 28 27 67 54 51 42 61 61 32 35 82 47 84 30 86 0 58 49 255
case uint8/2x0x4/1
tol 0
in x uint8 2,0,4 :
arg shift int 1
out uint8 2,0,4 :
case uint8/2x0x4/1-axis1
tol 0
in x uint8 2,0,4 :
arg shift int 1
arg axis int 1
out uint8 2,0,4 :
case uint8/transposed
tol 0
in x uint8 3,4 : 255 0 58 49 82 61 32 35 86 47 84 30
arg view str transposed
arg shift int 1
arg axis int 0
out uint8 4,3 : 49 35 30 255 82 86 0 61 47 58 32 84
case uint8/transposed-all
tol 0
in x uint8 3,4 : 255 0 58 49 82 61 32 35 86 47 84 30
arg view str transposed
arg shift int 5
out uint8 4,3 : 32 84 49 35 30 255 82 86 0 61 47 58
case uint64/7/0
tol 0
in x uint64 7 : 18446744073709551615 0 65 59 24 18 27
arg shift int 0
out uint64 7 : 18446744073709551615 0 65 59 24 18 27
case uint64/2x3x4/0
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift int 0
out uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
case uint64/2x3x4/0-axis1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift int 0
arg axis int 1
out uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
case uint64/7/1
tol 0
in x uint64 7 : 18446744073709551615 0 65 59 24 18 27
arg shift int 1
out uint64 7 : 27 18446744073709551615 0 65 59 24 18
case uint64/2x3x4/1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift int 1
out uint64 2,3,4 : 93 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66
case uint64/2x3x4/1-axis1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift int 1
arg axis int 1
out uint64 2,3,4 : 25 58 47 74 18446744073709551615 0 40 62 17 81 84 16 15 37 66 93 15 37 85 70 17 65 25 65
case uint64/7/3
tol 0
in x uint64 7 : 18446744073709551615 0 65 59 24 18 27
arg shift int 3
out uint64 7 : 24 18 27 18446744073709551615 0 65 59
case uint64/2x3x4/3
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift int 3
out uint64 2,3,4 : 37 66 93 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15
case uint64/2x3x4/3-axis1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift int 3
arg axis int 1
out uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
case uint64/7/-1
tol 0
in x uint64 7 : 18446744073709551615 0 65 59 24 18 27
arg shift int -1
out uint64 7 : 0 65 59 24 18 27 18446744073709551615
case uint64/2x3x4/-1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift int -1
out uint64 2,3,4 : 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93 18446744073709551615
case uint64/2x3x4/-1-axis1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift int -1
arg axis int 1
out uint64 2,3,4 : 17 81 84 16 25 58 47 74 18446744073709551615 0 40 62 17 65 25 65 15 37 66 93 15 37 85 70
case uint64/7/-9
tol 0
in x uint64 7 : 18446744073709551615 0 65 59 24 18 27
arg shift int -9
out uint64 7 : 65 59 24 18 27 18446744073709551615 0
case uint64/2x3x4/-9
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift int -9
out uint64 2,3,4 : 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93 18446744073709551615 0 40 62 17 81 84 16 25
case uint64/2x3x4/-9-axis1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift int -9
arg axis int 1
out uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
case uint64/7/7
tol 0
in x uint64 7 : 18446744073709551615 0 65 59 24 18 27
arg shift int 7
out uint64 7 : 18446744073709551615 0 65 59 24 18 27
case uint64/2x3x4/7
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift int 7
out uint64 2,3,4 : 65 25 65 15 37 66 93 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17
case uint64/2x3x4/7-axis1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift int 7
arg axis int 1
out uint64 2,3,4 : 25 58 47 74 18446744073709551615 0 40 62 17 81 84 16 15 37 66 93 15 37 85 70 17 65 25 65
case uint64/7/100
tol 0
in x uint64 7 : 18446744073709551615 0 65 59 24 18 27
arg shift int 100
out uint64 7 : 18 27 18446744073709551615 0 65 59 24
case uint64/2x3x4/100
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift int 100
out uint64 2,3,4 : 15 37 66 93 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65
case uint64/2x3x4/100-axis1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift int 100
arg axis int 1
out uint64 2,3,4 : 25 58 47 74 18446744073709551615 0 40 62 17 81 84 16 15 37 66 93 15 37 85 70 17 65 25 65
case uint64/2x3x4/(1,2)-axes(0,2)
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift ints 1,2
arg axis ints 0,2
out uint64 2,3,4 : 85 70 15 37 25 65 17 65 66 93 15 37 40 62 18446744073709551615 0 84 16 17 81 47 74 25 58
case uint64/2x3x4/(1,-1)-axes(-1,-2)
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift ints 1,-1
arg axis ints -1,-2
out uint64 2,3,4 : 16 17 81 84 74 25 58 47 62 18446744073709551615 0 40 65 17 65 25 93 15 37 66 70 15 37 85
case uint64/2x3x4/1-axes(0,1)
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift int 1
arg axis ints 0,1
out uint64 2,3,4 : 15 37 66 93 15 37 85 70 17 65 25 65 25 58 47 74 18446744073709551615 0 40 62 17 81 84 16
case uint64/2x3x4/(1,1)-axes(2,2)
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift ints 1,1
arg axis ints 2,2
out uint64 2,3,4 : 40 62 18446744073709551615 0 84 16 17 81 47 74 25 58 85 70 15 37 25 65 17 65 66 93 15 37
case uint64/2x3x4/(1,2,3)-axes(0,1,2)
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg shift ints 1,2,3
arg axis ints 0,1,2
out uint64 2,3,4 : 65 25 65 17 37 66 93 15 37 85 70 15 81 84 16 17 58 47 74 25 0 40 62 18446744073709551615
case uint64/2x0x4/1
tol 0
in x uint64 2,0,4 :
arg shift int 1
out uint64 2,0,4 :
case uint64/2x0x4/1-axis1
tol 0
in x uint64 2,0,4 :
arg shift int 1
arg axis int 1
out uint64 2,0,4 :
case uint64/transposed
tol 0
in x uint64 3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74
arg view str transposed
arg shift int 1
arg axis int 0
out uint64 4,3 : 62 16 74 18446744073709551615 17 25 0 81 58 40 84 47
case uint64/transposed-all
tol 0
in x uint64 3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74
arg view str transposed
arg shift int 5
out uint64 4,3 : 84 47 62 16 74 18446744073709551615 17 25 0 81 58 40
case float32/7/0
tol 0
in x float32 7 : be7a596a befe0280 be6403ea 3fc09a87 bfb2f3ab bdbdd863 bfb34227
arg shift int 0
out float32 7 : be7a596a befe0280 be6403ea 3fc09a87 bfb2f3ab bdbdd863 bfb34227
case float32/2x3x4/0
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift int 0
out float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
case float32/2x3x4/0-axis1
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift int 0
arg axis int 1
out float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
case float32/7/1
tol 0
in x float32 7 : be7a596a befe0280 be6403ea 3fc09a87 bfb2f3ab bdbdd863 bfb34227
arg shift int 1
out float32 7 : bfb34227 be7a596a befe0280 be6403ea 3fc09a87 bfb2f3ab bdbdd863
case float32/2x3x4/1
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift int 1
out float32 2,3,4 : 3e1bf922 bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677
case float32/2x3x4/1-axis1
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift int 1
arg axis int 1
out float32 2,3,4 : 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fbc6619 3f5a874d bf177677 3e1bf922 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13
case float32/7/3
tol 0
in x float32 7 : be7a596a befe0280 be6403ea 3fc09a87 bfb2f3ab bdbdd863 bfb34227
arg shift int 3
out float32 7 : bfb2f3ab bdbdd863 bfb34227 be7a596a befe0280 be6403ea 3fc09a87
case float32/2x3x4/3
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift int 3
out float32 2,3,4 : 3f5a874d bf177677 3e1bf922 bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619
case float32/2x3x4/3-axis1
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift int 3
arg axis int 1
out float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
case float32/7/-1
tol 0
in x float32 7 : be7a596a befe0280 be6403ea 3fc09a87 bfb2f3ab bdbdd863 bfb34227
arg shift int -1
out float32 7 : befe0280 be6403ea 3fc09a87 bfb2f3ab bdbdd863 bfb34227 be7a596a
case float32/2x3x4/-1
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift int -1
out float32 2,3,4 : 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922 bfee45f1
case float32/2x3x4/-1-axis1
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift int -1
arg axis int 1
out float32 2,3,4 : 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 bfee45f1 3fe16c29 bfabeec8 3f5d3abe bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922 3fcf8265 3ff122b8 3e4c81ed 3f7c1848
case float32/7/-9
tol 0
in x float32 7 : be7a596a befe0280 be6403ea 3fc09a87 bfb2f3ab bdbdd863 bfb34227
arg shift int -9
out float32 7 : be6403ea 3fc09a87 bfb2f3ab bdbdd863 bfb34227 be7a596a befe0280
case float32/2x3x4/-9
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift int -9
out float32 2,3,4 : bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922 bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d
case float32/2x3x4/-9-axis1
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift int -9
arg axis int 1
out float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
case float32/7/7
tol 0
in x float32 7 : be7a596a befe0280 be6403ea 3fc09a87 bfb2f3ab bdbdd863 bfb34227
arg shift int 7
out float32 7 : be7a596a befe0280 be6403ea 3fc09a87 bfb2f3ab bdbdd863 bfb34227
case float32/2x3x4/7
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift int 7
out float32 2,3,4 : bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922 bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337
case float32/2x3x4/7-axis1
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift int 7
arg axis int 1
out float32 2,3,4 : 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fbc6619 3f5a874d bf177677 3e1bf922 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13
case float32/7/100
tol 0
in x float32 7 : be7a596a befe0280 be6403ea 3fc09a87 bfb2f3ab bdbdd863 bfb34227
arg shift int 100
out float32 7 : bdbdd863 bfb34227 be7a596a befe0280 be6403ea 3fc09a87 bfb2f3ab
case float32/2x3x4/100
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift int 100
out float32 2,3,4 : 3fbc6619 3f5a874d bf177677 3e1bf922 bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13
case float32/2x3x4/100-axis1
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift int 100
arg axis int 1
out float32 2,3,4 : 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fbc6619 3f5a874d bf177677 3e1bf922 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13
case float32/2x3x4/(1,2)-axes(0,2)
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift ints 1,2
arg axis ints 0,2
out float32 2,3,4 : 3e4c81ed 3f7c1848 3fcf8265 3ff122b8 3e9b78e9 3fa67d13 bfb2a337 bd8dd1d8 bf177677 3e1bf922 3fbc6619 3f5a874d bfabeec8 3f5d3abe bfee45f1 3fe16c29 3fa3bc0f bf3e8369 3ffc2459 bfc80744 3f3c6325 bfbe9ff9 3fd3af9d bf7cf8ca
case float32/2x3x4/(1,-1)-axes(-1,-2)
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift ints 1,-1
arg axis ints -1,-2
out float32 2,3,4 : bf3e8369 3ffc2459 bfc80744 3fa3bc0f bfbe9ff9 3fd3af9d bf7cf8ca 3f3c6325 3f5d3abe bfee45f1 3fe16c29 bfabeec8 3fa67d13 bfb2a337 bd8dd1d8 3e9b78e9 3e1bf922 3fbc6619 3f5a874d bf177677 3f7c1848 3fcf8265 3ff122b8 3e4c81ed
case float32/2x3x4/1-axes(0,1)
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift int 1
arg axis ints 0,1
out float32 2,3,4 : 3fbc6619 3f5a874d bf177677 3e1bf922 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369
case float32/2x3x4/(1,1)-axes(2,2)
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift ints 1,1
arg axis ints 2,2
out float32 2,3,4 : bfabeec8 3f5d3abe bfee45f1 3fe16c29 3fa3bc0f bf3e8369 3ffc2459 bfc80744 3f3c6325 bfbe9ff9 3fd3af9d bf7cf8ca 3e4c81ed 3f7c1848 3fcf8265 3ff122b8 3e9b78e9 3fa67d13 bfb2a337 bd8dd1d8 bf177677 3e1bf922 3fbc6619 3f5a874d
case float32/2x3x4/(1,2,3)-axes(0,1,2)
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg shift ints 1,2,3
arg axis ints 0,1,2
out float32 2,3,4 : bd8dd1d8 3e9b78e9 3fa67d13 bfb2a337 3f5a874d bf177677 3e1bf922 3fbc6619 3ff122b8 3e4c81ed 3f7c1848 3fcf8265 bfc80744 3fa3bc0f bf3e8369 3ffc2459 bf7cf8ca 3f3c6325 bfbe9ff9 3fd3af9d 3fe16c29 bfabeec8 3f5d3abe bfee45f1
case float32/2x0x4/1
tol 0
in x float32 2,0,4 :
arg shift int 1
out float32 2,0,4 :
case float32/2x0x4/1-axis1
tol 0
in x float32 2,0,4 :
arg shift int 1
arg axis int 1
out float32 2,0,4 :
case float32/transposed
tol 0
in x float32 3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9
arg view str transposed
arg shift int 1
arg axis int 0
out float32 4,3 : 3f5d3abe bf3e8369 bfbe9ff9 bfee45f1 3ffc2459 3fd3af9d 3fe16c29 bfc80744 bf7cf8ca bfabeec8 3fa3bc0f 3f3c6325
case float32/transposed-all
tol 0
in x float32 3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9
arg view str transposed
arg shift int 5
out float32 4,3 : 3fa3bc0f 3f3c6325 3f5d3abe bf3e8369 bfbe9ff9 bfee45f1 3ffc2459 3fd3af9d 3fe16c29 bfc80744 bf7cf8ca bfabeec8
case float64/7/0
tol 0
in x float64 7 : bfead8fdb53196d0 bfed9b6e0ab42c48 3ffb8b2e3cf71570 3fea55932a7647bc 3feb59d73ad1a8d0 3fee8a6d8bae30f8 bfef3c15360b31d8
arg shift int 0
out float64 7 : bfead8fdb53196d0 bfed9b6e0ab42c48 3ffb8b2e3cf71570 3fea55932a7647bc 3feb59d73ad1a8d0 3fee8a6d8bae30f8 bfef3c15360b31d8
case float64/2x3x4/0
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift int 0
out float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
case float64/2x3x4/0-axis1
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift int 0
arg axis int 1
out float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
case float64/7/1
tol 0
in x float64 7 : bfead8fdb53196d0 bfed9b6e0ab42c48 3ffb8b2e3cf71570 3fea55932a7647bc 3feb59d73ad1a8d0 3fee8a6d8bae30f8 bfef3c15360b31d8
arg shift int 1
out float64 7 : bfef3c15360b31d8 bfead8fdb53196d0 bfed9b6e0ab42c48 3ffb8b2e3cf71570 3fea55932a7647bc 3feb59d73ad1a8d0 3fee8a6d8bae30f8
case float64/2x3x4/1
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift int 1
out float64 2,3,4 : bfff6e1ceef152f8 bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980
case float64/2x3x4/1-axis1
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift int 1
arg axis int 1
out float64 2,3,4 : bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8 bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590
case float64/7/3
tol 0
in x float64 7 : bfead8fdb53196d0 bfed9b6e0ab42c48 3ffb8b2e3cf71570 3fea55932a7647bc 3feb59d73ad1a8d0 3fee8a6d8bae30f8 bfef3c15360b31d8
arg shift int 3
out float64 7 : 3feb59d73ad1a8d0 3fee8a6d8bae30f8 bfef3c15360b31d8 bfead8fdb53196d0 bfed9b6e0ab42c48 3ffb8b2e3cf71570 3fea55932a7647bc
case float64/2x3x4/3
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift int 3
out float64 2,3,4 : bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8 bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328
case float64/2x3x4/3-axis1
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift int 3
arg axis int 1
out float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
case float64/7/-1
tol 0
in x float64 7 : bfead8fdb53196d0 bfed9b6e0ab42c48 3ffb8b2e3cf71570 3fea55932a7647bc 3feb59d73ad1a8d0 3fee8a6d8bae30f8 bfef3c15360b31d8
arg shift int -1
out float64 7 : bfed9b6e0ab42c48 3ffb8b2e3cf71570 3fea55932a7647bc 3feb59d73ad1a8d0 3fee8a6d8bae30f8 bfef3c15360b31d8 bfead8fdb53196d0
case float64/2x3x4/-1
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift int -1
out float64 2,3,4 : bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8 bfc45e2f394cb170
case float64/2x3x4/-1-axis1
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift int -1
arg axis int 1
out float64 2,3,4 : bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8 bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8
case float64/7/-9
tol 0
in x float64 7 : bfead8fdb53196d0 bfed9b6e0ab42c48 3ffb8b2e3cf71570 3fea55932a7647bc 3feb59d73ad1a8d0 3fee8a6d8bae30f8 bfef3c15360b31d8
arg shift int -9
out float64 7 : 3ffb8b2e3cf71570 3fea55932a7647bc 3feb59d73ad1a8d0 3fee8a6d8bae30f8 bfef3c15360b31d8 bfead8fdb53196d0 bfed9b6e0ab42c48
case float64/2x3x4/-9
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift int -9
out float64 2,3,4 : bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8 bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa
case float64/2x3x4/-9-axis1
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift int -9
arg axis int 1
out float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
case float64/7/7
tol 0
in x float64 7 : bfead8fdb53196d0 bfed9b6e0ab42c48 3ffb8b2e3cf71570 3fea55932a7647bc 3feb59d73ad1a8d0 3fee8a6d8bae30f8 bfef3c15360b31d8
arg shift int 7
out float64 7 : bfead8fdb53196d0 bfed9b6e0ab42c48 3ffb8b2e3cf71570 3fea55932a7647bc 3feb59d73ad1a8d0 3fee8a6d8bae30f8 bfef3c15360b31d8
case float64/2x3x4/7
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift int 7
out float64 2,3,4 : bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8 bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648
case float64/2x3x4/7-axis1
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift int 7
arg axis int 1
out float64 2,3,4 : bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8 bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590
case float64/7/100
tol 0
in x float64 7 : bfead8fdb53196d0 bfed9b6e0ab42c48 3ffb8b2e3cf71570 3fea55932a7647bc 3feb59d73ad1a8d0 3fee8a6d8bae30f8 bfef3c15360b31d8
arg shift int 100
out float64 7 : 3fee8a6d8bae30f8 bfef3c15360b31d8 bfead8fdb53196d0 bfed9b6e0ab42c48 3ffb8b2e3cf71570 3fea55932a7647bc 3feb59d73ad1a8d0
case float64/2x3x4/100
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift int 100
out float64 2,3,4 : bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8 bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590
case float64/2x3x4/100-axis1
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift int 100
arg axis int 1
out float64 2,3,4 : bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8 bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590
case float64/2x3x4/(1,2)-axes(0,2)
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift ints 1,2
arg axis ints 0,2
out float64 2,3,4 : bff602b1998f6e3e bfd9ada99aec2eb8 bff2e23c7b399302 bfd8759603c31b20 bff592360b11e006 3fcfeb2b29344590 3ff148b5c08bb648 bfe0ee474bb6dfc4 3fd73773c7f91980 bfff6e1ceef152f8 bfd61e82cff66328 bfe2f81452ed0dbc bfebeb39f254ac0c 3fe1b152d219bd58 bfc45e2f394cb170 bfe5db3c48d95ab4 3ff2000a1f6a3808 3ff5219c29e0e986 bfee9919a836ce94 bfef27f8206ccdac 3fdf11e575d30ef0 bff5035259a682fa bff2b3374a67bdfa bfedfbf4d82d72b4
case float64/2x3x4/(1,-1)-axes(-1,-2)
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift ints 1,-1
arg axis ints -1,-2
out float64 2,3,4 : 3ff5219c29e0e986 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 bff5035259a682fa bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 3fe1b152d219bd58 bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fcfeb2b29344590 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 bfff6e1ceef152f8 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfd9ada99aec2eb8 bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e
case float64/2x3x4/1-axes(0,1)
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift int 1
arg axis ints 0,1
out float64 2,3,4 : bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8 bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986
case float64/2x3x4/(1,1)-axes(2,2)
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift ints 1,1
arg axis ints 2,2
out float64 2,3,4 : bfebeb39f254ac0c 3fe1b152d219bd58 bfc45e2f394cb170 bfe5db3c48d95ab4 3ff2000a1f6a3808 3ff5219c29e0e986 bfee9919a836ce94 bfef27f8206ccdac 3fdf11e575d30ef0 bff5035259a682fa bff2b3374a67bdfa bfedfbf4d82d72b4 bff602b1998f6e3e bfd9ada99aec2eb8 bff2e23c7b399302 bfd8759603c31b20 bff592360b11e006 3fcfeb2b29344590 3ff148b5c08bb648 bfe0ee474bb6dfc4 3fd73773c7f91980 bfff6e1ceef152f8 bfd61e82cff66328 bfe2f81452ed0dbc
case float64/2x3x4/(1,2,3)-axes(0,1,2)
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg shift ints 1,2,3
arg axis ints 0,1,2
out float64 2,3,4 : bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 3ff148b5c08bb648 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8 bfd61e82cff66328 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 bff2e23c7b399302 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bfee9919a836ce94 bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2b3374a67bdfa bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfc45e2f394cb170
case float64/2x0x4/1
tol 0
in x float64 2,0,4 :
arg shift int 1
out float64 2,0,4 :
case float64/2x0x4/1-axis1
tol 0
in x float64 2,0,4 :
arg shift int 1
arg axis int 1
out float64 2,0,4 :
case float64/transposed
tol 0
in x float64 3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa
arg view str transposed
arg shift int 1
arg axis int 0
out float64 4,3 : 3fe1b152d219bd58 3ff5219c29e0e986 bff5035259a682fa bfc45e2f394cb170 bfee9919a836ce94 bff2b3374a67bdfa bfe5db3c48d95ab4 bfef27f8206ccdac bfedfbf4d82d72b4 bfebeb39f254ac0c 3ff2000a1f6a3808 3fdf11e575d30ef0
case float64/transposed-all
tol 0
in x float64 3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa
arg view str transposed
arg shift int 5
out float64 4,3 : 3ff2000a1f6a3808 3fdf11e575d30ef0 3fe1b152d219bd58 3ff5219c29e0e986 bff5035259a682fa bfc45e2f394cb170 bfee9919a836ce94 bff2b3374a67bdfa bfe5db3c48d95ab4 bfef27f8206ccdac bfedfbf4d82d72b4 bfebeb39f254ac0c
"""
