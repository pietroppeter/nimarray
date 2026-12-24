## NumPy's values for `unique_counts`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const uniqueCountsCases* = """
nimarray-reference 1
numpy 2.5.5
function unique_counts
case bool/special/values
tol 0
in x bool 6 : 1 0 0 1 1 0
arg part str values
out bool 2 : 0 1
case bool/special/counts
tol 0
in x bool 6 : 1 0 0 1 1 0
arg part str counts
out int64 2 : 3 3
case bool/few-3x10/values
tol 0
in x bool 3,10 : 1 0 1 0 1 0 0 0 1 1 0 1 0 1 1 0 1 0 1 1 1 1 1 1 1 0 1 0 1 0
arg part str values
out bool 2 : 0 1
case bool/few-3x10/counts
tol 0
in x bool 3,10 : 1 0 1 0 1 0 0 0 1 1 0 1 0 1 1 0 1 0 1 1 1 1 1 1 1 0 1 0 1 0
arg part str counts
out int64 2 : 12 18
case bool/wide/values
tol 0
in x bool 40 : 1 0 1 1 1 0 0 0 1 1 1 1 1 0 0 0 1 0 0 0 0 1 0 1 0 0 0 1 1 1 1 0 0 0 1 0 0 1 1 1
arg part str values
out bool 2 : 0 1
case bool/wide/counts
tol 0
in x bool 40 : 1 0 1 1 1 0 0 0 1 1 1 1 1 0 0 0 1 0 0 0 0 1 0 1 0 0 0 1 1 1 1 0 0 0 1 0 0 1 1 1
arg part str counts
out int64 2 : 20 20
case bool/one/values
tol 0
in x bool 1 : 1
arg part str values
out bool 1 : 1
case bool/one/counts
tol 0
in x bool 1 : 1
arg part str counts
out int64 1 : 1
case bool/empty/values
tol 0
in x bool 0 :
arg part str values
out bool 0 :
case bool/empty/counts
tol 0
in x bool 0 :
arg part str counts
out int64 0 :
case bool/scalar/values
tol 0
in x bool - : 1
arg part str values
out bool 1 : 1
case bool/scalar/counts
tol 0
in x bool - : 1
arg part str counts
out int64 1 : 1
case bool/2x0/values
tol 0
in x bool 2,0 :
arg part str values
out bool 0 :
case bool/2x0/counts
tol 0
in x bool 2,0 :
arg part str counts
out int64 0 :
case bool/same/values
tol 0
in x bool 2,2 : 1 1 1 1
arg part str values
out bool 1 : 1
case bool/same/counts
tol 0
in x bool 2,2 : 1 1 1 1
arg part str counts
out int64 1 : 4
case int8/special/values
tol 0
in x int8 12 : 3 0 127 1 3 -128 0 2 127 1 2 3
arg part str values
out int8 6 : -128 0 1 2 3 127
case int8/special/counts
tol 0
in x int8 12 : 3 0 127 1 3 -128 0 2 127 1 2 3
arg part str counts
out int64 6 : 1 2 2 2 3 2
case int8/few-3x10/values
tol 0
in x int8 3,10 : 0 2 3 2 0 1 -128 1 2 127 3 3 1 3 0 3 0 1 127 127 2 127 1 0 2 2 0 0 1 127
arg part str values
out int8 6 : -128 0 1 2 3 127
case int8/few-3x10/counts
tol 0
in x int8 3,10 : 0 2 3 2 0 1 -128 1 2 127 3 3 1 3 0 3 0 1 127 127 2 127 1 0 2 2 0 0 1 127
arg part str counts
out int64 6 : 1 7 6 6 5 5
case int8/wide/values
tol 0
in x int8 40 : 127 -128 -9 75 -98 -71 -4 -22 17 -64 -53 76 44 -66 -95 64 -60 50 69 -77 -9 -22 39 1 35 -49 -41 -96 54 32 -92 64 -86 64 61 97 -66 63 -6 12
arg part str values
out int8 35 : -128 -98 -96 -95 -92 -86 -77 -71 -66 -64 -60 -53 -49 -41 -22 -9 -6 -4 1 12 17 32 35 39 44 50 54 61 63 64 69 75 76 97 127
case int8/wide/counts
tol 0
in x int8 40 : 127 -128 -9 75 -98 -71 -4 -22 17 -64 -53 76 44 -66 -95 64 -60 50 69 -77 -9 -22 39 1 35 -49 -41 -96 54 32 -92 64 -86 64 61 97 -66 63 -6 12
arg part str counts
out int64 35 : 1 1 1 1 1 1 1 1 2 1 1 1 1 1 2 2 1 1 1 1 1 1 1 1 1 1 1 1 1 3 1 1 1 1 1
case int8/one/values
tol 0
in x int8 1 : 3
arg part str values
out int8 1 : 3
case int8/one/counts
tol 0
in x int8 1 : 3
arg part str counts
out int64 1 : 1
case int8/empty/values
tol 0
in x int8 0 :
arg part str values
out int8 0 :
case int8/empty/counts
tol 0
in x int8 0 :
arg part str counts
out int64 0 :
case int8/scalar/values
tol 0
in x int8 - : 3
arg part str values
out int8 1 : 3
case int8/scalar/counts
tol 0
in x int8 - : 3
arg part str counts
out int64 1 : 1
case int8/2x0/values
tol 0
in x int8 2,0 :
arg part str values
out int8 0 :
case int8/2x0/counts
tol 0
in x int8 2,0 :
arg part str counts
out int64 0 :
case int8/same/values
tol 0
in x int8 2,2 : 1 1 1 1
arg part str values
out int8 1 : 1
case int8/same/counts
tol 0
in x int8 2,2 : 1 1 1 1
arg part str counts
out int64 1 : 4
case int64/special/values
tol 0
in x int64 12 : 3 0 9223372036854775807 1 3 -9223372036854775808 0 2 9223372036854775807 1 2 3
arg part str values
out int64 6 : -9223372036854775808 0 1 2 3 9223372036854775807
case int64/special/counts
tol 0
in x int64 12 : 3 0 9223372036854775807 1 3 -9223372036854775808 0 2 9223372036854775807 1 2 3
arg part str counts
out int64 6 : 1 2 2 2 3 2
case int64/few-3x10/values
tol 0
in x int64 3,10 : 3 3 2 3 -9223372036854775808 0 3 2 -9223372036854775808 9223372036854775807 1 3 1 1 3 9223372036854775807 -9223372036854775808 -9223372036854775808 3 -9223372036854775808 1 3 3 2 9223372036854775807 2 2 3 0 9223372036854775807
arg part str values
out int64 6 : -9223372036854775808 0 1 2 3 9223372036854775807
case int64/few-3x10/counts
tol 0
in x int64 3,10 : 3 3 2 3 -9223372036854775808 0 3 2 -9223372036854775808 9223372036854775807 1 3 1 1 3 9223372036854775807 -9223372036854775808 -9223372036854775808 3 -9223372036854775808 1 3 3 2 9223372036854775807 2 2 3 0 9223372036854775807
arg part str counts
out int64 6 : 5 2 4 5 10 4
case int64/wide/values
tol 0
in x int64 40 : 9223372036854775807 -9223372036854775808 -97 42 -66 -37 58 -68 77 -58 -71 84 50 35 45 -62 -69 62 75 -5 88 13 31 -1 73 -65 4 10 -23 90 -73 -55 12 -19 -49 68 42 -75 90 -89
arg part str values
out int64 38 : -9223372036854775808 -97 -89 -75 -73 -71 -69 -68 -66 -65 -62 -58 -55 -49 -37 -23 -19 -5 -1 4 10 12 13 31 35 42 45 50 58 62 68 73 75 77 84 88 90 9223372036854775807
case int64/wide/counts
tol 0
in x int64 40 : 9223372036854775807 -9223372036854775808 -97 42 -66 -37 58 -68 77 -58 -71 84 50 35 45 -62 -69 62 75 -5 88 13 31 -1 73 -65 4 10 -23 90 -73 -55 12 -19 -49 68 42 -75 90 -89
arg part str counts
out int64 38 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 2 1 1 1 1 1 1 1 1 1 1 2 1
case int64/one/values
tol 0
in x int64 1 : 3
arg part str values
out int64 1 : 3
case int64/one/counts
tol 0
in x int64 1 : 3
arg part str counts
out int64 1 : 1
case int64/empty/values
tol 0
in x int64 0 :
arg part str values
out int64 0 :
case int64/empty/counts
tol 0
in x int64 0 :
arg part str counts
out int64 0 :
case int64/scalar/values
tol 0
in x int64 - : 3
arg part str values
out int64 1 : 3
case int64/scalar/counts
tol 0
in x int64 - : 3
arg part str counts
out int64 1 : 1
case int64/2x0/values
tol 0
in x int64 2,0 :
arg part str values
out int64 0 :
case int64/2x0/counts
tol 0
in x int64 2,0 :
arg part str counts
out int64 0 :
case int64/same/values
tol 0
in x int64 2,2 : 1 1 1 1
arg part str values
out int64 1 : 1
case int64/same/counts
tol 0
in x int64 2,2 : 1 1 1 1
arg part str counts
out int64 1 : 4
case uint8/special/values
tol 0
in x uint8 12 : 3 0 255 1 3 0 0 2 255 1 2 3
arg part str values
out uint8 5 : 0 1 2 3 255
case uint8/special/counts
tol 0
in x uint8 12 : 3 0 255 1 3 0 0 2 255 1 2 3
arg part str counts
out int64 5 : 3 2 2 3 2
case uint8/few-3x10/values
tol 0
in x uint8 3,10 : 0 2 1 255 0 0 0 3 2 255 3 3 2 0 1 3 3 0 255 255 2 0 2 2 2 3 255 255 255 1
arg part str values
out uint8 5 : 0 1 2 3 255
case uint8/few-3x10/counts
tol 0
in x uint8 3,10 : 0 2 1 255 0 0 0 3 2 255 3 3 2 0 1 3 3 0 255 255 2 0 2 2 2 3 255 255 255 1
arg part str counts
out int64 5 : 7 3 7 6 7
case uint8/wide/values
tol 0
in x uint8 40 : 255 0 100 86 44 89 21 27 94 25 31 66 43 61 87 24 91 53 83 29 76 83 30 12 25 68 53 64 9 64 26 91 9 66 95 67 29 34 61 56
arg part str values
out uint8 31 : 0 9 12 21 24 25 26 27 29 30 31 34 43 44 53 56 61 64 66 67 68 76 83 86 87 89 91 94 95 100 255
case uint8/wide/counts
tol 0
in x uint8 40 : 255 0 100 86 44 89 21 27 94 25 31 66 43 61 87 24 91 53 83 29 76 83 30 12 25 68 53 64 9 64 26 91 9 66 95 67 29 34 61 56
arg part str counts
out int64 31 : 1 2 1 1 1 2 1 1 2 1 1 1 1 1 2 1 2 2 2 1 1 1 2 1 1 1 2 1 1 1 1
case uint8/one/values
tol 0
in x uint8 1 : 3
arg part str values
out uint8 1 : 3
case uint8/one/counts
tol 0
in x uint8 1 : 3
arg part str counts
out int64 1 : 1
case uint8/empty/values
tol 0
in x uint8 0 :
arg part str values
out uint8 0 :
case uint8/empty/counts
tol 0
in x uint8 0 :
arg part str counts
out int64 0 :
case uint8/scalar/values
tol 0
in x uint8 - : 3
arg part str values
out uint8 1 : 3
case uint8/scalar/counts
tol 0
in x uint8 - : 3
arg part str counts
out int64 1 : 1
case uint8/2x0/values
tol 0
in x uint8 2,0 :
arg part str values
out uint8 0 :
case uint8/2x0/counts
tol 0
in x uint8 2,0 :
arg part str counts
out int64 0 :
case uint8/same/values
tol 0
in x uint8 2,2 : 1 1 1 1
arg part str values
out uint8 1 : 1
case uint8/same/counts
tol 0
in x uint8 2,2 : 1 1 1 1
arg part str counts
out int64 1 : 4
case uint64/special/values
tol 0
in x uint64 12 : 3 0 18446744073709551615 1 3 0 0 2 18446744073709551615 1 2 3
arg part str values
out uint64 5 : 0 1 2 3 18446744073709551615
case uint64/special/counts
tol 0
in x uint64 12 : 3 0 18446744073709551615 1 3 0 0 2 18446744073709551615 1 2 3
arg part str counts
out int64 5 : 3 2 2 3 2
case uint64/few-3x10/values
tol 0
in x uint64 3,10 : 1 3 0 2 0 3 0 3 2 18446744073709551615 1 18446744073709551615 3 3 18446744073709551615 2 3 2 18446744073709551615 0 0 0 2 2 2 0 1 1 0 2
arg part str values
out uint64 5 : 0 1 2 3 18446744073709551615
case uint64/few-3x10/counts
tol 0
in x uint64 3,10 : 1 3 0 2 0 3 0 3 2 18446744073709551615 1 18446744073709551615 3 3 18446744073709551615 2 3 2 18446744073709551615 0 0 0 2 2 2 0 1 1 0 2
arg part str counts
out int64 5 : 8 4 8 6 4
case uint64/wide/values
tol 0
in x uint64 40 : 18446744073709551615 0 79 59 90 100 43 10 27 30 36 87 21 31 58 61 74 46 55 14 57 57 63 25 71 41 71 87 62 2 100 60 89 2 75 98 57 95 68 40
arg part str values
out uint64 34 : 0 2 10 14 21 25 27 30 31 36 40 41 43 46 55 57 58 59 60 61 62 63 68 71 74 75 79 87 89 90 95 98 100 18446744073709551615
case uint64/wide/counts
tol 0
in x uint64 40 : 18446744073709551615 0 79 59 90 100 43 10 27 30 36 87 21 31 58 61 74 46 55 14 57 57 63 25 71 41 71 87 62 2 100 60 89 2 75 98 57 95 68 40
arg part str counts
out int64 34 : 1 2 1 1 1 1 1 1 1 1 1 1 1 1 1 3 1 1 1 1 1 1 1 2 1 1 1 2 1 1 1 1 2 1
case uint64/one/values
tol 0
in x uint64 1 : 3
arg part str values
out uint64 1 : 3
case uint64/one/counts
tol 0
in x uint64 1 : 3
arg part str counts
out int64 1 : 1
case uint64/empty/values
tol 0
in x uint64 0 :
arg part str values
out uint64 0 :
case uint64/empty/counts
tol 0
in x uint64 0 :
arg part str counts
out int64 0 :
case uint64/scalar/values
tol 0
in x uint64 - : 3
arg part str values
out uint64 1 : 3
case uint64/scalar/counts
tol 0
in x uint64 - : 3
arg part str counts
out int64 1 : 1
case uint64/2x0/values
tol 0
in x uint64 2,0 :
arg part str values
out uint64 0 :
case uint64/2x0/counts
tol 0
in x uint64 2,0 :
arg part str counts
out int64 0 :
case uint64/same/values
tol 0
in x uint64 2,2 : 1 1 1 1
arg part str values
out uint64 1 : 1
case uint64/same/counts
tol 0
in x uint64 2,2 : 1 1 1 1
arg part str counts
out int64 1 : 4
case float32/special/values
tol 0
in x float32 14 : 40200000 80000000 00000000 7fc00000 bfc00000 7f800000 40200000 ff800000 00000000 80000000 7fc00000 3a83126f bfc00000 40e00000
arg part str values
out float32 9 : ff800000 bfc00000 80000000 3a83126f 40200000 40e00000 7f800000 7fc00000 7fc00000
case float32/special/counts
tol 0
in x float32 14 : 40200000 80000000 00000000 7fc00000 bfc00000 7f800000 40200000 ff800000 00000000 80000000 7fc00000 3a83126f bfc00000 40e00000
arg part str counts
out int64 9 : 1 2 4 1 2 1 1 1 1
case float32/few-3x10/values
tol 0
in x float32 3,10 : 7fc00000 00000000 80000000 bfc00000 40200000 00000000 80000000 7fc00000 80000000 bfc00000 80000000 7fc00000 7f800000 40200000 80000000 00000000 7fc00000 3a83126f 3a83126f 00000000 40200000 40e00000 40200000 7f800000 bfc00000 00000000 80000000 7fc00000 80000000 7fc00000
arg part str values
out float32 12 : bfc00000 00000000 3a83126f 40200000 40e00000 7f800000 7fc00000 7fc00000 7fc00000 7fc00000 7fc00000 7fc00000
case float32/few-3x10/counts
tol 0
in x float32 3,10 : 7fc00000 00000000 80000000 bfc00000 40200000 00000000 80000000 7fc00000 80000000 bfc00000 80000000 7fc00000 7f800000 40200000 80000000 00000000 7fc00000 3a83126f 3a83126f 00000000 40200000 40e00000 40200000 7f800000 bfc00000 00000000 80000000 7fc00000 80000000 7fc00000
arg part str counts
out int64 12 : 3 12 2 4 1 2 1 1 1 1 1 1
case float32/wide/values
tol 0
in x float32 40 : 3f2fce61 3dde8c45 3f336a0c be2072cf bfc01a28 bfb100c3 bf821732 bedd485c 3fc464cc 3fa7c998 3ffe638d bfdc4069 3f53c214 be275bb7 be394b1b bf4a70fa 3e8bb6dd bc5742d0 bfd6b0f4 3f477b5c 3f525d99 3ebcf8a1 3e4ffe2c 3fc3cb6a 3f5fcdf6 bf8f9df1 3ed5ee22 3ef9803b be293463 3fa64f47 3fde8319 bff34f2b 3ff570aa 3fa10bd7 bff9ad7d 3ff23d9a 3f72a2dd 3f7f9310 3f0b251f bf92770b
arg part str values
out float32 40 : bff9ad7d bff34f2b bfdc4069 bfd6b0f4 bfc01a28 bfb100c3 bf92770b bf8f9df1 bf821732 bf4a70fa bedd485c be394b1b be293463 be275bb7 be2072cf bc5742d0 3dde8c45 3e4ffe2c 3e8bb6dd 3ebcf8a1 3ed5ee22 3ef9803b 3f0b251f 3f2fce61 3f336a0c 3f477b5c 3f525d99 3f53c214 3f5fcdf6 3f72a2dd 3f7f9310 3fa10bd7 3fa64f47 3fa7c998 3fc3cb6a 3fc464cc 3fde8319 3ff23d9a 3ff570aa 3ffe638d
case float32/wide/counts
tol 0
in x float32 40 : 3f2fce61 3dde8c45 3f336a0c be2072cf bfc01a28 bfb100c3 bf821732 bedd485c 3fc464cc 3fa7c998 3ffe638d bfdc4069 3f53c214 be275bb7 be394b1b bf4a70fa 3e8bb6dd bc5742d0 bfd6b0f4 3f477b5c 3f525d99 3ebcf8a1 3e4ffe2c 3fc3cb6a 3f5fcdf6 bf8f9df1 3ed5ee22 3ef9803b be293463 3fa64f47 3fde8319 bff34f2b 3ff570aa 3fa10bd7 bff9ad7d 3ff23d9a 3f72a2dd 3f7f9310 3f0b251f bf92770b
arg part str counts
out int64 40 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case float32/one/values
tol 0
in x float32 1 : 40200000
arg part str values
out float32 1 : 40200000
case float32/one/counts
tol 0
in x float32 1 : 40200000
arg part str counts
out int64 1 : 1
case float32/empty/values
tol 0
in x float32 0 :
arg part str values
out float32 0 :
case float32/empty/counts
tol 0
in x float32 0 :
arg part str counts
out int64 0 :
case float32/scalar/values
tol 0
in x float32 - : 40200000
arg part str values
out float32 1 : 40200000
case float32/scalar/counts
tol 0
in x float32 - : 40200000
arg part str counts
out int64 1 : 1
case float32/2x0/values
tol 0
in x float32 2,0 :
arg part str values
out float32 0 :
case float32/2x0/counts
tol 0
in x float32 2,0 :
arg part str counts
out int64 0 :
case float32/same/values
tol 0
in x float32 2,2 : 3f800000 3f800000 3f800000 3f800000
arg part str values
out float32 1 : 3f800000
case float32/same/counts
tol 0
in x float32 2,2 : 3f800000 3f800000 3f800000 3f800000
arg part str counts
out int64 1 : 4
case float64/special/values
tol 0
in x float64 14 : 4004000000000000 8000000000000000 0000000000000000 7ff8000000000000 bff8000000000000 7ff0000000000000 4004000000000000 fff0000000000000 0000000000000000 8000000000000000 7ff8000000000000 3f50624dd2f1a9fc bff8000000000000 401c000000000000
arg part str values
out float64 9 : fff0000000000000 bff8000000000000 8000000000000000 3f50624dd2f1a9fc 4004000000000000 401c000000000000 7ff0000000000000 7ff8000000000000 7ff8000000000000
case float64/special/counts
tol 0
in x float64 14 : 4004000000000000 8000000000000000 0000000000000000 7ff8000000000000 bff8000000000000 7ff0000000000000 4004000000000000 fff0000000000000 0000000000000000 8000000000000000 7ff8000000000000 3f50624dd2f1a9fc bff8000000000000 401c000000000000
arg part str counts
out int64 9 : 1 2 4 1 2 1 1 1 1
case float64/few-3x10/values
tol 0
in x float64 3,10 : 0000000000000000 3f50624dd2f1a9fc bff8000000000000 7ff0000000000000 7ff8000000000000 bff8000000000000 bff8000000000000 8000000000000000 bff8000000000000 7ff8000000000000 8000000000000000 bff8000000000000 401c000000000000 4004000000000000 fff0000000000000 7ff8000000000000 3f50624dd2f1a9fc 0000000000000000 bff8000000000000 8000000000000000 4004000000000000 4004000000000000 bff8000000000000 8000000000000000 4004000000000000 7ff8000000000000 8000000000000000 fff0000000000000 4004000000000000 fff0000000000000
arg part str values
out float64 11 : fff0000000000000 bff8000000000000 0000000000000000 3f50624dd2f1a9fc 4004000000000000 401c000000000000 7ff0000000000000 7ff8000000000000 7ff8000000000000 7ff8000000000000 7ff8000000000000
case float64/few-3x10/counts
tol 0
in x float64 3,10 : 0000000000000000 3f50624dd2f1a9fc bff8000000000000 7ff0000000000000 7ff8000000000000 bff8000000000000 bff8000000000000 8000000000000000 bff8000000000000 7ff8000000000000 8000000000000000 bff8000000000000 401c000000000000 4004000000000000 fff0000000000000 7ff8000000000000 3f50624dd2f1a9fc 0000000000000000 bff8000000000000 8000000000000000 4004000000000000 4004000000000000 bff8000000000000 8000000000000000 4004000000000000 7ff8000000000000 8000000000000000 fff0000000000000 4004000000000000 fff0000000000000
arg part str counts
out int64 11 : 3 7 7 2 5 1 1 1 1 1 1
case float64/wide/values
tol 0
in x float64 40 : 3fee141506361004 bfe447e6f04411dc bfe953568c12a650 3ff3438a4e44a0fa 3fe0123926aae530 3fc55d6c7dc70250 3ff84f8a6a21de92 bffe1fef3b946e76 bff6a579acd0dd14 bffae5c1a3ee16b0 bfef44408eafcc3c bfd5768b3f061630 3f97271e9fed6c80 3fde29789b6006b8 3fef4a94bd39ad00 bfebe6f08cfd9b20 3fb3cb182718c800 3fe2a74348f37d04 3ff84f2c86454f52 bfe884a448358558 bfdb8f2e41f5f5e0 3fc14234a7107b80 bfeeb11dde9eecf8 bff55f8621cfa770 bfe8baf658171804 3fee695aa294938c bff7dd30b1631e2a bff2429a335ad3ac bfc219dc38e1c850 3fe23ef6aa782c94 bfc352ae1a94b240 bff265574d46087c bff6f7c515210452 bff7472794e87914 3fe7f849561c8de4 bffd526b3109db9c bff5c0fcb1e467ce bff5e5760e98cc44 bff9f48b92b70a5c bfed70d499587b5c
arg part str values
out float64 40 : bffe1fef3b946e76 bffd526b3109db9c bffae5c1a3ee16b0 bff9f48b92b70a5c bff7dd30b1631e2a bff7472794e87914 bff6f7c515210452 bff6a579acd0dd14 bff5e5760e98cc44 bff5c0fcb1e467ce bff55f8621cfa770 bff265574d46087c bff2429a335ad3ac bfef44408eafcc3c bfeeb11dde9eecf8 bfed70d499587b5c bfebe6f08cfd9b20 bfe953568c12a650 bfe8baf658171804 bfe884a448358558 bfe447e6f04411dc bfdb8f2e41f5f5e0 bfd5768b3f061630 bfc352ae1a94b240 bfc219dc38e1c850 3f97271e9fed6c80 3fb3cb182718c800 3fc14234a7107b80 3fc55d6c7dc70250 3fde29789b6006b8 3fe0123926aae530 3fe23ef6aa782c94 3fe2a74348f37d04 3fe7f849561c8de4 3fee141506361004 3fee695aa294938c 3fef4a94bd39ad00 3ff3438a4e44a0fa 3ff84f2c86454f52 3ff84f8a6a21de92
case float64/wide/counts
tol 0
in x float64 40 : 3fee141506361004 bfe447e6f04411dc bfe953568c12a650 3ff3438a4e44a0fa 3fe0123926aae530 3fc55d6c7dc70250 3ff84f8a6a21de92 bffe1fef3b946e76 bff6a579acd0dd14 bffae5c1a3ee16b0 bfef44408eafcc3c bfd5768b3f061630 3f97271e9fed6c80 3fde29789b6006b8 3fef4a94bd39ad00 bfebe6f08cfd9b20 3fb3cb182718c800 3fe2a74348f37d04 3ff84f2c86454f52 bfe884a448358558 bfdb8f2e41f5f5e0 3fc14234a7107b80 bfeeb11dde9eecf8 bff55f8621cfa770 bfe8baf658171804 3fee695aa294938c bff7dd30b1631e2a bff2429a335ad3ac bfc219dc38e1c850 3fe23ef6aa782c94 bfc352ae1a94b240 bff265574d46087c bff6f7c515210452 bff7472794e87914 3fe7f849561c8de4 bffd526b3109db9c bff5c0fcb1e467ce bff5e5760e98cc44 bff9f48b92b70a5c bfed70d499587b5c
arg part str counts
out int64 40 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case float64/one/values
tol 0
in x float64 1 : 4004000000000000
arg part str values
out float64 1 : 4004000000000000
case float64/one/counts
tol 0
in x float64 1 : 4004000000000000
arg part str counts
out int64 1 : 1
case float64/empty/values
tol 0
in x float64 0 :
arg part str values
out float64 0 :
case float64/empty/counts
tol 0
in x float64 0 :
arg part str counts
out int64 0 :
case float64/scalar/values
tol 0
in x float64 - : 4004000000000000
arg part str values
out float64 1 : 4004000000000000
case float64/scalar/counts
tol 0
in x float64 - : 4004000000000000
arg part str counts
out int64 1 : 1
case float64/2x0/values
tol 0
in x float64 2,0 :
arg part str values
out float64 0 :
case float64/2x0/counts
tol 0
in x float64 2,0 :
arg part str counts
out int64 0 :
case float64/same/values
tol 0
in x float64 2,2 : 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000
arg part str values
out float64 1 : 3ff0000000000000
case float64/same/counts
tol 0
in x float64 2,2 : 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000
arg part str counts
out int64 1 : 4
"""
