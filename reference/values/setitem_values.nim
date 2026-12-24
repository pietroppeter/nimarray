## NumPy's values for `setitem`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const setitemCases* = """
nimarray-reference 1
numpy 2.5.5
function setitem
case float64/3x4/1=4
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str 1
in value float64 4 : bfefaa12d05bb7e4 bff7914c614a2d82 bfe19360441b6a98 bffcdea5ef167ace
out float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bfefaa12d05bb7e4 bff7914c614a2d82 bfe19360441b6a98 bffcdea5ef167ace 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
case float64/3x4/^1=4
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str ^1
in value float64 4 : bfefaa12d05bb7e4 bff7914c614a2d82 bfe19360441b6a98 bffcdea5ef167ace
out float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c bfefaa12d05bb7e4 bff7914c614a2d82 bfe19360441b6a98 bffcdea5ef167ace
case float64/3x4/_=4
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str _
in value float64 4 : bfefaa12d05bb7e4 bff7914c614a2d82 bfe19360441b6a98 bffcdea5ef167ace
out float64 3,4 : bfefaa12d05bb7e4 bff7914c614a2d82 bfe19360441b6a98 bffcdea5ef167ace bfefaa12d05bb7e4 bff7914c614a2d82 bfe19360441b6a98 bffcdea5ef167ace bfefaa12d05bb7e4 bff7914c614a2d82 bfe19360441b6a98 bffcdea5ef167ace
case float64/3x4/0..1,1..2=2x2
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str 0..1,1..2
in value float64 2,2 : 3ff80af5ec662078 3fe151ad2d0b8adc bff9d467903cd98c bfc48da7f9b57890
out float64 3,4 : bff468d097aa1032 3ff80af5ec662078 3fe151ad2d0b8adc 3f9a992812f2b400 bff0b61de2b7da82 bff9d467903cd98c bfc48da7f9b57890 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
case float64/3x4/_|2,2..^1=2x2
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str _|2,2..^1
in value float64 2,2 : 3ff80af5ec662078 3fe151ad2d0b8adc bff9d467903cd98c bfc48da7f9b57890
out float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 3ff80af5ec662078 3fe151ad2d0b8adc bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bff9d467903cd98c bfc48da7f9b57890
case float64/3x4/_,1..2=3x1
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str _,1..2
in value float64 3,1 : 3ff0501f550ffa42 3fe8b8ffe8f9dbd0 3ff0effcf33e723c
out float64 3,4 : bff468d097aa1032 3ff0501f550ffa42 3ff0501f550ffa42 3f9a992812f2b400 bff0b61de2b7da82 3fe8b8ffe8f9dbd0 3fe8b8ffe8f9dbd0 3ffc55c085a0b73c 3ff0de0ff85dab4c 3ff0effcf33e723c 3ff0effcf33e723c bfe257f9216259f8
case float64/3x4/_|-1=4
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str _|-1
in value float64 4 : bfefaa12d05bb7e4 bff7914c614a2d82 bfe19360441b6a98 bffcdea5ef167ace
out float64 3,4 : bfefaa12d05bb7e4 bff7914c614a2d82 bfe19360441b6a98 bffcdea5ef167ace bfefaa12d05bb7e4 bff7914c614a2d82 bfe19360441b6a98 bffcdea5ef167ace bfefaa12d05bb7e4 bff7914c614a2d82 bfe19360441b6a98 bffcdea5ef167ace
case float64/3x4/1,2=number
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str 1,2
arg value int 7
out float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 401c000000000000 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
case float64/3x4/_,0=number
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str _,0
arg value int 7
out float64 3,4 : 401c000000000000 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 401c000000000000 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 401c000000000000 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
case float64/3x4/0..1=number
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str 0..1
arg value int 7
out float64 3,4 : 401c000000000000 401c000000000000 401c000000000000 401c000000000000 401c000000000000 401c000000000000 401c000000000000 401c000000000000 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
case float64/3x4/^1,_|2=number
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str ^1,_|2
arg value int 7
out float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 401c000000000000 3fcb917d734fcf50 401c000000000000 bfe257f9216259f8
case float64/3x4/_=number
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str _
arg value int 7
out float64 3,4 : 401c000000000000 401c000000000000 401c000000000000 401c000000000000 401c000000000000 401c000000000000 401c000000000000 401c000000000000 401c000000000000 401c000000000000 401c000000000000 401c000000000000
case float64/3x4/1..0=number
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str 1..0
arg value int 7
out float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
case float64/3x4/_,^1=3
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str _,^1
in value float64 3 : 3ff0501f550ffa42 3fe8b8ffe8f9dbd0 3ff0effcf33e723c
out float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3ff0501f550ffa42 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3fe8b8ffe8f9dbd0 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 3ff0effcf33e723c
case float64/3x4/2..0|-1,0=3
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str 2..0|-1,0
in value float64 3 : 3ff0501f550ffa42 3fe8b8ffe8f9dbd0 3ff0effcf33e723c
out float64 3,4 : 3ff0effcf33e723c 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 3fe8b8ffe8f9dbd0 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0501f550ffa42 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
case float64/3x4/1.._,_..1=2x2
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str 1.._,_..1
in value float64 2,2 : 3ff80af5ec662078 3fe151ad2d0b8adc bff9d467903cd98c bfc48da7f9b57890
out float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 3ff80af5ec662078 3fe151ad2d0b8adc bfc6c2ddda467690 3ffc55c085a0b73c bff9d467903cd98c bfc48da7f9b57890 bfed33d6f0e238f8 bfe257f9216259f8
case float64/3x4/_..^2=number
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str _..^2
arg value int 7
out float64 3,4 : 401c000000000000 401c000000000000 401c000000000000 401c000000000000 401c000000000000 401c000000000000 401c000000000000 401c000000000000 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
case float64/3x4/_..0|-1,3=3
tol 0
in x float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3f9a992812f2b400 bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3ffc55c085a0b73c 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 bfe257f9216259f8
arg index str _..0|-1,3
in value float64 3 : 3ff0501f550ffa42 3fe8b8ffe8f9dbd0 3ff0effcf33e723c
out float64 3,4 : bff468d097aa1032 3fcb241f4b5c3170 bfde7c95f4dc0420 3ff0effcf33e723c bff0b61de2b7da82 bfec1d11c993c744 bfc6c2ddda467690 3fe8b8ffe8f9dbd0 3ff0de0ff85dab4c 3fcb917d734fcf50 bfed33d6f0e238f8 3ff0501f550ffa42
case int16/3x4/1=4
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str 1
in value int16 4 : 32767 -32768 17 -100
out int16 3,4 : 32767 -32768 -92 -89 32767 -32768 17 -100 -21 -65 -7 93
case int16/3x4/^1=4
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str ^1
in value int16 4 : 32767 -32768 17 -100
out int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 32767 -32768 17 -100
case int16/3x4/_=4
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str _
in value int16 4 : 32767 -32768 17 -100
out int16 3,4 : 32767 -32768 17 -100 32767 -32768 17 -100 32767 -32768 17 -100
case int16/3x4/0..1,1..2=2x2
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str 0..1,1..2
in value int16 2,2 : 32767 -32768 59 -80
out int16 3,4 : 32767 32767 -32768 -89 -99 59 -80 -47 -21 -65 -7 93
case int16/3x4/_|2,2..^1=2x2
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str _|2,2..^1
in value int16 2,2 : 32767 -32768 59 -80
out int16 3,4 : 32767 -32768 32767 -32768 -99 -15 91 -47 -21 -65 59 -80
case int16/3x4/_,1..2=3x1
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str _,1..2
in value int16 3,1 : 32767 -32768 42
out int16 3,4 : 32767 32767 32767 -89 -99 -32768 -32768 -47 -21 42 42 93
case int16/3x4/_|-1=4
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str _|-1
in value int16 4 : 32767 -32768 17 -100
out int16 3,4 : 32767 -32768 17 -100 32767 -32768 17 -100 32767 -32768 17 -100
case int16/3x4/1,2=number
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str 1,2
arg value int 7
out int16 3,4 : 32767 -32768 -92 -89 -99 -15 7 -47 -21 -65 -7 93
case int16/3x4/_,0=number
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str _,0
arg value int 7
out int16 3,4 : 7 -32768 -92 -89 7 -15 91 -47 7 -65 -7 93
case int16/3x4/0..1=number
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str 0..1
arg value int 7
out int16 3,4 : 7 7 7 7 7 7 7 7 -21 -65 -7 93
case int16/3x4/^1,_|2=number
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str ^1,_|2
arg value int 7
out int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 7 -65 7 93
case int16/3x4/_=number
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str _
arg value int 7
out int16 3,4 : 7 7 7 7 7 7 7 7 7 7 7 7
case int16/3x4/1..0=number
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str 1..0
arg value int 7
out int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
case int16/3x4/_,^1=3
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str _,^1
in value int16 3 : 32767 -32768 42
out int16 3,4 : 32767 -32768 -92 32767 -99 -15 91 -32768 -21 -65 -7 42
case int16/3x4/2..0|-1,0=3
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str 2..0|-1,0
in value int16 3 : 32767 -32768 42
out int16 3,4 : 42 -32768 -92 -89 -32768 -15 91 -47 32767 -65 -7 93
case int16/3x4/1.._,_..1=2x2
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str 1.._,_..1
in value int16 2,2 : 32767 -32768 59 -80
out int16 3,4 : 32767 -32768 -92 -89 32767 -32768 91 -47 59 -80 -7 93
case int16/3x4/_..^2=number
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str _..^2
arg value int 7
out int16 3,4 : 7 7 7 7 7 7 7 7 -21 -65 -7 93
case int16/3x4/_..0|-1,3=3
tol 0
in x int16 3,4 : 32767 -32768 -92 -89 -99 -15 91 -47 -21 -65 -7 93
arg index str _..0|-1,3
in value int16 3 : 32767 -32768 42
out int16 3,4 : 32767 -32768 -92 42 -99 -15 91 -32768 -21 -65 -7 32767
case uint8/3x4/1=4
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str 1
in value uint8 4 : 255 0 2 78
out uint8 3,4 : 255 0 69 46 255 0 2 78 79 19 76 100
case uint8/3x4/^1=4
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str ^1
in value uint8 4 : 255 0 2 78
out uint8 3,4 : 255 0 69 46 43 12 21 52 255 0 2 78
case uint8/3x4/_=4
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str _
in value uint8 4 : 255 0 2 78
out uint8 3,4 : 255 0 2 78 255 0 2 78 255 0 2 78
case uint8/3x4/0..1,1..2=2x2
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str 0..1,1..2
in value uint8 2,2 : 255 0 44 6
out uint8 3,4 : 255 255 0 46 43 44 6 52 79 19 76 100
case uint8/3x4/_|2,2..^1=2x2
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str _|2,2..^1
in value uint8 2,2 : 255 0 44 6
out uint8 3,4 : 255 0 255 0 43 12 21 52 79 19 44 6
case uint8/3x4/_,1..2=3x1
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str _,1..2
in value uint8 3,1 : 255 0 61
out uint8 3,4 : 255 255 255 46 43 0 0 52 79 61 61 100
case uint8/3x4/_|-1=4
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str _|-1
in value uint8 4 : 255 0 2 78
out uint8 3,4 : 255 0 2 78 255 0 2 78 255 0 2 78
case uint8/3x4/1,2=number
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str 1,2
arg value int 7
out uint8 3,4 : 255 0 69 46 43 12 7 52 79 19 76 100
case uint8/3x4/_,0=number
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str _,0
arg value int 7
out uint8 3,4 : 7 0 69 46 7 12 21 52 7 19 76 100
case uint8/3x4/0..1=number
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str 0..1
arg value int 7
out uint8 3,4 : 7 7 7 7 7 7 7 7 79 19 76 100
case uint8/3x4/^1,_|2=number
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str ^1,_|2
arg value int 7
out uint8 3,4 : 255 0 69 46 43 12 21 52 7 19 7 100
case uint8/3x4/_=number
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str _
arg value int 7
out uint8 3,4 : 7 7 7 7 7 7 7 7 7 7 7 7
case uint8/3x4/1..0=number
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str 1..0
arg value int 7
out uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
case uint8/3x4/_,^1=3
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str _,^1
in value uint8 3 : 255 0 61
out uint8 3,4 : 255 0 69 255 43 12 21 0 79 19 76 61
case uint8/3x4/2..0|-1,0=3
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str 2..0|-1,0
in value uint8 3 : 255 0 61
out uint8 3,4 : 61 0 69 46 0 12 21 52 255 19 76 100
case uint8/3x4/1.._,_..1=2x2
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str 1.._,_..1
in value uint8 2,2 : 255 0 44 6
out uint8 3,4 : 255 0 69 46 255 0 21 52 44 6 76 100
case uint8/3x4/_..^2=number
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str _..^2
arg value int 7
out uint8 3,4 : 7 7 7 7 7 7 7 7 79 19 76 100
case uint8/3x4/_..0|-1,3=3
tol 0
in x uint8 3,4 : 255 0 69 46 43 12 21 52 79 19 76 100
arg index str _..0|-1,3
in value uint8 3 : 255 0 61
out uint8 3,4 : 255 0 69 61 43 12 21 0 79 19 76 255
case bool/3x4/1=4
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str 1
in value bool 4 : 1 1 1 1
out bool 3,4 : 0 1 1 1 1 1 1 1 0 1 0 1
case bool/3x4/^1=4
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str ^1
in value bool 4 : 1 1 1 1
out bool 3,4 : 0 1 1 1 1 1 1 0 1 1 1 1
case bool/3x4/_=4
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str _
in value bool 4 : 1 1 1 1
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case bool/3x4/0..1,1..2=2x2
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str 0..1,1..2
in value bool 2,2 : 1 1 1 1
out bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
case bool/3x4/_|2,2..^1=2x2
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str _|2,2..^1
in value bool 2,2 : 1 1 1 1
out bool 3,4 : 0 1 1 1 1 1 1 0 0 1 1 1
case bool/3x4/_,1..2=3x1
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str _,1..2
in value bool 3,1 : 0 1 1
out bool 3,4 : 0 0 0 1 1 1 1 0 0 1 1 1
case bool/3x4/_|-1=4
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str _|-1
in value bool 4 : 1 1 1 1
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case bool/3x4/1,2=number
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str 1,2
arg value bool 1
out bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
case bool/3x4/_,0=number
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str _,0
arg value bool 1
out bool 3,4 : 1 1 1 1 1 1 1 0 1 1 0 1
case bool/3x4/0..1=number
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str 0..1
arg value bool 1
out bool 3,4 : 1 1 1 1 1 1 1 1 0 1 0 1
case bool/3x4/^1,_|2=number
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str ^1,_|2
arg value bool 1
out bool 3,4 : 0 1 1 1 1 1 1 0 1 1 1 1
case bool/3x4/_=number
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str _
arg value bool 1
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case bool/3x4/1..0=number
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str 1..0
arg value bool 1
out bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
case bool/3x4/_,^1=3
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str _,^1
in value bool 3 : 0 1 1
out bool 3,4 : 0 1 1 0 1 1 1 1 0 1 0 1
case bool/3x4/2..0|-1,0=3
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str 2..0|-1,0
in value bool 3 : 0 1 1
out bool 3,4 : 1 1 1 1 1 1 1 0 0 1 0 1
case bool/3x4/1.._,_..1=2x2
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str 1.._,_..1
in value bool 2,2 : 1 1 1 1
out bool 3,4 : 0 1 1 1 1 1 1 0 1 1 0 1
case bool/3x4/_..^2=number
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str _..^2
arg value bool 1
out bool 3,4 : 1 1 1 1 1 1 1 1 0 1 0 1
case bool/3x4/_..0|-1,3=3
tol 0
in x bool 3,4 : 0 1 1 1 1 1 1 0 0 1 0 1
arg index str _..0|-1,3
in value bool 3 : 0 1 1
out bool 3,4 : 0 1 1 1 1 1 1 1 0 1 0 0
case float32/3x4/1=0.3
tol 0
in x float32 3,4 : 3f01ed0c be56110e bf48e11e 3e8ae319 3fb8d12d bf05de62 3f481128 bf6d5bab bf5e236f 3e84d940 3dd3338f 3fdeb4b6
arg index str 1
arg value float 3fd3333333333333
out float32 3,4 : 3f01ed0c be56110e bf48e11e 3e8ae319 3e99999a 3e99999a 3e99999a 3e99999a bf5e236f 3e84d940 3dd3338f 3fdeb4b6
case float32/3x4/_,0=int8
tol 0
in x float32 3,4 : 3f01ed0c be56110e bf48e11e 3e8ae319 3fb8d12d bf05de62 3f481128 bf6d5bab bf5e236f 3e84d940 3dd3338f 3fdeb4b6
arg index str _,0
in value int8 3 : 127 -128 -97
out float32 3,4 : 42fe0000 be56110e bf48e11e 3e8ae319 c3000000 bf05de62 3f481128 bf6d5bab c2c20000 3e84d940 3dd3338f 3fdeb4b6
case int64/3x4/1=uint8
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -59 -69 55 -31 87 -33 -47 -35 86 53
arg index str 1
in value uint8 4 : 255 0 53 51
out int64 3,4 : 9223372036854775807 -9223372036854775808 -59 -69 255 0 53 51 -47 -35 86 53
"""
