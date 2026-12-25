## NumPy's values for `trace`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const traceCases* = """
nimarray-reference 1
numpy 2.5.5
function trace
case int8/3x4/0
tol 0
in x int8 3,4 : 127 -128 -27 11 -37 14 -15 -95 26 10 47 46
arg offset int 0
out int64 - : 188
case int8/3x4/1
tol 0
in x int8 3,4 : 127 -128 -27 11 -37 14 -15 -95 26 10 47 46
arg offset int 1
out int64 - : -97
case int8/3x4/-1
tol 0
in x int8 3,4 : 127 -128 -27 11 -37 14 -15 -95 26 10 47 46
arg offset int -1
out int64 - : -27
case int8/3x4/2
tol 0
in x int8 3,4 : 127 -128 -27 11 -37 14 -15 -95 26 10 47 46
arg offset int 2
out int64 - : -122
case int8/3x4/-2
tol 0
in x int8 3,4 : 127 -128 -27 11 -37 14 -15 -95 26 10 47 46
arg offset int -2
out int64 - : 26
case int8/3x4/9
tol 0
in x int8 3,4 : 127 -128 -27 11 -37 14 -15 -95 26 10 47 46
arg offset int 9
out int64 - : 0
case int8/3x4/-9
tol 0
in x int8 3,4 : 127 -128 -27 11 -37 14 -15 -95 26 10 47 46
arg offset int -9
out int64 - : 0
case int8/4x3/0
tol 0
in x int8 4,3 : 127 -128 -52 -58 -80 38 -66 -23 24 -37 -59 -58
arg offset int 0
out int64 - : 71
case int8/4x3/1
tol 0
in x int8 4,3 : 127 -128 -52 -58 -80 38 -66 -23 24 -37 -59 -58
arg offset int 1
out int64 - : -90
case int8/4x3/-1
tol 0
in x int8 4,3 : 127 -128 -52 -58 -80 38 -66 -23 24 -37 -59 -58
arg offset int -1
out int64 - : -139
case int8/4x3/2
tol 0
in x int8 4,3 : 127 -128 -52 -58 -80 38 -66 -23 24 -37 -59 -58
arg offset int 2
out int64 - : -52
case int8/4x3/-2
tol 0
in x int8 4,3 : 127 -128 -52 -58 -80 38 -66 -23 24 -37 -59 -58
arg offset int -2
out int64 - : -125
case int8/4x3/9
tol 0
in x int8 4,3 : 127 -128 -52 -58 -80 38 -66 -23 24 -37 -59 -58
arg offset int 9
out int64 - : 0
case int8/4x3/-9
tol 0
in x int8 4,3 : 127 -128 -52 -58 -80 38 -66 -23 24 -37 -59 -58
arg offset int -9
out int64 - : 0
case int8/4x4/0
tol 0
in x int8 4,4 : 127 -128 -72 86 84 -76 -33 100 -72 83 66 -78 84 -46 39 -79
arg offset int 0
out int64 - : 38
case int8/4x4/1
tol 0
in x int8 4,4 : 127 -128 -72 86 84 -76 -33 100 -72 83 66 -78 84 -46 39 -79
arg offset int 1
out int64 - : -239
case int8/4x4/-1
tol 0
in x int8 4,4 : 127 -128 -72 86 84 -76 -33 100 -72 83 66 -78 84 -46 39 -79
arg offset int -1
out int64 - : 206
case int8/4x4/2
tol 0
in x int8 4,4 : 127 -128 -72 86 84 -76 -33 100 -72 83 66 -78 84 -46 39 -79
arg offset int 2
out int64 - : 28
case int8/4x4/-2
tol 0
in x int8 4,4 : 127 -128 -72 86 84 -76 -33 100 -72 83 66 -78 84 -46 39 -79
arg offset int -2
out int64 - : -118
case int8/4x4/9
tol 0
in x int8 4,4 : 127 -128 -72 86 84 -76 -33 100 -72 83 66 -78 84 -46 39 -79
arg offset int 9
out int64 - : 0
case int8/4x4/-9
tol 0
in x int8 4,4 : 127 -128 -72 86 84 -76 -33 100 -72 83 66 -78 84 -46 39 -79
arg offset int -9
out int64 - : 0
case int8/1x5/0
tol 0
in x int8 1,5 : 127 -128 -81 -41 83
arg offset int 0
out int64 - : 127
case int8/1x5/1
tol 0
in x int8 1,5 : 127 -128 -81 -41 83
arg offset int 1
out int64 - : -128
case int8/1x5/-1
tol 0
in x int8 1,5 : 127 -128 -81 -41 83
arg offset int -1
out int64 - : 0
case int8/1x5/2
tol 0
in x int8 1,5 : 127 -128 -81 -41 83
arg offset int 2
out int64 - : -81
case int8/1x5/-2
tol 0
in x int8 1,5 : 127 -128 -81 -41 83
arg offset int -2
out int64 - : 0
case int8/1x5/9
tol 0
in x int8 1,5 : 127 -128 -81 -41 83
arg offset int 9
out int64 - : 0
case int8/1x5/-9
tol 0
in x int8 1,5 : 127 -128 -81 -41 83
arg offset int -9
out int64 - : 0
case int8/5x1/0
tol 0
in x int8 5,1 : 127 -128 9 81 94
arg offset int 0
out int64 - : 127
case int8/5x1/1
tol 0
in x int8 5,1 : 127 -128 9 81 94
arg offset int 1
out int64 - : 0
case int8/5x1/-1
tol 0
in x int8 5,1 : 127 -128 9 81 94
arg offset int -1
out int64 - : -128
case int8/5x1/2
tol 0
in x int8 5,1 : 127 -128 9 81 94
arg offset int 2
out int64 - : 0
case int8/5x1/-2
tol 0
in x int8 5,1 : 127 -128 9 81 94
arg offset int -2
out int64 - : 9
case int8/5x1/9
tol 0
in x int8 5,1 : 127 -128 9 81 94
arg offset int 9
out int64 - : 0
case int8/5x1/-9
tol 0
in x int8 5,1 : 127 -128 9 81 94
arg offset int -9
out int64 - : 0
case int8/0x3/0
tol 0
in x int8 0,3 :
arg offset int 0
out int64 - : 0
case int8/0x3/1
tol 0
in x int8 0,3 :
arg offset int 1
out int64 - : 0
case int8/0x3/-1
tol 0
in x int8 0,3 :
arg offset int -1
out int64 - : 0
case int8/0x3/2
tol 0
in x int8 0,3 :
arg offset int 2
out int64 - : 0
case int8/0x3/-2
tol 0
in x int8 0,3 :
arg offset int -2
out int64 - : 0
case int8/0x3/9
tol 0
in x int8 0,3 :
arg offset int 9
out int64 - : 0
case int8/0x3/-9
tol 0
in x int8 0,3 :
arg offset int -9
out int64 - : 0
case int8/3x0/0
tol 0
in x int8 3,0 :
arg offset int 0
out int64 - : 0
case int8/3x0/1
tol 0
in x int8 3,0 :
arg offset int 1
out int64 - : 0
case int8/3x0/-1
tol 0
in x int8 3,0 :
arg offset int -1
out int64 - : 0
case int8/3x0/2
tol 0
in x int8 3,0 :
arg offset int 2
out int64 - : 0
case int8/3x0/-2
tol 0
in x int8 3,0 :
arg offset int -2
out int64 - : 0
case int8/3x0/9
tol 0
in x int8 3,0 :
arg offset int 9
out int64 - : 0
case int8/3x0/-9
tol 0
in x int8 3,0 :
arg offset int -9
out int64 - : 0
case int8/2x3x4/0
tol 0
in x int8 2,3,4 : 127 -128 32 -96 54 95 30 -64 66 100 30 95 -56 9 17 13 97 -44 48 71 -10 10 69 96
arg offset int 0
out int64 2 : 252 -31
case int8/2x3x4/1
tol 0
in x int8 2,3,4 : 127 -128 32 -96 54 95 30 -64 66 100 30 95 -56 9 17 13 97 -44 48 71 -10 10 69 96
arg offset int 1
out int64 2 : -3 153
case int8/2x3x4/-1
tol 0
in x int8 2,3,4 : 127 -128 32 -96 54 95 30 -64 66 100 30 95 -56 9 17 13 97 -44 48 71 -10 10 69 96
arg offset int -1
out int64 2 : 154 107
case int8/2x3x4/2
tol 0
in x int8 2,3,4 : 127 -128 32 -96 54 95 30 -64 66 100 30 95 -56 9 17 13 97 -44 48 71 -10 10 69 96
arg offset int 2
out int64 2 : -32 88
case int8/2x3x4/-2
tol 0
in x int8 2,3,4 : 127 -128 32 -96 54 95 30 -64 66 100 30 95 -56 9 17 13 97 -44 48 71 -10 10 69 96
arg offset int -2
out int64 2 : 66 -10
case int8/2x3x4/9
tol 0
in x int8 2,3,4 : 127 -128 32 -96 54 95 30 -64 66 100 30 95 -56 9 17 13 97 -44 48 71 -10 10 69 96
arg offset int 9
out int64 2 : 0 0
case int8/2x3x4/-9
tol 0
in x int8 2,3,4 : 127 -128 32 -96 54 95 30 -64 66 100 30 95 -56 9 17 13 97 -44 48 71 -10 10 69 96
arg offset int -9
out int64 2 : 0 0
case int8/2x2x3x3/0
tol 0
in x int8 2,2,3,3 : 127 -128 67 -11 44 39 88 44 36 -50 54 -19 41 -12 7 56 66 -19 -12 26 -7 -2 35 66 80 -26 40 -96 3 99 -92 -10 46 -32 31 -16
arg offset int 0
out int64 2,2 : 207 -81 63 -122
case int8/2x2x3x3/1
tol 0
in x int8 2,2,3,3 : 127 -128 67 -11 44 39 88 44 36 -50 54 -19 41 -12 7 56 66 -19 -12 26 -7 -2 35 66 80 -26 40 -96 3 99 -92 -10 46 -32 31 -16
arg offset int 1
out int64 2,2 : -89 61 92 49
case int8/2x2x3x3/-1
tol 0
in x int8 2,2,3,3 : 127 -128 67 -11 44 39 88 44 36 -50 54 -19 41 -12 7 56 66 -19 -12 26 -7 -2 35 66 80 -26 40 -96 3 99 -92 -10 46 -32 31 -16
arg offset int -1
out int64 2,2 : 33 107 -28 -61
case int8/2x2x3x3/2
tol 0
in x int8 2,2,3,3 : 127 -128 67 -11 44 39 88 44 36 -50 54 -19 41 -12 7 56 66 -19 -12 26 -7 -2 35 66 80 -26 40 -96 3 99 -92 -10 46 -32 31 -16
arg offset int 2
out int64 2,2 : 67 -19 -7 99
case int8/2x2x3x3/-2
tol 0
in x int8 2,2,3,3 : 127 -128 67 -11 44 39 88 44 36 -50 54 -19 41 -12 7 56 66 -19 -12 26 -7 -2 35 66 80 -26 40 -96 3 99 -92 -10 46 -32 31 -16
arg offset int -2
out int64 2,2 : 88 56 80 -32
case int8/2x2x3x3/9
tol 0
in x int8 2,2,3,3 : 127 -128 67 -11 44 39 88 44 36 -50 54 -19 41 -12 7 56 66 -19 -12 26 -7 -2 35 66 80 -26 40 -96 3 99 -92 -10 46 -32 31 -16
arg offset int 9
out int64 2,2 : 0 0 0 0
case int8/2x2x3x3/-9
tol 0
in x int8 2,2,3,3 : 127 -128 67 -11 44 39 88 44 36 -50 54 -19 41 -12 7 56 66 -19 -12 26 -7 -2 35 66 80 -26 40 -96 3 99 -92 -10 46 -32 31 -16
arg offset int -9
out int64 2,2 : 0 0 0 0
case int8/0x2x2/0
tol 0
in x int8 0,2,2 :
arg offset int 0
out int64 0 :
case int8/0x2x2/1
tol 0
in x int8 0,2,2 :
arg offset int 1
out int64 0 :
case int8/0x2x2/-1
tol 0
in x int8 0,2,2 :
arg offset int -1
out int64 0 :
case int8/0x2x2/2
tol 0
in x int8 0,2,2 :
arg offset int 2
out int64 0 :
case int8/0x2x2/-2
tol 0
in x int8 0,2,2 :
arg offset int -2
out int64 0 :
case int8/0x2x2/9
tol 0
in x int8 0,2,2 :
arg offset int 9
out int64 0 :
case int8/0x2x2/-9
tol 0
in x int8 0,2,2 :
arg offset int -9
out int64 0 :
case int8/4x3x5-whole/0
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str whole
arg offset int 0
out int64 4 : 86 -48 -97 127
case int8/4x3x5-whole/1
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str whole
arg offset int 1
out int64 4 : -266 -194 -188 -22
case int8/4x3x5-whole/-2
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str whole
arg offset int -2
out int64 4 : -72 31 91 30
case int8/4x3x5-reversed/0
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str reversed
arg offset int 0
out int64 4 : 127 -97 -48 86
case int8/4x3x5-reversed/1
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str reversed
arg offset int 1
out int64 4 : -22 -188 -194 -266
case int8/4x3x5-reversed/-2
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str reversed
arg offset int -2
out int64 4 : 30 91 31 -72
case int8/4x3x5-every-second/0
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str every-second
arg offset int 0
out int64 2 : 86 -97
case int8/4x3x5-every-second/1
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str every-second
arg offset int 1
out int64 2 : -266 -188
case int8/4x3x5-every-second/-2
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str every-second
arg offset int -2
out int64 2 : -72 91
case int8/4x3x5-transposed/0
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str transposed
arg offset int 0
out int64 5 : 168 -134 96 -58 51
case int8/4x3x5-transposed/1
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str transposed
arg offset int 1
out int64 5 : 16 -106 59 45 92
case int8/4x3x5-transposed/-2
tol 0
in x int8 4,3,5 : 127 -128 95 -10 -49 -99 -77 -51 87 30 -72 -36 36 -87 -66 -24 -95 45 14 56 -50 -62 -42 48 57 31 -16 38 -57 -38 -93 -51 -30 16 -56 10 -47 -41 22 -56 91 56 43 -96 43 34 46 -35 -37 -92 -49 38 -77 -36 16 30 36 55 9 92
arg view str transposed
arg offset int -2
out int64 5 : -72 -36 36 -87 -66
case int64/3x4/0
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 48 3 -79 62 -77 55 28 5 -29 -86
arg offset int 0
out int64 - : -9223372036854775776
case int64/3x4/1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 48 3 -79 62 -77 55 28 5 -29 -86
arg offset int 1
out int64 - : 9223372036854775645
case int64/3x4/-1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 48 3 -79 62 -77 55 28 5 -29 -86
arg offset int -1
out int64 - : -74
case int64/3x4/2
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 48 3 -79 62 -77 55 28 5 -29 -86
arg offset int 2
out int64 - : 103
case int64/3x4/-2
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 48 3 -79 62 -77 55 28 5 -29 -86
arg offset int -2
out int64 - : 28
case int64/3x4/9
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 48 3 -79 62 -77 55 28 5 -29 -86
arg offset int 9
out int64 - : 0
case int64/3x4/-9
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 48 3 -79 62 -77 55 28 5 -29 -86
arg offset int -9
out int64 - : 0
case int64/4x3/0
tol 0
in x int64 4,3 : 9223372036854775807 -9223372036854775808 14 -27 -70 91 -64 -13 38 -57 -19 83
arg offset int 0
out int64 - : 9223372036854775775
case int64/4x3/1
tol 0
in x int64 4,3 : 9223372036854775807 -9223372036854775808 14 -27 -70 91 -64 -13 38 -57 -19 83
arg offset int 1
out int64 - : -9223372036854775717
case int64/4x3/-1
tol 0
in x int64 4,3 : 9223372036854775807 -9223372036854775808 14 -27 -70 91 -64 -13 38 -57 -19 83
arg offset int -1
out int64 - : 43
case int64/4x3/2
tol 0
in x int64 4,3 : 9223372036854775807 -9223372036854775808 14 -27 -70 91 -64 -13 38 -57 -19 83
arg offset int 2
out int64 - : 14
case int64/4x3/-2
tol 0
in x int64 4,3 : 9223372036854775807 -9223372036854775808 14 -27 -70 91 -64 -13 38 -57 -19 83
arg offset int -2
out int64 - : -83
case int64/4x3/9
tol 0
in x int64 4,3 : 9223372036854775807 -9223372036854775808 14 -27 -70 91 -64 -13 38 -57 -19 83
arg offset int 9
out int64 - : 0
case int64/4x3/-9
tol 0
in x int64 4,3 : 9223372036854775807 -9223372036854775808 14 -27 -70 91 -64 -13 38 -57 -19 83
arg offset int -9
out int64 - : 0
case int64/4x4/0
tol 0
in x int64 4,4 : 9223372036854775807 -9223372036854775808 83 98 -92 49 54 -97 80 12 -21 94 -3 -98 57 100
arg offset int 0
out int64 - : -9223372036854775681
case int64/4x4/1
tol 0
in x int64 4,4 : 9223372036854775807 -9223372036854775808 83 98 -92 49 54 -97 80 12 -21 94 -3 -98 57 100
arg offset int 1
out int64 - : -9223372036854775660
case int64/4x4/-1
tol 0
in x int64 4,4 : 9223372036854775807 -9223372036854775808 83 98 -92 49 54 -97 80 12 -21 94 -3 -98 57 100
arg offset int -1
out int64 - : -23
case int64/4x4/2
tol 0
in x int64 4,4 : 9223372036854775807 -9223372036854775808 83 98 -92 49 54 -97 80 12 -21 94 -3 -98 57 100
arg offset int 2
out int64 - : -14
case int64/4x4/-2
tol 0
in x int64 4,4 : 9223372036854775807 -9223372036854775808 83 98 -92 49 54 -97 80 12 -21 94 -3 -98 57 100
arg offset int -2
out int64 - : -18
case int64/4x4/9
tol 0
in x int64 4,4 : 9223372036854775807 -9223372036854775808 83 98 -92 49 54 -97 80 12 -21 94 -3 -98 57 100
arg offset int 9
out int64 - : 0
case int64/4x4/-9
tol 0
in x int64 4,4 : 9223372036854775807 -9223372036854775808 83 98 -92 49 54 -97 80 12 -21 94 -3 -98 57 100
arg offset int -9
out int64 - : 0
case int64/1x5/0
tol 0
in x int64 1,5 : 9223372036854775807 -9223372036854775808 18 -96 -93
arg offset int 0
out int64 - : 9223372036854775807
case int64/1x5/1
tol 0
in x int64 1,5 : 9223372036854775807 -9223372036854775808 18 -96 -93
arg offset int 1
out int64 - : -9223372036854775808
case int64/1x5/-1
tol 0
in x int64 1,5 : 9223372036854775807 -9223372036854775808 18 -96 -93
arg offset int -1
out int64 - : 0
case int64/1x5/2
tol 0
in x int64 1,5 : 9223372036854775807 -9223372036854775808 18 -96 -93
arg offset int 2
out int64 - : 18
case int64/1x5/-2
tol 0
in x int64 1,5 : 9223372036854775807 -9223372036854775808 18 -96 -93
arg offset int -2
out int64 - : 0
case int64/1x5/9
tol 0
in x int64 1,5 : 9223372036854775807 -9223372036854775808 18 -96 -93
arg offset int 9
out int64 - : 0
case int64/1x5/-9
tol 0
in x int64 1,5 : 9223372036854775807 -9223372036854775808 18 -96 -93
arg offset int -9
out int64 - : 0
case int64/5x1/0
tol 0
in x int64 5,1 : 9223372036854775807 -9223372036854775808 -74 52 81
arg offset int 0
out int64 - : 9223372036854775807
case int64/5x1/1
tol 0
in x int64 5,1 : 9223372036854775807 -9223372036854775808 -74 52 81
arg offset int 1
out int64 - : 0
case int64/5x1/-1
tol 0
in x int64 5,1 : 9223372036854775807 -9223372036854775808 -74 52 81
arg offset int -1
out int64 - : -9223372036854775808
case int64/5x1/2
tol 0
in x int64 5,1 : 9223372036854775807 -9223372036854775808 -74 52 81
arg offset int 2
out int64 - : 0
case int64/5x1/-2
tol 0
in x int64 5,1 : 9223372036854775807 -9223372036854775808 -74 52 81
arg offset int -2
out int64 - : -74
case int64/5x1/9
tol 0
in x int64 5,1 : 9223372036854775807 -9223372036854775808 -74 52 81
arg offset int 9
out int64 - : 0
case int64/5x1/-9
tol 0
in x int64 5,1 : 9223372036854775807 -9223372036854775808 -74 52 81
arg offset int -9
out int64 - : 0
case int64/0x3/0
tol 0
in x int64 0,3 :
arg offset int 0
out int64 - : 0
case int64/0x3/1
tol 0
in x int64 0,3 :
arg offset int 1
out int64 - : 0
case int64/0x3/-1
tol 0
in x int64 0,3 :
arg offset int -1
out int64 - : 0
case int64/0x3/2
tol 0
in x int64 0,3 :
arg offset int 2
out int64 - : 0
case int64/0x3/-2
tol 0
in x int64 0,3 :
arg offset int -2
out int64 - : 0
case int64/0x3/9
tol 0
in x int64 0,3 :
arg offset int 9
out int64 - : 0
case int64/0x3/-9
tol 0
in x int64 0,3 :
arg offset int -9
out int64 - : 0
case int64/3x0/0
tol 0
in x int64 3,0 :
arg offset int 0
out int64 - : 0
case int64/3x0/1
tol 0
in x int64 3,0 :
arg offset int 1
out int64 - : 0
case int64/3x0/-1
tol 0
in x int64 3,0 :
arg offset int -1
out int64 - : 0
case int64/3x0/2
tol 0
in x int64 3,0 :
arg offset int 2
out int64 - : 0
case int64/3x0/-2
tol 0
in x int64 3,0 :
arg offset int -2
out int64 - : 0
case int64/3x0/9
tol 0
in x int64 3,0 :
arg offset int 9
out int64 - : 0
case int64/3x0/-9
tol 0
in x int64 3,0 :
arg offset int -9
out int64 - : 0
case int64/2x3x4/0
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 34 -78 50 46 96 -87 65 39 -81 -71 0 57 0 77 32 -40 51 -98 24 31 -17 90
arg offset int 0
out int64 2 : 9223372036854775772 -57
case int64/2x3x4/1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 34 -78 50 46 96 -87 65 39 -81 -71 0 57 0 77 32 -40 51 -98 24 31 -17 90
arg offset int 1
out int64 2 : -9223372036854775783 198
case int64/2x3x4/-1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 34 -78 50 46 96 -87 65 39 -81 -71 0 57 0 77 32 -40 51 -98 24 31 -17 90
arg offset int -1
out int64 2 : 89 63
case int64/2x3x4/2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 34 -78 50 46 96 -87 65 39 -81 -71 0 57 0 77 32 -40 51 -98 24 31 -17 90
arg offset int 2
out int64 2 : -53 -98
case int64/2x3x4/-2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 34 -78 50 46 96 -87 65 39 -81 -71 0 57 0 77 32 -40 51 -98 24 31 -17 90
arg offset int -2
out int64 2 : 65 24
case int64/2x3x4/9
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 34 -78 50 46 96 -87 65 39 -81 -71 0 57 0 77 32 -40 51 -98 24 31 -17 90
arg offset int 9
out int64 2 : 0 0
case int64/2x3x4/-9
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 34 -78 50 46 96 -87 65 39 -81 -71 0 57 0 77 32 -40 51 -98 24 31 -17 90
arg offset int -9
out int64 2 : 0 0
case int64/2x2x3x3/0
tol 0
in x int64 2,2,3,3 : 9223372036854775807 -9223372036854775808 83 -86 45 31 -82 27 -27 -55 53 36 17 58 49 -62 32 -12 78 91 -86 2 -12 -76 1 13 82 63 -42 26 -46 -97 1 59 -40 67
arg offset int 0
out int64 2,2 : -9223372036854775791 -9 148 33
case int64/2x2x3x3/1
tol 0
in x int64 2,2,3,3 : 9223372036854775807 -9223372036854775808 83 -86 45 31 -82 27 -27 -55 53 36 17 58 49 -62 32 -12 78 91 -86 2 -12 -76 1 13 82 63 -42 26 -46 -97 1 59 -40 67
arg offset int 1
out int64 2,2 : -9223372036854775777 102 15 -41
case int64/2x2x3x3/-1
tol 0
in x int64 2,2,3,3 : 9223372036854775807 -9223372036854775808 83 -86 45 31 -82 27 -27 -55 53 36 17 58 49 -62 32 -12 78 91 -86 2 -12 -76 1 13 82 63 -42 26 -46 -97 1 59 -40 67
arg offset int -1
out int64 2,2 : -59 49 15 -86
case int64/2x2x3x3/2
tol 0
in x int64 2,2,3,3 : 9223372036854775807 -9223372036854775808 83 -86 45 31 -82 27 -27 -55 53 36 17 58 49 -62 32 -12 78 91 -86 2 -12 -76 1 13 82 63 -42 26 -46 -97 1 59 -40 67
arg offset int 2
out int64 2,2 : 83 36 -86 26
case int64/2x2x3x3/-2
tol 0
in x int64 2,2,3,3 : 9223372036854775807 -9223372036854775808 83 -86 45 31 -82 27 -27 -55 53 36 17 58 49 -62 32 -12 78 91 -86 2 -12 -76 1 13 82 63 -42 26 -46 -97 1 59 -40 67
arg offset int -2
out int64 2,2 : -82 -62 1 59
case int64/2x2x3x3/9
tol 0
in x int64 2,2,3,3 : 9223372036854775807 -9223372036854775808 83 -86 45 31 -82 27 -27 -55 53 36 17 58 49 -62 32 -12 78 91 -86 2 -12 -76 1 13 82 63 -42 26 -46 -97 1 59 -40 67
arg offset int 9
out int64 2,2 : 0 0 0 0
case int64/2x2x3x3/-9
tol 0
in x int64 2,2,3,3 : 9223372036854775807 -9223372036854775808 83 -86 45 31 -82 27 -27 -55 53 36 17 58 49 -62 32 -12 78 91 -86 2 -12 -76 1 13 82 63 -42 26 -46 -97 1 59 -40 67
arg offset int -9
out int64 2,2 : 0 0 0 0
case int64/0x2x2/0
tol 0
in x int64 0,2,2 :
arg offset int 0
out int64 0 :
case int64/0x2x2/1
tol 0
in x int64 0,2,2 :
arg offset int 1
out int64 0 :
case int64/0x2x2/-1
tol 0
in x int64 0,2,2 :
arg offset int -1
out int64 0 :
case int64/0x2x2/2
tol 0
in x int64 0,2,2 :
arg offset int 2
out int64 0 :
case int64/0x2x2/-2
tol 0
in x int64 0,2,2 :
arg offset int -2
out int64 0 :
case int64/0x2x2/9
tol 0
in x int64 0,2,2 :
arg offset int 9
out int64 0 :
case int64/0x2x2/-9
tol 0
in x int64 0,2,2 :
arg offset int -9
out int64 0 :
case int64/4x3x5-whole/0
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str whole
arg offset int 0
out int64 4 : 9223372036854775707 85 -92 -130
case int64/4x3x5-whole/1
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str whole
arg offset int 1
out int64 4 : 9223372036854775727 11 -6 -227
case int64/4x3x5-whole/-2
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str whole
arg offset int -2
out int64 4 : -66 -100 6 -7
case int64/4x3x5-reversed/0
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str reversed
arg offset int 0
out int64 4 : -130 -92 85 9223372036854775707
case int64/4x3x5-reversed/1
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str reversed
arg offset int 1
out int64 4 : -227 -6 11 9223372036854775727
case int64/4x3x5-reversed/-2
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str reversed
arg offset int -2
out int64 4 : -7 6 -100 -66
case int64/4x3x5-every-second/0
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str every-second
arg offset int 0
out int64 2 : 9223372036854775707 -92
case int64/4x3x5-every-second/1
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str every-second
arg offset int 1
out int64 2 : 9223372036854775727 -6
case int64/4x3x5-every-second/-2
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str every-second
arg offset int -2
out int64 2 : -66 6
case int64/4x3x5-transposed/0
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str transposed
arg offset int 0
out int64 5 : 9223372036854775732 -9223372036854775761 157 21 -8
case int64/4x3x5-transposed/1
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str transposed
arg offset int 1
out int64 5 : 68 -141 48 28 10
case int64/4x3x5-transposed/-2
tol 0
in x int64 4,3,5 : 9223372036854775807 -9223372036854775808 58 -11 -53 44 -73 -44 -54 -8 -66 -79 -27 -37 56 29 50 39 34 27 -81 48 46 80 -31 -100 -31 8 -85 65 -45 -3 -79 95 31 46 -100 45 77 -96 6 -1 53 -48 76 -3 -50 -91 32 -21 -12 -91 -94 -11 14 -7 -91 -36 -83 79
arg view str transposed
arg offset int -2
out int64 5 : -66 -79 -27 -37 56
case uint8/3x4/0
tol 0
in x uint8 3,4 : 255 0 84 93 6 17 36 84 67 47 31 65
arg offset int 0
out uint64 - : 303
case uint8/3x4/1
tol 0
in x uint8 3,4 : 255 0 84 93 6 17 36 84 67 47 31 65
arg offset int 1
out uint64 - : 101
case uint8/3x4/-1
tol 0
in x uint8 3,4 : 255 0 84 93 6 17 36 84 67 47 31 65
arg offset int -1
out uint64 - : 53
case uint8/3x4/2
tol 0
in x uint8 3,4 : 255 0 84 93 6 17 36 84 67 47 31 65
arg offset int 2
out uint64 - : 168
case uint8/3x4/-2
tol 0
in x uint8 3,4 : 255 0 84 93 6 17 36 84 67 47 31 65
arg offset int -2
out uint64 - : 67
case uint8/3x4/9
tol 0
in x uint8 3,4 : 255 0 84 93 6 17 36 84 67 47 31 65
arg offset int 9
out uint64 - : 0
case uint8/3x4/-9
tol 0
in x uint8 3,4 : 255 0 84 93 6 17 36 84 67 47 31 65
arg offset int -9
out uint64 - : 0
case uint8/4x3/0
tol 0
in x uint8 4,3 : 255 0 20 46 76 82 35 47 95 54 81 42
arg offset int 0
out uint64 - : 426
case uint8/4x3/1
tol 0
in x uint8 4,3 : 255 0 20 46 76 82 35 47 95 54 81 42
arg offset int 1
out uint64 - : 82
case uint8/4x3/-1
tol 0
in x uint8 4,3 : 255 0 20 46 76 82 35 47 95 54 81 42
arg offset int -1
out uint64 - : 135
case uint8/4x3/2
tol 0
in x uint8 4,3 : 255 0 20 46 76 82 35 47 95 54 81 42
arg offset int 2
out uint64 - : 20
case uint8/4x3/-2
tol 0
in x uint8 4,3 : 255 0 20 46 76 82 35 47 95 54 81 42
arg offset int -2
out uint64 - : 116
case uint8/4x3/9
tol 0
in x uint8 4,3 : 255 0 20 46 76 82 35 47 95 54 81 42
arg offset int 9
out uint64 - : 0
case uint8/4x3/-9
tol 0
in x uint8 4,3 : 255 0 20 46 76 82 35 47 95 54 81 42
arg offset int -9
out uint64 - : 0
case uint8/4x4/0
tol 0
in x uint8 4,4 : 255 0 5 63 19 33 83 67 19 29 58 92 72 15 55 7
arg offset int 0
out uint64 - : 353
case uint8/4x4/1
tol 0
in x uint8 4,4 : 255 0 5 63 19 33 83 67 19 29 58 92 72 15 55 7
arg offset int 1
out uint64 - : 175
case uint8/4x4/-1
tol 0
in x uint8 4,4 : 255 0 5 63 19 33 83 67 19 29 58 92 72 15 55 7
arg offset int -1
out uint64 - : 103
case uint8/4x4/2
tol 0
in x uint8 4,4 : 255 0 5 63 19 33 83 67 19 29 58 92 72 15 55 7
arg offset int 2
out uint64 - : 72
case uint8/4x4/-2
tol 0
in x uint8 4,4 : 255 0 5 63 19 33 83 67 19 29 58 92 72 15 55 7
arg offset int -2
out uint64 - : 34
case uint8/4x4/9
tol 0
in x uint8 4,4 : 255 0 5 63 19 33 83 67 19 29 58 92 72 15 55 7
arg offset int 9
out uint64 - : 0
case uint8/4x4/-9
tol 0
in x uint8 4,4 : 255 0 5 63 19 33 83 67 19 29 58 92 72 15 55 7
arg offset int -9
out uint64 - : 0
case uint8/1x5/0
tol 0
in x uint8 1,5 : 255 0 17 47 82
arg offset int 0
out uint64 - : 255
case uint8/1x5/1
tol 0
in x uint8 1,5 : 255 0 17 47 82
arg offset int 1
out uint64 - : 0
case uint8/1x5/-1
tol 0
in x uint8 1,5 : 255 0 17 47 82
arg offset int -1
out uint64 - : 0
case uint8/1x5/2
tol 0
in x uint8 1,5 : 255 0 17 47 82
arg offset int 2
out uint64 - : 17
case uint8/1x5/-2
tol 0
in x uint8 1,5 : 255 0 17 47 82
arg offset int -2
out uint64 - : 0
case uint8/1x5/9
tol 0
in x uint8 1,5 : 255 0 17 47 82
arg offset int 9
out uint64 - : 0
case uint8/1x5/-9
tol 0
in x uint8 1,5 : 255 0 17 47 82
arg offset int -9
out uint64 - : 0
case uint8/5x1/0
tol 0
in x uint8 5,1 : 255 0 58 60 28
arg offset int 0
out uint64 - : 255
case uint8/5x1/1
tol 0
in x uint8 5,1 : 255 0 58 60 28
arg offset int 1
out uint64 - : 0
case uint8/5x1/-1
tol 0
in x uint8 5,1 : 255 0 58 60 28
arg offset int -1
out uint64 - : 0
case uint8/5x1/2
tol 0
in x uint8 5,1 : 255 0 58 60 28
arg offset int 2
out uint64 - : 0
case uint8/5x1/-2
tol 0
in x uint8 5,1 : 255 0 58 60 28
arg offset int -2
out uint64 - : 58
case uint8/5x1/9
tol 0
in x uint8 5,1 : 255 0 58 60 28
arg offset int 9
out uint64 - : 0
case uint8/5x1/-9
tol 0
in x uint8 5,1 : 255 0 58 60 28
arg offset int -9
out uint64 - : 0
case uint8/0x3/0
tol 0
in x uint8 0,3 :
arg offset int 0
out uint64 - : 0
case uint8/0x3/1
tol 0
in x uint8 0,3 :
arg offset int 1
out uint64 - : 0
case uint8/0x3/-1
tol 0
in x uint8 0,3 :
arg offset int -1
out uint64 - : 0
case uint8/0x3/2
tol 0
in x uint8 0,3 :
arg offset int 2
out uint64 - : 0
case uint8/0x3/-2
tol 0
in x uint8 0,3 :
arg offset int -2
out uint64 - : 0
case uint8/0x3/9
tol 0
in x uint8 0,3 :
arg offset int 9
out uint64 - : 0
case uint8/0x3/-9
tol 0
in x uint8 0,3 :
arg offset int -9
out uint64 - : 0
case uint8/3x0/0
tol 0
in x uint8 3,0 :
arg offset int 0
out uint64 - : 0
case uint8/3x0/1
tol 0
in x uint8 3,0 :
arg offset int 1
out uint64 - : 0
case uint8/3x0/-1
tol 0
in x uint8 3,0 :
arg offset int -1
out uint64 - : 0
case uint8/3x0/2
tol 0
in x uint8 3,0 :
arg offset int 2
out uint64 - : 0
case uint8/3x0/-2
tol 0
in x uint8 3,0 :
arg offset int -2
out uint64 - : 0
case uint8/3x0/9
tol 0
in x uint8 3,0 :
arg offset int 9
out uint64 - : 0
case uint8/3x0/-9
tol 0
in x uint8 3,0 :
arg offset int -9
out uint64 - : 0
case uint8/2x3x4/0
tol 0
in x uint8 2,3,4 : 255 0 7 93 33 56 38 100 73 66 96 6 1 81 29 36 20 18 5 55 100 48 9 58
arg offset int 0
out uint64 2 : 407 28
case uint8/2x3x4/1
tol 0
in x uint8 2,3,4 : 255 0 7 93 33 56 38 100 73 66 96 6 1 81 29 36 20 18 5 55 100 48 9 58
arg offset int 1
out uint64 2 : 44 144
case uint8/2x3x4/-1
tol 0
in x uint8 2,3,4 : 255 0 7 93 33 56 38 100 73 66 96 6 1 81 29 36 20 18 5 55 100 48 9 58
arg offset int -1
out uint64 2 : 99 68
case uint8/2x3x4/2
tol 0
in x uint8 2,3,4 : 255 0 7 93 33 56 38 100 73 66 96 6 1 81 29 36 20 18 5 55 100 48 9 58
arg offset int 2
out uint64 2 : 107 84
case uint8/2x3x4/-2
tol 0
in x uint8 2,3,4 : 255 0 7 93 33 56 38 100 73 66 96 6 1 81 29 36 20 18 5 55 100 48 9 58
arg offset int -2
out uint64 2 : 73 100
case uint8/2x3x4/9
tol 0
in x uint8 2,3,4 : 255 0 7 93 33 56 38 100 73 66 96 6 1 81 29 36 20 18 5 55 100 48 9 58
arg offset int 9
out uint64 2 : 0 0
case uint8/2x3x4/-9
tol 0
in x uint8 2,3,4 : 255 0 7 93 33 56 38 100 73 66 96 6 1 81 29 36 20 18 5 55 100 48 9 58
arg offset int -9
out uint64 2 : 0 0
case uint8/2x2x3x3/0
tol 0
in x uint8 2,2,3,3 : 255 0 97 56 27 28 3 32 52 9 27 42 99 63 2 39 89 19 25 19 26 55 20 86 1 2 44 28 40 33 23 89 52 81 8 48
arg offset int 0
out uint64 2,2 : 334 91 89 165
case uint8/2x2x3x3/1
tol 0
in x uint8 2,2,3,3 : 255 0 97 56 27 28 3 32 52 9 27 42 99 63 2 39 89 19 25 19 26 55 20 86 1 2 44 28 40 33 23 89 52 81 8 48
arg offset int 1
out uint64 2,2 : 28 29 105 92
case uint8/2x2x3x3/-1
tol 0
in x uint8 2,2,3,3 : 255 0 97 56 27 28 3 32 52 9 27 42 99 63 2 39 89 19 25 19 26 55 20 86 1 2 44 28 40 33 23 89 52 81 8 48
arg offset int -1
out uint64 2,2 : 88 188 57 31
case uint8/2x2x3x3/2
tol 0
in x uint8 2,2,3,3 : 255 0 97 56 27 28 3 32 52 9 27 42 99 63 2 39 89 19 25 19 26 55 20 86 1 2 44 28 40 33 23 89 52 81 8 48
arg offset int 2
out uint64 2,2 : 97 42 26 33
case uint8/2x2x3x3/-2
tol 0
in x uint8 2,2,3,3 : 255 0 97 56 27 28 3 32 52 9 27 42 99 63 2 39 89 19 25 19 26 55 20 86 1 2 44 28 40 33 23 89 52 81 8 48
arg offset int -2
out uint64 2,2 : 3 39 1 81
case uint8/2x2x3x3/9
tol 0
in x uint8 2,2,3,3 : 255 0 97 56 27 28 3 32 52 9 27 42 99 63 2 39 89 19 25 19 26 55 20 86 1 2 44 28 40 33 23 89 52 81 8 48
arg offset int 9
out uint64 2,2 : 0 0 0 0
case uint8/2x2x3x3/-9
tol 0
in x uint8 2,2,3,3 : 255 0 97 56 27 28 3 32 52 9 27 42 99 63 2 39 89 19 25 19 26 55 20 86 1 2 44 28 40 33 23 89 52 81 8 48
arg offset int -9
out uint64 2,2 : 0 0 0 0
case uint8/0x2x2/0
tol 0
in x uint8 0,2,2 :
arg offset int 0
out uint64 0 :
case uint8/0x2x2/1
tol 0
in x uint8 0,2,2 :
arg offset int 1
out uint64 0 :
case uint8/0x2x2/-1
tol 0
in x uint8 0,2,2 :
arg offset int -1
out uint64 0 :
case uint8/0x2x2/2
tol 0
in x uint8 0,2,2 :
arg offset int 2
out uint64 0 :
case uint8/0x2x2/-2
tol 0
in x uint8 0,2,2 :
arg offset int -2
out uint64 0 :
case uint8/0x2x2/9
tol 0
in x uint8 0,2,2 :
arg offset int 9
out uint64 0 :
case uint8/0x2x2/-9
tol 0
in x uint8 0,2,2 :
arg offset int -9
out uint64 0 :
case uint8/4x3x5-whole/0
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str whole
arg offset int 0
out uint64 4 : 342 108 186 277
case uint8/4x3x5-whole/1
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str whole
arg offset int 1
out uint64 4 : 116 198 128 223
case uint8/4x3x5-whole/-2
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str whole
arg offset int -2
out uint64 4 : 75 31 87 52
case uint8/4x3x5-reversed/0
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str reversed
arg offset int 0
out uint64 4 : 277 186 108 342
case uint8/4x3x5-reversed/1
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str reversed
arg offset int 1
out uint64 4 : 223 128 198 116
case uint8/4x3x5-reversed/-2
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str reversed
arg offset int -2
out uint64 4 : 52 87 31 75
case uint8/4x3x5-every-second/0
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str every-second
arg offset int 0
out uint64 2 : 342 186
case uint8/4x3x5-every-second/1
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str every-second
arg offset int 1
out uint64 2 : 116 128
case uint8/4x3x5-every-second/-2
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str every-second
arg offset int -2
out uint64 2 : 75 87
case uint8/4x3x5-transposed/0
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str transposed
arg offset int 0
out uint64 5 : 396 63 238 210 199
case uint8/4x3x5-transposed/1
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str transposed
arg offset int 1
out uint64 5 : 201 89 156 197 104
case uint8/4x3x5-transposed/-2
tol 0
in x uint8 4,3,5 : 255 0 65 76 89 76 11 45 27 9 75 39 76 71 100 96 82 50 32 7 54 4 73 55 62 31 64 8 43 29 86 37 4 64 69 53 0 12 65 17 87 59 100 79 48 94 86 35 60 79 37 89 37 43 78 52 7 94 100 80
arg view str transposed
arg offset int -2
out uint64 5 : 75 39 76 71 100
case uint64/3x4/0
tol 0
in x uint64 3,4 : 18446744073709551615 0 83 0 50 61 86 1 67 14 95 43
arg offset int 0
out uint64 - : 155
case uint64/3x4/1
tol 0
in x uint64 3,4 : 18446744073709551615 0 83 0 50 61 86 1 67 14 95 43
arg offset int 1
out uint64 - : 129
case uint64/3x4/-1
tol 0
in x uint64 3,4 : 18446744073709551615 0 83 0 50 61 86 1 67 14 95 43
arg offset int -1
out uint64 - : 64
case uint64/3x4/2
tol 0
in x uint64 3,4 : 18446744073709551615 0 83 0 50 61 86 1 67 14 95 43
arg offset int 2
out uint64 - : 84
case uint64/3x4/-2
tol 0
in x uint64 3,4 : 18446744073709551615 0 83 0 50 61 86 1 67 14 95 43
arg offset int -2
out uint64 - : 67
case uint64/3x4/9
tol 0
in x uint64 3,4 : 18446744073709551615 0 83 0 50 61 86 1 67 14 95 43
arg offset int 9
out uint64 - : 0
case uint64/3x4/-9
tol 0
in x uint64 3,4 : 18446744073709551615 0 83 0 50 61 86 1 67 14 95 43
arg offset int -9
out uint64 - : 0
case uint64/4x3/0
tol 0
in x uint64 4,3 : 18446744073709551615 0 64 88 28 1 3 14 23 53 30 30
arg offset int 0
out uint64 - : 50
case uint64/4x3/1
tol 0
in x uint64 4,3 : 18446744073709551615 0 64 88 28 1 3 14 23 53 30 30
arg offset int 1
out uint64 - : 1
case uint64/4x3/-1
tol 0
in x uint64 4,3 : 18446744073709551615 0 64 88 28 1 3 14 23 53 30 30
arg offset int -1
out uint64 - : 132
case uint64/4x3/2
tol 0
in x uint64 4,3 : 18446744073709551615 0 64 88 28 1 3 14 23 53 30 30
arg offset int 2
out uint64 - : 64
case uint64/4x3/-2
tol 0
in x uint64 4,3 : 18446744073709551615 0 64 88 28 1 3 14 23 53 30 30
arg offset int -2
out uint64 - : 33
case uint64/4x3/9
tol 0
in x uint64 4,3 : 18446744073709551615 0 64 88 28 1 3 14 23 53 30 30
arg offset int 9
out uint64 - : 0
case uint64/4x3/-9
tol 0
in x uint64 4,3 : 18446744073709551615 0 64 88 28 1 3 14 23 53 30 30
arg offset int -9
out uint64 - : 0
case uint64/4x4/0
tol 0
in x uint64 4,4 : 18446744073709551615 0 93 37 12 45 66 79 36 8 25 34 20 33 47 9
arg offset int 0
out uint64 - : 78
case uint64/4x4/1
tol 0
in x uint64 4,4 : 18446744073709551615 0 93 37 12 45 66 79 36 8 25 34 20 33 47 9
arg offset int 1
out uint64 - : 100
case uint64/4x4/-1
tol 0
in x uint64 4,4 : 18446744073709551615 0 93 37 12 45 66 79 36 8 25 34 20 33 47 9
arg offset int -1
out uint64 - : 67
case uint64/4x4/2
tol 0
in x uint64 4,4 : 18446744073709551615 0 93 37 12 45 66 79 36 8 25 34 20 33 47 9
arg offset int 2
out uint64 - : 172
case uint64/4x4/-2
tol 0
in x uint64 4,4 : 18446744073709551615 0 93 37 12 45 66 79 36 8 25 34 20 33 47 9
arg offset int -2
out uint64 - : 69
case uint64/4x4/9
tol 0
in x uint64 4,4 : 18446744073709551615 0 93 37 12 45 66 79 36 8 25 34 20 33 47 9
arg offset int 9
out uint64 - : 0
case uint64/4x4/-9
tol 0
in x uint64 4,4 : 18446744073709551615 0 93 37 12 45 66 79 36 8 25 34 20 33 47 9
arg offset int -9
out uint64 - : 0
case uint64/1x5/0
tol 0
in x uint64 1,5 : 18446744073709551615 0 1 59 63
arg offset int 0
out uint64 - : 18446744073709551615
case uint64/1x5/1
tol 0
in x uint64 1,5 : 18446744073709551615 0 1 59 63
arg offset int 1
out uint64 - : 0
case uint64/1x5/-1
tol 0
in x uint64 1,5 : 18446744073709551615 0 1 59 63
arg offset int -1
out uint64 - : 0
case uint64/1x5/2
tol 0
in x uint64 1,5 : 18446744073709551615 0 1 59 63
arg offset int 2
out uint64 - : 1
case uint64/1x5/-2
tol 0
in x uint64 1,5 : 18446744073709551615 0 1 59 63
arg offset int -2
out uint64 - : 0
case uint64/1x5/9
tol 0
in x uint64 1,5 : 18446744073709551615 0 1 59 63
arg offset int 9
out uint64 - : 0
case uint64/1x5/-9
tol 0
in x uint64 1,5 : 18446744073709551615 0 1 59 63
arg offset int -9
out uint64 - : 0
case uint64/5x1/0
tol 0
in x uint64 5,1 : 18446744073709551615 0 0 42 95
arg offset int 0
out uint64 - : 18446744073709551615
case uint64/5x1/1
tol 0
in x uint64 5,1 : 18446744073709551615 0 0 42 95
arg offset int 1
out uint64 - : 0
case uint64/5x1/-1
tol 0
in x uint64 5,1 : 18446744073709551615 0 0 42 95
arg offset int -1
out uint64 - : 0
case uint64/5x1/2
tol 0
in x uint64 5,1 : 18446744073709551615 0 0 42 95
arg offset int 2
out uint64 - : 0
case uint64/5x1/-2
tol 0
in x uint64 5,1 : 18446744073709551615 0 0 42 95
arg offset int -2
out uint64 - : 0
case uint64/5x1/9
tol 0
in x uint64 5,1 : 18446744073709551615 0 0 42 95
arg offset int 9
out uint64 - : 0
case uint64/5x1/-9
tol 0
in x uint64 5,1 : 18446744073709551615 0 0 42 95
arg offset int -9
out uint64 - : 0
case uint64/0x3/0
tol 0
in x uint64 0,3 :
arg offset int 0
out uint64 - : 0
case uint64/0x3/1
tol 0
in x uint64 0,3 :
arg offset int 1
out uint64 - : 0
case uint64/0x3/-1
tol 0
in x uint64 0,3 :
arg offset int -1
out uint64 - : 0
case uint64/0x3/2
tol 0
in x uint64 0,3 :
arg offset int 2
out uint64 - : 0
case uint64/0x3/-2
tol 0
in x uint64 0,3 :
arg offset int -2
out uint64 - : 0
case uint64/0x3/9
tol 0
in x uint64 0,3 :
arg offset int 9
out uint64 - : 0
case uint64/0x3/-9
tol 0
in x uint64 0,3 :
arg offset int -9
out uint64 - : 0
case uint64/3x0/0
tol 0
in x uint64 3,0 :
arg offset int 0
out uint64 - : 0
case uint64/3x0/1
tol 0
in x uint64 3,0 :
arg offset int 1
out uint64 - : 0
case uint64/3x0/-1
tol 0
in x uint64 3,0 :
arg offset int -1
out uint64 - : 0
case uint64/3x0/2
tol 0
in x uint64 3,0 :
arg offset int 2
out uint64 - : 0
case uint64/3x0/-2
tol 0
in x uint64 3,0 :
arg offset int -2
out uint64 - : 0
case uint64/3x0/9
tol 0
in x uint64 3,0 :
arg offset int 9
out uint64 - : 0
case uint64/3x0/-9
tol 0
in x uint64 3,0 :
arg offset int -9
out uint64 - : 0
case uint64/2x3x4/0
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 31 98 2 48 75 76 52 26 0 76 55 97 17 78 67 60 28 80 58 57 56 68
arg offset int 0
out uint64 2 : 47 171
case uint64/2x3x4/1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 31 98 2 48 75 76 52 26 0 76 55 97 17 78 67 60 28 80 58 57 56 68
arg offset int 1
out uint64 2 : 151 193
case uint64/2x3x4/-1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 31 98 2 48 75 76 52 26 0 76 55 97 17 78 67 60 28 80 58 57 56 68
arg offset int -1
out uint64 2 : 28 124
case uint64/2x3x4/2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 31 98 2 48 75 76 52 26 0 76 55 97 17 78 67 60 28 80 58 57 56 68
arg offset int 2
out uint64 2 : 107 97
case uint64/2x3x4/-2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 31 98 2 48 75 76 52 26 0 76 55 97 17 78 67 60 28 80 58 57 56 68
arg offset int -2
out uint64 2 : 52 58
case uint64/2x3x4/9
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 31 98 2 48 75 76 52 26 0 76 55 97 17 78 67 60 28 80 58 57 56 68
arg offset int 9
out uint64 2 : 0 0
case uint64/2x3x4/-9
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 31 98 2 48 75 76 52 26 0 76 55 97 17 78 67 60 28 80 58 57 56 68
arg offset int -9
out uint64 2 : 0 0
case uint64/2x2x3x3/0
tol 0
in x uint64 2,2,3,3 : 18446744073709551615 0 22 68 37 89 53 5 39 12 70 75 16 77 82 27 24 63 72 78 69 17 14 41 21 24 24 8 24 40 85 79 18 61 100 20
arg offset int 0
out uint64 2,2 : 75 152 110 107
case uint64/2x2x3x3/1
tol 0
in x uint64 2,2,3,3 : 18446744073709551615 0 22 68 37 89 53 5 39 12 70 75 16 77 82 27 24 63 72 78 69 17 14 41 21 24 24 8 24 40 85 79 18 61 100 20
arg offset int 1
out uint64 2,2 : 89 152 119 42
case uint64/2x2x3x3/-1
tol 0
in x uint64 2,2,3,3 : 18446744073709551615 0 22 68 37 89 53 5 39 12 70 75 16 77 82 27 24 63 72 78 69 17 14 41 21 24 24 8 24 40 85 79 18 61 100 20
arg offset int -1
out uint64 2,2 : 73 40 41 185
case uint64/2x2x3x3/2
tol 0
in x uint64 2,2,3,3 : 18446744073709551615 0 22 68 37 89 53 5 39 12 70 75 16 77 82 27 24 63 72 78 69 17 14 41 21 24 24 8 24 40 85 79 18 61 100 20
arg offset int 2
out uint64 2,2 : 22 75 69 40
case uint64/2x2x3x3/-2
tol 0
in x uint64 2,2,3,3 : 18446744073709551615 0 22 68 37 89 53 5 39 12 70 75 16 77 82 27 24 63 72 78 69 17 14 41 21 24 24 8 24 40 85 79 18 61 100 20
arg offset int -2
out uint64 2,2 : 53 27 21 61
case uint64/2x2x3x3/9
tol 0
in x uint64 2,2,3,3 : 18446744073709551615 0 22 68 37 89 53 5 39 12 70 75 16 77 82 27 24 63 72 78 69 17 14 41 21 24 24 8 24 40 85 79 18 61 100 20
arg offset int 9
out uint64 2,2 : 0 0 0 0
case uint64/2x2x3x3/-9
tol 0
in x uint64 2,2,3,3 : 18446744073709551615 0 22 68 37 89 53 5 39 12 70 75 16 77 82 27 24 63 72 78 69 17 14 41 21 24 24 8 24 40 85 79 18 61 100 20
arg offset int -9
out uint64 2,2 : 0 0 0 0
case uint64/0x2x2/0
tol 0
in x uint64 0,2,2 :
arg offset int 0
out uint64 0 :
case uint64/0x2x2/1
tol 0
in x uint64 0,2,2 :
arg offset int 1
out uint64 0 :
case uint64/0x2x2/-1
tol 0
in x uint64 0,2,2 :
arg offset int -1
out uint64 0 :
case uint64/0x2x2/2
tol 0
in x uint64 0,2,2 :
arg offset int 2
out uint64 0 :
case uint64/0x2x2/-2
tol 0
in x uint64 0,2,2 :
arg offset int -2
out uint64 0 :
case uint64/0x2x2/9
tol 0
in x uint64 0,2,2 :
arg offset int 9
out uint64 0 :
case uint64/0x2x2/-9
tol 0
in x uint64 0,2,2 :
arg offset int -9
out uint64 0 :
case uint64/4x3x5-whole/0
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str whole
arg offset int 0
out uint64 4 : 81 222 231 60
case uint64/4x3x5-whole/1
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str whole
arg offset int 1
out uint64 4 : 123 215 129 175
case uint64/4x3x5-whole/-2
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str whole
arg offset int -2
out uint64 4 : 57 10 44 29
case uint64/4x3x5-reversed/0
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str reversed
arg offset int 0
out uint64 4 : 60 231 222 81
case uint64/4x3x5-reversed/1
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str reversed
arg offset int 1
out uint64 4 : 175 129 215 123
case uint64/4x3x5-reversed/-2
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str reversed
arg offset int -2
out uint64 4 : 29 44 10 57
case uint64/4x3x5-every-second/0
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str every-second
arg offset int 0
out uint64 2 : 81 231
case uint64/4x3x5-every-second/1
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str every-second
arg offset int 1
out uint64 2 : 123 129
case uint64/4x3x5-every-second/-2
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str every-second
arg offset int -2
out uint64 2 : 57 44
case uint64/4x3x5-transposed/0
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str transposed
arg offset int 0
out uint64 5 : 89 101 166 183 79
case uint64/4x3x5-transposed/1
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str transposed
arg offset int 1
out uint64 5 : 138 253 104 62 200
case uint64/4x3x5-transposed/-2
tol 0
in x uint64 4,3,5 : 18446744073709551615 0 48 99 1 42 37 57 16 51 57 47 45 66 61 78 86 99 35 70 46 71 42 10 21 10 66 73 87 35 69 53 42 8 47 31 86 2 10 69 44 30 76 74 57 31 77 19 10 72 28 26 81 75 71 29 81 3 17 61
arg view str transposed
arg offset int -2
out uint64 5 : 57 47 45 66 61
case float32/3x4/0
tol 0
in x float32 3,4 : be0bd730 3fd19007 3eb34e30 3fba4194 3ffe8a18 bff623ba bf9d7b17 bf8a0643 3fa528bb 3fc40d5d bf9409c7 bf8acb14
arg offset int 0
out float32 - : c04dd434
case float32/3x4/1
tol 0
in x float32 3,4 : be0bd730 3fd19007 3eb34e30 3fba4194 3ffe8a18 bff623ba bf9d7b17 bf8a0643 3fa528bb 3fc40d5d bf9409c7 bf8acb14
arg offset int 1
out float32 - : bf2d6c48
case float32/3x4/-1
tol 0
in x float32 3,4 : be0bd730 3fd19007 3eb34e30 3fba4194 3ffe8a18 bff623ba bf9d7b17 bf8a0643 3fa528bb 3fc40d5d bf9409c7 bf8acb14
arg offset int -1
out float32 - : 40614bba
case float32/3x4/2
tol 0
in x float32 3,4 : be0bd730 3fd19007 3eb34e30 3fba4194 3ffe8a18 bff623ba bf9d7b17 bf8a0643 3fa528bb 3fc40d5d bf9409c7 bf8acb14
arg offset int 2
out float32 - : bf3a656e
case float32/3x4/-2
tol 0
in x float32 3,4 : be0bd730 3fd19007 3eb34e30 3fba4194 3ffe8a18 bff623ba bf9d7b17 bf8a0643 3fa528bb 3fc40d5d bf9409c7 bf8acb14
arg offset int -2
out float32 - : 3fa528bb
case float32/3x4/9
tol 0
in x float32 3,4 : be0bd730 3fd19007 3eb34e30 3fba4194 3ffe8a18 bff623ba bf9d7b17 bf8a0643 3fa528bb 3fc40d5d bf9409c7 bf8acb14
arg offset int 9
out float32 - : 00000000
case float32/3x4/-9
tol 0
in x float32 3,4 : be0bd730 3fd19007 3eb34e30 3fba4194 3ffe8a18 bff623ba bf9d7b17 bf8a0643 3fa528bb 3fc40d5d bf9409c7 bf8acb14
arg offset int -9
out float32 - : 00000000
case float32/4x3/0
tol 0
in x float32 4,3 : 3fe70ece 3f5b5b42 3e3029ac 3f800260 bfc05848 bebe6510 3f849eea bfe33eda bfff6e29 bf5f9f90 3f9a6b0e 3efbfbf2
arg offset int 0
out float32 - : bfd8b7a3
case float32/4x3/1
tol 0
in x float32 4,3 : 3fe70ece 3f5b5b42 3e3029ac 3f800260 bfc05848 bebe6510 3f849eea bfe33eda bfff6e29 bf5f9f90 3f9a6b0e 3efbfbf2
arg offset int 1
out float32 - : 3ef85174
case float32/4x3/-1
tol 0
in x float32 4,3 : 3fe70ece 3f5b5b42 3e3029ac 3f800260 bfc05848 bebe6510 3f849eea bfe33eda bfff6e29 bf5f9f90 3f9a6b0e 3efbfbf2
arg offset int -1
out float32 - : be90f5f6
case float32/4x3/2
tol 0
in x float32 4,3 : 3fe70ece 3f5b5b42 3e3029ac 3f800260 bfc05848 bebe6510 3f849eea bfe33eda bfff6e29 bf5f9f90 3f9a6b0e 3efbfbf2
arg offset int 2
out float32 - : 3e3029ac
case float32/4x3/-2
tol 0
in x float32 4,3 : 3fe70ece 3f5b5b42 3e3029ac 3f800260 bfc05848 bebe6510 3f849eea bfe33eda bfff6e29 bf5f9f90 3f9a6b0e 3efbfbf2
arg offset int -2
out float32 - : 400f84fc
case float32/4x3/9
tol 0
in x float32 4,3 : 3fe70ece 3f5b5b42 3e3029ac 3f800260 bfc05848 bebe6510 3f849eea bfe33eda bfff6e29 bf5f9f90 3f9a6b0e 3efbfbf2
arg offset int 9
out float32 - : 00000000
case float32/4x3/-9
tol 0
in x float32 4,3 : 3fe70ece 3f5b5b42 3e3029ac 3f800260 bfc05848 bebe6510 3f849eea bfe33eda bfff6e29 bf5f9f90 3f9a6b0e 3efbfbf2
arg offset int -9
out float32 - : 00000000
case float32/4x4/0
tol 0
in x float32 4,4 : bfe363d0 3f44364e 3c01958e 3ffe9908 3e8f4afd bfbb0150 3fb34726 3fd0058e bf40729c 3eb18cc8 bf2af0ac 3d10cf5b bee5c178 3fbf0bda bf83a7ae 3fe990a5
arg offset int 0
out float32 - : c0052668
case float32/4x4/1
tol 0
in x float32 4,4 : bfe363d0 3f44364e 3c01958e 3ffe9908 3e8f4afd bfbb0150 3fb34726 3fd0058e bf40729c 3eb18cc8 bf2af0ac 3d10cf5b bee5c178 3fbf0bda bf83a7ae 3fe990a5
arg offset int 1
out float32 - : 400cf463
case float32/4x4/-1
tol 0
in x float32 4,4 : bfe363d0 3f44364e 3c01958e 3ffe9908 3e8f4afd bfbb0150 3fb34726 3fd0058e bf40729c 3eb18cc8 bf2af0ac 3d10cf5b bee5c178 3fbf0bda bf83a7ae 3fe990a5
arg offset int -1
out float32 - : becdc6f4
case float32/4x4/2
tol 0
in x float32 4,4 : bfe363d0 3f44364e 3c01958e 3ffe9908 3e8f4afd bfbb0150 3fb34726 3fd0058e bf40729c 3eb18cc8 bf2af0ac 3d10cf5b bee5c178 3fbf0bda bf83a7ae 3fe990a5
arg offset int 2
out float32 - : 3fd108b9
case float32/4x4/-2
tol 0
in x float32 4,4 : bfe363d0 3f44364e 3c01958e 3ffe9908 3e8f4afd bfbb0150 3fb34726 3fd0058e bf40729c 3eb18cc8 bf2af0ac 3d10cf5b bee5c178 3fbf0bda bf83a7ae 3fe990a5
arg offset int -2
out float32 - : 3f3da518
case float32/4x4/9
tol 0
in x float32 4,4 : bfe363d0 3f44364e 3c01958e 3ffe9908 3e8f4afd bfbb0150 3fb34726 3fd0058e bf40729c 3eb18cc8 bf2af0ac 3d10cf5b bee5c178 3fbf0bda bf83a7ae 3fe990a5
arg offset int 9
out float32 - : 00000000
case float32/4x4/-9
tol 0
in x float32 4,4 : bfe363d0 3f44364e 3c01958e 3ffe9908 3e8f4afd bfbb0150 3fb34726 3fd0058e bf40729c 3eb18cc8 bf2af0ac 3d10cf5b bee5c178 3fbf0bda bf83a7ae 3fe990a5
arg offset int -9
out float32 - : 00000000
case float32/1x5/0
tol 0
in x float32 1,5 : bfd9ef6d bf0ef791 3dcf1919 3fca98e8 3fe88d08
arg offset int 0
out float32 - : bfd9ef6d
case float32/1x5/1
tol 0
in x float32 1,5 : bfd9ef6d bf0ef791 3dcf1919 3fca98e8 3fe88d08
arg offset int 1
out float32 - : bf0ef791
case float32/1x5/-1
tol 0
in x float32 1,5 : bfd9ef6d bf0ef791 3dcf1919 3fca98e8 3fe88d08
arg offset int -1
out float32 - : 00000000
case float32/1x5/2
tol 0
in x float32 1,5 : bfd9ef6d bf0ef791 3dcf1919 3fca98e8 3fe88d08
arg offset int 2
out float32 - : 3dcf1919
case float32/1x5/-2
tol 0
in x float32 1,5 : bfd9ef6d bf0ef791 3dcf1919 3fca98e8 3fe88d08
arg offset int -2
out float32 - : 00000000
case float32/1x5/9
tol 0
in x float32 1,5 : bfd9ef6d bf0ef791 3dcf1919 3fca98e8 3fe88d08
arg offset int 9
out float32 - : 00000000
case float32/1x5/-9
tol 0
in x float32 1,5 : bfd9ef6d bf0ef791 3dcf1919 3fca98e8 3fe88d08
arg offset int -9
out float32 - : 00000000
case float32/5x1/0
tol 0
in x float32 5,1 : bf98fca4 3f3eeda3 bd16f031 bfadfea3 3f8b2f3b
arg offset int 0
out float32 - : bf98fca4
case float32/5x1/1
tol 0
in x float32 5,1 : bf98fca4 3f3eeda3 bd16f031 bfadfea3 3f8b2f3b
arg offset int 1
out float32 - : 00000000
case float32/5x1/-1
tol 0
in x float32 5,1 : bf98fca4 3f3eeda3 bd16f031 bfadfea3 3f8b2f3b
arg offset int -1
out float32 - : 3f3eeda3
case float32/5x1/2
tol 0
in x float32 5,1 : bf98fca4 3f3eeda3 bd16f031 bfadfea3 3f8b2f3b
arg offset int 2
out float32 - : 00000000
case float32/5x1/-2
tol 0
in x float32 5,1 : bf98fca4 3f3eeda3 bd16f031 bfadfea3 3f8b2f3b
arg offset int -2
out float32 - : bd16f031
case float32/5x1/9
tol 0
in x float32 5,1 : bf98fca4 3f3eeda3 bd16f031 bfadfea3 3f8b2f3b
arg offset int 9
out float32 - : 00000000
case float32/5x1/-9
tol 0
in x float32 5,1 : bf98fca4 3f3eeda3 bd16f031 bfadfea3 3f8b2f3b
arg offset int -9
out float32 - : 00000000
case float32/0x3/0
tol 0
in x float32 0,3 :
arg offset int 0
out float32 - : 00000000
case float32/0x3/1
tol 0
in x float32 0,3 :
arg offset int 1
out float32 - : 00000000
case float32/0x3/-1
tol 0
in x float32 0,3 :
arg offset int -1
out float32 - : 00000000
case float32/0x3/2
tol 0
in x float32 0,3 :
arg offset int 2
out float32 - : 00000000
case float32/0x3/-2
tol 0
in x float32 0,3 :
arg offset int -2
out float32 - : 00000000
case float32/0x3/9
tol 0
in x float32 0,3 :
arg offset int 9
out float32 - : 00000000
case float32/0x3/-9
tol 0
in x float32 0,3 :
arg offset int -9
out float32 - : 00000000
case float32/3x0/0
tol 0
in x float32 3,0 :
arg offset int 0
out float32 - : 00000000
case float32/3x0/1
tol 0
in x float32 3,0 :
arg offset int 1
out float32 - : 00000000
case float32/3x0/-1
tol 0
in x float32 3,0 :
arg offset int -1
out float32 - : 00000000
case float32/3x0/2
tol 0
in x float32 3,0 :
arg offset int 2
out float32 - : 00000000
case float32/3x0/-2
tol 0
in x float32 3,0 :
arg offset int -2
out float32 - : 00000000
case float32/3x0/9
tol 0
in x float32 3,0 :
arg offset int 9
out float32 - : 00000000
case float32/3x0/-9
tol 0
in x float32 3,0 :
arg offset int -9
out float32 - : 00000000
case float32/2x3x4/0
tol 0
in x float32 2,3,4 : 3ec4f8ec bfdfa667 bfb952fc 3fb2c913 bfc1aac2 3f2bb673 3faf5b52 3fe0a73c bfac8f26 bf102ab9 bfd6db3b bf9966b0 bfaa2311 bfb55d8f 3f51d693 bf5666f0 3edeabfa 3ea3127c bf766b75 3f193d8e bfb4237b 3ee6b1a4 3f9c2ef3 bed35de6
arg offset int 0
out float32 2 : bf1f838e 3e568408
case float32/2x3x4/1
tol 0
in x float32 2,3,4 : 3ec4f8ec bfdfa667 bfb952fc 3fb2c913 bfc1aac2 3f2bb673 3faf5b52 3fe0a73c bfac8f26 bf102ab9 bfd6db3b bf9966b0 bfaa2311 bfb55d8f 3f51d693 bf5666f0 3edeabfa 3ea3127c bf766b75 3f193d8e bfb4237b 3ee6b1a4 3f9c2ef3 bed35de6
arg offset int 1
out float32 2 : bfc9b1c5 c032b562
case float32/2x3x4/-1
tol 0
in x float32 2,3,4 : 3ec4f8ec bfdfa667 bfb952fc 3fb2c913 bfc1aac2 3f2bb673 3faf5b52 3fe0a73c bfac8f26 bf102ab9 bfd6db3b bf9966b0 bfaa2311 bfb55d8f 3f51d693 bf5666f0 3edeabfa 3ea3127c bf766b75 3f193d8e bfb4237b 3ee6b1a4 3f9c2ef3 bed35de6
arg offset int -1
out float32 2 : c004e00f 3f62aecf
case float32/2x3x4/2
tol 0
in x float32 2,3,4 : 3ec4f8ec bfdfa667 bfb952fc 3fb2c913 bfc1aac2 3f2bb673 3faf5b52 3fe0a73c bfac8f26 bf102ab9 bfd6db3b bf9966b0 bfaa2311 bfb55d8f 3f51d693 bf5666f0 3edeabfa 3ea3127c bf766b75 3f193d8e bfb4237b 3ee6b1a4 3f9c2ef3 bed35de6
arg offset int 2
out float32 2 : 3e9d5100 3fb58a10
case float32/2x3x4/-2
tol 0
in x float32 2,3,4 : 3ec4f8ec bfdfa667 bfb952fc 3fb2c913 bfc1aac2 3f2bb673 3faf5b52 3fe0a73c bfac8f26 bf102ab9 bfd6db3b bf9966b0 bfaa2311 bfb55d8f 3f51d693 bf5666f0 3edeabfa 3ea3127c bf766b75 3f193d8e bfb4237b 3ee6b1a4 3f9c2ef3 bed35de6
arg offset int -2
out float32 2 : bfac8f26 bfb4237b
case float32/2x3x4/9
tol 0
in x float32 2,3,4 : 3ec4f8ec bfdfa667 bfb952fc 3fb2c913 bfc1aac2 3f2bb673 3faf5b52 3fe0a73c bfac8f26 bf102ab9 bfd6db3b bf9966b0 bfaa2311 bfb55d8f 3f51d693 bf5666f0 3edeabfa 3ea3127c bf766b75 3f193d8e bfb4237b 3ee6b1a4 3f9c2ef3 bed35de6
arg offset int 9
out float32 2 : 00000000 00000000
case float32/2x3x4/-9
tol 0
in x float32 2,3,4 : 3ec4f8ec bfdfa667 bfb952fc 3fb2c913 bfc1aac2 3f2bb673 3faf5b52 3fe0a73c bfac8f26 bf102ab9 bfd6db3b bf9966b0 bfaa2311 bfb55d8f 3f51d693 bf5666f0 3edeabfa 3ea3127c bf766b75 3f193d8e bfb4237b 3ee6b1a4 3f9c2ef3 bed35de6
arg offset int -9
out float32 2 : 00000000 00000000
case float32/2x2x3x3/0
tol 0
in x float32 2,2,3,3 : bf310f93 bfb67314 bfa82611 3fd013b6 bfa2dc97 3f70407a 3eea61b7 bf0c97fc befea18e be20538e 3f3747d9 3fc81e6a bfd60d20 3f97e430 bf391f92 bef298f5 bf0081b6 3fb120dc 3fb58ed8 3fedc8a4 bf83edf4 bd977822 3fa999e6 3edacd3f bfe74d78 beb52961 3fe1cb6f bf74ec32 bf524427 bfdd58b7 3f4145db bfff3db7 3fd97e87 bf12980e be8259df bfd76047
arg offset int 0
out float32 2,2 : c01d8662 401a7d4d 40903d0b c0944506
case float32/2x2x3x3/1
tol 0
in x float32 2,2,3,3 : bf310f93 bfb67314 bfa82611 3fd013b6 bfa2dc97 3f70407a 3eea61b7 bf0c97fc befea18e be20538e 3f3747d9 3fc81e6a bfd60d20 3f97e430 bf391f92 bef298f5 bf0081b6 3fb120dc 3fb58ed8 3fedc8a4 bf83edf4 bd977822 3fa999e6 3edacd3f bfe74d78 beb52961 3fe1cb6f bf74ec32 bf524427 bfdd58b7 3f4145db bfff3db7 3fd97e87 bf12980e be8259df bfd76047
arg offset int 1
out float32 2,2 : bef94b5c bbebdc80 40123dfa 3f60b8e7
case float32/2x2x3x3/-1
tol 0
in x float32 2,2,3,3 : bf310f93 bfb67314 bfa82611 3fd013b6 bfa2dc97 3f70407a 3eea61b7 bf0c97fc befea18e be20538e 3f3747d9 3fc81e6a bfd60d20 3f97e430 bf391f92 bef298f5 bf0081b6 3fb120dc 3fb58ed8 3fedc8a4 bf83edf4 bd977822 3fa999e6 3edacd3f bfe74d78 beb52961 3fe1cb6f bf74ec32 bf524427 bfdd58b7 3f4145db bfff3db7 3fd97e87 bf12980e be8259df bfd76047
arg offset int -1
out float32 2,2 : 3f89c7b8 c00b26fe bedb076a 3f0018ec
case float32/2x2x3x3/2
tol 0
in x float32 2,2,3,3 : bf310f93 bfb67314 bfa82611 3fd013b6 bfa2dc97 3f70407a 3eea61b7 bf0c97fc befea18e be20538e 3f3747d9 3fc81e6a bfd60d20 3f97e430 bf391f92 bef298f5 bf0081b6 3fb120dc 3fb58ed8 3fedc8a4 bf83edf4 bd977822 3fa999e6 3edacd3f bfe74d78 beb52961 3fe1cb6f bf74ec32 bf524427 bfdd58b7 3f4145db bfff3db7 3fd97e87 bf12980e be8259df bfd76047
arg offset int 2
out float32 2,2 : bfa82611 3fc81e6a bf83edf4 bfdd58b7
case float32/2x2x3x3/-2
tol 0
in x float32 2,2,3,3 : bf310f93 bfb67314 bfa82611 3fd013b6 bfa2dc97 3f70407a 3eea61b7 bf0c97fc befea18e be20538e 3f3747d9 3fc81e6a bfd60d20 3f97e430 bf391f92 bef298f5 bf0081b6 3fb120dc 3fb58ed8 3fedc8a4 bf83edf4 bd977822 3fa999e6 3edacd3f bfe74d78 beb52961 3fe1cb6f bf74ec32 bf524427 bfdd58b7 3f4145db bfff3db7 3fd97e87 bf12980e be8259df bfd76047
arg offset int -2
out float32 2,2 : 3eea61b7 bef298f5 bfe74d78 bf12980e
case float32/2x2x3x3/9
tol 0
in x float32 2,2,3,3 : bf310f93 bfb67314 bfa82611 3fd013b6 bfa2dc97 3f70407a 3eea61b7 bf0c97fc befea18e be20538e 3f3747d9 3fc81e6a bfd60d20 3f97e430 bf391f92 bef298f5 bf0081b6 3fb120dc 3fb58ed8 3fedc8a4 bf83edf4 bd977822 3fa999e6 3edacd3f bfe74d78 beb52961 3fe1cb6f bf74ec32 bf524427 bfdd58b7 3f4145db bfff3db7 3fd97e87 bf12980e be8259df bfd76047
arg offset int 9
out float32 2,2 : 00000000 00000000 00000000 00000000
case float32/2x2x3x3/-9
tol 0
in x float32 2,2,3,3 : bf310f93 bfb67314 bfa82611 3fd013b6 bfa2dc97 3f70407a 3eea61b7 bf0c97fc befea18e be20538e 3f3747d9 3fc81e6a bfd60d20 3f97e430 bf391f92 bef298f5 bf0081b6 3fb120dc 3fb58ed8 3fedc8a4 bf83edf4 bd977822 3fa999e6 3edacd3f bfe74d78 beb52961 3fe1cb6f bf74ec32 bf524427 bfdd58b7 3f4145db bfff3db7 3fd97e87 bf12980e be8259df bfd76047
arg offset int -9
out float32 2,2 : 00000000 00000000 00000000 00000000
case float32/0x2x2/0
tol 0
in x float32 0,2,2 :
arg offset int 0
out float32 0 :
case float32/0x2x2/1
tol 0
in x float32 0,2,2 :
arg offset int 1
out float32 0 :
case float32/0x2x2/-1
tol 0
in x float32 0,2,2 :
arg offset int -1
out float32 0 :
case float32/0x2x2/2
tol 0
in x float32 0,2,2 :
arg offset int 2
out float32 0 :
case float32/0x2x2/-2
tol 0
in x float32 0,2,2 :
arg offset int -2
out float32 0 :
case float32/0x2x2/9
tol 0
in x float32 0,2,2 :
arg offset int 9
out float32 0 :
case float32/0x2x2/-9
tol 0
in x float32 0,2,2 :
arg offset int -9
out float32 0 :
case float32/4x3x5-whole/0
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str whole
arg offset int 0
out float32 4 : 4059df8a bfb67849 bfe27372 3fb9fc3a
case float32/4x3x5-whole/1
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str whole
arg offset int 1
out float32 4 : 3f9ff958 40881012 bf7f0f7a 3fefc33d
case float32/4x3x5-whole/-2
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str whole
arg offset int -2
out float32 4 : bf10c784 bff1fdec be9daf7d be349f2b
case float32/4x3x5-reversed/0
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str reversed
arg offset int 0
out float32 4 : 3fb9fc3a bfe27372 bfb67849 4059df8a
case float32/4x3x5-reversed/1
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str reversed
arg offset int 1
out float32 4 : 3fefc33d bf7f0f7a 40881012 3f9ff958
case float32/4x3x5-reversed/-2
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str reversed
arg offset int -2
out float32 4 : be349f2b be9daf7d bff1fdec bf10c784
case float32/4x3x5-every-second/0
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str every-second
arg offset int 0
out float32 2 : 4059df8a bfe27372
case float32/4x3x5-every-second/1
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str every-second
arg offset int 1
out float32 2 : 3f9ff958 bf7f0f7a
case float32/4x3x5-every-second/-2
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str every-second
arg offset int -2
out float32 2 : bf10c784 be9daf7d
case float32/4x3x5-transposed/0
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str transposed
arg offset int 0
out float32 5 : 3eb3a361 bfe9e5b0 bfd1873b bf91dd6c 408fb8d6
case float32/4x3x5-transposed/1
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str transposed
arg offset int 1
out float32 5 : 3ff511c3 3f548048 3fdb5137 c00a2de6 3f10a351
case float32/4x3x5-transposed/-2
tol 0
in x float32 4,3,5 : 3f31b6e3 3f2297b3 bfbec6da 3ea3a053 3f38e82b 3fe9bd02 3fb214c8 bfa0504a 3f73d618 bfb15a63 bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1 3f464588 3fe77399 be62eb88 bfb5dc2b 3c63318a bd10d741 bf5a6416 3fa3ad92 3efee716 3ff792ce bff1fdec bec129c9 bfac6902 3f951f1c bd62d58e bf89788f befd7dec 3f28042d 3fbbb8cd bf353374 3fa882e3 3f3ae61f 3fba5704 bfb67458 3f9739fc be9daf7d bfcdff7e bfb66df3 bffa7f46 3feadc72 3fbb22b1 3effe65f be8e08d6 bf09f697 3f7f37d0 bebfcc71 bef9f86c 3f2fa9da 3ee091e2 3fd440f4 be349f2b bfdaa684 3ef55e90 3f2fe970 bf215d6d
arg view str transposed
arg offset int -2
out float32 5 : bf10c784 3f31a6e6 3fa8cedb 3feefdc8 bfd55fb1
case float64/3x4/0
tol 0
in x float64 3,4 : 3fc9b18c23754000 bfc196f7b3282330 3ffb86073e6eb716 3ff7c51cda033ce0 bfe0e9d784e7d438 3fec4b3f34ad7fb0 3fe77176c5f74160 bffe4c87de5c8e88 3ff9f7c8f919c38a 3fe127a71c8d3cd4 bffdc6cbb35d25e6 bff59cf02e2984ee
arg offset int 0
out float64 - : bfe8d5f5292f7c1c
case float64/3x4/1
tol 0
in x float64 3,4 : 3fc9b18c23754000 bfc196f7b3282330 3ffb86073e6eb716 3ff7c51cda033ce0 bfe0e9d784e7d438 3fec4b3f34ad7fb0 3fe77176c5f74160 bffe4c87de5c8e88 3ff9f7c8f919c38a 3fe127a71c8d3cd4 bffdc6cbb35d25e6 bff59cf02e2984ee
arg offset int 1
out float64 - : bfe82e278325d148
case float64/3x4/-1
tol 0
in x float64 3,4 : 3fc9b18c23754000 bfc196f7b3282330 3ffb86073e6eb716 3ff7c51cda033ce0 bfe0e9d784e7d438 3fec4b3f34ad7fb0 3fe77176c5f74160 bffe4c87de5c8e88 3ff9f7c8f919c38a 3fe127a71c8d3cd4 bffdc6cbb35d25e6 bff59cf02e2984ee
arg offset int -1
out float64 - : 3f7ee7cbd2b44e00
case float64/3x4/2
tol 0
in x float64 3,4 : 3fc9b18c23754000 bfc196f7b3282330 3ffb86073e6eb716 3ff7c51cda033ce0 bfe0e9d784e7d438 3fec4b3f34ad7fb0 3fe77176c5f74160 bffe4c87de5c8e88 3ff9f7c8f919c38a 3fe127a71c8d3cd4 bffdc6cbb35d25e6 bff59cf02e2984ee
arg offset int 2
out float64 - : bfc63404ff6ebb90
case float64/3x4/-2
tol 0
in x float64 3,4 : 3fc9b18c23754000 bfc196f7b3282330 3ffb86073e6eb716 3ff7c51cda033ce0 bfe0e9d784e7d438 3fec4b3f34ad7fb0 3fe77176c5f74160 bffe4c87de5c8e88 3ff9f7c8f919c38a 3fe127a71c8d3cd4 bffdc6cbb35d25e6 bff59cf02e2984ee
arg offset int -2
out float64 - : 3ff9f7c8f919c38a
case float64/3x4/9
tol 0
in x float64 3,4 : 3fc9b18c23754000 bfc196f7b3282330 3ffb86073e6eb716 3ff7c51cda033ce0 bfe0e9d784e7d438 3fec4b3f34ad7fb0 3fe77176c5f74160 bffe4c87de5c8e88 3ff9f7c8f919c38a 3fe127a71c8d3cd4 bffdc6cbb35d25e6 bff59cf02e2984ee
arg offset int 9
out float64 - : 0000000000000000
case float64/3x4/-9
tol 0
in x float64 3,4 : 3fc9b18c23754000 bfc196f7b3282330 3ffb86073e6eb716 3ff7c51cda033ce0 bfe0e9d784e7d438 3fec4b3f34ad7fb0 3fe77176c5f74160 bffe4c87de5c8e88 3ff9f7c8f919c38a 3fe127a71c8d3cd4 bffdc6cbb35d25e6 bff59cf02e2984ee
arg offset int -9
out float64 - : 0000000000000000
case float64/4x3/0
tol 0
in x float64 4,3 : bf8b1828674acc00 bfeb2a75fdcd7ab8 bff12a0b86434848 bffa5758670139c4 3ffe1ffc3f6f962a 3ff2aaff9e259a60 3fabca051d71a140 bff2b639b82a64d8 3fdf7597510561f8 bffe1dfed0123c5c bf8a02ee552a9d00 3f9f6f47d7415d80
arg offset int 0
out float64 - : 4002e398e1712c88
case float64/4x3/1
tol 0
in x float64 4,3 : bf8b1828674acc00 bfeb2a75fdcd7ab8 bff12a0b86434848 bffa5758670139c4 3ffe1ffc3f6f962a 3ff2aaff9e259a60 3fabca051d71a140 bff2b639b82a64d8 3fdf7597510561f8 bffe1dfed0123c5c bf8a02ee552a9d00 3f9f6f47d7415d80
arg offset int 1
out float64 - : 3fd457127cfb7410
case float64/4x3/-1
tol 0
in x float64 4,3 : bf8b1828674acc00 bfeb2a75fdcd7ab8 bff12a0b86434848 bffa5758670139c4 3ffe1ffc3f6f962a 3ff2aaff9e259a60 3fabca051d71a140 bff2b639b82a64d8 3fdf7597510561f8 bffe1dfed0123c5c bf8a02ee552a9d00 3f9f6f47d7415d80
arg offset int -1
out float64 - : c00647ea7fe74c93
case float64/4x3/2
tol 0
in x float64 4,3 : bf8b1828674acc00 bfeb2a75fdcd7ab8 bff12a0b86434848 bffa5758670139c4 3ffe1ffc3f6f962a 3ff2aaff9e259a60 3fabca051d71a140 bff2b639b82a64d8 3fdf7597510561f8 bffe1dfed0123c5c bf8a02ee552a9d00 3f9f6f47d7415d80
arg offset int 2
out float64 - : bff12a0b86434848
case float64/4x3/-2
tol 0
in x float64 4,3 : bf8b1828674acc00 bfeb2a75fdcd7ab8 bff12a0b86434848 bffa5758670139c4 3ffe1ffc3f6f962a 3ff2aaff9e259a60 3fabca051d71a140 bff2b639b82a64d8 3fdf7597510561f8 bffe1dfed0123c5c bf8a02ee552a9d00 3f9f6f47d7415d80
arg offset int -2
out float64 - : 3fa549498826fa00
case float64/4x3/9
tol 0
in x float64 4,3 : bf8b1828674acc00 bfeb2a75fdcd7ab8 bff12a0b86434848 bffa5758670139c4 3ffe1ffc3f6f962a 3ff2aaff9e259a60 3fabca051d71a140 bff2b639b82a64d8 3fdf7597510561f8 bffe1dfed0123c5c bf8a02ee552a9d00 3f9f6f47d7415d80
arg offset int 9
out float64 - : 0000000000000000
case float64/4x3/-9
tol 0
in x float64 4,3 : bf8b1828674acc00 bfeb2a75fdcd7ab8 bff12a0b86434848 bffa5758670139c4 3ffe1ffc3f6f962a 3ff2aaff9e259a60 3fabca051d71a140 bff2b639b82a64d8 3fdf7597510561f8 bffe1dfed0123c5c bf8a02ee552a9d00 3f9f6f47d7415d80
arg offset int -9
out float64 - : 0000000000000000
case float64/4x4/0
tol 0
in x float64 4,4 : 3fff327106bb0730 3fcb0b8e74709820 3fd4626fa4317908 3fe26345350223ac bfe15409efd41e00 bff81318f4d5574e 3fe6b46f0d326058 3ff998d230dd66e8 3fef213fbb546ef0 3fbe7041f302c040 3ff781c9efe0b29e bfe23011c04edeac bfe08af54a8bacc4 3ffe6d5b3fef2cba 3fffad7c0c8f5310 bfe3a6864897aafc
arg offset int 0
out float64 - : 3ff4cddedd7a8d02
case float64/4x4/1
tol 0
in x float64 4,4 : 3fff327106bb0730 3fcb0b8e74709820 3fd4626fa4317908 3fe26345350223ac bfe15409efd41e00 bff81318f4d5574e 3fe6b46f0d326058 3ff998d230dd66e8 3fef213fbb546ef0 3fbe7041f302c040 3ff781c9efe0b29e bfe23011c04edeac bfe08af54a8bacc4 3ffe6d5b3fef2cba 3fffad7c0c8f5310 bfe3a6864897aafc
arg offset int 1
out float64 - : 3fd68e81d3ff4f68
case float64/4x4/-1
tol 0
in x float64 4,4 : 3fff327106bb0730 3fcb0b8e74709820 3fd4626fa4317908 3fe26345350223ac bfe15409efd41e00 bff81318f4d5574e 3fe6b46f0d326058 3ff998d230dd66e8 3fef213fbb546ef0 3fbe7041f302c040 3ff781c9efe0b29e bfe23011c04edeac bfe08af54a8bacc4 3ffe6d5b3fef2cba 3fffad7c0c8f5310 bfe3a6864897aafc
arg offset int -1
out float64 - : 3ff8ea7b33d57014
case float64/4x4/2
tol 0
in x float64 4,4 : 3fff327106bb0730 3fcb0b8e74709820 3fd4626fa4317908 3fe26345350223ac bfe15409efd41e00 bff81318f4d5574e 3fe6b46f0d326058 3ff998d230dd66e8 3fef213fbb546ef0 3fbe7041f302c040 3ff781c9efe0b29e bfe23011c04edeac bfe08af54a8bacc4 3ffe6d5b3fef2cba 3fffad7c0c8f5310 bfe3a6864897aafc
arg offset int 2
out float64 - : 3ffeb16e19e9c52a
case float64/4x4/-2
tol 0
in x float64 4,4 : 3fff327106bb0730 3fcb0b8e74709820 3fd4626fa4317908 3fe26345350223ac bfe15409efd41e00 bff81318f4d5574e 3fe6b46f0d326058 3ff998d230dd66e8 3fef213fbb546ef0 3fbe7041f302c040 3ff781c9efe0b29e bfe23011c04edeac bfe08af54a8bacc4 3ffe6d5b3fef2cba 3fffad7c0c8f5310 bfe3a6864897aafc
arg offset int -2
out float64 - : 4006fefd8eccb219
case float64/4x4/9
tol 0
in x float64 4,4 : 3fff327106bb0730 3fcb0b8e74709820 3fd4626fa4317908 3fe26345350223ac bfe15409efd41e00 bff81318f4d5574e 3fe6b46f0d326058 3ff998d230dd66e8 3fef213fbb546ef0 3fbe7041f302c040 3ff781c9efe0b29e bfe23011c04edeac bfe08af54a8bacc4 3ffe6d5b3fef2cba 3fffad7c0c8f5310 bfe3a6864897aafc
arg offset int 9
out float64 - : 0000000000000000
case float64/4x4/-9
tol 0
in x float64 4,4 : 3fff327106bb0730 3fcb0b8e74709820 3fd4626fa4317908 3fe26345350223ac bfe15409efd41e00 bff81318f4d5574e 3fe6b46f0d326058 3ff998d230dd66e8 3fef213fbb546ef0 3fbe7041f302c040 3ff781c9efe0b29e bfe23011c04edeac bfe08af54a8bacc4 3ffe6d5b3fef2cba 3fffad7c0c8f5310 bfe3a6864897aafc
arg offset int -9
out float64 - : 0000000000000000
case float64/1x5/0
tol 0
in x float64 1,5 : 3ff120be88bf6062 bff73666a526309e 3fdc0fb3067b7008 bfdabf93f0a9ace0 3fe05332b49bfcc4
arg offset int 0
out float64 - : 3ff120be88bf6062
case float64/1x5/1
tol 0
in x float64 1,5 : 3ff120be88bf6062 bff73666a526309e 3fdc0fb3067b7008 bfdabf93f0a9ace0 3fe05332b49bfcc4
arg offset int 1
out float64 - : bff73666a526309e
case float64/1x5/-1
tol 0
in x float64 1,5 : 3ff120be88bf6062 bff73666a526309e 3fdc0fb3067b7008 bfdabf93f0a9ace0 3fe05332b49bfcc4
arg offset int -1
out float64 - : 0000000000000000
case float64/1x5/2
tol 0
in x float64 1,5 : 3ff120be88bf6062 bff73666a526309e 3fdc0fb3067b7008 bfdabf93f0a9ace0 3fe05332b49bfcc4
arg offset int 2
out float64 - : 3fdc0fb3067b7008
case float64/1x5/-2
tol 0
in x float64 1,5 : 3ff120be88bf6062 bff73666a526309e 3fdc0fb3067b7008 bfdabf93f0a9ace0 3fe05332b49bfcc4
arg offset int -2
out float64 - : 0000000000000000
case float64/1x5/9
tol 0
in x float64 1,5 : 3ff120be88bf6062 bff73666a526309e 3fdc0fb3067b7008 bfdabf93f0a9ace0 3fe05332b49bfcc4
arg offset int 9
out float64 - : 0000000000000000
case float64/1x5/-9
tol 0
in x float64 1,5 : 3ff120be88bf6062 bff73666a526309e 3fdc0fb3067b7008 bfdabf93f0a9ace0 3fe05332b49bfcc4
arg offset int -9
out float64 - : 0000000000000000
case float64/5x1/0
tol 0
in x float64 5,1 : bffe2ab503392dee bfe3c33fc6cdd2f4 bffb46e4718bd260 bfe873e7116a7b98 bfb8bb01b5033aa0
arg offset int 0
out float64 - : bffe2ab503392dee
case float64/5x1/1
tol 0
in x float64 5,1 : bffe2ab503392dee bfe3c33fc6cdd2f4 bffb46e4718bd260 bfe873e7116a7b98 bfb8bb01b5033aa0
arg offset int 1
out float64 - : 0000000000000000
case float64/5x1/-1
tol 0
in x float64 5,1 : bffe2ab503392dee bfe3c33fc6cdd2f4 bffb46e4718bd260 bfe873e7116a7b98 bfb8bb01b5033aa0
arg offset int -1
out float64 - : bfe3c33fc6cdd2f4
case float64/5x1/2
tol 0
in x float64 5,1 : bffe2ab503392dee bfe3c33fc6cdd2f4 bffb46e4718bd260 bfe873e7116a7b98 bfb8bb01b5033aa0
arg offset int 2
out float64 - : 0000000000000000
case float64/5x1/-2
tol 0
in x float64 5,1 : bffe2ab503392dee bfe3c33fc6cdd2f4 bffb46e4718bd260 bfe873e7116a7b98 bfb8bb01b5033aa0
arg offset int -2
out float64 - : bffb46e4718bd260
case float64/5x1/9
tol 0
in x float64 5,1 : bffe2ab503392dee bfe3c33fc6cdd2f4 bffb46e4718bd260 bfe873e7116a7b98 bfb8bb01b5033aa0
arg offset int 9
out float64 - : 0000000000000000
case float64/5x1/-9
tol 0
in x float64 5,1 : bffe2ab503392dee bfe3c33fc6cdd2f4 bffb46e4718bd260 bfe873e7116a7b98 bfb8bb01b5033aa0
arg offset int -9
out float64 - : 0000000000000000
case float64/0x3/0
tol 0
in x float64 0,3 :
arg offset int 0
out float64 - : 0000000000000000
case float64/0x3/1
tol 0
in x float64 0,3 :
arg offset int 1
out float64 - : 0000000000000000
case float64/0x3/-1
tol 0
in x float64 0,3 :
arg offset int -1
out float64 - : 0000000000000000
case float64/0x3/2
tol 0
in x float64 0,3 :
arg offset int 2
out float64 - : 0000000000000000
case float64/0x3/-2
tol 0
in x float64 0,3 :
arg offset int -2
out float64 - : 0000000000000000
case float64/0x3/9
tol 0
in x float64 0,3 :
arg offset int 9
out float64 - : 0000000000000000
case float64/0x3/-9
tol 0
in x float64 0,3 :
arg offset int -9
out float64 - : 0000000000000000
case float64/3x0/0
tol 0
in x float64 3,0 :
arg offset int 0
out float64 - : 0000000000000000
case float64/3x0/1
tol 0
in x float64 3,0 :
arg offset int 1
out float64 - : 0000000000000000
case float64/3x0/-1
tol 0
in x float64 3,0 :
arg offset int -1
out float64 - : 0000000000000000
case float64/3x0/2
tol 0
in x float64 3,0 :
arg offset int 2
out float64 - : 0000000000000000
case float64/3x0/-2
tol 0
in x float64 3,0 :
arg offset int -2
out float64 - : 0000000000000000
case float64/3x0/9
tol 0
in x float64 3,0 :
arg offset int 9
out float64 - : 0000000000000000
case float64/3x0/-9
tol 0
in x float64 3,0 :
arg offset int -9
out float64 - : 0000000000000000
case float64/2x3x4/0
tol 0
in x float64 2,3,4 : bff5765d8d4c0608 3ffcb0f2ee5e250e 3ffabf21ad07b8de bfdb4d15d7c491a8 3ffc62dc7bc7329a 3ff7adda58332888 bfe49c8236e3b598 3fc4da77d8a1cfd0 bff112353b4db71a 3ff90551d5e2bd70 3fe1a9dc09410df0 bfdb9a6bb80b48e0 3ff76ee46bb03d10 bfd4c38168256c40 3fe53da0f170204c 3ff4eb2e1eb8df8a 3fb1a37d2ba7e3a0 bfe78f5a8515567c 3ffa1f2a736e2db2 bfdfbbbc58703ac8 bfaf0807d65a5ac0 3ff12ab56cf96990 3ffb42460b6090c6 bff0e4e1d9393664
arg offset int 0
out float64 2 : 3fe618d59f0f52f0 400374be9a43114c
case float64/2x3x4/1
tol 0
in x float64 2,3,4 : bff5765d8d4c0608 3ffcb0f2ee5e250e 3ffabf21ad07b8de bfdb4d15d7c491a8 3ffc62dc7bc7329a 3ff7adda58332888 bfe49c8236e3b598 3fc4da77d8a1cfd0 bff112353b4db71a 3ff90551d5e2bd70 3fe1a9dc09410df0 bfdb9a6bb80b48e0 3ff76ee46bb03d10 bfd4c38168256c40 3fe53da0f170204c 3ff4eb2e1eb8df8a 3fb1a37d2ba7e3a0 bfe78f5a8515567c 3ffa1f2a736e2db2 bfdfbbbc58703ac8 bfaf0807d65a5ac0 3ff12ab56cf96990 3ffb42460b6090c6 bff0e4e1d9393664
arg offset int 1
out float64 2 : 3fe6f82dc9d2f014 3fd025a100ae70f8
case float64/2x3x4/-1
tol 0
in x float64 2,3,4 : bff5765d8d4c0608 3ffcb0f2ee5e250e 3ffabf21ad07b8de bfdb4d15d7c491a8 3ffc62dc7bc7329a 3ff7adda58332888 bfe49c8236e3b598 3fc4da77d8a1cfd0 bff112353b4db71a 3ff90551d5e2bd70 3fe1a9dc09410df0 bfdb9a6bb80b48e0 3ff76ee46bb03d10 bfd4c38168256c40 3fe53da0f170204c 3ff4eb2e1eb8df8a 3fb1a37d2ba7e3a0 bfe78f5a8515567c 3ffa1f2a736e2db2 bfdfbbbc58703ac8 bfaf0807d65a5ac0 3ff12ab56cf96990 3ffb42460b6090c6 bff0e4e1d9393664
arg offset int -1
out float64 2 : 400ab41728d4f805 3ff244ed3fb3e7ca
case float64/2x3x4/2
tol 0
in x float64 2,3,4 : bff5765d8d4c0608 3ffcb0f2ee5e250e 3ffabf21ad07b8de bfdb4d15d7c491a8 3ffc62dc7bc7329a 3ff7adda58332888 bfe49c8236e3b598 3fc4da77d8a1cfd0 bff112353b4db71a 3ff90551d5e2bd70 3fe1a9dc09410df0 bfdb9a6bb80b48e0 3ff76ee46bb03d10 bfd4c38168256c40 3fe53da0f170204c 3ff4eb2e1eb8df8a 3fb1a37d2ba7e3a0 bfe78f5a8515567c 3ffa1f2a736e2db2 bfdfbbbc58703ac8 bfaf0807d65a5ac0 3ff12ab56cf96990 3ffb42460b6090c6 bff0e4e1d9393664
arg offset int 2
out float64 2 : 3ffd5a70a81bf2d8 3fc57f0b14e00ba0
case float64/2x3x4/-2
tol 0
in x float64 2,3,4 : bff5765d8d4c0608 3ffcb0f2ee5e250e 3ffabf21ad07b8de bfdb4d15d7c491a8 3ffc62dc7bc7329a 3ff7adda58332888 bfe49c8236e3b598 3fc4da77d8a1cfd0 bff112353b4db71a 3ff90551d5e2bd70 3fe1a9dc09410df0 bfdb9a6bb80b48e0 3ff76ee46bb03d10 bfd4c38168256c40 3fe53da0f170204c 3ff4eb2e1eb8df8a 3fb1a37d2ba7e3a0 bfe78f5a8515567c 3ffa1f2a736e2db2 bfdfbbbc58703ac8 bfaf0807d65a5ac0 3ff12ab56cf96990 3ffb42460b6090c6 bff0e4e1d9393664
arg offset int -2
out float64 2 : bff112353b4db71a bfaf0807d65a5ac0
case float64/2x3x4/9
tol 0
in x float64 2,3,4 : bff5765d8d4c0608 3ffcb0f2ee5e250e 3ffabf21ad07b8de bfdb4d15d7c491a8 3ffc62dc7bc7329a 3ff7adda58332888 bfe49c8236e3b598 3fc4da77d8a1cfd0 bff112353b4db71a 3ff90551d5e2bd70 3fe1a9dc09410df0 bfdb9a6bb80b48e0 3ff76ee46bb03d10 bfd4c38168256c40 3fe53da0f170204c 3ff4eb2e1eb8df8a 3fb1a37d2ba7e3a0 bfe78f5a8515567c 3ffa1f2a736e2db2 bfdfbbbc58703ac8 bfaf0807d65a5ac0 3ff12ab56cf96990 3ffb42460b6090c6 bff0e4e1d9393664
arg offset int 9
out float64 2 : 0000000000000000 0000000000000000
case float64/2x3x4/-9
tol 0
in x float64 2,3,4 : bff5765d8d4c0608 3ffcb0f2ee5e250e 3ffabf21ad07b8de bfdb4d15d7c491a8 3ffc62dc7bc7329a 3ff7adda58332888 bfe49c8236e3b598 3fc4da77d8a1cfd0 bff112353b4db71a 3ff90551d5e2bd70 3fe1a9dc09410df0 bfdb9a6bb80b48e0 3ff76ee46bb03d10 bfd4c38168256c40 3fe53da0f170204c 3ff4eb2e1eb8df8a 3fb1a37d2ba7e3a0 bfe78f5a8515567c 3ffa1f2a736e2db2 bfdfbbbc58703ac8 bfaf0807d65a5ac0 3ff12ab56cf96990 3ffb42460b6090c6 bff0e4e1d9393664
arg offset int -9
out float64 2 : 0000000000000000 0000000000000000
case float64/2x2x3x3/0
tol 0
in x float64 2,2,3,3 : bfe445ddd98c4eac bfd1f847fdda5e30 bff2a19016d2d6ac 3ff9a11271e14316 bfaf49a1e595dcc0 bff896c41fd40bcc 3ff8b2342fa5f916 bfea37e582c1ae9c 3fedac0f7c75f3a4 3fff4532b060ba14 3ffa2d595f0d6e24 bff0e21ae7c08e3c 3fd541997fe59750 3ffca318243332dc bfe4f1c96915bdb0 bffccde241eef90a 3fff35b1a5c0e9fc bff7b69b6d4cd75e 3ffae0a59fbc270e 3fdbeb8d0ec4cad8 bff6b013bee39e86 3ff388d9e5de748e bfa9c0e0eee82040 bfe935803946a654 bffb4c58e08c1002 3ff976d4f6f53fd4 bff231f0aedee2d6 bffeb9901edb90ee 3fec278b3ea01ec8 3ff48577b42b5986 bff3dd8215a9091e bfc232daa8b33c50 3fdc48376e921a08 3ff620034cdd99ea 3ff7f1b37ccd4ba0 3ffec38c697a674a
arg offset int 0
out float64 2,2 : 3fcdc65e12411cb0 400218d7b3a38ac9 3fdf82b7a5980cd8 bfc1e2f853bc8970
case float64/2x2x3x3/1
tol 0
in x float64 2,2,3,3 : bfe445ddd98c4eac bfd1f847fdda5e30 bff2a19016d2d6ac 3ff9a11271e14316 bfaf49a1e595dcc0 bff896c41fd40bcc 3ff8b2342fa5f916 bfea37e582c1ae9c 3fedac0f7c75f3a4 3fff4532b060ba14 3ffa2d595f0d6e24 bff0e21ae7c08e3c 3fd541997fe59750 3ffca318243332dc bfe4f1c96915bdb0 bffccde241eef90a 3fff35b1a5c0e9fc bff7b69b6d4cd75e 3ffae0a59fbc270e 3fdbeb8d0ec4cad8 bff6b013bee39e86 3ff388d9e5de748e bfa9c0e0eee82040 bfe935803946a654 bffb4c58e08c1002 3ff976d4f6f53fd4 bff231f0aedee2d6 bffeb9901edb90ee 3fec278b3ea01ec8 3ff48577b42b5986 bff3dd8215a9091e bfc232daa8b33c50 3fdc48376e921a08 3ff620034cdd99ea 3ff7f1b37ccd4ba0 3ffec38c697a674a
arg offset int 1
out float64 2,2 : bffd14d61f4aa358 3fef68e955051e98 bfd67f7363c881d0 3ff525d37af495e6
case float64/2x2x3x3/-1
tol 0
in x float64 2,2,3,3 : bfe445ddd98c4eac bfd1f847fdda5e30 bff2a19016d2d6ac 3ff9a11271e14316 bfaf49a1e595dcc0 bff896c41fd40bcc 3ff8b2342fa5f916 bfea37e582c1ae9c 3fedac0f7c75f3a4 3fff4532b060ba14 3ffa2d595f0d6e24 bff0e21ae7c08e3c 3fd541997fe59750 3ffca318243332dc bfe4f1c96915bdb0 bffccde241eef90a 3fff35b1a5c0e9fc bff7b69b6d4cd75e 3ffae0a59fbc270e 3fdbeb8d0ec4cad8 bff6b013bee39e86 3ff388d9e5de748e bfa9c0e0eee82040 bfe935803946a654 bffb4c58e08c1002 3ff976d4f6f53fd4 bff231f0aedee2d6 bffeb9901edb90ee 3fec278b3ea01ec8 3ff48577b42b5986 bff3dd8215a9091e bfc232daa8b33c50 3fdc48376e921a08 3ff620034cdd99ea 3ff7f1b37ccd4ba0 3ffec38c697a674a
arg offset int -1
out float64 2,2 : 3fe90a3f6100d790 4002430c02dd27e8 40067fd76e69da31 3fd050c59c910a08
case float64/2x2x3x3/2
tol 0
in x float64 2,2,3,3 : bfe445ddd98c4eac bfd1f847fdda5e30 bff2a19016d2d6ac 3ff9a11271e14316 bfaf49a1e595dcc0 bff896c41fd40bcc 3ff8b2342fa5f916 bfea37e582c1ae9c 3fedac0f7c75f3a4 3fff4532b060ba14 3ffa2d595f0d6e24 bff0e21ae7c08e3c 3fd541997fe59750 3ffca318243332dc bfe4f1c96915bdb0 bffccde241eef90a 3fff35b1a5c0e9fc bff7b69b6d4cd75e 3ffae0a59fbc270e 3fdbeb8d0ec4cad8 bff6b013bee39e86 3ff388d9e5de748e bfa9c0e0eee82040 bfe935803946a654 bffb4c58e08c1002 3ff976d4f6f53fd4 bff231f0aedee2d6 bffeb9901edb90ee 3fec278b3ea01ec8 3ff48577b42b5986 bff3dd8215a9091e bfc232daa8b33c50 3fdc48376e921a08 3ff620034cdd99ea 3ff7f1b37ccd4ba0 3ffec38c697a674a
arg offset int 2
out float64 2,2 : bff2a19016d2d6ac bff0e21ae7c08e3c bff6b013bee39e86 3ff48577b42b5986
case float64/2x2x3x3/-2
tol 0
in x float64 2,2,3,3 : bfe445ddd98c4eac bfd1f847fdda5e30 bff2a19016d2d6ac 3ff9a11271e14316 bfaf49a1e595dcc0 bff896c41fd40bcc 3ff8b2342fa5f916 bfea37e582c1ae9c 3fedac0f7c75f3a4 3fff4532b060ba14 3ffa2d595f0d6e24 bff0e21ae7c08e3c 3fd541997fe59750 3ffca318243332dc bfe4f1c96915bdb0 bffccde241eef90a 3fff35b1a5c0e9fc bff7b69b6d4cd75e 3ffae0a59fbc270e 3fdbeb8d0ec4cad8 bff6b013bee39e86 3ff388d9e5de748e bfa9c0e0eee82040 bfe935803946a654 bffb4c58e08c1002 3ff976d4f6f53fd4 bff231f0aedee2d6 bffeb9901edb90ee 3fec278b3ea01ec8 3ff48577b42b5986 bff3dd8215a9091e bfc232daa8b33c50 3fdc48376e921a08 3ff620034cdd99ea 3ff7f1b37ccd4ba0 3ffec38c697a674a
arg offset int -2
out float64 2,2 : 3ff8b2342fa5f916 bffccde241eef90a bffb4c58e08c1002 3ff620034cdd99ea
case float64/2x2x3x3/9
tol 0
in x float64 2,2,3,3 : bfe445ddd98c4eac bfd1f847fdda5e30 bff2a19016d2d6ac 3ff9a11271e14316 bfaf49a1e595dcc0 bff896c41fd40bcc 3ff8b2342fa5f916 bfea37e582c1ae9c 3fedac0f7c75f3a4 3fff4532b060ba14 3ffa2d595f0d6e24 bff0e21ae7c08e3c 3fd541997fe59750 3ffca318243332dc bfe4f1c96915bdb0 bffccde241eef90a 3fff35b1a5c0e9fc bff7b69b6d4cd75e 3ffae0a59fbc270e 3fdbeb8d0ec4cad8 bff6b013bee39e86 3ff388d9e5de748e bfa9c0e0eee82040 bfe935803946a654 bffb4c58e08c1002 3ff976d4f6f53fd4 bff231f0aedee2d6 bffeb9901edb90ee 3fec278b3ea01ec8 3ff48577b42b5986 bff3dd8215a9091e bfc232daa8b33c50 3fdc48376e921a08 3ff620034cdd99ea 3ff7f1b37ccd4ba0 3ffec38c697a674a
arg offset int 9
out float64 2,2 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000
case float64/2x2x3x3/-9
tol 0
in x float64 2,2,3,3 : bfe445ddd98c4eac bfd1f847fdda5e30 bff2a19016d2d6ac 3ff9a11271e14316 bfaf49a1e595dcc0 bff896c41fd40bcc 3ff8b2342fa5f916 bfea37e582c1ae9c 3fedac0f7c75f3a4 3fff4532b060ba14 3ffa2d595f0d6e24 bff0e21ae7c08e3c 3fd541997fe59750 3ffca318243332dc bfe4f1c96915bdb0 bffccde241eef90a 3fff35b1a5c0e9fc bff7b69b6d4cd75e 3ffae0a59fbc270e 3fdbeb8d0ec4cad8 bff6b013bee39e86 3ff388d9e5de748e bfa9c0e0eee82040 bfe935803946a654 bffb4c58e08c1002 3ff976d4f6f53fd4 bff231f0aedee2d6 bffeb9901edb90ee 3fec278b3ea01ec8 3ff48577b42b5986 bff3dd8215a9091e bfc232daa8b33c50 3fdc48376e921a08 3ff620034cdd99ea 3ff7f1b37ccd4ba0 3ffec38c697a674a
arg offset int -9
out float64 2,2 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000
case float64/0x2x2/0
tol 0
in x float64 0,2,2 :
arg offset int 0
out float64 0 :
case float64/0x2x2/1
tol 0
in x float64 0,2,2 :
arg offset int 1
out float64 0 :
case float64/0x2x2/-1
tol 0
in x float64 0,2,2 :
arg offset int -1
out float64 0 :
case float64/0x2x2/2
tol 0
in x float64 0,2,2 :
arg offset int 2
out float64 0 :
case float64/0x2x2/-2
tol 0
in x float64 0,2,2 :
arg offset int -2
out float64 0 :
case float64/0x2x2/9
tol 0
in x float64 0,2,2 :
arg offset int 9
out float64 0 :
case float64/0x2x2/-9
tol 0
in x float64 0,2,2 :
arg offset int -9
out float64 0 :
case float64/4x3x5-whole/0
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str whole
arg offset int 0
out float64 4 : bff55596e6c9b284 bffd059fb3771c98 c010b5f3ccfcf099 3ff31954f5960fbc
case float64/4x3x5-whole/1
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str whole
arg offset int 1
out float64 4 : bfc232c262fe1ec0 bfe0b2dc4c342624 bfeea9ac86c1d5a0 3ffa5e7741acffe4
case float64/4x3x5-whole/-2
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str whole
arg offset int -2
out float64 4 : 3feaa2fb960aabf8 bff2197287097e94 3ffbaa1a4cba5354 3faebc6c56ad5f80
case float64/4x3x5-reversed/0
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str reversed
arg offset int 0
out float64 4 : 3ff31954f5960fbc c010b5f3ccfcf099 bffd059fb3771c98 bff55596e6c9b284
case float64/4x3x5-reversed/1
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str reversed
arg offset int 1
out float64 4 : 3ffa5e7741acffe4 bfeea9ac86c1d5a0 bfe0b2dc4c342624 bfc232c262fe1ec0
case float64/4x3x5-reversed/-2
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str reversed
arg offset int -2
out float64 4 : 3faebc6c56ad5f80 3ffbaa1a4cba5354 bff2197287097e94 3feaa2fb960aabf8
case float64/4x3x5-every-second/0
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str every-second
arg offset int 0
out float64 2 : bff55596e6c9b284 c010b5f3ccfcf099
case float64/4x3x5-every-second/1
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str every-second
arg offset int 1
out float64 2 : bfc232c262fe1ec0 bfeea9ac86c1d5a0
case float64/4x3x5-every-second/-2
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str every-second
arg offset int -2
out float64 2 : 3feaa2fb960aabf8 3ffbaa1a4cba5354
case float64/4x3x5-transposed/0
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str transposed
arg offset int 0
out float64 5 : 3ff41401da608c34 bfec99c9d06fe1e8 bff8b993cb8767f0 bfedc3dd9bd28e54 c001999a3156d603
case float64/4x3x5-transposed/1
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str transposed
arg offset int 1
out float64 5 : 3fc65f05f3ee7070 3f9d31e8a13b9880 3fe40be4f65c59ec bfe4d0c1ccfa7458 bfe5807d9d8332c4
case float64/4x3x5-transposed/-2
tol 0
in x float64 4,3,5 : 3fd0283c8ede6560 bff2e5669a43abf6 3ff3f99669c60dea 3ff0ce62b25366f0 3fdea1f970ab2aa0 bffa45a506874ade 3fd8f413bcc44c98 3fd1b175780dcca8 3ff0d48a29956ba2 bffae12cde498bbe 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346 bff5f11bdd72afbc 3fcf3e3784ff0a40 3fec35514952d804 bfc93612aa238670 bfd63f8733a9cfb0 bfe7404f2c22c0f0 3fca1ac91d6eab10 bff33d9297ecf5d0 bfef5f566774b8b4 bfee3ae3df71dc38 bff2197287097e94 3f8a5af46d940500 bfe4afb9f364847c 3fdbf17604cc05d8 bfddea6f8f11b860 bffbf858c0be88c8 3ff597c11b1a4392 3ffbdf3ba033c550 bffe92006f173b08 3fe4977100e502a4 3ff7c719393b12ce bfead3bdaba97324 bff4ebf111f8dca2 3ff2f10c0dbc2d04 3fd504ad6d799c38 3ffbaa1a4cba5354 3fb55288e5de5a00 bff975979d60800a bff000a64c8251c0 bffbbe40cf1f8892 3ffaf0a4ffcb33e6 3ffc820a91640108 bfe577025b03632c 3fb57ce308c91960 3fdf33b7c1859020 bfe13b61b51852e0 bff8ae8af2b2c1c0 3ff80f174f3df53e 3ffad3687bc65962 3ff4271c5b9d2598 3faebc6c56ad5f80 3fe3edbf0f738d58 3ff0d73ae87d9d96 bffa32aa9ef4f662 bfe4e310ba6b1908
arg view str transposed
arg offset int -2
out float64 5 : 3feaa2fb960aabf8 bfd10ea6c628eb38 bfff9caaf9b25f02 3fe86561dfc0e9e8 bff2dde450a03346
case int8/40x40
tol 0
in x int8 40,40 : 127 -128 82 41 -31 61 11 -37 61 20 43 74 -67 -55 84 94 3 40 -10 92 34 88 -12 95 -74 -34 30 -2 -82 -50 -10 -62 91 52 90 -74 -83 12 -89 86 2 -68 62 -52 -96 -54 47 42 83 -93 -50 97 -27 -27 -50 81 -49 12 67 28 71 9 56 -34 -18 28 -69 14 -73 93 27 56 100 -98 -13 53 -34 97 13 70 49 -43 9 -82 -88 -16 -60 55 -23 -58 -78 73 -24 73 -94 32 7 -62 -59 -47 -1 51 -2 61 27 -8 88 77 45 -65 -85 18 61 31 -74 -63 74 -80 -20 74 -4 -59 -95 28 78 -1 -93 23 -78 51 2 -52 34 -47 -19 95 -77 89 -7 45 -43 -42 -12 18 8 70 95 -45 56 99 80 73 -64 80 -28 -8 -24 66 16 46 -97 -15 97 91 -90 -84 -88 2 -86 -23 -72 31 -53 -77 -6 43 19 -89 21 -23 -43 -78 13 95 2 92 3 55 28 87 7 -17 -69 -19 -85 55 4 26 -42 11 -14 52 -27 57 90 -60 32 -13 -35 81 -10 -90 -81 -24 -50 49 -57 -34 -71 90 81 -82 50 82 23 85 53 -27 66 75 -55 -21 22 94 -14 -14 66 -85 -51 -70 -80 85 35 11 -32 -8 60 13 95 51 57 -70 54 11 -1 -46 -35 7 51 -28 95 48 34 12 -52 -15 -31 -98 -72 -25 -76 21 -51 92 -3 51 23 -35 -58 68 -43 12 94 -28 -94 9 92 49 -51 -11 1 69 -37 -99 -81 -3 45 -51 58 -98 -46 81 -27 29 -29 -30 19 59 45 -18 -58 30 -78 -82 47 -43 -19 100 17 38 37 -31 -31 -83 -10 45 11 -85 73 -57 20 -99 51 -84 -8 89 3 53 -9 -54 44 55 32 -26 7 83 85 -29 -27 51 43 -57 82 -43 42 42 12 56 -79 -85 -3 -13 -36 3 -64 -56 -100 99 62 31 53 84 59 -8 47 9 -47 49 -89 72 -10 30 -85 74 52 94 8 89 72 -69 72 -57 -49 -53 37 20 -91 -48 10 -70 64 89 69 -24 30 -92 28 22 24 2 -31 53 72 71 52 -7 62 -54 53 -48 56 5 28 29 100 -95 69 -36 1 -85 -5 20 -39 -36 -74 95 -97 6 88 -29 66 36 -93 -31 83 88 -38 60 -73 33 60 79 3 77 63 -52 -68 33 41 -31 -2 -94 68 85 -34 -85 42 95 -100 71 42 -41 -48 -43 -3 80 -40 16 28 -68 -59 50 -83 -44 29 -8 -38 11 -65 8 5 -3 56 -15 34 -43 79 15 -10 34 10 96 -75 17 -78 92 -62 50 -18 33 -62 -82 72 -100 -73 -46 -22 -95 53 -12 -1 -41 -20 36 83 0 27 50 -20 82 -54 96 -9 -98 -65 -92 -82 -4 62 -46 39 -98 -25 43 68 53 -2 11 59 91 -19 85 -20 100 67 99 -8 65 63 -80 -25 32 -27 81 35 75 -92 -36 -2 -15 77 -48 84 -7 74 -95 -30 43 63 -66 -17 -58 82 -61 26 -68 46 -91 -75 23 -81 -32 -64 42 -62 70 -33 -72 37 -69 22 58 34 -71 -67 -70 -94 98 -55 -49 51 64 -38 -42 -42 19 -80 -44 -38 -36 -83 93 93 74 -51 -80 10 -24 67 35 -89 14 97 -13 -82 -88 30 19 -78 76 87 -40 -2 -43 53 -83 -88 -66 -6 -1 -22 -87 82 55 76 -58 -92 -77 71 23 84 58 -36 -64 78 -38 -57 29 -96 -17 16 -56 -79 67 55 -72 -41 -44 17 -69 74 93 -85 76 -73 68 39 -72 -93 27 -25 -59 -63 -64 -42 64 -86 88 -35 1 7 14 95 -27 5 -3 79 21 70 -56 17 99 3 42 55 -65 -9 40 -87 -22 69 19 83 -82 78 -99 40 -10 -51 43 -32 5 63 -71 -78 -99 -2 88 98 74 76 69 97 45 26 30 83 -7 13 84 -68 -39 -11 9 -31 42 -45 96 -3 -43 -23 -59 25 27 -73 72 91 -10 -14 -55 55 51 -77 -79 -35 53 -35 -48 51 -19 65 -46 32 44 -44 87 -81 -28 -42 56 -6 -50 -51 21 92 -99 -86 -37 28 39 -59 -58 -82 37 -88 48 -17 15 5 70 -75 22 87 -92 -17 -82 -31 -23 80 95 -33 -27 -45 13 94 49 24 24 -5 -83 -92 -55 -40 -33 -40 36 22 -75 6 -61 46 -59 58 50 -38 43 -81 -59 65 28 56 -73 -18 49 1 -92 -43 33 -98 -48 -74 -22 97 7 16 -19 66 5 -45 -37 -92 84 -41 -92 -38 -18 -87 36 35 58 -92 31 -37 24 72 95 6 40 -78 73 43 -29 -36 -37 -15 87 19 20 22 -66 -76 74 -3 99 27 -96 57 58 8 -42 -14 -94 -71 -73 21 6 -63 -55 71 55 96 53 -43 31 13 -72 97 -89 52 -67 -47 73 91 85 40 62 -29 64 -4 -18 -14 46 -89 -98 65 -60 9 27 73 48 0 -15 -67 -16 72 -82 -95 37 57 9 41 -8 -44 -7 -10 39 -1 -87 18 10 76 22 -17 -78 -85 -11 61 15 -75 95 -24 90 68 23 9 -54 1 20 -89 96 -72 86 -84 17 79 -86 -70 51 -29 74 23 26 72 -100 65 69 -84 -37 17 14 75 -73 -36 7 -72 -25 26 11 -61 -82 42 15 37 5 -18 -95 99 2 -37 -62 95 36 29 89 36 57 -42 84 37 78 -73 63 -73 -26 -8 40 -12 -32 80 65 -75 -72 4 30 98 58 -91 -92 73 94 -80 5 -79 -10 26 -14 -31 -76 -24 -84 97 -79 95 -26 18 58 -34 -8 16 -92 98 -1 -31 3 88 94 9 40 -30 -80 -93 -33 45 79 31 -87 -38 2 -46 -80 21 89 -85 71 -9 -100 5 -24 34 61 9 97 -63 5 -62 -15 -40 -16 -36 -91 33 -8 -51 -10 -46 -69 -29 4 100 -59 -3 69 -38 50 -50 -14 79 68 81 -18 32 -74 84 26 49 84 -92 -77 92 30 81 -56 -65 73 -65 -5 30 -33 -60 35 73 -12 -58 -75 -3 -92 85 98 -29 35 -83 -98 23 -38 -10 67 -8 25 21 44 -67 8 -32 54 -16 -65 32 64 -54 16 -91 92 -23 96 56 -84 -76 -86 -69 4 -86 -72 -67 41 11 1 -5 -22 17 -56 56 45 0 -29 6 -80 -6 95 -24 52 -22 -32 10 -22 61 40 -85 -68 98 29 -42 -13 93 35 21 78 -60 66 -41 -74 -43 33 27 -21 20 92 10 -97 -94 -53 3 88 -19 49 -46 48 -49 -89 72 -52 19 -14 37 45 -90 32 18 58 -50 -14 85 13 9 -6 50 -69 4 97 -44 78 -81 98 63 -34 37 -65 8 -52 -11 -60 -75 45 11 -26 -87 36 -85 -62 -82 78 22 -15 -59 73 -11 -99 -48 13 -15 -55 41 52 31 5 -63 -16 -74 0 -47 79 -82 -58 -75 -22 17 -82 -60 35 -85 24 -80 -1 35 -91 28 -64 41 28 92 -29 -100 -52 -30 24 0 29 -61 -28 -34 99 22 -50 -80 15 22 -60 10 -6 91 45 -28 84 -18 -91 17 27 41 28 41 56 -79 -52 -24 87 28 69 10 -70 47 -35 -80 -83 -2 73 92 31 88 -41 -23 -49 84 12 -91 -79 -71 -98 53 9 -45 -78 87 -1 91 94 -44 -59 -16 82 51 -52 89 -66 79 70 20 92 -7 27 84 -90 80 -54 91 32 79 -23 -39 -63 -64 64 48 58 -61 -16 -74 -88 96 -2 -30 77 97 -33 75 -44 -86 18 -63 -24 -69 -1 -12 -85 -13 -47 -71 -2 -32 -56 79 -70 75 -84 98 43 66 50 -4 41 65 -66 -39 48 -8 -84 52 -75 -33 53 -83 91 -18 -41 39 -83 67 -24 10 -85 -97 -91 69 68 40 -71 -68 -47 10 30 89 78 45 69 -100 70 -27 94 23 98 -31 87 -38 -56 53 74 -36 40 65 -71 -48 37 100 58 92 50 5 20 17 67 -20 -10 -51 72 23 -23 96 68 23 -34 -44 68 -52 92 73 34 80 59 71 -96 7 -85 100 43 -43 43 3 -47 46 97 11 59 63 36 95 -70 15 53 -69 -92 98 -60 83 87 97 23 75 90 -9 -89 -2 33 84 19 67 56 -63 64 27 35 63 -55 46 -79 -92 12 32 -2 -56 54 94 42
out int64 - : -49
case int8/40x40-as-int8
tol 0
in x int8 40,40 : 127 -128 82 41 -31 61 11 -37 61 20 43 74 -67 -55 84 94 3 40 -10 92 34 88 -12 95 -74 -34 30 -2 -82 -50 -10 -62 91 52 90 -74 -83 12 -89 86 2 -68 62 -52 -96 -54 47 42 83 -93 -50 97 -27 -27 -50 81 -49 12 67 28 71 9 56 -34 -18 28 -69 14 -73 93 27 56 100 -98 -13 53 -34 97 13 70 49 -43 9 -82 -88 -16 -60 55 -23 -58 -78 73 -24 73 -94 32 7 -62 -59 -47 -1 51 -2 61 27 -8 88 77 45 -65 -85 18 61 31 -74 -63 74 -80 -20 74 -4 -59 -95 28 78 -1 -93 23 -78 51 2 -52 34 -47 -19 95 -77 89 -7 45 -43 -42 -12 18 8 70 95 -45 56 99 80 73 -64 80 -28 -8 -24 66 16 46 -97 -15 97 91 -90 -84 -88 2 -86 -23 -72 31 -53 -77 -6 43 19 -89 21 -23 -43 -78 13 95 2 92 3 55 28 87 7 -17 -69 -19 -85 55 4 26 -42 11 -14 52 -27 57 90 -60 32 -13 -35 81 -10 -90 -81 -24 -50 49 -57 -34 -71 90 81 -82 50 82 23 85 53 -27 66 75 -55 -21 22 94 -14 -14 66 -85 -51 -70 -80 85 35 11 -32 -8 60 13 95 51 57 -70 54 11 -1 -46 -35 7 51 -28 95 48 34 12 -52 -15 -31 -98 -72 -25 -76 21 -51 92 -3 51 23 -35 -58 68 -43 12 94 -28 -94 9 92 49 -51 -11 1 69 -37 -99 -81 -3 45 -51 58 -98 -46 81 -27 29 -29 -30 19 59 45 -18 -58 30 -78 -82 47 -43 -19 100 17 38 37 -31 -31 -83 -10 45 11 -85 73 -57 20 -99 51 -84 -8 89 3 53 -9 -54 44 55 32 -26 7 83 85 -29 -27 51 43 -57 82 -43 42 42 12 56 -79 -85 -3 -13 -36 3 -64 -56 -100 99 62 31 53 84 59 -8 47 9 -47 49 -89 72 -10 30 -85 74 52 94 8 89 72 -69 72 -57 -49 -53 37 20 -91 -48 10 -70 64 89 69 -24 30 -92 28 22 24 2 -31 53 72 71 52 -7 62 -54 53 -48 56 5 28 29 100 -95 69 -36 1 -85 -5 20 -39 -36 -74 95 -97 6 88 -29 66 36 -93 -31 83 88 -38 60 -73 33 60 79 3 77 63 -52 -68 33 41 -31 -2 -94 68 85 -34 -85 42 95 -100 71 42 -41 -48 -43 -3 80 -40 16 28 -68 -59 50 -83 -44 29 -8 -38 11 -65 8 5 -3 56 -15 34 -43 79 15 -10 34 10 96 -75 17 -78 92 -62 50 -18 33 -62 -82 72 -100 -73 -46 -22 -95 53 -12 -1 -41 -20 36 83 0 27 50 -20 82 -54 96 -9 -98 -65 -92 -82 -4 62 -46 39 -98 -25 43 68 53 -2 11 59 91 -19 85 -20 100 67 99 -8 65 63 -80 -25 32 -27 81 35 75 -92 -36 -2 -15 77 -48 84 -7 74 -95 -30 43 63 -66 -17 -58 82 -61 26 -68 46 -91 -75 23 -81 -32 -64 42 -62 70 -33 -72 37 -69 22 58 34 -71 -67 -70 -94 98 -55 -49 51 64 -38 -42 -42 19 -80 -44 -38 -36 -83 93 93 74 -51 -80 10 -24 67 35 -89 14 97 -13 -82 -88 30 19 -78 76 87 -40 -2 -43 53 -83 -88 -66 -6 -1 -22 -87 82 55 76 -58 -92 -77 71 23 84 58 -36 -64 78 -38 -57 29 -96 -17 16 -56 -79 67 55 -72 -41 -44 17 -69 74 93 -85 76 -73 68 39 -72 -93 27 -25 -59 -63 -64 -42 64 -86 88 -35 1 7 14 95 -27 5 -3 79 21 70 -56 17 99 3 42 55 -65 -9 40 -87 -22 69 19 83 -82 78 -99 40 -10 -51 43 -32 5 63 -71 -78 -99 -2 88 98 74 76 69 97 45 26 30 83 -7 13 84 -68 -39 -11 9 -31 42 -45 96 -3 -43 -23 -59 25 27 -73 72 91 -10 -14 -55 55 51 -77 -79 -35 53 -35 -48 51 -19 65 -46 32 44 -44 87 -81 -28 -42 56 -6 -50 -51 21 92 -99 -86 -37 28 39 -59 -58 -82 37 -88 48 -17 15 5 70 -75 22 87 -92 -17 -82 -31 -23 80 95 -33 -27 -45 13 94 49 24 24 -5 -83 -92 -55 -40 -33 -40 36 22 -75 6 -61 46 -59 58 50 -38 43 -81 -59 65 28 56 -73 -18 49 1 -92 -43 33 -98 -48 -74 -22 97 7 16 -19 66 5 -45 -37 -92 84 -41 -92 -38 -18 -87 36 35 58 -92 31 -37 24 72 95 6 40 -78 73 43 -29 -36 -37 -15 87 19 20 22 -66 -76 74 -3 99 27 -96 57 58 8 -42 -14 -94 -71 -73 21 6 -63 -55 71 55 96 53 -43 31 13 -72 97 -89 52 -67 -47 73 91 85 40 62 -29 64 -4 -18 -14 46 -89 -98 65 -60 9 27 73 48 0 -15 -67 -16 72 -82 -95 37 57 9 41 -8 -44 -7 -10 39 -1 -87 18 10 76 22 -17 -78 -85 -11 61 15 -75 95 -24 90 68 23 9 -54 1 20 -89 96 -72 86 -84 17 79 -86 -70 51 -29 74 23 26 72 -100 65 69 -84 -37 17 14 75 -73 -36 7 -72 -25 26 11 -61 -82 42 15 37 5 -18 -95 99 2 -37 -62 95 36 29 89 36 57 -42 84 37 78 -73 63 -73 -26 -8 40 -12 -32 80 65 -75 -72 4 30 98 58 -91 -92 73 94 -80 5 -79 -10 26 -14 -31 -76 -24 -84 97 -79 95 -26 18 58 -34 -8 16 -92 98 -1 -31 3 88 94 9 40 -30 -80 -93 -33 45 79 31 -87 -38 2 -46 -80 21 89 -85 71 -9 -100 5 -24 34 61 9 97 -63 5 -62 -15 -40 -16 -36 -91 33 -8 -51 -10 -46 -69 -29 4 100 -59 -3 69 -38 50 -50 -14 79 68 81 -18 32 -74 84 26 49 84 -92 -77 92 30 81 -56 -65 73 -65 -5 30 -33 -60 35 73 -12 -58 -75 -3 -92 85 98 -29 35 -83 -98 23 -38 -10 67 -8 25 21 44 -67 8 -32 54 -16 -65 32 64 -54 16 -91 92 -23 96 56 -84 -76 -86 -69 4 -86 -72 -67 41 11 1 -5 -22 17 -56 56 45 0 -29 6 -80 -6 95 -24 52 -22 -32 10 -22 61 40 -85 -68 98 29 -42 -13 93 35 21 78 -60 66 -41 -74 -43 33 27 -21 20 92 10 -97 -94 -53 3 88 -19 49 -46 48 -49 -89 72 -52 19 -14 37 45 -90 32 18 58 -50 -14 85 13 9 -6 50 -69 4 97 -44 78 -81 98 63 -34 37 -65 8 -52 -11 -60 -75 45 11 -26 -87 36 -85 -62 -82 78 22 -15 -59 73 -11 -99 -48 13 -15 -55 41 52 31 5 -63 -16 -74 0 -47 79 -82 -58 -75 -22 17 -82 -60 35 -85 24 -80 -1 35 -91 28 -64 41 28 92 -29 -100 -52 -30 24 0 29 -61 -28 -34 99 22 -50 -80 15 22 -60 10 -6 91 45 -28 84 -18 -91 17 27 41 28 41 56 -79 -52 -24 87 28 69 10 -70 47 -35 -80 -83 -2 73 92 31 88 -41 -23 -49 84 12 -91 -79 -71 -98 53 9 -45 -78 87 -1 91 94 -44 -59 -16 82 51 -52 89 -66 79 70 20 92 -7 27 84 -90 80 -54 91 32 79 -23 -39 -63 -64 64 48 58 -61 -16 -74 -88 96 -2 -30 77 97 -33 75 -44 -86 18 -63 -24 -69 -1 -12 -85 -13 -47 -71 -2 -32 -56 79 -70 75 -84 98 43 66 50 -4 41 65 -66 -39 48 -8 -84 52 -75 -33 53 -83 91 -18 -41 39 -83 67 -24 10 -85 -97 -91 69 68 40 -71 -68 -47 10 30 89 78 45 69 -100 70 -27 94 23 98 -31 87 -38 -56 53 74 -36 40 65 -71 -48 37 100 58 92 50 5 20 17 67 -20 -10 -51 72 23 -23 96 68 23 -34 -44 68 -52 92 73 34 80 59 71 -96 7 -85 100 43 -43 43 3 -47 46 97 11 59 63 36 95 -70 15 53 -69 -92 98 -60 83 87 97 23 75 90 -9 -89 -2 33 84 19 67 56 -63 64 27 35 63 -55 46 -79 -92 12 32 -2 -56 54 94 42
arg dtype str int8
out int8 - : -49
case int8/40x40-as-int64
tol 0
in x int8 40,40 : 127 -128 82 41 -31 61 11 -37 61 20 43 74 -67 -55 84 94 3 40 -10 92 34 88 -12 95 -74 -34 30 -2 -82 -50 -10 -62 91 52 90 -74 -83 12 -89 86 2 -68 62 -52 -96 -54 47 42 83 -93 -50 97 -27 -27 -50 81 -49 12 67 28 71 9 56 -34 -18 28 -69 14 -73 93 27 56 100 -98 -13 53 -34 97 13 70 49 -43 9 -82 -88 -16 -60 55 -23 -58 -78 73 -24 73 -94 32 7 -62 -59 -47 -1 51 -2 61 27 -8 88 77 45 -65 -85 18 61 31 -74 -63 74 -80 -20 74 -4 -59 -95 28 78 -1 -93 23 -78 51 2 -52 34 -47 -19 95 -77 89 -7 45 -43 -42 -12 18 8 70 95 -45 56 99 80 73 -64 80 -28 -8 -24 66 16 46 -97 -15 97 91 -90 -84 -88 2 -86 -23 -72 31 -53 -77 -6 43 19 -89 21 -23 -43 -78 13 95 2 92 3 55 28 87 7 -17 -69 -19 -85 55 4 26 -42 11 -14 52 -27 57 90 -60 32 -13 -35 81 -10 -90 -81 -24 -50 49 -57 -34 -71 90 81 -82 50 82 23 85 53 -27 66 75 -55 -21 22 94 -14 -14 66 -85 -51 -70 -80 85 35 11 -32 -8 60 13 95 51 57 -70 54 11 -1 -46 -35 7 51 -28 95 48 34 12 -52 -15 -31 -98 -72 -25 -76 21 -51 92 -3 51 23 -35 -58 68 -43 12 94 -28 -94 9 92 49 -51 -11 1 69 -37 -99 -81 -3 45 -51 58 -98 -46 81 -27 29 -29 -30 19 59 45 -18 -58 30 -78 -82 47 -43 -19 100 17 38 37 -31 -31 -83 -10 45 11 -85 73 -57 20 -99 51 -84 -8 89 3 53 -9 -54 44 55 32 -26 7 83 85 -29 -27 51 43 -57 82 -43 42 42 12 56 -79 -85 -3 -13 -36 3 -64 -56 -100 99 62 31 53 84 59 -8 47 9 -47 49 -89 72 -10 30 -85 74 52 94 8 89 72 -69 72 -57 -49 -53 37 20 -91 -48 10 -70 64 89 69 -24 30 -92 28 22 24 2 -31 53 72 71 52 -7 62 -54 53 -48 56 5 28 29 100 -95 69 -36 1 -85 -5 20 -39 -36 -74 95 -97 6 88 -29 66 36 -93 -31 83 88 -38 60 -73 33 60 79 3 77 63 -52 -68 33 41 -31 -2 -94 68 85 -34 -85 42 95 -100 71 42 -41 -48 -43 -3 80 -40 16 28 -68 -59 50 -83 -44 29 -8 -38 11 -65 8 5 -3 56 -15 34 -43 79 15 -10 34 10 96 -75 17 -78 92 -62 50 -18 33 -62 -82 72 -100 -73 -46 -22 -95 53 -12 -1 -41 -20 36 83 0 27 50 -20 82 -54 96 -9 -98 -65 -92 -82 -4 62 -46 39 -98 -25 43 68 53 -2 11 59 91 -19 85 -20 100 67 99 -8 65 63 -80 -25 32 -27 81 35 75 -92 -36 -2 -15 77 -48 84 -7 74 -95 -30 43 63 -66 -17 -58 82 -61 26 -68 46 -91 -75 23 -81 -32 -64 42 -62 70 -33 -72 37 -69 22 58 34 -71 -67 -70 -94 98 -55 -49 51 64 -38 -42 -42 19 -80 -44 -38 -36 -83 93 93 74 -51 -80 10 -24 67 35 -89 14 97 -13 -82 -88 30 19 -78 76 87 -40 -2 -43 53 -83 -88 -66 -6 -1 -22 -87 82 55 76 -58 -92 -77 71 23 84 58 -36 -64 78 -38 -57 29 -96 -17 16 -56 -79 67 55 -72 -41 -44 17 -69 74 93 -85 76 -73 68 39 -72 -93 27 -25 -59 -63 -64 -42 64 -86 88 -35 1 7 14 95 -27 5 -3 79 21 70 -56 17 99 3 42 55 -65 -9 40 -87 -22 69 19 83 -82 78 -99 40 -10 -51 43 -32 5 63 -71 -78 -99 -2 88 98 74 76 69 97 45 26 30 83 -7 13 84 -68 -39 -11 9 -31 42 -45 96 -3 -43 -23 -59 25 27 -73 72 91 -10 -14 -55 55 51 -77 -79 -35 53 -35 -48 51 -19 65 -46 32 44 -44 87 -81 -28 -42 56 -6 -50 -51 21 92 -99 -86 -37 28 39 -59 -58 -82 37 -88 48 -17 15 5 70 -75 22 87 -92 -17 -82 -31 -23 80 95 -33 -27 -45 13 94 49 24 24 -5 -83 -92 -55 -40 -33 -40 36 22 -75 6 -61 46 -59 58 50 -38 43 -81 -59 65 28 56 -73 -18 49 1 -92 -43 33 -98 -48 -74 -22 97 7 16 -19 66 5 -45 -37 -92 84 -41 -92 -38 -18 -87 36 35 58 -92 31 -37 24 72 95 6 40 -78 73 43 -29 -36 -37 -15 87 19 20 22 -66 -76 74 -3 99 27 -96 57 58 8 -42 -14 -94 -71 -73 21 6 -63 -55 71 55 96 53 -43 31 13 -72 97 -89 52 -67 -47 73 91 85 40 62 -29 64 -4 -18 -14 46 -89 -98 65 -60 9 27 73 48 0 -15 -67 -16 72 -82 -95 37 57 9 41 -8 -44 -7 -10 39 -1 -87 18 10 76 22 -17 -78 -85 -11 61 15 -75 95 -24 90 68 23 9 -54 1 20 -89 96 -72 86 -84 17 79 -86 -70 51 -29 74 23 26 72 -100 65 69 -84 -37 17 14 75 -73 -36 7 -72 -25 26 11 -61 -82 42 15 37 5 -18 -95 99 2 -37 -62 95 36 29 89 36 57 -42 84 37 78 -73 63 -73 -26 -8 40 -12 -32 80 65 -75 -72 4 30 98 58 -91 -92 73 94 -80 5 -79 -10 26 -14 -31 -76 -24 -84 97 -79 95 -26 18 58 -34 -8 16 -92 98 -1 -31 3 88 94 9 40 -30 -80 -93 -33 45 79 31 -87 -38 2 -46 -80 21 89 -85 71 -9 -100 5 -24 34 61 9 97 -63 5 -62 -15 -40 -16 -36 -91 33 -8 -51 -10 -46 -69 -29 4 100 -59 -3 69 -38 50 -50 -14 79 68 81 -18 32 -74 84 26 49 84 -92 -77 92 30 81 -56 -65 73 -65 -5 30 -33 -60 35 73 -12 -58 -75 -3 -92 85 98 -29 35 -83 -98 23 -38 -10 67 -8 25 21 44 -67 8 -32 54 -16 -65 32 64 -54 16 -91 92 -23 96 56 -84 -76 -86 -69 4 -86 -72 -67 41 11 1 -5 -22 17 -56 56 45 0 -29 6 -80 -6 95 -24 52 -22 -32 10 -22 61 40 -85 -68 98 29 -42 -13 93 35 21 78 -60 66 -41 -74 -43 33 27 -21 20 92 10 -97 -94 -53 3 88 -19 49 -46 48 -49 -89 72 -52 19 -14 37 45 -90 32 18 58 -50 -14 85 13 9 -6 50 -69 4 97 -44 78 -81 98 63 -34 37 -65 8 -52 -11 -60 -75 45 11 -26 -87 36 -85 -62 -82 78 22 -15 -59 73 -11 -99 -48 13 -15 -55 41 52 31 5 -63 -16 -74 0 -47 79 -82 -58 -75 -22 17 -82 -60 35 -85 24 -80 -1 35 -91 28 -64 41 28 92 -29 -100 -52 -30 24 0 29 -61 -28 -34 99 22 -50 -80 15 22 -60 10 -6 91 45 -28 84 -18 -91 17 27 41 28 41 56 -79 -52 -24 87 28 69 10 -70 47 -35 -80 -83 -2 73 92 31 88 -41 -23 -49 84 12 -91 -79 -71 -98 53 9 -45 -78 87 -1 91 94 -44 -59 -16 82 51 -52 89 -66 79 70 20 92 -7 27 84 -90 80 -54 91 32 79 -23 -39 -63 -64 64 48 58 -61 -16 -74 -88 96 -2 -30 77 97 -33 75 -44 -86 18 -63 -24 -69 -1 -12 -85 -13 -47 -71 -2 -32 -56 79 -70 75 -84 98 43 66 50 -4 41 65 -66 -39 48 -8 -84 52 -75 -33 53 -83 91 -18 -41 39 -83 67 -24 10 -85 -97 -91 69 68 40 -71 -68 -47 10 30 89 78 45 69 -100 70 -27 94 23 98 -31 87 -38 -56 53 74 -36 40 65 -71 -48 37 100 58 92 50 5 20 17 67 -20 -10 -51 72 23 -23 96 68 23 -34 -44 68 -52 92 73 34 80 59 71 -96 7 -85 100 43 -43 43 3 -47 46 97 11 59 63 36 95 -70 15 53 -69 -92 98 -60 83 87 97 23 75 90 -9 -89 -2 33 84 19 67 56 -63 64 27 35 63 -55 46 -79 -92 12 32 -2 -56 54 94 42
arg dtype str int64
out int64 - : -49
case int8/40x40-as-float32
tol 0
in x int8 40,40 : 127 -128 82 41 -31 61 11 -37 61 20 43 74 -67 -55 84 94 3 40 -10 92 34 88 -12 95 -74 -34 30 -2 -82 -50 -10 -62 91 52 90 -74 -83 12 -89 86 2 -68 62 -52 -96 -54 47 42 83 -93 -50 97 -27 -27 -50 81 -49 12 67 28 71 9 56 -34 -18 28 -69 14 -73 93 27 56 100 -98 -13 53 -34 97 13 70 49 -43 9 -82 -88 -16 -60 55 -23 -58 -78 73 -24 73 -94 32 7 -62 -59 -47 -1 51 -2 61 27 -8 88 77 45 -65 -85 18 61 31 -74 -63 74 -80 -20 74 -4 -59 -95 28 78 -1 -93 23 -78 51 2 -52 34 -47 -19 95 -77 89 -7 45 -43 -42 -12 18 8 70 95 -45 56 99 80 73 -64 80 -28 -8 -24 66 16 46 -97 -15 97 91 -90 -84 -88 2 -86 -23 -72 31 -53 -77 -6 43 19 -89 21 -23 -43 -78 13 95 2 92 3 55 28 87 7 -17 -69 -19 -85 55 4 26 -42 11 -14 52 -27 57 90 -60 32 -13 -35 81 -10 -90 -81 -24 -50 49 -57 -34 -71 90 81 -82 50 82 23 85 53 -27 66 75 -55 -21 22 94 -14 -14 66 -85 -51 -70 -80 85 35 11 -32 -8 60 13 95 51 57 -70 54 11 -1 -46 -35 7 51 -28 95 48 34 12 -52 -15 -31 -98 -72 -25 -76 21 -51 92 -3 51 23 -35 -58 68 -43 12 94 -28 -94 9 92 49 -51 -11 1 69 -37 -99 -81 -3 45 -51 58 -98 -46 81 -27 29 -29 -30 19 59 45 -18 -58 30 -78 -82 47 -43 -19 100 17 38 37 -31 -31 -83 -10 45 11 -85 73 -57 20 -99 51 -84 -8 89 3 53 -9 -54 44 55 32 -26 7 83 85 -29 -27 51 43 -57 82 -43 42 42 12 56 -79 -85 -3 -13 -36 3 -64 -56 -100 99 62 31 53 84 59 -8 47 9 -47 49 -89 72 -10 30 -85 74 52 94 8 89 72 -69 72 -57 -49 -53 37 20 -91 -48 10 -70 64 89 69 -24 30 -92 28 22 24 2 -31 53 72 71 52 -7 62 -54 53 -48 56 5 28 29 100 -95 69 -36 1 -85 -5 20 -39 -36 -74 95 -97 6 88 -29 66 36 -93 -31 83 88 -38 60 -73 33 60 79 3 77 63 -52 -68 33 41 -31 -2 -94 68 85 -34 -85 42 95 -100 71 42 -41 -48 -43 -3 80 -40 16 28 -68 -59 50 -83 -44 29 -8 -38 11 -65 8 5 -3 56 -15 34 -43 79 15 -10 34 10 96 -75 17 -78 92 -62 50 -18 33 -62 -82 72 -100 -73 -46 -22 -95 53 -12 -1 -41 -20 36 83 0 27 50 -20 82 -54 96 -9 -98 -65 -92 -82 -4 62 -46 39 -98 -25 43 68 53 -2 11 59 91 -19 85 -20 100 67 99 -8 65 63 -80 -25 32 -27 81 35 75 -92 -36 -2 -15 77 -48 84 -7 74 -95 -30 43 63 -66 -17 -58 82 -61 26 -68 46 -91 -75 23 -81 -32 -64 42 -62 70 -33 -72 37 -69 22 58 34 -71 -67 -70 -94 98 -55 -49 51 64 -38 -42 -42 19 -80 -44 -38 -36 -83 93 93 74 -51 -80 10 -24 67 35 -89 14 97 -13 -82 -88 30 19 -78 76 87 -40 -2 -43 53 -83 -88 -66 -6 -1 -22 -87 82 55 76 -58 -92 -77 71 23 84 58 -36 -64 78 -38 -57 29 -96 -17 16 -56 -79 67 55 -72 -41 -44 17 -69 74 93 -85 76 -73 68 39 -72 -93 27 -25 -59 -63 -64 -42 64 -86 88 -35 1 7 14 95 -27 5 -3 79 21 70 -56 17 99 3 42 55 -65 -9 40 -87 -22 69 19 83 -82 78 -99 40 -10 -51 43 -32 5 63 -71 -78 -99 -2 88 98 74 76 69 97 45 26 30 83 -7 13 84 -68 -39 -11 9 -31 42 -45 96 -3 -43 -23 -59 25 27 -73 72 91 -10 -14 -55 55 51 -77 -79 -35 53 -35 -48 51 -19 65 -46 32 44 -44 87 -81 -28 -42 56 -6 -50 -51 21 92 -99 -86 -37 28 39 -59 -58 -82 37 -88 48 -17 15 5 70 -75 22 87 -92 -17 -82 -31 -23 80 95 -33 -27 -45 13 94 49 24 24 -5 -83 -92 -55 -40 -33 -40 36 22 -75 6 -61 46 -59 58 50 -38 43 -81 -59 65 28 56 -73 -18 49 1 -92 -43 33 -98 -48 -74 -22 97 7 16 -19 66 5 -45 -37 -92 84 -41 -92 -38 -18 -87 36 35 58 -92 31 -37 24 72 95 6 40 -78 73 43 -29 -36 -37 -15 87 19 20 22 -66 -76 74 -3 99 27 -96 57 58 8 -42 -14 -94 -71 -73 21 6 -63 -55 71 55 96 53 -43 31 13 -72 97 -89 52 -67 -47 73 91 85 40 62 -29 64 -4 -18 -14 46 -89 -98 65 -60 9 27 73 48 0 -15 -67 -16 72 -82 -95 37 57 9 41 -8 -44 -7 -10 39 -1 -87 18 10 76 22 -17 -78 -85 -11 61 15 -75 95 -24 90 68 23 9 -54 1 20 -89 96 -72 86 -84 17 79 -86 -70 51 -29 74 23 26 72 -100 65 69 -84 -37 17 14 75 -73 -36 7 -72 -25 26 11 -61 -82 42 15 37 5 -18 -95 99 2 -37 -62 95 36 29 89 36 57 -42 84 37 78 -73 63 -73 -26 -8 40 -12 -32 80 65 -75 -72 4 30 98 58 -91 -92 73 94 -80 5 -79 -10 26 -14 -31 -76 -24 -84 97 -79 95 -26 18 58 -34 -8 16 -92 98 -1 -31 3 88 94 9 40 -30 -80 -93 -33 45 79 31 -87 -38 2 -46 -80 21 89 -85 71 -9 -100 5 -24 34 61 9 97 -63 5 -62 -15 -40 -16 -36 -91 33 -8 -51 -10 -46 -69 -29 4 100 -59 -3 69 -38 50 -50 -14 79 68 81 -18 32 -74 84 26 49 84 -92 -77 92 30 81 -56 -65 73 -65 -5 30 -33 -60 35 73 -12 -58 -75 -3 -92 85 98 -29 35 -83 -98 23 -38 -10 67 -8 25 21 44 -67 8 -32 54 -16 -65 32 64 -54 16 -91 92 -23 96 56 -84 -76 -86 -69 4 -86 -72 -67 41 11 1 -5 -22 17 -56 56 45 0 -29 6 -80 -6 95 -24 52 -22 -32 10 -22 61 40 -85 -68 98 29 -42 -13 93 35 21 78 -60 66 -41 -74 -43 33 27 -21 20 92 10 -97 -94 -53 3 88 -19 49 -46 48 -49 -89 72 -52 19 -14 37 45 -90 32 18 58 -50 -14 85 13 9 -6 50 -69 4 97 -44 78 -81 98 63 -34 37 -65 8 -52 -11 -60 -75 45 11 -26 -87 36 -85 -62 -82 78 22 -15 -59 73 -11 -99 -48 13 -15 -55 41 52 31 5 -63 -16 -74 0 -47 79 -82 -58 -75 -22 17 -82 -60 35 -85 24 -80 -1 35 -91 28 -64 41 28 92 -29 -100 -52 -30 24 0 29 -61 -28 -34 99 22 -50 -80 15 22 -60 10 -6 91 45 -28 84 -18 -91 17 27 41 28 41 56 -79 -52 -24 87 28 69 10 -70 47 -35 -80 -83 -2 73 92 31 88 -41 -23 -49 84 12 -91 -79 -71 -98 53 9 -45 -78 87 -1 91 94 -44 -59 -16 82 51 -52 89 -66 79 70 20 92 -7 27 84 -90 80 -54 91 32 79 -23 -39 -63 -64 64 48 58 -61 -16 -74 -88 96 -2 -30 77 97 -33 75 -44 -86 18 -63 -24 -69 -1 -12 -85 -13 -47 -71 -2 -32 -56 79 -70 75 -84 98 43 66 50 -4 41 65 -66 -39 48 -8 -84 52 -75 -33 53 -83 91 -18 -41 39 -83 67 -24 10 -85 -97 -91 69 68 40 -71 -68 -47 10 30 89 78 45 69 -100 70 -27 94 23 98 -31 87 -38 -56 53 74 -36 40 65 -71 -48 37 100 58 92 50 5 20 17 67 -20 -10 -51 72 23 -23 96 68 23 -34 -44 68 -52 92 73 34 80 59 71 -96 7 -85 100 43 -43 43 3 -47 46 97 11 59 63 36 95 -70 15 53 -69 -92 98 -60 83 87 97 23 75 90 -9 -89 -2 33 84 19 67 56 -63 64 27 35 63 -55 46 -79 -92 12 32 -2 -56 54 94 42
arg dtype str float32
out float32 - : c2440000
case int8/40x40-as-float64
tol 0
in x int8 40,40 : 127 -128 82 41 -31 61 11 -37 61 20 43 74 -67 -55 84 94 3 40 -10 92 34 88 -12 95 -74 -34 30 -2 -82 -50 -10 -62 91 52 90 -74 -83 12 -89 86 2 -68 62 -52 -96 -54 47 42 83 -93 -50 97 -27 -27 -50 81 -49 12 67 28 71 9 56 -34 -18 28 -69 14 -73 93 27 56 100 -98 -13 53 -34 97 13 70 49 -43 9 -82 -88 -16 -60 55 -23 -58 -78 73 -24 73 -94 32 7 -62 -59 -47 -1 51 -2 61 27 -8 88 77 45 -65 -85 18 61 31 -74 -63 74 -80 -20 74 -4 -59 -95 28 78 -1 -93 23 -78 51 2 -52 34 -47 -19 95 -77 89 -7 45 -43 -42 -12 18 8 70 95 -45 56 99 80 73 -64 80 -28 -8 -24 66 16 46 -97 -15 97 91 -90 -84 -88 2 -86 -23 -72 31 -53 -77 -6 43 19 -89 21 -23 -43 -78 13 95 2 92 3 55 28 87 7 -17 -69 -19 -85 55 4 26 -42 11 -14 52 -27 57 90 -60 32 -13 -35 81 -10 -90 -81 -24 -50 49 -57 -34 -71 90 81 -82 50 82 23 85 53 -27 66 75 -55 -21 22 94 -14 -14 66 -85 -51 -70 -80 85 35 11 -32 -8 60 13 95 51 57 -70 54 11 -1 -46 -35 7 51 -28 95 48 34 12 -52 -15 -31 -98 -72 -25 -76 21 -51 92 -3 51 23 -35 -58 68 -43 12 94 -28 -94 9 92 49 -51 -11 1 69 -37 -99 -81 -3 45 -51 58 -98 -46 81 -27 29 -29 -30 19 59 45 -18 -58 30 -78 -82 47 -43 -19 100 17 38 37 -31 -31 -83 -10 45 11 -85 73 -57 20 -99 51 -84 -8 89 3 53 -9 -54 44 55 32 -26 7 83 85 -29 -27 51 43 -57 82 -43 42 42 12 56 -79 -85 -3 -13 -36 3 -64 -56 -100 99 62 31 53 84 59 -8 47 9 -47 49 -89 72 -10 30 -85 74 52 94 8 89 72 -69 72 -57 -49 -53 37 20 -91 -48 10 -70 64 89 69 -24 30 -92 28 22 24 2 -31 53 72 71 52 -7 62 -54 53 -48 56 5 28 29 100 -95 69 -36 1 -85 -5 20 -39 -36 -74 95 -97 6 88 -29 66 36 -93 -31 83 88 -38 60 -73 33 60 79 3 77 63 -52 -68 33 41 -31 -2 -94 68 85 -34 -85 42 95 -100 71 42 -41 -48 -43 -3 80 -40 16 28 -68 -59 50 -83 -44 29 -8 -38 11 -65 8 5 -3 56 -15 34 -43 79 15 -10 34 10 96 -75 17 -78 92 -62 50 -18 33 -62 -82 72 -100 -73 -46 -22 -95 53 -12 -1 -41 -20 36 83 0 27 50 -20 82 -54 96 -9 -98 -65 -92 -82 -4 62 -46 39 -98 -25 43 68 53 -2 11 59 91 -19 85 -20 100 67 99 -8 65 63 -80 -25 32 -27 81 35 75 -92 -36 -2 -15 77 -48 84 -7 74 -95 -30 43 63 -66 -17 -58 82 -61 26 -68 46 -91 -75 23 -81 -32 -64 42 -62 70 -33 -72 37 -69 22 58 34 -71 -67 -70 -94 98 -55 -49 51 64 -38 -42 -42 19 -80 -44 -38 -36 -83 93 93 74 -51 -80 10 -24 67 35 -89 14 97 -13 -82 -88 30 19 -78 76 87 -40 -2 -43 53 -83 -88 -66 -6 -1 -22 -87 82 55 76 -58 -92 -77 71 23 84 58 -36 -64 78 -38 -57 29 -96 -17 16 -56 -79 67 55 -72 -41 -44 17 -69 74 93 -85 76 -73 68 39 -72 -93 27 -25 -59 -63 -64 -42 64 -86 88 -35 1 7 14 95 -27 5 -3 79 21 70 -56 17 99 3 42 55 -65 -9 40 -87 -22 69 19 83 -82 78 -99 40 -10 -51 43 -32 5 63 -71 -78 -99 -2 88 98 74 76 69 97 45 26 30 83 -7 13 84 -68 -39 -11 9 -31 42 -45 96 -3 -43 -23 -59 25 27 -73 72 91 -10 -14 -55 55 51 -77 -79 -35 53 -35 -48 51 -19 65 -46 32 44 -44 87 -81 -28 -42 56 -6 -50 -51 21 92 -99 -86 -37 28 39 -59 -58 -82 37 -88 48 -17 15 5 70 -75 22 87 -92 -17 -82 -31 -23 80 95 -33 -27 -45 13 94 49 24 24 -5 -83 -92 -55 -40 -33 -40 36 22 -75 6 -61 46 -59 58 50 -38 43 -81 -59 65 28 56 -73 -18 49 1 -92 -43 33 -98 -48 -74 -22 97 7 16 -19 66 5 -45 -37 -92 84 -41 -92 -38 -18 -87 36 35 58 -92 31 -37 24 72 95 6 40 -78 73 43 -29 -36 -37 -15 87 19 20 22 -66 -76 74 -3 99 27 -96 57 58 8 -42 -14 -94 -71 -73 21 6 -63 -55 71 55 96 53 -43 31 13 -72 97 -89 52 -67 -47 73 91 85 40 62 -29 64 -4 -18 -14 46 -89 -98 65 -60 9 27 73 48 0 -15 -67 -16 72 -82 -95 37 57 9 41 -8 -44 -7 -10 39 -1 -87 18 10 76 22 -17 -78 -85 -11 61 15 -75 95 -24 90 68 23 9 -54 1 20 -89 96 -72 86 -84 17 79 -86 -70 51 -29 74 23 26 72 -100 65 69 -84 -37 17 14 75 -73 -36 7 -72 -25 26 11 -61 -82 42 15 37 5 -18 -95 99 2 -37 -62 95 36 29 89 36 57 -42 84 37 78 -73 63 -73 -26 -8 40 -12 -32 80 65 -75 -72 4 30 98 58 -91 -92 73 94 -80 5 -79 -10 26 -14 -31 -76 -24 -84 97 -79 95 -26 18 58 -34 -8 16 -92 98 -1 -31 3 88 94 9 40 -30 -80 -93 -33 45 79 31 -87 -38 2 -46 -80 21 89 -85 71 -9 -100 5 -24 34 61 9 97 -63 5 -62 -15 -40 -16 -36 -91 33 -8 -51 -10 -46 -69 -29 4 100 -59 -3 69 -38 50 -50 -14 79 68 81 -18 32 -74 84 26 49 84 -92 -77 92 30 81 -56 -65 73 -65 -5 30 -33 -60 35 73 -12 -58 -75 -3 -92 85 98 -29 35 -83 -98 23 -38 -10 67 -8 25 21 44 -67 8 -32 54 -16 -65 32 64 -54 16 -91 92 -23 96 56 -84 -76 -86 -69 4 -86 -72 -67 41 11 1 -5 -22 17 -56 56 45 0 -29 6 -80 -6 95 -24 52 -22 -32 10 -22 61 40 -85 -68 98 29 -42 -13 93 35 21 78 -60 66 -41 -74 -43 33 27 -21 20 92 10 -97 -94 -53 3 88 -19 49 -46 48 -49 -89 72 -52 19 -14 37 45 -90 32 18 58 -50 -14 85 13 9 -6 50 -69 4 97 -44 78 -81 98 63 -34 37 -65 8 -52 -11 -60 -75 45 11 -26 -87 36 -85 -62 -82 78 22 -15 -59 73 -11 -99 -48 13 -15 -55 41 52 31 5 -63 -16 -74 0 -47 79 -82 -58 -75 -22 17 -82 -60 35 -85 24 -80 -1 35 -91 28 -64 41 28 92 -29 -100 -52 -30 24 0 29 -61 -28 -34 99 22 -50 -80 15 22 -60 10 -6 91 45 -28 84 -18 -91 17 27 41 28 41 56 -79 -52 -24 87 28 69 10 -70 47 -35 -80 -83 -2 73 92 31 88 -41 -23 -49 84 12 -91 -79 -71 -98 53 9 -45 -78 87 -1 91 94 -44 -59 -16 82 51 -52 89 -66 79 70 20 92 -7 27 84 -90 80 -54 91 32 79 -23 -39 -63 -64 64 48 58 -61 -16 -74 -88 96 -2 -30 77 97 -33 75 -44 -86 18 -63 -24 -69 -1 -12 -85 -13 -47 -71 -2 -32 -56 79 -70 75 -84 98 43 66 50 -4 41 65 -66 -39 48 -8 -84 52 -75 -33 53 -83 91 -18 -41 39 -83 67 -24 10 -85 -97 -91 69 68 40 -71 -68 -47 10 30 89 78 45 69 -100 70 -27 94 23 98 -31 87 -38 -56 53 74 -36 40 65 -71 -48 37 100 58 92 50 5 20 17 67 -20 -10 -51 72 23 -23 96 68 23 -34 -44 68 -52 92 73 34 80 59 71 -96 7 -85 100 43 -43 43 3 -47 46 97 11 59 63 36 95 -70 15 53 -69 -92 98 -60 83 87 97 23 75 90 -9 -89 -2 33 84 19 67 56 -63 64 27 35 63 -55 46 -79 -92 12 32 -2 -56 54 94 42
arg dtype str float64
out float64 - : c048800000000000
case uint8/40x40
tol 0
in x uint8 40,40 : 255 0 79 2 21 23 20 6 16 18 24 31 84 34 2 82 96 97 36 6 55 52 26 54 26 96 60 23 65 67 49 35 37 86 93 44 62 11 32 95 34 57 58 54 62 41 94 54 60 51 62 69 11 96 68 4 80 74 94 55 31 10 24 25 14 31 48 50 84 26 18 78 79 33 21 80 10 95 92 82 95 62 94 41 83 1 2 62 18 32 72 63 81 25 0 3 44 15 19 39 67 21 88 87 19 34 30 16 52 73 38 89 17 31 41 27 32 37 7 11 70 13 55 70 66 35 28 91 74 67 3 83 23 70 77 18 44 64 19 43 37 17 19 36 49 71 100 5 34 73 8 25 56 74 11 98 13 89 2 3 69 25 68 97 100 81 81 6 78 54 96 77 46 66 28 52 78 69 60 82 56 25 7 91 41 30 47 85 36 79 20 50 49 0 67 63 11 41 29 35 10 52 81 79 81 43 10 42 2 63 55 56 64 27 6 8 24 18 83 79 58 68 34 12 98 96 61 62 8 0 50 3 38 47 51 43 19 66 82 11 87 18 19 17 36 22 93 40 82 32 52 89 82 81 52 63 9 51 69 12 41 72 4 26 8 48 51 45 76 100 37 71 54 77 98 60 1 77 79 54 65 2 35 16 19 41 17 74 52 45 93 19 11 84 1 12 47 73 21 32 62 91 32 4 3 16 75 44 70 51 56 54 80 70 95 68 61 68 81 3 33 94 49 41 61 36 17 67 29 58 91 27 46 27 79 73 41 34 37 62 96 90 43 25 86 0 26 79 41 35 59 38 81 38 47 14 11 52 88 84 59 74 89 95 36 55 54 75 65 7 58 76 46 6 55 29 84 76 71 64 36 69 28 53 32 76 6 32 7 86 29 97 53 68 36 12 66 48 26 33 44 36 74 88 39 53 42 3 33 27 34 68 10 97 76 63 7 69 6 31 86 69 59 89 50 38 61 90 15 84 26 31 40 48 64 31 64 81 10 66 11 13 37 20 44 26 97 76 82 4 54 76 89 1 100 98 89 41 86 98 60 51 72 55 35 22 66 9 48 100 23 22 78 86 89 18 25 22 66 55 77 99 0 50 84 62 81 55 67 3 67 17 63 98 24 25 28 20 54 27 22 41 28 43 97 3 36 23 86 51 69 57 44 79 74 75 34 78 6 62 54 87 52 39 1 72 37 4 72 0 33 12 22 88 34 47 57 44 82 27 1 49 33 76 37 93 37 47 0 71 1 81 62 48 86 63 43 72 88 61 76 46 58 76 10 95 92 40 35 80 62 88 22 96 73 62 49 75 27 9 29 22 90 28 29 98 69 69 26 88 96 73 88 52 27 79 32 91 41 77 77 90 70 82 95 58 7 54 50 73 60 35 34 33 98 24 49 88 35 28 4 86 18 1 10 67 65 100 65 41 74 34 92 96 34 1 21 42 27 99 98 61 5 27 78 65 12 57 40 91 22 16 6 76 14 82 90 10 12 13 28 32 62 71 2 52 5 1 13 72 32 26 82 49 65 1 75 92 10 28 87 64 2 2 34 22 2 85 24 24 77 73 18 69 95 38 48 62 84 73 74 19 89 41 52 16 2 95 33 37 14 66 52 3 60 46 16 80 63 26 57 17 55 85 35 14 35 54 89 35 63 8 94 2 88 88 60 79 77 18 90 5 43 30 54 66 56 6 73 75 33 25 32 54 13 36 98 98 91 40 44 5 52 47 93 84 48 10 5 36 80 86 69 98 65 5 93 1 92 43 29 82 42 88 71 75 83 58 38 3 42 23 29 71 32 52 78 33 60 36 37 97 99 12 81 91 35 77 89 94 23 30 53 71 6 88 29 13 53 75 92 55 30 6 59 17 12 47 19 58 15 71 19 76 99 76 96 11 35 55 35 35 91 19 55 38 87 30 26 27 44 17 94 58 18 30 18 16 30 12 72 7 74 35 27 37 6 100 96 1 62 42 6 44 80 63 53 37 69 61 40 70 77 37 32 26 30 71 50 95 91 65 40 68 95 56 83 90 33 9 76 48 26 70 11 34 10 11 12 1 50 50 41 43 26 67 9 85 11 88 38 57 21 74 73 87 62 45 19 81 34 84 84 25 23 2 41 61 30 58 92 70 23 70 98 54 36 87 61 88 1 68 32 77 50 36 9 3 59 43 77 6 69 25 93 17 2 91 89 54 66 85 31 15 98 30 89 17 80 20 68 83 76 92 31 32 96 92 38 22 18 74 11 66 47 97 68 69 55 74 76 26 36 44 65 97 43 42 10 100 54 100 42 94 40 39 90 23 27 100 65 12 82 56 24 27 98 36 9 73 2 76 78 65 37 43 67 20 25 53 83 28 27 40 72 23 28 31 11 85 9 97 92 82 4 61 94 23 33 63 88 36 63 16 52 74 76 29 84 88 65 87 35 8 81 81 64 31 78 7 0 71 30 22 30 69 77 33 51 26 67 82 87 95 62 91 86 5 90 44 62 5 3 79 31 26 76 89 12 50 59 70 12 97 51 20 88 97 97 15 87 87 99 94 89 21 66 42 18 0 95 69 91 35 79 3 60 2 84 36 75 55 97 30 22 14 1 6 36 81 26 1 34 43 86 33 24 100 65 95 52 17 61 11 27 64 78 62 68 6 18 29 31 97 84 54 20 44 53 24 52 100 76 37 40 6 91 61 52 78 69 22 8 36 83 40 76 78 44 72 48 23 0 46 26 41 52 91 61 82 9 34 34 31 16 0 9 70 8 21 77 83 5 0 63 18 34 71 39 23 9 51 99 80 79 8 34 26 42 64 35 91 0 31 86 66 74 91 11 30 91 19 86 34 91 97 44 83 70 54 93 91 7 52 24 83 58 65 26 18 25 100 34 41 20 99 80 20 69 30 97 3 62 44 95 100 32 27 62 54 36 79 33 12 0 22 1 13 19 64 69 77 48 98 60 69 21 48 19 3 96 13 80 36 22 43 19 48 69 16 42 65 4 86 64 66 69 59 34 31 43 24 25 36 16 66 51 67 6 97 18 31 91 16 13 3 78 11 81 39 63 40 67 45 50 26 82 8 36 50 97 19 90 76 1 27 13 25 46 80 23 13 23 4 49 38 36 42 97 62 80 20 82 96 41 66 92 88 25 38 37 39 100 83 11 30 64 97 47 32 3 91 57 16 12 95 20 95 28 59 18 20 96 41 2 31 42 15 79 94 0 19 50 31 87 43 14 52 2 46 41 79 67 49 51 58 28 78 59 2 55 19 94 63 7 89 5 8 14 6 33 76 14 79 97 52 90 35 96 3 26 6 86 97 83 89 38 19 92 16 52 0 1 12 73 45 78 42 55 9 92 13 93 57 82 41 76 65 19 95 72 84 64 96 96 43 53 93 92 28 52 82 83 51 70 81 33 42 44 87 9 66 39 12 5 81 30 74 59 91 42 90 55 23 7 61 10 97 57 66 99 53 87 91 67 41 94 12 65 56 61 86 39 76 29 59 73 61 41 42 88 100 91 16 10 5 49 17 45 1 73 98 67 64 52 64 87 52 87 86 63 58 33 11 40 66 52 42 84 11 76 77 57 12 61 21 61 87 65 72 5 78 89 27 10 36 63 0 83 87
out uint64 - : 2571
case uint8/40x40-as-int8
tol 0
in x uint8 40,40 : 255 0 79 2 21 23 20 6 16 18 24 31 84 34 2 82 96 97 36 6 55 52 26 54 26 96 60 23 65 67 49 35 37 86 93 44 62 11 32 95 34 57 58 54 62 41 94 54 60 51 62 69 11 96 68 4 80 74 94 55 31 10 24 25 14 31 48 50 84 26 18 78 79 33 21 80 10 95 92 82 95 62 94 41 83 1 2 62 18 32 72 63 81 25 0 3 44 15 19 39 67 21 88 87 19 34 30 16 52 73 38 89 17 31 41 27 32 37 7 11 70 13 55 70 66 35 28 91 74 67 3 83 23 70 77 18 44 64 19 43 37 17 19 36 49 71 100 5 34 73 8 25 56 74 11 98 13 89 2 3 69 25 68 97 100 81 81 6 78 54 96 77 46 66 28 52 78 69 60 82 56 25 7 91 41 30 47 85 36 79 20 50 49 0 67 63 11 41 29 35 10 52 81 79 81 43 10 42 2 63 55 56 64 27 6 8 24 18 83 79 58 68 34 12 98 96 61 62 8 0 50 3 38 47 51 43 19 66 82 11 87 18 19 17 36 22 93 40 82 32 52 89 82 81 52 63 9 51 69 12 41 72 4 26 8 48 51 45 76 100 37 71 54 77 98 60 1 77 79 54 65 2 35 16 19 41 17 74 52 45 93 19 11 84 1 12 47 73 21 32 62 91 32 4 3 16 75 44 70 51 56 54 80 70 95 68 61 68 81 3 33 94 49 41 61 36 17 67 29 58 91 27 46 27 79 73 41 34 37 62 96 90 43 25 86 0 26 79 41 35 59 38 81 38 47 14 11 52 88 84 59 74 89 95 36 55 54 75 65 7 58 76 46 6 55 29 84 76 71 64 36 69 28 53 32 76 6 32 7 86 29 97 53 68 36 12 66 48 26 33 44 36 74 88 39 53 42 3 33 27 34 68 10 97 76 63 7 69 6 31 86 69 59 89 50 38 61 90 15 84 26 31 40 48 64 31 64 81 10 66 11 13 37 20 44 26 97 76 82 4 54 76 89 1 100 98 89 41 86 98 60 51 72 55 35 22 66 9 48 100 23 22 78 86 89 18 25 22 66 55 77 99 0 50 84 62 81 55 67 3 67 17 63 98 24 25 28 20 54 27 22 41 28 43 97 3 36 23 86 51 69 57 44 79 74 75 34 78 6 62 54 87 52 39 1 72 37 4 72 0 33 12 22 88 34 47 57 44 82 27 1 49 33 76 37 93 37 47 0 71 1 81 62 48 86 63 43 72 88 61 76 46 58 76 10 95 92 40 35 80 62 88 22 96 73 62 49 75 27 9 29 22 90 28 29 98 69 69 26 88 96 73 88 52 27 79 32 91 41 77 77 90 70 82 95 58 7 54 50 73 60 35 34 33 98 24 49 88 35 28 4 86 18 1 10 67 65 100 65 41 74 34 92 96 34 1 21 42 27 99 98 61 5 27 78 65 12 57 40 91 22 16 6 76 14 82 90 10 12 13 28 32 62 71 2 52 5 1 13 72 32 26 82 49 65 1 75 92 10 28 87 64 2 2 34 22 2 85 24 24 77 73 18 69 95 38 48 62 84 73 74 19 89 41 52 16 2 95 33 37 14 66 52 3 60 46 16 80 63 26 57 17 55 85 35 14 35 54 89 35 63 8 94 2 88 88 60 79 77 18 90 5 43 30 54 66 56 6 73 75 33 25 32 54 13 36 98 98 91 40 44 5 52 47 93 84 48 10 5 36 80 86 69 98 65 5 93 1 92 43 29 82 42 88 71 75 83 58 38 3 42 23 29 71 32 52 78 33 60 36 37 97 99 12 81 91 35 77 89 94 23 30 53 71 6 88 29 13 53 75 92 55 30 6 59 17 12 47 19 58 15 71 19 76 99 76 96 11 35 55 35 35 91 19 55 38 87 30 26 27 44 17 94 58 18 30 18 16 30 12 72 7 74 35 27 37 6 100 96 1 62 42 6 44 80 63 53 37 69 61 40 70 77 37 32 26 30 71 50 95 91 65 40 68 95 56 83 90 33 9 76 48 26 70 11 34 10 11 12 1 50 50 41 43 26 67 9 85 11 88 38 57 21 74 73 87 62 45 19 81 34 84 84 25 23 2 41 61 30 58 92 70 23 70 98 54 36 87 61 88 1 68 32 77 50 36 9 3 59 43 77 6 69 25 93 17 2 91 89 54 66 85 31 15 98 30 89 17 80 20 68 83 76 92 31 32 96 92 38 22 18 74 11 66 47 97 68 69 55 74 76 26 36 44 65 97 43 42 10 100 54 100 42 94 40 39 90 23 27 100 65 12 82 56 24 27 98 36 9 73 2 76 78 65 37 43 67 20 25 53 83 28 27 40 72 23 28 31 11 85 9 97 92 82 4 61 94 23 33 63 88 36 63 16 52 74 76 29 84 88 65 87 35 8 81 81 64 31 78 7 0 71 30 22 30 69 77 33 51 26 67 82 87 95 62 91 86 5 90 44 62 5 3 79 31 26 76 89 12 50 59 70 12 97 51 20 88 97 97 15 87 87 99 94 89 21 66 42 18 0 95 69 91 35 79 3 60 2 84 36 75 55 97 30 22 14 1 6 36 81 26 1 34 43 86 33 24 100 65 95 52 17 61 11 27 64 78 62 68 6 18 29 31 97 84 54 20 44 53 24 52 100 76 37 40 6 91 61 52 78 69 22 8 36 83 40 76 78 44 72 48 23 0 46 26 41 52 91 61 82 9 34 34 31 16 0 9 70 8 21 77 83 5 0 63 18 34 71 39 23 9 51 99 80 79 8 34 26 42 64 35 91 0 31 86 66 74 91 11 30 91 19 86 34 91 97 44 83 70 54 93 91 7 52 24 83 58 65 26 18 25 100 34 41 20 99 80 20 69 30 97 3 62 44 95 100 32 27 62 54 36 79 33 12 0 22 1 13 19 64 69 77 48 98 60 69 21 48 19 3 96 13 80 36 22 43 19 48 69 16 42 65 4 86 64 66 69 59 34 31 43 24 25 36 16 66 51 67 6 97 18 31 91 16 13 3 78 11 81 39 63 40 67 45 50 26 82 8 36 50 97 19 90 76 1 27 13 25 46 80 23 13 23 4 49 38 36 42 97 62 80 20 82 96 41 66 92 88 25 38 37 39 100 83 11 30 64 97 47 32 3 91 57 16 12 95 20 95 28 59 18 20 96 41 2 31 42 15 79 94 0 19 50 31 87 43 14 52 2 46 41 79 67 49 51 58 28 78 59 2 55 19 94 63 7 89 5 8 14 6 33 76 14 79 97 52 90 35 96 3 26 6 86 97 83 89 38 19 92 16 52 0 1 12 73 45 78 42 55 9 92 13 93 57 82 41 76 65 19 95 72 84 64 96 96 43 53 93 92 28 52 82 83 51 70 81 33 42 44 87 9 66 39 12 5 81 30 74 59 91 42 90 55 23 7 61 10 97 57 66 99 53 87 91 67 41 94 12 65 56 61 86 39 76 29 59 73 61 41 42 88 100 91 16 10 5 49 17 45 1 73 98 67 64 52 64 87 52 87 86 63 58 33 11 40 66 52 42 84 11 76 77 57 12 61 21 61 87 65 72 5 78 89 27 10 36 63 0 83 87
arg dtype str int8
out int8 - : 11
case uint8/40x40-as-int64
tol 0
in x uint8 40,40 : 255 0 79 2 21 23 20 6 16 18 24 31 84 34 2 82 96 97 36 6 55 52 26 54 26 96 60 23 65 67 49 35 37 86 93 44 62 11 32 95 34 57 58 54 62 41 94 54 60 51 62 69 11 96 68 4 80 74 94 55 31 10 24 25 14 31 48 50 84 26 18 78 79 33 21 80 10 95 92 82 95 62 94 41 83 1 2 62 18 32 72 63 81 25 0 3 44 15 19 39 67 21 88 87 19 34 30 16 52 73 38 89 17 31 41 27 32 37 7 11 70 13 55 70 66 35 28 91 74 67 3 83 23 70 77 18 44 64 19 43 37 17 19 36 49 71 100 5 34 73 8 25 56 74 11 98 13 89 2 3 69 25 68 97 100 81 81 6 78 54 96 77 46 66 28 52 78 69 60 82 56 25 7 91 41 30 47 85 36 79 20 50 49 0 67 63 11 41 29 35 10 52 81 79 81 43 10 42 2 63 55 56 64 27 6 8 24 18 83 79 58 68 34 12 98 96 61 62 8 0 50 3 38 47 51 43 19 66 82 11 87 18 19 17 36 22 93 40 82 32 52 89 82 81 52 63 9 51 69 12 41 72 4 26 8 48 51 45 76 100 37 71 54 77 98 60 1 77 79 54 65 2 35 16 19 41 17 74 52 45 93 19 11 84 1 12 47 73 21 32 62 91 32 4 3 16 75 44 70 51 56 54 80 70 95 68 61 68 81 3 33 94 49 41 61 36 17 67 29 58 91 27 46 27 79 73 41 34 37 62 96 90 43 25 86 0 26 79 41 35 59 38 81 38 47 14 11 52 88 84 59 74 89 95 36 55 54 75 65 7 58 76 46 6 55 29 84 76 71 64 36 69 28 53 32 76 6 32 7 86 29 97 53 68 36 12 66 48 26 33 44 36 74 88 39 53 42 3 33 27 34 68 10 97 76 63 7 69 6 31 86 69 59 89 50 38 61 90 15 84 26 31 40 48 64 31 64 81 10 66 11 13 37 20 44 26 97 76 82 4 54 76 89 1 100 98 89 41 86 98 60 51 72 55 35 22 66 9 48 100 23 22 78 86 89 18 25 22 66 55 77 99 0 50 84 62 81 55 67 3 67 17 63 98 24 25 28 20 54 27 22 41 28 43 97 3 36 23 86 51 69 57 44 79 74 75 34 78 6 62 54 87 52 39 1 72 37 4 72 0 33 12 22 88 34 47 57 44 82 27 1 49 33 76 37 93 37 47 0 71 1 81 62 48 86 63 43 72 88 61 76 46 58 76 10 95 92 40 35 80 62 88 22 96 73 62 49 75 27 9 29 22 90 28 29 98 69 69 26 88 96 73 88 52 27 79 32 91 41 77 77 90 70 82 95 58 7 54 50 73 60 35 34 33 98 24 49 88 35 28 4 86 18 1 10 67 65 100 65 41 74 34 92 96 34 1 21 42 27 99 98 61 5 27 78 65 12 57 40 91 22 16 6 76 14 82 90 10 12 13 28 32 62 71 2 52 5 1 13 72 32 26 82 49 65 1 75 92 10 28 87 64 2 2 34 22 2 85 24 24 77 73 18 69 95 38 48 62 84 73 74 19 89 41 52 16 2 95 33 37 14 66 52 3 60 46 16 80 63 26 57 17 55 85 35 14 35 54 89 35 63 8 94 2 88 88 60 79 77 18 90 5 43 30 54 66 56 6 73 75 33 25 32 54 13 36 98 98 91 40 44 5 52 47 93 84 48 10 5 36 80 86 69 98 65 5 93 1 92 43 29 82 42 88 71 75 83 58 38 3 42 23 29 71 32 52 78 33 60 36 37 97 99 12 81 91 35 77 89 94 23 30 53 71 6 88 29 13 53 75 92 55 30 6 59 17 12 47 19 58 15 71 19 76 99 76 96 11 35 55 35 35 91 19 55 38 87 30 26 27 44 17 94 58 18 30 18 16 30 12 72 7 74 35 27 37 6 100 96 1 62 42 6 44 80 63 53 37 69 61 40 70 77 37 32 26 30 71 50 95 91 65 40 68 95 56 83 90 33 9 76 48 26 70 11 34 10 11 12 1 50 50 41 43 26 67 9 85 11 88 38 57 21 74 73 87 62 45 19 81 34 84 84 25 23 2 41 61 30 58 92 70 23 70 98 54 36 87 61 88 1 68 32 77 50 36 9 3 59 43 77 6 69 25 93 17 2 91 89 54 66 85 31 15 98 30 89 17 80 20 68 83 76 92 31 32 96 92 38 22 18 74 11 66 47 97 68 69 55 74 76 26 36 44 65 97 43 42 10 100 54 100 42 94 40 39 90 23 27 100 65 12 82 56 24 27 98 36 9 73 2 76 78 65 37 43 67 20 25 53 83 28 27 40 72 23 28 31 11 85 9 97 92 82 4 61 94 23 33 63 88 36 63 16 52 74 76 29 84 88 65 87 35 8 81 81 64 31 78 7 0 71 30 22 30 69 77 33 51 26 67 82 87 95 62 91 86 5 90 44 62 5 3 79 31 26 76 89 12 50 59 70 12 97 51 20 88 97 97 15 87 87 99 94 89 21 66 42 18 0 95 69 91 35 79 3 60 2 84 36 75 55 97 30 22 14 1 6 36 81 26 1 34 43 86 33 24 100 65 95 52 17 61 11 27 64 78 62 68 6 18 29 31 97 84 54 20 44 53 24 52 100 76 37 40 6 91 61 52 78 69 22 8 36 83 40 76 78 44 72 48 23 0 46 26 41 52 91 61 82 9 34 34 31 16 0 9 70 8 21 77 83 5 0 63 18 34 71 39 23 9 51 99 80 79 8 34 26 42 64 35 91 0 31 86 66 74 91 11 30 91 19 86 34 91 97 44 83 70 54 93 91 7 52 24 83 58 65 26 18 25 100 34 41 20 99 80 20 69 30 97 3 62 44 95 100 32 27 62 54 36 79 33 12 0 22 1 13 19 64 69 77 48 98 60 69 21 48 19 3 96 13 80 36 22 43 19 48 69 16 42 65 4 86 64 66 69 59 34 31 43 24 25 36 16 66 51 67 6 97 18 31 91 16 13 3 78 11 81 39 63 40 67 45 50 26 82 8 36 50 97 19 90 76 1 27 13 25 46 80 23 13 23 4 49 38 36 42 97 62 80 20 82 96 41 66 92 88 25 38 37 39 100 83 11 30 64 97 47 32 3 91 57 16 12 95 20 95 28 59 18 20 96 41 2 31 42 15 79 94 0 19 50 31 87 43 14 52 2 46 41 79 67 49 51 58 28 78 59 2 55 19 94 63 7 89 5 8 14 6 33 76 14 79 97 52 90 35 96 3 26 6 86 97 83 89 38 19 92 16 52 0 1 12 73 45 78 42 55 9 92 13 93 57 82 41 76 65 19 95 72 84 64 96 96 43 53 93 92 28 52 82 83 51 70 81 33 42 44 87 9 66 39 12 5 81 30 74 59 91 42 90 55 23 7 61 10 97 57 66 99 53 87 91 67 41 94 12 65 56 61 86 39 76 29 59 73 61 41 42 88 100 91 16 10 5 49 17 45 1 73 98 67 64 52 64 87 52 87 86 63 58 33 11 40 66 52 42 84 11 76 77 57 12 61 21 61 87 65 72 5 78 89 27 10 36 63 0 83 87
arg dtype str int64
out int64 - : 2571
case uint8/40x40-as-float32
tol 0
in x uint8 40,40 : 255 0 79 2 21 23 20 6 16 18 24 31 84 34 2 82 96 97 36 6 55 52 26 54 26 96 60 23 65 67 49 35 37 86 93 44 62 11 32 95 34 57 58 54 62 41 94 54 60 51 62 69 11 96 68 4 80 74 94 55 31 10 24 25 14 31 48 50 84 26 18 78 79 33 21 80 10 95 92 82 95 62 94 41 83 1 2 62 18 32 72 63 81 25 0 3 44 15 19 39 67 21 88 87 19 34 30 16 52 73 38 89 17 31 41 27 32 37 7 11 70 13 55 70 66 35 28 91 74 67 3 83 23 70 77 18 44 64 19 43 37 17 19 36 49 71 100 5 34 73 8 25 56 74 11 98 13 89 2 3 69 25 68 97 100 81 81 6 78 54 96 77 46 66 28 52 78 69 60 82 56 25 7 91 41 30 47 85 36 79 20 50 49 0 67 63 11 41 29 35 10 52 81 79 81 43 10 42 2 63 55 56 64 27 6 8 24 18 83 79 58 68 34 12 98 96 61 62 8 0 50 3 38 47 51 43 19 66 82 11 87 18 19 17 36 22 93 40 82 32 52 89 82 81 52 63 9 51 69 12 41 72 4 26 8 48 51 45 76 100 37 71 54 77 98 60 1 77 79 54 65 2 35 16 19 41 17 74 52 45 93 19 11 84 1 12 47 73 21 32 62 91 32 4 3 16 75 44 70 51 56 54 80 70 95 68 61 68 81 3 33 94 49 41 61 36 17 67 29 58 91 27 46 27 79 73 41 34 37 62 96 90 43 25 86 0 26 79 41 35 59 38 81 38 47 14 11 52 88 84 59 74 89 95 36 55 54 75 65 7 58 76 46 6 55 29 84 76 71 64 36 69 28 53 32 76 6 32 7 86 29 97 53 68 36 12 66 48 26 33 44 36 74 88 39 53 42 3 33 27 34 68 10 97 76 63 7 69 6 31 86 69 59 89 50 38 61 90 15 84 26 31 40 48 64 31 64 81 10 66 11 13 37 20 44 26 97 76 82 4 54 76 89 1 100 98 89 41 86 98 60 51 72 55 35 22 66 9 48 100 23 22 78 86 89 18 25 22 66 55 77 99 0 50 84 62 81 55 67 3 67 17 63 98 24 25 28 20 54 27 22 41 28 43 97 3 36 23 86 51 69 57 44 79 74 75 34 78 6 62 54 87 52 39 1 72 37 4 72 0 33 12 22 88 34 47 57 44 82 27 1 49 33 76 37 93 37 47 0 71 1 81 62 48 86 63 43 72 88 61 76 46 58 76 10 95 92 40 35 80 62 88 22 96 73 62 49 75 27 9 29 22 90 28 29 98 69 69 26 88 96 73 88 52 27 79 32 91 41 77 77 90 70 82 95 58 7 54 50 73 60 35 34 33 98 24 49 88 35 28 4 86 18 1 10 67 65 100 65 41 74 34 92 96 34 1 21 42 27 99 98 61 5 27 78 65 12 57 40 91 22 16 6 76 14 82 90 10 12 13 28 32 62 71 2 52 5 1 13 72 32 26 82 49 65 1 75 92 10 28 87 64 2 2 34 22 2 85 24 24 77 73 18 69 95 38 48 62 84 73 74 19 89 41 52 16 2 95 33 37 14 66 52 3 60 46 16 80 63 26 57 17 55 85 35 14 35 54 89 35 63 8 94 2 88 88 60 79 77 18 90 5 43 30 54 66 56 6 73 75 33 25 32 54 13 36 98 98 91 40 44 5 52 47 93 84 48 10 5 36 80 86 69 98 65 5 93 1 92 43 29 82 42 88 71 75 83 58 38 3 42 23 29 71 32 52 78 33 60 36 37 97 99 12 81 91 35 77 89 94 23 30 53 71 6 88 29 13 53 75 92 55 30 6 59 17 12 47 19 58 15 71 19 76 99 76 96 11 35 55 35 35 91 19 55 38 87 30 26 27 44 17 94 58 18 30 18 16 30 12 72 7 74 35 27 37 6 100 96 1 62 42 6 44 80 63 53 37 69 61 40 70 77 37 32 26 30 71 50 95 91 65 40 68 95 56 83 90 33 9 76 48 26 70 11 34 10 11 12 1 50 50 41 43 26 67 9 85 11 88 38 57 21 74 73 87 62 45 19 81 34 84 84 25 23 2 41 61 30 58 92 70 23 70 98 54 36 87 61 88 1 68 32 77 50 36 9 3 59 43 77 6 69 25 93 17 2 91 89 54 66 85 31 15 98 30 89 17 80 20 68 83 76 92 31 32 96 92 38 22 18 74 11 66 47 97 68 69 55 74 76 26 36 44 65 97 43 42 10 100 54 100 42 94 40 39 90 23 27 100 65 12 82 56 24 27 98 36 9 73 2 76 78 65 37 43 67 20 25 53 83 28 27 40 72 23 28 31 11 85 9 97 92 82 4 61 94 23 33 63 88 36 63 16 52 74 76 29 84 88 65 87 35 8 81 81 64 31 78 7 0 71 30 22 30 69 77 33 51 26 67 82 87 95 62 91 86 5 90 44 62 5 3 79 31 26 76 89 12 50 59 70 12 97 51 20 88 97 97 15 87 87 99 94 89 21 66 42 18 0 95 69 91 35 79 3 60 2 84 36 75 55 97 30 22 14 1 6 36 81 26 1 34 43 86 33 24 100 65 95 52 17 61 11 27 64 78 62 68 6 18 29 31 97 84 54 20 44 53 24 52 100 76 37 40 6 91 61 52 78 69 22 8 36 83 40 76 78 44 72 48 23 0 46 26 41 52 91 61 82 9 34 34 31 16 0 9 70 8 21 77 83 5 0 63 18 34 71 39 23 9 51 99 80 79 8 34 26 42 64 35 91 0 31 86 66 74 91 11 30 91 19 86 34 91 97 44 83 70 54 93 91 7 52 24 83 58 65 26 18 25 100 34 41 20 99 80 20 69 30 97 3 62 44 95 100 32 27 62 54 36 79 33 12 0 22 1 13 19 64 69 77 48 98 60 69 21 48 19 3 96 13 80 36 22 43 19 48 69 16 42 65 4 86 64 66 69 59 34 31 43 24 25 36 16 66 51 67 6 97 18 31 91 16 13 3 78 11 81 39 63 40 67 45 50 26 82 8 36 50 97 19 90 76 1 27 13 25 46 80 23 13 23 4 49 38 36 42 97 62 80 20 82 96 41 66 92 88 25 38 37 39 100 83 11 30 64 97 47 32 3 91 57 16 12 95 20 95 28 59 18 20 96 41 2 31 42 15 79 94 0 19 50 31 87 43 14 52 2 46 41 79 67 49 51 58 28 78 59 2 55 19 94 63 7 89 5 8 14 6 33 76 14 79 97 52 90 35 96 3 26 6 86 97 83 89 38 19 92 16 52 0 1 12 73 45 78 42 55 9 92 13 93 57 82 41 76 65 19 95 72 84 64 96 96 43 53 93 92 28 52 82 83 51 70 81 33 42 44 87 9 66 39 12 5 81 30 74 59 91 42 90 55 23 7 61 10 97 57 66 99 53 87 91 67 41 94 12 65 56 61 86 39 76 29 59 73 61 41 42 88 100 91 16 10 5 49 17 45 1 73 98 67 64 52 64 87 52 87 86 63 58 33 11 40 66 52 42 84 11 76 77 57 12 61 21 61 87 65 72 5 78 89 27 10 36 63 0 83 87
arg dtype str float32
out float32 - : 4520b000
case uint8/40x40-as-float64
tol 0
in x uint8 40,40 : 255 0 79 2 21 23 20 6 16 18 24 31 84 34 2 82 96 97 36 6 55 52 26 54 26 96 60 23 65 67 49 35 37 86 93 44 62 11 32 95 34 57 58 54 62 41 94 54 60 51 62 69 11 96 68 4 80 74 94 55 31 10 24 25 14 31 48 50 84 26 18 78 79 33 21 80 10 95 92 82 95 62 94 41 83 1 2 62 18 32 72 63 81 25 0 3 44 15 19 39 67 21 88 87 19 34 30 16 52 73 38 89 17 31 41 27 32 37 7 11 70 13 55 70 66 35 28 91 74 67 3 83 23 70 77 18 44 64 19 43 37 17 19 36 49 71 100 5 34 73 8 25 56 74 11 98 13 89 2 3 69 25 68 97 100 81 81 6 78 54 96 77 46 66 28 52 78 69 60 82 56 25 7 91 41 30 47 85 36 79 20 50 49 0 67 63 11 41 29 35 10 52 81 79 81 43 10 42 2 63 55 56 64 27 6 8 24 18 83 79 58 68 34 12 98 96 61 62 8 0 50 3 38 47 51 43 19 66 82 11 87 18 19 17 36 22 93 40 82 32 52 89 82 81 52 63 9 51 69 12 41 72 4 26 8 48 51 45 76 100 37 71 54 77 98 60 1 77 79 54 65 2 35 16 19 41 17 74 52 45 93 19 11 84 1 12 47 73 21 32 62 91 32 4 3 16 75 44 70 51 56 54 80 70 95 68 61 68 81 3 33 94 49 41 61 36 17 67 29 58 91 27 46 27 79 73 41 34 37 62 96 90 43 25 86 0 26 79 41 35 59 38 81 38 47 14 11 52 88 84 59 74 89 95 36 55 54 75 65 7 58 76 46 6 55 29 84 76 71 64 36 69 28 53 32 76 6 32 7 86 29 97 53 68 36 12 66 48 26 33 44 36 74 88 39 53 42 3 33 27 34 68 10 97 76 63 7 69 6 31 86 69 59 89 50 38 61 90 15 84 26 31 40 48 64 31 64 81 10 66 11 13 37 20 44 26 97 76 82 4 54 76 89 1 100 98 89 41 86 98 60 51 72 55 35 22 66 9 48 100 23 22 78 86 89 18 25 22 66 55 77 99 0 50 84 62 81 55 67 3 67 17 63 98 24 25 28 20 54 27 22 41 28 43 97 3 36 23 86 51 69 57 44 79 74 75 34 78 6 62 54 87 52 39 1 72 37 4 72 0 33 12 22 88 34 47 57 44 82 27 1 49 33 76 37 93 37 47 0 71 1 81 62 48 86 63 43 72 88 61 76 46 58 76 10 95 92 40 35 80 62 88 22 96 73 62 49 75 27 9 29 22 90 28 29 98 69 69 26 88 96 73 88 52 27 79 32 91 41 77 77 90 70 82 95 58 7 54 50 73 60 35 34 33 98 24 49 88 35 28 4 86 18 1 10 67 65 100 65 41 74 34 92 96 34 1 21 42 27 99 98 61 5 27 78 65 12 57 40 91 22 16 6 76 14 82 90 10 12 13 28 32 62 71 2 52 5 1 13 72 32 26 82 49 65 1 75 92 10 28 87 64 2 2 34 22 2 85 24 24 77 73 18 69 95 38 48 62 84 73 74 19 89 41 52 16 2 95 33 37 14 66 52 3 60 46 16 80 63 26 57 17 55 85 35 14 35 54 89 35 63 8 94 2 88 88 60 79 77 18 90 5 43 30 54 66 56 6 73 75 33 25 32 54 13 36 98 98 91 40 44 5 52 47 93 84 48 10 5 36 80 86 69 98 65 5 93 1 92 43 29 82 42 88 71 75 83 58 38 3 42 23 29 71 32 52 78 33 60 36 37 97 99 12 81 91 35 77 89 94 23 30 53 71 6 88 29 13 53 75 92 55 30 6 59 17 12 47 19 58 15 71 19 76 99 76 96 11 35 55 35 35 91 19 55 38 87 30 26 27 44 17 94 58 18 30 18 16 30 12 72 7 74 35 27 37 6 100 96 1 62 42 6 44 80 63 53 37 69 61 40 70 77 37 32 26 30 71 50 95 91 65 40 68 95 56 83 90 33 9 76 48 26 70 11 34 10 11 12 1 50 50 41 43 26 67 9 85 11 88 38 57 21 74 73 87 62 45 19 81 34 84 84 25 23 2 41 61 30 58 92 70 23 70 98 54 36 87 61 88 1 68 32 77 50 36 9 3 59 43 77 6 69 25 93 17 2 91 89 54 66 85 31 15 98 30 89 17 80 20 68 83 76 92 31 32 96 92 38 22 18 74 11 66 47 97 68 69 55 74 76 26 36 44 65 97 43 42 10 100 54 100 42 94 40 39 90 23 27 100 65 12 82 56 24 27 98 36 9 73 2 76 78 65 37 43 67 20 25 53 83 28 27 40 72 23 28 31 11 85 9 97 92 82 4 61 94 23 33 63 88 36 63 16 52 74 76 29 84 88 65 87 35 8 81 81 64 31 78 7 0 71 30 22 30 69 77 33 51 26 67 82 87 95 62 91 86 5 90 44 62 5 3 79 31 26 76 89 12 50 59 70 12 97 51 20 88 97 97 15 87 87 99 94 89 21 66 42 18 0 95 69 91 35 79 3 60 2 84 36 75 55 97 30 22 14 1 6 36 81 26 1 34 43 86 33 24 100 65 95 52 17 61 11 27 64 78 62 68 6 18 29 31 97 84 54 20 44 53 24 52 100 76 37 40 6 91 61 52 78 69 22 8 36 83 40 76 78 44 72 48 23 0 46 26 41 52 91 61 82 9 34 34 31 16 0 9 70 8 21 77 83 5 0 63 18 34 71 39 23 9 51 99 80 79 8 34 26 42 64 35 91 0 31 86 66 74 91 11 30 91 19 86 34 91 97 44 83 70 54 93 91 7 52 24 83 58 65 26 18 25 100 34 41 20 99 80 20 69 30 97 3 62 44 95 100 32 27 62 54 36 79 33 12 0 22 1 13 19 64 69 77 48 98 60 69 21 48 19 3 96 13 80 36 22 43 19 48 69 16 42 65 4 86 64 66 69 59 34 31 43 24 25 36 16 66 51 67 6 97 18 31 91 16 13 3 78 11 81 39 63 40 67 45 50 26 82 8 36 50 97 19 90 76 1 27 13 25 46 80 23 13 23 4 49 38 36 42 97 62 80 20 82 96 41 66 92 88 25 38 37 39 100 83 11 30 64 97 47 32 3 91 57 16 12 95 20 95 28 59 18 20 96 41 2 31 42 15 79 94 0 19 50 31 87 43 14 52 2 46 41 79 67 49 51 58 28 78 59 2 55 19 94 63 7 89 5 8 14 6 33 76 14 79 97 52 90 35 96 3 26 6 86 97 83 89 38 19 92 16 52 0 1 12 73 45 78 42 55 9 92 13 93 57 82 41 76 65 19 95 72 84 64 96 96 43 53 93 92 28 52 82 83 51 70 81 33 42 44 87 9 66 39 12 5 81 30 74 59 91 42 90 55 23 7 61 10 97 57 66 99 53 87 91 67 41 94 12 65 56 61 86 39 76 29 59 73 61 41 42 88 100 91 16 10 5 49 17 45 1 73 98 67 64 52 64 87 52 87 86 63 58 33 11 40 66 52 42 84 11 76 77 57 12 61 21 61 87 65 72 5 78 89 27 10 36 63 0 83 87
arg dtype str float64
out float64 - : 40a4160000000000
case float32/40x40
tol 0
in x float32 40,40 : 3fe71934 bed7fb96 bf81c3e3 bf876fbc bf1e9b26 3f331867 bfa05422 bffb349a 3fda8125 be92c7e4 3ee3fcf8 3f02ca33 bf6790f9 3e983a02 3ed254e1 3f20562a bffd3cab 3db98a2e 3e9659d9 3f127862 bfa04398 bf27a708 3e7db7e0 3e86f7e4 bffe17ee 3fc23b13 bf8206b6 3f72948a bf83ba0d bd847cc3 3fd9360b bf7623bb bf6aea2c 3dd046b3 bffb8119 3e621e10 bdc30d3c 3fc4a5d0 3fc2236a bfb4d1a2 3fc2f953 bfa43336 3f08991a 3edbf97d bfd7c7e1 3ea00774 bf89227c 3e93c4d5 3fba6aeb bea16f1a be06d996 bf6bcdc3 3e88d36c be3a3d8f bfcd700e 3f32c6af be3de40a 3fa0e4bd 3fe36f51 3e3b01e1 3f5f5841 3f924608 bf913acd 3f8ba3a0 be8c2ed8 3ed96864 bfa8e1e2 bf40a0bd bf192108 3f8d69e3 3ec3f2f5 bf56f415 3e85d355 bf86c6c9 bff253a2 bfadf40e 3e3180b9 bf8a304c be8dbaff bee2a334 3e0940c3 bf574d2d bfda6113 3f447f5b 3f6b8eae bef45abe bffa8624 bf261e68 3fe37764 3fd3b0d3 bf974e70 bf94c955 bf38b82e 3d874fe3 3fea89dc bfa48acf 3f6ac541 bf1fb2be 3f6dd046 bfd149eb bf9c1c5d 3f9949e4 3e75b7cf 3cd596b8 3e3de1fb 3ffed8f3 bfcb62b4 bfdce1bf bfa61ba1 3e614431 bfa1cf0f 3fc11793 3f36d01f bfa6b9e9 3f2f59ce bd8dc0f3 3f9e8137 bf5dd89d 3fe48db5 3e739010 3fcc5987 3f5912c6 3edd743e 3fe5251d 3ff389db beb2702f 3e9762de bfd502c6 bf41904a bfe73eb9 bf434e6a 3f5f6c62 bf3900a9 bf142bf5 3fd253c8 bfcd0a36 bffd8acb 3fdaf8e4 bf45c7e4 bf431e2c 3fd642a8 bfe6cbcb 3f63733f 3fd53385 3f5e2d42 3e83b1a6 3f53ca89 bfa55097 bfccdf1e 3f1e07c0 3faf96e3 3fbce524 be6bbd61 bfc3f06a 3fcc6868 3f1c4079 bf3629a1 bffd4642 3d30c6e6 3f33a3a1 3ffbcf07 bf842859 be69a2a9 3fd505db 3f7a301e 3fb86b8d bf2322de 3f0cfdca bf391986 3eba0d5a bfb0714c 3f64cdd5 3fa73646 3fb406dc 3fe262e1 bf20e66c 3ef03a5d bfdff63f bf47f7e4 bf8bd9b8 3ff2c36e bdf949e8 bfff80ed 3ff1235f bfed5981 bf596076 bf7792ff 3f53626d bfc1fe38 bee22c08 bf885b57 bfb80f6d 3fec5a5d 3deda129 3fdf7235 3fc59b9b bfc9c010 3f882dd5 3fd957ad bfadef44 3f88d190 3ff6879e bfb1efbe bfa38b86 bfc47f23 bf47cacb 3ed2e884 3fac6588 3f5c0295 bc3c1e45 bd52ce55 3f102894 3e62cdc5 3fdc2cc3 bf6d2fb0 3fbe0872 3ffae3ce babf719c 3f9ae658 3f8bb3f9 bfb2ea04 3f6124e2 beb8f766 beeec7ff bfac7445 3fa4666e bf9bc63c 3f37f2f6 bfe100c6 3f7b9d16 3fa72395 bfbf68d9 3f9d8bc4 3f93329c 3e560f8c 3f51750a 3ed5be17 3f7dbb94 3f902e30 3f35a676 bfb408b5 bed2004f 3ff6bc13 3f050453 3fdf2382 bfd532e8 bf34d3b8 3fe8d043 bfed810b bfa290cf 3f60016f 3fef4edf bf363b9a 3fce772a 3c4b762e 3f95939a 3fd877c4 3e86fcaa 3f4ce637 bea6472f bfdb8ad1 3f05f6cb bf317709 3fdc3f62 3fc1ffeb bf7d63f8 bf5b7712 bfdbe675 bde40e87 3f909f21 3e935534 bfeb31e4 bff765d1 3f03c4bb 3fcc98ae bfcee5e4 3fb09462 3f8fad7a bf442ca3 3f6ec07f bf940659 3f1cefd9 3f40d380 3fa10728 bfcca76b bfc7a762 bfa53996 3f76a58b 3ffa002d be96310e bff7ba8c 3f4b419d 3fdf222c bfa8f66c bf68c98c 3fb6d537 3eb40b6b bcdd6966 3f9b8f48 bf0b8adf 3fdb7fe7 bfdffc3c 3fc65510 bf5f619a bfcc9d7a bf6f0406 3ffd48b6 3ff98acc bf742018 bfdee6f9 3faa70a3 bfbabfcc 3d454a93 3fcc43d4 bfe7e310 3f466a21 3fc67845 bd1267cf 3f86b54d 3fb92870 3fb88cfc 3dbdc218 3fcdc8a6 beee5f5f bff98b52 bf966ff4 bf5af90e 3f4664db bf62f142 3fc3cd27 3f6d563d 3fdd63db bfd7277d bfb408c8 bfda9633 3df1a62c 3fd6ecdd bd922b99 3fb86bea bd3ed9b8 bf1377c7 3fd72997 bf839b0f 3fd2c504 be18a8f6 3fc13e58 be5975ec bfa85b7f bf601937 3f76ebae 3f7c4f6c bf0da79e bfbc0dd2 bed94cf4 bfdc4740 3f9ac5d3 3fd5ef12 bf4943f7 3f460d25 bff02801 bf457781 3e9e9134 3fae18df beb94de0 3e83e77c 3f207699 bf4f188c 3f99d085 3f8d5069 3f78010d bfa05e32 be2f759b 3fb24350 bfca0f64 be8cb75b 3f8ce6a4 3fc9f25a 3fb23341 3f75b710 3ffdb05a 3f80ef41 bfad4d60 3d9e2f09 3f17ddcb 3fc2cc8b 3f9bf330 3db60c4e bfa15e4a 3fb4693f 3e250c91 3ebfc709 bff723ed 3f2afe89 bf2f6d2b bffcabad 3f3816d2 bfa3e43f bb5e08c9 3f42debc 3fd259d4 3f88a8a1 3fa9ab51 3f299aaf bf571903 3ff71dea bfad48b1 bfedcda9 bf37c127 bfa1814a 3f94bca7 3f85c2ca 3ff74fde 3e1baaa7 3f3d9a13 3f2c534f 3ff72860 bff96ca3 3f8ae9db 3f9b1502 bfd82a4e 3fb35d0f 3ffb7306 bf6b7235 bfb86f60 bf37c71a 3f8d5340 3f7b065f 3ed0587e bf145486 3c03ba7a 3f35c09d 3e700132 3ecab9a1 3fef71b8 bf743f6b 3f904396 bf8a8914 bfaa605e 3fc823ab 3f7e1009 bf482600 3fb1c31e bffd5138 bfbf47e1 3e2c780a 3ef633ab bfad9899 bea71956 bf9091b4 3feb7166 bfabe3b7 bd6ef2a7 3f6eb06a 3e859136 3e3eb6bb 3ef916a8 3f78def4 be2561d3 bf7e1a88 3fcb800b bfabd240 bdf46869 3fe0518f 3fc80e58 3ff6a65a bf8b03bc 3fd3eff6 3f2a28c2 bf516059 3eafd36f 3d0d4616 3f903eb9 bf9ec2ef bfb74685 3e90fb3e bffb9446 bff358cb 3fb4f349 be9b082a bf276b03 bf28b1ba bf172eae 3f30afdf 3f6a0b80 bf069277 3fc2b5e3 3fd9ee1d 3eb1c059 3fd3acd6 bf993e27 3f46cd76 be3f614e bfad5b71 bf47d646 3fa6fef4 3f8bd921 bf94f147 3ff592c6 3d50dad2 bfbb3034 3f9cc59e bf8d5e48 bffb5a30 beb72312 3ee8b47e 3fb38ce5 bfba1870 bf17ca6d 3fca1734 bf98d66d 3ff44d34 3fa4d615 bf1acfb5 3f70741d 3f16554a 3fca5e80 3f78f023 3f805184 bfd2aba0 bfccde4b 3f49e25c bfdc4cb6 bee5184f 3ee05320 3d5e845b 3fb09fb1 3e1ad17e 3ff5d9b8 bd998735 3fdfc678 3f9d8667 bfa0b562 3f6f0245 bfc0b54b bffd4001 bfd95942 be6f64d2 bfecaa58 bff277ea be4e6f9f 3fa8dae0 3f5f1077 bfc3db62 bf95943e 3fc8fb76 bcf4279e bd331da7 3fb1e780 bf013123 bfe658d7 3faf8c1c 3f91efa8 3fa72db7 3fbe546f bfc96a64 bfb96967 bfc821b2 bfbdca4f 3ddac190 3f8ea45c bf780d9b 3eb83f5a 3fb96639 3f926ad5 be8712f5 3fff6df7 beeda386 3e080bf2 3fa24d8f 3fb38178 3ec893ee 3faedb8b 3f4c1d5e bfe568b7 bfef3f18 bd8c2e72 3f548962 bf98947a 3f8b27d6 be25c1bd 3f79e86f 3fca695c 3f7d2684 bcc758ce 3eed22ea bee26517 bf833b6d bedba3d3 3f44399a 3fef8ba1 bf170907 bfa634b9 bfc3ebf6 3f98bbba 3ffb3378 bfd7b595 3f4686fb 3fbe9450 bf537608 be3338ca bf47498d 3fab210f 3e7bdf25 3f472331 bfb98339 3f9fc7f5 3fd1f558 3fde31bb bf140887 bee379a0 3f85a0f4 3ffa2c6d 3df8a908 bf376a14 3fa38e47 bff5e420 3f6f201d 3eb0b8f1 3f20fb77 bf139c91 bfd04bac 3fe9e992 3fe6fd51 3d9c4ee5 be43b663 3f5db18d 3f031b96 bfb28195 3f5789a4 bf839ea5 3fd4b646 3e9a725e 3eeb2e19 bfe64275 3fde5a4c 3e1f1dd8 bdfd22ad bf54806b bfa01bac 3ec1f0f2 3e465ddd 3f9eec99 3fe96a73 3f2d1922 3e92ff55 be90aa1a 3f39555c 3f9252a9 be86c7a9 3fa87c7b 3fa4e7f5 3e0c0f0b 3e020d9d be55d8f3 3dfa83dc 3f6e079a bfebc15b 3fb4754b 3f2d2591 be28e9f6 3fba794b 3f8106ce bfd6ac0b 3fb714ff bdeccf46 bfcb5636 bec8549b bfccc330 3f87616d 3f840c7c 3cedcf14 3e0cadf4 bffe3d74 3f25240f 3fa18e92 3e0c25a7 bd33bdc1 bfc976fd bf6070a4 3fae5ee8 3f661ee6 bfdd2cae 3f76a67c bea0e76b 3ff7a72a bf8f8bb4 bf993ed5 bf9e44ce 3fb66b3c bfd7471a bfe590b1 3f29fe26 3fc20dcc 3f35dad5 bfb4cf2b 3f2a3052 bfbb3e2d 3f416371 bec935a8 bef04b52 3faed9ef bf26ea26 3fbbfe8a bf985ef3 bf0c3c4f be8a5ead 3f7a21ba bf9ff032 3ee06e81 bfc9b23c 3fc5a7b7 bccfddc5 bf1d99dd 3e80d1be 3f98a2a1 bf5b0921 bfea5b0c bef0adce 3fd11058 3d7cffc8 3caa21ae bfa0815e 3f10b47f 3f0bf834 3f77310a 3cd659d2 bffaa493 3f748d2f 3fb8c5ff beaeb936 bfcdcf6f 3fda45b1 3f3cbce2 bf06a2d8 3e5777b0 bf52db24 bf4db4a6 bfa515a2 3fb14bcc bfcaf1b0 bff3ab7b 3fb72f44 bf9629f9 bf89b554 bfb354dc bce054e6 3ff94230 bfb1b5de bfe4d448 3f467a24 bfc7bf2b bfbe45e9 3ff9dcee 3f5f547c bfcc0913 3e8a3665 3f0e6fcc bfc50c2a bf70aa4c bf30a999 3f7542bc 3f219473 bfd494ed 3dc261cc 3f22bee8 3dbfb3bb 3eeea2bf 3f55e7c0 bfe858ba bf210c31 3f8d8c7d bf1a6ab1 bfeb244f bfbaa0c8 3fd4a22b 3fa538b6 3f9426a9 bfe96e94 bed22e32 bfa46ff4 bf984811 3fd84d55 3fe26328 3f317af3 bf9df406 bfa54d79 3da03933 be922149 bec0b671 bf58bd78 bff21156 bf8ed556 3fe3dcaa 3e26922e be8e6b1a 3fe04b89 bf82bb6c bdc2e783 3e942442 be250801 bfc52e7f bfae6a93 bf83fce7 3d175b0b 3fa5d696 be8f88f4 bfcd774b 3fb93d02 bfc338a2 3c1720da 3d3da4a0 bfdcd9ed 3f214dd2 bf471f94 bfb944f4 3fbbcbc5 3fa71993 3fc63433 bf4c1984 bfc2253d bef79398 bf373156 bf74862d bf55823f 3f7bc932 bfa090a2 3f9f4239 3edf4b36 bfa9ee17 bfbb3361 3feb8a5f bfee8142 3f9b63bf bf90c240 3f084e34 bfe9513d bf818add 3f990f42 bfb06b7d 3f7f92af bf9d5dbd 3fcdd44a 3fdd3e43 3e857be6 3f3b4965 bf03401a 3e245737 3e4b93b0 bfc2349b 3eef868e 3f98d535 bf7b6e0b 3f82b2fe 3fa68a0a bf2afbf9 bfeed7b3 3ff8ea1f be9d1884 bf9b52a8 bf0fdabd 3f9a4496 3fc430f0 3fd054c8 bfe4b6df 3fbc146b bfc5a0b2 be86d6e7 bff8eb66 bfff3b6f bfad3cd7 3f4e022b 3fbd8cff 3f9cfefa 3f602758 3f88ce05 3eda29c1 3fae5d1d bf9c82ff be58457b 3fae526a 3fe553e2 3ebc2d40 bf40a1f3 be0b3d8b bcbc202e 3efa7f12 bf91a3f5 bf6f8e68 befa8d62 bfc8122e 3fbd589b 3fdc4aa1 3feb48e9 bd867dc9 3f00ba74 3fd50b73 3f0940c1 bf8a8e03 bf867f05 3feb1eda bd824d30 3f04ba92 3fc3dfad 3fbc072f 3f73447d 3f89f1a2 3ef2ce54 bf857bf2 3fa79da3 3f169a64 3fe79ce3 bf97cc15 3f826556 3fe68f13 bed2e37f 3fa5341c be7f1304 3f20f5d2 3dc87f8e bfb8b9ea 3e4e93c7 3e76e262 bf3c8453 be0eb690 3fb010fe 3f88c0b4 beb1cc3a 3fe9cf72 3f6ec98d bfb396b9 3fcd1962 3fa18273 3f4d1398 3f5bebe8 bf639f5f 3f359027 3fa798cc 3f52452d 3f2cda5f bff206fe bf79e08b 3e7f3fed bfb13c0d bf16285d bededfae 3f6843a9 bfde2a48 3fb1c01e 3f40df82 3f8c8059 3f9daaba bea9fd5d bf250d14 3fa16400 3fdbf751 bd36be43 3ff97287 3ebe4c53 3fd54312 3f5f10c9 bf05e154 3fa05d39 3ffd275f bfeedad8 bfeebfcc bfca1af4 3fb9396f bdbfcef2 bfd3d54e 3f9a4d13 bfc493ff bf8122ac 3d8afa00 bf420089 be4983bf be6a2b04 bfe6d314 bfcdf137 3fce76a8 3f409645 3ff51d0b bfabfe97 3fe249e4 3f025fa7 3f9c25b9 beb4f40c bf967a00 3fefcb9f beae27e9 bfd68a39 3f19e556 bfb15456 3df9fb95 3f333287 bf9b2a25 bfac5bd8 bf82a68f 3f822bf9 3fb214f9 3fd8b800 bf61ca6b 3f50cdef 3ff92386 bf1129f2 3f2c6f45 bfe17e94 3ec39b5a bfac188a 3ed5369c 3f33b805 bf310e74 bfacc0ef bf31f652 3f67cc87 3f81924d bff0966a 3e454ba7 bf67baa6 3ebbfe06 bf5bcfc7 3e11c7bb bf57621e 3fc6f1df 3ff3c3f3 3f213d16 bf43cabd 3f5e87c5 3efaba50 3fcb96d9 3fceb9e5 3e34b5c2 bf352b6f 3ecb049d 3fe56c47 3ff80f51 3ef955bb bf635814 3fe14a78 be41a662 3fccd6b2 be91641f 3face7b4 bebaa226 3fdf2b7d 3ffe7fd5 bed4bf96 3f1a3561 bef38303 3fb1dd6a bff7315f bfc59797 be5f8e6e 3eac5356 3fe016ba 3febbdd8 3ff84b27 beec64bd bfb03f63 bfc7c01d bff50bab bf9b6650 bff5ba40 bfdb8240 3f0324e0 bde6aa05 bfa55a7a bf6fefa1 3fbd45d4 3fde7aff 3e384d48 3ede16d6 bfd7cb01 bff464e1 bfb53fec 3fbc9200 3f6b660c 3f74f656 bf8668bf 3ff3a973 3fd17913 bfac31da 3f277ee4 bfdad93f bfdc03cb 3ffe82eb 3f65c49a bf3cf9a9 3ff2eab7 3fe646f7 3e133d7e 3f21dfc1 bff21eac be32ac43 bfbc0831 3ff46e58 bf8eff9c 3e010dca bf6cff6d 3f99de1c 3f8b9882 bf71b2f1 bf14c0b1 3f8fa6fd 3f9966d1 be5cae9a bf6f57db 3f31a253 3f9324dc 3fc0b325 3e5cc314 bf77774b bfde7bb8 3f3cd23b bf74a8b0 bfd8e87a 3fcd7eda 3ff8269d bfe07038 3dea0778 bfbac57d 3fb43642 3fddf214 bfddad99 bc5bcb1f 3f59f6c4 bf9288f2 bfbd133e bf0ad512 bd7b0aea 3f57c89b 3e99ba79 bfc766f5 3ff5396e bfb101f9 bf16cc81 3f17b551 bfa6fe1f bfdf9153 3f7f6c6a bf1d098d bfed0172 3faf00ff bed841e6 3fc274a5 3e7138e5 3e120def 3fa503d8 bfc32865 bf4b442d bfb40ca6 bfa88596 3ec3f2c2 3f13d93f 3f44f805 3fca2071 3fbd8137 bf31b40b 3f593c3f bf888154 3fd90caa be3acc1d be349147 bedfd8af bffe7c50 bf7ad771 3f030f4e 3f0b8a72 3fc9f532 bfd016a0 3f51efd5 bfc0c5ce bff1f914 bf9ee9b9 3ee7a961 bf0a4ecc 3faef983 3fcf90e1 3fb8b1d5 bfc5de52 be94d20e 3f9c749b be8a6fe9 3d1edfca 3e072a97 be73d735 be565182 3fb27755 bfc99956 beba853d 3f85b809 3f80d19c bf85ba9b 3fbef537 3ffd7f7b bfb54d22 bd787d85 3ff943f3 3ebe0734 3fdf67c1 3ec782b5 bf80b1b4 bfbb222a bfcd5620 be9598fb bde91e6b bfbee240 3fb045b9 bf9aceb3 bfbb3d1b bfcab64b be6bac46 3ff39e29 3fef8668 3f8f0831 bf2d32cb 3dd8e5eb 3f84e748 3f4c3da0 3fe3ba44 bf0bff91 3f3533c7 bfda7c18 bfae3b60 bf5dd88c 3f20a679 bf01fa65 3f35a457 bfcefa1a bfada9bb 3f59c386 3d877b2a bffe3074 3fcbccc3 3fb8ef7a bf373654 bef56ce5 3eff7e0b 3f9d9e07 3fe5d49f 3ffb1d17 3ff8eb54 bffe0fa9 beb3b844 bfd5a7c9 3fd5faae 3f429ab8 bfe3f6f1 3f33a422 bfc6d91e 3fbc2011 3f2d5ee8 bf6ee848 bda40155 bf15d1a6 3df0a1c5 3efbbe41 bf1f581e bfa4481e 3fa9e970 3fcc86fe bebcf655 3fea0c47 3fff8ef3 3f943265 bf94a6eb 3e6a4f40 bf682d52 3fd2f3f6 bfb2ef7d bfbef215 3f0a17ec 3f2b01d8 3fee5954 3fc91ec7 3f8dce02 bfae390b bf3611b6 3fef9036 bdda8199 3f1a9a95 3f4e9efa 3f1587e0 bf993602 3ecd4f3c 3ea7770d bed0c770 3e085d41 beb08e05 3f844884 bf80c53b 3f24fce4 bfd69200 3fa78867 3fe1ddb4 beff68f1 bfeede4d bfa8d4bb bfcd612c 3f94dbac bfff9e58 3fb1b282 3fdd41b3 bfe0d4b2 bfa3f3d3 3f3a28ef bf9e1a18 3f2e0006 3f60d979 bff80366 3fd2b1ef 3d01a63a 3fe861a6 3e1fba0a bf9be9aa be76d751 bff514b6 3f74059a 3f8fa458 3f967135 bfdcae4c bfd2bdd7 3eb1b556 3faf84d1 3d8d1eba bf93ed93 bfcce737 bf0e53b7 bf3b2123 bf9c79e0 3e190beb 3ddfe9a1 3e869c4f bf130d2c 3e8a19a3 bfcfa44e becc7f36 be00df49 bf3c6367 be1bbbe5 3fb2b983 3f7679d1 3f6808ee bf3f1d43 3fbb6e13 3f8701b6 3d731b77 bf2afdc6 bfde8edc be4352e7 bf1917cc bf8c1133 3eacca96 bf7dcc52 bf5f4b54 3f5010d2 bf84b665 3e06227e bf7b2b77 bfc46ef9 bff4eba8 bfb63141 be66584e bff5788c bff80002 3e20700c 3fa23eaa 3ffec771 bfc4e1ab bf350bad 3f8313f0 bf854d0c bf8e9ece 3f4f92e0 bff7fcc0 beac2d18 3f9cb88c bf8182b6 3ff5230f 3f4a87f7 3fe24ff4 bf3313cb 3e465aa2 3fe22150 3fbce3fe 3fb89083 3fcf129b bfa4bab8 bf061eda beb4e54b bf2a6816 3f837607 bfd1315b 3f4caab8 3fffbba2 3dc35101 bf9b827f 3f92b31c 3f2296c2 3f0f9525 3e53b577 bfa04a92 3f88846e 3e0b4cd2 3f1dcc29 3fcee302 bfa124ad bf028efc 3ec66541 3de29572 3f6b0721 3f92da27 3fa1ece9 bea2ff83 3e5117dc 3eb89b09 bf854f65 bfd35e08 3f6414cd beab078e bf12da0d beacb42b bf2326c8 3fceb748 3fb49d04 3ec71c46 bfd2db1b beffae80 3f272442 3f02c8dd 3e5b94ec 3cbad6d0 bfa4c482 3f15b2c0 bf8bf66d 3ec810b0 beef7850 beec17dc 3e70a7f6 bfadb8fb bfb42b19 3fb793b7 bfd44603 3fa08843 3ed6ba44 3f73727e 3ef45fd1 bfea617e bedaddeb 3fd054d8 bedc773b bfe6eeef bf922274 3d491000 3f04b840 bdf61356 3e6eba5d 3cb7ab6f 3fc79ae4 bd03af59 bee25a78 3f29f319 3f089a79 3ff1fee1 bfa784b4 befad6f1 be97ace4 bf6e035b 3f8b7642 3d4d8a48 bfb4cb35 3fc31875 bf65fbe8 bf53b020 bf292c18 3f991616 3fe28faf bf0a0531 3ff63766 bfbbe69e 3fb1983d bfa652bf 3d345c06 3eac420d bf4a5f45 3f623f23 3f29dafc 3e299d67 bf9b430d bf82c210 bfef4cd9 3f1b8090 3fcf9b43 bee18635 bfe75bdb 3feb82f3 3e41ab7f 3fca6cdb bfcf4ce4 3e969998 bf96eeb9 3fa3fbb7 bfd09b52 be74b897 3fd16506 bfee53de 3e12d280 3ff4d9fd bf90500e bf8452be 3f6b181a bffd4ce8 3ffd1d49 3e4ded34 3f9c0f82 bfab0395 be124dbb bfef2511 3ff88db7 be1185f7 bec24d5e bf964054 bf590a76 3fbb4671 3f3b08da bb9ec05d bfd273fb bf703635 bfa4352d 3e93af4d 3e25c3d3 3f21d4bb 3e3a0d14 bf062db2 3d8d5ad7 bfe9b956 beb5f8c0 bfe87814 bf9e57cf bdc701cf bff11989 3f83b09e 3fdccfab 3ffca199 3f9313e6 3f42c1da bf828161 3f5f7f20 3e3beae2 3eeb5d32 3fb342e7 3e24958e 3f233259 3fd47cd8 beb34018 bfa47dab 3e14f8cc bf48f14c bf49ea3d 3ffeba37 3ff72211 bf42cb9f bfdfa7a5 3f8327a2 bf99c9b0 bf24d3e1 bfc4ae1a be877301 3ea181dd be85701a bf6db4ea bee1fa73 3f2825f3 bfe190e9 bebd41ef 3ff4f6c6 be8372af 3ebb14ac 3fbb0273 3e0fb9e7 bfd095a8 bf8fa8f4 bf9252bc 3f3ec6e6 bfd18024 3fe56d67 bf59923a bf8a4b6c 3f5187a4 bfdc8dfc 3fb8f159 bf1612f5 3d1410a0 bf00fe94 bf370db7 bfe01945 bc7b4ee1 3fd1e51e 3fea344a bf21bbc8 3fd7bf63
out float32 - : 400838e2
case float32/40x40-as-float32
tol 0
in x float32 40,40 : 3fe71934 bed7fb96 bf81c3e3 bf876fbc bf1e9b26 3f331867 bfa05422 bffb349a 3fda8125 be92c7e4 3ee3fcf8 3f02ca33 bf6790f9 3e983a02 3ed254e1 3f20562a bffd3cab 3db98a2e 3e9659d9 3f127862 bfa04398 bf27a708 3e7db7e0 3e86f7e4 bffe17ee 3fc23b13 bf8206b6 3f72948a bf83ba0d bd847cc3 3fd9360b bf7623bb bf6aea2c 3dd046b3 bffb8119 3e621e10 bdc30d3c 3fc4a5d0 3fc2236a bfb4d1a2 3fc2f953 bfa43336 3f08991a 3edbf97d bfd7c7e1 3ea00774 bf89227c 3e93c4d5 3fba6aeb bea16f1a be06d996 bf6bcdc3 3e88d36c be3a3d8f bfcd700e 3f32c6af be3de40a 3fa0e4bd 3fe36f51 3e3b01e1 3f5f5841 3f924608 bf913acd 3f8ba3a0 be8c2ed8 3ed96864 bfa8e1e2 bf40a0bd bf192108 3f8d69e3 3ec3f2f5 bf56f415 3e85d355 bf86c6c9 bff253a2 bfadf40e 3e3180b9 bf8a304c be8dbaff bee2a334 3e0940c3 bf574d2d bfda6113 3f447f5b 3f6b8eae bef45abe bffa8624 bf261e68 3fe37764 3fd3b0d3 bf974e70 bf94c955 bf38b82e 3d874fe3 3fea89dc bfa48acf 3f6ac541 bf1fb2be 3f6dd046 bfd149eb bf9c1c5d 3f9949e4 3e75b7cf 3cd596b8 3e3de1fb 3ffed8f3 bfcb62b4 bfdce1bf bfa61ba1 3e614431 bfa1cf0f 3fc11793 3f36d01f bfa6b9e9 3f2f59ce bd8dc0f3 3f9e8137 bf5dd89d 3fe48db5 3e739010 3fcc5987 3f5912c6 3edd743e 3fe5251d 3ff389db beb2702f 3e9762de bfd502c6 bf41904a bfe73eb9 bf434e6a 3f5f6c62 bf3900a9 bf142bf5 3fd253c8 bfcd0a36 bffd8acb 3fdaf8e4 bf45c7e4 bf431e2c 3fd642a8 bfe6cbcb 3f63733f 3fd53385 3f5e2d42 3e83b1a6 3f53ca89 bfa55097 bfccdf1e 3f1e07c0 3faf96e3 3fbce524 be6bbd61 bfc3f06a 3fcc6868 3f1c4079 bf3629a1 bffd4642 3d30c6e6 3f33a3a1 3ffbcf07 bf842859 be69a2a9 3fd505db 3f7a301e 3fb86b8d bf2322de 3f0cfdca bf391986 3eba0d5a bfb0714c 3f64cdd5 3fa73646 3fb406dc 3fe262e1 bf20e66c 3ef03a5d bfdff63f bf47f7e4 bf8bd9b8 3ff2c36e bdf949e8 bfff80ed 3ff1235f bfed5981 bf596076 bf7792ff 3f53626d bfc1fe38 bee22c08 bf885b57 bfb80f6d 3fec5a5d 3deda129 3fdf7235 3fc59b9b bfc9c010 3f882dd5 3fd957ad bfadef44 3f88d190 3ff6879e bfb1efbe bfa38b86 bfc47f23 bf47cacb 3ed2e884 3fac6588 3f5c0295 bc3c1e45 bd52ce55 3f102894 3e62cdc5 3fdc2cc3 bf6d2fb0 3fbe0872 3ffae3ce babf719c 3f9ae658 3f8bb3f9 bfb2ea04 3f6124e2 beb8f766 beeec7ff bfac7445 3fa4666e bf9bc63c 3f37f2f6 bfe100c6 3f7b9d16 3fa72395 bfbf68d9 3f9d8bc4 3f93329c 3e560f8c 3f51750a 3ed5be17 3f7dbb94 3f902e30 3f35a676 bfb408b5 bed2004f 3ff6bc13 3f050453 3fdf2382 bfd532e8 bf34d3b8 3fe8d043 bfed810b bfa290cf 3f60016f 3fef4edf bf363b9a 3fce772a 3c4b762e 3f95939a 3fd877c4 3e86fcaa 3f4ce637 bea6472f bfdb8ad1 3f05f6cb bf317709 3fdc3f62 3fc1ffeb bf7d63f8 bf5b7712 bfdbe675 bde40e87 3f909f21 3e935534 bfeb31e4 bff765d1 3f03c4bb 3fcc98ae bfcee5e4 3fb09462 3f8fad7a bf442ca3 3f6ec07f bf940659 3f1cefd9 3f40d380 3fa10728 bfcca76b bfc7a762 bfa53996 3f76a58b 3ffa002d be96310e bff7ba8c 3f4b419d 3fdf222c bfa8f66c bf68c98c 3fb6d537 3eb40b6b bcdd6966 3f9b8f48 bf0b8adf 3fdb7fe7 bfdffc3c 3fc65510 bf5f619a bfcc9d7a bf6f0406 3ffd48b6 3ff98acc bf742018 bfdee6f9 3faa70a3 bfbabfcc 3d454a93 3fcc43d4 bfe7e310 3f466a21 3fc67845 bd1267cf 3f86b54d 3fb92870 3fb88cfc 3dbdc218 3fcdc8a6 beee5f5f bff98b52 bf966ff4 bf5af90e 3f4664db bf62f142 3fc3cd27 3f6d563d 3fdd63db bfd7277d bfb408c8 bfda9633 3df1a62c 3fd6ecdd bd922b99 3fb86bea bd3ed9b8 bf1377c7 3fd72997 bf839b0f 3fd2c504 be18a8f6 3fc13e58 be5975ec bfa85b7f bf601937 3f76ebae 3f7c4f6c bf0da79e bfbc0dd2 bed94cf4 bfdc4740 3f9ac5d3 3fd5ef12 bf4943f7 3f460d25 bff02801 bf457781 3e9e9134 3fae18df beb94de0 3e83e77c 3f207699 bf4f188c 3f99d085 3f8d5069 3f78010d bfa05e32 be2f759b 3fb24350 bfca0f64 be8cb75b 3f8ce6a4 3fc9f25a 3fb23341 3f75b710 3ffdb05a 3f80ef41 bfad4d60 3d9e2f09 3f17ddcb 3fc2cc8b 3f9bf330 3db60c4e bfa15e4a 3fb4693f 3e250c91 3ebfc709 bff723ed 3f2afe89 bf2f6d2b bffcabad 3f3816d2 bfa3e43f bb5e08c9 3f42debc 3fd259d4 3f88a8a1 3fa9ab51 3f299aaf bf571903 3ff71dea bfad48b1 bfedcda9 bf37c127 bfa1814a 3f94bca7 3f85c2ca 3ff74fde 3e1baaa7 3f3d9a13 3f2c534f 3ff72860 bff96ca3 3f8ae9db 3f9b1502 bfd82a4e 3fb35d0f 3ffb7306 bf6b7235 bfb86f60 bf37c71a 3f8d5340 3f7b065f 3ed0587e bf145486 3c03ba7a 3f35c09d 3e700132 3ecab9a1 3fef71b8 bf743f6b 3f904396 bf8a8914 bfaa605e 3fc823ab 3f7e1009 bf482600 3fb1c31e bffd5138 bfbf47e1 3e2c780a 3ef633ab bfad9899 bea71956 bf9091b4 3feb7166 bfabe3b7 bd6ef2a7 3f6eb06a 3e859136 3e3eb6bb 3ef916a8 3f78def4 be2561d3 bf7e1a88 3fcb800b bfabd240 bdf46869 3fe0518f 3fc80e58 3ff6a65a bf8b03bc 3fd3eff6 3f2a28c2 bf516059 3eafd36f 3d0d4616 3f903eb9 bf9ec2ef bfb74685 3e90fb3e bffb9446 bff358cb 3fb4f349 be9b082a bf276b03 bf28b1ba bf172eae 3f30afdf 3f6a0b80 bf069277 3fc2b5e3 3fd9ee1d 3eb1c059 3fd3acd6 bf993e27 3f46cd76 be3f614e bfad5b71 bf47d646 3fa6fef4 3f8bd921 bf94f147 3ff592c6 3d50dad2 bfbb3034 3f9cc59e bf8d5e48 bffb5a30 beb72312 3ee8b47e 3fb38ce5 bfba1870 bf17ca6d 3fca1734 bf98d66d 3ff44d34 3fa4d615 bf1acfb5 3f70741d 3f16554a 3fca5e80 3f78f023 3f805184 bfd2aba0 bfccde4b 3f49e25c bfdc4cb6 bee5184f 3ee05320 3d5e845b 3fb09fb1 3e1ad17e 3ff5d9b8 bd998735 3fdfc678 3f9d8667 bfa0b562 3f6f0245 bfc0b54b bffd4001 bfd95942 be6f64d2 bfecaa58 bff277ea be4e6f9f 3fa8dae0 3f5f1077 bfc3db62 bf95943e 3fc8fb76 bcf4279e bd331da7 3fb1e780 bf013123 bfe658d7 3faf8c1c 3f91efa8 3fa72db7 3fbe546f bfc96a64 bfb96967 bfc821b2 bfbdca4f 3ddac190 3f8ea45c bf780d9b 3eb83f5a 3fb96639 3f926ad5 be8712f5 3fff6df7 beeda386 3e080bf2 3fa24d8f 3fb38178 3ec893ee 3faedb8b 3f4c1d5e bfe568b7 bfef3f18 bd8c2e72 3f548962 bf98947a 3f8b27d6 be25c1bd 3f79e86f 3fca695c 3f7d2684 bcc758ce 3eed22ea bee26517 bf833b6d bedba3d3 3f44399a 3fef8ba1 bf170907 bfa634b9 bfc3ebf6 3f98bbba 3ffb3378 bfd7b595 3f4686fb 3fbe9450 bf537608 be3338ca bf47498d 3fab210f 3e7bdf25 3f472331 bfb98339 3f9fc7f5 3fd1f558 3fde31bb bf140887 bee379a0 3f85a0f4 3ffa2c6d 3df8a908 bf376a14 3fa38e47 bff5e420 3f6f201d 3eb0b8f1 3f20fb77 bf139c91 bfd04bac 3fe9e992 3fe6fd51 3d9c4ee5 be43b663 3f5db18d 3f031b96 bfb28195 3f5789a4 bf839ea5 3fd4b646 3e9a725e 3eeb2e19 bfe64275 3fde5a4c 3e1f1dd8 bdfd22ad bf54806b bfa01bac 3ec1f0f2 3e465ddd 3f9eec99 3fe96a73 3f2d1922 3e92ff55 be90aa1a 3f39555c 3f9252a9 be86c7a9 3fa87c7b 3fa4e7f5 3e0c0f0b 3e020d9d be55d8f3 3dfa83dc 3f6e079a bfebc15b 3fb4754b 3f2d2591 be28e9f6 3fba794b 3f8106ce bfd6ac0b 3fb714ff bdeccf46 bfcb5636 bec8549b bfccc330 3f87616d 3f840c7c 3cedcf14 3e0cadf4 bffe3d74 3f25240f 3fa18e92 3e0c25a7 bd33bdc1 bfc976fd bf6070a4 3fae5ee8 3f661ee6 bfdd2cae 3f76a67c bea0e76b 3ff7a72a bf8f8bb4 bf993ed5 bf9e44ce 3fb66b3c bfd7471a bfe590b1 3f29fe26 3fc20dcc 3f35dad5 bfb4cf2b 3f2a3052 bfbb3e2d 3f416371 bec935a8 bef04b52 3faed9ef bf26ea26 3fbbfe8a bf985ef3 bf0c3c4f be8a5ead 3f7a21ba bf9ff032 3ee06e81 bfc9b23c 3fc5a7b7 bccfddc5 bf1d99dd 3e80d1be 3f98a2a1 bf5b0921 bfea5b0c bef0adce 3fd11058 3d7cffc8 3caa21ae bfa0815e 3f10b47f 3f0bf834 3f77310a 3cd659d2 bffaa493 3f748d2f 3fb8c5ff beaeb936 bfcdcf6f 3fda45b1 3f3cbce2 bf06a2d8 3e5777b0 bf52db24 bf4db4a6 bfa515a2 3fb14bcc bfcaf1b0 bff3ab7b 3fb72f44 bf9629f9 bf89b554 bfb354dc bce054e6 3ff94230 bfb1b5de bfe4d448 3f467a24 bfc7bf2b bfbe45e9 3ff9dcee 3f5f547c bfcc0913 3e8a3665 3f0e6fcc bfc50c2a bf70aa4c bf30a999 3f7542bc 3f219473 bfd494ed 3dc261cc 3f22bee8 3dbfb3bb 3eeea2bf 3f55e7c0 bfe858ba bf210c31 3f8d8c7d bf1a6ab1 bfeb244f bfbaa0c8 3fd4a22b 3fa538b6 3f9426a9 bfe96e94 bed22e32 bfa46ff4 bf984811 3fd84d55 3fe26328 3f317af3 bf9df406 bfa54d79 3da03933 be922149 bec0b671 bf58bd78 bff21156 bf8ed556 3fe3dcaa 3e26922e be8e6b1a 3fe04b89 bf82bb6c bdc2e783 3e942442 be250801 bfc52e7f bfae6a93 bf83fce7 3d175b0b 3fa5d696 be8f88f4 bfcd774b 3fb93d02 bfc338a2 3c1720da 3d3da4a0 bfdcd9ed 3f214dd2 bf471f94 bfb944f4 3fbbcbc5 3fa71993 3fc63433 bf4c1984 bfc2253d bef79398 bf373156 bf74862d bf55823f 3f7bc932 bfa090a2 3f9f4239 3edf4b36 bfa9ee17 bfbb3361 3feb8a5f bfee8142 3f9b63bf bf90c240 3f084e34 bfe9513d bf818add 3f990f42 bfb06b7d 3f7f92af bf9d5dbd 3fcdd44a 3fdd3e43 3e857be6 3f3b4965 bf03401a 3e245737 3e4b93b0 bfc2349b 3eef868e 3f98d535 bf7b6e0b 3f82b2fe 3fa68a0a bf2afbf9 bfeed7b3 3ff8ea1f be9d1884 bf9b52a8 bf0fdabd 3f9a4496 3fc430f0 3fd054c8 bfe4b6df 3fbc146b bfc5a0b2 be86d6e7 bff8eb66 bfff3b6f bfad3cd7 3f4e022b 3fbd8cff 3f9cfefa 3f602758 3f88ce05 3eda29c1 3fae5d1d bf9c82ff be58457b 3fae526a 3fe553e2 3ebc2d40 bf40a1f3 be0b3d8b bcbc202e 3efa7f12 bf91a3f5 bf6f8e68 befa8d62 bfc8122e 3fbd589b 3fdc4aa1 3feb48e9 bd867dc9 3f00ba74 3fd50b73 3f0940c1 bf8a8e03 bf867f05 3feb1eda bd824d30 3f04ba92 3fc3dfad 3fbc072f 3f73447d 3f89f1a2 3ef2ce54 bf857bf2 3fa79da3 3f169a64 3fe79ce3 bf97cc15 3f826556 3fe68f13 bed2e37f 3fa5341c be7f1304 3f20f5d2 3dc87f8e bfb8b9ea 3e4e93c7 3e76e262 bf3c8453 be0eb690 3fb010fe 3f88c0b4 beb1cc3a 3fe9cf72 3f6ec98d bfb396b9 3fcd1962 3fa18273 3f4d1398 3f5bebe8 bf639f5f 3f359027 3fa798cc 3f52452d 3f2cda5f bff206fe bf79e08b 3e7f3fed bfb13c0d bf16285d bededfae 3f6843a9 bfde2a48 3fb1c01e 3f40df82 3f8c8059 3f9daaba bea9fd5d bf250d14 3fa16400 3fdbf751 bd36be43 3ff97287 3ebe4c53 3fd54312 3f5f10c9 bf05e154 3fa05d39 3ffd275f bfeedad8 bfeebfcc bfca1af4 3fb9396f bdbfcef2 bfd3d54e 3f9a4d13 bfc493ff bf8122ac 3d8afa00 bf420089 be4983bf be6a2b04 bfe6d314 bfcdf137 3fce76a8 3f409645 3ff51d0b bfabfe97 3fe249e4 3f025fa7 3f9c25b9 beb4f40c bf967a00 3fefcb9f beae27e9 bfd68a39 3f19e556 bfb15456 3df9fb95 3f333287 bf9b2a25 bfac5bd8 bf82a68f 3f822bf9 3fb214f9 3fd8b800 bf61ca6b 3f50cdef 3ff92386 bf1129f2 3f2c6f45 bfe17e94 3ec39b5a bfac188a 3ed5369c 3f33b805 bf310e74 bfacc0ef bf31f652 3f67cc87 3f81924d bff0966a 3e454ba7 bf67baa6 3ebbfe06 bf5bcfc7 3e11c7bb bf57621e 3fc6f1df 3ff3c3f3 3f213d16 bf43cabd 3f5e87c5 3efaba50 3fcb96d9 3fceb9e5 3e34b5c2 bf352b6f 3ecb049d 3fe56c47 3ff80f51 3ef955bb bf635814 3fe14a78 be41a662 3fccd6b2 be91641f 3face7b4 bebaa226 3fdf2b7d 3ffe7fd5 bed4bf96 3f1a3561 bef38303 3fb1dd6a bff7315f bfc59797 be5f8e6e 3eac5356 3fe016ba 3febbdd8 3ff84b27 beec64bd bfb03f63 bfc7c01d bff50bab bf9b6650 bff5ba40 bfdb8240 3f0324e0 bde6aa05 bfa55a7a bf6fefa1 3fbd45d4 3fde7aff 3e384d48 3ede16d6 bfd7cb01 bff464e1 bfb53fec 3fbc9200 3f6b660c 3f74f656 bf8668bf 3ff3a973 3fd17913 bfac31da 3f277ee4 bfdad93f bfdc03cb 3ffe82eb 3f65c49a bf3cf9a9 3ff2eab7 3fe646f7 3e133d7e 3f21dfc1 bff21eac be32ac43 bfbc0831 3ff46e58 bf8eff9c 3e010dca bf6cff6d 3f99de1c 3f8b9882 bf71b2f1 bf14c0b1 3f8fa6fd 3f9966d1 be5cae9a bf6f57db 3f31a253 3f9324dc 3fc0b325 3e5cc314 bf77774b bfde7bb8 3f3cd23b bf74a8b0 bfd8e87a 3fcd7eda 3ff8269d bfe07038 3dea0778 bfbac57d 3fb43642 3fddf214 bfddad99 bc5bcb1f 3f59f6c4 bf9288f2 bfbd133e bf0ad512 bd7b0aea 3f57c89b 3e99ba79 bfc766f5 3ff5396e bfb101f9 bf16cc81 3f17b551 bfa6fe1f bfdf9153 3f7f6c6a bf1d098d bfed0172 3faf00ff bed841e6 3fc274a5 3e7138e5 3e120def 3fa503d8 bfc32865 bf4b442d bfb40ca6 bfa88596 3ec3f2c2 3f13d93f 3f44f805 3fca2071 3fbd8137 bf31b40b 3f593c3f bf888154 3fd90caa be3acc1d be349147 bedfd8af bffe7c50 bf7ad771 3f030f4e 3f0b8a72 3fc9f532 bfd016a0 3f51efd5 bfc0c5ce bff1f914 bf9ee9b9 3ee7a961 bf0a4ecc 3faef983 3fcf90e1 3fb8b1d5 bfc5de52 be94d20e 3f9c749b be8a6fe9 3d1edfca 3e072a97 be73d735 be565182 3fb27755 bfc99956 beba853d 3f85b809 3f80d19c bf85ba9b 3fbef537 3ffd7f7b bfb54d22 bd787d85 3ff943f3 3ebe0734 3fdf67c1 3ec782b5 bf80b1b4 bfbb222a bfcd5620 be9598fb bde91e6b bfbee240 3fb045b9 bf9aceb3 bfbb3d1b bfcab64b be6bac46 3ff39e29 3fef8668 3f8f0831 bf2d32cb 3dd8e5eb 3f84e748 3f4c3da0 3fe3ba44 bf0bff91 3f3533c7 bfda7c18 bfae3b60 bf5dd88c 3f20a679 bf01fa65 3f35a457 bfcefa1a bfada9bb 3f59c386 3d877b2a bffe3074 3fcbccc3 3fb8ef7a bf373654 bef56ce5 3eff7e0b 3f9d9e07 3fe5d49f 3ffb1d17 3ff8eb54 bffe0fa9 beb3b844 bfd5a7c9 3fd5faae 3f429ab8 bfe3f6f1 3f33a422 bfc6d91e 3fbc2011 3f2d5ee8 bf6ee848 bda40155 bf15d1a6 3df0a1c5 3efbbe41 bf1f581e bfa4481e 3fa9e970 3fcc86fe bebcf655 3fea0c47 3fff8ef3 3f943265 bf94a6eb 3e6a4f40 bf682d52 3fd2f3f6 bfb2ef7d bfbef215 3f0a17ec 3f2b01d8 3fee5954 3fc91ec7 3f8dce02 bfae390b bf3611b6 3fef9036 bdda8199 3f1a9a95 3f4e9efa 3f1587e0 bf993602 3ecd4f3c 3ea7770d bed0c770 3e085d41 beb08e05 3f844884 bf80c53b 3f24fce4 bfd69200 3fa78867 3fe1ddb4 beff68f1 bfeede4d bfa8d4bb bfcd612c 3f94dbac bfff9e58 3fb1b282 3fdd41b3 bfe0d4b2 bfa3f3d3 3f3a28ef bf9e1a18 3f2e0006 3f60d979 bff80366 3fd2b1ef 3d01a63a 3fe861a6 3e1fba0a bf9be9aa be76d751 bff514b6 3f74059a 3f8fa458 3f967135 bfdcae4c bfd2bdd7 3eb1b556 3faf84d1 3d8d1eba bf93ed93 bfcce737 bf0e53b7 bf3b2123 bf9c79e0 3e190beb 3ddfe9a1 3e869c4f bf130d2c 3e8a19a3 bfcfa44e becc7f36 be00df49 bf3c6367 be1bbbe5 3fb2b983 3f7679d1 3f6808ee bf3f1d43 3fbb6e13 3f8701b6 3d731b77 bf2afdc6 bfde8edc be4352e7 bf1917cc bf8c1133 3eacca96 bf7dcc52 bf5f4b54 3f5010d2 bf84b665 3e06227e bf7b2b77 bfc46ef9 bff4eba8 bfb63141 be66584e bff5788c bff80002 3e20700c 3fa23eaa 3ffec771 bfc4e1ab bf350bad 3f8313f0 bf854d0c bf8e9ece 3f4f92e0 bff7fcc0 beac2d18 3f9cb88c bf8182b6 3ff5230f 3f4a87f7 3fe24ff4 bf3313cb 3e465aa2 3fe22150 3fbce3fe 3fb89083 3fcf129b bfa4bab8 bf061eda beb4e54b bf2a6816 3f837607 bfd1315b 3f4caab8 3fffbba2 3dc35101 bf9b827f 3f92b31c 3f2296c2 3f0f9525 3e53b577 bfa04a92 3f88846e 3e0b4cd2 3f1dcc29 3fcee302 bfa124ad bf028efc 3ec66541 3de29572 3f6b0721 3f92da27 3fa1ece9 bea2ff83 3e5117dc 3eb89b09 bf854f65 bfd35e08 3f6414cd beab078e bf12da0d beacb42b bf2326c8 3fceb748 3fb49d04 3ec71c46 bfd2db1b beffae80 3f272442 3f02c8dd 3e5b94ec 3cbad6d0 bfa4c482 3f15b2c0 bf8bf66d 3ec810b0 beef7850 beec17dc 3e70a7f6 bfadb8fb bfb42b19 3fb793b7 bfd44603 3fa08843 3ed6ba44 3f73727e 3ef45fd1 bfea617e bedaddeb 3fd054d8 bedc773b bfe6eeef bf922274 3d491000 3f04b840 bdf61356 3e6eba5d 3cb7ab6f 3fc79ae4 bd03af59 bee25a78 3f29f319 3f089a79 3ff1fee1 bfa784b4 befad6f1 be97ace4 bf6e035b 3f8b7642 3d4d8a48 bfb4cb35 3fc31875 bf65fbe8 bf53b020 bf292c18 3f991616 3fe28faf bf0a0531 3ff63766 bfbbe69e 3fb1983d bfa652bf 3d345c06 3eac420d bf4a5f45 3f623f23 3f29dafc 3e299d67 bf9b430d bf82c210 bfef4cd9 3f1b8090 3fcf9b43 bee18635 bfe75bdb 3feb82f3 3e41ab7f 3fca6cdb bfcf4ce4 3e969998 bf96eeb9 3fa3fbb7 bfd09b52 be74b897 3fd16506 bfee53de 3e12d280 3ff4d9fd bf90500e bf8452be 3f6b181a bffd4ce8 3ffd1d49 3e4ded34 3f9c0f82 bfab0395 be124dbb bfef2511 3ff88db7 be1185f7 bec24d5e bf964054 bf590a76 3fbb4671 3f3b08da bb9ec05d bfd273fb bf703635 bfa4352d 3e93af4d 3e25c3d3 3f21d4bb 3e3a0d14 bf062db2 3d8d5ad7 bfe9b956 beb5f8c0 bfe87814 bf9e57cf bdc701cf bff11989 3f83b09e 3fdccfab 3ffca199 3f9313e6 3f42c1da bf828161 3f5f7f20 3e3beae2 3eeb5d32 3fb342e7 3e24958e 3f233259 3fd47cd8 beb34018 bfa47dab 3e14f8cc bf48f14c bf49ea3d 3ffeba37 3ff72211 bf42cb9f bfdfa7a5 3f8327a2 bf99c9b0 bf24d3e1 bfc4ae1a be877301 3ea181dd be85701a bf6db4ea bee1fa73 3f2825f3 bfe190e9 bebd41ef 3ff4f6c6 be8372af 3ebb14ac 3fbb0273 3e0fb9e7 bfd095a8 bf8fa8f4 bf9252bc 3f3ec6e6 bfd18024 3fe56d67 bf59923a bf8a4b6c 3f5187a4 bfdc8dfc 3fb8f159 bf1612f5 3d1410a0 bf00fe94 bf370db7 bfe01945 bc7b4ee1 3fd1e51e 3fea344a bf21bbc8 3fd7bf63
arg dtype str float32
out float32 - : 400838e2
case float32/40x40-as-float64
tol 0
in x float32 40,40 : 3fe71934 bed7fb96 bf81c3e3 bf876fbc bf1e9b26 3f331867 bfa05422 bffb349a 3fda8125 be92c7e4 3ee3fcf8 3f02ca33 bf6790f9 3e983a02 3ed254e1 3f20562a bffd3cab 3db98a2e 3e9659d9 3f127862 bfa04398 bf27a708 3e7db7e0 3e86f7e4 bffe17ee 3fc23b13 bf8206b6 3f72948a bf83ba0d bd847cc3 3fd9360b bf7623bb bf6aea2c 3dd046b3 bffb8119 3e621e10 bdc30d3c 3fc4a5d0 3fc2236a bfb4d1a2 3fc2f953 bfa43336 3f08991a 3edbf97d bfd7c7e1 3ea00774 bf89227c 3e93c4d5 3fba6aeb bea16f1a be06d996 bf6bcdc3 3e88d36c be3a3d8f bfcd700e 3f32c6af be3de40a 3fa0e4bd 3fe36f51 3e3b01e1 3f5f5841 3f924608 bf913acd 3f8ba3a0 be8c2ed8 3ed96864 bfa8e1e2 bf40a0bd bf192108 3f8d69e3 3ec3f2f5 bf56f415 3e85d355 bf86c6c9 bff253a2 bfadf40e 3e3180b9 bf8a304c be8dbaff bee2a334 3e0940c3 bf574d2d bfda6113 3f447f5b 3f6b8eae bef45abe bffa8624 bf261e68 3fe37764 3fd3b0d3 bf974e70 bf94c955 bf38b82e 3d874fe3 3fea89dc bfa48acf 3f6ac541 bf1fb2be 3f6dd046 bfd149eb bf9c1c5d 3f9949e4 3e75b7cf 3cd596b8 3e3de1fb 3ffed8f3 bfcb62b4 bfdce1bf bfa61ba1 3e614431 bfa1cf0f 3fc11793 3f36d01f bfa6b9e9 3f2f59ce bd8dc0f3 3f9e8137 bf5dd89d 3fe48db5 3e739010 3fcc5987 3f5912c6 3edd743e 3fe5251d 3ff389db beb2702f 3e9762de bfd502c6 bf41904a bfe73eb9 bf434e6a 3f5f6c62 bf3900a9 bf142bf5 3fd253c8 bfcd0a36 bffd8acb 3fdaf8e4 bf45c7e4 bf431e2c 3fd642a8 bfe6cbcb 3f63733f 3fd53385 3f5e2d42 3e83b1a6 3f53ca89 bfa55097 bfccdf1e 3f1e07c0 3faf96e3 3fbce524 be6bbd61 bfc3f06a 3fcc6868 3f1c4079 bf3629a1 bffd4642 3d30c6e6 3f33a3a1 3ffbcf07 bf842859 be69a2a9 3fd505db 3f7a301e 3fb86b8d bf2322de 3f0cfdca bf391986 3eba0d5a bfb0714c 3f64cdd5 3fa73646 3fb406dc 3fe262e1 bf20e66c 3ef03a5d bfdff63f bf47f7e4 bf8bd9b8 3ff2c36e bdf949e8 bfff80ed 3ff1235f bfed5981 bf596076 bf7792ff 3f53626d bfc1fe38 bee22c08 bf885b57 bfb80f6d 3fec5a5d 3deda129 3fdf7235 3fc59b9b bfc9c010 3f882dd5 3fd957ad bfadef44 3f88d190 3ff6879e bfb1efbe bfa38b86 bfc47f23 bf47cacb 3ed2e884 3fac6588 3f5c0295 bc3c1e45 bd52ce55 3f102894 3e62cdc5 3fdc2cc3 bf6d2fb0 3fbe0872 3ffae3ce babf719c 3f9ae658 3f8bb3f9 bfb2ea04 3f6124e2 beb8f766 beeec7ff bfac7445 3fa4666e bf9bc63c 3f37f2f6 bfe100c6 3f7b9d16 3fa72395 bfbf68d9 3f9d8bc4 3f93329c 3e560f8c 3f51750a 3ed5be17 3f7dbb94 3f902e30 3f35a676 bfb408b5 bed2004f 3ff6bc13 3f050453 3fdf2382 bfd532e8 bf34d3b8 3fe8d043 bfed810b bfa290cf 3f60016f 3fef4edf bf363b9a 3fce772a 3c4b762e 3f95939a 3fd877c4 3e86fcaa 3f4ce637 bea6472f bfdb8ad1 3f05f6cb bf317709 3fdc3f62 3fc1ffeb bf7d63f8 bf5b7712 bfdbe675 bde40e87 3f909f21 3e935534 bfeb31e4 bff765d1 3f03c4bb 3fcc98ae bfcee5e4 3fb09462 3f8fad7a bf442ca3 3f6ec07f bf940659 3f1cefd9 3f40d380 3fa10728 bfcca76b bfc7a762 bfa53996 3f76a58b 3ffa002d be96310e bff7ba8c 3f4b419d 3fdf222c bfa8f66c bf68c98c 3fb6d537 3eb40b6b bcdd6966 3f9b8f48 bf0b8adf 3fdb7fe7 bfdffc3c 3fc65510 bf5f619a bfcc9d7a bf6f0406 3ffd48b6 3ff98acc bf742018 bfdee6f9 3faa70a3 bfbabfcc 3d454a93 3fcc43d4 bfe7e310 3f466a21 3fc67845 bd1267cf 3f86b54d 3fb92870 3fb88cfc 3dbdc218 3fcdc8a6 beee5f5f bff98b52 bf966ff4 bf5af90e 3f4664db bf62f142 3fc3cd27 3f6d563d 3fdd63db bfd7277d bfb408c8 bfda9633 3df1a62c 3fd6ecdd bd922b99 3fb86bea bd3ed9b8 bf1377c7 3fd72997 bf839b0f 3fd2c504 be18a8f6 3fc13e58 be5975ec bfa85b7f bf601937 3f76ebae 3f7c4f6c bf0da79e bfbc0dd2 bed94cf4 bfdc4740 3f9ac5d3 3fd5ef12 bf4943f7 3f460d25 bff02801 bf457781 3e9e9134 3fae18df beb94de0 3e83e77c 3f207699 bf4f188c 3f99d085 3f8d5069 3f78010d bfa05e32 be2f759b 3fb24350 bfca0f64 be8cb75b 3f8ce6a4 3fc9f25a 3fb23341 3f75b710 3ffdb05a 3f80ef41 bfad4d60 3d9e2f09 3f17ddcb 3fc2cc8b 3f9bf330 3db60c4e bfa15e4a 3fb4693f 3e250c91 3ebfc709 bff723ed 3f2afe89 bf2f6d2b bffcabad 3f3816d2 bfa3e43f bb5e08c9 3f42debc 3fd259d4 3f88a8a1 3fa9ab51 3f299aaf bf571903 3ff71dea bfad48b1 bfedcda9 bf37c127 bfa1814a 3f94bca7 3f85c2ca 3ff74fde 3e1baaa7 3f3d9a13 3f2c534f 3ff72860 bff96ca3 3f8ae9db 3f9b1502 bfd82a4e 3fb35d0f 3ffb7306 bf6b7235 bfb86f60 bf37c71a 3f8d5340 3f7b065f 3ed0587e bf145486 3c03ba7a 3f35c09d 3e700132 3ecab9a1 3fef71b8 bf743f6b 3f904396 bf8a8914 bfaa605e 3fc823ab 3f7e1009 bf482600 3fb1c31e bffd5138 bfbf47e1 3e2c780a 3ef633ab bfad9899 bea71956 bf9091b4 3feb7166 bfabe3b7 bd6ef2a7 3f6eb06a 3e859136 3e3eb6bb 3ef916a8 3f78def4 be2561d3 bf7e1a88 3fcb800b bfabd240 bdf46869 3fe0518f 3fc80e58 3ff6a65a bf8b03bc 3fd3eff6 3f2a28c2 bf516059 3eafd36f 3d0d4616 3f903eb9 bf9ec2ef bfb74685 3e90fb3e bffb9446 bff358cb 3fb4f349 be9b082a bf276b03 bf28b1ba bf172eae 3f30afdf 3f6a0b80 bf069277 3fc2b5e3 3fd9ee1d 3eb1c059 3fd3acd6 bf993e27 3f46cd76 be3f614e bfad5b71 bf47d646 3fa6fef4 3f8bd921 bf94f147 3ff592c6 3d50dad2 bfbb3034 3f9cc59e bf8d5e48 bffb5a30 beb72312 3ee8b47e 3fb38ce5 bfba1870 bf17ca6d 3fca1734 bf98d66d 3ff44d34 3fa4d615 bf1acfb5 3f70741d 3f16554a 3fca5e80 3f78f023 3f805184 bfd2aba0 bfccde4b 3f49e25c bfdc4cb6 bee5184f 3ee05320 3d5e845b 3fb09fb1 3e1ad17e 3ff5d9b8 bd998735 3fdfc678 3f9d8667 bfa0b562 3f6f0245 bfc0b54b bffd4001 bfd95942 be6f64d2 bfecaa58 bff277ea be4e6f9f 3fa8dae0 3f5f1077 bfc3db62 bf95943e 3fc8fb76 bcf4279e bd331da7 3fb1e780 bf013123 bfe658d7 3faf8c1c 3f91efa8 3fa72db7 3fbe546f bfc96a64 bfb96967 bfc821b2 bfbdca4f 3ddac190 3f8ea45c bf780d9b 3eb83f5a 3fb96639 3f926ad5 be8712f5 3fff6df7 beeda386 3e080bf2 3fa24d8f 3fb38178 3ec893ee 3faedb8b 3f4c1d5e bfe568b7 bfef3f18 bd8c2e72 3f548962 bf98947a 3f8b27d6 be25c1bd 3f79e86f 3fca695c 3f7d2684 bcc758ce 3eed22ea bee26517 bf833b6d bedba3d3 3f44399a 3fef8ba1 bf170907 bfa634b9 bfc3ebf6 3f98bbba 3ffb3378 bfd7b595 3f4686fb 3fbe9450 bf537608 be3338ca bf47498d 3fab210f 3e7bdf25 3f472331 bfb98339 3f9fc7f5 3fd1f558 3fde31bb bf140887 bee379a0 3f85a0f4 3ffa2c6d 3df8a908 bf376a14 3fa38e47 bff5e420 3f6f201d 3eb0b8f1 3f20fb77 bf139c91 bfd04bac 3fe9e992 3fe6fd51 3d9c4ee5 be43b663 3f5db18d 3f031b96 bfb28195 3f5789a4 bf839ea5 3fd4b646 3e9a725e 3eeb2e19 bfe64275 3fde5a4c 3e1f1dd8 bdfd22ad bf54806b bfa01bac 3ec1f0f2 3e465ddd 3f9eec99 3fe96a73 3f2d1922 3e92ff55 be90aa1a 3f39555c 3f9252a9 be86c7a9 3fa87c7b 3fa4e7f5 3e0c0f0b 3e020d9d be55d8f3 3dfa83dc 3f6e079a bfebc15b 3fb4754b 3f2d2591 be28e9f6 3fba794b 3f8106ce bfd6ac0b 3fb714ff bdeccf46 bfcb5636 bec8549b bfccc330 3f87616d 3f840c7c 3cedcf14 3e0cadf4 bffe3d74 3f25240f 3fa18e92 3e0c25a7 bd33bdc1 bfc976fd bf6070a4 3fae5ee8 3f661ee6 bfdd2cae 3f76a67c bea0e76b 3ff7a72a bf8f8bb4 bf993ed5 bf9e44ce 3fb66b3c bfd7471a bfe590b1 3f29fe26 3fc20dcc 3f35dad5 bfb4cf2b 3f2a3052 bfbb3e2d 3f416371 bec935a8 bef04b52 3faed9ef bf26ea26 3fbbfe8a bf985ef3 bf0c3c4f be8a5ead 3f7a21ba bf9ff032 3ee06e81 bfc9b23c 3fc5a7b7 bccfddc5 bf1d99dd 3e80d1be 3f98a2a1 bf5b0921 bfea5b0c bef0adce 3fd11058 3d7cffc8 3caa21ae bfa0815e 3f10b47f 3f0bf834 3f77310a 3cd659d2 bffaa493 3f748d2f 3fb8c5ff beaeb936 bfcdcf6f 3fda45b1 3f3cbce2 bf06a2d8 3e5777b0 bf52db24 bf4db4a6 bfa515a2 3fb14bcc bfcaf1b0 bff3ab7b 3fb72f44 bf9629f9 bf89b554 bfb354dc bce054e6 3ff94230 bfb1b5de bfe4d448 3f467a24 bfc7bf2b bfbe45e9 3ff9dcee 3f5f547c bfcc0913 3e8a3665 3f0e6fcc bfc50c2a bf70aa4c bf30a999 3f7542bc 3f219473 bfd494ed 3dc261cc 3f22bee8 3dbfb3bb 3eeea2bf 3f55e7c0 bfe858ba bf210c31 3f8d8c7d bf1a6ab1 bfeb244f bfbaa0c8 3fd4a22b 3fa538b6 3f9426a9 bfe96e94 bed22e32 bfa46ff4 bf984811 3fd84d55 3fe26328 3f317af3 bf9df406 bfa54d79 3da03933 be922149 bec0b671 bf58bd78 bff21156 bf8ed556 3fe3dcaa 3e26922e be8e6b1a 3fe04b89 bf82bb6c bdc2e783 3e942442 be250801 bfc52e7f bfae6a93 bf83fce7 3d175b0b 3fa5d696 be8f88f4 bfcd774b 3fb93d02 bfc338a2 3c1720da 3d3da4a0 bfdcd9ed 3f214dd2 bf471f94 bfb944f4 3fbbcbc5 3fa71993 3fc63433 bf4c1984 bfc2253d bef79398 bf373156 bf74862d bf55823f 3f7bc932 bfa090a2 3f9f4239 3edf4b36 bfa9ee17 bfbb3361 3feb8a5f bfee8142 3f9b63bf bf90c240 3f084e34 bfe9513d bf818add 3f990f42 bfb06b7d 3f7f92af bf9d5dbd 3fcdd44a 3fdd3e43 3e857be6 3f3b4965 bf03401a 3e245737 3e4b93b0 bfc2349b 3eef868e 3f98d535 bf7b6e0b 3f82b2fe 3fa68a0a bf2afbf9 bfeed7b3 3ff8ea1f be9d1884 bf9b52a8 bf0fdabd 3f9a4496 3fc430f0 3fd054c8 bfe4b6df 3fbc146b bfc5a0b2 be86d6e7 bff8eb66 bfff3b6f bfad3cd7 3f4e022b 3fbd8cff 3f9cfefa 3f602758 3f88ce05 3eda29c1 3fae5d1d bf9c82ff be58457b 3fae526a 3fe553e2 3ebc2d40 bf40a1f3 be0b3d8b bcbc202e 3efa7f12 bf91a3f5 bf6f8e68 befa8d62 bfc8122e 3fbd589b 3fdc4aa1 3feb48e9 bd867dc9 3f00ba74 3fd50b73 3f0940c1 bf8a8e03 bf867f05 3feb1eda bd824d30 3f04ba92 3fc3dfad 3fbc072f 3f73447d 3f89f1a2 3ef2ce54 bf857bf2 3fa79da3 3f169a64 3fe79ce3 bf97cc15 3f826556 3fe68f13 bed2e37f 3fa5341c be7f1304 3f20f5d2 3dc87f8e bfb8b9ea 3e4e93c7 3e76e262 bf3c8453 be0eb690 3fb010fe 3f88c0b4 beb1cc3a 3fe9cf72 3f6ec98d bfb396b9 3fcd1962 3fa18273 3f4d1398 3f5bebe8 bf639f5f 3f359027 3fa798cc 3f52452d 3f2cda5f bff206fe bf79e08b 3e7f3fed bfb13c0d bf16285d bededfae 3f6843a9 bfde2a48 3fb1c01e 3f40df82 3f8c8059 3f9daaba bea9fd5d bf250d14 3fa16400 3fdbf751 bd36be43 3ff97287 3ebe4c53 3fd54312 3f5f10c9 bf05e154 3fa05d39 3ffd275f bfeedad8 bfeebfcc bfca1af4 3fb9396f bdbfcef2 bfd3d54e 3f9a4d13 bfc493ff bf8122ac 3d8afa00 bf420089 be4983bf be6a2b04 bfe6d314 bfcdf137 3fce76a8 3f409645 3ff51d0b bfabfe97 3fe249e4 3f025fa7 3f9c25b9 beb4f40c bf967a00 3fefcb9f beae27e9 bfd68a39 3f19e556 bfb15456 3df9fb95 3f333287 bf9b2a25 bfac5bd8 bf82a68f 3f822bf9 3fb214f9 3fd8b800 bf61ca6b 3f50cdef 3ff92386 bf1129f2 3f2c6f45 bfe17e94 3ec39b5a bfac188a 3ed5369c 3f33b805 bf310e74 bfacc0ef bf31f652 3f67cc87 3f81924d bff0966a 3e454ba7 bf67baa6 3ebbfe06 bf5bcfc7 3e11c7bb bf57621e 3fc6f1df 3ff3c3f3 3f213d16 bf43cabd 3f5e87c5 3efaba50 3fcb96d9 3fceb9e5 3e34b5c2 bf352b6f 3ecb049d 3fe56c47 3ff80f51 3ef955bb bf635814 3fe14a78 be41a662 3fccd6b2 be91641f 3face7b4 bebaa226 3fdf2b7d 3ffe7fd5 bed4bf96 3f1a3561 bef38303 3fb1dd6a bff7315f bfc59797 be5f8e6e 3eac5356 3fe016ba 3febbdd8 3ff84b27 beec64bd bfb03f63 bfc7c01d bff50bab bf9b6650 bff5ba40 bfdb8240 3f0324e0 bde6aa05 bfa55a7a bf6fefa1 3fbd45d4 3fde7aff 3e384d48 3ede16d6 bfd7cb01 bff464e1 bfb53fec 3fbc9200 3f6b660c 3f74f656 bf8668bf 3ff3a973 3fd17913 bfac31da 3f277ee4 bfdad93f bfdc03cb 3ffe82eb 3f65c49a bf3cf9a9 3ff2eab7 3fe646f7 3e133d7e 3f21dfc1 bff21eac be32ac43 bfbc0831 3ff46e58 bf8eff9c 3e010dca bf6cff6d 3f99de1c 3f8b9882 bf71b2f1 bf14c0b1 3f8fa6fd 3f9966d1 be5cae9a bf6f57db 3f31a253 3f9324dc 3fc0b325 3e5cc314 bf77774b bfde7bb8 3f3cd23b bf74a8b0 bfd8e87a 3fcd7eda 3ff8269d bfe07038 3dea0778 bfbac57d 3fb43642 3fddf214 bfddad99 bc5bcb1f 3f59f6c4 bf9288f2 bfbd133e bf0ad512 bd7b0aea 3f57c89b 3e99ba79 bfc766f5 3ff5396e bfb101f9 bf16cc81 3f17b551 bfa6fe1f bfdf9153 3f7f6c6a bf1d098d bfed0172 3faf00ff bed841e6 3fc274a5 3e7138e5 3e120def 3fa503d8 bfc32865 bf4b442d bfb40ca6 bfa88596 3ec3f2c2 3f13d93f 3f44f805 3fca2071 3fbd8137 bf31b40b 3f593c3f bf888154 3fd90caa be3acc1d be349147 bedfd8af bffe7c50 bf7ad771 3f030f4e 3f0b8a72 3fc9f532 bfd016a0 3f51efd5 bfc0c5ce bff1f914 bf9ee9b9 3ee7a961 bf0a4ecc 3faef983 3fcf90e1 3fb8b1d5 bfc5de52 be94d20e 3f9c749b be8a6fe9 3d1edfca 3e072a97 be73d735 be565182 3fb27755 bfc99956 beba853d 3f85b809 3f80d19c bf85ba9b 3fbef537 3ffd7f7b bfb54d22 bd787d85 3ff943f3 3ebe0734 3fdf67c1 3ec782b5 bf80b1b4 bfbb222a bfcd5620 be9598fb bde91e6b bfbee240 3fb045b9 bf9aceb3 bfbb3d1b bfcab64b be6bac46 3ff39e29 3fef8668 3f8f0831 bf2d32cb 3dd8e5eb 3f84e748 3f4c3da0 3fe3ba44 bf0bff91 3f3533c7 bfda7c18 bfae3b60 bf5dd88c 3f20a679 bf01fa65 3f35a457 bfcefa1a bfada9bb 3f59c386 3d877b2a bffe3074 3fcbccc3 3fb8ef7a bf373654 bef56ce5 3eff7e0b 3f9d9e07 3fe5d49f 3ffb1d17 3ff8eb54 bffe0fa9 beb3b844 bfd5a7c9 3fd5faae 3f429ab8 bfe3f6f1 3f33a422 bfc6d91e 3fbc2011 3f2d5ee8 bf6ee848 bda40155 bf15d1a6 3df0a1c5 3efbbe41 bf1f581e bfa4481e 3fa9e970 3fcc86fe bebcf655 3fea0c47 3fff8ef3 3f943265 bf94a6eb 3e6a4f40 bf682d52 3fd2f3f6 bfb2ef7d bfbef215 3f0a17ec 3f2b01d8 3fee5954 3fc91ec7 3f8dce02 bfae390b bf3611b6 3fef9036 bdda8199 3f1a9a95 3f4e9efa 3f1587e0 bf993602 3ecd4f3c 3ea7770d bed0c770 3e085d41 beb08e05 3f844884 bf80c53b 3f24fce4 bfd69200 3fa78867 3fe1ddb4 beff68f1 bfeede4d bfa8d4bb bfcd612c 3f94dbac bfff9e58 3fb1b282 3fdd41b3 bfe0d4b2 bfa3f3d3 3f3a28ef bf9e1a18 3f2e0006 3f60d979 bff80366 3fd2b1ef 3d01a63a 3fe861a6 3e1fba0a bf9be9aa be76d751 bff514b6 3f74059a 3f8fa458 3f967135 bfdcae4c bfd2bdd7 3eb1b556 3faf84d1 3d8d1eba bf93ed93 bfcce737 bf0e53b7 bf3b2123 bf9c79e0 3e190beb 3ddfe9a1 3e869c4f bf130d2c 3e8a19a3 bfcfa44e becc7f36 be00df49 bf3c6367 be1bbbe5 3fb2b983 3f7679d1 3f6808ee bf3f1d43 3fbb6e13 3f8701b6 3d731b77 bf2afdc6 bfde8edc be4352e7 bf1917cc bf8c1133 3eacca96 bf7dcc52 bf5f4b54 3f5010d2 bf84b665 3e06227e bf7b2b77 bfc46ef9 bff4eba8 bfb63141 be66584e bff5788c bff80002 3e20700c 3fa23eaa 3ffec771 bfc4e1ab bf350bad 3f8313f0 bf854d0c bf8e9ece 3f4f92e0 bff7fcc0 beac2d18 3f9cb88c bf8182b6 3ff5230f 3f4a87f7 3fe24ff4 bf3313cb 3e465aa2 3fe22150 3fbce3fe 3fb89083 3fcf129b bfa4bab8 bf061eda beb4e54b bf2a6816 3f837607 bfd1315b 3f4caab8 3fffbba2 3dc35101 bf9b827f 3f92b31c 3f2296c2 3f0f9525 3e53b577 bfa04a92 3f88846e 3e0b4cd2 3f1dcc29 3fcee302 bfa124ad bf028efc 3ec66541 3de29572 3f6b0721 3f92da27 3fa1ece9 bea2ff83 3e5117dc 3eb89b09 bf854f65 bfd35e08 3f6414cd beab078e bf12da0d beacb42b bf2326c8 3fceb748 3fb49d04 3ec71c46 bfd2db1b beffae80 3f272442 3f02c8dd 3e5b94ec 3cbad6d0 bfa4c482 3f15b2c0 bf8bf66d 3ec810b0 beef7850 beec17dc 3e70a7f6 bfadb8fb bfb42b19 3fb793b7 bfd44603 3fa08843 3ed6ba44 3f73727e 3ef45fd1 bfea617e bedaddeb 3fd054d8 bedc773b bfe6eeef bf922274 3d491000 3f04b840 bdf61356 3e6eba5d 3cb7ab6f 3fc79ae4 bd03af59 bee25a78 3f29f319 3f089a79 3ff1fee1 bfa784b4 befad6f1 be97ace4 bf6e035b 3f8b7642 3d4d8a48 bfb4cb35 3fc31875 bf65fbe8 bf53b020 bf292c18 3f991616 3fe28faf bf0a0531 3ff63766 bfbbe69e 3fb1983d bfa652bf 3d345c06 3eac420d bf4a5f45 3f623f23 3f29dafc 3e299d67 bf9b430d bf82c210 bfef4cd9 3f1b8090 3fcf9b43 bee18635 bfe75bdb 3feb82f3 3e41ab7f 3fca6cdb bfcf4ce4 3e969998 bf96eeb9 3fa3fbb7 bfd09b52 be74b897 3fd16506 bfee53de 3e12d280 3ff4d9fd bf90500e bf8452be 3f6b181a bffd4ce8 3ffd1d49 3e4ded34 3f9c0f82 bfab0395 be124dbb bfef2511 3ff88db7 be1185f7 bec24d5e bf964054 bf590a76 3fbb4671 3f3b08da bb9ec05d bfd273fb bf703635 bfa4352d 3e93af4d 3e25c3d3 3f21d4bb 3e3a0d14 bf062db2 3d8d5ad7 bfe9b956 beb5f8c0 bfe87814 bf9e57cf bdc701cf bff11989 3f83b09e 3fdccfab 3ffca199 3f9313e6 3f42c1da bf828161 3f5f7f20 3e3beae2 3eeb5d32 3fb342e7 3e24958e 3f233259 3fd47cd8 beb34018 bfa47dab 3e14f8cc bf48f14c bf49ea3d 3ffeba37 3ff72211 bf42cb9f bfdfa7a5 3f8327a2 bf99c9b0 bf24d3e1 bfc4ae1a be877301 3ea181dd be85701a bf6db4ea bee1fa73 3f2825f3 bfe190e9 bebd41ef 3ff4f6c6 be8372af 3ebb14ac 3fbb0273 3e0fb9e7 bfd095a8 bf8fa8f4 bf9252bc 3f3ec6e6 bfd18024 3fe56d67 bf59923a bf8a4b6c 3f5187a4 bfdc8dfc 3fb8f159 bf1612f5 3d1410a0 bf00fe94 bf370db7 bfe01945 bc7b4ee1 3fd1e51e 3fea344a bf21bbc8 3fd7bf63
arg dtype str float64
out float64 - : 4001071c23800000
case float64/40x40
tol 0
in x float64 40,40 : 3ffc3f426855afb6 bfc3c74992d5c6d0 bff851ed3e396872 3ff95d0e1dc7d73a bfcfe6d9e8f48f40 bfdc85fca5bad4e0 3ffbc8930efd337a 3fffc657d36148aa 3fe1560c529ecbbc 3ff52c714db4180a 3fbcb784b54b84a0 3ff68be43ba2f9fe 3f90fa82e510d680 3ff91b681dcf1102 bffefd80f6fa6dc2 bffadcb52f061230 bfb4577c6eed6fe0 3fdcf97231c81f10 bfa04945dc22c380 bff17bded001cbca 3ff44d71b58ce81c bf9de2d12a1f6a00 3feb30b90969c320 3fed136d5ab2dccc bff52e724b83bfdc bfe1c4c0c6a986cc bf825a1006109b00 bff2a1b0c0a962fc 3fead9c40a45dbb0 bff7df624ed3815e 3ff321d4e4d6f1f6 bfd95611b230e138 bff231185918db66 3fd9cb7cf960a830 bff641a5268fcf3e bfe80f58c275d028 3ffd0d4582c30fc4 3ff1977ef669fa2e 3fc88d55bc17cde0 bff281d3cdc8c950 3ffdf20424fb88cc 3fc6eaedd9596e40 bffaa2666640bf3a bffeb83daca6c9ae 3fdff0f878b022b8 3fe67c5ab43658b8 bff79926cd12efa8 bff79f2ca955d376 bfbfddbc1d9a5ae0 3fe2d558c1b88498 3ff4649bace66e58 bffc46fb744c019c bfbb801b6535f6a0 3fe67c91337f4f6c 3fdb727577deda60 bfc84dcc0d2e8980 3fe1865f507ccc7c bfe90af67b33ed5c 3fdfdaced7c68818 3ff7de26bc9ca9d4 3ffc444dcf5f3b60 3fffa110318d26c4 3ff65f5f2db79cf0 3fe8e52ec10bf824 3ff10215f8658526 3ff896a128697be0 bff86c2aaac3f990 bfe3568381843770 bffd8332df954fac bff763136f4c28a6 bff172488bdc6552 3fe7487b04105f04 3ff6a44c16109364 3fec0fb4912d4318 3fee707f2562873c bff6b3ff554e92c6 3fed06ce1d75b1a0 3fcd21a34ac9c020 bfd63f0a891318a0 bffd4ca7219f8140 bffbeb2b6623d508 bff971e27ba22c00 bffc68af223e8c04 3fe3c9d2a2559490 3fbc48ab473c8d20 3fe986c491a7dfcc 3fa1304d569c3e00 3ff8b25948192524 bff3bad2b934b50e bfff786faa2d7304 bfd591e3be4bfaf0 bffbd53b7e83f9b4 bffd1fc81cde644e 3ff3a1eee40dac80 3ff3b4514833e902 3ff8f7dec94e7e1e 3fe458e2581ce4f4 bff04c36884a5b80 3ff4c58737c0b084 3ff35343c9f2f8ae bfa94ec1229ab240 bfb1045f9d00dde0 3fd2ad917a65e4b0 3fe358817009eaf8 3fdcb9d3ef094f10 bff0a9f5d86db516 bff36ad56cdeccfa 3ff152d8838fe2c0 bff3afdb94e338b0 3fa348535658ee80 bffd55b1a0cb8812 3ff446ea4611bbd2 3fa072c676c63540 3ffe34d9a73bc582 bfec4c6dc4b6d2bc 3ff42e3a0342ccda bfffff6c1f7b6506 3ff81e06e9871b02 3fe866513228236c bfdc10c738877d30 bfc3bf704516f810 3ff631e2efcb30b2 bff4afc4fa4b0622 bff2cdd153c26c50 3fd6ac38847adb88 3fdf7632b77637c8 3fcdf2589c223fa0 3ff786d0e2dd07ca bff9b727bfdee202 3febd55f2d8f7284 3feef4eb5014e0a8 bfeeef90b33a68f8 3ffff1161fd66b50 bffaf8bfd2768422 3ff2dd9967979280 3fdfd1c423ca7878 bfd87c6cdbb15f08 bfe227bb8a2171c0 bfeeebf2b995b008 bfe541f7c8a62ca0 3fd78baac2238e98 bff9d9bb755ac23c bfe8f0be26f6d410 bffdc45204fe26b2 bfe5f19564562f64 bff3bd9828b62580 3fee407f176f38a4 3fd11a209036ce20 3fccb789775c3510 3fc2b46b5720de80 3fd2924b7c62ab00 3ffac1f8785ae686 bfe68b8022463880 bff45071430d8df6 3fd358bad1a0d7d0 bff6dd2d196c1198 bff10852f337c752 bfeccde5a438486c 3ff87d7b8f07fe64 3ffcaa9fe5c358ca 3fff8d123e83e476 3ff5a5712424d0c0 3fbfb37aa7fbfcc0 bfc1d3db321d8bc0 bfdfb6b3fdbad8f0 bfe83852c03620ec 3ffe791716a93e70 3fe4d6bf27f46904 3fe439d57932a1c4 3fd5819e15a3c5f0 3feaeaeac5616f50 3fd14a7cd628cc28 bff37db6e21493b6 3fe24c666687b588 3ff984fe3b9da0aa 3fcf1d821f5a6eb0 3ffe5a94ec739c7e bfbf464252514260 bfd2cb6472987a90 3fe13e42c10575c8 3fffc51803d9d52c 3fd1bbddaef06bb0 bff335eabafa1686 3ff6fd2059858936 bfb896095f929a80 3fe2b15252620adc bfdeef0520677b00 bff19565afe1f860 3ff501740bf7c00c bff4508101888468 3fdad7e16f7b17b0 3ff526b88fc4bc2c 3ffac257d198ef14 bfe10419e90a7478 3fec321dbf49e8fc 3feed6be216cfbe0 bffb1deccc928358 bfe418dc15da547c 3f99e6fe9cbd5b80 bff1116be93b0c34 3fdf9a32af2925d0 3fc6a5a3d5158ad0 3ff446df18714846 bfe5d5f4cc63ce64 bffbbff4c8f32e7c 3ff13fbe39b69a2a 3febef0a2832dff0 bfb63c88b41d3260 bffc343ca671c84a 3fcdfce90ab75c00 3ff15fec8894551a 3fd676541d526520 bfc6325e8dcb5670 3fe6500bce66b8d8 3febdff85a307c84 bfc25c7cda75ba70 bfa6fc55b41fe900 3febe27bc9e67cdc bfcf3714f1fa9340 3fa8659b7624ee80 3ff78096b6c08d00 3fe84ae39bfe3b20 3f8b956db1de3400 3feef888415b3614 3fcd1f5f7700ea70 3fd9d3aade97f5f0 bff69980bc012d58 bff208669ab9b67e 3fe1baecd92f3168 3ff4e2dddb4fef26 3fec0deff27f7090 bffdfc2895a8ea38 3fe5b64b96efb60c 3fd2eab51eb71700 bfde9d92e66358b0 3fea9592638bcd88 bffbc9cbd231c41e 3fb6b1fda5f10c20 3ff54da58ba3e6c0 3ff0b724a8c98956 bff84f92eaceb8b4 3feb5e15b01c8970 3ffda06d7c0c87f6 bfe654b813ad0b9c bfce354cebae0860 bff6e5ab40db1982 bff6d41657bd5086 bfe57972cfd5c624 bffbae82d292caca bfd0c35d733425f8 3ffb7c0a844e6cd8 3fe379ff6dc95e14 3ffd20f09b2caea0 3ff836efd5a8520e bff3ce6cae4ace9c bff619e014edc402 bff3fe0af2202258 bffb640505aa788c bff3e2c6760e6192 3ffff501ed07dfb4 3ffa6760f6ec17ec 3fffa03ca4548f48 3fe51c608e5ef634 bff4fcf9a4af3368 bff2980e817dad8c bff58f52ae6d744e 3fe4ce0604b6233c 3fe5312e83d470bc bfc675ad75ab3220 bffd6e900c9864a8 3fe458953156340c bfebbb8d2bacacfc 3fee0bdba4442560 bff7732708f33264 3ff9f01222a9ce2a 3ffdbfe4972e79a8 bff21c8c9e3405cc 3ffb64165047bc76 3ffc6774dd82b90e bfe72e66e0cc8d70 3fe7b01ba709c19c bff6944acd4f30ec bff7fd15f44d4dd4 bff052f04a2b8bb8 bfe6d113abcf24dc 3ff71e263f178596 3ff29220f6b94bde 3ff2d6b5b2ee6d96 bff28f2b494dcd44 3fddf15939a1f228 3fe8af42407199cc bfff1d112c68c8c8 3fffa6ae90d2aee4 3ff38a73c49d6540 3fca6b77aae4bb60 3ff2b9eb6432074a 3fdc47a698b45d10 bfd2e1484266baa0 bfe485ace38b3548 bfe215d23d9b78b8 3fd621e9d5a2c108 bffa70604884301a 3ff3a9831f21952a bff8ccbfdd58ae94 3ff64790c74335de bfcad43de1808aa0 3ffbcbaac05da3b6 bffa73f766eb8d48 3ffc8da1a249f4c8 bff5f8ef36632ebe 3fea3c689513da78 3ff88637574a9bf0 bff9f3e86dd9dce0 bff4cfabab48fe2c 3fe7bee49f576528 bff618fc77bca4b6 3fe9a5e49fb8c858 3feede73c42685a0 bfcdae2d3d1edc20 3ff264725280360c 3ff0c049d848a1e8 bff751c6ee3cefb8 bfefac1a699fe7b0 3ff481b8f9ae4412 bff360f3cec8f714 bff9b6062c75e250 bff324cd4ae2122c bff6b7c47cf18e10 3ff7eb208d237e7a 3fc16992cebbbf60 bffc6b57d1447442 bff6c5bd65488bd8 3fe6b5c4d7df9e78 bff3219377a1e474 3ff62f44c4578a70 bfc1ff12cc42d610 bffc4108506514ac bff1b167b83d9fc2 bffde3d73aa72570 bffa60a934c48b68 bfbcfd393220a3a0 3fe995223374cb40 3ffe753a39f060f0 3fd25c09967d9680 3ff6ae54077eb1ea 3fdd3865ed278458 3feccdfa9c7684e4 bface3030bd04800 bfee7f729668124c 3fe4085f5f935fac bff89fe5e38b130c 3ff835f378c4ef72 3ffbb3de2e0b10a0 3ff0cc034dfdd62a 3fe9a33f00867540 bfeafd77575d47a4 bff060ec3335f8ea 3ff90c09a7567f26 3ffc82734c318c8e 3fd10729df2f63c0 bff33483befbf3ea 3fc55c232c4ab170 bfd5019ad6110798 3ffff11ef0e86260 bfe0206348cb9118 3ffbd7364456b4c4 3ff98d2092b7240c 3fecbcaba6c640d4 3ffcc954cedd8be2 3ff2a8991d7499f4 3fe73487dc2bcc4c bff3945315249878 bffb25aac0413dca 3ff3bd9aad2e9eea bffb55dc7553d340 bffc37384869e7b4 3fe51a410438a558 3ff7805d3ad495ba 3fda54831c6f4138 3ff4f3c3a746edf8 bff904de6fef0d84 3ff8fb17d15d27bc 3fed45c8546c95e8 3fd204a1239a9328 bfe3e82bdddacf00 3ffc8399b25074dc 3fa42de9b416ce80 3ff84120e5345c62 bff9f138db4f9fee bff01f13234b56ea bff4338087116af4 bffae938bb8a2aa2 bff0343d53738630 3ff9089b504563b2 bff391dbf0e87786 3fc57889ee27c7b0 bffbbc98a8883472 bff2cf6c37d70df8 3fd67dfecbcd6a68 3ff66102a7a58500 bffc3ffccec2bb3a bfecf0815f0f2918 bff604be1f5eb016 bff033b7e598529c bfec9ede022026a8 3ffd0743e3c2afac 3ff1f77dc3ed6e1c 3fe86802ba8ec94c 3fef94b5c3d89ec4 3ff14033dc3ec300 3fdb913063dee518 3fe7b7d36af31984 3ffde3068b0e91bc bfe50318f968da68 bff4bfc38eee7364 3fe411136bb2d0e8 bfee26b6962644c8 3fe23214b7ceff88 3fef6973c427fc14 bffc6d4916d5ac24 bff025bb00bafcda 3ff787a86020e292 3ff9a2721f63566a 3ff9fb1d6ee9f9bc 3ff4dcdf81924dea bfaab564a8c541c0 bfd29590fa50e3a8 bff9d396e8455cba bfee8328e7ee854c 3ff4337d3f9a545c bfe71741ce8618f4 3fef8540a537ff90 bffaf9486f8434c6 bffdd3f05997e950 bfe2b4a0556b1f2c bffaaf61e69ae24e 3fe1137d61fab564 bfff981364f2bfa4 3fd1b84c524e11e0 3ffda42248414918 bffd109c49ac7976 bff482ad5799f0a6 bffac6ff65edb5b8 bff4d670a5a318d0 3fad88a467442100 3fd50aa7d313e550 bff6c0b1625560ea 3fca8d1cecfbbf20 bff9fd6ed6fef81c 3ffe2b97e4b99948 bff701c9f727406e bfda2e3b23d699c0 bfd51fa83499e798 bfea69149e5d4128 bfc174b3d4ed18b0 bffd615f49caab84 3ff052f8d4b3d388 3ff47f8933a462b4 bff1a3121a410392 3ff48ede0c80db0c bfba01cb34c01420 3fde6684555c4ce8 bfe45ca79ed411f4 bfee614b658bb7cc bff4a2d4f681a5c8 bff05bb89981a182 3f9f1caddc14b580 bfe7d3a4a1298e00 bfee3848894526c4 3ff9043e4fd1028a 3ff31e745881f41c 3ff08a8164142a34 3ffb1373b613e464 bffad7e89c96e634 bff1ed5985c14594 3ff64bbe493ac868 3febff5f17cac9ac bfb669e1085ffb80 bff5b163e29924ae bffbc01190297c3c bfed9e2756d34074 3fd8c0d34f1b9298 3fb383ac549d52c0 3fe5b652f1dd17b0 bfb10c68e36148c0 bffea2594b3b11a8 bffe42474dbafee8 bff2f22d2b28c9e8 bfffab2c50368a62 3fe28bf5305aff8c 3ff5450c2666fcb2 bfffbe7fd5ba7092 bffe9b45f7dd0de8 3ff26200d48ca064 bffe5d26d523b204 3fe0e1baa0c440cc 3fec4e5a56b3e80c 3fcfc3e568eeb8a0 3ffa9a5256b858a4 3fdcafe5e5863b00 3fe3f31ca212e5f0 bfd5243df51412d0 bfd9ad186ca8d780 3fd1059f69687c58 3ff59dd5496e8afa 3fcc4f1637425130 3fbe2e1c1ab7a4c0 bffb8f3a9e9e032c bff9188e20db052c 3fd8a492ae8d98f8 3ff6cd4e8b5fa2f0 bfc71422ac836780 bff7d307f4599e74 bffdbad8ae77abb0 3fc5c495cbb99b80 bfc1c6d873383270 bfa70128dc6aedc0 bff344c21251ae90 bff277f1bac7bf84 bfee46178ad4b868 bfffb829f280ba5a 3fe3de9795aa81f0 bffeec85d1af54fe 3fbdf6b4093a98c0 3fe1b3ba39b82688 bfffd1ee8ea445c2 bfb1f8d9698866a0 bff49da2d599483e bff55187003a05ee bfcaac462071f9c0 bff58436c15a8676 3fb40c0fd3aa5100 3ffa04cb12b50542 3ff48f7737cf3632 bfceb75686dca5c0 3ffaa78a9313e078 bff6b240856dfce6 bff316cd936b8b96 bfe4d4b70d92b964 bff9faf1f51270ee bfb18af7aa7833c0 3ff6af6461d948aa bfe3536be31153b8 3fbdedce50b421e0 3f7d2d64877d5200 3fec869293ba16f4 bffca79700f140fc bfe65db6bfd441d8 bfe88c5957d61ad4 3feb9bb0011932b8 3fef19c06874b128 bfc5e88c308ccf60 3fd051ea918c0e10 3ffd7d49ec022d42 3fc36f07f3cde380 3ffb43744f19e02a bff2a296c7d0b9f0 bfa1e3f2d1ca7680 bfa3043be76590c0 bff222d013c37ec6 3ffb7509acc73d16 bff0bb47708cf03a 3fe693d17437fe28 3ff85332a884ed78 3ffb5f6a48ac7498 bff334b9ad07cfc6 bfd7186cfe0142e8 bfe89d649c0528e4 bff8a0b4b4d26e68 bfffb8389e9bdd7c bffa0856abe331b6 3feab742730a3050 bfe4b78d9df2940c 3feaae7004124934 3fe3a9bf97fab5c8 bff480c769978550 bfde97375d296c98 bffa59c25fec5536 bfc0abbd441c5e80 3ffb87a4577c5390 bff8fcd68add5800 3fd0dbaa9bd2db00 bff5e253a8b791fe bff2d1132523df9e 3ff5f6bf0cc3b912 3ff317fb3fe54478 bffee815f9ad50d4 3fbd3e70613f57e0 3fec881b48e7821c 3fd7230621921ee0 3ff29a19135fb782 bffa90bb9fee8bfc bffbf3070316f498 bfe6cc77e98166b8 3ff47c0f0104b5ce bff7c9e5c2aa3fb0 bfd4814b6b758af0 bfc46b94eb373280 3ffe890b0eb78862 3fe0d0431ecec3e4 3ff5e2392622b942 bff29cb0ad162740 3ff916b8bb1c1cfc 3fbc2fa1f7096aa0 bfbfd97456b2e300 3ff83e912e98f9a6 bff4f461112d1bd8 3ff2fad8e76387f2 bffa5b1393eb4f66 3ff50efaa81182ba 3fe7be0c374d2434 3fe103322785aba8 3ff5a0ef1ee5a260 bff096a8165fe44e 3ff72004ca0e6114 bfeafc3c042f741c 3ffe676641fe56b8 bfe98854ec192ce0 3ff2a62b606680ac bff5c6f261babf34 3fec252b97683440 bfe4b14a20ca6844 3fef80e6fc8f4a08 3ff2d01fdf8f6ee2 3fe1e91d3d0c0870 3fc48fd3d9d30e40 3ff051a092d9a176 3fd2a14b44307dc8 bfe9172ea22b4ec0 3f5533b77e7b2800 3ff2db07ef621a82 bffe894b9137865e bfff58ecb2baed76 bffec9012f40c176 bff2739cac6f8eb2 3ff3eb3352498faa 3ffc3dcf2454ef7a bff1600013c441b0 3f6cd97199f95000 3fcc928887e44ba0 3ff0beccc8cdcbe6 bfff0e3e417490f6 3ff551b07d1a3742 bfe61640fc034370 bff07fc66f0218e6 3ff0ce5db94a2e34 bfcd263887e0e700 bfec2b34b101ed24 bfe4ec92102fc67c 3fbaee2c6d19fbe0 3fecd61626dac7d0 bff5804331dc7ace bfd743eff94bc420 3ff98473035d87c6 3fecf3148ef95ce4 bfd627a71fc91160 3ffe7f39ee7c9a60 bff3ac15512b19a2 bfebcb8a9c2ddefc 3ff7b54945679976 3ffe57090d7670fe 3fff1e4dee3d5e66 3fe5f371276d1df8 3feb1e1bcd616ab8 bffdc686792ecff2 3ff40714674ce0c8 3ffc07441d7cd728 bfe2c2894b95e47c 3ff4b6b1a95b5c5e bff9958cecdedfd4 bfb6b04cc1e3b440 3ffee4b92a0a5fce 3fe727a15e4202bc bffc2f86b4f5742c 3fd01e9800be1cc8 3fe035a551d4a398 bfa41adc7f5c6e00 3ffdb5cea297daf8 3fd34721c8787f28 bff234b6359372f8 bfe03fbdbe51412c 3ffd2b9c497edb5e bfd7a559ba143848 bfc5937db65488d0 3fd56abc49e00478 3fd72503191bd4c0 bff7f73cdb476fe2 3ffec6eeee8ce71a 3ff71e3eb5e561f8 bffbdf24ea197620 3fe3ab193d436b28 bffe24402a079c24 3fdb02d5fb21c678 3ff34e9d3b99e5a6 bfdf9528fdb4b1d0 bffc495037cb0578 bfff2c9e277c4ac4 3ff96dbe88fa2caa bff555f30c75ff26 3fe2d1733e03accc 3fcfea96bf34e240 3fdebe9351e64700 3fffa3eaaa7645c6 bffe701da60c63c2 bfd718b4bf80a4b0 3ff58b24c006e4c4 3feb73b80b9e2f84 bfe4bf090fd74ae8 3ff63c0cb3d3c3f4 bfcea1f6bdb33c00 3ff4a3cbb441d164 3ff2d14cb0e5bb9a bfe2981040711d88 3fe3730f127bbb20 3ff7ca7894813756 bfd6338856e1a5e0 3ff2491775394bea bfd098b2d7e29190 bfe01970e49a11f0 3ff05b9e9d6f1f42 3ff009b18fb021f0 3fe59da53cf7609c bfed0975748dc8e4 3fe77674bd854b28 3fdf1ecb1ba0c750 bffd9cfd5461ee32 3fe66bfa2f3435fc bff51bc0dffe4b3c 3fe6871b4c56099c 3ffe2ecc12d44942 3fd9f293692e0668 bffe960dfa0099ce bffd35817c13db14 3ff30f264094e128 bfb9ac0d0b65c420 3ff158f8dfb404d4 3fe8648bbd4991bc 3fe0757ef2f60e60 3fff4aad1431d93e bfbc660fab67dc60 bff1edda632fb494 3ffbe4bc8e9d2620 bfd7a3b49f56b360 bfda21b787b66160 3ff3974ca131b8d0 bff29189c917dd44 3ffe94f2a0eb33fc 3ff6a1ef79d6f79e 3ff6c9bba82c7912 3ff07220f2ff77f4 bff5d50a60e85cf0 bfe78996d7966a68 bfcf270199b9a7b0 bfdbfad7310552e0 3fc1df690a36bce0 3fe87fcfc579b664 bffa0e4da47d31ea bfdbc1865c9abfb8 bfce61408f9058d0 bfec35c75fba5d94 bfff404a58b3fe78 3fb405c2d12c2740 bff039eb4be5deb2 bfcdd76fc60e6eb0 3ff9d85e26da8964 bffcfdc2f07f5a24 bfe80092c3ee9ba8 bff1dae74de494ae 3fc196588f162610 bff6398f87fbe572 3ff2722e7ec7c0f4 bffcc744aa48d35c 3fe9f87b936733bc 3fa9cad45785cdc0 3fc95d109ff174e0 3ff710a7a8592708 bfedf931f2944a50 3ff132a80ab23860 3fe098c3d4aeffbc bfdc1211592d36c0 3ff0bc6be7f01d6e bff7eabb53adf892 bfd4c5931a809208 3feebfc0fbd7d57c 3fef5186136e5d68 3fdef4b30bf7e910 bfead324d238e350 3ffe633bd31984e4 3ff0fbb37b619fec bfd160f65e4b74f0 3feda1a49112f98c bfe5d72d522eed10 bfa90077df1d2b00 bff18184bcdfdf62 3fce5614cbad6f40 bfe38ce926c9b824 3ff35dd616883b2c 3fd7c562594eead8 3fffa4eba55b425c bfff44204de82d24 3ff7c5cfc12f7688 3ff193a1dc6ebdc8 3ff57d5ee475029e 3ffef3abed7fd608 bfe4313468b97bc8 3ff8bd122cfae6ba bfd4c1b8cf261170 3fda3cd13a97acc8 3ff76e36a2e66e36 3ff3f94ccff4dc0a 3ff78d944709805c 3fecb4082f8e2260 bfe2d84ee7feef08 bffd2f2ad38a91d4 3fedfb14306c5f10 3ff81dfdc58696ae 3ff93ab82319c482 bfff2f9eb438c3f2 3ff02a1f664f9488 bfe0bb84ea786148 3fded2f5a853d6e8 bfe0cb187ac6ca04 bffad6632fb52404 3fea6245ddb3df94 bfbb17d68b25f600 3fe9a8fd01a6cebc bff45310cf3d4562 3fe0e793b38b5800 bfd7ef72c466f308 3ff5015df858cb92 bffce654b98c62c0 bfe4a26b87b37438 bff4ed3195a95190 bffdfe288c3d4578 3ff9ed5e9ec84ba6 3fed0c7563a23594 bff767ef0fe9fa3e 3ff47caadb236dfa 3fd4101dd0148270 3ffd95ce6d837410 3ff665b4c875c802 bfe5b9c6a0dac49c bff712712d275c54 bfdedfcde3701da0 3fe47eec27ada120 bff3e425b24d7980 3ff6f5c4492eb5b2 bfef34d0ea7ee8d4 bff222bd78f3b13a 3fcc2b51e154d850 bff1e389d4e0080e bfed5a2020af72b8 3fd610e6e00b4120 3ff034ef5dfb6604 bfd7a9452b839068 bff1e61e4db4649a bfe5922e814729c8 3feaf688f45f0ed0 bfce7de2df365f40 3fed37a1b7e14a88 3ffc4fa42755db10 3fff88b602f05ce0 bff2924f10d3f55e 3ff0b407fb96a112 bff4e607a2d61468 bff898d461be41f4 3fe84d9a780e4d90 bff161bed43d4f58 bff14cf867cb34c0 bff0656edd82567a 3fe98e2369132d18 bfe83ef1956f0c8c 3ffee6e52b679b8e 3ff790a065279abe 3ffc1743a4d92e32 3fef73026ec5962c bfffe76b1b00821c bfddd16264911e30 bff2199577044f10 bffd7d050ab1b302 3fe88e3aac0e8a38 bfcffda132321d50 bfe410740efda2e8 bfafb2a210cc9e40 3fffcbcc21cbbebc 3fcb2ac68f3e51e0 3fea9bf1d067ab24 3ff077c3df02f63c bff54d92b94a753c 3fe9341bbdce07c4 bffa066c9d1b1f6a bfc8aabc91a21000 bff82d8c7897c7c8 bffdcbd42adef230 3ff429dcc3fdd750 3fcc7e695f525670 bff1ebcbad15b006 bffc6ef455deeaf0 3fc4c10e9006fea0 bfff352fb59ae3a8 3feccd0f405f4184 bfffce3d28082932 bff04ae5f9f885e0 bff318853e97b64c 3fff4cb0e228aff6 3ffa935310716f8c bfb15716bf66e4e0 bffad1066b4a3210 bfde3000545b2548 3ffa0679af0a629a 3fe1cd2010123248 bfff7ab97abeeb90 bff2cf91c35cd98a 3ff17c222b5316ba 3faa2c9c620c2700 bffe0977c622e2ca 3ffec59c14aa2c74 3ff17d56ea63bd22 3fc9a170fbf367e0 bfa9cf942faeb840 bffdd4041378857a 3ffe36449501bda8 bfd78d07b51f7f88 3fe9560c1f3231a0 bffc861beb5ffd68 bff546352025a51a 3ff8b1cd91f119d6 3fea06e7de759b54 3ff1fced3cca16d8 bfff4e3640d979e2 bff9c528cdde3b22 3fe14667d375f344 bffbb8e64767ab8c 3ff07402c0c9314e bfde4f2589907208 3fe1245b67c71b40 bfe1d854320aad34 bfd45006c0430b30 3fca7a7089f93950 3ffb77b720964f58 3ffe791d916171a0 bfd8bc0ee7bb9c80 bfca0d4c42c60b60 bfdbe0167527fe48 3ff58bc5b16d5934 3ff95f24c948f76a bff41aa7ef3f7010 bff65343dcc23fcc bff32cc997a3ad66 bffc7f418dca6c06 bfdd19c78328b3c8 3ff2fcdf3d609834 bffe3916550a8dfa bff140f46298333c 3fea2ccb890501b8 3ff33d64c313ded2 bff77bc5a0a6a58c 3ff5d20732e6f9b6 3ffd8e38e018c872 3ff4bc18b8856420 3fea590201c55b00 bffc43c82c90c778 3fbd0b9dc06fb960 3ff9772fef8fb1b0 3ff815cb88e8d89c 3fe017a6b4af45f0 3ff673621720dd88 3ff399cfb94794b6 bfdc377c4b1c5608 bffbbb21f92c2f3e 3ff56182f32bcb80 bff172bcf0828992 3fef8b29f3df21f8 bff67775826500a0 bff533a512de80ea 3ff31f08d4137620 3ffa96c7622d7260 3ff7e46c6099b22a 3fffccceda03bcc0 bfd80041422cee30 bff9f55662d3e8a8 bfe36260a7efb07c 3ff59532731c7fd4 3fe680267312a6bc 3ffe03b7bb056142 bfebb8b8481d8358 3fb1ad42094f95a0 3ff45faf63bc21fa bffa5bf1d47d3140 3fe9cf4843a14ba4 bfb2a0fdcab86420 bfecf1f70f30dbbc 3ff8e72066eac96a 3fc8d5f4e4a5cde0 bfc9dd6ef45b4860 3ff975be79562808 3fefd2f5262fb2f8 3ff7fa02e5e6d536 3ff02e039f39b8b2 bff77e6752e51958 bff877d1e90f53d2 bfe9ca7b91df8c90 bfe8e843e2f315e4 bff8e22020db2dd6 3fbec99e46020260 3fc525726261f360 bfcda6f25ff10a30 bff7983147ab4f26 bff9f9cd39c5776e 3fc0e2fbbce51dd0 bffa40dd2760712c bfebcd6226b12c6c 3ff6027590e5880a bfe97afcb270586c bfe6067f1a3b11c0 3feeb2888e7278e8 bfeb8f72a01ff85c bfe50835aaf48f54 3fda0583c5152890 3fff7c4b3cdf31e0 3fc993a1de45d430 3fdee12c87339518 3fc90987a77a9680 3ff010436e4768f2 3ff73e94d9c4db56 3ff2894efbf26806 3ff4fd601bc511aa 3ffb2ffcc057af30 3fc4d69d6aa16710 3ff9cc9123ccf406 3fdcf5e7e49309c8 3ff1a93dc981d72e 3fdc683ff47dd0f0 3ff4a9abb5882bf8 3fe13f959f0e6408 bfe95909aa64bbc4 bffeb3a49f610078 3fe98dbcbcff5e6c 3ff119669b6adae8 3ffa60cd61b3ec44 3fe78b5fcc4c26cc 3fdf630891ee8d10 bf8a53050d35ba00 3fbcf79acdbcda20 3fdd7d09b1fd1620 bfffb3e5e4abef14 3ffe8f0383242f3c bff24ccf91896638 3fe8429ea3236790 bff768a1be028308 bffa8cdda2e92ed0 bfd04cdf86b19060 bfe38e60d70a8dfc bfed3fcc11e31db8 3fe6270df342dac0 3fd0050a43a10ae8 bfd2283394c5b758 bfef8195de69bf04 bfeaef0ada0b5024 bffb9c4fe8dea062 3fe88904aa94fe38 bffaf00e65fe1088 3ffa7392bebeb326 3fd9b0d84103d1f0 3ff8a95e94768d28 bfff5bd4480e6390 3fc137629244a090 3ff402a2876b6f16 3feb37f20b41fb08 bffe9db0f35f5054 3ff4488eb1dfd0fa 3ff0b062e0534b5e bfe33a4d302ff670 bfea3db931801518 3fe5dae8fa822cc4 bfb21883f1a6f720 3ff32e8252c7451a bfed608be35430c0 3fe3d7d5504899e8 3ffd4e3155ef47f6 3fff601e658210e0 bff10eda3300f59c bff1dcdf9ab561c0 bfed8bd2134503fc bfd62e26add25420 bfe45eee3e548ac4 bffc7546a917c004 bff56a3906859992 3fec2dc1cdbe00fc 3fc3ce04dd14d970 3fedd413455c0ad4 3ffa70451ea57a14 bff34a6a92522fac 3ffe02112ba91458 bfe2027ad4972d4c bffe8da4c9b4c088 bfe3bad1de6520a0 3ff62c5eb525a6fc bfbe4b78a1a04c60 bfed9430b349487c 3ffa16fad6d39e36 bfe165cfa8063140 bfe6109cbb734bc8 bff66dc093b1e7ec 3fe1e1ef07ccc928 3fdf05a854863390 bfe678979ca8a830 bfa404fcba04bf00 3ff5c8f81d3496b6 bfc09d2cf76fade0 bfe4d8ca4583db90 3fbeccc6c5a1ac20 bfec27a29c5c5094 bfef301bb1557c54 3fe9eb23d73b2cbc 3fdcaeb92f1d9430 bffefc6c251babf0 3ff33dfba32a2fca bff5d70410893b48 3fe287e5d7ef38ac 3ffa35eb69ae93d4 bfe0b8f5a440c2fc 3f9a546c6a0b7a00 3ff7cb9e7edfaef2 bfe47f990bffa54c bfc97febc0cdbcc0 3fee8e86e998a950 bff2aea57a8b08b0 bfedfe40111e8b08 3fc039f4ec8467b0 3ffa1215c341c2d2 bfb296e3d63d0360 3fed9731a7c11140 bff0b576ab6de85a bfcefb6783f9d2b0 bffd0c483fa74f18 bfe4a9a2282d1f40 3fd96bd48de97f90 bffdf8d1f159efa2 bfe02cf083c6379c bff3a7cd2c75cb1a 3ffe61e59e8dd07e bffa518f0d46246a bff993980e38ab84 3ff4f8672a9657c2 bfe6fb0e93670320 bfc6dc3a0b8b48e0 bfff86d7f11d7de0 3ffcb040677ee9d0 bfeec350163fd998 bff446942ad486e8 bfcea920a64ba690 3ff5cae9837f8b1c 3fbb5dc25dd78dc0 3ff60741f8b317f4 bfdf7e3115c8d450 3ffead9de5b65184 3ff1a25b4e935fe0 3ff74ad081e38b82 bff1b2a861b04874 bfe1717149e8c638 3fe81aadb7af9c80 3ff9f1fac1efc20e 3ff8c9287f27e464 3fd53062d9de6df0 bfea41ba153ef9c8 3ff8fb522c8b8c32 3fda8989fc3ef4f8 bff1c6e04ddb52d2 bfb4e369087fa3c0 3ffb601a1379e1a4 3ffc3274cef51ae0 3ffa6f154c127ebc 3fab95da200e7fc0 3ff9a00ae7c6f25e bf9ca10d0f70f900 bff69fb2d605f200 bff0694e7ed54862 3ff87763b0577902 3ff3044f8cce2462 3ff80d1f155d0faa 3ff79c308071295e bfdb6ea4d78d1708 3ff95102ee96b97a bff6836cea7550b8 bff2f7f32767662e bfedfba44674dfec 3fd026b354756de0 bff681de1e9bc1b2 3fde404ce4e776b0 bffea139d3ad2a8c bfe91eb47f791380 3ff13b219cb7b744 bffed92917fa48d0 bfd8718034a6d478 bf9400bdd77ae680 3fc06ef29aad0310 bfb74529fdfe8920 bfe8fa27a729d310 3ffa3369599a43cc 3fc4a261469311d0 3ffa8ae3003dab2a bfeb18c7594b91f8 bfd4a97ef18c7600 bff8f9078323efc6 bfde6918b23dca60 3fe65911e5f9baac bff9573a5f448962 bfd763e2380358e8 3ff1a4fc3a234448 3fc959e413c6d4a0 3fff36363fb20016 bfea5af673b0f688 bffce0c361875216 bffd3d1a8ce8c9fa bfe3ee7afd3366d0 bff0dcf0c001d274 bffb9789b01e36ca bfa17310e3dd2e80 3ff71e8a9f67146e bff8733924724d7c 3fe2e47cd0249d44 3ffca8d073366628 3fb4df1babde9860 3fe3b44d546000cc 3ff17a5d1da9517c bff3ec5f3dc69d96 3fb82494c55b2780 bfe176dd16b5f158 bffa5786adf18a64 bfa57cdfaa79fe80 3fffd206ca31f312 bff3ee77259eb406 3ffca47fa73648d2 3fdf59523c4e7a10 3fd0c35091a42230 bff6bbdc3f74ad04 bfe7d4379967fa34 bffeea1fa6ff48c6 3fe85492593d7558 bff24bdb8cc2213a bffcc6965297afe0 bff41b4110cca96e 3fed4b5c36ab34b0 3ff5f33c516de098 3fe070dbf99820e4 3ff038df9b83234c 3fe4ef49c348e2c4 3ff50de33ede6278 bff8365ebbb0a380 bfc0eb17b7df3f00 bff8b2aa15be6c7c bff56c6d5413106e 3fbbd343ededef40 bfc639a2a1d85180 3fe06c87561a0eb8 3ffcc66c263f70a6 3ff42420ee9c5582 3ff0f9415009c092 3ff4c06df1fca896 3fca5aa63582b740 3fecf129c800e394 bfb0d8141315eac0 3ffdbe62947e6044 3ff2cbef84b13c36 bfe287142d4554f0 bfcf0672009b9b80 3ff5d7b55ebc36ec 3fc1c30e73ba5150 3fe1743ad6b07e98 3ff89e21bd15eb5e bfe3f7b632edc33c bfe84896d1fa5e50 bff92e97d85a0b9e bfff3305e87ff9b4 bff8cf8cb622438a bfd4263d97abb3c0 bfc28c68c8e32b60 bff1efd361699468 3ffd2ac8c6970546 3ff738ca8a065984 3ff2c969ff88d476 3ffaad27f27bd2a6 bff186be72a1bc90 bfbb0ffc2cf59b00 3fe00731ec879b04 bfedd1bc103a3634 3fb4dfc3c8ff1a00 bff87dc8971b36c0 3ff588734c4584ae 3ff2360c73d8a3ac 3fff5ff6b7410e28 bfff9b28507c031a bffdf4848f9c96ba 3feb8a75f5d466d4 bff12eeb98fb98f0 3fe9e43962ebc028 bff8b3d356dafcf6 3fcd52004dd709a0 bfe96299499a13b0 3fdd753bd6328518 bffa6640869ccb82 bfff8988aa47e528 bff3bef8228590ce 3ff24db0f6d41b96 bfe3cc0971fc7ce4 3fe8056755f3bfc8 bff282340ec3ce52 3ffb2a9f8dc431b0 bff607dbb8a45da2 3ff8e47772492aa0 3fdd3d1421f86ff0 3ff9d0456902b276 3ff29fd707c93008 bff81023cad9e630 3fdbb9b5a56014f8 3ff78a22b5223374 3fe58b0838e105d0 bfd6d166a20854d8 3fe6b38e1d39d3bc 3ff491df3f172e9c bfe81a392165e950 bfa4e1214afe3f80 3fd61c23b103dce0 3fea4087e23bcb40 bff3466c8744e8c6 bfefe22a13e7bb18 bff9767f168f3740 bfead1dfc187d9e8 3fe2d7fd890a7944 bfd700e05652db08 bffe4502e79277a0 bff7be2a95298e6a bffa4578c93cddc2 3ff676074b5c30c0 3fc7ff110754df50 3ffecf1157afc69c bfd6ecef0f4eb2f8 bfd9bb63eb3d4bc8 3fd7de016f748548 bfffb55929f54404 bfe26d8b34c5ca08 3ff10ddf27af15fc 3fed0cc4946c88ac bfc8dbe3e6255190 3fda675567a06728 bff545e9c6dcf4c0 3ff4692004ff768a bff6985b1b7635c2 bff3f3ee918b8196 3ff4b301470f5db6 bff12ff87b0e7836 3ffee02aa3bac112 bff1733c408ba988 bfe004d53f47e13c bff6844c0f3bd3be bffa3de72939cda0 bfbb03d8a40607e0 3fe4bd08b843728c bfef9edde491a484 3ff063cdf434aa28 bfc6543f6260ba70 bff25e9e2299eaf8 bfe2efda10a04d78 3ffe17c99c6a5da4 bff33322cc3b5c22 3fe9325250da851c bffe3e4df53ced0a bfeae5f89b434958 3ff31c6177766470 3ff68ee5819b0122 bff578a92468d42c bffa5d68791ed01c bff686dc7cfcec80 3ff8fbd92172e12c bfc84bba1f872090 3fe1b115ef787e14 bfc84b5bb8bfc560 bffc5df8ca1de35e 3fd7c1c7242270d0 bffbecbc71adc1b6 3ff815b0339e3cdc bff387ba023a80e4 bfc43a0985fee6d0 3ff7d70f815b7264 bfdf11dc2c3cee08 3fe3fbb6e6532de4 3fd8cd7c7c5e9ea8 3fe686fad327b374 3fddf4c95ad4efb0 bff2518aa4abb4da 3ff3d16b8581d2da bfe5c7cc83ef1c8c bfed9fb3ccb48c04 bff43dbb1a5ce3d8 3ff7155f2be9a992 3fe1cfc1ec1dc134 bff92c10fbcc02bc 3fff26bd79a3b23c bfe186927f68a0a0 3ffbbbf154daca10 3fef364d6b24c3ac 3fd190a6e081b340 bffc796f6e5e9cc6 bff5150b5071463c bff9f8943775e6b4 3ffd57408e538e9e 3fab6da43b512580 3ff12b6b8305a940 bfb1d512b7d65fc0 3ffb9a69bce480e6 3fe41409395699b8 bfe11d05d7d2f628 3ffff23099d1da12 bff848300e40bd42 3fe73985d3d3be00 bffa979f97b13a70 bfefd1587f5749f0 3ff00e7d0c707954 3febc326fbe4a6e0 3ff115886d3da2c2 3fce40c76b3d2e20 3feec80af2bb10a0 bff3b54c83725fb8 3ff164ce944df986 bfc8430dd6d05ad0 bfd48d85d7449de0 3ffb97c79bc78436 3fd7e8c0c653f998 3fd3cf5c2305df88 bfdd1003489f60f8 bfe8311263de9164 3ff1ec0508d17c2a 3ffbdc4fbac72f2e bfec999e30a2153c 3ff9729b4fd85a74 3ffd9e5f491c0984 3ff53b2f5f893c7c 3ffd17df10682c02 bfe1e469763a8120 bfd7ec2d38876aa0 bfc3867baaf733d0 bfe91c42a19436cc 3fe5d0fc6ef00880 bfd642c045c3e1e8 3ff20c5b01b0ac4e 3ffc4df450a8a6dc bfd8aee408e171b0 bfefd6a286d34b98 3feae8144b30c260 3fdb33cf3bfb3510 3fed801c31e95804 bff756fbd2e8c832 bfe57bad3a8f98ac bfd127a003c29328 bfe9dcdfa7f91a78 3fca299d0fe9ac90 3ff2d8a6955c85ba 3ff6557dbd831e58 3fef9722929ce8a0 3fa3ea4f998e6180 bfe8b54164f02a28 bfe3df89f26e8894 3ff01ee537eadb3a bfd7383bd31b5848 bfdd90f3049aed40 3fd2962b00045f58 3ffb1e05d68931de bfd9d84fcf2ed2f8 3fe237a37cf48ba4 bfdd577666513158 bff4ddcc263cb496 bff07a00b2b1bb12 bfd8a94a9a024480 3fc0a4d1480d3400 3ff4e47f70f3475a bfea6f60971038d4 3fe0ea9eeceeca60 bfe31ec711c75ed8 bfd7560b0f2874c8 bfefeb4377a19cc0 3fec8241db06fa0c 3ff97034f8cb181c 3ffa9fd49eef7688 bff725ee5c60ba60 bfffbb7eaae38c4a 3ff4f9ac69796c68 bffeefb819e75be6 bffc855a40e2c962 bfebb6e6fe5270dc 3fe9002cff5cc994 3ffc50dd6f3c10a4 bfcbca4dff92c090 bff81bc8e599659c 3fe0cbe492c03270 bfcf7b6b01a91860 bff346152b5c8f80 bff0a2066be80346 3ff02c8c3e18e088 3ff91f18f9d0688c 3ff1d8fdf19799fa 3ff2c73933dce704 bff7c0a2cf04acd0 3fe772f98dc7d340 3f90c74213c42480 bffa3b41fff0fa18 bfc95ea23af8b9a0 3fe6cd7c8579dd54 3fe2e9b16c9fc480 3fbcd6ee163d9c00 3ff0a7dd4ca27826 bfff7bf340aa8560 3fab81d436221f00 3fba49ab92e25560 3fd28ad5f489b038 3fecb56f759007ac bff3e5cd15f405ee 3ff8e8df26de5116 bfc8b6aa3a5ff600 bff96aa7bff8735e bfe6f586799ac374 bfe87a47f77f6930 bff1d7cc564a82ae bff603490b2a6e04 bffd6351767051d6 bff8f2553228ddf0 3ff134c0248a5bbc bfff0122fa727d1c 3fe655ab95ec5adc bfaf57da91ee8180 bff0c835e8a691ca 3fedb395910d672c 3fec9b1cd41a1d98 bff887a59667e68c bf9fc067cea7ee80 3ff47821711c973c bff6c7201c710710 3ffbd1bc8768919e 3ff4e3750afba060 3ff243b637fc0c34 3fd207df0c2a7a20 3ff0815e6bb4cb24 bfff40c949691370 bfe09f3d9cb33a98 bfc4d68ce9754f50 bfe4f8ef201cb278 bff714e038301a94 3ff2061153355b68 3fef2b1b13efe5c8 bfe8025fa51546d4 3ff0c8439ae679f4 3fe2e153333541a0 bfcc3278527a9690 3ffa512624870bae bfeea949d0a4046c bfed1c93f8c9ec04 bf98e7fca946db80 bfe6374e0856f874 3fd6ffb6e873d758 bffcd80f656c5a92 3fc719281dc39290 3fe4784f2dd74d8c bffe388dd9b01c64 bfe18d6dc71233d8 3fe25b6cc99173d8 3fc603717d187630 bfe77bb4f0d21310 3ff071de1d1d0b7a bfeefa9b9a5b0a10 bfff968c4a0f39e0 bfed05d7446f20d4 bfe45d4a3b629804 bfd794abb26aa3a8 bff19bff2c703aca bfff5ed58a8e6f46 3ff0c7007acc177c bff3578fd64a9114 bff7d81ccc4ef5d0 3ff0d552895e7596 bfdcbb069264abb8 bffdc1de1ed9522e 3ff54566d623c6f0 3ff5101c13eb7b90 3ff0ad2433a4dc46 3ff1f081cc56ef80 bff8ea9aab93a07c bfffa861a6affdc8 bfc8cbf194559e00 3ff236358039b6d2 bfe927690fdd5948 3fd1feba63a27690 bfecc16e2464d89c bff38ba56cb72450 3fda36fac5f33318 bffe4a2b3e105644 bfb855da84ac7f20 bff7f1f2888d1064 3fdd28c8ce733b88 3fe4cfd57d99f67c 3fc0457b82713190
out float64 - : 402beafeac73a2fc
case float64/40x40-as-float32
tol 0
in x float64 40,40 : 3ffc3f426855afb6 bfc3c74992d5c6d0 bff851ed3e396872 3ff95d0e1dc7d73a bfcfe6d9e8f48f40 bfdc85fca5bad4e0 3ffbc8930efd337a 3fffc657d36148aa 3fe1560c529ecbbc 3ff52c714db4180a 3fbcb784b54b84a0 3ff68be43ba2f9fe 3f90fa82e510d680 3ff91b681dcf1102 bffefd80f6fa6dc2 bffadcb52f061230 bfb4577c6eed6fe0 3fdcf97231c81f10 bfa04945dc22c380 bff17bded001cbca 3ff44d71b58ce81c bf9de2d12a1f6a00 3feb30b90969c320 3fed136d5ab2dccc bff52e724b83bfdc bfe1c4c0c6a986cc bf825a1006109b00 bff2a1b0c0a962fc 3fead9c40a45dbb0 bff7df624ed3815e 3ff321d4e4d6f1f6 bfd95611b230e138 bff231185918db66 3fd9cb7cf960a830 bff641a5268fcf3e bfe80f58c275d028 3ffd0d4582c30fc4 3ff1977ef669fa2e 3fc88d55bc17cde0 bff281d3cdc8c950 3ffdf20424fb88cc 3fc6eaedd9596e40 bffaa2666640bf3a bffeb83daca6c9ae 3fdff0f878b022b8 3fe67c5ab43658b8 bff79926cd12efa8 bff79f2ca955d376 bfbfddbc1d9a5ae0 3fe2d558c1b88498 3ff4649bace66e58 bffc46fb744c019c bfbb801b6535f6a0 3fe67c91337f4f6c 3fdb727577deda60 bfc84dcc0d2e8980 3fe1865f507ccc7c bfe90af67b33ed5c 3fdfdaced7c68818 3ff7de26bc9ca9d4 3ffc444dcf5f3b60 3fffa110318d26c4 3ff65f5f2db79cf0 3fe8e52ec10bf824 3ff10215f8658526 3ff896a128697be0 bff86c2aaac3f990 bfe3568381843770 bffd8332df954fac bff763136f4c28a6 bff172488bdc6552 3fe7487b04105f04 3ff6a44c16109364 3fec0fb4912d4318 3fee707f2562873c bff6b3ff554e92c6 3fed06ce1d75b1a0 3fcd21a34ac9c020 bfd63f0a891318a0 bffd4ca7219f8140 bffbeb2b6623d508 bff971e27ba22c00 bffc68af223e8c04 3fe3c9d2a2559490 3fbc48ab473c8d20 3fe986c491a7dfcc 3fa1304d569c3e00 3ff8b25948192524 bff3bad2b934b50e bfff786faa2d7304 bfd591e3be4bfaf0 bffbd53b7e83f9b4 bffd1fc81cde644e 3ff3a1eee40dac80 3ff3b4514833e902 3ff8f7dec94e7e1e 3fe458e2581ce4f4 bff04c36884a5b80 3ff4c58737c0b084 3ff35343c9f2f8ae bfa94ec1229ab240 bfb1045f9d00dde0 3fd2ad917a65e4b0 3fe358817009eaf8 3fdcb9d3ef094f10 bff0a9f5d86db516 bff36ad56cdeccfa 3ff152d8838fe2c0 bff3afdb94e338b0 3fa348535658ee80 bffd55b1a0cb8812 3ff446ea4611bbd2 3fa072c676c63540 3ffe34d9a73bc582 bfec4c6dc4b6d2bc 3ff42e3a0342ccda bfffff6c1f7b6506 3ff81e06e9871b02 3fe866513228236c bfdc10c738877d30 bfc3bf704516f810 3ff631e2efcb30b2 bff4afc4fa4b0622 bff2cdd153c26c50 3fd6ac38847adb88 3fdf7632b77637c8 3fcdf2589c223fa0 3ff786d0e2dd07ca bff9b727bfdee202 3febd55f2d8f7284 3feef4eb5014e0a8 bfeeef90b33a68f8 3ffff1161fd66b50 bffaf8bfd2768422 3ff2dd9967979280 3fdfd1c423ca7878 bfd87c6cdbb15f08 bfe227bb8a2171c0 bfeeebf2b995b008 bfe541f7c8a62ca0 3fd78baac2238e98 bff9d9bb755ac23c bfe8f0be26f6d410 bffdc45204fe26b2 bfe5f19564562f64 bff3bd9828b62580 3fee407f176f38a4 3fd11a209036ce20 3fccb789775c3510 3fc2b46b5720de80 3fd2924b7c62ab00 3ffac1f8785ae686 bfe68b8022463880 bff45071430d8df6 3fd358bad1a0d7d0 bff6dd2d196c1198 bff10852f337c752 bfeccde5a438486c 3ff87d7b8f07fe64 3ffcaa9fe5c358ca 3fff8d123e83e476 3ff5a5712424d0c0 3fbfb37aa7fbfcc0 bfc1d3db321d8bc0 bfdfb6b3fdbad8f0 bfe83852c03620ec 3ffe791716a93e70 3fe4d6bf27f46904 3fe439d57932a1c4 3fd5819e15a3c5f0 3feaeaeac5616f50 3fd14a7cd628cc28 bff37db6e21493b6 3fe24c666687b588 3ff984fe3b9da0aa 3fcf1d821f5a6eb0 3ffe5a94ec739c7e bfbf464252514260 bfd2cb6472987a90 3fe13e42c10575c8 3fffc51803d9d52c 3fd1bbddaef06bb0 bff335eabafa1686 3ff6fd2059858936 bfb896095f929a80 3fe2b15252620adc bfdeef0520677b00 bff19565afe1f860 3ff501740bf7c00c bff4508101888468 3fdad7e16f7b17b0 3ff526b88fc4bc2c 3ffac257d198ef14 bfe10419e90a7478 3fec321dbf49e8fc 3feed6be216cfbe0 bffb1deccc928358 bfe418dc15da547c 3f99e6fe9cbd5b80 bff1116be93b0c34 3fdf9a32af2925d0 3fc6a5a3d5158ad0 3ff446df18714846 bfe5d5f4cc63ce64 bffbbff4c8f32e7c 3ff13fbe39b69a2a 3febef0a2832dff0 bfb63c88b41d3260 bffc343ca671c84a 3fcdfce90ab75c00 3ff15fec8894551a 3fd676541d526520 bfc6325e8dcb5670 3fe6500bce66b8d8 3febdff85a307c84 bfc25c7cda75ba70 bfa6fc55b41fe900 3febe27bc9e67cdc bfcf3714f1fa9340 3fa8659b7624ee80 3ff78096b6c08d00 3fe84ae39bfe3b20 3f8b956db1de3400 3feef888415b3614 3fcd1f5f7700ea70 3fd9d3aade97f5f0 bff69980bc012d58 bff208669ab9b67e 3fe1baecd92f3168 3ff4e2dddb4fef26 3fec0deff27f7090 bffdfc2895a8ea38 3fe5b64b96efb60c 3fd2eab51eb71700 bfde9d92e66358b0 3fea9592638bcd88 bffbc9cbd231c41e 3fb6b1fda5f10c20 3ff54da58ba3e6c0 3ff0b724a8c98956 bff84f92eaceb8b4 3feb5e15b01c8970 3ffda06d7c0c87f6 bfe654b813ad0b9c bfce354cebae0860 bff6e5ab40db1982 bff6d41657bd5086 bfe57972cfd5c624 bffbae82d292caca bfd0c35d733425f8 3ffb7c0a844e6cd8 3fe379ff6dc95e14 3ffd20f09b2caea0 3ff836efd5a8520e bff3ce6cae4ace9c bff619e014edc402 bff3fe0af2202258 bffb640505aa788c bff3e2c6760e6192 3ffff501ed07dfb4 3ffa6760f6ec17ec 3fffa03ca4548f48 3fe51c608e5ef634 bff4fcf9a4af3368 bff2980e817dad8c bff58f52ae6d744e 3fe4ce0604b6233c 3fe5312e83d470bc bfc675ad75ab3220 bffd6e900c9864a8 3fe458953156340c bfebbb8d2bacacfc 3fee0bdba4442560 bff7732708f33264 3ff9f01222a9ce2a 3ffdbfe4972e79a8 bff21c8c9e3405cc 3ffb64165047bc76 3ffc6774dd82b90e bfe72e66e0cc8d70 3fe7b01ba709c19c bff6944acd4f30ec bff7fd15f44d4dd4 bff052f04a2b8bb8 bfe6d113abcf24dc 3ff71e263f178596 3ff29220f6b94bde 3ff2d6b5b2ee6d96 bff28f2b494dcd44 3fddf15939a1f228 3fe8af42407199cc bfff1d112c68c8c8 3fffa6ae90d2aee4 3ff38a73c49d6540 3fca6b77aae4bb60 3ff2b9eb6432074a 3fdc47a698b45d10 bfd2e1484266baa0 bfe485ace38b3548 bfe215d23d9b78b8 3fd621e9d5a2c108 bffa70604884301a 3ff3a9831f21952a bff8ccbfdd58ae94 3ff64790c74335de bfcad43de1808aa0 3ffbcbaac05da3b6 bffa73f766eb8d48 3ffc8da1a249f4c8 bff5f8ef36632ebe 3fea3c689513da78 3ff88637574a9bf0 bff9f3e86dd9dce0 bff4cfabab48fe2c 3fe7bee49f576528 bff618fc77bca4b6 3fe9a5e49fb8c858 3feede73c42685a0 bfcdae2d3d1edc20 3ff264725280360c 3ff0c049d848a1e8 bff751c6ee3cefb8 bfefac1a699fe7b0 3ff481b8f9ae4412 bff360f3cec8f714 bff9b6062c75e250 bff324cd4ae2122c bff6b7c47cf18e10 3ff7eb208d237e7a 3fc16992cebbbf60 bffc6b57d1447442 bff6c5bd65488bd8 3fe6b5c4d7df9e78 bff3219377a1e474 3ff62f44c4578a70 bfc1ff12cc42d610 bffc4108506514ac bff1b167b83d9fc2 bffde3d73aa72570 bffa60a934c48b68 bfbcfd393220a3a0 3fe995223374cb40 3ffe753a39f060f0 3fd25c09967d9680 3ff6ae54077eb1ea 3fdd3865ed278458 3feccdfa9c7684e4 bface3030bd04800 bfee7f729668124c 3fe4085f5f935fac bff89fe5e38b130c 3ff835f378c4ef72 3ffbb3de2e0b10a0 3ff0cc034dfdd62a 3fe9a33f00867540 bfeafd77575d47a4 bff060ec3335f8ea 3ff90c09a7567f26 3ffc82734c318c8e 3fd10729df2f63c0 bff33483befbf3ea 3fc55c232c4ab170 bfd5019ad6110798 3ffff11ef0e86260 bfe0206348cb9118 3ffbd7364456b4c4 3ff98d2092b7240c 3fecbcaba6c640d4 3ffcc954cedd8be2 3ff2a8991d7499f4 3fe73487dc2bcc4c bff3945315249878 bffb25aac0413dca 3ff3bd9aad2e9eea bffb55dc7553d340 bffc37384869e7b4 3fe51a410438a558 3ff7805d3ad495ba 3fda54831c6f4138 3ff4f3c3a746edf8 bff904de6fef0d84 3ff8fb17d15d27bc 3fed45c8546c95e8 3fd204a1239a9328 bfe3e82bdddacf00 3ffc8399b25074dc 3fa42de9b416ce80 3ff84120e5345c62 bff9f138db4f9fee bff01f13234b56ea bff4338087116af4 bffae938bb8a2aa2 bff0343d53738630 3ff9089b504563b2 bff391dbf0e87786 3fc57889ee27c7b0 bffbbc98a8883472 bff2cf6c37d70df8 3fd67dfecbcd6a68 3ff66102a7a58500 bffc3ffccec2bb3a bfecf0815f0f2918 bff604be1f5eb016 bff033b7e598529c bfec9ede022026a8 3ffd0743e3c2afac 3ff1f77dc3ed6e1c 3fe86802ba8ec94c 3fef94b5c3d89ec4 3ff14033dc3ec300 3fdb913063dee518 3fe7b7d36af31984 3ffde3068b0e91bc bfe50318f968da68 bff4bfc38eee7364 3fe411136bb2d0e8 bfee26b6962644c8 3fe23214b7ceff88 3fef6973c427fc14 bffc6d4916d5ac24 bff025bb00bafcda 3ff787a86020e292 3ff9a2721f63566a 3ff9fb1d6ee9f9bc 3ff4dcdf81924dea bfaab564a8c541c0 bfd29590fa50e3a8 bff9d396e8455cba bfee8328e7ee854c 3ff4337d3f9a545c bfe71741ce8618f4 3fef8540a537ff90 bffaf9486f8434c6 bffdd3f05997e950 bfe2b4a0556b1f2c bffaaf61e69ae24e 3fe1137d61fab564 bfff981364f2bfa4 3fd1b84c524e11e0 3ffda42248414918 bffd109c49ac7976 bff482ad5799f0a6 bffac6ff65edb5b8 bff4d670a5a318d0 3fad88a467442100 3fd50aa7d313e550 bff6c0b1625560ea 3fca8d1cecfbbf20 bff9fd6ed6fef81c 3ffe2b97e4b99948 bff701c9f727406e bfda2e3b23d699c0 bfd51fa83499e798 bfea69149e5d4128 bfc174b3d4ed18b0 bffd615f49caab84 3ff052f8d4b3d388 3ff47f8933a462b4 bff1a3121a410392 3ff48ede0c80db0c bfba01cb34c01420 3fde6684555c4ce8 bfe45ca79ed411f4 bfee614b658bb7cc bff4a2d4f681a5c8 bff05bb89981a182 3f9f1caddc14b580 bfe7d3a4a1298e00 bfee3848894526c4 3ff9043e4fd1028a 3ff31e745881f41c 3ff08a8164142a34 3ffb1373b613e464 bffad7e89c96e634 bff1ed5985c14594 3ff64bbe493ac868 3febff5f17cac9ac bfb669e1085ffb80 bff5b163e29924ae bffbc01190297c3c bfed9e2756d34074 3fd8c0d34f1b9298 3fb383ac549d52c0 3fe5b652f1dd17b0 bfb10c68e36148c0 bffea2594b3b11a8 bffe42474dbafee8 bff2f22d2b28c9e8 bfffab2c50368a62 3fe28bf5305aff8c 3ff5450c2666fcb2 bfffbe7fd5ba7092 bffe9b45f7dd0de8 3ff26200d48ca064 bffe5d26d523b204 3fe0e1baa0c440cc 3fec4e5a56b3e80c 3fcfc3e568eeb8a0 3ffa9a5256b858a4 3fdcafe5e5863b00 3fe3f31ca212e5f0 bfd5243df51412d0 bfd9ad186ca8d780 3fd1059f69687c58 3ff59dd5496e8afa 3fcc4f1637425130 3fbe2e1c1ab7a4c0 bffb8f3a9e9e032c bff9188e20db052c 3fd8a492ae8d98f8 3ff6cd4e8b5fa2f0 bfc71422ac836780 bff7d307f4599e74 bffdbad8ae77abb0 3fc5c495cbb99b80 bfc1c6d873383270 bfa70128dc6aedc0 bff344c21251ae90 bff277f1bac7bf84 bfee46178ad4b868 bfffb829f280ba5a 3fe3de9795aa81f0 bffeec85d1af54fe 3fbdf6b4093a98c0 3fe1b3ba39b82688 bfffd1ee8ea445c2 bfb1f8d9698866a0 bff49da2d599483e bff55187003a05ee bfcaac462071f9c0 bff58436c15a8676 3fb40c0fd3aa5100 3ffa04cb12b50542 3ff48f7737cf3632 bfceb75686dca5c0 3ffaa78a9313e078 bff6b240856dfce6 bff316cd936b8b96 bfe4d4b70d92b964 bff9faf1f51270ee bfb18af7aa7833c0 3ff6af6461d948aa bfe3536be31153b8 3fbdedce50b421e0 3f7d2d64877d5200 3fec869293ba16f4 bffca79700f140fc bfe65db6bfd441d8 bfe88c5957d61ad4 3feb9bb0011932b8 3fef19c06874b128 bfc5e88c308ccf60 3fd051ea918c0e10 3ffd7d49ec022d42 3fc36f07f3cde380 3ffb43744f19e02a bff2a296c7d0b9f0 bfa1e3f2d1ca7680 bfa3043be76590c0 bff222d013c37ec6 3ffb7509acc73d16 bff0bb47708cf03a 3fe693d17437fe28 3ff85332a884ed78 3ffb5f6a48ac7498 bff334b9ad07cfc6 bfd7186cfe0142e8 bfe89d649c0528e4 bff8a0b4b4d26e68 bfffb8389e9bdd7c bffa0856abe331b6 3feab742730a3050 bfe4b78d9df2940c 3feaae7004124934 3fe3a9bf97fab5c8 bff480c769978550 bfde97375d296c98 bffa59c25fec5536 bfc0abbd441c5e80 3ffb87a4577c5390 bff8fcd68add5800 3fd0dbaa9bd2db00 bff5e253a8b791fe bff2d1132523df9e 3ff5f6bf0cc3b912 3ff317fb3fe54478 bffee815f9ad50d4 3fbd3e70613f57e0 3fec881b48e7821c 3fd7230621921ee0 3ff29a19135fb782 bffa90bb9fee8bfc bffbf3070316f498 bfe6cc77e98166b8 3ff47c0f0104b5ce bff7c9e5c2aa3fb0 bfd4814b6b758af0 bfc46b94eb373280 3ffe890b0eb78862 3fe0d0431ecec3e4 3ff5e2392622b942 bff29cb0ad162740 3ff916b8bb1c1cfc 3fbc2fa1f7096aa0 bfbfd97456b2e300 3ff83e912e98f9a6 bff4f461112d1bd8 3ff2fad8e76387f2 bffa5b1393eb4f66 3ff50efaa81182ba 3fe7be0c374d2434 3fe103322785aba8 3ff5a0ef1ee5a260 bff096a8165fe44e 3ff72004ca0e6114 bfeafc3c042f741c 3ffe676641fe56b8 bfe98854ec192ce0 3ff2a62b606680ac bff5c6f261babf34 3fec252b97683440 bfe4b14a20ca6844 3fef80e6fc8f4a08 3ff2d01fdf8f6ee2 3fe1e91d3d0c0870 3fc48fd3d9d30e40 3ff051a092d9a176 3fd2a14b44307dc8 bfe9172ea22b4ec0 3f5533b77e7b2800 3ff2db07ef621a82 bffe894b9137865e bfff58ecb2baed76 bffec9012f40c176 bff2739cac6f8eb2 3ff3eb3352498faa 3ffc3dcf2454ef7a bff1600013c441b0 3f6cd97199f95000 3fcc928887e44ba0 3ff0beccc8cdcbe6 bfff0e3e417490f6 3ff551b07d1a3742 bfe61640fc034370 bff07fc66f0218e6 3ff0ce5db94a2e34 bfcd263887e0e700 bfec2b34b101ed24 bfe4ec92102fc67c 3fbaee2c6d19fbe0 3fecd61626dac7d0 bff5804331dc7ace bfd743eff94bc420 3ff98473035d87c6 3fecf3148ef95ce4 bfd627a71fc91160 3ffe7f39ee7c9a60 bff3ac15512b19a2 bfebcb8a9c2ddefc 3ff7b54945679976 3ffe57090d7670fe 3fff1e4dee3d5e66 3fe5f371276d1df8 3feb1e1bcd616ab8 bffdc686792ecff2 3ff40714674ce0c8 3ffc07441d7cd728 bfe2c2894b95e47c 3ff4b6b1a95b5c5e bff9958cecdedfd4 bfb6b04cc1e3b440 3ffee4b92a0a5fce 3fe727a15e4202bc bffc2f86b4f5742c 3fd01e9800be1cc8 3fe035a551d4a398 bfa41adc7f5c6e00 3ffdb5cea297daf8 3fd34721c8787f28 bff234b6359372f8 bfe03fbdbe51412c 3ffd2b9c497edb5e bfd7a559ba143848 bfc5937db65488d0 3fd56abc49e00478 3fd72503191bd4c0 bff7f73cdb476fe2 3ffec6eeee8ce71a 3ff71e3eb5e561f8 bffbdf24ea197620 3fe3ab193d436b28 bffe24402a079c24 3fdb02d5fb21c678 3ff34e9d3b99e5a6 bfdf9528fdb4b1d0 bffc495037cb0578 bfff2c9e277c4ac4 3ff96dbe88fa2caa bff555f30c75ff26 3fe2d1733e03accc 3fcfea96bf34e240 3fdebe9351e64700 3fffa3eaaa7645c6 bffe701da60c63c2 bfd718b4bf80a4b0 3ff58b24c006e4c4 3feb73b80b9e2f84 bfe4bf090fd74ae8 3ff63c0cb3d3c3f4 bfcea1f6bdb33c00 3ff4a3cbb441d164 3ff2d14cb0e5bb9a bfe2981040711d88 3fe3730f127bbb20 3ff7ca7894813756 bfd6338856e1a5e0 3ff2491775394bea bfd098b2d7e29190 bfe01970e49a11f0 3ff05b9e9d6f1f42 3ff009b18fb021f0 3fe59da53cf7609c bfed0975748dc8e4 3fe77674bd854b28 3fdf1ecb1ba0c750 bffd9cfd5461ee32 3fe66bfa2f3435fc bff51bc0dffe4b3c 3fe6871b4c56099c 3ffe2ecc12d44942 3fd9f293692e0668 bffe960dfa0099ce bffd35817c13db14 3ff30f264094e128 bfb9ac0d0b65c420 3ff158f8dfb404d4 3fe8648bbd4991bc 3fe0757ef2f60e60 3fff4aad1431d93e bfbc660fab67dc60 bff1edda632fb494 3ffbe4bc8e9d2620 bfd7a3b49f56b360 bfda21b787b66160 3ff3974ca131b8d0 bff29189c917dd44 3ffe94f2a0eb33fc 3ff6a1ef79d6f79e 3ff6c9bba82c7912 3ff07220f2ff77f4 bff5d50a60e85cf0 bfe78996d7966a68 bfcf270199b9a7b0 bfdbfad7310552e0 3fc1df690a36bce0 3fe87fcfc579b664 bffa0e4da47d31ea bfdbc1865c9abfb8 bfce61408f9058d0 bfec35c75fba5d94 bfff404a58b3fe78 3fb405c2d12c2740 bff039eb4be5deb2 bfcdd76fc60e6eb0 3ff9d85e26da8964 bffcfdc2f07f5a24 bfe80092c3ee9ba8 bff1dae74de494ae 3fc196588f162610 bff6398f87fbe572 3ff2722e7ec7c0f4 bffcc744aa48d35c 3fe9f87b936733bc 3fa9cad45785cdc0 3fc95d109ff174e0 3ff710a7a8592708 bfedf931f2944a50 3ff132a80ab23860 3fe098c3d4aeffbc bfdc1211592d36c0 3ff0bc6be7f01d6e bff7eabb53adf892 bfd4c5931a809208 3feebfc0fbd7d57c 3fef5186136e5d68 3fdef4b30bf7e910 bfead324d238e350 3ffe633bd31984e4 3ff0fbb37b619fec bfd160f65e4b74f0 3feda1a49112f98c bfe5d72d522eed10 bfa90077df1d2b00 bff18184bcdfdf62 3fce5614cbad6f40 bfe38ce926c9b824 3ff35dd616883b2c 3fd7c562594eead8 3fffa4eba55b425c bfff44204de82d24 3ff7c5cfc12f7688 3ff193a1dc6ebdc8 3ff57d5ee475029e 3ffef3abed7fd608 bfe4313468b97bc8 3ff8bd122cfae6ba bfd4c1b8cf261170 3fda3cd13a97acc8 3ff76e36a2e66e36 3ff3f94ccff4dc0a 3ff78d944709805c 3fecb4082f8e2260 bfe2d84ee7feef08 bffd2f2ad38a91d4 3fedfb14306c5f10 3ff81dfdc58696ae 3ff93ab82319c482 bfff2f9eb438c3f2 3ff02a1f664f9488 bfe0bb84ea786148 3fded2f5a853d6e8 bfe0cb187ac6ca04 bffad6632fb52404 3fea6245ddb3df94 bfbb17d68b25f600 3fe9a8fd01a6cebc bff45310cf3d4562 3fe0e793b38b5800 bfd7ef72c466f308 3ff5015df858cb92 bffce654b98c62c0 bfe4a26b87b37438 bff4ed3195a95190 bffdfe288c3d4578 3ff9ed5e9ec84ba6 3fed0c7563a23594 bff767ef0fe9fa3e 3ff47caadb236dfa 3fd4101dd0148270 3ffd95ce6d837410 3ff665b4c875c802 bfe5b9c6a0dac49c bff712712d275c54 bfdedfcde3701da0 3fe47eec27ada120 bff3e425b24d7980 3ff6f5c4492eb5b2 bfef34d0ea7ee8d4 bff222bd78f3b13a 3fcc2b51e154d850 bff1e389d4e0080e bfed5a2020af72b8 3fd610e6e00b4120 3ff034ef5dfb6604 bfd7a9452b839068 bff1e61e4db4649a bfe5922e814729c8 3feaf688f45f0ed0 bfce7de2df365f40 3fed37a1b7e14a88 3ffc4fa42755db10 3fff88b602f05ce0 bff2924f10d3f55e 3ff0b407fb96a112 bff4e607a2d61468 bff898d461be41f4 3fe84d9a780e4d90 bff161bed43d4f58 bff14cf867cb34c0 bff0656edd82567a 3fe98e2369132d18 bfe83ef1956f0c8c 3ffee6e52b679b8e 3ff790a065279abe 3ffc1743a4d92e32 3fef73026ec5962c bfffe76b1b00821c bfddd16264911e30 bff2199577044f10 bffd7d050ab1b302 3fe88e3aac0e8a38 bfcffda132321d50 bfe410740efda2e8 bfafb2a210cc9e40 3fffcbcc21cbbebc 3fcb2ac68f3e51e0 3fea9bf1d067ab24 3ff077c3df02f63c bff54d92b94a753c 3fe9341bbdce07c4 bffa066c9d1b1f6a bfc8aabc91a21000 bff82d8c7897c7c8 bffdcbd42adef230 3ff429dcc3fdd750 3fcc7e695f525670 bff1ebcbad15b006 bffc6ef455deeaf0 3fc4c10e9006fea0 bfff352fb59ae3a8 3feccd0f405f4184 bfffce3d28082932 bff04ae5f9f885e0 bff318853e97b64c 3fff4cb0e228aff6 3ffa935310716f8c bfb15716bf66e4e0 bffad1066b4a3210 bfde3000545b2548 3ffa0679af0a629a 3fe1cd2010123248 bfff7ab97abeeb90 bff2cf91c35cd98a 3ff17c222b5316ba 3faa2c9c620c2700 bffe0977c622e2ca 3ffec59c14aa2c74 3ff17d56ea63bd22 3fc9a170fbf367e0 bfa9cf942faeb840 bffdd4041378857a 3ffe36449501bda8 bfd78d07b51f7f88 3fe9560c1f3231a0 bffc861beb5ffd68 bff546352025a51a 3ff8b1cd91f119d6 3fea06e7de759b54 3ff1fced3cca16d8 bfff4e3640d979e2 bff9c528cdde3b22 3fe14667d375f344 bffbb8e64767ab8c 3ff07402c0c9314e bfde4f2589907208 3fe1245b67c71b40 bfe1d854320aad34 bfd45006c0430b30 3fca7a7089f93950 3ffb77b720964f58 3ffe791d916171a0 bfd8bc0ee7bb9c80 bfca0d4c42c60b60 bfdbe0167527fe48 3ff58bc5b16d5934 3ff95f24c948f76a bff41aa7ef3f7010 bff65343dcc23fcc bff32cc997a3ad66 bffc7f418dca6c06 bfdd19c78328b3c8 3ff2fcdf3d609834 bffe3916550a8dfa bff140f46298333c 3fea2ccb890501b8 3ff33d64c313ded2 bff77bc5a0a6a58c 3ff5d20732e6f9b6 3ffd8e38e018c872 3ff4bc18b8856420 3fea590201c55b00 bffc43c82c90c778 3fbd0b9dc06fb960 3ff9772fef8fb1b0 3ff815cb88e8d89c 3fe017a6b4af45f0 3ff673621720dd88 3ff399cfb94794b6 bfdc377c4b1c5608 bffbbb21f92c2f3e 3ff56182f32bcb80 bff172bcf0828992 3fef8b29f3df21f8 bff67775826500a0 bff533a512de80ea 3ff31f08d4137620 3ffa96c7622d7260 3ff7e46c6099b22a 3fffccceda03bcc0 bfd80041422cee30 bff9f55662d3e8a8 bfe36260a7efb07c 3ff59532731c7fd4 3fe680267312a6bc 3ffe03b7bb056142 bfebb8b8481d8358 3fb1ad42094f95a0 3ff45faf63bc21fa bffa5bf1d47d3140 3fe9cf4843a14ba4 bfb2a0fdcab86420 bfecf1f70f30dbbc 3ff8e72066eac96a 3fc8d5f4e4a5cde0 bfc9dd6ef45b4860 3ff975be79562808 3fefd2f5262fb2f8 3ff7fa02e5e6d536 3ff02e039f39b8b2 bff77e6752e51958 bff877d1e90f53d2 bfe9ca7b91df8c90 bfe8e843e2f315e4 bff8e22020db2dd6 3fbec99e46020260 3fc525726261f360 bfcda6f25ff10a30 bff7983147ab4f26 bff9f9cd39c5776e 3fc0e2fbbce51dd0 bffa40dd2760712c bfebcd6226b12c6c 3ff6027590e5880a bfe97afcb270586c bfe6067f1a3b11c0 3feeb2888e7278e8 bfeb8f72a01ff85c bfe50835aaf48f54 3fda0583c5152890 3fff7c4b3cdf31e0 3fc993a1de45d430 3fdee12c87339518 3fc90987a77a9680 3ff010436e4768f2 3ff73e94d9c4db56 3ff2894efbf26806 3ff4fd601bc511aa 3ffb2ffcc057af30 3fc4d69d6aa16710 3ff9cc9123ccf406 3fdcf5e7e49309c8 3ff1a93dc981d72e 3fdc683ff47dd0f0 3ff4a9abb5882bf8 3fe13f959f0e6408 bfe95909aa64bbc4 bffeb3a49f610078 3fe98dbcbcff5e6c 3ff119669b6adae8 3ffa60cd61b3ec44 3fe78b5fcc4c26cc 3fdf630891ee8d10 bf8a53050d35ba00 3fbcf79acdbcda20 3fdd7d09b1fd1620 bfffb3e5e4abef14 3ffe8f0383242f3c bff24ccf91896638 3fe8429ea3236790 bff768a1be028308 bffa8cdda2e92ed0 bfd04cdf86b19060 bfe38e60d70a8dfc bfed3fcc11e31db8 3fe6270df342dac0 3fd0050a43a10ae8 bfd2283394c5b758 bfef8195de69bf04 bfeaef0ada0b5024 bffb9c4fe8dea062 3fe88904aa94fe38 bffaf00e65fe1088 3ffa7392bebeb326 3fd9b0d84103d1f0 3ff8a95e94768d28 bfff5bd4480e6390 3fc137629244a090 3ff402a2876b6f16 3feb37f20b41fb08 bffe9db0f35f5054 3ff4488eb1dfd0fa 3ff0b062e0534b5e bfe33a4d302ff670 bfea3db931801518 3fe5dae8fa822cc4 bfb21883f1a6f720 3ff32e8252c7451a bfed608be35430c0 3fe3d7d5504899e8 3ffd4e3155ef47f6 3fff601e658210e0 bff10eda3300f59c bff1dcdf9ab561c0 bfed8bd2134503fc bfd62e26add25420 bfe45eee3e548ac4 bffc7546a917c004 bff56a3906859992 3fec2dc1cdbe00fc 3fc3ce04dd14d970 3fedd413455c0ad4 3ffa70451ea57a14 bff34a6a92522fac 3ffe02112ba91458 bfe2027ad4972d4c bffe8da4c9b4c088 bfe3bad1de6520a0 3ff62c5eb525a6fc bfbe4b78a1a04c60 bfed9430b349487c 3ffa16fad6d39e36 bfe165cfa8063140 bfe6109cbb734bc8 bff66dc093b1e7ec 3fe1e1ef07ccc928 3fdf05a854863390 bfe678979ca8a830 bfa404fcba04bf00 3ff5c8f81d3496b6 bfc09d2cf76fade0 bfe4d8ca4583db90 3fbeccc6c5a1ac20 bfec27a29c5c5094 bfef301bb1557c54 3fe9eb23d73b2cbc 3fdcaeb92f1d9430 bffefc6c251babf0 3ff33dfba32a2fca bff5d70410893b48 3fe287e5d7ef38ac 3ffa35eb69ae93d4 bfe0b8f5a440c2fc 3f9a546c6a0b7a00 3ff7cb9e7edfaef2 bfe47f990bffa54c bfc97febc0cdbcc0 3fee8e86e998a950 bff2aea57a8b08b0 bfedfe40111e8b08 3fc039f4ec8467b0 3ffa1215c341c2d2 bfb296e3d63d0360 3fed9731a7c11140 bff0b576ab6de85a bfcefb6783f9d2b0 bffd0c483fa74f18 bfe4a9a2282d1f40 3fd96bd48de97f90 bffdf8d1f159efa2 bfe02cf083c6379c bff3a7cd2c75cb1a 3ffe61e59e8dd07e bffa518f0d46246a bff993980e38ab84 3ff4f8672a9657c2 bfe6fb0e93670320 bfc6dc3a0b8b48e0 bfff86d7f11d7de0 3ffcb040677ee9d0 bfeec350163fd998 bff446942ad486e8 bfcea920a64ba690 3ff5cae9837f8b1c 3fbb5dc25dd78dc0 3ff60741f8b317f4 bfdf7e3115c8d450 3ffead9de5b65184 3ff1a25b4e935fe0 3ff74ad081e38b82 bff1b2a861b04874 bfe1717149e8c638 3fe81aadb7af9c80 3ff9f1fac1efc20e 3ff8c9287f27e464 3fd53062d9de6df0 bfea41ba153ef9c8 3ff8fb522c8b8c32 3fda8989fc3ef4f8 bff1c6e04ddb52d2 bfb4e369087fa3c0 3ffb601a1379e1a4 3ffc3274cef51ae0 3ffa6f154c127ebc 3fab95da200e7fc0 3ff9a00ae7c6f25e bf9ca10d0f70f900 bff69fb2d605f200 bff0694e7ed54862 3ff87763b0577902 3ff3044f8cce2462 3ff80d1f155d0faa 3ff79c308071295e bfdb6ea4d78d1708 3ff95102ee96b97a bff6836cea7550b8 bff2f7f32767662e bfedfba44674dfec 3fd026b354756de0 bff681de1e9bc1b2 3fde404ce4e776b0 bffea139d3ad2a8c bfe91eb47f791380 3ff13b219cb7b744 bffed92917fa48d0 bfd8718034a6d478 bf9400bdd77ae680 3fc06ef29aad0310 bfb74529fdfe8920 bfe8fa27a729d310 3ffa3369599a43cc 3fc4a261469311d0 3ffa8ae3003dab2a bfeb18c7594b91f8 bfd4a97ef18c7600 bff8f9078323efc6 bfde6918b23dca60 3fe65911e5f9baac bff9573a5f448962 bfd763e2380358e8 3ff1a4fc3a234448 3fc959e413c6d4a0 3fff36363fb20016 bfea5af673b0f688 bffce0c361875216 bffd3d1a8ce8c9fa bfe3ee7afd3366d0 bff0dcf0c001d274 bffb9789b01e36ca bfa17310e3dd2e80 3ff71e8a9f67146e bff8733924724d7c 3fe2e47cd0249d44 3ffca8d073366628 3fb4df1babde9860 3fe3b44d546000cc 3ff17a5d1da9517c bff3ec5f3dc69d96 3fb82494c55b2780 bfe176dd16b5f158 bffa5786adf18a64 bfa57cdfaa79fe80 3fffd206ca31f312 bff3ee77259eb406 3ffca47fa73648d2 3fdf59523c4e7a10 3fd0c35091a42230 bff6bbdc3f74ad04 bfe7d4379967fa34 bffeea1fa6ff48c6 3fe85492593d7558 bff24bdb8cc2213a bffcc6965297afe0 bff41b4110cca96e 3fed4b5c36ab34b0 3ff5f33c516de098 3fe070dbf99820e4 3ff038df9b83234c 3fe4ef49c348e2c4 3ff50de33ede6278 bff8365ebbb0a380 bfc0eb17b7df3f00 bff8b2aa15be6c7c bff56c6d5413106e 3fbbd343ededef40 bfc639a2a1d85180 3fe06c87561a0eb8 3ffcc66c263f70a6 3ff42420ee9c5582 3ff0f9415009c092 3ff4c06df1fca896 3fca5aa63582b740 3fecf129c800e394 bfb0d8141315eac0 3ffdbe62947e6044 3ff2cbef84b13c36 bfe287142d4554f0 bfcf0672009b9b80 3ff5d7b55ebc36ec 3fc1c30e73ba5150 3fe1743ad6b07e98 3ff89e21bd15eb5e bfe3f7b632edc33c bfe84896d1fa5e50 bff92e97d85a0b9e bfff3305e87ff9b4 bff8cf8cb622438a bfd4263d97abb3c0 bfc28c68c8e32b60 bff1efd361699468 3ffd2ac8c6970546 3ff738ca8a065984 3ff2c969ff88d476 3ffaad27f27bd2a6 bff186be72a1bc90 bfbb0ffc2cf59b00 3fe00731ec879b04 bfedd1bc103a3634 3fb4dfc3c8ff1a00 bff87dc8971b36c0 3ff588734c4584ae 3ff2360c73d8a3ac 3fff5ff6b7410e28 bfff9b28507c031a bffdf4848f9c96ba 3feb8a75f5d466d4 bff12eeb98fb98f0 3fe9e43962ebc028 bff8b3d356dafcf6 3fcd52004dd709a0 bfe96299499a13b0 3fdd753bd6328518 bffa6640869ccb82 bfff8988aa47e528 bff3bef8228590ce 3ff24db0f6d41b96 bfe3cc0971fc7ce4 3fe8056755f3bfc8 bff282340ec3ce52 3ffb2a9f8dc431b0 bff607dbb8a45da2 3ff8e47772492aa0 3fdd3d1421f86ff0 3ff9d0456902b276 3ff29fd707c93008 bff81023cad9e630 3fdbb9b5a56014f8 3ff78a22b5223374 3fe58b0838e105d0 bfd6d166a20854d8 3fe6b38e1d39d3bc 3ff491df3f172e9c bfe81a392165e950 bfa4e1214afe3f80 3fd61c23b103dce0 3fea4087e23bcb40 bff3466c8744e8c6 bfefe22a13e7bb18 bff9767f168f3740 bfead1dfc187d9e8 3fe2d7fd890a7944 bfd700e05652db08 bffe4502e79277a0 bff7be2a95298e6a bffa4578c93cddc2 3ff676074b5c30c0 3fc7ff110754df50 3ffecf1157afc69c bfd6ecef0f4eb2f8 bfd9bb63eb3d4bc8 3fd7de016f748548 bfffb55929f54404 bfe26d8b34c5ca08 3ff10ddf27af15fc 3fed0cc4946c88ac bfc8dbe3e6255190 3fda675567a06728 bff545e9c6dcf4c0 3ff4692004ff768a bff6985b1b7635c2 bff3f3ee918b8196 3ff4b301470f5db6 bff12ff87b0e7836 3ffee02aa3bac112 bff1733c408ba988 bfe004d53f47e13c bff6844c0f3bd3be bffa3de72939cda0 bfbb03d8a40607e0 3fe4bd08b843728c bfef9edde491a484 3ff063cdf434aa28 bfc6543f6260ba70 bff25e9e2299eaf8 bfe2efda10a04d78 3ffe17c99c6a5da4 bff33322cc3b5c22 3fe9325250da851c bffe3e4df53ced0a bfeae5f89b434958 3ff31c6177766470 3ff68ee5819b0122 bff578a92468d42c bffa5d68791ed01c bff686dc7cfcec80 3ff8fbd92172e12c bfc84bba1f872090 3fe1b115ef787e14 bfc84b5bb8bfc560 bffc5df8ca1de35e 3fd7c1c7242270d0 bffbecbc71adc1b6 3ff815b0339e3cdc bff387ba023a80e4 bfc43a0985fee6d0 3ff7d70f815b7264 bfdf11dc2c3cee08 3fe3fbb6e6532de4 3fd8cd7c7c5e9ea8 3fe686fad327b374 3fddf4c95ad4efb0 bff2518aa4abb4da 3ff3d16b8581d2da bfe5c7cc83ef1c8c bfed9fb3ccb48c04 bff43dbb1a5ce3d8 3ff7155f2be9a992 3fe1cfc1ec1dc134 bff92c10fbcc02bc 3fff26bd79a3b23c bfe186927f68a0a0 3ffbbbf154daca10 3fef364d6b24c3ac 3fd190a6e081b340 bffc796f6e5e9cc6 bff5150b5071463c bff9f8943775e6b4 3ffd57408e538e9e 3fab6da43b512580 3ff12b6b8305a940 bfb1d512b7d65fc0 3ffb9a69bce480e6 3fe41409395699b8 bfe11d05d7d2f628 3ffff23099d1da12 bff848300e40bd42 3fe73985d3d3be00 bffa979f97b13a70 bfefd1587f5749f0 3ff00e7d0c707954 3febc326fbe4a6e0 3ff115886d3da2c2 3fce40c76b3d2e20 3feec80af2bb10a0 bff3b54c83725fb8 3ff164ce944df986 bfc8430dd6d05ad0 bfd48d85d7449de0 3ffb97c79bc78436 3fd7e8c0c653f998 3fd3cf5c2305df88 bfdd1003489f60f8 bfe8311263de9164 3ff1ec0508d17c2a 3ffbdc4fbac72f2e bfec999e30a2153c 3ff9729b4fd85a74 3ffd9e5f491c0984 3ff53b2f5f893c7c 3ffd17df10682c02 bfe1e469763a8120 bfd7ec2d38876aa0 bfc3867baaf733d0 bfe91c42a19436cc 3fe5d0fc6ef00880 bfd642c045c3e1e8 3ff20c5b01b0ac4e 3ffc4df450a8a6dc bfd8aee408e171b0 bfefd6a286d34b98 3feae8144b30c260 3fdb33cf3bfb3510 3fed801c31e95804 bff756fbd2e8c832 bfe57bad3a8f98ac bfd127a003c29328 bfe9dcdfa7f91a78 3fca299d0fe9ac90 3ff2d8a6955c85ba 3ff6557dbd831e58 3fef9722929ce8a0 3fa3ea4f998e6180 bfe8b54164f02a28 bfe3df89f26e8894 3ff01ee537eadb3a bfd7383bd31b5848 bfdd90f3049aed40 3fd2962b00045f58 3ffb1e05d68931de bfd9d84fcf2ed2f8 3fe237a37cf48ba4 bfdd577666513158 bff4ddcc263cb496 bff07a00b2b1bb12 bfd8a94a9a024480 3fc0a4d1480d3400 3ff4e47f70f3475a bfea6f60971038d4 3fe0ea9eeceeca60 bfe31ec711c75ed8 bfd7560b0f2874c8 bfefeb4377a19cc0 3fec8241db06fa0c 3ff97034f8cb181c 3ffa9fd49eef7688 bff725ee5c60ba60 bfffbb7eaae38c4a 3ff4f9ac69796c68 bffeefb819e75be6 bffc855a40e2c962 bfebb6e6fe5270dc 3fe9002cff5cc994 3ffc50dd6f3c10a4 bfcbca4dff92c090 bff81bc8e599659c 3fe0cbe492c03270 bfcf7b6b01a91860 bff346152b5c8f80 bff0a2066be80346 3ff02c8c3e18e088 3ff91f18f9d0688c 3ff1d8fdf19799fa 3ff2c73933dce704 bff7c0a2cf04acd0 3fe772f98dc7d340 3f90c74213c42480 bffa3b41fff0fa18 bfc95ea23af8b9a0 3fe6cd7c8579dd54 3fe2e9b16c9fc480 3fbcd6ee163d9c00 3ff0a7dd4ca27826 bfff7bf340aa8560 3fab81d436221f00 3fba49ab92e25560 3fd28ad5f489b038 3fecb56f759007ac bff3e5cd15f405ee 3ff8e8df26de5116 bfc8b6aa3a5ff600 bff96aa7bff8735e bfe6f586799ac374 bfe87a47f77f6930 bff1d7cc564a82ae bff603490b2a6e04 bffd6351767051d6 bff8f2553228ddf0 3ff134c0248a5bbc bfff0122fa727d1c 3fe655ab95ec5adc bfaf57da91ee8180 bff0c835e8a691ca 3fedb395910d672c 3fec9b1cd41a1d98 bff887a59667e68c bf9fc067cea7ee80 3ff47821711c973c bff6c7201c710710 3ffbd1bc8768919e 3ff4e3750afba060 3ff243b637fc0c34 3fd207df0c2a7a20 3ff0815e6bb4cb24 bfff40c949691370 bfe09f3d9cb33a98 bfc4d68ce9754f50 bfe4f8ef201cb278 bff714e038301a94 3ff2061153355b68 3fef2b1b13efe5c8 bfe8025fa51546d4 3ff0c8439ae679f4 3fe2e153333541a0 bfcc3278527a9690 3ffa512624870bae bfeea949d0a4046c bfed1c93f8c9ec04 bf98e7fca946db80 bfe6374e0856f874 3fd6ffb6e873d758 bffcd80f656c5a92 3fc719281dc39290 3fe4784f2dd74d8c bffe388dd9b01c64 bfe18d6dc71233d8 3fe25b6cc99173d8 3fc603717d187630 bfe77bb4f0d21310 3ff071de1d1d0b7a bfeefa9b9a5b0a10 bfff968c4a0f39e0 bfed05d7446f20d4 bfe45d4a3b629804 bfd794abb26aa3a8 bff19bff2c703aca bfff5ed58a8e6f46 3ff0c7007acc177c bff3578fd64a9114 bff7d81ccc4ef5d0 3ff0d552895e7596 bfdcbb069264abb8 bffdc1de1ed9522e 3ff54566d623c6f0 3ff5101c13eb7b90 3ff0ad2433a4dc46 3ff1f081cc56ef80 bff8ea9aab93a07c bfffa861a6affdc8 bfc8cbf194559e00 3ff236358039b6d2 bfe927690fdd5948 3fd1feba63a27690 bfecc16e2464d89c bff38ba56cb72450 3fda36fac5f33318 bffe4a2b3e105644 bfb855da84ac7f20 bff7f1f2888d1064 3fdd28c8ce733b88 3fe4cfd57d99f67c 3fc0457b82713190
arg dtype str float32
out float32 - : 415f57f5
case float64/40x40-as-float64
tol 0
in x float64 40,40 : 3ffc3f426855afb6 bfc3c74992d5c6d0 bff851ed3e396872 3ff95d0e1dc7d73a bfcfe6d9e8f48f40 bfdc85fca5bad4e0 3ffbc8930efd337a 3fffc657d36148aa 3fe1560c529ecbbc 3ff52c714db4180a 3fbcb784b54b84a0 3ff68be43ba2f9fe 3f90fa82e510d680 3ff91b681dcf1102 bffefd80f6fa6dc2 bffadcb52f061230 bfb4577c6eed6fe0 3fdcf97231c81f10 bfa04945dc22c380 bff17bded001cbca 3ff44d71b58ce81c bf9de2d12a1f6a00 3feb30b90969c320 3fed136d5ab2dccc bff52e724b83bfdc bfe1c4c0c6a986cc bf825a1006109b00 bff2a1b0c0a962fc 3fead9c40a45dbb0 bff7df624ed3815e 3ff321d4e4d6f1f6 bfd95611b230e138 bff231185918db66 3fd9cb7cf960a830 bff641a5268fcf3e bfe80f58c275d028 3ffd0d4582c30fc4 3ff1977ef669fa2e 3fc88d55bc17cde0 bff281d3cdc8c950 3ffdf20424fb88cc 3fc6eaedd9596e40 bffaa2666640bf3a bffeb83daca6c9ae 3fdff0f878b022b8 3fe67c5ab43658b8 bff79926cd12efa8 bff79f2ca955d376 bfbfddbc1d9a5ae0 3fe2d558c1b88498 3ff4649bace66e58 bffc46fb744c019c bfbb801b6535f6a0 3fe67c91337f4f6c 3fdb727577deda60 bfc84dcc0d2e8980 3fe1865f507ccc7c bfe90af67b33ed5c 3fdfdaced7c68818 3ff7de26bc9ca9d4 3ffc444dcf5f3b60 3fffa110318d26c4 3ff65f5f2db79cf0 3fe8e52ec10bf824 3ff10215f8658526 3ff896a128697be0 bff86c2aaac3f990 bfe3568381843770 bffd8332df954fac bff763136f4c28a6 bff172488bdc6552 3fe7487b04105f04 3ff6a44c16109364 3fec0fb4912d4318 3fee707f2562873c bff6b3ff554e92c6 3fed06ce1d75b1a0 3fcd21a34ac9c020 bfd63f0a891318a0 bffd4ca7219f8140 bffbeb2b6623d508 bff971e27ba22c00 bffc68af223e8c04 3fe3c9d2a2559490 3fbc48ab473c8d20 3fe986c491a7dfcc 3fa1304d569c3e00 3ff8b25948192524 bff3bad2b934b50e bfff786faa2d7304 bfd591e3be4bfaf0 bffbd53b7e83f9b4 bffd1fc81cde644e 3ff3a1eee40dac80 3ff3b4514833e902 3ff8f7dec94e7e1e 3fe458e2581ce4f4 bff04c36884a5b80 3ff4c58737c0b084 3ff35343c9f2f8ae bfa94ec1229ab240 bfb1045f9d00dde0 3fd2ad917a65e4b0 3fe358817009eaf8 3fdcb9d3ef094f10 bff0a9f5d86db516 bff36ad56cdeccfa 3ff152d8838fe2c0 bff3afdb94e338b0 3fa348535658ee80 bffd55b1a0cb8812 3ff446ea4611bbd2 3fa072c676c63540 3ffe34d9a73bc582 bfec4c6dc4b6d2bc 3ff42e3a0342ccda bfffff6c1f7b6506 3ff81e06e9871b02 3fe866513228236c bfdc10c738877d30 bfc3bf704516f810 3ff631e2efcb30b2 bff4afc4fa4b0622 bff2cdd153c26c50 3fd6ac38847adb88 3fdf7632b77637c8 3fcdf2589c223fa0 3ff786d0e2dd07ca bff9b727bfdee202 3febd55f2d8f7284 3feef4eb5014e0a8 bfeeef90b33a68f8 3ffff1161fd66b50 bffaf8bfd2768422 3ff2dd9967979280 3fdfd1c423ca7878 bfd87c6cdbb15f08 bfe227bb8a2171c0 bfeeebf2b995b008 bfe541f7c8a62ca0 3fd78baac2238e98 bff9d9bb755ac23c bfe8f0be26f6d410 bffdc45204fe26b2 bfe5f19564562f64 bff3bd9828b62580 3fee407f176f38a4 3fd11a209036ce20 3fccb789775c3510 3fc2b46b5720de80 3fd2924b7c62ab00 3ffac1f8785ae686 bfe68b8022463880 bff45071430d8df6 3fd358bad1a0d7d0 bff6dd2d196c1198 bff10852f337c752 bfeccde5a438486c 3ff87d7b8f07fe64 3ffcaa9fe5c358ca 3fff8d123e83e476 3ff5a5712424d0c0 3fbfb37aa7fbfcc0 bfc1d3db321d8bc0 bfdfb6b3fdbad8f0 bfe83852c03620ec 3ffe791716a93e70 3fe4d6bf27f46904 3fe439d57932a1c4 3fd5819e15a3c5f0 3feaeaeac5616f50 3fd14a7cd628cc28 bff37db6e21493b6 3fe24c666687b588 3ff984fe3b9da0aa 3fcf1d821f5a6eb0 3ffe5a94ec739c7e bfbf464252514260 bfd2cb6472987a90 3fe13e42c10575c8 3fffc51803d9d52c 3fd1bbddaef06bb0 bff335eabafa1686 3ff6fd2059858936 bfb896095f929a80 3fe2b15252620adc bfdeef0520677b00 bff19565afe1f860 3ff501740bf7c00c bff4508101888468 3fdad7e16f7b17b0 3ff526b88fc4bc2c 3ffac257d198ef14 bfe10419e90a7478 3fec321dbf49e8fc 3feed6be216cfbe0 bffb1deccc928358 bfe418dc15da547c 3f99e6fe9cbd5b80 bff1116be93b0c34 3fdf9a32af2925d0 3fc6a5a3d5158ad0 3ff446df18714846 bfe5d5f4cc63ce64 bffbbff4c8f32e7c 3ff13fbe39b69a2a 3febef0a2832dff0 bfb63c88b41d3260 bffc343ca671c84a 3fcdfce90ab75c00 3ff15fec8894551a 3fd676541d526520 bfc6325e8dcb5670 3fe6500bce66b8d8 3febdff85a307c84 bfc25c7cda75ba70 bfa6fc55b41fe900 3febe27bc9e67cdc bfcf3714f1fa9340 3fa8659b7624ee80 3ff78096b6c08d00 3fe84ae39bfe3b20 3f8b956db1de3400 3feef888415b3614 3fcd1f5f7700ea70 3fd9d3aade97f5f0 bff69980bc012d58 bff208669ab9b67e 3fe1baecd92f3168 3ff4e2dddb4fef26 3fec0deff27f7090 bffdfc2895a8ea38 3fe5b64b96efb60c 3fd2eab51eb71700 bfde9d92e66358b0 3fea9592638bcd88 bffbc9cbd231c41e 3fb6b1fda5f10c20 3ff54da58ba3e6c0 3ff0b724a8c98956 bff84f92eaceb8b4 3feb5e15b01c8970 3ffda06d7c0c87f6 bfe654b813ad0b9c bfce354cebae0860 bff6e5ab40db1982 bff6d41657bd5086 bfe57972cfd5c624 bffbae82d292caca bfd0c35d733425f8 3ffb7c0a844e6cd8 3fe379ff6dc95e14 3ffd20f09b2caea0 3ff836efd5a8520e bff3ce6cae4ace9c bff619e014edc402 bff3fe0af2202258 bffb640505aa788c bff3e2c6760e6192 3ffff501ed07dfb4 3ffa6760f6ec17ec 3fffa03ca4548f48 3fe51c608e5ef634 bff4fcf9a4af3368 bff2980e817dad8c bff58f52ae6d744e 3fe4ce0604b6233c 3fe5312e83d470bc bfc675ad75ab3220 bffd6e900c9864a8 3fe458953156340c bfebbb8d2bacacfc 3fee0bdba4442560 bff7732708f33264 3ff9f01222a9ce2a 3ffdbfe4972e79a8 bff21c8c9e3405cc 3ffb64165047bc76 3ffc6774dd82b90e bfe72e66e0cc8d70 3fe7b01ba709c19c bff6944acd4f30ec bff7fd15f44d4dd4 bff052f04a2b8bb8 bfe6d113abcf24dc 3ff71e263f178596 3ff29220f6b94bde 3ff2d6b5b2ee6d96 bff28f2b494dcd44 3fddf15939a1f228 3fe8af42407199cc bfff1d112c68c8c8 3fffa6ae90d2aee4 3ff38a73c49d6540 3fca6b77aae4bb60 3ff2b9eb6432074a 3fdc47a698b45d10 bfd2e1484266baa0 bfe485ace38b3548 bfe215d23d9b78b8 3fd621e9d5a2c108 bffa70604884301a 3ff3a9831f21952a bff8ccbfdd58ae94 3ff64790c74335de bfcad43de1808aa0 3ffbcbaac05da3b6 bffa73f766eb8d48 3ffc8da1a249f4c8 bff5f8ef36632ebe 3fea3c689513da78 3ff88637574a9bf0 bff9f3e86dd9dce0 bff4cfabab48fe2c 3fe7bee49f576528 bff618fc77bca4b6 3fe9a5e49fb8c858 3feede73c42685a0 bfcdae2d3d1edc20 3ff264725280360c 3ff0c049d848a1e8 bff751c6ee3cefb8 bfefac1a699fe7b0 3ff481b8f9ae4412 bff360f3cec8f714 bff9b6062c75e250 bff324cd4ae2122c bff6b7c47cf18e10 3ff7eb208d237e7a 3fc16992cebbbf60 bffc6b57d1447442 bff6c5bd65488bd8 3fe6b5c4d7df9e78 bff3219377a1e474 3ff62f44c4578a70 bfc1ff12cc42d610 bffc4108506514ac bff1b167b83d9fc2 bffde3d73aa72570 bffa60a934c48b68 bfbcfd393220a3a0 3fe995223374cb40 3ffe753a39f060f0 3fd25c09967d9680 3ff6ae54077eb1ea 3fdd3865ed278458 3feccdfa9c7684e4 bface3030bd04800 bfee7f729668124c 3fe4085f5f935fac bff89fe5e38b130c 3ff835f378c4ef72 3ffbb3de2e0b10a0 3ff0cc034dfdd62a 3fe9a33f00867540 bfeafd77575d47a4 bff060ec3335f8ea 3ff90c09a7567f26 3ffc82734c318c8e 3fd10729df2f63c0 bff33483befbf3ea 3fc55c232c4ab170 bfd5019ad6110798 3ffff11ef0e86260 bfe0206348cb9118 3ffbd7364456b4c4 3ff98d2092b7240c 3fecbcaba6c640d4 3ffcc954cedd8be2 3ff2a8991d7499f4 3fe73487dc2bcc4c bff3945315249878 bffb25aac0413dca 3ff3bd9aad2e9eea bffb55dc7553d340 bffc37384869e7b4 3fe51a410438a558 3ff7805d3ad495ba 3fda54831c6f4138 3ff4f3c3a746edf8 bff904de6fef0d84 3ff8fb17d15d27bc 3fed45c8546c95e8 3fd204a1239a9328 bfe3e82bdddacf00 3ffc8399b25074dc 3fa42de9b416ce80 3ff84120e5345c62 bff9f138db4f9fee bff01f13234b56ea bff4338087116af4 bffae938bb8a2aa2 bff0343d53738630 3ff9089b504563b2 bff391dbf0e87786 3fc57889ee27c7b0 bffbbc98a8883472 bff2cf6c37d70df8 3fd67dfecbcd6a68 3ff66102a7a58500 bffc3ffccec2bb3a bfecf0815f0f2918 bff604be1f5eb016 bff033b7e598529c bfec9ede022026a8 3ffd0743e3c2afac 3ff1f77dc3ed6e1c 3fe86802ba8ec94c 3fef94b5c3d89ec4 3ff14033dc3ec300 3fdb913063dee518 3fe7b7d36af31984 3ffde3068b0e91bc bfe50318f968da68 bff4bfc38eee7364 3fe411136bb2d0e8 bfee26b6962644c8 3fe23214b7ceff88 3fef6973c427fc14 bffc6d4916d5ac24 bff025bb00bafcda 3ff787a86020e292 3ff9a2721f63566a 3ff9fb1d6ee9f9bc 3ff4dcdf81924dea bfaab564a8c541c0 bfd29590fa50e3a8 bff9d396e8455cba bfee8328e7ee854c 3ff4337d3f9a545c bfe71741ce8618f4 3fef8540a537ff90 bffaf9486f8434c6 bffdd3f05997e950 bfe2b4a0556b1f2c bffaaf61e69ae24e 3fe1137d61fab564 bfff981364f2bfa4 3fd1b84c524e11e0 3ffda42248414918 bffd109c49ac7976 bff482ad5799f0a6 bffac6ff65edb5b8 bff4d670a5a318d0 3fad88a467442100 3fd50aa7d313e550 bff6c0b1625560ea 3fca8d1cecfbbf20 bff9fd6ed6fef81c 3ffe2b97e4b99948 bff701c9f727406e bfda2e3b23d699c0 bfd51fa83499e798 bfea69149e5d4128 bfc174b3d4ed18b0 bffd615f49caab84 3ff052f8d4b3d388 3ff47f8933a462b4 bff1a3121a410392 3ff48ede0c80db0c bfba01cb34c01420 3fde6684555c4ce8 bfe45ca79ed411f4 bfee614b658bb7cc bff4a2d4f681a5c8 bff05bb89981a182 3f9f1caddc14b580 bfe7d3a4a1298e00 bfee3848894526c4 3ff9043e4fd1028a 3ff31e745881f41c 3ff08a8164142a34 3ffb1373b613e464 bffad7e89c96e634 bff1ed5985c14594 3ff64bbe493ac868 3febff5f17cac9ac bfb669e1085ffb80 bff5b163e29924ae bffbc01190297c3c bfed9e2756d34074 3fd8c0d34f1b9298 3fb383ac549d52c0 3fe5b652f1dd17b0 bfb10c68e36148c0 bffea2594b3b11a8 bffe42474dbafee8 bff2f22d2b28c9e8 bfffab2c50368a62 3fe28bf5305aff8c 3ff5450c2666fcb2 bfffbe7fd5ba7092 bffe9b45f7dd0de8 3ff26200d48ca064 bffe5d26d523b204 3fe0e1baa0c440cc 3fec4e5a56b3e80c 3fcfc3e568eeb8a0 3ffa9a5256b858a4 3fdcafe5e5863b00 3fe3f31ca212e5f0 bfd5243df51412d0 bfd9ad186ca8d780 3fd1059f69687c58 3ff59dd5496e8afa 3fcc4f1637425130 3fbe2e1c1ab7a4c0 bffb8f3a9e9e032c bff9188e20db052c 3fd8a492ae8d98f8 3ff6cd4e8b5fa2f0 bfc71422ac836780 bff7d307f4599e74 bffdbad8ae77abb0 3fc5c495cbb99b80 bfc1c6d873383270 bfa70128dc6aedc0 bff344c21251ae90 bff277f1bac7bf84 bfee46178ad4b868 bfffb829f280ba5a 3fe3de9795aa81f0 bffeec85d1af54fe 3fbdf6b4093a98c0 3fe1b3ba39b82688 bfffd1ee8ea445c2 bfb1f8d9698866a0 bff49da2d599483e bff55187003a05ee bfcaac462071f9c0 bff58436c15a8676 3fb40c0fd3aa5100 3ffa04cb12b50542 3ff48f7737cf3632 bfceb75686dca5c0 3ffaa78a9313e078 bff6b240856dfce6 bff316cd936b8b96 bfe4d4b70d92b964 bff9faf1f51270ee bfb18af7aa7833c0 3ff6af6461d948aa bfe3536be31153b8 3fbdedce50b421e0 3f7d2d64877d5200 3fec869293ba16f4 bffca79700f140fc bfe65db6bfd441d8 bfe88c5957d61ad4 3feb9bb0011932b8 3fef19c06874b128 bfc5e88c308ccf60 3fd051ea918c0e10 3ffd7d49ec022d42 3fc36f07f3cde380 3ffb43744f19e02a bff2a296c7d0b9f0 bfa1e3f2d1ca7680 bfa3043be76590c0 bff222d013c37ec6 3ffb7509acc73d16 bff0bb47708cf03a 3fe693d17437fe28 3ff85332a884ed78 3ffb5f6a48ac7498 bff334b9ad07cfc6 bfd7186cfe0142e8 bfe89d649c0528e4 bff8a0b4b4d26e68 bfffb8389e9bdd7c bffa0856abe331b6 3feab742730a3050 bfe4b78d9df2940c 3feaae7004124934 3fe3a9bf97fab5c8 bff480c769978550 bfde97375d296c98 bffa59c25fec5536 bfc0abbd441c5e80 3ffb87a4577c5390 bff8fcd68add5800 3fd0dbaa9bd2db00 bff5e253a8b791fe bff2d1132523df9e 3ff5f6bf0cc3b912 3ff317fb3fe54478 bffee815f9ad50d4 3fbd3e70613f57e0 3fec881b48e7821c 3fd7230621921ee0 3ff29a19135fb782 bffa90bb9fee8bfc bffbf3070316f498 bfe6cc77e98166b8 3ff47c0f0104b5ce bff7c9e5c2aa3fb0 bfd4814b6b758af0 bfc46b94eb373280 3ffe890b0eb78862 3fe0d0431ecec3e4 3ff5e2392622b942 bff29cb0ad162740 3ff916b8bb1c1cfc 3fbc2fa1f7096aa0 bfbfd97456b2e300 3ff83e912e98f9a6 bff4f461112d1bd8 3ff2fad8e76387f2 bffa5b1393eb4f66 3ff50efaa81182ba 3fe7be0c374d2434 3fe103322785aba8 3ff5a0ef1ee5a260 bff096a8165fe44e 3ff72004ca0e6114 bfeafc3c042f741c 3ffe676641fe56b8 bfe98854ec192ce0 3ff2a62b606680ac bff5c6f261babf34 3fec252b97683440 bfe4b14a20ca6844 3fef80e6fc8f4a08 3ff2d01fdf8f6ee2 3fe1e91d3d0c0870 3fc48fd3d9d30e40 3ff051a092d9a176 3fd2a14b44307dc8 bfe9172ea22b4ec0 3f5533b77e7b2800 3ff2db07ef621a82 bffe894b9137865e bfff58ecb2baed76 bffec9012f40c176 bff2739cac6f8eb2 3ff3eb3352498faa 3ffc3dcf2454ef7a bff1600013c441b0 3f6cd97199f95000 3fcc928887e44ba0 3ff0beccc8cdcbe6 bfff0e3e417490f6 3ff551b07d1a3742 bfe61640fc034370 bff07fc66f0218e6 3ff0ce5db94a2e34 bfcd263887e0e700 bfec2b34b101ed24 bfe4ec92102fc67c 3fbaee2c6d19fbe0 3fecd61626dac7d0 bff5804331dc7ace bfd743eff94bc420 3ff98473035d87c6 3fecf3148ef95ce4 bfd627a71fc91160 3ffe7f39ee7c9a60 bff3ac15512b19a2 bfebcb8a9c2ddefc 3ff7b54945679976 3ffe57090d7670fe 3fff1e4dee3d5e66 3fe5f371276d1df8 3feb1e1bcd616ab8 bffdc686792ecff2 3ff40714674ce0c8 3ffc07441d7cd728 bfe2c2894b95e47c 3ff4b6b1a95b5c5e bff9958cecdedfd4 bfb6b04cc1e3b440 3ffee4b92a0a5fce 3fe727a15e4202bc bffc2f86b4f5742c 3fd01e9800be1cc8 3fe035a551d4a398 bfa41adc7f5c6e00 3ffdb5cea297daf8 3fd34721c8787f28 bff234b6359372f8 bfe03fbdbe51412c 3ffd2b9c497edb5e bfd7a559ba143848 bfc5937db65488d0 3fd56abc49e00478 3fd72503191bd4c0 bff7f73cdb476fe2 3ffec6eeee8ce71a 3ff71e3eb5e561f8 bffbdf24ea197620 3fe3ab193d436b28 bffe24402a079c24 3fdb02d5fb21c678 3ff34e9d3b99e5a6 bfdf9528fdb4b1d0 bffc495037cb0578 bfff2c9e277c4ac4 3ff96dbe88fa2caa bff555f30c75ff26 3fe2d1733e03accc 3fcfea96bf34e240 3fdebe9351e64700 3fffa3eaaa7645c6 bffe701da60c63c2 bfd718b4bf80a4b0 3ff58b24c006e4c4 3feb73b80b9e2f84 bfe4bf090fd74ae8 3ff63c0cb3d3c3f4 bfcea1f6bdb33c00 3ff4a3cbb441d164 3ff2d14cb0e5bb9a bfe2981040711d88 3fe3730f127bbb20 3ff7ca7894813756 bfd6338856e1a5e0 3ff2491775394bea bfd098b2d7e29190 bfe01970e49a11f0 3ff05b9e9d6f1f42 3ff009b18fb021f0 3fe59da53cf7609c bfed0975748dc8e4 3fe77674bd854b28 3fdf1ecb1ba0c750 bffd9cfd5461ee32 3fe66bfa2f3435fc bff51bc0dffe4b3c 3fe6871b4c56099c 3ffe2ecc12d44942 3fd9f293692e0668 bffe960dfa0099ce bffd35817c13db14 3ff30f264094e128 bfb9ac0d0b65c420 3ff158f8dfb404d4 3fe8648bbd4991bc 3fe0757ef2f60e60 3fff4aad1431d93e bfbc660fab67dc60 bff1edda632fb494 3ffbe4bc8e9d2620 bfd7a3b49f56b360 bfda21b787b66160 3ff3974ca131b8d0 bff29189c917dd44 3ffe94f2a0eb33fc 3ff6a1ef79d6f79e 3ff6c9bba82c7912 3ff07220f2ff77f4 bff5d50a60e85cf0 bfe78996d7966a68 bfcf270199b9a7b0 bfdbfad7310552e0 3fc1df690a36bce0 3fe87fcfc579b664 bffa0e4da47d31ea bfdbc1865c9abfb8 bfce61408f9058d0 bfec35c75fba5d94 bfff404a58b3fe78 3fb405c2d12c2740 bff039eb4be5deb2 bfcdd76fc60e6eb0 3ff9d85e26da8964 bffcfdc2f07f5a24 bfe80092c3ee9ba8 bff1dae74de494ae 3fc196588f162610 bff6398f87fbe572 3ff2722e7ec7c0f4 bffcc744aa48d35c 3fe9f87b936733bc 3fa9cad45785cdc0 3fc95d109ff174e0 3ff710a7a8592708 bfedf931f2944a50 3ff132a80ab23860 3fe098c3d4aeffbc bfdc1211592d36c0 3ff0bc6be7f01d6e bff7eabb53adf892 bfd4c5931a809208 3feebfc0fbd7d57c 3fef5186136e5d68 3fdef4b30bf7e910 bfead324d238e350 3ffe633bd31984e4 3ff0fbb37b619fec bfd160f65e4b74f0 3feda1a49112f98c bfe5d72d522eed10 bfa90077df1d2b00 bff18184bcdfdf62 3fce5614cbad6f40 bfe38ce926c9b824 3ff35dd616883b2c 3fd7c562594eead8 3fffa4eba55b425c bfff44204de82d24 3ff7c5cfc12f7688 3ff193a1dc6ebdc8 3ff57d5ee475029e 3ffef3abed7fd608 bfe4313468b97bc8 3ff8bd122cfae6ba bfd4c1b8cf261170 3fda3cd13a97acc8 3ff76e36a2e66e36 3ff3f94ccff4dc0a 3ff78d944709805c 3fecb4082f8e2260 bfe2d84ee7feef08 bffd2f2ad38a91d4 3fedfb14306c5f10 3ff81dfdc58696ae 3ff93ab82319c482 bfff2f9eb438c3f2 3ff02a1f664f9488 bfe0bb84ea786148 3fded2f5a853d6e8 bfe0cb187ac6ca04 bffad6632fb52404 3fea6245ddb3df94 bfbb17d68b25f600 3fe9a8fd01a6cebc bff45310cf3d4562 3fe0e793b38b5800 bfd7ef72c466f308 3ff5015df858cb92 bffce654b98c62c0 bfe4a26b87b37438 bff4ed3195a95190 bffdfe288c3d4578 3ff9ed5e9ec84ba6 3fed0c7563a23594 bff767ef0fe9fa3e 3ff47caadb236dfa 3fd4101dd0148270 3ffd95ce6d837410 3ff665b4c875c802 bfe5b9c6a0dac49c bff712712d275c54 bfdedfcde3701da0 3fe47eec27ada120 bff3e425b24d7980 3ff6f5c4492eb5b2 bfef34d0ea7ee8d4 bff222bd78f3b13a 3fcc2b51e154d850 bff1e389d4e0080e bfed5a2020af72b8 3fd610e6e00b4120 3ff034ef5dfb6604 bfd7a9452b839068 bff1e61e4db4649a bfe5922e814729c8 3feaf688f45f0ed0 bfce7de2df365f40 3fed37a1b7e14a88 3ffc4fa42755db10 3fff88b602f05ce0 bff2924f10d3f55e 3ff0b407fb96a112 bff4e607a2d61468 bff898d461be41f4 3fe84d9a780e4d90 bff161bed43d4f58 bff14cf867cb34c0 bff0656edd82567a 3fe98e2369132d18 bfe83ef1956f0c8c 3ffee6e52b679b8e 3ff790a065279abe 3ffc1743a4d92e32 3fef73026ec5962c bfffe76b1b00821c bfddd16264911e30 bff2199577044f10 bffd7d050ab1b302 3fe88e3aac0e8a38 bfcffda132321d50 bfe410740efda2e8 bfafb2a210cc9e40 3fffcbcc21cbbebc 3fcb2ac68f3e51e0 3fea9bf1d067ab24 3ff077c3df02f63c bff54d92b94a753c 3fe9341bbdce07c4 bffa066c9d1b1f6a bfc8aabc91a21000 bff82d8c7897c7c8 bffdcbd42adef230 3ff429dcc3fdd750 3fcc7e695f525670 bff1ebcbad15b006 bffc6ef455deeaf0 3fc4c10e9006fea0 bfff352fb59ae3a8 3feccd0f405f4184 bfffce3d28082932 bff04ae5f9f885e0 bff318853e97b64c 3fff4cb0e228aff6 3ffa935310716f8c bfb15716bf66e4e0 bffad1066b4a3210 bfde3000545b2548 3ffa0679af0a629a 3fe1cd2010123248 bfff7ab97abeeb90 bff2cf91c35cd98a 3ff17c222b5316ba 3faa2c9c620c2700 bffe0977c622e2ca 3ffec59c14aa2c74 3ff17d56ea63bd22 3fc9a170fbf367e0 bfa9cf942faeb840 bffdd4041378857a 3ffe36449501bda8 bfd78d07b51f7f88 3fe9560c1f3231a0 bffc861beb5ffd68 bff546352025a51a 3ff8b1cd91f119d6 3fea06e7de759b54 3ff1fced3cca16d8 bfff4e3640d979e2 bff9c528cdde3b22 3fe14667d375f344 bffbb8e64767ab8c 3ff07402c0c9314e bfde4f2589907208 3fe1245b67c71b40 bfe1d854320aad34 bfd45006c0430b30 3fca7a7089f93950 3ffb77b720964f58 3ffe791d916171a0 bfd8bc0ee7bb9c80 bfca0d4c42c60b60 bfdbe0167527fe48 3ff58bc5b16d5934 3ff95f24c948f76a bff41aa7ef3f7010 bff65343dcc23fcc bff32cc997a3ad66 bffc7f418dca6c06 bfdd19c78328b3c8 3ff2fcdf3d609834 bffe3916550a8dfa bff140f46298333c 3fea2ccb890501b8 3ff33d64c313ded2 bff77bc5a0a6a58c 3ff5d20732e6f9b6 3ffd8e38e018c872 3ff4bc18b8856420 3fea590201c55b00 bffc43c82c90c778 3fbd0b9dc06fb960 3ff9772fef8fb1b0 3ff815cb88e8d89c 3fe017a6b4af45f0 3ff673621720dd88 3ff399cfb94794b6 bfdc377c4b1c5608 bffbbb21f92c2f3e 3ff56182f32bcb80 bff172bcf0828992 3fef8b29f3df21f8 bff67775826500a0 bff533a512de80ea 3ff31f08d4137620 3ffa96c7622d7260 3ff7e46c6099b22a 3fffccceda03bcc0 bfd80041422cee30 bff9f55662d3e8a8 bfe36260a7efb07c 3ff59532731c7fd4 3fe680267312a6bc 3ffe03b7bb056142 bfebb8b8481d8358 3fb1ad42094f95a0 3ff45faf63bc21fa bffa5bf1d47d3140 3fe9cf4843a14ba4 bfb2a0fdcab86420 bfecf1f70f30dbbc 3ff8e72066eac96a 3fc8d5f4e4a5cde0 bfc9dd6ef45b4860 3ff975be79562808 3fefd2f5262fb2f8 3ff7fa02e5e6d536 3ff02e039f39b8b2 bff77e6752e51958 bff877d1e90f53d2 bfe9ca7b91df8c90 bfe8e843e2f315e4 bff8e22020db2dd6 3fbec99e46020260 3fc525726261f360 bfcda6f25ff10a30 bff7983147ab4f26 bff9f9cd39c5776e 3fc0e2fbbce51dd0 bffa40dd2760712c bfebcd6226b12c6c 3ff6027590e5880a bfe97afcb270586c bfe6067f1a3b11c0 3feeb2888e7278e8 bfeb8f72a01ff85c bfe50835aaf48f54 3fda0583c5152890 3fff7c4b3cdf31e0 3fc993a1de45d430 3fdee12c87339518 3fc90987a77a9680 3ff010436e4768f2 3ff73e94d9c4db56 3ff2894efbf26806 3ff4fd601bc511aa 3ffb2ffcc057af30 3fc4d69d6aa16710 3ff9cc9123ccf406 3fdcf5e7e49309c8 3ff1a93dc981d72e 3fdc683ff47dd0f0 3ff4a9abb5882bf8 3fe13f959f0e6408 bfe95909aa64bbc4 bffeb3a49f610078 3fe98dbcbcff5e6c 3ff119669b6adae8 3ffa60cd61b3ec44 3fe78b5fcc4c26cc 3fdf630891ee8d10 bf8a53050d35ba00 3fbcf79acdbcda20 3fdd7d09b1fd1620 bfffb3e5e4abef14 3ffe8f0383242f3c bff24ccf91896638 3fe8429ea3236790 bff768a1be028308 bffa8cdda2e92ed0 bfd04cdf86b19060 bfe38e60d70a8dfc bfed3fcc11e31db8 3fe6270df342dac0 3fd0050a43a10ae8 bfd2283394c5b758 bfef8195de69bf04 bfeaef0ada0b5024 bffb9c4fe8dea062 3fe88904aa94fe38 bffaf00e65fe1088 3ffa7392bebeb326 3fd9b0d84103d1f0 3ff8a95e94768d28 bfff5bd4480e6390 3fc137629244a090 3ff402a2876b6f16 3feb37f20b41fb08 bffe9db0f35f5054 3ff4488eb1dfd0fa 3ff0b062e0534b5e bfe33a4d302ff670 bfea3db931801518 3fe5dae8fa822cc4 bfb21883f1a6f720 3ff32e8252c7451a bfed608be35430c0 3fe3d7d5504899e8 3ffd4e3155ef47f6 3fff601e658210e0 bff10eda3300f59c bff1dcdf9ab561c0 bfed8bd2134503fc bfd62e26add25420 bfe45eee3e548ac4 bffc7546a917c004 bff56a3906859992 3fec2dc1cdbe00fc 3fc3ce04dd14d970 3fedd413455c0ad4 3ffa70451ea57a14 bff34a6a92522fac 3ffe02112ba91458 bfe2027ad4972d4c bffe8da4c9b4c088 bfe3bad1de6520a0 3ff62c5eb525a6fc bfbe4b78a1a04c60 bfed9430b349487c 3ffa16fad6d39e36 bfe165cfa8063140 bfe6109cbb734bc8 bff66dc093b1e7ec 3fe1e1ef07ccc928 3fdf05a854863390 bfe678979ca8a830 bfa404fcba04bf00 3ff5c8f81d3496b6 bfc09d2cf76fade0 bfe4d8ca4583db90 3fbeccc6c5a1ac20 bfec27a29c5c5094 bfef301bb1557c54 3fe9eb23d73b2cbc 3fdcaeb92f1d9430 bffefc6c251babf0 3ff33dfba32a2fca bff5d70410893b48 3fe287e5d7ef38ac 3ffa35eb69ae93d4 bfe0b8f5a440c2fc 3f9a546c6a0b7a00 3ff7cb9e7edfaef2 bfe47f990bffa54c bfc97febc0cdbcc0 3fee8e86e998a950 bff2aea57a8b08b0 bfedfe40111e8b08 3fc039f4ec8467b0 3ffa1215c341c2d2 bfb296e3d63d0360 3fed9731a7c11140 bff0b576ab6de85a bfcefb6783f9d2b0 bffd0c483fa74f18 bfe4a9a2282d1f40 3fd96bd48de97f90 bffdf8d1f159efa2 bfe02cf083c6379c bff3a7cd2c75cb1a 3ffe61e59e8dd07e bffa518f0d46246a bff993980e38ab84 3ff4f8672a9657c2 bfe6fb0e93670320 bfc6dc3a0b8b48e0 bfff86d7f11d7de0 3ffcb040677ee9d0 bfeec350163fd998 bff446942ad486e8 bfcea920a64ba690 3ff5cae9837f8b1c 3fbb5dc25dd78dc0 3ff60741f8b317f4 bfdf7e3115c8d450 3ffead9de5b65184 3ff1a25b4e935fe0 3ff74ad081e38b82 bff1b2a861b04874 bfe1717149e8c638 3fe81aadb7af9c80 3ff9f1fac1efc20e 3ff8c9287f27e464 3fd53062d9de6df0 bfea41ba153ef9c8 3ff8fb522c8b8c32 3fda8989fc3ef4f8 bff1c6e04ddb52d2 bfb4e369087fa3c0 3ffb601a1379e1a4 3ffc3274cef51ae0 3ffa6f154c127ebc 3fab95da200e7fc0 3ff9a00ae7c6f25e bf9ca10d0f70f900 bff69fb2d605f200 bff0694e7ed54862 3ff87763b0577902 3ff3044f8cce2462 3ff80d1f155d0faa 3ff79c308071295e bfdb6ea4d78d1708 3ff95102ee96b97a bff6836cea7550b8 bff2f7f32767662e bfedfba44674dfec 3fd026b354756de0 bff681de1e9bc1b2 3fde404ce4e776b0 bffea139d3ad2a8c bfe91eb47f791380 3ff13b219cb7b744 bffed92917fa48d0 bfd8718034a6d478 bf9400bdd77ae680 3fc06ef29aad0310 bfb74529fdfe8920 bfe8fa27a729d310 3ffa3369599a43cc 3fc4a261469311d0 3ffa8ae3003dab2a bfeb18c7594b91f8 bfd4a97ef18c7600 bff8f9078323efc6 bfde6918b23dca60 3fe65911e5f9baac bff9573a5f448962 bfd763e2380358e8 3ff1a4fc3a234448 3fc959e413c6d4a0 3fff36363fb20016 bfea5af673b0f688 bffce0c361875216 bffd3d1a8ce8c9fa bfe3ee7afd3366d0 bff0dcf0c001d274 bffb9789b01e36ca bfa17310e3dd2e80 3ff71e8a9f67146e bff8733924724d7c 3fe2e47cd0249d44 3ffca8d073366628 3fb4df1babde9860 3fe3b44d546000cc 3ff17a5d1da9517c bff3ec5f3dc69d96 3fb82494c55b2780 bfe176dd16b5f158 bffa5786adf18a64 bfa57cdfaa79fe80 3fffd206ca31f312 bff3ee77259eb406 3ffca47fa73648d2 3fdf59523c4e7a10 3fd0c35091a42230 bff6bbdc3f74ad04 bfe7d4379967fa34 bffeea1fa6ff48c6 3fe85492593d7558 bff24bdb8cc2213a bffcc6965297afe0 bff41b4110cca96e 3fed4b5c36ab34b0 3ff5f33c516de098 3fe070dbf99820e4 3ff038df9b83234c 3fe4ef49c348e2c4 3ff50de33ede6278 bff8365ebbb0a380 bfc0eb17b7df3f00 bff8b2aa15be6c7c bff56c6d5413106e 3fbbd343ededef40 bfc639a2a1d85180 3fe06c87561a0eb8 3ffcc66c263f70a6 3ff42420ee9c5582 3ff0f9415009c092 3ff4c06df1fca896 3fca5aa63582b740 3fecf129c800e394 bfb0d8141315eac0 3ffdbe62947e6044 3ff2cbef84b13c36 bfe287142d4554f0 bfcf0672009b9b80 3ff5d7b55ebc36ec 3fc1c30e73ba5150 3fe1743ad6b07e98 3ff89e21bd15eb5e bfe3f7b632edc33c bfe84896d1fa5e50 bff92e97d85a0b9e bfff3305e87ff9b4 bff8cf8cb622438a bfd4263d97abb3c0 bfc28c68c8e32b60 bff1efd361699468 3ffd2ac8c6970546 3ff738ca8a065984 3ff2c969ff88d476 3ffaad27f27bd2a6 bff186be72a1bc90 bfbb0ffc2cf59b00 3fe00731ec879b04 bfedd1bc103a3634 3fb4dfc3c8ff1a00 bff87dc8971b36c0 3ff588734c4584ae 3ff2360c73d8a3ac 3fff5ff6b7410e28 bfff9b28507c031a bffdf4848f9c96ba 3feb8a75f5d466d4 bff12eeb98fb98f0 3fe9e43962ebc028 bff8b3d356dafcf6 3fcd52004dd709a0 bfe96299499a13b0 3fdd753bd6328518 bffa6640869ccb82 bfff8988aa47e528 bff3bef8228590ce 3ff24db0f6d41b96 bfe3cc0971fc7ce4 3fe8056755f3bfc8 bff282340ec3ce52 3ffb2a9f8dc431b0 bff607dbb8a45da2 3ff8e47772492aa0 3fdd3d1421f86ff0 3ff9d0456902b276 3ff29fd707c93008 bff81023cad9e630 3fdbb9b5a56014f8 3ff78a22b5223374 3fe58b0838e105d0 bfd6d166a20854d8 3fe6b38e1d39d3bc 3ff491df3f172e9c bfe81a392165e950 bfa4e1214afe3f80 3fd61c23b103dce0 3fea4087e23bcb40 bff3466c8744e8c6 bfefe22a13e7bb18 bff9767f168f3740 bfead1dfc187d9e8 3fe2d7fd890a7944 bfd700e05652db08 bffe4502e79277a0 bff7be2a95298e6a bffa4578c93cddc2 3ff676074b5c30c0 3fc7ff110754df50 3ffecf1157afc69c bfd6ecef0f4eb2f8 bfd9bb63eb3d4bc8 3fd7de016f748548 bfffb55929f54404 bfe26d8b34c5ca08 3ff10ddf27af15fc 3fed0cc4946c88ac bfc8dbe3e6255190 3fda675567a06728 bff545e9c6dcf4c0 3ff4692004ff768a bff6985b1b7635c2 bff3f3ee918b8196 3ff4b301470f5db6 bff12ff87b0e7836 3ffee02aa3bac112 bff1733c408ba988 bfe004d53f47e13c bff6844c0f3bd3be bffa3de72939cda0 bfbb03d8a40607e0 3fe4bd08b843728c bfef9edde491a484 3ff063cdf434aa28 bfc6543f6260ba70 bff25e9e2299eaf8 bfe2efda10a04d78 3ffe17c99c6a5da4 bff33322cc3b5c22 3fe9325250da851c bffe3e4df53ced0a bfeae5f89b434958 3ff31c6177766470 3ff68ee5819b0122 bff578a92468d42c bffa5d68791ed01c bff686dc7cfcec80 3ff8fbd92172e12c bfc84bba1f872090 3fe1b115ef787e14 bfc84b5bb8bfc560 bffc5df8ca1de35e 3fd7c1c7242270d0 bffbecbc71adc1b6 3ff815b0339e3cdc bff387ba023a80e4 bfc43a0985fee6d0 3ff7d70f815b7264 bfdf11dc2c3cee08 3fe3fbb6e6532de4 3fd8cd7c7c5e9ea8 3fe686fad327b374 3fddf4c95ad4efb0 bff2518aa4abb4da 3ff3d16b8581d2da bfe5c7cc83ef1c8c bfed9fb3ccb48c04 bff43dbb1a5ce3d8 3ff7155f2be9a992 3fe1cfc1ec1dc134 bff92c10fbcc02bc 3fff26bd79a3b23c bfe186927f68a0a0 3ffbbbf154daca10 3fef364d6b24c3ac 3fd190a6e081b340 bffc796f6e5e9cc6 bff5150b5071463c bff9f8943775e6b4 3ffd57408e538e9e 3fab6da43b512580 3ff12b6b8305a940 bfb1d512b7d65fc0 3ffb9a69bce480e6 3fe41409395699b8 bfe11d05d7d2f628 3ffff23099d1da12 bff848300e40bd42 3fe73985d3d3be00 bffa979f97b13a70 bfefd1587f5749f0 3ff00e7d0c707954 3febc326fbe4a6e0 3ff115886d3da2c2 3fce40c76b3d2e20 3feec80af2bb10a0 bff3b54c83725fb8 3ff164ce944df986 bfc8430dd6d05ad0 bfd48d85d7449de0 3ffb97c79bc78436 3fd7e8c0c653f998 3fd3cf5c2305df88 bfdd1003489f60f8 bfe8311263de9164 3ff1ec0508d17c2a 3ffbdc4fbac72f2e bfec999e30a2153c 3ff9729b4fd85a74 3ffd9e5f491c0984 3ff53b2f5f893c7c 3ffd17df10682c02 bfe1e469763a8120 bfd7ec2d38876aa0 bfc3867baaf733d0 bfe91c42a19436cc 3fe5d0fc6ef00880 bfd642c045c3e1e8 3ff20c5b01b0ac4e 3ffc4df450a8a6dc bfd8aee408e171b0 bfefd6a286d34b98 3feae8144b30c260 3fdb33cf3bfb3510 3fed801c31e95804 bff756fbd2e8c832 bfe57bad3a8f98ac bfd127a003c29328 bfe9dcdfa7f91a78 3fca299d0fe9ac90 3ff2d8a6955c85ba 3ff6557dbd831e58 3fef9722929ce8a0 3fa3ea4f998e6180 bfe8b54164f02a28 bfe3df89f26e8894 3ff01ee537eadb3a bfd7383bd31b5848 bfdd90f3049aed40 3fd2962b00045f58 3ffb1e05d68931de bfd9d84fcf2ed2f8 3fe237a37cf48ba4 bfdd577666513158 bff4ddcc263cb496 bff07a00b2b1bb12 bfd8a94a9a024480 3fc0a4d1480d3400 3ff4e47f70f3475a bfea6f60971038d4 3fe0ea9eeceeca60 bfe31ec711c75ed8 bfd7560b0f2874c8 bfefeb4377a19cc0 3fec8241db06fa0c 3ff97034f8cb181c 3ffa9fd49eef7688 bff725ee5c60ba60 bfffbb7eaae38c4a 3ff4f9ac69796c68 bffeefb819e75be6 bffc855a40e2c962 bfebb6e6fe5270dc 3fe9002cff5cc994 3ffc50dd6f3c10a4 bfcbca4dff92c090 bff81bc8e599659c 3fe0cbe492c03270 bfcf7b6b01a91860 bff346152b5c8f80 bff0a2066be80346 3ff02c8c3e18e088 3ff91f18f9d0688c 3ff1d8fdf19799fa 3ff2c73933dce704 bff7c0a2cf04acd0 3fe772f98dc7d340 3f90c74213c42480 bffa3b41fff0fa18 bfc95ea23af8b9a0 3fe6cd7c8579dd54 3fe2e9b16c9fc480 3fbcd6ee163d9c00 3ff0a7dd4ca27826 bfff7bf340aa8560 3fab81d436221f00 3fba49ab92e25560 3fd28ad5f489b038 3fecb56f759007ac bff3e5cd15f405ee 3ff8e8df26de5116 bfc8b6aa3a5ff600 bff96aa7bff8735e bfe6f586799ac374 bfe87a47f77f6930 bff1d7cc564a82ae bff603490b2a6e04 bffd6351767051d6 bff8f2553228ddf0 3ff134c0248a5bbc bfff0122fa727d1c 3fe655ab95ec5adc bfaf57da91ee8180 bff0c835e8a691ca 3fedb395910d672c 3fec9b1cd41a1d98 bff887a59667e68c bf9fc067cea7ee80 3ff47821711c973c bff6c7201c710710 3ffbd1bc8768919e 3ff4e3750afba060 3ff243b637fc0c34 3fd207df0c2a7a20 3ff0815e6bb4cb24 bfff40c949691370 bfe09f3d9cb33a98 bfc4d68ce9754f50 bfe4f8ef201cb278 bff714e038301a94 3ff2061153355b68 3fef2b1b13efe5c8 bfe8025fa51546d4 3ff0c8439ae679f4 3fe2e153333541a0 bfcc3278527a9690 3ffa512624870bae bfeea949d0a4046c bfed1c93f8c9ec04 bf98e7fca946db80 bfe6374e0856f874 3fd6ffb6e873d758 bffcd80f656c5a92 3fc719281dc39290 3fe4784f2dd74d8c bffe388dd9b01c64 bfe18d6dc71233d8 3fe25b6cc99173d8 3fc603717d187630 bfe77bb4f0d21310 3ff071de1d1d0b7a bfeefa9b9a5b0a10 bfff968c4a0f39e0 bfed05d7446f20d4 bfe45d4a3b629804 bfd794abb26aa3a8 bff19bff2c703aca bfff5ed58a8e6f46 3ff0c7007acc177c bff3578fd64a9114 bff7d81ccc4ef5d0 3ff0d552895e7596 bfdcbb069264abb8 bffdc1de1ed9522e 3ff54566d623c6f0 3ff5101c13eb7b90 3ff0ad2433a4dc46 3ff1f081cc56ef80 bff8ea9aab93a07c bfffa861a6affdc8 bfc8cbf194559e00 3ff236358039b6d2 bfe927690fdd5948 3fd1feba63a27690 bfecc16e2464d89c bff38ba56cb72450 3fda36fac5f33318 bffe4a2b3e105644 bfb855da84ac7f20 bff7f1f2888d1064 3fdd28c8ce733b88 3fe4cfd57d99f67c 3fc0457b82713190
arg dtype str float64
out float64 - : 402beafeac73a2fc
case complex128/2x3x4/0
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg offset int 0
out complex128 2 : bfb89637b9429200 3fa51bdb3b8f8c40 3feabcaf64e611b8 bfd2ac7b9ab385f0
case complex128/2x3x4-transposed/0
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg view str transposed
arg offset int 0
out complex128 4 : bff642b58454644c bfce1c04915d4460 bffc92da98db9b04 bfe7fb61e3ac2cc8 3fee7eda10df2dd0 bfdceb2ef7d0b5b8 c0070d1a47a844f9 bfd52c427ba53068
case complex128/2x3x4/1
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg offset int 1
out complex128 2 : c000fb28b6f533b0 bfd4d79c643eccc0 3fe210895de93b58 c010685d7f155da2
case complex128/2x3x4-transposed/1
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg view str transposed
arg offset int 1
out complex128 4 : 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682
case complex128/2x3x4/-1
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg offset int -1
out complex128 2 : c006b323e7a68f36 bfff41c959061784 bff9c5664964e258 3ffa215a4d0a8fb8
case complex128/2x3x4-transposed/-1
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg view str transposed
arg offset int -1
out complex128 4 : bfe0ed06c034433c bfeb9d832e978d64 3fe139b52fe9e6ac 3ffccedd17723894 bfe6bf66a15ad074 3ff22fa177b9a02a 3ff58cafd5a65e86 c00375fe3199fc08
case complex64/2x3x4/0
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg offset int 0
out complex64 2 : 406ee980 3fa3e2fb bfeec3e1 bfbfb526
case complex64/2x3x4-transposed/0
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg view str transposed
arg offset int 0
out complex64 4 : bf05d468 3f76ffae 3c8aa880 c0087621 beadc9c8 4013b39c c0097206 40275254
case complex64/2x3x4/1
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg offset int 1
out complex64 2 : 4023da7a 3e9b6939 408dcfe2 3cd3ffc0
case complex64/2x3x4-transposed/1
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg view str transposed
arg offset int 1
out complex64 4 : bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c
case complex64/2x3x4/-1
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg offset int -1
out complex64 2 : be9e62d6 bfcf39d3 c03fb27e 3e822f08
case complex64/2x3x4-transposed/-1
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg view str transposed
arg offset int -1
out complex64 4 : c036ddc5 c01e9652 bf35d97c 3ee672b6 3fd7578a bf3a07dc 4009559f bfb8db89
"""
