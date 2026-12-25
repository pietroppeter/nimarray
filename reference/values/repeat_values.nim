## NumPy's values for `repeat`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const repeatCases* = """
nimarray-reference 1
numpy 2.5.5
function repeat
case bool/2x3-0-times-all
tol 0
in x bool 2,3 : 1 0 0 1 1 1
arg repeats int 0
arg axis none
out bool 0 :
case bool/2x3-1-times-all
tol 0
in x bool 2,3 : 1 0 0 1 1 1
arg repeats int 1
arg axis none
out bool 6 : 1 0 0 1 1 1
case bool/2x3-3-times-all
tol 0
in x bool 2,3 : 1 0 0 1 1 1
arg repeats int 3
arg axis none
out bool 18 : 1 1 1 0 0 0 0 0 0 1 1 1 1 1 1 1 1 1
case bool/2x3-0-times-axis0
tol 0
in x bool 2,3 : 1 0 0 1 1 1
arg repeats int 0
arg axis int 0
out bool 0,3 :
case bool/2x3-1-times-axis0
tol 0
in x bool 2,3 : 1 0 0 1 1 1
arg repeats int 1
arg axis int 0
out bool 2,3 : 1 0 0 1 1 1
case bool/2x3-3-times-axis0
tol 0
in x bool 2,3 : 1 0 0 1 1 1
arg repeats int 3
arg axis int 0
out bool 6,3 : 1 0 0 1 0 0 1 0 0 1 1 1 1 1 1 1 1 1
case bool/2x3-0-times-axis1
tol 0
in x bool 2,3 : 1 0 0 1 1 1
arg repeats int 0
arg axis int 1
out bool 2,0 :
case bool/2x3-1-times-axis1
tol 0
in x bool 2,3 : 1 0 0 1 1 1
arg repeats int 1
arg axis int 1
out bool 2,3 : 1 0 0 1 1 1
case bool/2x3-3-times-axis1
tol 0
in x bool 2,3 : 1 0 0 1 1 1
arg repeats int 3
arg axis int 1
out bool 2,9 : 1 1 1 0 0 0 0 0 0 1 1 1 1 1 1 1 1 1
case bool/2x3-0-times-axis-1
tol 0
in x bool 2,3 : 1 0 0 1 1 1
arg repeats int 0
arg axis int -1
out bool 2,0 :
case bool/2x3-1-times-axis-1
tol 0
in x bool 2,3 : 1 0 0 1 1 1
arg repeats int 1
arg axis int -1
out bool 2,3 : 1 0 0 1 1 1
case bool/2x3-3-times-axis-1
tol 0
in x bool 2,3 : 1 0 0 1 1 1
arg repeats int 3
arg axis int -1
out bool 2,9 : 1 1 1 0 0 0 0 0 0 1 1 1 1 1 1 1 1 1
case bool/2x3-each-axis1
tol 0
in x bool 2,3 : 1 0 0 1 1 1
in repeats int64 3 : 2 0 1
arg axis int 1
out bool 2,3 : 1 1 0 1 1 1
case bool/2x3-each-all
tol 0
in x bool 2,3 : 1 0 0 1 1 1
in repeats int64 6 : 1 0 2 3 0 1
out bool 7 : 1 0 0 1 1 1 1
case bool/2x3-each-axis0
tol 0
in x bool 2,3 : 1 0 0 1 1 1
in repeats int64 2 : 3 2
arg axis int 0
out bool 5,3 : 1 0 0 1 0 0 1 0 0 1 1 1 1 1 1
case int8/2x3-0-times-all
tol 0
in x int8 2,3 : 127 -128 23 19 73 -99
arg repeats int 0
arg axis none
out int8 0 :
case int8/2x3-1-times-all
tol 0
in x int8 2,3 : 127 -128 23 19 73 -99
arg repeats int 1
arg axis none
out int8 6 : 127 -128 23 19 73 -99
case int8/2x3-3-times-all
tol 0
in x int8 2,3 : 127 -128 23 19 73 -99
arg repeats int 3
arg axis none
out int8 18 : 127 127 127 -128 -128 -128 23 23 23 19 19 19 73 73 73 -99 -99 -99
case int8/2x3-0-times-axis0
tol 0
in x int8 2,3 : 127 -128 23 19 73 -99
arg repeats int 0
arg axis int 0
out int8 0,3 :
case int8/2x3-1-times-axis0
tol 0
in x int8 2,3 : 127 -128 23 19 73 -99
arg repeats int 1
arg axis int 0
out int8 2,3 : 127 -128 23 19 73 -99
case int8/2x3-3-times-axis0
tol 0
in x int8 2,3 : 127 -128 23 19 73 -99
arg repeats int 3
arg axis int 0
out int8 6,3 : 127 -128 23 127 -128 23 127 -128 23 19 73 -99 19 73 -99 19 73 -99
case int8/2x3-0-times-axis1
tol 0
in x int8 2,3 : 127 -128 23 19 73 -99
arg repeats int 0
arg axis int 1
out int8 2,0 :
case int8/2x3-1-times-axis1
tol 0
in x int8 2,3 : 127 -128 23 19 73 -99
arg repeats int 1
arg axis int 1
out int8 2,3 : 127 -128 23 19 73 -99
case int8/2x3-3-times-axis1
tol 0
in x int8 2,3 : 127 -128 23 19 73 -99
arg repeats int 3
arg axis int 1
out int8 2,9 : 127 127 127 -128 -128 -128 23 23 23 19 19 19 73 73 73 -99 -99 -99
case int8/2x3-0-times-axis-1
tol 0
in x int8 2,3 : 127 -128 23 19 73 -99
arg repeats int 0
arg axis int -1
out int8 2,0 :
case int8/2x3-1-times-axis-1
tol 0
in x int8 2,3 : 127 -128 23 19 73 -99
arg repeats int 1
arg axis int -1
out int8 2,3 : 127 -128 23 19 73 -99
case int8/2x3-3-times-axis-1
tol 0
in x int8 2,3 : 127 -128 23 19 73 -99
arg repeats int 3
arg axis int -1
out int8 2,9 : 127 127 127 -128 -128 -128 23 23 23 19 19 19 73 73 73 -99 -99 -99
case int8/2x3-each-axis1
tol 0
in x int8 2,3 : 127 -128 23 19 73 -99
in repeats int64 3 : 2 0 1
arg axis int 1
out int8 2,3 : 127 127 23 19 19 -99
case int8/2x3-each-all
tol 0
in x int8 2,3 : 127 -128 23 19 73 -99
in repeats int64 6 : 1 0 2 3 0 1
out int8 7 : 127 23 23 19 19 19 -99
case int8/2x3-each-axis0
tol 0
in x int8 2,3 : 127 -128 23 19 73 -99
in repeats int64 2 : 3 2
arg axis int 0
out int8 5,3 : 127 -128 23 127 -128 23 127 -128 23 19 73 -99 19 73 -99
case int64/2x3-0-times-all
tol 0
in x int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
arg repeats int 0
arg axis none
out int64 0 :
case int64/2x3-1-times-all
tol 0
in x int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
arg repeats int 1
arg axis none
out int64 6 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
case int64/2x3-3-times-all
tol 0
in x int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
arg repeats int 3
arg axis none
out int64 18 : 9223372036854775807 9223372036854775807 9223372036854775807 -9223372036854775808 -9223372036854775808 -9223372036854775808 -15 -15 -15 37 37 37 -76 -76 -76 12 12 12
case int64/2x3-0-times-axis0
tol 0
in x int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
arg repeats int 0
arg axis int 0
out int64 0,3 :
case int64/2x3-1-times-axis0
tol 0
in x int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
arg repeats int 1
arg axis int 0
out int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
case int64/2x3-3-times-axis0
tol 0
in x int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
arg repeats int 3
arg axis int 0
out int64 6,3 : 9223372036854775807 -9223372036854775808 -15 9223372036854775807 -9223372036854775808 -15 9223372036854775807 -9223372036854775808 -15 37 -76 12 37 -76 12 37 -76 12
case int64/2x3-0-times-axis1
tol 0
in x int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
arg repeats int 0
arg axis int 1
out int64 2,0 :
case int64/2x3-1-times-axis1
tol 0
in x int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
arg repeats int 1
arg axis int 1
out int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
case int64/2x3-3-times-axis1
tol 0
in x int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
arg repeats int 3
arg axis int 1
out int64 2,9 : 9223372036854775807 9223372036854775807 9223372036854775807 -9223372036854775808 -9223372036854775808 -9223372036854775808 -15 -15 -15 37 37 37 -76 -76 -76 12 12 12
case int64/2x3-0-times-axis-1
tol 0
in x int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
arg repeats int 0
arg axis int -1
out int64 2,0 :
case int64/2x3-1-times-axis-1
tol 0
in x int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
arg repeats int 1
arg axis int -1
out int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
case int64/2x3-3-times-axis-1
tol 0
in x int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
arg repeats int 3
arg axis int -1
out int64 2,9 : 9223372036854775807 9223372036854775807 9223372036854775807 -9223372036854775808 -9223372036854775808 -9223372036854775808 -15 -15 -15 37 37 37 -76 -76 -76 12 12 12
case int64/2x3-each-axis1
tol 0
in x int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
in repeats int64 3 : 2 0 1
arg axis int 1
out int64 2,3 : 9223372036854775807 9223372036854775807 -15 37 37 12
case int64/2x3-each-all
tol 0
in x int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
in repeats int64 6 : 1 0 2 3 0 1
out int64 7 : 9223372036854775807 -15 -15 37 37 37 12
case int64/2x3-each-axis0
tol 0
in x int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
in repeats int64 2 : 3 2
arg axis int 0
out int64 5,3 : 9223372036854775807 -9223372036854775808 -15 9223372036854775807 -9223372036854775808 -15 9223372036854775807 -9223372036854775808 -15 37 -76 12 37 -76 12
case uint8/2x3-0-times-all
tol 0
in x uint8 2,3 : 255 0 53 39 5 34
arg repeats int 0
arg axis none
out uint8 0 :
case uint8/2x3-1-times-all
tol 0
in x uint8 2,3 : 255 0 53 39 5 34
arg repeats int 1
arg axis none
out uint8 6 : 255 0 53 39 5 34
case uint8/2x3-3-times-all
tol 0
in x uint8 2,3 : 255 0 53 39 5 34
arg repeats int 3
arg axis none
out uint8 18 : 255 255 255 0 0 0 53 53 53 39 39 39 5 5 5 34 34 34
case uint8/2x3-0-times-axis0
tol 0
in x uint8 2,3 : 255 0 53 39 5 34
arg repeats int 0
arg axis int 0
out uint8 0,3 :
case uint8/2x3-1-times-axis0
tol 0
in x uint8 2,3 : 255 0 53 39 5 34
arg repeats int 1
arg axis int 0
out uint8 2,3 : 255 0 53 39 5 34
case uint8/2x3-3-times-axis0
tol 0
in x uint8 2,3 : 255 0 53 39 5 34
arg repeats int 3
arg axis int 0
out uint8 6,3 : 255 0 53 255 0 53 255 0 53 39 5 34 39 5 34 39 5 34
case uint8/2x3-0-times-axis1
tol 0
in x uint8 2,3 : 255 0 53 39 5 34
arg repeats int 0
arg axis int 1
out uint8 2,0 :
case uint8/2x3-1-times-axis1
tol 0
in x uint8 2,3 : 255 0 53 39 5 34
arg repeats int 1
arg axis int 1
out uint8 2,3 : 255 0 53 39 5 34
case uint8/2x3-3-times-axis1
tol 0
in x uint8 2,3 : 255 0 53 39 5 34
arg repeats int 3
arg axis int 1
out uint8 2,9 : 255 255 255 0 0 0 53 53 53 39 39 39 5 5 5 34 34 34
case uint8/2x3-0-times-axis-1
tol 0
in x uint8 2,3 : 255 0 53 39 5 34
arg repeats int 0
arg axis int -1
out uint8 2,0 :
case uint8/2x3-1-times-axis-1
tol 0
in x uint8 2,3 : 255 0 53 39 5 34
arg repeats int 1
arg axis int -1
out uint8 2,3 : 255 0 53 39 5 34
case uint8/2x3-3-times-axis-1
tol 0
in x uint8 2,3 : 255 0 53 39 5 34
arg repeats int 3
arg axis int -1
out uint8 2,9 : 255 255 255 0 0 0 53 53 53 39 39 39 5 5 5 34 34 34
case uint8/2x3-each-axis1
tol 0
in x uint8 2,3 : 255 0 53 39 5 34
in repeats int64 3 : 2 0 1
arg axis int 1
out uint8 2,3 : 255 255 53 39 39 34
case uint8/2x3-each-all
tol 0
in x uint8 2,3 : 255 0 53 39 5 34
in repeats int64 6 : 1 0 2 3 0 1
out uint8 7 : 255 53 53 39 39 39 34
case uint8/2x3-each-axis0
tol 0
in x uint8 2,3 : 255 0 53 39 5 34
in repeats int64 2 : 3 2
arg axis int 0
out uint8 5,3 : 255 0 53 255 0 53 255 0 53 39 5 34 39 5 34
case uint64/2x3-0-times-all
tol 0
in x uint64 2,3 : 18446744073709551615 0 67 1 77 85
arg repeats int 0
arg axis none
out uint64 0 :
case uint64/2x3-1-times-all
tol 0
in x uint64 2,3 : 18446744073709551615 0 67 1 77 85
arg repeats int 1
arg axis none
out uint64 6 : 18446744073709551615 0 67 1 77 85
case uint64/2x3-3-times-all
tol 0
in x uint64 2,3 : 18446744073709551615 0 67 1 77 85
arg repeats int 3
arg axis none
out uint64 18 : 18446744073709551615 18446744073709551615 18446744073709551615 0 0 0 67 67 67 1 1 1 77 77 77 85 85 85
case uint64/2x3-0-times-axis0
tol 0
in x uint64 2,3 : 18446744073709551615 0 67 1 77 85
arg repeats int 0
arg axis int 0
out uint64 0,3 :
case uint64/2x3-1-times-axis0
tol 0
in x uint64 2,3 : 18446744073709551615 0 67 1 77 85
arg repeats int 1
arg axis int 0
out uint64 2,3 : 18446744073709551615 0 67 1 77 85
case uint64/2x3-3-times-axis0
tol 0
in x uint64 2,3 : 18446744073709551615 0 67 1 77 85
arg repeats int 3
arg axis int 0
out uint64 6,3 : 18446744073709551615 0 67 18446744073709551615 0 67 18446744073709551615 0 67 1 77 85 1 77 85 1 77 85
case uint64/2x3-0-times-axis1
tol 0
in x uint64 2,3 : 18446744073709551615 0 67 1 77 85
arg repeats int 0
arg axis int 1
out uint64 2,0 :
case uint64/2x3-1-times-axis1
tol 0
in x uint64 2,3 : 18446744073709551615 0 67 1 77 85
arg repeats int 1
arg axis int 1
out uint64 2,3 : 18446744073709551615 0 67 1 77 85
case uint64/2x3-3-times-axis1
tol 0
in x uint64 2,3 : 18446744073709551615 0 67 1 77 85
arg repeats int 3
arg axis int 1
out uint64 2,9 : 18446744073709551615 18446744073709551615 18446744073709551615 0 0 0 67 67 67 1 1 1 77 77 77 85 85 85
case uint64/2x3-0-times-axis-1
tol 0
in x uint64 2,3 : 18446744073709551615 0 67 1 77 85
arg repeats int 0
arg axis int -1
out uint64 2,0 :
case uint64/2x3-1-times-axis-1
tol 0
in x uint64 2,3 : 18446744073709551615 0 67 1 77 85
arg repeats int 1
arg axis int -1
out uint64 2,3 : 18446744073709551615 0 67 1 77 85
case uint64/2x3-3-times-axis-1
tol 0
in x uint64 2,3 : 18446744073709551615 0 67 1 77 85
arg repeats int 3
arg axis int -1
out uint64 2,9 : 18446744073709551615 18446744073709551615 18446744073709551615 0 0 0 67 67 67 1 1 1 77 77 77 85 85 85
case uint64/2x3-each-axis1
tol 0
in x uint64 2,3 : 18446744073709551615 0 67 1 77 85
in repeats int64 3 : 2 0 1
arg axis int 1
out uint64 2,3 : 18446744073709551615 18446744073709551615 67 1 1 85
case uint64/2x3-each-all
tol 0
in x uint64 2,3 : 18446744073709551615 0 67 1 77 85
in repeats int64 6 : 1 0 2 3 0 1
out uint64 7 : 18446744073709551615 67 67 1 1 1 85
case uint64/2x3-each-axis0
tol 0
in x uint64 2,3 : 18446744073709551615 0 67 1 77 85
in repeats int64 2 : 3 2
arg axis int 0
out uint64 5,3 : 18446744073709551615 0 67 18446744073709551615 0 67 18446744073709551615 0 67 1 77 85 1 77 85
case float32/2x3-0-times-all
tol 0
in x float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
arg repeats int 0
arg axis none
out float32 0 :
case float32/2x3-1-times-all
tol 0
in x float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
arg repeats int 1
arg axis none
out float32 6 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
case float32/2x3-3-times-all
tol 0
in x float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
arg repeats int 3
arg axis none
out float32 18 : beeec1c3 beeec1c3 beeec1c3 3e827051 3e827051 3e827051 be092e01 be092e01 be092e01 3ff8cf07 3ff8cf07 3ff8cf07 bf47e1d5 bf47e1d5 bf47e1d5 3f519a47 3f519a47 3f519a47
case float32/2x3-0-times-axis0
tol 0
in x float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
arg repeats int 0
arg axis int 0
out float32 0,3 :
case float32/2x3-1-times-axis0
tol 0
in x float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
arg repeats int 1
arg axis int 0
out float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
case float32/2x3-3-times-axis0
tol 0
in x float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
arg repeats int 3
arg axis int 0
out float32 6,3 : beeec1c3 3e827051 be092e01 beeec1c3 3e827051 be092e01 beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47 3ff8cf07 bf47e1d5 3f519a47 3ff8cf07 bf47e1d5 3f519a47
case float32/2x3-0-times-axis1
tol 0
in x float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
arg repeats int 0
arg axis int 1
out float32 2,0 :
case float32/2x3-1-times-axis1
tol 0
in x float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
arg repeats int 1
arg axis int 1
out float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
case float32/2x3-3-times-axis1
tol 0
in x float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
arg repeats int 3
arg axis int 1
out float32 2,9 : beeec1c3 beeec1c3 beeec1c3 3e827051 3e827051 3e827051 be092e01 be092e01 be092e01 3ff8cf07 3ff8cf07 3ff8cf07 bf47e1d5 bf47e1d5 bf47e1d5 3f519a47 3f519a47 3f519a47
case float32/2x3-0-times-axis-1
tol 0
in x float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
arg repeats int 0
arg axis int -1
out float32 2,0 :
case float32/2x3-1-times-axis-1
tol 0
in x float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
arg repeats int 1
arg axis int -1
out float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
case float32/2x3-3-times-axis-1
tol 0
in x float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
arg repeats int 3
arg axis int -1
out float32 2,9 : beeec1c3 beeec1c3 beeec1c3 3e827051 3e827051 3e827051 be092e01 be092e01 be092e01 3ff8cf07 3ff8cf07 3ff8cf07 bf47e1d5 bf47e1d5 bf47e1d5 3f519a47 3f519a47 3f519a47
case float32/2x3-each-axis1
tol 0
in x float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
in repeats int64 3 : 2 0 1
arg axis int 1
out float32 2,3 : beeec1c3 beeec1c3 be092e01 3ff8cf07 3ff8cf07 3f519a47
case float32/2x3-each-all
tol 0
in x float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
in repeats int64 6 : 1 0 2 3 0 1
out float32 7 : beeec1c3 be092e01 be092e01 3ff8cf07 3ff8cf07 3ff8cf07 3f519a47
case float32/2x3-each-axis0
tol 0
in x float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
in repeats int64 2 : 3 2
arg axis int 0
out float32 5,3 : beeec1c3 3e827051 be092e01 beeec1c3 3e827051 be092e01 beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47 3ff8cf07 bf47e1d5 3f519a47
case float64/2x3-0-times-all
tol 0
in x float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
arg repeats int 0
arg axis none
out float64 0 :
case float64/2x3-1-times-all
tol 0
in x float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
arg repeats int 1
arg axis none
out float64 6 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
case float64/2x3-3-times-all
tol 0
in x float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
arg repeats int 3
arg axis none
out float64 18 : 3ff1b0afc9c3002a 3ff1b0afc9c3002a 3ff1b0afc9c3002a bfaec44533e326c0 bfaec44533e326c0 bfaec44533e326c0 bfeb49aa6bf4959c bfeb49aa6bf4959c bfeb49aa6bf4959c bffdd2b59bcaee46 bffdd2b59bcaee46 bffdd2b59bcaee46 bfe21daab94108ac bfe21daab94108ac bfe21daab94108ac bfffc27f239c3538 bfffc27f239c3538 bfffc27f239c3538
case float64/2x3-0-times-axis0
tol 0
in x float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
arg repeats int 0
arg axis int 0
out float64 0,3 :
case float64/2x3-1-times-axis0
tol 0
in x float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
arg repeats int 1
arg axis int 0
out float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
case float64/2x3-3-times-axis0
tol 0
in x float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
arg repeats int 3
arg axis int 0
out float64 6,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538 bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538 bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
case float64/2x3-0-times-axis1
tol 0
in x float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
arg repeats int 0
arg axis int 1
out float64 2,0 :
case float64/2x3-1-times-axis1
tol 0
in x float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
arg repeats int 1
arg axis int 1
out float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
case float64/2x3-3-times-axis1
tol 0
in x float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
arg repeats int 3
arg axis int 1
out float64 2,9 : 3ff1b0afc9c3002a 3ff1b0afc9c3002a 3ff1b0afc9c3002a bfaec44533e326c0 bfaec44533e326c0 bfaec44533e326c0 bfeb49aa6bf4959c bfeb49aa6bf4959c bfeb49aa6bf4959c bffdd2b59bcaee46 bffdd2b59bcaee46 bffdd2b59bcaee46 bfe21daab94108ac bfe21daab94108ac bfe21daab94108ac bfffc27f239c3538 bfffc27f239c3538 bfffc27f239c3538
case float64/2x3-0-times-axis-1
tol 0
in x float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
arg repeats int 0
arg axis int -1
out float64 2,0 :
case float64/2x3-1-times-axis-1
tol 0
in x float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
arg repeats int 1
arg axis int -1
out float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
case float64/2x3-3-times-axis-1
tol 0
in x float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
arg repeats int 3
arg axis int -1
out float64 2,9 : 3ff1b0afc9c3002a 3ff1b0afc9c3002a 3ff1b0afc9c3002a bfaec44533e326c0 bfaec44533e326c0 bfaec44533e326c0 bfeb49aa6bf4959c bfeb49aa6bf4959c bfeb49aa6bf4959c bffdd2b59bcaee46 bffdd2b59bcaee46 bffdd2b59bcaee46 bfe21daab94108ac bfe21daab94108ac bfe21daab94108ac bfffc27f239c3538 bfffc27f239c3538 bfffc27f239c3538
case float64/2x3-each-axis1
tol 0
in x float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
in repeats int64 3 : 2 0 1
arg axis int 1
out float64 2,3 : 3ff1b0afc9c3002a 3ff1b0afc9c3002a bfeb49aa6bf4959c bffdd2b59bcaee46 bffdd2b59bcaee46 bfffc27f239c3538
case float64/2x3-each-all
tol 0
in x float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
in repeats int64 6 : 1 0 2 3 0 1
out float64 7 : 3ff1b0afc9c3002a bfeb49aa6bf4959c bfeb49aa6bf4959c bffdd2b59bcaee46 bffdd2b59bcaee46 bffdd2b59bcaee46 bfffc27f239c3538
case float64/2x3-each-axis0
tol 0
in x float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
in repeats int64 2 : 3 2
arg axis int 0
out float64 5,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538 bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
case complex128/n5
tol 0
in x complex128 4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20
arg repeats int 2
out complex128 8 : bff439a4e199abe6 bfceecfc02d08ee0 bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 bffec34a412bab28 bfe2c67cc57f5e20
case complex64/n5
tol 0
in x complex64 4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a
arg repeats int 2
out complex64 8 : bd6fe614 bfe8fa4f bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3fc0f64e bfa6164d 3f13ea0a 3f4effdd 3f13ea0a 3f4effdd bffe0346 bf459c5a bffe0346 bf459c5a
"""
