## NumPy's values for `diagonal`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const diagonalCases* = """
nimarray-reference 1
numpy 2.5.5
function diagonal
case bool/3x4/0
tol 0
in x bool 3,4 : 0 0 0 1 0 0 0 1 1 1 1 1
arg offset int 0
out bool 3 : 0 0 1
case bool/3x4/1
tol 0
in x bool 3,4 : 0 0 0 1 0 0 0 1 1 1 1 1
arg offset int 1
out bool 3 : 0 0 1
case bool/3x4/-1
tol 0
in x bool 3,4 : 0 0 0 1 0 0 0 1 1 1 1 1
arg offset int -1
out bool 2 : 0 1
case bool/3x4/2
tol 0
in x bool 3,4 : 0 0 0 1 0 0 0 1 1 1 1 1
arg offset int 2
out bool 2 : 0 1
case bool/3x4/-2
tol 0
in x bool 3,4 : 0 0 0 1 0 0 0 1 1 1 1 1
arg offset int -2
out bool 1 : 1
case bool/3x4/9
tol 0
in x bool 3,4 : 0 0 0 1 0 0 0 1 1 1 1 1
arg offset int 9
out bool 0 :
case bool/3x4/-9
tol 0
in x bool 3,4 : 0 0 0 1 0 0 0 1 1 1 1 1
arg offset int -9
out bool 0 :
case bool/4x3/0
tol 0
in x bool 4,3 : 1 0 0 0 0 0 0 0 0 1 0 1
arg offset int 0
out bool 3 : 1 0 0
case bool/4x3/1
tol 0
in x bool 4,3 : 1 0 0 0 0 0 0 0 0 1 0 1
arg offset int 1
out bool 2 : 0 0
case bool/4x3/-1
tol 0
in x bool 4,3 : 1 0 0 0 0 0 0 0 0 1 0 1
arg offset int -1
out bool 3 : 0 0 1
case bool/4x3/2
tol 0
in x bool 4,3 : 1 0 0 0 0 0 0 0 0 1 0 1
arg offset int 2
out bool 1 : 0
case bool/4x3/-2
tol 0
in x bool 4,3 : 1 0 0 0 0 0 0 0 0 1 0 1
arg offset int -2
out bool 2 : 0 0
case bool/4x3/9
tol 0
in x bool 4,3 : 1 0 0 0 0 0 0 0 0 1 0 1
arg offset int 9
out bool 0 :
case bool/4x3/-9
tol 0
in x bool 4,3 : 1 0 0 0 0 0 0 0 0 1 0 1
arg offset int -9
out bool 0 :
case bool/4x4/0
tol 0
in x bool 4,4 : 1 1 0 0 0 0 0 0 1 1 1 1 1 1 1 1
arg offset int 0
out bool 4 : 1 0 1 1
case bool/4x4/1
tol 0
in x bool 4,4 : 1 1 0 0 0 0 0 0 1 1 1 1 1 1 1 1
arg offset int 1
out bool 3 : 1 0 1
case bool/4x4/-1
tol 0
in x bool 4,4 : 1 1 0 0 0 0 0 0 1 1 1 1 1 1 1 1
arg offset int -1
out bool 3 : 0 1 1
case bool/4x4/2
tol 0
in x bool 4,4 : 1 1 0 0 0 0 0 0 1 1 1 1 1 1 1 1
arg offset int 2
out bool 2 : 0 0
case bool/4x4/-2
tol 0
in x bool 4,4 : 1 1 0 0 0 0 0 0 1 1 1 1 1 1 1 1
arg offset int -2
out bool 2 : 1 1
case bool/4x4/9
tol 0
in x bool 4,4 : 1 1 0 0 0 0 0 0 1 1 1 1 1 1 1 1
arg offset int 9
out bool 0 :
case bool/4x4/-9
tol 0
in x bool 4,4 : 1 1 0 0 0 0 0 0 1 1 1 1 1 1 1 1
arg offset int -9
out bool 0 :
case bool/1x5/0
tol 0
in x bool 1,5 : 0 0 1 0 1
arg offset int 0
out bool 1 : 0
case bool/1x5/1
tol 0
in x bool 1,5 : 0 0 1 0 1
arg offset int 1
out bool 1 : 0
case bool/1x5/-1
tol 0
in x bool 1,5 : 0 0 1 0 1
arg offset int -1
out bool 0 :
case bool/1x5/2
tol 0
in x bool 1,5 : 0 0 1 0 1
arg offset int 2
out bool 1 : 1
case bool/1x5/-2
tol 0
in x bool 1,5 : 0 0 1 0 1
arg offset int -2
out bool 0 :
case bool/1x5/9
tol 0
in x bool 1,5 : 0 0 1 0 1
arg offset int 9
out bool 0 :
case bool/1x5/-9
tol 0
in x bool 1,5 : 0 0 1 0 1
arg offset int -9
out bool 0 :
case bool/5x1/0
tol 0
in x bool 5,1 : 1 0 1 1 0
arg offset int 0
out bool 1 : 1
case bool/5x1/1
tol 0
in x bool 5,1 : 1 0 1 1 0
arg offset int 1
out bool 0 :
case bool/5x1/-1
tol 0
in x bool 5,1 : 1 0 1 1 0
arg offset int -1
out bool 1 : 0
case bool/5x1/2
tol 0
in x bool 5,1 : 1 0 1 1 0
arg offset int 2
out bool 0 :
case bool/5x1/-2
tol 0
in x bool 5,1 : 1 0 1 1 0
arg offset int -2
out bool 1 : 1
case bool/5x1/9
tol 0
in x bool 5,1 : 1 0 1 1 0
arg offset int 9
out bool 0 :
case bool/5x1/-9
tol 0
in x bool 5,1 : 1 0 1 1 0
arg offset int -9
out bool 0 :
case bool/0x3/0
tol 0
in x bool 0,3 :
arg offset int 0
out bool 0 :
case bool/0x3/1
tol 0
in x bool 0,3 :
arg offset int 1
out bool 0 :
case bool/0x3/-1
tol 0
in x bool 0,3 :
arg offset int -1
out bool 0 :
case bool/0x3/2
tol 0
in x bool 0,3 :
arg offset int 2
out bool 0 :
case bool/0x3/-2
tol 0
in x bool 0,3 :
arg offset int -2
out bool 0 :
case bool/0x3/9
tol 0
in x bool 0,3 :
arg offset int 9
out bool 0 :
case bool/0x3/-9
tol 0
in x bool 0,3 :
arg offset int -9
out bool 0 :
case bool/3x0/0
tol 0
in x bool 3,0 :
arg offset int 0
out bool 0 :
case bool/3x0/1
tol 0
in x bool 3,0 :
arg offset int 1
out bool 0 :
case bool/3x0/-1
tol 0
in x bool 3,0 :
arg offset int -1
out bool 0 :
case bool/3x0/2
tol 0
in x bool 3,0 :
arg offset int 2
out bool 0 :
case bool/3x0/-2
tol 0
in x bool 3,0 :
arg offset int -2
out bool 0 :
case bool/3x0/9
tol 0
in x bool 3,0 :
arg offset int 9
out bool 0 :
case bool/3x0/-9
tol 0
in x bool 3,0 :
arg offset int -9
out bool 0 :
case bool/2x3x4/0
tol 0
in x bool 2,3,4 : 1 1 0 1 0 1 0 1 0 0 0 1 0 1 1 1 0 1 1 0 1 1 1 1
arg offset int 0
out bool 2,3 : 1 1 0 0 1 1
case bool/2x3x4/1
tol 0
in x bool 2,3,4 : 1 1 0 1 0 1 0 1 0 0 0 1 0 1 1 1 0 1 1 0 1 1 1 1
arg offset int 1
out bool 2,3 : 1 0 1 1 1 1
case bool/2x3x4/-1
tol 0
in x bool 2,3,4 : 1 1 0 1 0 1 0 1 0 0 0 1 0 1 1 1 0 1 1 0 1 1 1 1
arg offset int -1
out bool 2,2 : 0 0 0 1
case bool/2x3x4/2
tol 0
in x bool 2,3,4 : 1 1 0 1 0 1 0 1 0 0 0 1 0 1 1 1 0 1 1 0 1 1 1 1
arg offset int 2
out bool 2,2 : 0 1 1 0
case bool/2x3x4/-2
tol 0
in x bool 2,3,4 : 1 1 0 1 0 1 0 1 0 0 0 1 0 1 1 1 0 1 1 0 1 1 1 1
arg offset int -2
out bool 2,1 : 0 1
case bool/2x3x4/9
tol 0
in x bool 2,3,4 : 1 1 0 1 0 1 0 1 0 0 0 1 0 1 1 1 0 1 1 0 1 1 1 1
arg offset int 9
out bool 2,0 :
case bool/2x3x4/-9
tol 0
in x bool 2,3,4 : 1 1 0 1 0 1 0 1 0 0 0 1 0 1 1 1 0 1 1 0 1 1 1 1
arg offset int -9
out bool 2,0 :
case bool/2x2x3x3/0
tol 0
in x bool 2,2,3,3 : 0 0 1 1 1 1 0 1 1 1 0 1 0 0 1 1 0 1 1 0 1 1 1 0 1 0 0 1 1 0 1 0 1 0 0 1
arg offset int 0
out bool 2,2,3 : 0 1 1 1 0 1 1 1 0 1 0 1
case bool/2x2x3x3/1
tol 0
in x bool 2,2,3,3 : 0 0 1 1 1 1 0 1 1 1 0 1 0 0 1 1 0 1 1 0 1 1 1 0 1 0 0 1 1 0 1 0 1 0 0 1
arg offset int 1
out bool 2,2,2 : 0 1 0 1 0 0 1 1
case bool/2x2x3x3/-1
tol 0
in x bool 2,2,3,3 : 0 0 1 1 1 1 0 1 1 1 0 1 0 0 1 1 0 1 1 0 1 1 1 0 1 0 0 1 1 0 1 0 1 0 0 1
arg offset int -1
out bool 2,2,2 : 1 1 0 0 1 0 1 0
case bool/2x2x3x3/2
tol 0
in x bool 2,2,3,3 : 0 0 1 1 1 1 0 1 1 1 0 1 0 0 1 1 0 1 1 0 1 1 1 0 1 0 0 1 1 0 1 0 1 0 0 1
arg offset int 2
out bool 2,2,1 : 1 1 1 0
case bool/2x2x3x3/-2
tol 0
in x bool 2,2,3,3 : 0 0 1 1 1 1 0 1 1 1 0 1 0 0 1 1 0 1 1 0 1 1 1 0 1 0 0 1 1 0 1 0 1 0 0 1
arg offset int -2
out bool 2,2,1 : 0 1 1 0
case bool/2x2x3x3/9
tol 0
in x bool 2,2,3,3 : 0 0 1 1 1 1 0 1 1 1 0 1 0 0 1 1 0 1 1 0 1 1 1 0 1 0 0 1 1 0 1 0 1 0 0 1
arg offset int 9
out bool 2,2,0 :
case bool/2x2x3x3/-9
tol 0
in x bool 2,2,3,3 : 0 0 1 1 1 1 0 1 1 1 0 1 0 0 1 1 0 1 1 0 1 1 1 0 1 0 0 1 1 0 1 0 1 0 0 1
arg offset int -9
out bool 2,2,0 :
case bool/0x2x2/0
tol 0
in x bool 0,2,2 :
arg offset int 0
out bool 0,2 :
case bool/0x2x2/1
tol 0
in x bool 0,2,2 :
arg offset int 1
out bool 0,1 :
case bool/0x2x2/-1
tol 0
in x bool 0,2,2 :
arg offset int -1
out bool 0,1 :
case bool/0x2x2/2
tol 0
in x bool 0,2,2 :
arg offset int 2
out bool 0,0 :
case bool/0x2x2/-2
tol 0
in x bool 0,2,2 :
arg offset int -2
out bool 0,0 :
case bool/0x2x2/9
tol 0
in x bool 0,2,2 :
arg offset int 9
out bool 0,0 :
case bool/0x2x2/-9
tol 0
in x bool 0,2,2 :
arg offset int -9
out bool 0,0 :
case bool/4x3x5-whole/0
tol 0
in x bool 4,3,5 : 1 1 1 0 1 1 0 1 1 0 0 0 0 1 0 0 0 0 0 1 0 0 1 1 1 0 1 0 0 1 1 1 1 0 0 1 1 0 0 1 1 0 1 1 0 0 1 0 1 0 1 0 1 0 0 0 0 0 1 0
arg view str whole
arg offset int 0
out bool 4,3 : 1 0 0 0 0 0 1 1 1 0 0 0
case bool/4x3x5-whole/1
tol 0
in x bool 4,3,5 : 1 1 1 0 1 1 0 1 1 0 0 0 0 1 0 0 0 0 0 1 0 0 1 1 1 0 1 0 0 1 1 1 1 0 0 1 1 0 0 1 1 0 1 1 0 0 1 0 1 0 1 0 1 0 0 0 0 0 1 0
arg view str whole
arg offset int 1
out bool 4,3 : 1 1 1 0 1 0 1 0 1 1 1 1
case bool/4x3x5-whole/-2
tol 0
in x bool 4,3,5 : 1 1 1 0 1 1 0 1 1 0 0 0 0 1 0 0 0 0 0 1 0 0 1 1 1 0 1 0 0 1 1 1 1 0 0 1 1 0 0 1 1 0 1 1 0 0 1 0 1 0 1 0 1 0 0 0 0 0 1 0
arg view str whole
arg offset int -2
out bool 4,1 : 0 0 1 0
case bool/4x3x5-reversed/0
tol 0
in x bool 4,3,5 : 1 1 1 0 1 1 0 1 1 0 0 0 0 1 0 0 0 0 0 1 0 0 1 1 1 0 1 0 0 1 1 1 1 0 0 1 1 0 0 1 1 0 1 1 0 0 1 0 1 0 1 0 1 0 0 0 0 0 1 0
arg view str reversed
arg offset int 0
out bool 4,3 : 0 0 0 1 1 1 0 0 0 1 0 0
case bool/4x3x5-reversed/1
tol 0
in x bool 4,3,5 : 1 1 1 0 1 1 0 1 1 0 0 0 0 1 0 0 0 0 0 1 0 0 1 1 1 0 1 0 0 1 1 1 1 0 0 1 1 0 0 1 1 0 1 1 0 0 1 0 1 0 1 0 1 0 0 0 0 0 1 0
arg view str reversed
arg offset int 1
out bool 4,3 : 1 1 1 1 0 1 0 1 0 1 1 1
case bool/4x3x5-reversed/-2
tol 0
in x bool 4,3,5 : 1 1 1 0 1 1 0 1 1 0 0 0 0 1 0 0 0 0 0 1 0 0 1 1 1 0 1 0 0 1 1 1 1 0 0 1 1 0 0 1 1 0 1 1 0 0 1 0 1 0 1 0 1 0 0 0 0 0 1 0
arg view str reversed
arg offset int -2
out bool 4,1 : 0 1 0 0
case bool/4x3x5-every-second/0
tol 0
in x bool 4,3,5 : 1 1 1 0 1 1 0 1 1 0 0 0 0 1 0 0 0 0 0 1 0 0 1 1 1 0 1 0 0 1 1 1 1 0 0 1 1 0 0 1 1 0 1 1 0 0 1 0 1 0 1 0 1 0 0 0 0 0 1 0
arg view str every-second
arg offset int 0
out bool 2,3 : 1 0 0 1 1 1
case bool/4x3x5-every-second/1
tol 0
in x bool 4,3,5 : 1 1 1 0 1 1 0 1 1 0 0 0 0 1 0 0 0 0 0 1 0 0 1 1 1 0 1 0 0 1 1 1 1 0 0 1 1 0 0 1 1 0 1 1 0 0 1 0 1 0 1 0 1 0 0 0 0 0 1 0
arg view str every-second
arg offset int 1
out bool 2,3 : 1 1 1 1 0 1
case bool/4x3x5-every-second/-2
tol 0
in x bool 4,3,5 : 1 1 1 0 1 1 0 1 1 0 0 0 0 1 0 0 0 0 0 1 0 0 1 1 1 0 1 0 0 1 1 1 1 0 0 1 1 0 0 1 1 0 1 1 0 0 1 0 1 0 1 0 1 0 0 0 0 0 1 0
arg view str every-second
arg offset int -2
out bool 2,1 : 0 1
case bool/4x3x5-transposed/0
tol 0
in x bool 4,3,5 : 1 1 1 0 1 1 0 1 1 0 0 0 0 1 0 0 0 0 0 1 0 0 1 1 1 0 1 0 0 1 1 1 1 0 0 1 1 0 0 1 1 0 1 1 0 0 1 0 1 0 1 0 1 0 0 0 0 0 1 0
arg view str transposed
arg offset int 0
out bool 5,3 : 1 0 1 1 0 0 1 1 1 0 1 1 1 1 0
case bool/4x3x5-transposed/1
tol 0
in x bool 4,3,5 : 1 1 1 0 1 1 0 1 1 0 0 0 0 1 0 0 0 0 0 1 0 0 1 1 1 0 1 0 0 1 1 1 1 0 0 1 1 0 0 1 1 0 1 1 0 0 1 0 1 0 1 0 1 0 0 0 0 0 1 0
arg view str transposed
arg offset int 1
out bool 5,3 : 0 1 0 0 1 0 0 0 0 0 0 1 1 1 0
case bool/4x3x5-transposed/-2
tol 0
in x bool 4,3,5 : 1 1 1 0 1 1 0 1 1 0 0 0 0 1 0 0 0 0 0 1 0 0 1 1 1 0 1 0 0 1 1 1 1 0 0 1 1 0 0 1 1 0 1 1 0 0 1 0 1 0 1 0 1 0 0 0 0 0 1 0
arg view str transposed
arg offset int -2
out bool 5,1 : 0 0 0 1 0
case int8/3x4/0
tol 0
in x int8 3,4 : 127 -128 -27 11 -37 14 -15 -95 26 10 47 46
arg offset int 0
out int8 3 : 127 14 47
case int8/3x4/1
tol 0
in x int8 3,4 : 127 -128 -27 11 -37 14 -15 -95 26 10 47 46
arg offset int 1
out int8 3 : -128 -15 46
case int8/3x4/-1
tol 0
in x int8 3,4 : 127 -128 -27 11 -37 14 -15 -95 26 10 47 46
arg offset int -1
out int8 2 : -37 10
case int8/3x4/2
tol 0
in x int8 3,4 : 127 -128 -27 11 -37 14 -15 -95 26 10 47 46
arg offset int 2
out int8 2 : -27 -95
case int8/3x4/-2
tol 0
in x int8 3,4 : 127 -128 -27 11 -37 14 -15 -95 26 10 47 46
arg offset int -2
out int8 1 : 26
case int8/3x4/9
tol 0
in x int8 3,4 : 127 -128 -27 11 -37 14 -15 -95 26 10 47 46
arg offset int 9
out int8 0 :
case int8/3x4/-9
tol 0
in x int8 3,4 : 127 -128 -27 11 -37 14 -15 -95 26 10 47 46
arg offset int -9
out int8 0 :
case int8/4x3/0
tol 0
in x int8 4,3 : 127 -128 -52 -58 -80 38 -66 -23 24 -37 -59 -58
arg offset int 0
out int8 3 : 127 -80 24
case int8/4x3/1
tol 0
in x int8 4,3 : 127 -128 -52 -58 -80 38 -66 -23 24 -37 -59 -58
arg offset int 1
out int8 2 : -128 38
case int8/4x3/-1
tol 0
in x int8 4,3 : 127 -128 -52 -58 -80 38 -66 -23 24 -37 -59 -58
arg offset int -1
out int8 3 : -58 -23 -58
case int8/4x3/2
tol 0
in x int8 4,3 : 127 -128 -52 -58 -80 38 -66 -23 24 -37 -59 -58
arg offset int 2
out int8 1 : -52
case int8/4x3/-2
tol 0
in x int8 4,3 : 127 -128 -52 -58 -80 38 -66 -23 24 -37 -59 -58
arg offset int -2
out int8 2 : -66 -59
case int8/4x3/9
tol 0
in x int8 4,3 : 127 -128 -52 -58 -80 38 -66 -23 24 -37 -59 -58
arg offset int 9
out int8 0 :
case int8/4x3/-9
tol 0
in x int8 4,3 : 127 -128 -52 -58 -80 38 -66 -23 24 -37 -59 -58
arg offset int -9
out int8 0 :
case int8/4x4/0
tol 0
in x int8 4,4 : 127 -128 -72 86 84 -76 -33 100 -72 83 66 -78 84 -46 39 -79
arg offset int 0
out int8 4 : 127 -76 66 -79
case int8/4x4/1
tol 0
in x int8 4,4 : 127 -128 -72 86 84 -76 -33 100 -72 83 66 -78 84 -46 39 -79
arg offset int 1
out int8 3 : -128 -33 -78
case int8/4x4/-1
tol 0
in x int8 4,4 : 127 -128 -72 86 84 -76 -33 100 -72 83 66 -78 84 -46 39 -79
arg offset int -1
out int8 3 : 84 83 39
case int8/4x4/2
tol 0
in x int8 4,4 : 127 -128 -72 86 84 -76 -33 100 -72 83 66 -78 84 -46 39 -79
arg offset int 2
out int8 2 : -72 100
case int8/4x4/-2
tol 0
in x int8 4,4 : 127 -128 -72 86 84 -76 -33 100 -72 83 66 -78 84 -46 39 -79
arg offset int -2
out int8 2 : -72 -46
case int8/4x4/9
tol 0
in x int8 4,4 : 127 -128 -72 86 84 -76 -33 100 -72 83 66 -78 84 -46 39 -79
arg offset int 9
out int8 0 :
case int8/4x4/-9
tol 0
in x int8 4,4 : 127 -128 -72 86 84 -76 -33 100 -72 83 66 -78 84 -46 39 -79
arg offset int -9
out int8 0 :
case int8/1x5/0
tol 0
in x int8 1,5 : 127 -128 -81 -41 83
arg offset int 0
out int8 1 : 127
case int8/1x5/1
tol 0
in x int8 1,5 : 127 -128 -81 -41 83
arg offset int 1
out int8 1 : -128
case int8/1x5/-1
tol 0
in x int8 1,5 : 127 -128 -81 -41 83
arg offset int -1
out int8 0 :
case int8/1x5/2
tol 0
in x int8 1,5 : 127 -128 -81 -41 83
arg offset int 2
out int8 1 : -81
case int8/1x5/-2
tol 0
in x int8 1,5 : 127 -128 -81 -41 83
arg offset int -2
out int8 0 :
case int8/1x5/9
tol 0
in x int8 1,5 : 127 -128 -81 -41 83
arg offset int 9
out int8 0 :
case int8/1x5/-9
tol 0
in x int8 1,5 : 127 -128 -81 -41 83
arg offset int -9
out int8 0 :
case int8/5x1/0
tol 0
in x int8 5,1 : 127 -128 9 81 94
arg offset int 0
out int8 1 : 127
case int8/5x1/1
tol 0
in x int8 5,1 : 127 -128 9 81 94
arg offset int 1
out int8 0 :
case int8/5x1/-1
tol 0
in x int8 5,1 : 127 -128 9 81 94
arg offset int -1
out int8 1 : -128
case int8/5x1/2
tol 0
in x int8 5,1 : 127 -128 9 81 94
arg offset int 2
out int8 0 :
case int8/5x1/-2
tol 0
in x int8 5,1 : 127 -128 9 81 94
arg offset int -2
out int8 1 : 9
case int8/5x1/9
tol 0
in x int8 5,1 : 127 -128 9 81 94
arg offset int 9
out int8 0 :
case int8/5x1/-9
tol 0
in x int8 5,1 : 127 -128 9 81 94
arg offset int -9
out int8 0 :
case int8/0x3/0
tol 0
in x int8 0,3 :
arg offset int 0
out int8 0 :
case int8/0x3/1
tol 0
in x int8 0,3 :
arg offset int 1
out int8 0 :
case int8/0x3/-1
tol 0
in x int8 0,3 :
arg offset int -1
out int8 0 :
case int8/0x3/2
tol 0
in x int8 0,3 :
arg offset int 2
out int8 0 :
case int8/0x3/-2
tol 0
in x int8 0,3 :
arg offset int -2
out int8 0 :
case int8/0x3/9
tol 0
in x int8 0,3 :
arg offset int 9
out int8 0 :
case int8/0x3/-9
tol 0
in x int8 0,3 :
arg offset int -9
out int8 0 :
case int8/3x0/0
tol 0
in x int8 3,0 :
arg offset int 0
out int8 0 :
case int8/3x0/1
tol 0
in x int8 3,0 :
arg offset int 1
out int8 0 :
case int8/3x0/-1
tol 0
in x int8 3,0 :
arg offset int -1
out int8 0 :
case int8/3x0/2
tol 0
in x int8 3,0 :
arg offset int 2
out int8 0 :
case int8/3x0/-2
tol 0
in x int8 3,0 :
arg offset int -2
out int8 0 :
case int8/3x0/9
tol 0
in x int8 3,0 :
arg offset int 9
out int8 0 :
case int8/3x0/-9
tol 0
in x int8 3,0 :
arg offset int -9
out int8 0 :
case int8/2x3x4/0
tol 0
in x int8 2,3,4 : 127 -128 32 -96 54 95 30 -64 66 100 30 95 -56 9 17 13 97 -44 48 71 -10 10 69 96
arg offset int 0
out int8 2,3 : 127 95 30 -56 -44 69
case int8/2x3x4/1
tol 0
in x int8 2,3,4 : 127 -128 32 -96 54 95 30 -64 66 100 30 95 -56 9 17 13 97 -44 48 71 -10 10 69 96
arg offset int 1
out int8 2,3 : -128 30 95 9 48 96
case int8/2x3x4/-1
tol 0
in x int8 2,3,4 : 127 -128 32 -96 54 95 30 -64 66 100 30 95 -56 9 17 13 97 -44 48 71 -10 10 69 96
arg offset int -1
out int8 2,2 : 54 100 97 10
case int8/2x3x4/2
tol 0
in x int8 2,3,4 : 127 -128 32 -96 54 95 30 -64 66 100 30 95 -56 9 17 13 97 -44 48 71 -10 10 69 96
arg offset int 2
out int8 2,2 : 32 -64 17 71
case int8/2x3x4/-2
tol 0
in x int8 2,3,4 : 127 -128 32 -96 54 95 30 -64 66 100 30 95 -56 9 17 13 97 -44 48 71 -10 10 69 96
arg offset int -2
out int8 2,1 : 66 -10
case int8/2x3x4/9
tol 0
in x int8 2,3,4 : 127 -128 32 -96 54 95 30 -64 66 100 30 95 -56 9 17 13 97 -44 48 71 -10 10 69 96
arg offset int 9
out int8 2,0 :
case int8/2x3x4/-9
tol 0
in x int8 2,3,4 : 127 -128 32 -96 54 95 30 -64 66 100 30 95 -56 9 17 13 97 -44 48 71 -10 10 69 96
arg offset int -9
out int8 2,0 :
case int8/2x2x3x3/0
tol 0
in x int8 2,2,3,3 : 127 -128 67 -11 44 39 88 44 36 -50 54 -19 41 -12 7 56 66 -19 -12 26 -7 -2 35 66 80 -26 40 -96 3 99 -92 -10 46 -32 31 -16
arg offset int 0
out int8 2,2,3 : 127 44 36 -50 -12 -19 -12 35 40 -96 -10 -16
case int8/2x2x3x3/1
tol 0
in x int8 2,2,3,3 : 127 -128 67 -11 44 39 88 44 36 -50 54 -19 41 -12 7 56 66 -19 -12 26 -7 -2 35 66 80 -26 40 -96 3 99 -92 -10 46 -32 31 -16
arg offset int 1
out int8 2,2,2 : -128 39 54 7 26 66 3 46
case int8/2x2x3x3/-1
tol 0
in x int8 2,2,3,3 : 127 -128 67 -11 44 39 88 44 36 -50 54 -19 41 -12 7 56 66 -19 -12 26 -7 -2 35 66 80 -26 40 -96 3 99 -92 -10 46 -32 31 -16
arg offset int -1
out int8 2,2,2 : -11 44 41 66 -2 -26 -92 31
case int8/2x2x3x3/2
tol 0
in x int8 2,2,3,3 : 127 -128 67 -11 44 39 88 44 36 -50 54 -19 41 -12 7 56 66 -19 -12 26 -7 -2 35 66 80 -26 40 -96 3 99 -92 -10 46 -32 31 -16
arg offset int 2
out int8 2,2,1 : 67 -19 -7 99
case int8/2x2x3x3/-2
tol 0
in x int8 2,2,3,3 : 127 -128 67 -11 44 39 88 44 36 -50 54 -19 41 -12 7 56 66 -19 -12 26 -7 -2 35 66 80 -26 40 -96 3 99 -92 -10 46 -32 31 -16
arg offset int -2
out int8 2,2,1 : 88 56 80 -32
case int8/2x2x3x3/9
tol 0
in x int8 2,2,3,3 : 127 -128 67 -11 44 39 88 44 36 -50 54 -19 41 -12 7 56 66 -19 -12 26 -7 -2 35 66 80 -26 40 -96 3 99 -92 -10 46 -32 31 -16
arg offset int 9
out int8 2,2,0 :
case int8/2x2x3x3/-9
tol 0
in x int8 2,2,3,3 : 127 -128 67 -11 44 39 88 44 36 -50 54 -19 41 -12 7 56 66 -19 -12 26 -7 -2 35 66 80 -26 40 -96 3 99 -92 -10 46 -32 31 -16
arg offset int -9
out int8 2,2,0 :
case int8/0x2x2/0
tol 0
in x int8 0,2,2 :
arg offset int 0
out int8 0,2 :
case int8/0x2x2/1
tol 0
in x int8 0,2,2 :
arg offset int 1
out int8 0,1 :
case int8/0x2x2/-1
tol 0
in x int8 0,2,2 :
arg offset int -1
out int8 0,1 :
case int8/0x2x2/2
tol 0
in x int8 0,2,2 :
arg offset int 2
out int8 0,0 :
case int8/0x2x2/-2
tol 0
in x int8 0,2,2 :
arg offset int -2
out int8 0,0 :
case int8/0x2x2/9
tol 0
in x int8 0,2,2 :
arg offset int 9
out int8 0,0 :
case int8/0x2x2/-9
tol 0
in x int8 0,2,2 :
arg offset int -9
out int8 0,0 :
case int8/4x3x5-whole/0
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str whole
arg offset int 0
out int8 4,3 : 127 -77 36 -24 -62 38 -93 -47 43 34 38 55
case int8/4x3x5-whole/1
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str whole
arg offset int 1
out int8 4,3 : -128 -51 -87 -95 -42 -57 -51 -41 -96 46 -77 9
case int8/4x3x5-whole/-2
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str whole
arg offset int -2
out int8 4,1 : -72 31 91 30
case int8/4x3x5-reversed/0
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str reversed
arg offset int 0
out int8 4,3 : 34 38 55 -93 -47 43 -24 -62 38 127 -77 36
case int8/4x3x5-reversed/1
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str reversed
arg offset int 1
out int8 4,3 : 46 -77 9 -51 -41 -96 -95 -42 -57 -128 -51 -87
case int8/4x3x5-reversed/-2
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str reversed
arg offset int -2
out int8 4,1 : 30 91 31 -72
case int8/4x3x5-every-second/0
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str every-second
arg offset int 0
out int8 2,3 : 127 -77 36 -93 -47 43
case int8/4x3x5-every-second/1
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str every-second
arg offset int 1
out int8 2,3 : -128 -51 -87 -51 -41 -96
case int8/4x3x5-every-second/-2
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str every-second
arg offset int -2
out int8 2,1 : -72 91
case int8/4x3x5-transposed/0
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str transposed
arg offset int 0
out int8 5,3 : 127 -50 91 -128 -62 56 95 -42 43 -10 48 -96 -49 57 43
case int8/4x3x5-transposed/1
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str transposed
arg offset int 1
out int8 5,3 : -24 10 30 -95 -47 36 45 -41 55 14 22 9 56 -56 92
case int8/4x3x5-transposed/-2
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str transposed
arg offset int -2
out int8 5,1 : -72 -36 36 -87 -66
case int64/3x4/0
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 48 3 -79 62 -77 55 28 5 -29 -86
arg offset int 0
out int64 3 : 9223372036854775807 62 -29
case int64/3x4/1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 48 3 -79 62 -77 55 28 5 -29 -86
arg offset int 1
out int64 3 : -9223372036854775808 -77 -86
case int64/3x4/-1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 48 3 -79 62 -77 55 28 5 -29 -86
arg offset int -1
out int64 2 : -79 5
case int64/3x4/2
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 48 3 -79 62 -77 55 28 5 -29 -86
arg offset int 2
out int64 2 : 48 55
case int64/3x4/-2
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 48 3 -79 62 -77 55 28 5 -29 -86
arg offset int -2
out int64 1 : 28
case int64/3x4/9
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 48 3 -79 62 -77 55 28 5 -29 -86
arg offset int 9
out int64 0 :
case int64/3x4/-9
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 48 3 -79 62 -77 55 28 5 -29 -86
arg offset int -9
out int64 0 :
case int64/4x3/0
tol 0
in x int64 4,3 : 9223372036854775807 -9223372036854775808 14 -27 -70 91 -64 -13 38 -57 -19 83
arg offset int 0
out int64 3 : 9223372036854775807 -70 38
case int64/4x3/1
tol 0
in x int64 4,3 : 9223372036854775807 -9223372036854775808 14 -27 -70 91 -64 -13 38 -57 -19 83
arg offset int 1
out int64 2 : -9223372036854775808 91
case int64/4x3/-1
tol 0
in x int64 4,3 : 9223372036854775807 -9223372036854775808 14 -27 -70 91 -64 -13 38 -57 -19 83
arg offset int -1
out int64 3 : -27 -13 83
case int64/4x3/2
tol 0
in x int64 4,3 : 9223372036854775807 -9223372036854775808 14 -27 -70 91 -64 -13 38 -57 -19 83
arg offset int 2
out int64 1 : 14
case int64/4x3/-2
tol 0
in x int64 4,3 : 9223372036854775807 -9223372036854775808 14 -27 -70 91 -64 -13 38 -57 -19 83
arg offset int -2
out int64 2 : -64 -19
case int64/4x3/9
tol 0
in x int64 4,3 : 9223372036854775807 -9223372036854775808 14 -27 -70 91 -64 -13 38 -57 -19 83
arg offset int 9
out int64 0 :
case int64/4x3/-9
tol 0
in x int64 4,3 : 9223372036854775807 -9223372036854775808 14 -27 -70 91 -64 -13 38 -57 -19 83
arg offset int -9
out int64 0 :
case int64/4x4/0
tol 0
in x int64 4,4 : 9223372036854775807 -9223372036854775808 83 98 -92 49 54 -97 80 12 -21 94 -3 -98 57 100
arg offset int 0
out int64 4 : 9223372036854775807 49 -21 100
case int64/4x4/1
tol 0
in x int64 4,4 : 9223372036854775807 -9223372036854775808 83 98 -92 49 54 -97 80 12 -21 94 -3 -98 57 100
arg offset int 1
out int64 3 : -9223372036854775808 54 94
case int64/4x4/-1
tol 0
in x int64 4,4 : 9223372036854775807 -9223372036854775808 83 98 -92 49 54 -97 80 12 -21 94 -3 -98 57 100
arg offset int -1
out int64 3 : -92 12 57
case int64/4x4/2
tol 0
in x int64 4,4 : 9223372036854775807 -9223372036854775808 83 98 -92 49 54 -97 80 12 -21 94 -3 -98 57 100
arg offset int 2
out int64 2 : 83 -97
case int64/4x4/-2
tol 0
in x int64 4,4 : 9223372036854775807 -9223372036854775808 83 98 -92 49 54 -97 80 12 -21 94 -3 -98 57 100
arg offset int -2
out int64 2 : 80 -98
case int64/4x4/9
tol 0
in x int64 4,4 : 9223372036854775807 -9223372036854775808 83 98 -92 49 54 -97 80 12 -21 94 -3 -98 57 100
arg offset int 9
out int64 0 :
case int64/4x4/-9
tol 0
in x int64 4,4 : 9223372036854775807 -9223372036854775808 83 98 -92 49 54 -97 80 12 -21 94 -3 -98 57 100
arg offset int -9
out int64 0 :
case int64/1x5/0
tol 0
in x int64 1,5 : 9223372036854775807 -9223372036854775808 18 -96 -93
arg offset int 0
out int64 1 : 9223372036854775807
case int64/1x5/1
tol 0
in x int64 1,5 : 9223372036854775807 -9223372036854775808 18 -96 -93
arg offset int 1
out int64 1 : -9223372036854775808
case int64/1x5/-1
tol 0
in x int64 1,5 : 9223372036854775807 -9223372036854775808 18 -96 -93
arg offset int -1
out int64 0 :
case int64/1x5/2
tol 0
in x int64 1,5 : 9223372036854775807 -9223372036854775808 18 -96 -93
arg offset int 2
out int64 1 : 18
case int64/1x5/-2
tol 0
in x int64 1,5 : 9223372036854775807 -9223372036854775808 18 -96 -93
arg offset int -2
out int64 0 :
case int64/1x5/9
tol 0
in x int64 1,5 : 9223372036854775807 -9223372036854775808 18 -96 -93
arg offset int 9
out int64 0 :
case int64/1x5/-9
tol 0
in x int64 1,5 : 9223372036854775807 -9223372036854775808 18 -96 -93
arg offset int -9
out int64 0 :
case int64/5x1/0
tol 0
in x int64 5,1 : 9223372036854775807 -9223372036854775808 -74 52 81
arg offset int 0
out int64 1 : 9223372036854775807
case int64/5x1/1
tol 0
in x int64 5,1 : 9223372036854775807 -9223372036854775808 -74 52 81
arg offset int 1
out int64 0 :
case int64/5x1/-1
tol 0
in x int64 5,1 : 9223372036854775807 -9223372036854775808 -74 52 81
arg offset int -1
out int64 1 : -9223372036854775808
case int64/5x1/2
tol 0
in x int64 5,1 : 9223372036854775807 -9223372036854775808 -74 52 81
arg offset int 2
out int64 0 :
case int64/5x1/-2
tol 0
in x int64 5,1 : 9223372036854775807 -9223372036854775808 -74 52 81
arg offset int -2
out int64 1 : -74
case int64/5x1/9
tol 0
in x int64 5,1 : 9223372036854775807 -9223372036854775808 -74 52 81
arg offset int 9
out int64 0 :
case int64/5x1/-9
tol 0
in x int64 5,1 : 9223372036854775807 -9223372036854775808 -74 52 81
arg offset int -9
out int64 0 :
case int64/0x3/0
tol 0
in x int64 0,3 :
arg offset int 0
out int64 0 :
case int64/0x3/1
tol 0
in x int64 0,3 :
arg offset int 1
out int64 0 :
case int64/0x3/-1
tol 0
in x int64 0,3 :
arg offset int -1
out int64 0 :
case int64/0x3/2
tol 0
in x int64 0,3 :
arg offset int 2
out int64 0 :
case int64/0x3/-2
tol 0
in x int64 0,3 :
arg offset int -2
out int64 0 :
case int64/0x3/9
tol 0
in x int64 0,3 :
arg offset int 9
out int64 0 :
case int64/0x3/-9
tol 0
in x int64 0,3 :
arg offset int -9
out int64 0 :
case int64/3x0/0
tol 0
in x int64 3,0 :
arg offset int 0
out int64 0 :
case int64/3x0/1
tol 0
in x int64 3,0 :
arg offset int 1
out int64 0 :
case int64/3x0/-1
tol 0
in x int64 3,0 :
arg offset int -1
out int64 0 :
case int64/3x0/2
tol 0
in x int64 3,0 :
arg offset int 2
out int64 0 :
case int64/3x0/-2
tol 0
in x int64 3,0 :
arg offset int -2
out int64 0 :
case int64/3x0/9
tol 0
in x int64 3,0 :
arg offset int 9
out int64 0 :
case int64/3x0/-9
tol 0
in x int64 3,0 :
arg offset int -9
out int64 0 :
case int64/2x3x4/0
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 34 -78 50 46 96 -87 65 39 -81 -71 0 57 0 77 32 -40 51 -98 24 31 -17 90
arg offset int 0
out int64 2,3 : 9223372036854775807 46 -81 0 -40 -17
case int64/2x3x4/1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 34 -78 50 46 96 -87 65 39 -81 -71 0 57 0 77 32 -40 51 -98 24 31 -17 90
arg offset int 1
out int64 2,3 : -9223372036854775808 96 -71 57 51 90
case int64/2x3x4/-1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 34 -78 50 46 96 -87 65 39 -81 -71 0 57 0 77 32 -40 51 -98 24 31 -17 90
arg offset int -1
out int64 2,2 : 50 39 32 31
case int64/2x3x4/2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 34 -78 50 46 96 -87 65 39 -81 -71 0 57 0 77 32 -40 51 -98 24 31 -17 90
arg offset int 2
out int64 2,2 : 34 -87 0 -98
case int64/2x3x4/-2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 34 -78 50 46 96 -87 65 39 -81 -71 0 57 0 77 32 -40 51 -98 24 31 -17 90
arg offset int -2
out int64 2,1 : 65 24
case int64/2x3x4/9
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 34 -78 50 46 96 -87 65 39 -81 -71 0 57 0 77 32 -40 51 -98 24 31 -17 90
arg offset int 9
out int64 2,0 :
case int64/2x3x4/-9
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 34 -78 50 46 96 -87 65 39 -81 -71 0 57 0 77 32 -40 51 -98 24 31 -17 90
arg offset int -9
out int64 2,0 :
case int64/2x2x3x3/0
tol 0
in x int64 2,2,3,3 : 9223372036854775807 -9223372036854775808 83 -86 45 31 -82 27 -27 -55 53 36 17 58 49 -62 32 -12 78 91 -86 2 -12 -76 1 13 82 63 -42 26 -46 -97 1 59 -40 67
arg offset int 0
out int64 2,2,3 : 9223372036854775807 45 -27 -55 58 -12 78 -12 82 63 -97 67
case int64/2x2x3x3/1
tol 0
in x int64 2,2,3,3 : 9223372036854775807 -9223372036854775808 83 -86 45 31 -82 27 -27 -55 53 36 17 58 49 -62 32 -12 78 91 -86 2 -12 -76 1 13 82 63 -42 26 -46 -97 1 59 -40 67
arg offset int 1
out int64 2,2,2 : -9223372036854775808 31 53 49 91 -76 -42 1
case int64/2x2x3x3/-1
tol 0
in x int64 2,2,3,3 : 9223372036854775807 -9223372036854775808 83 -86 45 31 -82 27 -27 -55 53 36 17 58 49 -62 32 -12 78 91 -86 2 -12 -76 1 13 82 63 -42 26 -46 -97 1 59 -40 67
arg offset int -1
out int64 2,2,2 : -86 27 17 32 2 13 -46 -40
case int64/2x2x3x3/2
tol 0
in x int64 2,2,3,3 : 9223372036854775807 -9223372036854775808 83 -86 45 31 -82 27 -27 -55 53 36 17 58 49 -62 32 -12 78 91 -86 2 -12 -76 1 13 82 63 -42 26 -46 -97 1 59 -40 67
arg offset int 2
out int64 2,2,1 : 83 36 -86 26
case int64/2x2x3x3/-2
tol 0
in x int64 2,2,3,3 : 9223372036854775807 -9223372036854775808 83 -86 45 31 -82 27 -27 -55 53 36 17 58 49 -62 32 -12 78 91 -86 2 -12 -76 1 13 82 63 -42 26 -46 -97 1 59 -40 67
arg offset int -2
out int64 2,2,1 : -82 -62 1 59
case int64/2x2x3x3/9
tol 0
in x int64 2,2,3,3 : 9223372036854775807 -9223372036854775808 83 -86 45 31 -82 27 -27 -55 53 36 17 58 49 -62 32 -12 78 91 -86 2 -12 -76 1 13 82 63 -42 26 -46 -97 1 59 -40 67
arg offset int 9
out int64 2,2,0 :
case int64/2x2x3x3/-9
tol 0
in x int64 2,2,3,3 : 9223372036854775807 -9223372036854775808 83 -86 45 31 -82 27 -27 -55 53 36 17 58 49 -62 32 -12 78 91 -86 2 -12 -76 1 13 82 63 -42 26 -46 -97 1 59 -40 67
arg offset int -9
out int64 2,2,0 :
case int64/0x2x2/0
tol 0
in x int64 0,2,2 :
arg offset int 0
out int64 0,2 :
case int64/0x2x2/1
tol 0
in x int64 0,2,2 :
arg offset int 1
out int64 0,1 :
case int64/0x2x2/-1
tol 0
in x int64 0,2,2 :
arg offset int -1
out int64 0,1 :
case int64/0x2x2/2
tol 0
in x int64 0,2,2 :
arg offset int 2
out int64 0,0 :
case int64/0x2x2/-2
tol 0
in x int64 0,2,2 :
arg offset int -2
out int64 0,0 :
case int64/0x2x2/9
tol 0
in x int64 0,2,2 :
arg offset int 9
out int64 0,0 :
case int64/0x2x2/-9
tol 0
in x int64 0,2,2 :
arg offset int -9
out int64 0,0 :
case int64/4x3x5-whole/0
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str whole
arg offset int 0
out int64 4,3 : 9223372036854775807 -73 -27 29 48 8 -45 -100 53 -3 -91 -36
case int64/4x3x5-whole/1
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str whole
arg offset int 1
out int64 4,3 : -9223372036854775808 -44 -37 50 46 -85 -3 45 -48 -50 -94 -83
case int64/4x3x5-whole/-2
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str whole
arg offset int -2
out int64 4,1 : -66 -100 6 -7
case int64/4x3x5-reversed/0
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str reversed
arg offset int 0
out int64 4,3 : -3 -91 -36 -45 -100 53 29 48 8 9223372036854775807 -73 -27
case int64/4x3x5-reversed/1
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str reversed
arg offset int 1
out int64 4,3 : -50 -94 -83 -3 45 -48 50 46 -85 -9223372036854775808 -44 -37
case int64/4x3x5-reversed/-2
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str reversed
arg offset int -2
out int64 4,1 : -7 6 -100 -66
case int64/4x3x5-every-second/0
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str every-second
arg offset int 0
out int64 2,3 : 9223372036854775807 -73 -27 -45 -100 53
case int64/4x3x5-every-second/1
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str every-second
arg offset int 1
out int64 2,3 : -9223372036854775808 -44 -37 -3 45 -48
case int64/4x3x5-every-second/-2
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str every-second
arg offset int -2
out int64 2,1 : -66 6
case int64/4x3x5-transposed/0
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str transposed
arg offset int 0
out int64 5,3 : 9223372036854775807 -81 6 -9223372036854775808 48 -1 58 46 53 -11 80 -48 -53 -31 76
case int64/4x3x5-transposed/1
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str transposed
arg offset int 1
out int64 5,3 : 29 46 -7 50 -100 -91 39 45 -36 34 77 -83 27 -96 79
case int64/4x3x5-transposed/-2
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str transposed
arg offset int -2
out int64 5,1 : -66 -79 -27 -37 56
case uint8/3x4/0
tol 0
in x uint8 3,4 : 255 0 84 93 6 17 36 84 67 47 31 65
arg offset int 0
out uint8 3 : 255 17 31
case uint8/3x4/1
tol 0
in x uint8 3,4 : 255 0 84 93 6 17 36 84 67 47 31 65
arg offset int 1
out uint8 3 : 0 36 65
case uint8/3x4/-1
tol 0
in x uint8 3,4 : 255 0 84 93 6 17 36 84 67 47 31 65
arg offset int -1
out uint8 2 : 6 47
case uint8/3x4/2
tol 0
in x uint8 3,4 : 255 0 84 93 6 17 36 84 67 47 31 65
arg offset int 2
out uint8 2 : 84 84
case uint8/3x4/-2
tol 0
in x uint8 3,4 : 255 0 84 93 6 17 36 84 67 47 31 65
arg offset int -2
out uint8 1 : 67
case uint8/3x4/9
tol 0
in x uint8 3,4 : 255 0 84 93 6 17 36 84 67 47 31 65
arg offset int 9
out uint8 0 :
case uint8/3x4/-9
tol 0
in x uint8 3,4 : 255 0 84 93 6 17 36 84 67 47 31 65
arg offset int -9
out uint8 0 :
case uint8/4x3/0
tol 0
in x uint8 4,3 : 255 0 20 46 76 82 35 47 95 54 81 42
arg offset int 0
out uint8 3 : 255 76 95
case uint8/4x3/1
tol 0
in x uint8 4,3 : 255 0 20 46 76 82 35 47 95 54 81 42
arg offset int 1
out uint8 2 : 0 82
case uint8/4x3/-1
tol 0
in x uint8 4,3 : 255 0 20 46 76 82 35 47 95 54 81 42
arg offset int -1
out uint8 3 : 46 47 42
case uint8/4x3/2
tol 0
in x uint8 4,3 : 255 0 20 46 76 82 35 47 95 54 81 42
arg offset int 2
out uint8 1 : 20
case uint8/4x3/-2
tol 0
in x uint8 4,3 : 255 0 20 46 76 82 35 47 95 54 81 42
arg offset int -2
out uint8 2 : 35 81
case uint8/4x3/9
tol 0
in x uint8 4,3 : 255 0 20 46 76 82 35 47 95 54 81 42
arg offset int 9
out uint8 0 :
case uint8/4x3/-9
tol 0
in x uint8 4,3 : 255 0 20 46 76 82 35 47 95 54 81 42
arg offset int -9
out uint8 0 :
case uint8/4x4/0
tol 0
in x uint8 4,4 : 255 0 5 63 19 33 83 67 19 29 58 92 72 15 55 7
arg offset int 0
out uint8 4 : 255 33 58 7
case uint8/4x4/1
tol 0
in x uint8 4,4 : 255 0 5 63 19 33 83 67 19 29 58 92 72 15 55 7
arg offset int 1
out uint8 3 : 0 83 92
case uint8/4x4/-1
tol 0
in x uint8 4,4 : 255 0 5 63 19 33 83 67 19 29 58 92 72 15 55 7
arg offset int -1
out uint8 3 : 19 29 55
case uint8/4x4/2
tol 0
in x uint8 4,4 : 255 0 5 63 19 33 83 67 19 29 58 92 72 15 55 7
arg offset int 2
out uint8 2 : 5 67
case uint8/4x4/-2
tol 0
in x uint8 4,4 : 255 0 5 63 19 33 83 67 19 29 58 92 72 15 55 7
arg offset int -2
out uint8 2 : 19 15
case uint8/4x4/9
tol 0
in x uint8 4,4 : 255 0 5 63 19 33 83 67 19 29 58 92 72 15 55 7
arg offset int 9
out uint8 0 :
case uint8/4x4/-9
tol 0
in x uint8 4,4 : 255 0 5 63 19 33 83 67 19 29 58 92 72 15 55 7
arg offset int -9
out uint8 0 :
case uint8/1x5/0
tol 0
in x uint8 1,5 : 255 0 17 47 82
arg offset int 0
out uint8 1 : 255
case uint8/1x5/1
tol 0
in x uint8 1,5 : 255 0 17 47 82
arg offset int 1
out uint8 1 : 0
case uint8/1x5/-1
tol 0
in x uint8 1,5 : 255 0 17 47 82
arg offset int -1
out uint8 0 :
case uint8/1x5/2
tol 0
in x uint8 1,5 : 255 0 17 47 82
arg offset int 2
out uint8 1 : 17
case uint8/1x5/-2
tol 0
in x uint8 1,5 : 255 0 17 47 82
arg offset int -2
out uint8 0 :
case uint8/1x5/9
tol 0
in x uint8 1,5 : 255 0 17 47 82
arg offset int 9
out uint8 0 :
case uint8/1x5/-9
tol 0
in x uint8 1,5 : 255 0 17 47 82
arg offset int -9
out uint8 0 :
case uint8/5x1/0
tol 0
in x uint8 5,1 : 255 0 58 60 28
arg offset int 0
out uint8 1 : 255
case uint8/5x1/1
tol 0
in x uint8 5,1 : 255 0 58 60 28
arg offset int 1
out uint8 0 :
case uint8/5x1/-1
tol 0
in x uint8 5,1 : 255 0 58 60 28
arg offset int -1
out uint8 1 : 0
case uint8/5x1/2
tol 0
in x uint8 5,1 : 255 0 58 60 28
arg offset int 2
out uint8 0 :
case uint8/5x1/-2
tol 0
in x uint8 5,1 : 255 0 58 60 28
arg offset int -2
out uint8 1 : 58
case uint8/5x1/9
tol 0
in x uint8 5,1 : 255 0 58 60 28
arg offset int 9
out uint8 0 :
case uint8/5x1/-9
tol 0
in x uint8 5,1 : 255 0 58 60 28
arg offset int -9
out uint8 0 :
case uint8/0x3/0
tol 0
in x uint8 0,3 :
arg offset int 0
out uint8 0 :
case uint8/0x3/1
tol 0
in x uint8 0,3 :
arg offset int 1
out uint8 0 :
case uint8/0x3/-1
tol 0
in x uint8 0,3 :
arg offset int -1
out uint8 0 :
case uint8/0x3/2
tol 0
in x uint8 0,3 :
arg offset int 2
out uint8 0 :
case uint8/0x3/-2
tol 0
in x uint8 0,3 :
arg offset int -2
out uint8 0 :
case uint8/0x3/9
tol 0
in x uint8 0,3 :
arg offset int 9
out uint8 0 :
case uint8/0x3/-9
tol 0
in x uint8 0,3 :
arg offset int -9
out uint8 0 :
case uint8/3x0/0
tol 0
in x uint8 3,0 :
arg offset int 0
out uint8 0 :
case uint8/3x0/1
tol 0
in x uint8 3,0 :
arg offset int 1
out uint8 0 :
case uint8/3x0/-1
tol 0
in x uint8 3,0 :
arg offset int -1
out uint8 0 :
case uint8/3x0/2
tol 0
in x uint8 3,0 :
arg offset int 2
out uint8 0 :
case uint8/3x0/-2
tol 0
in x uint8 3,0 :
arg offset int -2
out uint8 0 :
case uint8/3x0/9
tol 0
in x uint8 3,0 :
arg offset int 9
out uint8 0 :
case uint8/3x0/-9
tol 0
in x uint8 3,0 :
arg offset int -9
out uint8 0 :
case uint8/2x3x4/0
tol 0
in x uint8 2,3,4 : 255 0 7 93 33 56 38 100 73 66 96 6 1 81 29 36 20 18 5 55 100 48 9 58
arg offset int 0
out uint8 2,3 : 255 56 96 1 18 9
case uint8/2x3x4/1
tol 0
in x uint8 2,3,4 : 255 0 7 93 33 56 38 100 73 66 96 6 1 81 29 36 20 18 5 55 100 48 9 58
arg offset int 1
out uint8 2,3 : 0 38 6 81 5 58
case uint8/2x3x4/-1
tol 0
in x uint8 2,3,4 : 255 0 7 93 33 56 38 100 73 66 96 6 1 81 29 36 20 18 5 55 100 48 9 58
arg offset int -1
out uint8 2,2 : 33 66 20 48
case uint8/2x3x4/2
tol 0
in x uint8 2,3,4 : 255 0 7 93 33 56 38 100 73 66 96 6 1 81 29 36 20 18 5 55 100 48 9 58
arg offset int 2
out uint8 2,2 : 7 100 29 55
case uint8/2x3x4/-2
tol 0
in x uint8 2,3,4 : 255 0 7 93 33 56 38 100 73 66 96 6 1 81 29 36 20 18 5 55 100 48 9 58
arg offset int -2
out uint8 2,1 : 73 100
case uint8/2x3x4/9
tol 0
in x uint8 2,3,4 : 255 0 7 93 33 56 38 100 73 66 96 6 1 81 29 36 20 18 5 55 100 48 9 58
arg offset int 9
out uint8 2,0 :
case uint8/2x3x4/-9
tol 0
in x uint8 2,3,4 : 255 0 7 93 33 56 38 100 73 66 96 6 1 81 29 36 20 18 5 55 100 48 9 58
arg offset int -9
out uint8 2,0 :
case uint8/2x2x3x3/0
tol 0
in x uint8 2,2,3,3 : 255 0 97 56 27 28 3 32 52 9 27 42 99 63 2 39 89 19 25 19 26 55 20 86 1 2 44 28 40 33 23 89 52 81 8 48
arg offset int 0
out uint8 2,2,3 : 255 27 52 9 63 19 25 20 44 28 89 48
case uint8/2x2x3x3/1
tol 0
in x uint8 2,2,3,3 : 255 0 97 56 27 28 3 32 52 9 27 42 99 63 2 39 89 19 25 19 26 55 20 86 1 2 44 28 40 33 23 89 52 81 8 48
arg offset int 1
out uint8 2,2,2 : 0 28 27 2 19 86 40 52
case uint8/2x2x3x3/-1
tol 0
in x uint8 2,2,3,3 : 255 0 97 56 27 28 3 32 52 9 27 42 99 63 2 39 89 19 25 19 26 55 20 86 1 2 44 28 40 33 23 89 52 81 8 48
arg offset int -1
out uint8 2,2,2 : 56 32 99 89 55 2 23 8
case uint8/2x2x3x3/2
tol 0
in x uint8 2,2,3,3 : 255 0 97 56 27 28 3 32 52 9 27 42 99 63 2 39 89 19 25 19 26 55 20 86 1 2 44 28 40 33 23 89 52 81 8 48
arg offset int 2
out uint8 2,2,1 : 97 42 26 33
case uint8/2x2x3x3/-2
tol 0
in x uint8 2,2,3,3 : 255 0 97 56 27 28 3 32 52 9 27 42 99 63 2 39 89 19 25 19 26 55 20 86 1 2 44 28 40 33 23 89 52 81 8 48
arg offset int -2
out uint8 2,2,1 : 3 39 1 81
case uint8/2x2x3x3/9
tol 0
in x uint8 2,2,3,3 : 255 0 97 56 27 28 3 32 52 9 27 42 99 63 2 39 89 19 25 19 26 55 20 86 1 2 44 28 40 33 23 89 52 81 8 48
arg offset int 9
out uint8 2,2,0 :
case uint8/2x2x3x3/-9
tol 0
in x uint8 2,2,3,3 : 255 0 97 56 27 28 3 32 52 9 27 42 99 63 2 39 89 19 25 19 26 55 20 86 1 2 44 28 40 33 23 89 52 81 8 48
arg offset int -9
out uint8 2,2,0 :
case uint8/0x2x2/0
tol 0
in x uint8 0,2,2 :
arg offset int 0
out uint8 0,2 :
case uint8/0x2x2/1
tol 0
in x uint8 0,2,2 :
arg offset int 1
out uint8 0,1 :
case uint8/0x2x2/-1
tol 0
in x uint8 0,2,2 :
arg offset int -1
out uint8 0,1 :
case uint8/0x2x2/2
tol 0
in x uint8 0,2,2 :
arg offset int 2
out uint8 0,0 :
case uint8/0x2x2/-2
tol 0
in x uint8 0,2,2 :
arg offset int -2
out uint8 0,0 :
case uint8/0x2x2/9
tol 0
in x uint8 0,2,2 :
arg offset int 9
out uint8 0,0 :
case uint8/0x2x2/-9
tol 0
in x uint8 0,2,2 :
arg offset int -9
out uint8 0,0 :
case uint8/4x3x5-whole/0
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str whole
arg offset int 0
out uint8 4,3 : 255 11 76 96 4 8 86 0 100 94 89 94
case uint8/4x3x5-whole/1
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str whole
arg offset int 1
out uint8 4,3 : 0 45 71 82 73 43 37 12 79 86 37 100
case uint8/4x3x5-whole/-2
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str whole
arg offset int -2
out uint8 4,1 : 75 31 87 52
case uint8/4x3x5-reversed/0
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str reversed
arg offset int 0
out uint8 4,3 : 94 89 94 86 0 100 96 4 8 255 11 76
case uint8/4x3x5-reversed/1
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str reversed
arg offset int 1
out uint8 4,3 : 86 37 100 37 12 79 82 73 43 0 45 71
case uint8/4x3x5-reversed/-2
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str reversed
arg offset int -2
out uint8 4,1 : 52 87 31 75
case uint8/4x3x5-every-second/0
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str every-second
arg offset int 0
out uint8 2,3 : 255 11 76 86 0 100
case uint8/4x3x5-every-second/1
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str every-second
arg offset int 1
out uint8 2,3 : 0 45 71 37 12 79
case uint8/4x3x5-every-second/-2
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str every-second
arg offset int -2
out uint8 2,1 : 75 87
case uint8/4x3x5-transposed/0
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str transposed
arg offset int 0
out uint8 5,3 : 255 54 87 0 4 59 65 73 100 76 55 79 89 62 48
case uint8/4x3x5-transposed/1
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str transposed
arg offset int 1
out uint8 5,3 : 96 53 52 82 0 7 50 12 94 32 65 100 7 17 80
case uint8/4x3x5-transposed/-2
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str transposed
arg offset int -2
out uint8 5,1 : 75 39 76 71 100
case uint64/3x4/0
tol 0
in x uint64 3,4 : 18446744073709551615 0 83 0 50 61 86 1 67 14 95 43
arg offset int 0
out uint64 3 : 18446744073709551615 61 95
case uint64/3x4/1
tol 0
in x uint64 3,4 : 18446744073709551615 0 83 0 50 61 86 1 67 14 95 43
arg offset int 1
out uint64 3 : 0 86 43
case uint64/3x4/-1
tol 0
in x uint64 3,4 : 18446744073709551615 0 83 0 50 61 86 1 67 14 95 43
arg offset int -1
out uint64 2 : 50 14
case uint64/3x4/2
tol 0
in x uint64 3,4 : 18446744073709551615 0 83 0 50 61 86 1 67 14 95 43
arg offset int 2
out uint64 2 : 83 1
case uint64/3x4/-2
tol 0
in x uint64 3,4 : 18446744073709551615 0 83 0 50 61 86 1 67 14 95 43
arg offset int -2
out uint64 1 : 67
case uint64/3x4/9
tol 0
in x uint64 3,4 : 18446744073709551615 0 83 0 50 61 86 1 67 14 95 43
arg offset int 9
out uint64 0 :
case uint64/3x4/-9
tol 0
in x uint64 3,4 : 18446744073709551615 0 83 0 50 61 86 1 67 14 95 43
arg offset int -9
out uint64 0 :
case uint64/4x3/0
tol 0
in x uint64 4,3 : 18446744073709551615 0 64 88 28 1 3 14 23 53 30 30
arg offset int 0
out uint64 3 : 18446744073709551615 28 23
case uint64/4x3/1
tol 0
in x uint64 4,3 : 18446744073709551615 0 64 88 28 1 3 14 23 53 30 30
arg offset int 1
out uint64 2 : 0 1
case uint64/4x3/-1
tol 0
in x uint64 4,3 : 18446744073709551615 0 64 88 28 1 3 14 23 53 30 30
arg offset int -1
out uint64 3 : 88 14 30
case uint64/4x3/2
tol 0
in x uint64 4,3 : 18446744073709551615 0 64 88 28 1 3 14 23 53 30 30
arg offset int 2
out uint64 1 : 64
case uint64/4x3/-2
tol 0
in x uint64 4,3 : 18446744073709551615 0 64 88 28 1 3 14 23 53 30 30
arg offset int -2
out uint64 2 : 3 30
case uint64/4x3/9
tol 0
in x uint64 4,3 : 18446744073709551615 0 64 88 28 1 3 14 23 53 30 30
arg offset int 9
out uint64 0 :
case uint64/4x3/-9
tol 0
in x uint64 4,3 : 18446744073709551615 0 64 88 28 1 3 14 23 53 30 30
arg offset int -9
out uint64 0 :
case uint64/4x4/0
tol 0
in x uint64 4,4 : 18446744073709551615 0 93 37 12 45 66 79 36 8 25 34 20 33 47 9
arg offset int 0
out uint64 4 : 18446744073709551615 45 25 9
case uint64/4x4/1
tol 0
in x uint64 4,4 : 18446744073709551615 0 93 37 12 45 66 79 36 8 25 34 20 33 47 9
arg offset int 1
out uint64 3 : 0 66 34
case uint64/4x4/-1
tol 0
in x uint64 4,4 : 18446744073709551615 0 93 37 12 45 66 79 36 8 25 34 20 33 47 9
arg offset int -1
out uint64 3 : 12 8 47
case uint64/4x4/2
tol 0
in x uint64 4,4 : 18446744073709551615 0 93 37 12 45 66 79 36 8 25 34 20 33 47 9
arg offset int 2
out uint64 2 : 93 79
case uint64/4x4/-2
tol 0
in x uint64 4,4 : 18446744073709551615 0 93 37 12 45 66 79 36 8 25 34 20 33 47 9
arg offset int -2
out uint64 2 : 36 33
case uint64/4x4/9
tol 0
in x uint64 4,4 : 18446744073709551615 0 93 37 12 45 66 79 36 8 25 34 20 33 47 9
arg offset int 9
out uint64 0 :
case uint64/4x4/-9
tol 0
in x uint64 4,4 : 18446744073709551615 0 93 37 12 45 66 79 36 8 25 34 20 33 47 9
arg offset int -9
out uint64 0 :
case uint64/1x5/0
tol 0
in x uint64 1,5 : 18446744073709551615 0 1 59 63
arg offset int 0
out uint64 1 : 18446744073709551615
case uint64/1x5/1
tol 0
in x uint64 1,5 : 18446744073709551615 0 1 59 63
arg offset int 1
out uint64 1 : 0
case uint64/1x5/-1
tol 0
in x uint64 1,5 : 18446744073709551615 0 1 59 63
arg offset int -1
out uint64 0 :
case uint64/1x5/2
tol 0
in x uint64 1,5 : 18446744073709551615 0 1 59 63
arg offset int 2
out uint64 1 : 1
case uint64/1x5/-2
tol 0
in x uint64 1,5 : 18446744073709551615 0 1 59 63
arg offset int -2
out uint64 0 :
case uint64/1x5/9
tol 0
in x uint64 1,5 : 18446744073709551615 0 1 59 63
arg offset int 9
out uint64 0 :
case uint64/1x5/-9
tol 0
in x uint64 1,5 : 18446744073709551615 0 1 59 63
arg offset int -9
out uint64 0 :
case uint64/5x1/0
tol 0
in x uint64 5,1 : 18446744073709551615 0 0 42 95
arg offset int 0
out uint64 1 : 18446744073709551615
case uint64/5x1/1
tol 0
in x uint64 5,1 : 18446744073709551615 0 0 42 95
arg offset int 1
out uint64 0 :
case uint64/5x1/-1
tol 0
in x uint64 5,1 : 18446744073709551615 0 0 42 95
arg offset int -1
out uint64 1 : 0
case uint64/5x1/2
tol 0
in x uint64 5,1 : 18446744073709551615 0 0 42 95
arg offset int 2
out uint64 0 :
case uint64/5x1/-2
tol 0
in x uint64 5,1 : 18446744073709551615 0 0 42 95
arg offset int -2
out uint64 1 : 0
case uint64/5x1/9
tol 0
in x uint64 5,1 : 18446744073709551615 0 0 42 95
arg offset int 9
out uint64 0 :
case uint64/5x1/-9
tol 0
in x uint64 5,1 : 18446744073709551615 0 0 42 95
arg offset int -9
out uint64 0 :
case uint64/0x3/0
tol 0
in x uint64 0,3 :
arg offset int 0
out uint64 0 :
case uint64/0x3/1
tol 0
in x uint64 0,3 :
arg offset int 1
out uint64 0 :
case uint64/0x3/-1
tol 0
in x uint64 0,3 :
arg offset int -1
out uint64 0 :
case uint64/0x3/2
tol 0
in x uint64 0,3 :
arg offset int 2
out uint64 0 :
case uint64/0x3/-2
tol 0
in x uint64 0,3 :
arg offset int -2
out uint64 0 :
case uint64/0x3/9
tol 0
in x uint64 0,3 :
arg offset int 9
out uint64 0 :
case uint64/0x3/-9
tol 0
in x uint64 0,3 :
arg offset int -9
out uint64 0 :
case uint64/3x0/0
tol 0
in x uint64 3,0 :
arg offset int 0
out uint64 0 :
case uint64/3x0/1
tol 0
in x uint64 3,0 :
arg offset int 1
out uint64 0 :
case uint64/3x0/-1
tol 0
in x uint64 3,0 :
arg offset int -1
out uint64 0 :
case uint64/3x0/2
tol 0
in x uint64 3,0 :
arg offset int 2
out uint64 0 :
case uint64/3x0/-2
tol 0
in x uint64 3,0 :
arg offset int -2
out uint64 0 :
case uint64/3x0/9
tol 0
in x uint64 3,0 :
arg offset int 9
out uint64 0 :
case uint64/3x0/-9
tol 0
in x uint64 3,0 :
arg offset int -9
out uint64 0 :
case uint64/2x3x4/0
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 31 98 2 48 75 76 52 26 0 76 55 97 17 78 67 60 28 80 58 57 56 68
arg offset int 0
out uint64 2,3 : 18446744073709551615 48 0 55 60 56
case uint64/2x3x4/1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 31 98 2 48 75 76 52 26 0 76 55 97 17 78 67 60 28 80 58 57 56 68
arg offset int 1
out uint64 2,3 : 0 75 76 97 28 68
case uint64/2x3x4/-1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 31 98 2 48 75 76 52 26 0 76 55 97 17 78 67 60 28 80 58 57 56 68
arg offset int -1
out uint64 2,2 : 2 26 67 57
case uint64/2x3x4/2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 31 98 2 48 75 76 52 26 0 76 55 97 17 78 67 60 28 80 58 57 56 68
arg offset int 2
out uint64 2,2 : 31 76 17 80
case uint64/2x3x4/-2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 31 98 2 48 75 76 52 26 0 76 55 97 17 78 67 60 28 80 58 57 56 68
arg offset int -2
out uint64 2,1 : 52 58
case uint64/2x3x4/9
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 31 98 2 48 75 76 52 26 0 76 55 97 17 78 67 60 28 80 58 57 56 68
arg offset int 9
out uint64 2,0 :
case uint64/2x3x4/-9
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 31 98 2 48 75 76 52 26 0 76 55 97 17 78 67 60 28 80 58 57 56 68
arg offset int -9
out uint64 2,0 :
case uint64/2x2x3x3/0
tol 0
in x uint64 2,2,3,3 : 18446744073709551615 0 22 68 37 89 53 5 39 12 70 75 16 77 82 27 24 63 72 78 69 17 14 41 21 24 24 8 24 40 85 79 18 61 100 20
arg offset int 0
out uint64 2,2,3 : 18446744073709551615 37 39 12 77 63 72 14 24 8 79 20
case uint64/2x2x3x3/1
tol 0
in x uint64 2,2,3,3 : 18446744073709551615 0 22 68 37 89 53 5 39 12 70 75 16 77 82 27 24 63 72 78 69 17 14 41 21 24 24 8 24 40 85 79 18 61 100 20
arg offset int 1
out uint64 2,2,2 : 0 89 70 82 78 41 24 18
case uint64/2x2x3x3/-1
tol 0
in x uint64 2,2,3,3 : 18446744073709551615 0 22 68 37 89 53 5 39 12 70 75 16 77 82 27 24 63 72 78 69 17 14 41 21 24 24 8 24 40 85 79 18 61 100 20
arg offset int -1
out uint64 2,2,2 : 68 5 16 24 17 24 85 100
case uint64/2x2x3x3/2
tol 0
in x uint64 2,2,3,3 : 18446744073709551615 0 22 68 37 89 53 5 39 12 70 75 16 77 82 27 24 63 72 78 69 17 14 41 21 24 24 8 24 40 85 79 18 61 100 20
arg offset int 2
out uint64 2,2,1 : 22 75 69 40
case uint64/2x2x3x3/-2
tol 0
in x uint64 2,2,3,3 : 18446744073709551615 0 22 68 37 89 53 5 39 12 70 75 16 77 82 27 24 63 72 78 69 17 14 41 21 24 24 8 24 40 85 79 18 61 100 20
arg offset int -2
out uint64 2,2,1 : 53 27 21 61
case uint64/2x2x3x3/9
tol 0
in x uint64 2,2,3,3 : 18446744073709551615 0 22 68 37 89 53 5 39 12 70 75 16 77 82 27 24 63 72 78 69 17 14 41 21 24 24 8 24 40 85 79 18 61 100 20
arg offset int 9
out uint64 2,2,0 :
case uint64/2x2x3x3/-9
tol 0
in x uint64 2,2,3,3 : 18446744073709551615 0 22 68 37 89 53 5 39 12 70 75 16 77 82 27 24 63 72 78 69 17 14 41 21 24 24 8 24 40 85 79 18 61 100 20
arg offset int -9
out uint64 2,2,0 :
case uint64/0x2x2/0
tol 0
in x uint64 0,2,2 :
arg offset int 0
out uint64 0,2 :
case uint64/0x2x2/1
tol 0
in x uint64 0,2,2 :
arg offset int 1
out uint64 0,1 :
case uint64/0x2x2/-1
tol 0
in x uint64 0,2,2 :
arg offset int -1
out uint64 0,1 :
case uint64/0x2x2/2
tol 0
in x uint64 0,2,2 :
arg offset int 2
out uint64 0,0 :
case uint64/0x2x2/-2
tol 0
in x uint64 0,2,2 :
arg offset int -2
out uint64 0,0 :
case uint64/0x2x2/9
tol 0
in x uint64 0,2,2 :
arg offset int 9
out uint64 0,0 :
case uint64/0x2x2/-9
tol 0
in x uint64 0,2,2 :
arg offset int -9
out uint64 0,0 :
case uint64/4x3x5-whole/0
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str whole
arg offset int 0
out uint64 4,3 : 18446744073709551615 37 45 78 71 73 69 86 76 31 26 3
case uint64/4x3x5-whole/1
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str whole
arg offset int 1
out uint64 4,3 : 0 57 66 86 42 87 53 2 74 77 81 17
case uint64/4x3x5-whole/-2
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str whole
arg offset int -2
out uint64 4,1 : 57 10 44 29
case uint64/4x3x5-reversed/0
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str reversed
arg offset int 0
out uint64 4,3 : 31 26 3 69 86 76 78 71 73 18446744073709551615 37 45
case uint64/4x3x5-reversed/1
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str reversed
arg offset int 1
out uint64 4,3 : 77 81 17 53 2 74 86 42 87 0 57 66
case uint64/4x3x5-reversed/-2
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str reversed
arg offset int -2
out uint64 4,1 : 29 44 10 57
case uint64/4x3x5-every-second/0
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str every-second
arg offset int 0
out uint64 2,3 : 18446744073709551615 37 45 69 86 76
case uint64/4x3x5-every-second/1
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str every-second
arg offset int 1
out uint64 2,3 : 0 57 66 53 2 74
case uint64/4x3x5-every-second/-2
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str every-second
arg offset int -2
out uint64 2,1 : 57 44
case uint64/4x3x5-transposed/0
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str transposed
arg offset int 0
out uint64 5,3 : 18446744073709551615 46 44 0 71 30 48 42 76 99 10 74 1 21 57
case uint64/4x3x5-transposed/1
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str transposed
arg offset int 1
out uint64 5,3 : 78 31 29 86 86 81 99 2 3 35 10 17 70 69 61
case uint64/4x3x5-transposed/-2
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str transposed
arg offset int -2
out uint64 5,1 : 57 47 45 66 61
case float32/3x4/0
tol 0
in x float32 3,4 : be0bd730 3fd19007 3eb34e30 3fba4194 3ffe8a18 bff623ba bf9d7b17 bf8a0643 3fa528bb 3fc40d5d bf9409c7 bf8acb14
arg offset int 0
out float32 3 : be0bd730 bff623ba bf9409c7
case float32/3x4/1
tol 0
in x float32 3,4 : be0bd730 3fd19007 3eb34e30 3fba4194 3ffe8a18 bff623ba bf9d7b17 bf8a0643 3fa528bb 3fc40d5d bf9409c7 bf8acb14
arg offset int 1
out float32 3 : 3fd19007 bf9d7b17 bf8acb14
case float32/3x4/-1
tol 0
in x float32 3,4 : be0bd730 3fd19007 3eb34e30 3fba4194 3ffe8a18 bff623ba bf9d7b17 bf8a0643 3fa528bb 3fc40d5d bf9409c7 bf8acb14
arg offset int -1
out float32 2 : 3ffe8a18 3fc40d5d
case float32/3x4/2
tol 0
in x float32 3,4 : be0bd730 3fd19007 3eb34e30 3fba4194 3ffe8a18 bff623ba bf9d7b17 bf8a0643 3fa528bb 3fc40d5d bf9409c7 bf8acb14
arg offset int 2
out float32 2 : 3eb34e30 bf8a0643
case float32/3x4/-2
tol 0
in x float32 3,4 : be0bd730 3fd19007 3eb34e30 3fba4194 3ffe8a18 bff623ba bf9d7b17 bf8a0643 3fa528bb 3fc40d5d bf9409c7 bf8acb14
arg offset int -2
out float32 1 : 3fa528bb
case float32/3x4/9
tol 0
in x float32 3,4 : be0bd730 3fd19007 3eb34e30 3fba4194 3ffe8a18 bff623ba bf9d7b17 bf8a0643 3fa528bb 3fc40d5d bf9409c7 bf8acb14
arg offset int 9
out float32 0 :
case float32/3x4/-9
tol 0
in x float32 3,4 : be0bd730 3fd19007 3eb34e30 3fba4194 3ffe8a18 bff623ba bf9d7b17 bf8a0643 3fa528bb 3fc40d5d bf9409c7 bf8acb14
arg offset int -9
out float32 0 :
case float32/4x3/0
tol 0
in x float32 4,3 : 3fe70ece 3f5b5b42 3e3029ac 3f800260 bfc05848 bebe6510 3f849eea bfe33eda bfff6e29 bf5f9f90 3f9a6b0e 3efbfbf2
arg offset int 0
out float32 3 : 3fe70ece bfc05848 bfff6e29
case float32/4x3/1
tol 0
in x float32 4,3 : 3fe70ece 3f5b5b42 3e3029ac 3f800260 bfc05848 bebe6510 3f849eea bfe33eda bfff6e29 bf5f9f90 3f9a6b0e 3efbfbf2
arg offset int 1
out float32 2 : 3f5b5b42 bebe6510
case float32/4x3/-1
tol 0
in x float32 4,3 : 3fe70ece 3f5b5b42 3e3029ac 3f800260 bfc05848 bebe6510 3f849eea bfe33eda bfff6e29 bf5f9f90 3f9a6b0e 3efbfbf2
arg offset int -1
out float32 3 : 3f800260 bfe33eda 3efbfbf2
case float32/4x3/2
tol 0
in x float32 4,3 : 3fe70ece 3f5b5b42 3e3029ac 3f800260 bfc05848 bebe6510 3f849eea bfe33eda bfff6e29 bf5f9f90 3f9a6b0e 3efbfbf2
arg offset int 2
out float32 1 : 3e3029ac
case float32/4x3/-2
tol 0
in x float32 4,3 : 3fe70ece 3f5b5b42 3e3029ac 3f800260 bfc05848 bebe6510 3f849eea bfe33eda bfff6e29 bf5f9f90 3f9a6b0e 3efbfbf2
arg offset int -2
out float32 2 : 3f849eea 3f9a6b0e
case float32/4x3/9
tol 0
in x float32 4,3 : 3fe70ece 3f5b5b42 3e3029ac 3f800260 bfc05848 bebe6510 3f849eea bfe33eda bfff6e29 bf5f9f90 3f9a6b0e 3efbfbf2
arg offset int 9
out float32 0 :
case float32/4x3/-9
tol 0
in x float32 4,3 : 3fe70ece 3f5b5b42 3e3029ac 3f800260 bfc05848 bebe6510 3f849eea bfe33eda bfff6e29 bf5f9f90 3f9a6b0e 3efbfbf2
arg offset int -9
out float32 0 :
case float32/4x4/0
tol 0
in x float32 4,4 : bfe363d0 3f44364e 3c01958e 3ffe9908 3e8f4afd bfbb0150 3fb34726 3fd0058e bf40729c 3eb18cc8 bf2af0ac 3d10cf5b bee5c178 3fbf0bda bf83a7ae 3fe990a5
arg offset int 0
out float32 4 : bfe363d0 bfbb0150 bf2af0ac 3fe990a5
case float32/4x4/1
tol 0
in x float32 4,4 : bfe363d0 3f44364e 3c01958e 3ffe9908 3e8f4afd bfbb0150 3fb34726 3fd0058e bf40729c 3eb18cc8 bf2af0ac 3d10cf5b bee5c178 3fbf0bda bf83a7ae 3fe990a5
arg offset int 1
out float32 3 : 3f44364e 3fb34726 3d10cf5b
case float32/4x4/-1
tol 0
in x float32 4,4 : bfe363d0 3f44364e 3c01958e 3ffe9908 3e8f4afd bfbb0150 3fb34726 3fd0058e bf40729c 3eb18cc8 bf2af0ac 3d10cf5b bee5c178 3fbf0bda bf83a7ae 3fe990a5
arg offset int -1
out float32 3 : 3e8f4afd 3eb18cc8 bf83a7ae
case float32/4x4/2
tol 0
in x float32 4,4 : bfe363d0 3f44364e 3c01958e 3ffe9908 3e8f4afd bfbb0150 3fb34726 3fd0058e bf40729c 3eb18cc8 bf2af0ac 3d10cf5b bee5c178 3fbf0bda bf83a7ae 3fe990a5
arg offset int 2
out float32 2 : 3c01958e 3fd0058e
case float32/4x4/-2
tol 0
in x float32 4,4 : bfe363d0 3f44364e 3c01958e 3ffe9908 3e8f4afd bfbb0150 3fb34726 3fd0058e bf40729c 3eb18cc8 bf2af0ac 3d10cf5b bee5c178 3fbf0bda bf83a7ae 3fe990a5
arg offset int -2
out float32 2 : bf40729c 3fbf0bda
case float32/4x4/9
tol 0
in x float32 4,4 : bfe363d0 3f44364e 3c01958e 3ffe9908 3e8f4afd bfbb0150 3fb34726 3fd0058e bf40729c 3eb18cc8 bf2af0ac 3d10cf5b bee5c178 3fbf0bda bf83a7ae 3fe990a5
arg offset int 9
out float32 0 :
case float32/4x4/-9
tol 0
in x float32 4,4 : bfe363d0 3f44364e 3c01958e 3ffe9908 3e8f4afd bfbb0150 3fb34726 3fd0058e bf40729c 3eb18cc8 bf2af0ac 3d10cf5b bee5c178 3fbf0bda bf83a7ae 3fe990a5
arg offset int -9
out float32 0 :
case float32/1x5/0
tol 0
in x float32 1,5 : bfd9ef6d bf0ef791 3dcf1919 3fca98e8 3fe88d08
arg offset int 0
out float32 1 : bfd9ef6d
case float32/1x5/1
tol 0
in x float32 1,5 : bfd9ef6d bf0ef791 3dcf1919 3fca98e8 3fe88d08
arg offset int 1
out float32 1 : bf0ef791
case float32/1x5/-1
tol 0
in x float32 1,5 : bfd9ef6d bf0ef791 3dcf1919 3fca98e8 3fe88d08
arg offset int -1
out float32 0 :
case float32/1x5/2
tol 0
in x float32 1,5 : bfd9ef6d bf0ef791 3dcf1919 3fca98e8 3fe88d08
arg offset int 2
out float32 1 : 3dcf1919
case float32/1x5/-2
tol 0
in x float32 1,5 : bfd9ef6d bf0ef791 3dcf1919 3fca98e8 3fe88d08
arg offset int -2
out float32 0 :
case float32/1x5/9
tol 0
in x float32 1,5 : bfd9ef6d bf0ef791 3dcf1919 3fca98e8 3fe88d08
arg offset int 9
out float32 0 :
case float32/1x5/-9
tol 0
in x float32 1,5 : bfd9ef6d bf0ef791 3dcf1919 3fca98e8 3fe88d08
arg offset int -9
out float32 0 :
case float32/5x1/0
tol 0
in x float32 5,1 : bf98fca4 3f3eeda3 bd16f031 bfadfea3 3f8b2f3b
arg offset int 0
out float32 1 : bf98fca4
case float32/5x1/1
tol 0
in x float32 5,1 : bf98fca4 3f3eeda3 bd16f031 bfadfea3 3f8b2f3b
arg offset int 1
out float32 0 :
case float32/5x1/-1
tol 0
in x float32 5,1 : bf98fca4 3f3eeda3 bd16f031 bfadfea3 3f8b2f3b
arg offset int -1
out float32 1 : 3f3eeda3
case float32/5x1/2
tol 0
in x float32 5,1 : bf98fca4 3f3eeda3 bd16f031 bfadfea3 3f8b2f3b
arg offset int 2
out float32 0 :
case float32/5x1/-2
tol 0
in x float32 5,1 : bf98fca4 3f3eeda3 bd16f031 bfadfea3 3f8b2f3b
arg offset int -2
out float32 1 : bd16f031
case float32/5x1/9
tol 0
in x float32 5,1 : bf98fca4 3f3eeda3 bd16f031 bfadfea3 3f8b2f3b
arg offset int 9
out float32 0 :
case float32/5x1/-9
tol 0
in x float32 5,1 : bf98fca4 3f3eeda3 bd16f031 bfadfea3 3f8b2f3b
arg offset int -9
out float32 0 :
case float32/0x3/0
tol 0
in x float32 0,3 :
arg offset int 0
out float32 0 :
case float32/0x3/1
tol 0
in x float32 0,3 :
arg offset int 1
out float32 0 :
case float32/0x3/-1
tol 0
in x float32 0,3 :
arg offset int -1
out float32 0 :
case float32/0x3/2
tol 0
in x float32 0,3 :
arg offset int 2
out float32 0 :
case float32/0x3/-2
tol 0
in x float32 0,3 :
arg offset int -2
out float32 0 :
case float32/0x3/9
tol 0
in x float32 0,3 :
arg offset int 9
out float32 0 :
case float32/0x3/-9
tol 0
in x float32 0,3 :
arg offset int -9
out float32 0 :
case float32/3x0/0
tol 0
in x float32 3,0 :
arg offset int 0
out float32 0 :
case float32/3x0/1
tol 0
in x float32 3,0 :
arg offset int 1
out float32 0 :
case float32/3x0/-1
tol 0
in x float32 3,0 :
arg offset int -1
out float32 0 :
case float32/3x0/2
tol 0
in x float32 3,0 :
arg offset int 2
out float32 0 :
case float32/3x0/-2
tol 0
in x float32 3,0 :
arg offset int -2
out float32 0 :
case float32/3x0/9
tol 0
in x float32 3,0 :
arg offset int 9
out float32 0 :
case float32/3x0/-9
tol 0
in x float32 3,0 :
arg offset int -9
out float32 0 :
case float32/2x3x4/0
tol 0
in x float32 2,3,4 : 3ec4f8ec bfdfa667 bfb952fc 3fb2c913 bfc1aac2 3f2bb673 3faf5b52 3fe0a73c bfac8f26 bf102ab9 bfd6db3b bf9966b0 bfaa2311 bfb55d8f 3f51d693 bf5666f0 3edeabfa 3ea3127c bf766b75 3f193d8e bfb4237b 3ee6b1a4 3f9c2ef3 bed35de6
arg offset int 0
out float32 2,3 : 3ec4f8ec 3f2bb673 bfd6db3b bfaa2311 3ea3127c 3f9c2ef3
case float32/2x3x4/1
tol 0
in x float32 2,3,4 : 3ec4f8ec bfdfa667 bfb952fc 3fb2c913 bfc1aac2 3f2bb673 3faf5b52 3fe0a73c bfac8f26 bf102ab9 bfd6db3b bf9966b0 bfaa2311 bfb55d8f 3f51d693 bf5666f0 3edeabfa 3ea3127c bf766b75 3f193d8e bfb4237b 3ee6b1a4 3f9c2ef3 bed35de6
arg offset int 1
out float32 2,3 : bfdfa667 3faf5b52 bf9966b0 bfb55d8f bf766b75 bed35de6
case float32/2x3x4/-1
tol 0
in x float32 2,3,4 : 3ec4f8ec bfdfa667 bfb952fc 3fb2c913 bfc1aac2 3f2bb673 3faf5b52 3fe0a73c bfac8f26 bf102ab9 bfd6db3b bf9966b0 bfaa2311 bfb55d8f 3f51d693 bf5666f0 3edeabfa 3ea3127c bf766b75 3f193d8e bfb4237b 3ee6b1a4 3f9c2ef3 bed35de6
arg offset int -1
out float32 2,2 : bfc1aac2 bf102ab9 3edeabfa 3ee6b1a4
case float32/2x3x4/2
tol 0
in x float32 2,3,4 : 3ec4f8ec bfdfa667 bfb952fc 3fb2c913 bfc1aac2 3f2bb673 3faf5b52 3fe0a73c bfac8f26 bf102ab9 bfd6db3b bf9966b0 bfaa2311 bfb55d8f 3f51d693 bf5666f0 3edeabfa 3ea3127c bf766b75 3f193d8e bfb4237b 3ee6b1a4 3f9c2ef3 bed35de6
arg offset int 2
out float32 2,2 : bfb952fc 3fe0a73c 3f51d693 3f193d8e
case float32/2x3x4/-2
tol 0
in x float32 2,3,4 : 3ec4f8ec bfdfa667 bfb952fc 3fb2c913 bfc1aac2 3f2bb673 3faf5b52 3fe0a73c bfac8f26 bf102ab9 bfd6db3b bf9966b0 bfaa2311 bfb55d8f 3f51d693 bf5666f0 3edeabfa 3ea3127c bf766b75 3f193d8e bfb4237b 3ee6b1a4 3f9c2ef3 bed35de6
arg offset int -2
out float32 2,1 : bfac8f26 bfb4237b
case float32/2x3x4/9
tol 0
in x float32 2,3,4 : 3ec4f8ec bfdfa667 bfb952fc 3fb2c913 bfc1aac2 3f2bb673 3faf5b52 3fe0a73c bfac8f26 bf102ab9 bfd6db3b bf9966b0 bfaa2311 bfb55d8f 3f51d693 bf5666f0 3edeabfa 3ea3127c bf766b75 3f193d8e bfb4237b 3ee6b1a4 3f9c2ef3 bed35de6
arg offset int 9
out float32 2,0 :
case float32/2x3x4/-9
tol 0
in x float32 2,3,4 : 3ec4f8ec bfdfa667 bfb952fc 3fb2c913 bfc1aac2 3f2bb673 3faf5b52 3fe0a73c bfac8f26 bf102ab9 bfd6db3b bf9966b0 bfaa2311 bfb55d8f 3f51d693 bf5666f0 3edeabfa 3ea3127c bf766b75 3f193d8e bfb4237b 3ee6b1a4 3f9c2ef3 bed35de6
arg offset int -9
out float32 2,0 :
case float32/2x2x3x3/0
tol 0
in x float32 2,2,3,3 : bf310f93 bfb67314 bfa82611 3fd013b6 bfa2dc97 3f70407a 3eea61b7 bf0c97fc befea18e be20538e 3f3747d9 3fc81e6a bfd60d20 3f97e430 bf391f92 bef298f5 bf0081b6 3fb120dc 3fb58ed8 3fedc8a4 bf83edf4 bd977822 3fa999e6 3edacd3f bfe74d78 beb52961 3fe1cb6f bf74ec32 bf524427 bfdd58b7 3f4145db bfff3db7 3fd97e87 bf12980e be8259df bfd76047
arg offset int 0
out float32 2,2,3 : bf310f93 bfa2dc97 befea18e be20538e 3f97e430 3fb120dc 3fb58ed8 3fa999e6 3fe1cb6f bf74ec32 bfff3db7 bfd76047
case float32/2x2x3x3/1
tol 0
in x float32 2,2,3,3 : bf310f93 bfb67314 bfa82611 3fd013b6 bfa2dc97 3f70407a 3eea61b7 bf0c97fc befea18e be20538e 3f3747d9 3fc81e6a bfd60d20 3f97e430 bf391f92 bef298f5 bf0081b6 3fb120dc 3fb58ed8 3fedc8a4 bf83edf4 bd977822 3fa999e6 3edacd3f bfe74d78 beb52961 3fe1cb6f bf74ec32 bf524427 bfdd58b7 3f4145db bfff3db7 3fd97e87 bf12980e be8259df bfd76047
arg offset int 1
out float32 2,2,2 : bfb67314 3f70407a 3f3747d9 bf391f92 3fedc8a4 3edacd3f bf524427 3fd97e87
case float32/2x2x3x3/-1
tol 0
in x float32 2,2,3,3 : bf310f93 bfb67314 bfa82611 3fd013b6 bfa2dc97 3f70407a 3eea61b7 bf0c97fc befea18e be20538e 3f3747d9 3fc81e6a bfd60d20 3f97e430 bf391f92 bef298f5 bf0081b6 3fb120dc 3fb58ed8 3fedc8a4 bf83edf4 bd977822 3fa999e6 3edacd3f bfe74d78 beb52961 3fe1cb6f bf74ec32 bf524427 bfdd58b7 3f4145db bfff3db7 3fd97e87 bf12980e be8259df bfd76047
arg offset int -1
out float32 2,2,2 : 3fd013b6 bf0c97fc bfd60d20 bf0081b6 bd977822 beb52961 3f4145db be8259df
case float32/2x2x3x3/2
tol 0
in x float32 2,2,3,3 : bf310f93 bfb67314 bfa82611 3fd013b6 bfa2dc97 3f70407a 3eea61b7 bf0c97fc befea18e be20538e 3f3747d9 3fc81e6a bfd60d20 3f97e430 bf391f92 bef298f5 bf0081b6 3fb120dc 3fb58ed8 3fedc8a4 bf83edf4 bd977822 3fa999e6 3edacd3f bfe74d78 beb52961 3fe1cb6f bf74ec32 bf524427 bfdd58b7 3f4145db bfff3db7 3fd97e87 bf12980e be8259df bfd76047
arg offset int 2
out float32 2,2,1 : bfa82611 3fc81e6a bf83edf4 bfdd58b7
case float32/2x2x3x3/-2
tol 0
in x float32 2,2,3,3 : bf310f93 bfb67314 bfa82611 3fd013b6 bfa2dc97 3f70407a 3eea61b7 bf0c97fc befea18e be20538e 3f3747d9 3fc81e6a bfd60d20 3f97e430 bf391f92 bef298f5 bf0081b6 3fb120dc 3fb58ed8 3fedc8a4 bf83edf4 bd977822 3fa999e6 3edacd3f bfe74d78 beb52961 3fe1cb6f bf74ec32 bf524427 bfdd58b7 3f4145db bfff3db7 3fd97e87 bf12980e be8259df bfd76047
arg offset int -2
out float32 2,2,1 : 3eea61b7 bef298f5 bfe74d78 bf12980e
case float32/2x2x3x3/9
tol 0
in x float32 2,2,3,3 : bf310f93 bfb67314 bfa82611 3fd013b6 bfa2dc97 3f70407a 3eea61b7 bf0c97fc befea18e be20538e 3f3747d9 3fc81e6a bfd60d20 3f97e430 bf391f92 bef298f5 bf0081b6 3fb120dc 3fb58ed8 3fedc8a4 bf83edf4 bd977822 3fa999e6 3edacd3f bfe74d78 beb52961 3fe1cb6f bf74ec32 bf524427 bfdd58b7 3f4145db bfff3db7 3fd97e87 bf12980e be8259df bfd76047
arg offset int 9
out float32 2,2,0 :
case float32/2x2x3x3/-9
tol 0
in x float32 2,2,3,3 : bf310f93 bfb67314 bfa82611 3fd013b6 bfa2dc97 3f70407a 3eea61b7 bf0c97fc befea18e be20538e 3f3747d9 3fc81e6a bfd60d20 3f97e430 bf391f92 bef298f5 bf0081b6 3fb120dc 3fb58ed8 3fedc8a4 bf83edf4 bd977822 3fa999e6 3edacd3f bfe74d78 beb52961 3fe1cb6f bf74ec32 bf524427 bfdd58b7 3f4145db bfff3db7 3fd97e87 bf12980e be8259df bfd76047
arg offset int -9
out float32 2,2,0 :
case float32/0x2x2/0
tol 0
in x float32 0,2,2 :
arg offset int 0
out float32 0,2 :
case float32/0x2x2/1
tol 0
in x float32 0,2,2 :
arg offset int 1
out float32 0,1 :
case float32/0x2x2/-1
tol 0
in x float32 0,2,2 :
arg offset int -1
out float32 0,1 :
case float32/0x2x2/2
tol 0
in x float32 0,2,2 :
arg offset int 2
out float32 0,0 :
case float32/0x2x2/-2
tol 0
in x float32 0,2,2 :
arg offset int -2
out float32 0,0 :
case float32/0x2x2/9
tol 0
in x float32 0,2,2 :
arg offset int 9
out float32 0,0 :
case float32/0x2x2/-9
tol 0
in x float32 0,2,2 :
arg offset int -9
out float32 0,0 :
case float32/4x3x5-whole/0
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str whole
arg offset int 0
out float32 4,3 : 3f31b6e3 3fb214c8 3fa8cedb 3f464588 bf5a6416 bfac6902 bf89788f 3f3ae61f bfb66df3 3fbb22b1 bef9f86c 3ef55e90
case float32/4x3x5-whole/1
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str whole
arg offset int 1
out float32 4,3 : 3f2297b3 bfa0504a 3feefdc8 3fe77399 3fa3ad92 3f951f1c befd7dec 3fba5704 bffa7f46 3effe65f 3f2fa9da 3f2fe970
case float32/4x3x5-whole/-2
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str whole
arg offset int -2
out float32 4,1 : bf10c784 bff1fdec be9daf7d be349f2b
case float32/4x3x5-reversed/0
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str reversed
arg offset int 0
out float32 4,3 : 3fbb22b1 bef9f86c 3ef55e90 bf89788f 3f3ae61f bfb66df3 3f464588 bf5a6416 bfac6902 3f31b6e3 3fb214c8 3fa8cedb
case float32/4x3x5-reversed/1
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str reversed
arg offset int 1
out float32 4,3 : 3effe65f 3f2fa9da 3f2fe970 befd7dec 3fba5704 bffa7f46 3fe77399 3fa3ad92 3f951f1c 3f2297b3 bfa0504a 3feefdc8
case float32/4x3x5-reversed/-2
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str reversed
arg offset int -2
out float32 4,1 : be349f2b be9daf7d bff1fdec bf10c784
case float32/4x3x5-every-second/0
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str every-second
arg offset int 0
out float32 2,3 : 3f31b6e3 3fb214c8 3fa8cedb bf89788f 3f3ae61f bfb66df3
case float32/4x3x5-every-second/1
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str every-second
arg offset int 1
out float32 2,3 : 3f2297b3 bfa0504a 3feefdc8 befd7dec 3fba5704 bffa7f46
case float32/4x3x5-every-second/-2
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str every-second
arg offset int -2
out float32 2,1 : bf10c784 be9daf7d
case float32/4x3x5-transposed/0
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str transposed
arg offset int 0
out float32 5,3 : 3f31b6e3 bd10d741 be9daf7d 3f2297b3 bf5a6416 bfcdff7e bfbec6da 3fa3ad92 bfb66df3 3ea3a053 3efee716 bffa7f46 3f38e82b 3ff792ce 3feadc72
case float32/4x3x5-transposed/1
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str transposed
arg offset int 1
out float32 5,3 : 3f464588 3fa882e3 be349f2b 3fe77399 3f3ae61f bfdaa684 be62eb88 3fba5704 3ef55e90 bfb5dc2b bfb67458 3f2fe970 3c63318a 3f9739fc bf215d6d
case float32/4x3x5-transposed/-2
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str transposed
arg offset int -2
out float32 5,1 : bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1
case float64/3x4/0
tol 0
in x float64 3,4 : 3fc9b18c23754000 bfc196f7b3282330 3ffb86073e6eb716 3ff7c51cda033ce0 bfe0e9d784e7d438 3fec4b3f34ad7fb0 3fe77176c5f74160 bffe4c87de5c8e88 3ff9f7c8f919c38a 3fe127a71c8d3cd4 bffdc6cbb35d25e6 bff59cf02e2984ee
arg offset int 0
out float64 3 : 3fc9b18c23754000 3fec4b3f34ad7fb0 bffdc6cbb35d25e6
case float64/3x4/1
tol 0
in x float64 3,4 : 3fc9b18c23754000 bfc196f7b3282330 3ffb86073e6eb716 3ff7c51cda033ce0 bfe0e9d784e7d438 3fec4b3f34ad7fb0 3fe77176c5f74160 bffe4c87de5c8e88 3ff9f7c8f919c38a 3fe127a71c8d3cd4 bffdc6cbb35d25e6 bff59cf02e2984ee
arg offset int 1
out float64 3 : bfc196f7b3282330 3fe77176c5f74160 bff59cf02e2984ee
case float64/3x4/-1
tol 0
in x float64 3,4 : 3fc9b18c23754000 bfc196f7b3282330 3ffb86073e6eb716 3ff7c51cda033ce0 bfe0e9d784e7d438 3fec4b3f34ad7fb0 3fe77176c5f74160 bffe4c87de5c8e88 3ff9f7c8f919c38a 3fe127a71c8d3cd4 bffdc6cbb35d25e6 bff59cf02e2984ee
arg offset int -1
out float64 2 : bfe0e9d784e7d438 3fe127a71c8d3cd4
case float64/3x4/2
tol 0
in x float64 3,4 : 3fc9b18c23754000 bfc196f7b3282330 3ffb86073e6eb716 3ff7c51cda033ce0 bfe0e9d784e7d438 3fec4b3f34ad7fb0 3fe77176c5f74160 bffe4c87de5c8e88 3ff9f7c8f919c38a 3fe127a71c8d3cd4 bffdc6cbb35d25e6 bff59cf02e2984ee
arg offset int 2
out float64 2 : 3ffb86073e6eb716 bffe4c87de5c8e88
case float64/3x4/-2
tol 0
in x float64 3,4 : 3fc9b18c23754000 bfc196f7b3282330 3ffb86073e6eb716 3ff7c51cda033ce0 bfe0e9d784e7d438 3fec4b3f34ad7fb0 3fe77176c5f74160 bffe4c87de5c8e88 3ff9f7c8f919c38a 3fe127a71c8d3cd4 bffdc6cbb35d25e6 bff59cf02e2984ee
arg offset int -2
out float64 1 : 3ff9f7c8f919c38a
case float64/3x4/9
tol 0
in x float64 3,4 : 3fc9b18c23754000 bfc196f7b3282330 3ffb86073e6eb716 3ff7c51cda033ce0 bfe0e9d784e7d438 3fec4b3f34ad7fb0 3fe77176c5f74160 bffe4c87de5c8e88 3ff9f7c8f919c38a 3fe127a71c8d3cd4 bffdc6cbb35d25e6 bff59cf02e2984ee
arg offset int 9
out float64 0 :
case float64/3x4/-9
tol 0
in x float64 3,4 : 3fc9b18c23754000 bfc196f7b3282330 3ffb86073e6eb716 3ff7c51cda033ce0 bfe0e9d784e7d438 3fec4b3f34ad7fb0 3fe77176c5f74160 bffe4c87de5c8e88 3ff9f7c8f919c38a 3fe127a71c8d3cd4 bffdc6cbb35d25e6 bff59cf02e2984ee
arg offset int -9
out float64 0 :
case float64/4x3/0
tol 0
in x float64 4,3 : bf8b1828674acc00 bfeb2a75fdcd7ab8 bff12a0b86434848 bffa5758670139c4 3ffe1ffc3f6f962a 3ff2aaff9e259a60 3fabca051d71a140 bff2b639b82a64d8 3fdf7597510561f8 bffe1dfed0123c5c bf8a02ee552a9d00 3f9f6f47d7415d80
arg offset int 0
out float64 3 : bf8b1828674acc00 3ffe1ffc3f6f962a 3fdf7597510561f8
case float64/4x3/1
tol 0
in x float64 4,3 : bf8b1828674acc00 bfeb2a75fdcd7ab8 bff12a0b86434848 bffa5758670139c4 3ffe1ffc3f6f962a 3ff2aaff9e259a60 3fabca051d71a140 bff2b639b82a64d8 3fdf7597510561f8 bffe1dfed0123c5c bf8a02ee552a9d00 3f9f6f47d7415d80
arg offset int 1
out float64 2 : bfeb2a75fdcd7ab8 3ff2aaff9e259a60
case float64/4x3/-1
tol 0
in x float64 4,3 : bf8b1828674acc00 bfeb2a75fdcd7ab8 bff12a0b86434848 bffa5758670139c4 3ffe1ffc3f6f962a 3ff2aaff9e259a60 3fabca051d71a140 bff2b639b82a64d8 3fdf7597510561f8 bffe1dfed0123c5c bf8a02ee552a9d00 3f9f6f47d7415d80
arg offset int -1
out float64 3 : bffa5758670139c4 bff2b639b82a64d8 3f9f6f47d7415d80
case float64/4x3/2
tol 0
in x float64 4,3 : bf8b1828674acc00 bfeb2a75fdcd7ab8 bff12a0b86434848 bffa5758670139c4 3ffe1ffc3f6f962a 3ff2aaff9e259a60 3fabca051d71a140 bff2b639b82a64d8 3fdf7597510561f8 bffe1dfed0123c5c bf8a02ee552a9d00 3f9f6f47d7415d80
arg offset int 2
out float64 1 : bff12a0b86434848
case float64/4x3/-2
tol 0
in x float64 4,3 : bf8b1828674acc00 bfeb2a75fdcd7ab8 bff12a0b86434848 bffa5758670139c4 3ffe1ffc3f6f962a 3ff2aaff9e259a60 3fabca051d71a140 bff2b639b82a64d8 3fdf7597510561f8 bffe1dfed0123c5c bf8a02ee552a9d00 3f9f6f47d7415d80
arg offset int -2
out float64 2 : 3fabca051d71a140 bf8a02ee552a9d00
case float64/4x3/9
tol 0
in x float64 4,3 : bf8b1828674acc00 bfeb2a75fdcd7ab8 bff12a0b86434848 bffa5758670139c4 3ffe1ffc3f6f962a 3ff2aaff9e259a60 3fabca051d71a140 bff2b639b82a64d8 3fdf7597510561f8 bffe1dfed0123c5c bf8a02ee552a9d00 3f9f6f47d7415d80
arg offset int 9
out float64 0 :
case float64/4x3/-9
tol 0
in x float64 4,3 : bf8b1828674acc00 bfeb2a75fdcd7ab8 bff12a0b86434848 bffa5758670139c4 3ffe1ffc3f6f962a 3ff2aaff9e259a60 3fabca051d71a140 bff2b639b82a64d8 3fdf7597510561f8 bffe1dfed0123c5c bf8a02ee552a9d00 3f9f6f47d7415d80
arg offset int -9
out float64 0 :
case float64/4x4/0
tol 0
in x float64 4,4 : 3fff327106bb0730 3fcb0b8e74709820 3fd4626fa4317908 3fe26345350223ac bfe15409efd41e00 bff81318f4d5574e 3fe6b46f0d326058 3ff998d230dd66e8 3fef213fbb546ef0 3fbe7041f302c040 3ff781c9efe0b29e bfe23011c04edeac bfe08af54a8bacc4 3ffe6d5b3fef2cba 3fffad7c0c8f5310 bfe3a6864897aafc
arg offset int 0
out float64 4 : 3fff327106bb0730 bff81318f4d5574e 3ff781c9efe0b29e bfe3a6864897aafc
case float64/4x4/1
tol 0
in x float64 4,4 : 3fff327106bb0730 3fcb0b8e74709820 3fd4626fa4317908 3fe26345350223ac bfe15409efd41e00 bff81318f4d5574e 3fe6b46f0d326058 3ff998d230dd66e8 3fef213fbb546ef0 3fbe7041f302c040 3ff781c9efe0b29e bfe23011c04edeac bfe08af54a8bacc4 3ffe6d5b3fef2cba 3fffad7c0c8f5310 bfe3a6864897aafc
arg offset int 1
out float64 3 : 3fcb0b8e74709820 3fe6b46f0d326058 bfe23011c04edeac
case float64/4x4/-1
tol 0
in x float64 4,4 : 3fff327106bb0730 3fcb0b8e74709820 3fd4626fa4317908 3fe26345350223ac bfe15409efd41e00 bff81318f4d5574e 3fe6b46f0d326058 3ff998d230dd66e8 3fef213fbb546ef0 3fbe7041f302c040 3ff781c9efe0b29e bfe23011c04edeac bfe08af54a8bacc4 3ffe6d5b3fef2cba 3fffad7c0c8f5310 bfe3a6864897aafc
arg offset int -1
out float64 3 : bfe15409efd41e00 3fbe7041f302c040 3fffad7c0c8f5310
case float64/4x4/2
tol 0
in x float64 4,4 : 3fff327106bb0730 3fcb0b8e74709820 3fd4626fa4317908 3fe26345350223ac bfe15409efd41e00 bff81318f4d5574e 3fe6b46f0d326058 3ff998d230dd66e8 3fef213fbb546ef0 3fbe7041f302c040 3ff781c9efe0b29e bfe23011c04edeac bfe08af54a8bacc4 3ffe6d5b3fef2cba 3fffad7c0c8f5310 bfe3a6864897aafc
arg offset int 2
out float64 2 : 3fd4626fa4317908 3ff998d230dd66e8
case float64/4x4/-2
tol 0
in x float64 4,4 : 3fff327106bb0730 3fcb0b8e74709820 3fd4626fa4317908 3fe26345350223ac bfe15409efd41e00 bff81318f4d5574e 3fe6b46f0d326058 3ff998d230dd66e8 3fef213fbb546ef0 3fbe7041f302c040 3ff781c9efe0b29e bfe23011c04edeac bfe08af54a8bacc4 3ffe6d5b3fef2cba 3fffad7c0c8f5310 bfe3a6864897aafc
arg offset int -2
out float64 2 : 3fef213fbb546ef0 3ffe6d5b3fef2cba
case float64/4x4/9
tol 0
in x float64 4,4 : 3fff327106bb0730 3fcb0b8e74709820 3fd4626fa4317908 3fe26345350223ac bfe15409efd41e00 bff81318f4d5574e 3fe6b46f0d326058 3ff998d230dd66e8 3fef213fbb546ef0 3fbe7041f302c040 3ff781c9efe0b29e bfe23011c04edeac bfe08af54a8bacc4 3ffe6d5b3fef2cba 3fffad7c0c8f5310 bfe3a6864897aafc
arg offset int 9
out float64 0 :
case float64/4x4/-9
tol 0
in x float64 4,4 : 3fff327106bb0730 3fcb0b8e74709820 3fd4626fa4317908 3fe26345350223ac bfe15409efd41e00 bff81318f4d5574e 3fe6b46f0d326058 3ff998d230dd66e8 3fef213fbb546ef0 3fbe7041f302c040 3ff781c9efe0b29e bfe23011c04edeac bfe08af54a8bacc4 3ffe6d5b3fef2cba 3fffad7c0c8f5310 bfe3a6864897aafc
arg offset int -9
out float64 0 :
case float64/1x5/0
tol 0
in x float64 1,5 : 3ff120be88bf6062 bff73666a526309e 3fdc0fb3067b7008 bfdabf93f0a9ace0 3fe05332b49bfcc4
arg offset int 0
out float64 1 : 3ff120be88bf6062
case float64/1x5/1
tol 0
in x float64 1,5 : 3ff120be88bf6062 bff73666a526309e 3fdc0fb3067b7008 bfdabf93f0a9ace0 3fe05332b49bfcc4
arg offset int 1
out float64 1 : bff73666a526309e
case float64/1x5/-1
tol 0
in x float64 1,5 : 3ff120be88bf6062 bff73666a526309e 3fdc0fb3067b7008 bfdabf93f0a9ace0 3fe05332b49bfcc4
arg offset int -1
out float64 0 :
case float64/1x5/2
tol 0
in x float64 1,5 : 3ff120be88bf6062 bff73666a526309e 3fdc0fb3067b7008 bfdabf93f0a9ace0 3fe05332b49bfcc4
arg offset int 2
out float64 1 : 3fdc0fb3067b7008
case float64/1x5/-2
tol 0
in x float64 1,5 : 3ff120be88bf6062 bff73666a526309e 3fdc0fb3067b7008 bfdabf93f0a9ace0 3fe05332b49bfcc4
arg offset int -2
out float64 0 :
case float64/1x5/9
tol 0
in x float64 1,5 : 3ff120be88bf6062 bff73666a526309e 3fdc0fb3067b7008 bfdabf93f0a9ace0 3fe05332b49bfcc4
arg offset int 9
out float64 0 :
case float64/1x5/-9
tol 0
in x float64 1,5 : 3ff120be88bf6062 bff73666a526309e 3fdc0fb3067b7008 bfdabf93f0a9ace0 3fe05332b49bfcc4
arg offset int -9
out float64 0 :
case float64/5x1/0
tol 0
in x float64 5,1 : bffe2ab503392dee bfe3c33fc6cdd2f4 bffb46e4718bd260 bfe873e7116a7b98 bfb8bb01b5033aa0
arg offset int 0
out float64 1 : bffe2ab503392dee
case float64/5x1/1
tol 0
in x float64 5,1 : bffe2ab503392dee bfe3c33fc6cdd2f4 bffb46e4718bd260 bfe873e7116a7b98 bfb8bb01b5033aa0
arg offset int 1
out float64 0 :
case float64/5x1/-1
tol 0
in x float64 5,1 : bffe2ab503392dee bfe3c33fc6cdd2f4 bffb46e4718bd260 bfe873e7116a7b98 bfb8bb01b5033aa0
arg offset int -1
out float64 1 : bfe3c33fc6cdd2f4
case float64/5x1/2
tol 0
in x float64 5,1 : bffe2ab503392dee bfe3c33fc6cdd2f4 bffb46e4718bd260 bfe873e7116a7b98 bfb8bb01b5033aa0
arg offset int 2
out float64 0 :
case float64/5x1/-2
tol 0
in x float64 5,1 : bffe2ab503392dee bfe3c33fc6cdd2f4 bffb46e4718bd260 bfe873e7116a7b98 bfb8bb01b5033aa0
arg offset int -2
out float64 1 : bffb46e4718bd260
case float64/5x1/9
tol 0
in x float64 5,1 : bffe2ab503392dee bfe3c33fc6cdd2f4 bffb46e4718bd260 bfe873e7116a7b98 bfb8bb01b5033aa0
arg offset int 9
out float64 0 :
case float64/5x1/-9
tol 0
in x float64 5,1 : bffe2ab503392dee bfe3c33fc6cdd2f4 bffb46e4718bd260 bfe873e7116a7b98 bfb8bb01b5033aa0
arg offset int -9
out float64 0 :
case float64/0x3/0
tol 0
in x float64 0,3 :
arg offset int 0
out float64 0 :
case float64/0x3/1
tol 0
in x float64 0,3 :
arg offset int 1
out float64 0 :
case float64/0x3/-1
tol 0
in x float64 0,3 :
arg offset int -1
out float64 0 :
case float64/0x3/2
tol 0
in x float64 0,3 :
arg offset int 2
out float64 0 :
case float64/0x3/-2
tol 0
in x float64 0,3 :
arg offset int -2
out float64 0 :
case float64/0x3/9
tol 0
in x float64 0,3 :
arg offset int 9
out float64 0 :
case float64/0x3/-9
tol 0
in x float64 0,3 :
arg offset int -9
out float64 0 :
case float64/3x0/0
tol 0
in x float64 3,0 :
arg offset int 0
out float64 0 :
case float64/3x0/1
tol 0
in x float64 3,0 :
arg offset int 1
out float64 0 :
case float64/3x0/-1
tol 0
in x float64 3,0 :
arg offset int -1
out float64 0 :
case float64/3x0/2
tol 0
in x float64 3,0 :
arg offset int 2
out float64 0 :
case float64/3x0/-2
tol 0
in x float64 3,0 :
arg offset int -2
out float64 0 :
case float64/3x0/9
tol 0
in x float64 3,0 :
arg offset int 9
out float64 0 :
case float64/3x0/-9
tol 0
in x float64 3,0 :
arg offset int -9
out float64 0 :
case float64/2x3x4/0
tol 0
in x float64 2,3,4 : bff5765d8d4c0608 3ffcb0f2ee5e250e 3ffabf21ad07b8de bfdb4d15d7c491a8 3ffc62dc7bc7329a 3ff7adda58332888 bfe49c8236e3b598 3fc4da77d8a1cfd0 bff112353b4db71a 3ff90551d5e2bd70 3fe1a9dc09410df0 bfdb9a6bb80b48e0 3ff76ee46bb03d10 bfd4c38168256c40 3fe53da0f170204c 3ff4eb2e1eb8df8a 3fb1a37d2ba7e3a0 bfe78f5a8515567c 3ffa1f2a736e2db2 bfdfbbbc58703ac8 bfaf0807d65a5ac0 3ff12ab56cf96990 3ffb42460b6090c6 bff0e4e1d9393664
arg offset int 0
out float64 2,3 : bff5765d8d4c0608 3ff7adda58332888 3fe1a9dc09410df0 3ff76ee46bb03d10 bfe78f5a8515567c 3ffb42460b6090c6
case float64/2x3x4/1
tol 0
in x float64 2,3,4 : bff5765d8d4c0608 3ffcb0f2ee5e250e 3ffabf21ad07b8de bfdb4d15d7c491a8 3ffc62dc7bc7329a 3ff7adda58332888 bfe49c8236e3b598 3fc4da77d8a1cfd0 bff112353b4db71a 3ff90551d5e2bd70 3fe1a9dc09410df0 bfdb9a6bb80b48e0 3ff76ee46bb03d10 bfd4c38168256c40 3fe53da0f170204c 3ff4eb2e1eb8df8a 3fb1a37d2ba7e3a0 bfe78f5a8515567c 3ffa1f2a736e2db2 bfdfbbbc58703ac8 bfaf0807d65a5ac0 3ff12ab56cf96990 3ffb42460b6090c6 bff0e4e1d9393664
arg offset int 1
out float64 2,3 : 3ffcb0f2ee5e250e bfe49c8236e3b598 bfdb9a6bb80b48e0 bfd4c38168256c40 3ffa1f2a736e2db2 bff0e4e1d9393664
case float64/2x3x4/-1
tol 0
in x float64 2,3,4 : bff5765d8d4c0608 3ffcb0f2ee5e250e 3ffabf21ad07b8de bfdb4d15d7c491a8 3ffc62dc7bc7329a 3ff7adda58332888 bfe49c8236e3b598 3fc4da77d8a1cfd0 bff112353b4db71a 3ff90551d5e2bd70 3fe1a9dc09410df0 bfdb9a6bb80b48e0 3ff76ee46bb03d10 bfd4c38168256c40 3fe53da0f170204c 3ff4eb2e1eb8df8a 3fb1a37d2ba7e3a0 bfe78f5a8515567c 3ffa1f2a736e2db2 bfdfbbbc58703ac8 bfaf0807d65a5ac0 3ff12ab56cf96990 3ffb42460b6090c6 bff0e4e1d9393664
arg offset int -1
out float64 2,2 : 3ffc62dc7bc7329a 3ff90551d5e2bd70 3fb1a37d2ba7e3a0 3ff12ab56cf96990
case float64/2x3x4/2
tol 0
in x float64 2,3,4 : bff5765d8d4c0608 3ffcb0f2ee5e250e 3ffabf21ad07b8de bfdb4d15d7c491a8 3ffc62dc7bc7329a 3ff7adda58332888 bfe49c8236e3b598 3fc4da77d8a1cfd0 bff112353b4db71a 3ff90551d5e2bd70 3fe1a9dc09410df0 bfdb9a6bb80b48e0 3ff76ee46bb03d10 bfd4c38168256c40 3fe53da0f170204c 3ff4eb2e1eb8df8a 3fb1a37d2ba7e3a0 bfe78f5a8515567c 3ffa1f2a736e2db2 bfdfbbbc58703ac8 bfaf0807d65a5ac0 3ff12ab56cf96990 3ffb42460b6090c6 bff0e4e1d9393664
arg offset int 2
out float64 2,2 : 3ffabf21ad07b8de 3fc4da77d8a1cfd0 3fe53da0f170204c bfdfbbbc58703ac8
case float64/2x3x4/-2
tol 0
in x float64 2,3,4 : bff5765d8d4c0608 3ffcb0f2ee5e250e 3ffabf21ad07b8de bfdb4d15d7c491a8 3ffc62dc7bc7329a 3ff7adda58332888 bfe49c8236e3b598 3fc4da77d8a1cfd0 bff112353b4db71a 3ff90551d5e2bd70 3fe1a9dc09410df0 bfdb9a6bb80b48e0 3ff76ee46bb03d10 bfd4c38168256c40 3fe53da0f170204c 3ff4eb2e1eb8df8a 3fb1a37d2ba7e3a0 bfe78f5a8515567c 3ffa1f2a736e2db2 bfdfbbbc58703ac8 bfaf0807d65a5ac0 3ff12ab56cf96990 3ffb42460b6090c6 bff0e4e1d9393664
arg offset int -2
out float64 2,1 : bff112353b4db71a bfaf0807d65a5ac0
case float64/2x3x4/9
tol 0
in x float64 2,3,4 : bff5765d8d4c0608 3ffcb0f2ee5e250e 3ffabf21ad07b8de bfdb4d15d7c491a8 3ffc62dc7bc7329a 3ff7adda58332888 bfe49c8236e3b598 3fc4da77d8a1cfd0 bff112353b4db71a 3ff90551d5e2bd70 3fe1a9dc09410df0 bfdb9a6bb80b48e0 3ff76ee46bb03d10 bfd4c38168256c40 3fe53da0f170204c 3ff4eb2e1eb8df8a 3fb1a37d2ba7e3a0 bfe78f5a8515567c 3ffa1f2a736e2db2 bfdfbbbc58703ac8 bfaf0807d65a5ac0 3ff12ab56cf96990 3ffb42460b6090c6 bff0e4e1d9393664
arg offset int 9
out float64 2,0 :
case float64/2x3x4/-9
tol 0
in x float64 2,3,4 : bff5765d8d4c0608 3ffcb0f2ee5e250e 3ffabf21ad07b8de bfdb4d15d7c491a8 3ffc62dc7bc7329a 3ff7adda58332888 bfe49c8236e3b598 3fc4da77d8a1cfd0 bff112353b4db71a 3ff90551d5e2bd70 3fe1a9dc09410df0 bfdb9a6bb80b48e0 3ff76ee46bb03d10 bfd4c38168256c40 3fe53da0f170204c 3ff4eb2e1eb8df8a 3fb1a37d2ba7e3a0 bfe78f5a8515567c 3ffa1f2a736e2db2 bfdfbbbc58703ac8 bfaf0807d65a5ac0 3ff12ab56cf96990 3ffb42460b6090c6 bff0e4e1d9393664
arg offset int -9
out float64 2,0 :
case float64/2x2x3x3/0
tol 0
in x float64 2,2,3,3 : bfe445ddd98c4eac bfd1f847fdda5e30 bff2a19016d2d6ac 3ff9a11271e14316 bfaf49a1e595dcc0 bff896c41fd40bcc 3ff8b2342fa5f916 bfea37e582c1ae9c 3fedac0f7c75f3a4 3fff4532b060ba14 3ffa2d595f0d6e24 bff0e21ae7c08e3c 3fd541997fe59750 3ffca318243332dc bfe4f1c96915bdb0 bffccde241eef90a 3fff35b1a5c0e9fc bff7b69b6d4cd75e 3ffae0a59fbc270e 3fdbeb8d0ec4cad8 bff6b013bee39e86 3ff388d9e5de748e bfa9c0e0eee82040 bfe935803946a654 bffb4c58e08c1002 3ff976d4f6f53fd4 bff231f0aedee2d6 bffeb9901edb90ee 3fec278b3ea01ec8 3ff48577b42b5986 bff3dd8215a9091e bfc232daa8b33c50 3fdc48376e921a08 3ff620034cdd99ea 3ff7f1b37ccd4ba0 3ffec38c697a674a
arg offset int 0
out float64 2,2,3 : bfe445ddd98c4eac bfaf49a1e595dcc0 3fedac0f7c75f3a4 3fff4532b060ba14 3ffca318243332dc bff7b69b6d4cd75e 3ffae0a59fbc270e bfa9c0e0eee82040 bff231f0aedee2d6 bffeb9901edb90ee bfc232daa8b33c50 3ffec38c697a674a
case float64/2x2x3x3/1
tol 0
in x float64 2,2,3,3 : bfe445ddd98c4eac bfd1f847fdda5e30 bff2a19016d2d6ac 3ff9a11271e14316 bfaf49a1e595dcc0 bff896c41fd40bcc 3ff8b2342fa5f916 bfea37e582c1ae9c 3fedac0f7c75f3a4 3fff4532b060ba14 3ffa2d595f0d6e24 bff0e21ae7c08e3c 3fd541997fe59750 3ffca318243332dc bfe4f1c96915bdb0 bffccde241eef90a 3fff35b1a5c0e9fc bff7b69b6d4cd75e 3ffae0a59fbc270e 3fdbeb8d0ec4cad8 bff6b013bee39e86 3ff388d9e5de748e bfa9c0e0eee82040 bfe935803946a654 bffb4c58e08c1002 3ff976d4f6f53fd4 bff231f0aedee2d6 bffeb9901edb90ee 3fec278b3ea01ec8 3ff48577b42b5986 bff3dd8215a9091e bfc232daa8b33c50 3fdc48376e921a08 3ff620034cdd99ea 3ff7f1b37ccd4ba0 3ffec38c697a674a
arg offset int 1
out float64 2,2,2 : bfd1f847fdda5e30 bff896c41fd40bcc 3ffa2d595f0d6e24 bfe4f1c96915bdb0 3fdbeb8d0ec4cad8 bfe935803946a654 3fec278b3ea01ec8 3fdc48376e921a08
case float64/2x2x3x3/-1
tol 0
in x float64 2,2,3,3 : bfe445ddd98c4eac bfd1f847fdda5e30 bff2a19016d2d6ac 3ff9a11271e14316 bfaf49a1e595dcc0 bff896c41fd40bcc 3ff8b2342fa5f916 bfea37e582c1ae9c 3fedac0f7c75f3a4 3fff4532b060ba14 3ffa2d595f0d6e24 bff0e21ae7c08e3c 3fd541997fe59750 3ffca318243332dc bfe4f1c96915bdb0 bffccde241eef90a 3fff35b1a5c0e9fc bff7b69b6d4cd75e 3ffae0a59fbc270e 3fdbeb8d0ec4cad8 bff6b013bee39e86 3ff388d9e5de748e bfa9c0e0eee82040 bfe935803946a654 bffb4c58e08c1002 3ff976d4f6f53fd4 bff231f0aedee2d6 bffeb9901edb90ee 3fec278b3ea01ec8 3ff48577b42b5986 bff3dd8215a9091e bfc232daa8b33c50 3fdc48376e921a08 3ff620034cdd99ea 3ff7f1b37ccd4ba0 3ffec38c697a674a
arg offset int -1
out float64 2,2,2 : 3ff9a11271e14316 bfea37e582c1ae9c 3fd541997fe59750 3fff35b1a5c0e9fc 3ff388d9e5de748e 3ff976d4f6f53fd4 bff3dd8215a9091e 3ff7f1b37ccd4ba0
case float64/2x2x3x3/2
tol 0
in x float64 2,2,3,3 : bfe445ddd98c4eac bfd1f847fdda5e30 bff2a19016d2d6ac 3ff9a11271e14316 bfaf49a1e595dcc0 bff896c41fd40bcc 3ff8b2342fa5f916 bfea37e582c1ae9c 3fedac0f7c75f3a4 3fff4532b060ba14 3ffa2d595f0d6e24 bff0e21ae7c08e3c 3fd541997fe59750 3ffca318243332dc bfe4f1c96915bdb0 bffccde241eef90a 3fff35b1a5c0e9fc bff7b69b6d4cd75e 3ffae0a59fbc270e 3fdbeb8d0ec4cad8 bff6b013bee39e86 3ff388d9e5de748e bfa9c0e0eee82040 bfe935803946a654 bffb4c58e08c1002 3ff976d4f6f53fd4 bff231f0aedee2d6 bffeb9901edb90ee 3fec278b3ea01ec8 3ff48577b42b5986 bff3dd8215a9091e bfc232daa8b33c50 3fdc48376e921a08 3ff620034cdd99ea 3ff7f1b37ccd4ba0 3ffec38c697a674a
arg offset int 2
out float64 2,2,1 : bff2a19016d2d6ac bff0e21ae7c08e3c bff6b013bee39e86 3ff48577b42b5986
case float64/2x2x3x3/-2
tol 0
in x float64 2,2,3,3 : bfe445ddd98c4eac bfd1f847fdda5e30 bff2a19016d2d6ac 3ff9a11271e14316 bfaf49a1e595dcc0 bff896c41fd40bcc 3ff8b2342fa5f916 bfea37e582c1ae9c 3fedac0f7c75f3a4 3fff4532b060ba14 3ffa2d595f0d6e24 bff0e21ae7c08e3c 3fd541997fe59750 3ffca318243332dc bfe4f1c96915bdb0 bffccde241eef90a 3fff35b1a5c0e9fc bff7b69b6d4cd75e 3ffae0a59fbc270e 3fdbeb8d0ec4cad8 bff6b013bee39e86 3ff388d9e5de748e bfa9c0e0eee82040 bfe935803946a654 bffb4c58e08c1002 3ff976d4f6f53fd4 bff231f0aedee2d6 bffeb9901edb90ee 3fec278b3ea01ec8 3ff48577b42b5986 bff3dd8215a9091e bfc232daa8b33c50 3fdc48376e921a08 3ff620034cdd99ea 3ff7f1b37ccd4ba0 3ffec38c697a674a
arg offset int -2
out float64 2,2,1 : 3ff8b2342fa5f916 bffccde241eef90a bffb4c58e08c1002 3ff620034cdd99ea
case float64/2x2x3x3/9
tol 0
in x float64 2,2,3,3 : bfe445ddd98c4eac bfd1f847fdda5e30 bff2a19016d2d6ac 3ff9a11271e14316 bfaf49a1e595dcc0 bff896c41fd40bcc 3ff8b2342fa5f916 bfea37e582c1ae9c 3fedac0f7c75f3a4 3fff4532b060ba14 3ffa2d595f0d6e24 bff0e21ae7c08e3c 3fd541997fe59750 3ffca318243332dc bfe4f1c96915bdb0 bffccde241eef90a 3fff35b1a5c0e9fc bff7b69b6d4cd75e 3ffae0a59fbc270e 3fdbeb8d0ec4cad8 bff6b013bee39e86 3ff388d9e5de748e bfa9c0e0eee82040 bfe935803946a654 bffb4c58e08c1002 3ff976d4f6f53fd4 bff231f0aedee2d6 bffeb9901edb90ee 3fec278b3ea01ec8 3ff48577b42b5986 bff3dd8215a9091e bfc232daa8b33c50 3fdc48376e921a08 3ff620034cdd99ea 3ff7f1b37ccd4ba0 3ffec38c697a674a
arg offset int 9
out float64 2,2,0 :
case float64/2x2x3x3/-9
tol 0
in x float64 2,2,3,3 : bfe445ddd98c4eac bfd1f847fdda5e30 bff2a19016d2d6ac 3ff9a11271e14316 bfaf49a1e595dcc0 bff896c41fd40bcc 3ff8b2342fa5f916 bfea37e582c1ae9c 3fedac0f7c75f3a4 3fff4532b060ba14 3ffa2d595f0d6e24 bff0e21ae7c08e3c 3fd541997fe59750 3ffca318243332dc bfe4f1c96915bdb0 bffccde241eef90a 3fff35b1a5c0e9fc bff7b69b6d4cd75e 3ffae0a59fbc270e 3fdbeb8d0ec4cad8 bff6b013bee39e86 3ff388d9e5de748e bfa9c0e0eee82040 bfe935803946a654 bffb4c58e08c1002 3ff976d4f6f53fd4 bff231f0aedee2d6 bffeb9901edb90ee 3fec278b3ea01ec8 3ff48577b42b5986 bff3dd8215a9091e bfc232daa8b33c50 3fdc48376e921a08 3ff620034cdd99ea 3ff7f1b37ccd4ba0 3ffec38c697a674a
arg offset int -9
out float64 2,2,0 :
case float64/0x2x2/0
tol 0
in x float64 0,2,2 :
arg offset int 0
out float64 0,2 :
case float64/0x2x2/1
tol 0
in x float64 0,2,2 :
arg offset int 1
out float64 0,1 :
case float64/0x2x2/-1
tol 0
in x float64 0,2,2 :
arg offset int -1
out float64 0,1 :
case float64/0x2x2/2
tol 0
in x float64 0,2,2 :
arg offset int 2
out float64 0,0 :
case float64/0x2x2/-2
tol 0
in x float64 0,2,2 :
arg offset int -2
out float64 0,0 :
case float64/0x2x2/9
tol 0
in x float64 0,2,2 :
arg offset int 9
out float64 0,0 :
case float64/0x2x2/-9
tol 0
in x float64 0,2,2 :
arg offset int -9
out float64 0,0 :
case float64/4x3x5-whole/0
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str whole
arg offset int 0
out float64 4,3 : 3fd0283c8ede6560 3fd8f413bcc44c98 bfff9caaf9b25f02 bff5f11bdd72afbc 3fca1ac91d6eab10 bfe4afb9f364847c bffbf858c0be88c8 bfead3bdaba97324 bff975979d60800a 3ffaf0a4ffcb33e6 bff8ae8af2b2c1c0 3ff0d73ae87d9d96
case float64/4x3x5-whole/1
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str whole
arg offset int 1
out float64 4,3 : bff2e5669a43abf6 3fd1b175780dcca8 3fe86561dfc0e9e8 3fcf3e3784ff0a40 bff33d9297ecf5d0 3fdbf17604cc05d8 3ff597c11b1a4392 bff4ebf111f8dca2 bff000a64c8251c0 3ffc820a91640108 3ff80f174f3df53e bffa32aa9ef4f662
case float64/4x3x5-whole/-2
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str whole
arg offset int -2
out float64 4,1 : 3feaa2fb960aabf8 bff2197287097e94 3ffbaa1a4cba5354 3faebc6c56ad5f80
case float64/4x3x5-reversed/0
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str reversed
arg offset int 0
out float64 4,3 : 3ffaf0a4ffcb33e6 bff8ae8af2b2c1c0 3ff0d73ae87d9d96 bffbf858c0be88c8 bfead3bdaba97324 bff975979d60800a bff5f11bdd72afbc 3fca1ac91d6eab10 bfe4afb9f364847c 3fd0283c8ede6560 3fd8f413bcc44c98 bfff9caaf9b25f02
case float64/4x3x5-reversed/1
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str reversed
arg offset int 1
out float64 4,3 : 3ffc820a91640108 3ff80f174f3df53e bffa32aa9ef4f662 3ff597c11b1a4392 bff4ebf111f8dca2 bff000a64c8251c0 3fcf3e3784ff0a40 bff33d9297ecf5d0 3fdbf17604cc05d8 bff2e5669a43abf6 3fd1b175780dcca8 3fe86561dfc0e9e8
case float64/4x3x5-reversed/-2
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str reversed
arg offset int -2
out float64 4,1 : 3faebc6c56ad5f80 3ffbaa1a4cba5354 bff2197287097e94 3feaa2fb960aabf8
case float64/4x3x5-every-second/0
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str every-second
arg offset int 0
out float64 2,3 : 3fd0283c8ede6560 3fd8f413bcc44c98 bfff9caaf9b25f02 bffbf858c0be88c8 bfead3bdaba97324 bff975979d60800a
case float64/4x3x5-every-second/1
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str every-second
arg offset int 1
out float64 2,3 : bff2e5669a43abf6 3fd1b175780dcca8 3fe86561dfc0e9e8 3ff597c11b1a4392 bff4ebf111f8dca2 bff000a64c8251c0
case float64/4x3x5-every-second/-2
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str every-second
arg offset int -2
out float64 2,1 : 3feaa2fb960aabf8 3ffbaa1a4cba5354
case float64/4x3x5-transposed/0
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str transposed
arg offset int 0
out float64 5,3 : 3fd0283c8ede6560 bfe7404f2c22c0f0 3ffbaa1a4cba5354 bff2e5669a43abf6 3fca1ac91d6eab10 3fb55288e5de5a00 3ff3f99669c60dea bff33d9297ecf5d0 bff975979d60800a 3ff0ce62b25366f0 bfef5f566774b8b4 bff000a64c8251c0 3fdea1f970ab2aa0 bfee3ae3df71dc38 bffbbe40cf1f8892
case float64/4x3x5-transposed/1
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str transposed
arg offset int 1
out float64 5,3 : bff5f11bdd72afbc 3ff7c719393b12ce 3faebc6c56ad5f80 3fcf3e3784ff0a40 bfead3bdaba97324 3fe3edbf0f738d58 3fec35514952d804 bff4ebf111f8dca2 3ff0d73ae87d9d96 bfc93612aa238670 3ff2f10c0dbc2d04 bffa32aa9ef4f662 bfd63f8733a9cfb0 3fd504ad6d799c38 bfe4e310ba6b1908
case float64/4x3x5-transposed/-2
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str transposed
arg offset int -2
out float64 5,1 : 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346
case complex128/2x3x4/0
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg offset int 0
out complex128 2,3 : bfeabf4e056c4bc8 bffa421e151a7bda 3ff97f325fbb9746 3ff92c204d567c2a bfeb51ddb1333504 3fbbedca1a07c120 3ffc50ffc609f846 bff491a4fb8dbe86 bffffe9396344812 3fa73a6f34c84640 3ff10beb829d58a8 3fee5965367535b0
case complex128/2x3x4-transposed/0
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg view str transposed
arg offset int 0
out complex128 4,2 : bfeabf4e056c4bc8 bffa421e151a7bda bfe1c61d033c7cd0 3ff67e9d82eed34e 3fcb5dc7eac56870 bfe96f08d6f8b12c bffffe9396344812 3fa73a6f34c84640 bfd4c610b34ff970 3fedd2d2958c6698 3ff470f135439544 bff6243508ba60ba bffe7149a1c7b6b4 bfe12880ef6dc1b0 bfef51d5db11a67c 3fca497ec66ca5f0
case complex128/2x3x4/1
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg offset int 1
out complex128 2,3 : 3fcb5dc7eac56870 bfe96f08d6f8b12c bffc6b9ed34ac0e2 3fc81776e3f82a90 bfe1ecd72ff0a718 3fd1fab9d7b68050 bfff89e1b2d465c8 bffd69f627ae82a2 3ff470f135439544 bff6243508ba60ba 3ff421352c856e30 bfec269597d92658
case complex128/2x3x4-transposed/1
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg view str transposed
arg offset int 1
out complex128 4,1 : 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682
case complex128/2x3x4/-1
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg offset int -1
out complex128 2,2 : bff29867a6cd41b4 bffd29c254208b98 bffacde0287fdcb8 bfc0c038272c5f60 bfe1c61d033c7cd0 3ff67e9d82eed34e bff0e257c7c6a3f0 3fcd15e650dde350
case complex128/2x3x4-transposed/-1
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg view str transposed
arg offset int -1
out complex128 4,2 : bff29867a6cd41b4 bffd29c254208b98 3fe443c88d66402c 3feeb60179a989cc 3ff97f325fbb9746 3ff92c204d567c2a bff0e257c7c6a3f0 3fcd15e650dde350 bffc6b9ed34ac0e2 3fc81776e3f82a90 3ff10beb829d58a8 3fee5965367535b0 3fb6b7aa920f0560 bff8d8b1974764e4 3ff421352c856e30 bfec269597d92658
case complex64/2x3x4/0
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg offset int 0
out complex64 2,3 : 3fb9559a 3f8b29e2 3ea0e1bc 3d966e09 3ffc44f8 3df52379 bfe806d2 3f656da3 bf81cbe5 bfa5dddb 3f761dae bf8c8e1c
case complex64/2x3x4-transposed/0
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg view str transposed
arg offset int 0
out complex64 4,2 : 3fb9559a 3f8b29e2 bffc3fce bdfaa0ae 3f83f687 bf561ccf bf81cbe5 bfa5dddb bffdcae6 3f9ccace 3fd25874 3f8a9c6a bf035477 3f925c33 bfd139d1 3fbc4874
case complex64/2x3x4/1
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg offset int 1
out complex64 2,3 : 3f83f687 bf561ccf 3f389166 3ebe28b7 3f4eeb73 3f44bd10 3f94cd22 3e1025bb 3fd25874 3f8a9c6a 3fd019f4 bf995122
case complex64/2x3x4-transposed/1
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg view str transposed
arg offset int 1
out complex64 4,1 : bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c
case complex64/2x3x4/-1
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg offset int -1
out complex64 2,2 : bf68c47b bfa5dc12 3f199310 bea57703 bffc3fce bdfaa0ae bf83252d 3ec0d734
case complex64/2x3x4-transposed/-1
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg view str transposed
arg offset int -1
out complex64 4,2 : bf68c47b bfa5dc12 bff9594c bf975091 3ea0e1bc 3d966e09 bf83252d 3ec0d734 3f389166 3ebe28b7 3f761dae bf8c8e1c 3f052293 be7c5339 3fd019f4 bf995122
"""
