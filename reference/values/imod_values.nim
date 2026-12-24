## NumPy's values for `imod`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const imodCases* = """
nimarray-reference 1
numpy 2.5.5
function imod
case int8/3x4
tol 0
in x1 int8 3,4 : 127 -128 37 65 -96 90 66 -74 -85 46 82 -32
arg view str whole
in x2 int8 3,4 : 127 -128 13 -2 -27 87 84 80 92 82 -81 -61
out int8 3,4 : 0 0 11 -1 -15 3 66 6 7 46 -80 -32
case int8/3x4-row
tol 0
in x1 int8 3,4 : 127 -128 37 65 -96 90 66 -74 -85 46 82 -32
arg view str whole
in x2 int8 4 : 127 -128 -8 -61
out int8 3,4 : 0 0 -3 -57 31 -38 -6 -13 42 -82 -6 -32
case int8/3x4-number
tol 0
in x1 int8 3,4 : 127 -128 37 65 -96 90 66 -74 -85 46 82 -32
arg view str whole
arg x2 int 3
out int8 3,4 : 1 1 1 2 0 0 0 1 2 1 1 1
case int8/3x4-reversed
tol 0
in x1 int8 3,4 : 127 -128 37 65 -96 90 66 -74 -85 46 82 -32
arg view str reversed
in x2 int8 3,4 : 127 -128 13 -2 -27 87 84 80 92 82 -81 -61
out int8 3,4 : 42 -82 4 0 -15 3 66 6 35 36 -44 -57
case int8/3x4-every-second-number
tol 0
in x1 int8 3,4 : 127 -128 37 65 -96 90 66 -74 -85 46 82 -32
arg view str every-second
arg x2 int 3
out int8 2,4 : 1 1 1 2 2 1 1 1
case int64/3x4
tol 0
in x1 int64 3,4 : 9223372036854775807 -9223372036854775808 91 8 69 31 77 -26 -67 41 48 90
arg view str whole
in x2 int64 3,4 : 9223372036854775807 -9223372036854775808 -11 40 -16 46 -84 68 39 5 -55 -70
out int64 3,4 : 0 0 -8 8 -11 31 -7 42 11 1 -7 -50
case int64/3x4-row
tol 0
in x1 int64 3,4 : 9223372036854775807 -9223372036854775808 91 8 69 31 77 -26 -67 41 48 90
arg view str whole
in x2 int64 4 : 9223372036854775807 -9223372036854775808 93 63
out int64 3,4 : 0 0 91 8 69 -9223372036854775777 77 37 9223372036854775740 -9223372036854775767 48 27
case int64/3x4-number
tol 0
in x1 int64 3,4 : 9223372036854775807 -9223372036854775808 91 8 69 31 77 -26 -67 41 48 90
arg view str whole
arg x2 int 3
out int64 3,4 : 1 1 1 2 0 1 2 1 2 2 0 0
case int64/3x4-reversed
tol 0
in x1 int64 3,4 : 9223372036854775807 -9223372036854775808 91 8 69 31 77 -26 -67 41 48 90
arg view str reversed
in x2 int64 3,4 : 9223372036854775807 -9223372036854775808 -11 40 -16 46 -84 68 39 5 -55 -70
out int64 3,4 : 9223372036854775740 -9223372036854775767 -7 10 -11 31 -7 42 7 2 -19 -62
case int64/3x4-every-second-number
tol 0
in x1 int64 3,4 : 9223372036854775807 -9223372036854775808 91 8 69 31 77 -26 -67 41 48 90
arg view str every-second
arg x2 int 3
out int64 2,4 : 1 1 1 2 2 2 0 0
case uint8/3x4
tol 0
in x1 uint8 3,4 : 255 0 73 35 51 78 53 67 31 80 53 61
arg view str whole
in x2 uint8 3,4 : 255 0 28 9 69 63 93 32 66 11 65 28
out uint8 3,4 : 0 0 17 8 51 15 53 3 31 3 53 5
case uint8/3x4-row
tol 0
in x1 uint8 3,4 : 255 0 73 35 51 78 53 67 31 80 53 61
arg view str whole
in x2 uint8 4 : 255 0 79 5
out uint8 3,4 : 0 0 73 0 51 0 53 2 31 0 53 1
case uint8/3x4-number
tol 0
in x1 uint8 3,4 : 255 0 73 35 51 78 53 67 31 80 53 61
arg view str whole
arg x2 int 3
out uint8 3,4 : 0 0 1 2 0 0 2 1 1 2 2 1
case uint8/3x4-reversed
tol 0
in x1 uint8 3,4 : 255 0 73 35 51 78 53 67 31 80 53 61
arg view str reversed
in x2 uint8 3,4 : 255 0 28 9 69 63 93 32 66 11 65 28
out uint8 3,4 : 31 0 25 7 51 15 53 3 57 0 8 7
case uint8/3x4-every-second-number
tol 0
in x1 uint8 3,4 : 255 0 73 35 51 78 53 67 31 80 53 61
arg view str every-second
arg x2 int 3
out uint8 2,4 : 0 0 1 2 1 2 2 1
case uint64/3x4
tol 0
in x1 uint64 3,4 : 18446744073709551615 0 68 13 3 41 66 69 73 30 78 76
arg view str whole
in x2 uint64 3,4 : 18446744073709551615 0 10 47 77 83 69 2 0 20 99 11
out uint64 3,4 : 0 0 8 13 3 41 66 1 0 10 78 10
case uint64/3x4-row
tol 0
in x1 uint64 3,4 : 18446744073709551615 0 68 13 3 41 66 69 73 30 78 76
arg view str whole
in x2 uint64 4 : 18446744073709551615 0 32 94
out uint64 3,4 : 0 0 4 13 3 0 2 69 73 0 14 76
case uint64/3x4-number
tol 0
in x1 uint64 3,4 : 18446744073709551615 0 68 13 3 41 66 69 73 30 78 76
arg view str whole
arg x2 int 3
out uint64 3,4 : 0 0 2 1 0 2 0 0 1 0 0 1
case uint64/3x4-reversed
tol 0
in x1 uint64 3,4 : 18446744073709551615 0 68 13 3 41 66 69 73 30 78 76
arg view str reversed
in x2 uint64 3,4 : 18446744073709551615 0 10 47 77 83 69 2 0 20 99 11
out uint64 3,4 : 73 0 8 29 3 41 66 1 0 0 68 2
case uint64/3x4-every-second-number
tol 0
in x1 uint64 3,4 : 18446744073709551615 0 68 13 3 41 66 69 73 30 78 76
arg view str every-second
arg x2 int 3
out uint64 2,4 : 0 0 2 1 1 0 0 1
"""
