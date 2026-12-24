## NumPy's values for `moveaxis`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const moveaxisCases* = """
nimarray-reference 1
numpy 2.5.5
function moveaxis
case bool/0-2
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg source int 0
arg destination int 2
out bool 3,4,2 : 0 1 1 1 1 1 1 1 1 0 1 0 0 1 1 0 0 0 0 1 1 1 0 1
case bool/0--1
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg source int 0
arg destination int -1
out bool 3,4,2 : 0 1 1 1 1 1 1 1 1 0 1 0 0 1 1 0 0 0 0 1 1 1 0 1
case bool/2-0
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg source int 2
arg destination int 0
out bool 4,2,3 : 0 1 0 1 0 0 1 1 0 1 0 1 1 0 1 1 1 1 1 1 0 1 0 1
case bool/-1-0
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg source int -1
arg destination int 0
out bool 4,2,3 : 0 1 0 1 0 0 1 1 0 1 0 1 1 0 1 1 1 1 1 1 0 1 0 1
case bool/1-1
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg source int 1
arg destination int 1
out bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
case bool/1--3
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg source int 1
arg destination int -3
out bool 3,2,4 : 0 1 1 1 1 1 1 1 1 1 0 1 0 0 1 0 0 0 1 0 0 1 1 1
case bool/(0,1)-(1,2)
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg source ints 0,1
arg destination ints 1,2
out bool 4,2,3 : 0 1 0 1 0 0 1 1 0 1 0 1 1 0 1 1 1 1 1 1 0 1 0 1
case bool/(0,1)-(-1,-2)
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg source ints 0,1
arg destination ints -1,-2
out bool 4,3,2 : 0 1 1 0 0 0 1 1 1 0 0 1 1 1 0 1 1 1 1 1 1 0 0 1
case bool/(2,0)-(0,1)
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg source ints 2,0
arg destination ints 0,1
out bool 4,2,3 : 0 1 0 1 0 0 1 1 0 1 0 1 1 0 1 1 1 1 1 1 0 1 0 1
case bool/()-()
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg source ints -
arg destination ints -
out bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
case bool/(0,1,2)-(2,1,0)
tol 0
in x bool 2,3,4 : 0 1 1 1 1 1 0 1 0 0 1 0 1 1 1 1 0 0 1 0 0 1 1 1
arg source ints 0,1,2
arg destination ints 2,1,0
out bool 4,3,2 : 0 1 1 0 0 0 1 1 1 0 0 1 1 1 0 1 1 1 1 1 1 0 0 1
case int8/0-2
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg source int 0
arg destination int 2
out int8 3,4,2 : 127 62 -128 66 79 -33 -17 58 -80 22 -56 -72 -28 7 67 13 -74 -72 40 -82 -85 -45 -83 -63
case int8/0--1
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg source int 0
arg destination int -1
out int8 3,4,2 : 127 62 -128 66 79 -33 -17 58 -80 22 -56 -72 -28 7 67 13 -74 -72 40 -82 -85 -45 -83 -63
case int8/2-0
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg source int 2
arg destination int 0
out int8 4,2,3 : 127 -80 -74 62 22 -72 -128 -56 40 66 -72 -82 79 -28 -85 -33 7 -45 -17 67 -83 58 13 -63
case int8/-1-0
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg source int -1
arg destination int 0
out int8 4,2,3 : 127 -80 -74 62 22 -72 -128 -56 40 66 -72 -82 79 -28 -85 -33 7 -45 -17 67 -83 58 13 -63
case int8/1-1
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg source int 1
arg destination int 1
out int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
case int8/1--3
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg source int 1
arg destination int -3
out int8 3,2,4 : 127 -128 79 -17 62 66 -33 58 -80 -56 -28 67 22 -72 7 13 -74 40 -85 -83 -72 -82 -45 -63
case int8/(0,1)-(1,2)
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg source ints 0,1
arg destination ints 1,2
out int8 4,2,3 : 127 -80 -74 62 22 -72 -128 -56 40 66 -72 -82 79 -28 -85 -33 7 -45 -17 67 -83 58 13 -63
case int8/(0,1)-(-1,-2)
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg source ints 0,1
arg destination ints -1,-2
out int8 4,3,2 : 127 62 -80 22 -74 -72 -128 66 -56 -72 40 -82 79 -33 -28 7 -85 -45 -17 58 67 13 -83 -63
case int8/(2,0)-(0,1)
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg source ints 2,0
arg destination ints 0,1
out int8 4,2,3 : 127 -80 -74 62 22 -72 -128 -56 40 66 -72 -82 79 -28 -85 -33 7 -45 -17 67 -83 58 13 -63
case int8/()-()
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg source ints -
arg destination ints -
out int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
case int8/(0,1,2)-(2,1,0)
tol 0
in x int8 2,3,4 : 127 -128 79 -17 -80 -56 -28 67 -74 40 -85 -83 62 66 -33 58 22 -72 7 13 -72 -82 -45 -63
arg source ints 0,1,2
arg destination ints 2,1,0
out int8 4,3,2 : 127 62 -80 22 -74 -72 -128 66 -56 -72 40 -82 79 -33 -28 7 -85 -45 -17 58 67 13 -83 -63
case int64/0-2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg source int 0
arg destination int 2
out int64 3,4,2 : 9223372036854775807 -68 -9223372036854775808 -7 -55 -77 86 -16 -81 10 38 -10 -35 -34 29 61 40 -27 -96 18 74 -13 65 68
case int64/0--1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg source int 0
arg destination int -1
out int64 3,4,2 : 9223372036854775807 -68 -9223372036854775808 -7 -55 -77 86 -16 -81 10 38 -10 -35 -34 29 61 40 -27 -96 18 74 -13 65 68
case int64/2-0
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg source int 2
arg destination int 0
out int64 4,2,3 : 9223372036854775807 -81 40 -68 10 -27 -9223372036854775808 38 -96 -7 -10 18 -55 -35 74 -77 -34 -13 86 29 65 -16 61 68
case int64/-1-0
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg source int -1
arg destination int 0
out int64 4,2,3 : 9223372036854775807 -81 40 -68 10 -27 -9223372036854775808 38 -96 -7 -10 18 -55 -35 74 -77 -34 -13 86 29 65 -16 61 68
case int64/1-1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg source int 1
arg destination int 1
out int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
case int64/1--3
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg source int 1
arg destination int -3
out int64 3,2,4 : 9223372036854775807 -9223372036854775808 -55 86 -68 -7 -77 -16 -81 38 -35 29 10 -10 -34 61 40 -96 74 65 -27 18 -13 68
case int64/(0,1)-(1,2)
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg source ints 0,1
arg destination ints 1,2
out int64 4,2,3 : 9223372036854775807 -81 40 -68 10 -27 -9223372036854775808 38 -96 -7 -10 18 -55 -35 74 -77 -34 -13 86 29 65 -16 61 68
case int64/(0,1)-(-1,-2)
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg source ints 0,1
arg destination ints -1,-2
out int64 4,3,2 : 9223372036854775807 -68 -81 10 40 -27 -9223372036854775808 -7 38 -10 -96 18 -55 -77 -35 -34 74 -13 86 -16 29 61 65 68
case int64/(2,0)-(0,1)
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg source ints 2,0
arg destination ints 0,1
out int64 4,2,3 : 9223372036854775807 -81 40 -68 10 -27 -9223372036854775808 38 -96 -7 -10 18 -55 -35 74 -77 -34 -13 86 29 65 -16 61 68
case int64/()-()
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg source ints -
arg destination ints -
out int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
case int64/(0,1,2)-(2,1,0)
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -55 86 -81 38 -35 29 40 -96 74 65 -68 -7 -77 -16 10 -10 -34 61 -27 18 -13 68
arg source ints 0,1,2
arg destination ints 2,1,0
out int64 4,3,2 : 9223372036854775807 -68 -81 10 40 -27 -9223372036854775808 -7 38 -10 -96 18 -55 -77 -35 -34 74 -13 86 -16 29 61 65 68
case uint8/0-2
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg source int 0
arg destination int 2
out uint8 3,4,2 : 255 61 0 54 58 51 49 42 82 36 61 40 32 16 35 92 86 67 47 34 84 28 30 27
case uint8/0--1
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg source int 0
arg destination int -1
out uint8 3,4,2 : 255 61 0 54 58 51 49 42 82 36 61 40 32 16 35 92 86 67 47 34 84 28 30 27
case uint8/2-0
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg source int 2
arg destination int 0
out uint8 4,2,3 : 255 82 86 61 36 67 0 61 47 54 40 34 58 32 84 51 16 28 49 35 30 42 92 27
case uint8/-1-0
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg source int -1
arg destination int 0
out uint8 4,2,3 : 255 82 86 61 36 67 0 61 47 54 40 34 58 32 84 51 16 28 49 35 30 42 92 27
case uint8/1-1
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg source int 1
arg destination int 1
out uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
case uint8/1--3
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg source int 1
arg destination int -3
out uint8 3,2,4 : 255 0 58 49 61 54 51 42 82 61 32 35 36 40 16 92 86 47 84 30 67 34 28 27
case uint8/(0,1)-(1,2)
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg source ints 0,1
arg destination ints 1,2
out uint8 4,2,3 : 255 82 86 61 36 67 0 61 47 54 40 34 58 32 84 51 16 28 49 35 30 42 92 27
case uint8/(0,1)-(-1,-2)
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg source ints 0,1
arg destination ints -1,-2
out uint8 4,3,2 : 255 61 82 36 86 67 0 54 61 40 47 34 58 51 32 16 84 28 49 42 35 92 30 27
case uint8/(2,0)-(0,1)
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg source ints 2,0
arg destination ints 0,1
out uint8 4,2,3 : 255 82 86 61 36 67 0 61 47 54 40 34 58 32 84 51 16 28 49 35 30 42 92 27
case uint8/()-()
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg source ints -
arg destination ints -
out uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
case uint8/(0,1,2)-(2,1,0)
tol 0
in x uint8 2,3,4 : 255 0 58 49 82 61 32 35 86 47 84 30 61 54 51 42 36 40 16 92 67 34 28 27
arg source ints 0,1,2
arg destination ints 2,1,0
out uint8 4,3,2 : 255 61 82 36 86 67 0 54 61 40 47 34 58 51 32 16 84 28 49 42 35 92 30 27
case uint64/0-2
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg source int 0
arg destination int 2
out uint64 3,4,2 : 18446744073709551615 15 0 37 40 85 62 70 17 17 81 65 84 25 16 65 25 15 58 37 47 66 74 93
case uint64/0--1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg source int 0
arg destination int -1
out uint64 3,4,2 : 18446744073709551615 15 0 37 40 85 62 70 17 17 81 65 84 25 16 65 25 15 58 37 47 66 74 93
case uint64/2-0
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg source int 2
arg destination int 0
out uint64 4,2,3 : 18446744073709551615 17 25 15 17 15 0 81 58 37 65 37 40 84 47 85 25 66 62 16 74 70 65 93
case uint64/-1-0
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg source int -1
arg destination int 0
out uint64 4,2,3 : 18446744073709551615 17 25 15 17 15 0 81 58 37 65 37 40 84 47 85 25 66 62 16 74 70 65 93
case uint64/1-1
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg source int 1
arg destination int 1
out uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
case uint64/1--3
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg source int 1
arg destination int -3
out uint64 3,2,4 : 18446744073709551615 0 40 62 15 37 85 70 17 81 84 16 17 65 25 65 25 58 47 74 15 37 66 93
case uint64/(0,1)-(1,2)
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg source ints 0,1
arg destination ints 1,2
out uint64 4,2,3 : 18446744073709551615 17 25 15 17 15 0 81 58 37 65 37 40 84 47 85 25 66 62 16 74 70 65 93
case uint64/(0,1)-(-1,-2)
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg source ints 0,1
arg destination ints -1,-2
out uint64 4,3,2 : 18446744073709551615 15 17 17 25 15 0 37 81 65 58 37 40 85 84 25 47 66 62 70 16 65 74 93
case uint64/(2,0)-(0,1)
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg source ints 2,0
arg destination ints 0,1
out uint64 4,2,3 : 18446744073709551615 17 25 15 17 15 0 81 58 37 65 37 40 84 47 85 25 66 62 16 74 70 65 93
case uint64/()-()
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg source ints -
arg destination ints -
out uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
case uint64/(0,1,2)-(2,1,0)
tol 0
in x uint64 2,3,4 : 18446744073709551615 0 40 62 17 81 84 16 25 58 47 74 15 37 85 70 17 65 25 65 15 37 66 93
arg source ints 0,1,2
arg destination ints 2,1,0
out uint64 4,3,2 : 18446744073709551615 15 17 17 25 15 0 37 81 65 58 37 40 85 84 25 47 66 62 70 16 65 74 93
case float32/0-2
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg source int 0
arg destination int 2
out float32 3,4,2 : bfee45f1 3fcf8265 3fe16c29 3ff122b8 bfabeec8 3e4c81ed 3f5d3abe 3f7c1848 3ffc2459 bfb2a337 bfc80744 bd8dd1d8 3fa3bc0f 3e9b78e9 bf3e8369 3fa67d13 3fd3af9d 3fbc6619 bf7cf8ca 3f5a874d 3f3c6325 bf177677 bfbe9ff9 3e1bf922
case float32/0--1
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg source int 0
arg destination int -1
out float32 3,4,2 : bfee45f1 3fcf8265 3fe16c29 3ff122b8 bfabeec8 3e4c81ed 3f5d3abe 3f7c1848 3ffc2459 bfb2a337 bfc80744 bd8dd1d8 3fa3bc0f 3e9b78e9 bf3e8369 3fa67d13 3fd3af9d 3fbc6619 bf7cf8ca 3f5a874d 3f3c6325 bf177677 bfbe9ff9 3e1bf922
case float32/2-0
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg source int 2
arg destination int 0
out float32 4,2,3 : bfee45f1 3ffc2459 3fd3af9d 3fcf8265 bfb2a337 3fbc6619 3fe16c29 bfc80744 bf7cf8ca 3ff122b8 bd8dd1d8 3f5a874d bfabeec8 3fa3bc0f 3f3c6325 3e4c81ed 3e9b78e9 bf177677 3f5d3abe bf3e8369 bfbe9ff9 3f7c1848 3fa67d13 3e1bf922
case float32/-1-0
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg source int -1
arg destination int 0
out float32 4,2,3 : bfee45f1 3ffc2459 3fd3af9d 3fcf8265 bfb2a337 3fbc6619 3fe16c29 bfc80744 bf7cf8ca 3ff122b8 bd8dd1d8 3f5a874d bfabeec8 3fa3bc0f 3f3c6325 3e4c81ed 3e9b78e9 bf177677 3f5d3abe bf3e8369 bfbe9ff9 3f7c1848 3fa67d13 3e1bf922
case float32/1-1
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg source int 1
arg destination int 1
out float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
case float32/1--3
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg source int 1
arg destination int -3
out float32 3,2,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 3ffc2459 bfc80744 3fa3bc0f bf3e8369 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fbc6619 3f5a874d bf177677 3e1bf922
case float32/(0,1)-(1,2)
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg source ints 0,1
arg destination ints 1,2
out float32 4,2,3 : bfee45f1 3ffc2459 3fd3af9d 3fcf8265 bfb2a337 3fbc6619 3fe16c29 bfc80744 bf7cf8ca 3ff122b8 bd8dd1d8 3f5a874d bfabeec8 3fa3bc0f 3f3c6325 3e4c81ed 3e9b78e9 bf177677 3f5d3abe bf3e8369 bfbe9ff9 3f7c1848 3fa67d13 3e1bf922
case float32/(0,1)-(-1,-2)
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg source ints 0,1
arg destination ints -1,-2
out float32 4,3,2 : bfee45f1 3fcf8265 3ffc2459 bfb2a337 3fd3af9d 3fbc6619 3fe16c29 3ff122b8 bfc80744 bd8dd1d8 bf7cf8ca 3f5a874d bfabeec8 3e4c81ed 3fa3bc0f 3e9b78e9 3f3c6325 bf177677 3f5d3abe 3f7c1848 bf3e8369 3fa67d13 bfbe9ff9 3e1bf922
case float32/(2,0)-(0,1)
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg source ints 2,0
arg destination ints 0,1
out float32 4,2,3 : bfee45f1 3ffc2459 3fd3af9d 3fcf8265 bfb2a337 3fbc6619 3fe16c29 bfc80744 bf7cf8ca 3ff122b8 bd8dd1d8 3f5a874d bfabeec8 3fa3bc0f 3f3c6325 3e4c81ed 3e9b78e9 bf177677 3f5d3abe bf3e8369 bfbe9ff9 3f7c1848 3fa67d13 3e1bf922
case float32/()-()
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg source ints -
arg destination ints -
out float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
case float32/(0,1,2)-(2,1,0)
tol 0
in x float32 2,3,4 : bfee45f1 3fe16c29 bfabeec8 3f5d3abe 3ffc2459 bfc80744 3fa3bc0f bf3e8369 3fd3af9d bf7cf8ca 3f3c6325 bfbe9ff9 3fcf8265 3ff122b8 3e4c81ed 3f7c1848 bfb2a337 bd8dd1d8 3e9b78e9 3fa67d13 3fbc6619 3f5a874d bf177677 3e1bf922
arg source ints 0,1,2
arg destination ints 2,1,0
out float32 4,3,2 : bfee45f1 3fcf8265 3ffc2459 bfb2a337 3fd3af9d 3fbc6619 3fe16c29 3ff122b8 bfc80744 bd8dd1d8 bf7cf8ca 3f5a874d bfabeec8 3e4c81ed 3fa3bc0f 3e9b78e9 3f3c6325 bf177677 3f5d3abe 3f7c1848 bf3e8369 3fa67d13 bfbe9ff9 3e1bf922
case float64/0-2
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg source int 0
arg destination int 2
out float64 3,4,2 : bfc45e2f394cb170 bff2e23c7b399302 bfe5db3c48d95ab4 bfd8759603c31b20 bfebeb39f254ac0c bff602b1998f6e3e 3fe1b152d219bd58 bfd9ada99aec2eb8 bfee9919a836ce94 3ff148b5c08bb648 bfef27f8206ccdac bfe0ee474bb6dfc4 3ff2000a1f6a3808 bff592360b11e006 3ff5219c29e0e986 3fcfeb2b29344590 bff2b3374a67bdfa bfd61e82cff66328 bfedfbf4d82d72b4 bfe2f81452ed0dbc 3fdf11e575d30ef0 3fd73773c7f91980 bff5035259a682fa bfff6e1ceef152f8
case float64/0--1
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg source int 0
arg destination int -1
out float64 3,4,2 : bfc45e2f394cb170 bff2e23c7b399302 bfe5db3c48d95ab4 bfd8759603c31b20 bfebeb39f254ac0c bff602b1998f6e3e 3fe1b152d219bd58 bfd9ada99aec2eb8 bfee9919a836ce94 3ff148b5c08bb648 bfef27f8206ccdac bfe0ee474bb6dfc4 3ff2000a1f6a3808 bff592360b11e006 3ff5219c29e0e986 3fcfeb2b29344590 bff2b3374a67bdfa bfd61e82cff66328 bfedfbf4d82d72b4 bfe2f81452ed0dbc 3fdf11e575d30ef0 3fd73773c7f91980 bff5035259a682fa bfff6e1ceef152f8
case float64/2-0
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg source int 2
arg destination int 0
out float64 4,2,3 : bfc45e2f394cb170 bfee9919a836ce94 bff2b3374a67bdfa bff2e23c7b399302 3ff148b5c08bb648 bfd61e82cff66328 bfe5db3c48d95ab4 bfef27f8206ccdac bfedfbf4d82d72b4 bfd8759603c31b20 bfe0ee474bb6dfc4 bfe2f81452ed0dbc bfebeb39f254ac0c 3ff2000a1f6a3808 3fdf11e575d30ef0 bff602b1998f6e3e bff592360b11e006 3fd73773c7f91980 3fe1b152d219bd58 3ff5219c29e0e986 bff5035259a682fa bfd9ada99aec2eb8 3fcfeb2b29344590 bfff6e1ceef152f8
case float64/-1-0
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg source int -1
arg destination int 0
out float64 4,2,3 : bfc45e2f394cb170 bfee9919a836ce94 bff2b3374a67bdfa bff2e23c7b399302 3ff148b5c08bb648 bfd61e82cff66328 bfe5db3c48d95ab4 bfef27f8206ccdac bfedfbf4d82d72b4 bfd8759603c31b20 bfe0ee474bb6dfc4 bfe2f81452ed0dbc bfebeb39f254ac0c 3ff2000a1f6a3808 3fdf11e575d30ef0 bff602b1998f6e3e bff592360b11e006 3fd73773c7f91980 3fe1b152d219bd58 3ff5219c29e0e986 bff5035259a682fa bfd9ada99aec2eb8 3fcfeb2b29344590 bfff6e1ceef152f8
case float64/1-1
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg source int 1
arg destination int 1
out float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
case float64/1--3
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg source int 1
arg destination int -3
out float64 3,2,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
case float64/(0,1)-(1,2)
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg source ints 0,1
arg destination ints 1,2
out float64 4,2,3 : bfc45e2f394cb170 bfee9919a836ce94 bff2b3374a67bdfa bff2e23c7b399302 3ff148b5c08bb648 bfd61e82cff66328 bfe5db3c48d95ab4 bfef27f8206ccdac bfedfbf4d82d72b4 bfd8759603c31b20 bfe0ee474bb6dfc4 bfe2f81452ed0dbc bfebeb39f254ac0c 3ff2000a1f6a3808 3fdf11e575d30ef0 bff602b1998f6e3e bff592360b11e006 3fd73773c7f91980 3fe1b152d219bd58 3ff5219c29e0e986 bff5035259a682fa bfd9ada99aec2eb8 3fcfeb2b29344590 bfff6e1ceef152f8
case float64/(0,1)-(-1,-2)
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg source ints 0,1
arg destination ints -1,-2
out float64 4,3,2 : bfc45e2f394cb170 bff2e23c7b399302 bfee9919a836ce94 3ff148b5c08bb648 bff2b3374a67bdfa bfd61e82cff66328 bfe5db3c48d95ab4 bfd8759603c31b20 bfef27f8206ccdac bfe0ee474bb6dfc4 bfedfbf4d82d72b4 bfe2f81452ed0dbc bfebeb39f254ac0c bff602b1998f6e3e 3ff2000a1f6a3808 bff592360b11e006 3fdf11e575d30ef0 3fd73773c7f91980 3fe1b152d219bd58 bfd9ada99aec2eb8 3ff5219c29e0e986 3fcfeb2b29344590 bff5035259a682fa bfff6e1ceef152f8
case float64/(2,0)-(0,1)
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg source ints 2,0
arg destination ints 0,1
out float64 4,2,3 : bfc45e2f394cb170 bfee9919a836ce94 bff2b3374a67bdfa bff2e23c7b399302 3ff148b5c08bb648 bfd61e82cff66328 bfe5db3c48d95ab4 bfef27f8206ccdac bfedfbf4d82d72b4 bfd8759603c31b20 bfe0ee474bb6dfc4 bfe2f81452ed0dbc bfebeb39f254ac0c 3ff2000a1f6a3808 3fdf11e575d30ef0 bff602b1998f6e3e bff592360b11e006 3fd73773c7f91980 3fe1b152d219bd58 3ff5219c29e0e986 bff5035259a682fa bfd9ada99aec2eb8 3fcfeb2b29344590 bfff6e1ceef152f8
case float64/()-()
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg source ints -
arg destination ints -
out float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
case float64/(0,1,2)-(2,1,0)
tol 0
in x float64 2,3,4 : bfc45e2f394cb170 bfe5db3c48d95ab4 bfebeb39f254ac0c 3fe1b152d219bd58 bfee9919a836ce94 bfef27f8206ccdac 3ff2000a1f6a3808 3ff5219c29e0e986 bff2b3374a67bdfa bfedfbf4d82d72b4 3fdf11e575d30ef0 bff5035259a682fa bff2e23c7b399302 bfd8759603c31b20 bff602b1998f6e3e bfd9ada99aec2eb8 3ff148b5c08bb648 bfe0ee474bb6dfc4 bff592360b11e006 3fcfeb2b29344590 bfd61e82cff66328 bfe2f81452ed0dbc 3fd73773c7f91980 bfff6e1ceef152f8
arg source ints 0,1,2
arg destination ints 2,1,0
out float64 4,3,2 : bfc45e2f394cb170 bff2e23c7b399302 bfee9919a836ce94 3ff148b5c08bb648 bff2b3374a67bdfa bfd61e82cff66328 bfe5db3c48d95ab4 bfd8759603c31b20 bfef27f8206ccdac bfe0ee474bb6dfc4 bfedfbf4d82d72b4 bfe2f81452ed0dbc bfebeb39f254ac0c bff602b1998f6e3e 3ff2000a1f6a3808 bff592360b11e006 3fdf11e575d30ef0 3fd73773c7f91980 3fe1b152d219bd58 bfd9ada99aec2eb8 3ff5219c29e0e986 3fcfeb2b29344590 bff5035259a682fa bfff6e1ceef152f8
"""
