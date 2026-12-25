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
case float32/scalar/a#0=number
tol 0
in x float32 - : 3fe9b3d1
arg index str a
in a bool - : 1
arg value int 7
out float32 - : 40e00000
case float32/scalar/a#0=each
tol 0
in x float32 - : 3fe9b3d1
arg index str a
in a bool - : 1
in value float32 1 : 3f9de2ea
out float32 - : 3f9de2ea
case float32/scalar/a#0=one
tol 0
in x float32 - : 3fe9b3d1
arg index str a
in a bool - : 1
in value float32 1 : bfe0db5d
out float32 - : bfe0db5d
case uint8/scalar/a#0=number
tol 0
in x uint8 - : 255
arg index str a
in a bool - : 1
arg value int 7
out uint8 - : 7
case uint8/scalar/a#0=each
tol 0
in x uint8 - : 255
arg index str a
in a bool - : 1
in value uint8 1 : 255
out uint8 - : 255
case uint8/scalar/a#0=one
tol 0
in x uint8 - : 255
arg index str a
in a bool - : 1
in value uint8 1 : 255
out uint8 - : 255
case bool/scalar/a#0=number
tol 0
in x bool - : 0
arg index str a
in a bool - : 1
arg value bool 1
out bool - : 1
case bool/scalar/a#0=each
tol 0
in x bool - : 0
arg index str a
in a bool - : 1
in value bool 1 : 0
out bool - : 0
case bool/scalar/a#0=one
tol 0
in x bool - : 0
arg index str a
in a bool - : 1
in value bool 1 : 1
out bool - : 1
case float32/scalar/a#1=number
tol 0
in x float32 - : 3fe9b3d1
arg index str a
in a bool - : 0
arg value int 7
out float32 - : 3fe9b3d1
case float32/scalar/a#1=each
tol 0
in x float32 - : 3fe9b3d1
arg index str a
in a bool - : 0
in value float32 0 :
out float32 - : 3fe9b3d1
case float32/scalar/a#1=one
tol 0
in x float32 - : 3fe9b3d1
arg index str a
in a bool - : 0
in value float32 1 : bfe0db5d
out float32 - : 3fe9b3d1
case uint8/scalar/a#1=number
tol 0
in x uint8 - : 255
arg index str a
in a bool - : 0
arg value int 7
out uint8 - : 255
case uint8/scalar/a#1=each
tol 0
in x uint8 - : 255
arg index str a
in a bool - : 0
in value uint8 0 :
out uint8 - : 255
case uint8/scalar/a#1=one
tol 0
in x uint8 - : 255
arg index str a
in a bool - : 0
in value uint8 1 : 255
out uint8 - : 255
case bool/scalar/a#1=number
tol 0
in x bool - : 0
arg index str a
in a bool - : 0
arg value bool 1
out bool - : 0
case bool/scalar/a#1=each
tol 0
in x bool - : 0
arg index str a
in a bool - : 0
in value bool 0 :
out bool - : 0
case bool/scalar/a#1=one
tol 0
in x bool - : 0
arg index str a
in a bool - : 0
in value bool 1 : 1
out bool - : 0
case float32/7/a#0=number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a bool 7 : 1 1 1 1 1 1 0
arg value int 7
out float32 7 : 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 bfda8508
case float32/7/a#0=each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a bool 7 : 1 1 1 1 1 1 0
in value float32 6 : 3f9de2ea bf998268 bf345aac bf725481 bfb219fe 3e8c7c3d
out float32 7 : 3f9de2ea bf998268 bf345aac bf725481 bfb219fe 3e8c7c3d bfda8508
case float32/7/a#0=one
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a bool 7 : 1 1 1 1 1 1 0
in value float32 1 : bfe0db5d
out float32 7 : bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfda8508
case uint8/7/a#0=number
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a bool 7 : 1 1 1 1 1 1 0
arg value int 7
out uint8 7 : 7 7 7 7 7 7 10
case uint8/7/a#0=each
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a bool 7 : 1 1 1 1 1 1 0
in value uint8 6 : 255 0 33 68 9 45
out uint8 7 : 255 0 33 68 9 45 10
case uint8/7/a#0=one
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a bool 7 : 1 1 1 1 1 1 0
in value uint8 1 : 255
out uint8 7 : 255 255 255 255 255 255 10
case bool/7/a#0=number
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a bool 7 : 1 1 1 1 1 1 0
arg value bool 1
out bool 7 : 1 1 1 1 1 1 1
case bool/7/a#0=each
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a bool 7 : 1 1 1 1 1 1 0
in value bool 6 : 0 0 1 0 1 1
out bool 7 : 0 0 1 0 1 1 1
case bool/7/a#0=one
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a bool 7 : 1 1 1 1 1 1 0
in value bool 1 : 1
out bool 7 : 1 1 1 1 1 1 1
case float32/7/a#1=number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a bool 7 : 0 0 0 0 0 0 0
arg value int 7
out float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
case float32/7/a#1=each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a bool 7 : 0 0 0 0 0 0 0
in value float32 0 :
out float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
case float32/7/a#1=one
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a bool 7 : 0 0 0 0 0 0 0
in value float32 1 : bfe0db5d
out float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
case uint8/7/a#1=number
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a bool 7 : 0 0 0 0 0 0 0
arg value int 7
out uint8 7 : 255 0 33 41 39 12 10
case uint8/7/a#1=each
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a bool 7 : 0 0 0 0 0 0 0
in value uint8 0 :
out uint8 7 : 255 0 33 41 39 12 10
case uint8/7/a#1=one
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a bool 7 : 0 0 0 0 0 0 0
in value uint8 1 : 255
out uint8 7 : 255 0 33 41 39 12 10
case bool/7/a#1=number
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a bool 7 : 0 0 0 0 0 0 0
arg value bool 1
out bool 7 : 1 0 0 1 1 0 1
case bool/7/a#1=each
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a bool 7 : 0 0 0 0 0 0 0
in value bool 0 :
out bool 7 : 1 0 0 1 1 0 1
case bool/7/a#1=one
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a bool 7 : 0 0 0 0 0 0 0
in value bool 1 : 1
out bool 7 : 1 0 0 1 1 0 1
case float32/7/a#2=number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a bool 7 : 1 1 1 1 1 1 1
arg value int 7
out float32 7 : 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000
case float32/7/a#2=each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a bool 7 : 1 1 1 1 1 1 1
in value float32 7 : 3ec8a03a 3fcf875a bf8b9a94 3f2638ed 3ebe0b68 3f7c2130 bfcb2c12
out float32 7 : 3ec8a03a 3fcf875a bf8b9a94 3f2638ed 3ebe0b68 3f7c2130 bfcb2c12
case float32/7/a#2=one
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a bool 7 : 1 1 1 1 1 1 1
in value float32 1 : bfe0db5d
out float32 7 : bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d
case uint8/7/a#2=number
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a bool 7 : 1 1 1 1 1 1 1
arg value int 7
out uint8 7 : 7 7 7 7 7 7 7
case uint8/7/a#2=each
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a bool 7 : 1 1 1 1 1 1 1
in value uint8 7 : 255 0 55 41 67 40 59
out uint8 7 : 255 0 55 41 67 40 59
case uint8/7/a#2=one
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a bool 7 : 1 1 1 1 1 1 1
in value uint8 1 : 255
out uint8 7 : 255 255 255 255 255 255 255
case bool/7/a#2=number
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a bool 7 : 1 1 1 1 1 1 1
arg value bool 1
out bool 7 : 1 1 1 1 1 1 1
case bool/7/a#2=each
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a bool 7 : 1 1 1 1 1 1 1
in value bool 7 : 0 1 1 0 1 0 1
out bool 7 : 0 1 1 0 1 0 1
case bool/7/a#2=one
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a bool 7 : 1 1 1 1 1 1 1
in value bool 1 : 1
out bool 7 : 1 1 1 1 1 1 1
case float32/7/a#3=number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a int64 4 : 2 0 0 -1
arg value int 7
out float32 7 : 40e00000 3ffe6292 40e00000 3e6107d3 3f8da072 bf30d295 40e00000
case float32/7/a#3=each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a int64 4 : 2 0 0 -1
in value float32 4 : bf964040 bfba1377 bf59352b 3f89d1e5
out float32 7 : bf59352b 3ffe6292 bf964040 3e6107d3 3f8da072 bf30d295 3f89d1e5
case float32/7/a#3=one
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a int64 4 : 2 0 0 -1
in value float32 1 : bfe0db5d
out float32 7 : bfe0db5d 3ffe6292 bfe0db5d 3e6107d3 3f8da072 bf30d295 bfe0db5d
case uint8/7/a#3=number
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a int64 4 : 2 0 0 -1
arg value int 7
out uint8 7 : 7 0 7 41 39 12 7
case uint8/7/a#3=each
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a int64 4 : 2 0 0 -1
in value uint8 4 : 255 0 95 97
out uint8 7 : 95 0 255 41 39 12 97
case uint8/7/a#3=one
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a int64 4 : 2 0 0 -1
in value uint8 1 : 255
out uint8 7 : 255 0 255 41 39 12 255
case bool/7/a#3=number
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a int64 4 : 2 0 0 -1
arg value bool 1
out bool 7 : 1 0 1 1 1 0 1
case bool/7/a#3=each
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a int64 4 : 2 0 0 -1
in value bool 4 : 1 0 1 0
out bool 7 : 1 0 1 1 1 0 0
case bool/7/a#3=one
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a int64 4 : 2 0 0 -1
in value bool 1 : 1
out bool 7 : 1 0 1 1 1 0 1
case float32/7/a#4=number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a int64 2,2 : 0 1 6 -7
arg value int 7
out float32 7 : 40e00000 40e00000 3f51aa2b 3e6107d3 3f8da072 bf30d295 40e00000
case float32/7/a#4=each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a int64 2,2 : 0 1 6 -7
in value float32 2,2 : 3f504689 bfe2ced4 bff05a41 3f9f4067
out float32 7 : 3f9f4067 bfe2ced4 3f51aa2b 3e6107d3 3f8da072 bf30d295 bff05a41
case float32/7/a#4=last
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a int64 2,2 : 0 1 6 -7
in value float32 2 : 3fab11a4 3fe41aca
out float32 7 : 3fe41aca 3fe41aca 3f51aa2b 3e6107d3 3f8da072 bf30d295 3fab11a4
case float32/7/a#4=one
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a int64 2,2 : 0 1 6 -7
in value float32 1 : bfe0db5d
out float32 7 : bfe0db5d bfe0db5d 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfe0db5d
case uint8/7/a#4=number
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a int64 2,2 : 0 1 6 -7
arg value int 7
out uint8 7 : 7 7 33 41 39 12 7
case uint8/7/a#4=each
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a int64 2,2 : 0 1 6 -7
in value uint8 2,2 : 255 0 89 69
out uint8 7 : 69 0 33 41 39 12 89
case uint8/7/a#4=last
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a int64 2,2 : 0 1 6 -7
in value uint8 2 : 255 0
out uint8 7 : 0 0 33 41 39 12 255
case uint8/7/a#4=one
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a int64 2,2 : 0 1 6 -7
in value uint8 1 : 255
out uint8 7 : 255 255 33 41 39 12 255
case bool/7/a#4=number
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a int64 2,2 : 0 1 6 -7
arg value bool 1
out bool 7 : 1 1 0 1 1 0 1
case bool/7/a#4=each
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a int64 2,2 : 0 1 6 -7
in value bool 2,2 : 1 1 1 0
out bool 7 : 0 1 0 1 1 0 1
case bool/7/a#4=last
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a int64 2,2 : 0 1 6 -7
in value bool 2 : 0 1
out bool 7 : 1 1 0 1 1 0 0
case bool/7/a#4=one
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a int64 2,2 : 0 1 6 -7
in value bool 1 : 1
out bool 7 : 1 1 0 1 1 0 1
case float32/7/a#5=number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a uint8 2 : 6 1
arg value int 7
out float32 7 : bfb7f953 40e00000 3f51aa2b 3e6107d3 3f8da072 bf30d295 40e00000
case float32/7/a#5=each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a uint8 2 : 6 1
in value float32 2 : 3f9649d8 bff05199
out float32 7 : bfb7f953 bff05199 3f51aa2b 3e6107d3 3f8da072 bf30d295 3f9649d8
case float32/7/a#5=one
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a uint8 2 : 6 1
in value float32 1 : bfe0db5d
out float32 7 : bfb7f953 bfe0db5d 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfe0db5d
case uint8/7/a#5=number
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a uint8 2 : 6 1
arg value int 7
out uint8 7 : 255 7 33 41 39 12 7
case uint8/7/a#5=each
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a uint8 2 : 6 1
in value uint8 2 : 255 0
out uint8 7 : 255 0 33 41 39 12 255
case uint8/7/a#5=one
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a uint8 2 : 6 1
in value uint8 1 : 255
out uint8 7 : 255 255 33 41 39 12 255
case bool/7/a#5=number
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a uint8 2 : 6 1
arg value bool 1
out bool 7 : 1 1 0 1 1 0 1
case bool/7/a#5=each
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a uint8 2 : 6 1
in value bool 2 : 1 0
out bool 7 : 1 0 0 1 1 0 1
case bool/7/a#5=one
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a uint8 2 : 6 1
in value bool 1 : 1
out bool 7 : 1 1 0 1 1 0 1
case float32/7/a#6=number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a int64 0 :
arg value int 7
out float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
case float32/7/a#6=each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a int64 0 :
in value float32 0 :
out float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
case float32/7/a#6=one
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a int64 0 :
in value float32 1 : bfe0db5d
out float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
case uint8/7/a#6=number
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a int64 0 :
arg value int 7
out uint8 7 : 255 0 33 41 39 12 10
case uint8/7/a#6=each
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a int64 0 :
in value uint8 0 :
out uint8 7 : 255 0 33 41 39 12 10
case uint8/7/a#6=one
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a
in a int64 0 :
in value uint8 1 : 255
out uint8 7 : 255 0 33 41 39 12 10
case bool/7/a#6=number
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a int64 0 :
arg value bool 1
out bool 7 : 1 0 0 1 1 0 1
case bool/7/a#6=each
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a int64 0 :
in value bool 0 :
out bool 7 : 1 0 0 1 1 0 1
case bool/7/a#6=one
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a int64 0 :
in value bool 1 : 1
out bool 7 : 1 0 0 1 1 0 1
case float32/7/new,a#7=number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str new,a
in a int64 2 : 3 1
arg value int 7
out float32 7 : bfb7f953 40e00000 3f51aa2b 40e00000 3f8da072 bf30d295 bfda8508
case float32/7/new,a#7=each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str new,a
in a int64 2 : 3 1
in value float32 1,2 : bfb8e72f 3e753796
out float32 7 : bfb7f953 3e753796 3f51aa2b bfb8e72f 3f8da072 bf30d295 bfda8508
case float32/7/new,a#7=last
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str new,a
in a int64 2 : 3 1
in value float32 2 : bfdb9d0a bde1c60f
out float32 7 : bfb7f953 bde1c60f 3f51aa2b bfdb9d0a 3f8da072 bf30d295 bfda8508
case float32/7/new,a#7=one
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str new,a
in a int64 2 : 3 1
in value float32 1 : bfe0db5d
out float32 7 : bfb7f953 bfe0db5d 3f51aa2b bfe0db5d 3f8da072 bf30d295 bfda8508
case uint8/7/new,a#7=number
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str new,a
in a int64 2 : 3 1
arg value int 7
out uint8 7 : 255 7 33 7 39 12 10
case uint8/7/new,a#7=each
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str new,a
in a int64 2 : 3 1
in value uint8 1,2 : 255 0
out uint8 7 : 255 0 33 255 39 12 10
case uint8/7/new,a#7=last
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str new,a
in a int64 2 : 3 1
in value uint8 2 : 255 0
out uint8 7 : 255 0 33 255 39 12 10
case uint8/7/new,a#7=one
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str new,a
in a int64 2 : 3 1
in value uint8 1 : 255
out uint8 7 : 255 255 33 255 39 12 10
case bool/7/new,a#7=number
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str new,a
in a int64 2 : 3 1
arg value bool 1
out bool 7 : 1 1 0 1 1 0 1
case bool/7/new,a#7=each
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str new,a
in a int64 2 : 3 1
in value bool 1,2 : 1 0
out bool 7 : 1 0 0 1 1 0 1
case bool/7/new,a#7=last
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str new,a
in a int64 2 : 3 1
in value bool 2 : 1 0
out bool 7 : 1 0 0 1 1 0 1
case bool/7/new,a#7=one
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str new,a
in a int64 2 : 3 1
in value bool 1 : 1
out bool 7 : 1 1 0 1 1 0 1
case float32/7/a,new#8=number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a,new
in a bool 7 : 1 1 0 1 1 0 1
arg value int 7
out float32 7 : 40e00000 40e00000 3f51aa2b 40e00000 40e00000 bf30d295 40e00000
case float32/7/a,new#8=each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a,new
in a bool 7 : 1 1 0 1 1 0 1
in value float32 5,1 : be38d102 3ce307f3 3f9ad2a1 bfb501f8 bfa62f0d
out float32 7 : be38d102 3ce307f3 3f51aa2b 3f9ad2a1 bfb501f8 bf30d295 bfa62f0d
case float32/7/a,new#8=last
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a,new
in a bool 7 : 1 1 0 1 1 0 1
in value float32 1 : bf1dc2b8
out float32 7 : bf1dc2b8 bf1dc2b8 3f51aa2b bf1dc2b8 bf1dc2b8 bf30d295 bf1dc2b8
case float32/7/a,new#8=one
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a,new
in a bool 7 : 1 1 0 1 1 0 1
in value float32 1 : bfe0db5d
out float32 7 : bfe0db5d bfe0db5d 3f51aa2b bfe0db5d bfe0db5d bf30d295 bfe0db5d
case uint8/7/a,new#8=number
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a,new
in a bool 7 : 1 1 0 1 1 0 1
arg value int 7
out uint8 7 : 7 7 33 7 7 12 7
case uint8/7/a,new#8=each
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a,new
in a bool 7 : 1 1 0 1 1 0 1
in value uint8 5,1 : 255 0 38 37 89
out uint8 7 : 255 0 33 38 37 12 89
case uint8/7/a,new#8=last
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a,new
in a bool 7 : 1 1 0 1 1 0 1
in value uint8 1 : 255
out uint8 7 : 255 255 33 255 255 12 255
case uint8/7/a,new#8=one
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str a,new
in a bool 7 : 1 1 0 1 1 0 1
in value uint8 1 : 255
out uint8 7 : 255 255 33 255 255 12 255
case bool/7/a,new#8=number
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a,new
in a bool 7 : 1 1 0 1 1 0 1
arg value bool 1
out bool 7 : 1 1 0 1 1 0 1
case bool/7/a,new#8=each
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a,new
in a bool 7 : 1 1 0 1 1 0 1
in value bool 5,1 : 1 0 1 1 0
out bool 7 : 1 0 0 1 1 0 0
case bool/7/a,new#8=last
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a,new
in a bool 7 : 1 1 0 1 1 0 1
in value bool 1 : 0
out bool 7 : 0 0 0 0 0 0 0
case bool/7/a,new#8=one
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a,new
in a bool 7 : 1 1 0 1 1 0 1
in value bool 1 : 1
out bool 7 : 1 1 0 1 1 0 1
case float32/7/rest,a#9=number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str rest,a
in a int64 2 : 5 5
arg value int 7
out float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 40e00000 bfda8508
case float32/7/rest,a#9=each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str rest,a
in a int64 2 : 5 5
in value float32 2 : 3f4a6c7d bfa7978d
out float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bfa7978d bfda8508
case float32/7/rest,a#9=one
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str rest,a
in a int64 2 : 5 5
in value float32 1 : bfe0db5d
out float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bfe0db5d bfda8508
case uint8/7/rest,a#9=number
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str rest,a
in a int64 2 : 5 5
arg value int 7
out uint8 7 : 255 0 33 41 39 7 10
case uint8/7/rest,a#9=each
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str rest,a
in a int64 2 : 5 5
in value uint8 2 : 255 0
out uint8 7 : 255 0 33 41 39 0 10
case uint8/7/rest,a#9=one
tol 0
in x uint8 7 : 255 0 33 41 39 12 10
arg index str rest,a
in a int64 2 : 5 5
in value uint8 1 : 255
out uint8 7 : 255 0 33 41 39 255 10
case bool/7/rest,a#9=number
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str rest,a
in a int64 2 : 5 5
arg value bool 1
out bool 7 : 1 0 0 1 1 1 1
case bool/7/rest,a#9=each
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str rest,a
in a int64 2 : 5 5
in value bool 2 : 1 0
out bool 7 : 1 0 0 1 1 0 1
case bool/7/rest,a#9=one
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str rest,a
in a int64 2 : 5 5
in value bool 1 : 1
out bool 7 : 1 0 0 1 1 1 1
case float32/3x4/a#0=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a bool 3,4 : 1 0 1 0 0 1 1 1 1 1 1 0
arg value int 7
out float32 3,4 : 40e00000 3febcd8a 40e00000 3fa7246b bfd79ea6 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 3ffb6c62
case float32/3x4/a#0=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a bool 3,4 : 1 0 1 0 0 1 1 1 1 1 1 0
in value float32 8 : 3f9de2ea bf998268 bf345aac bf725481 bfb219fe 3e8c7c3d bf9cd42d 3e71d3f3
out float32 3,4 : 3f9de2ea 3febcd8a bf998268 3fa7246b bfd79ea6 bf345aac bf725481 bfb219fe 3e8c7c3d bf9cd42d 3e71d3f3 3ffb6c62
case float32/3x4/a#0=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a bool 3,4 : 1 0 1 0 0 1 1 1 1 1 1 0
in value float32 1 : bfe0db5d
out float32 3,4 : bfe0db5d 3febcd8a bfe0db5d 3fa7246b bfd79ea6 bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d 3ffb6c62
case uint8/3x4/a#0=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a bool 3,4 : 1 0 1 0 0 1 1 1 1 1 1 0
arg value int 7
out uint8 3,4 : 7 0 7 28 42 7 7 7 7 7 7 83
case uint8/3x4/a#0=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a bool 3,4 : 1 0 1 0 0 1 1 1 1 1 1 0
in value uint8 8 : 255 0 33 68 9 45 44 15
out uint8 3,4 : 255 0 0 28 42 33 68 9 45 44 15 83
case uint8/3x4/a#0=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a bool 3,4 : 1 0 1 0 0 1 1 1 1 1 1 0
in value uint8 1 : 255
out uint8 3,4 : 255 0 255 28 42 255 255 255 255 255 255 83
case bool/3x4/a#0=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a bool 3,4 : 1 0 1 0 0 1 1 1 1 1 1 0
arg value bool 1
out bool 3,4 : 1 0 1 0 1 1 1 1 1 1 1 0
case bool/3x4/a#0=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a bool 3,4 : 1 0 1 0 0 1 1 1 1 1 1 0
in value bool 8 : 0 0 1 0 1 1 1 0
out bool 3,4 : 0 0 0 0 1 1 0 1 1 1 0 0
case bool/3x4/a#0=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a bool 3,4 : 1 0 1 0 0 1 1 1 1 1 1 0
in value bool 1 : 1
out bool 3,4 : 1 0 1 0 1 1 1 1 1 1 1 0
case float32/3x4/a#1=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a bool 3 : 1 1 1
arg value int 7
out float32 3,4 : 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000
case float32/3x4/a#1=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a bool 3 : 1 1 1
in value float32 3,4 : bf212ce1 be8c6827 3f53fe89 3e9539bd 3f99f3f8 bf8c84ed bf2bbe4d 3e151ace bfe06824 3f0bc794 3f47c3e9 bf1be2dc
out float32 3,4 : bf212ce1 be8c6827 3f53fe89 3e9539bd 3f99f3f8 bf8c84ed bf2bbe4d 3e151ace bfe06824 3f0bc794 3f47c3e9 bf1be2dc
case float32/3x4/a#1=last
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a bool 3 : 1 1 1
in value float32 4 : bdcc1f2c bf2e88e7 3fe58804 bfde83aa
out float32 3,4 : bdcc1f2c bf2e88e7 3fe58804 bfde83aa bdcc1f2c bf2e88e7 3fe58804 bfde83aa bdcc1f2c bf2e88e7 3fe58804 bfde83aa
case float32/3x4/a#1=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a bool 3 : 1 1 1
in value float32 1 : bfe0db5d
out float32 3,4 : bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d
case uint8/3x4/a#1=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a bool 3 : 1 1 1
arg value int 7
out uint8 3,4 : 7 7 7 7 7 7 7 7 7 7 7 7
case uint8/3x4/a#1=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a bool 3 : 1 1 1
in value uint8 3,4 : 255 0 51 36 73 24 10 65 13 50 95 54
out uint8 3,4 : 255 0 51 36 73 24 10 65 13 50 95 54
case uint8/3x4/a#1=last
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a bool 3 : 1 1 1
in value uint8 4 : 255 0 87 61
out uint8 3,4 : 255 0 87 61 255 0 87 61 255 0 87 61
case uint8/3x4/a#1=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a bool 3 : 1 1 1
in value uint8 1 : 255
out uint8 3,4 : 255 255 255 255 255 255 255 255 255 255 255 255
case bool/3x4/a#1=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a bool 3 : 1 1 1
arg value bool 1
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case bool/3x4/a#1=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a bool 3 : 1 1 1
in value bool 3,4 : 0 0 0 0 1 1 1 0 0 0 0 0
out bool 3,4 : 0 0 0 0 1 1 1 0 0 0 0 0
case bool/3x4/a#1=last
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a bool 3 : 1 1 1
in value bool 4 : 1 0 1 0
out bool 3,4 : 1 0 1 0 1 0 1 0 1 0 1 0
case bool/3x4/a#1=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a bool 3 : 1 1 1
in value bool 1 : 1
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case float32/3x4/_,a#2=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a bool 4 : 1 0 1 1
arg value int 7
out float32 3,4 : 40e00000 3febcd8a 40e00000 40e00000 40e00000 3fb0b7b7 40e00000 40e00000 40e00000 bf8f3d84 40e00000 40e00000
case float32/3x4/_,a#2=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a bool 4 : 1 0 1 1
in value float32 3,3 : 3ec8a03a 3fcf875a bf8b9a94 3f2638ed 3ebe0b68 3f7c2130 bfcb2c12 3f5a60a8 3fc67430
out float32 3,4 : 3ec8a03a 3febcd8a 3fcf875a bf8b9a94 3f2638ed 3fb0b7b7 3ebe0b68 3f7c2130 bfcb2c12 bf8f3d84 3f5a60a8 3fc67430
case float32/3x4/_,a#2=last
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a bool 4 : 1 0 1 1
in value float32 3 : bf124b41 bfcb3b28 3fbb5129
out float32 3,4 : bf124b41 3febcd8a bfcb3b28 3fbb5129 bf124b41 3fb0b7b7 bfcb3b28 3fbb5129 bf124b41 bf8f3d84 bfcb3b28 3fbb5129
case float32/3x4/_,a#2=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a bool 4 : 1 0 1 1
in value float32 1 : bfe0db5d
out float32 3,4 : bfe0db5d 3febcd8a bfe0db5d bfe0db5d bfe0db5d 3fb0b7b7 bfe0db5d bfe0db5d bfe0db5d bf8f3d84 bfe0db5d bfe0db5d
case uint8/3x4/_,a#2=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str _,a
in a bool 4 : 1 0 1 1
arg value int 7
out uint8 3,4 : 7 0 7 7 7 75 7 7 7 65 7 7
case uint8/3x4/_,a#2=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str _,a
in a bool 4 : 1 0 1 1
in value uint8 3,3 : 255 0 55 41 67 40 59 50 74
out uint8 3,4 : 255 0 0 55 41 75 67 40 59 65 50 74
case uint8/3x4/_,a#2=last
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str _,a
in a bool 4 : 1 0 1 1
in value uint8 3 : 255 0 69
out uint8 3,4 : 255 0 0 69 255 75 0 69 255 65 0 69
case uint8/3x4/_,a#2=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str _,a
in a bool 4 : 1 0 1 1
in value uint8 1 : 255
out uint8 3,4 : 255 0 255 255 255 75 255 255 255 65 255 255
case bool/3x4/_,a#2=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _,a
in a bool 4 : 1 0 1 1
arg value bool 1
out bool 3,4 : 1 0 1 1 1 0 1 1 1 0 1 1
case bool/3x4/_,a#2=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _,a
in a bool 4 : 1 0 1 1
in value bool 3,3 : 0 1 1 0 1 0 1 0 1
out bool 3,4 : 0 0 1 1 0 0 1 0 1 0 0 1
case bool/3x4/_,a#2=last
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _,a
in a bool 4 : 1 0 1 1
in value bool 3 : 1 0 0
out bool 3,4 : 1 0 0 0 1 0 0 0 1 0 0 0
case bool/3x4/_,a#2=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _,a
in a bool 4 : 1 0 1 1
in value bool 1 : 1
out bool 3,4 : 1 0 1 1 1 0 1 1 1 0 1 1
case float32/3x4/1,a#3=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str 1,a
in a bool 4 : 1 0 1 1
arg value int 7
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b 40e00000 3fb0b7b7 40e00000 40e00000 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/1,a#3=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str 1,a
in a bool 4 : 1 0 1 1
in value float32 3 : bf964040 bfba1377 bf59352b
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bf964040 3fb0b7b7 bfba1377 bf59352b 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/1,a#3=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str 1,a
in a bool 4 : 1 0 1 1
in value float32 1 : bfe0db5d
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfe0db5d 3fb0b7b7 bfe0db5d bfe0db5d 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case uint8/3x4/1,a#3=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str 1,a
in a bool 4 : 1 0 1 1
arg value int 7
out uint8 3,4 : 255 0 87 28 7 75 7 7 31 65 12 83
case uint8/3x4/1,a#3=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str 1,a
in a bool 4 : 1 0 1 1
in value uint8 3 : 255 0 95
out uint8 3,4 : 255 0 87 28 255 75 0 95 31 65 12 83
case uint8/3x4/1,a#3=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str 1,a
in a bool 4 : 1 0 1 1
in value uint8 1 : 255
out uint8 3,4 : 255 0 87 28 255 75 255 255 31 65 12 83
case bool/3x4/1,a#3=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str 1,a
in a bool 4 : 1 0 1 1
arg value bool 1
out bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
case bool/3x4/1,a#3=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str 1,a
in a bool 4 : 1 0 1 1
in value bool 3 : 1 0 1
out bool 3,4 : 0 0 0 0 1 0 0 1 0 0 0 0
case bool/3x4/1,a#3=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str 1,a
in a bool 4 : 1 0 1 1
in value bool 1 : 1
out bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
case float32/3x4/a,^1#4=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,^1
in a bool 3 : 1 1 1
arg value int 7
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 40e00000 bfd79ea6 3fb0b7b7 bf0a5755 40e00000 3fe76dd6 bf8f3d84 bf9cdd24 40e00000
case float32/3x4/a,^1#4=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,^1
in a bool 3 : 1 1 1
in value float32 3 : 3f504689 bfe2ced4 bff05a41
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3f504689 bfd79ea6 3fb0b7b7 bf0a5755 bfe2ced4 3fe76dd6 bf8f3d84 bf9cdd24 bff05a41
case float32/3x4/a,^1#4=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,^1
in a bool 3 : 1 1 1
in value float32 1 : bfe0db5d
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb bfe0db5d bfd79ea6 3fb0b7b7 bf0a5755 bfe0db5d 3fe76dd6 bf8f3d84 bf9cdd24 bfe0db5d
case uint8/3x4/a,^1#4=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,^1
in a bool 3 : 1 1 1
arg value int 7
out uint8 3,4 : 255 0 87 7 42 75 83 7 31 65 12 7
case uint8/3x4/a,^1#4=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,^1
in a bool 3 : 1 1 1
in value uint8 3 : 255 0 89
out uint8 3,4 : 255 0 87 255 42 75 83 0 31 65 12 89
case uint8/3x4/a,^1#4=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,^1
in a bool 3 : 1 1 1
in value uint8 1 : 255
out uint8 3,4 : 255 0 87 255 42 75 83 255 31 65 12 255
case bool/3x4/a,^1#4=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,^1
in a bool 3 : 1 1 1
arg value bool 1
out bool 3,4 : 0 0 0 1 1 0 1 1 0 0 0 1
case bool/3x4/a,^1#4=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,^1
in a bool 3 : 1 1 1
in value bool 3 : 1 1 1
out bool 3,4 : 0 0 0 1 1 0 1 1 0 0 0 1
case bool/3x4/a,^1#4=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,^1
in a bool 3 : 1 1 1
in value bool 1 : 1
out bool 3,4 : 0 0 0 1 1 0 1 1 0 0 0 1
case float32/3x4/0..1,a#5=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str 0..1,a
in a bool 4 : 1 0 1 1
arg value int 7
out float32 3,4 : 40e00000 3febcd8a 40e00000 40e00000 40e00000 3fb0b7b7 40e00000 40e00000 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/0..1,a#5=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str 0..1,a
in a bool 4 : 1 0 1 1
in value float32 2,3 : 3f9649d8 bff05199 3e9016c7 bf931515 bf9d1464 bff039e3
out float32 3,4 : 3f9649d8 3febcd8a bff05199 3e9016c7 bf931515 3fb0b7b7 bf9d1464 bff039e3 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/0..1,a#5=last
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str 0..1,a
in a bool 4 : 1 0 1 1
in value float32 3 : bfc861c5 bfc5e4d1 3f7f3159
out float32 3,4 : bfc861c5 3febcd8a bfc5e4d1 3f7f3159 bfc861c5 3fb0b7b7 bfc5e4d1 3f7f3159 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/0..1,a#5=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str 0..1,a
in a bool 4 : 1 0 1 1
in value float32 1 : bfe0db5d
out float32 3,4 : bfe0db5d 3febcd8a bfe0db5d bfe0db5d bfe0db5d 3fb0b7b7 bfe0db5d bfe0db5d 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case uint8/3x4/0..1,a#5=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str 0..1,a
in a bool 4 : 1 0 1 1
arg value int 7
out uint8 3,4 : 7 0 7 7 7 75 7 7 31 65 12 83
case uint8/3x4/0..1,a#5=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str 0..1,a
in a bool 4 : 1 0 1 1
in value uint8 2,3 : 255 0 41 52 69 85
out uint8 3,4 : 255 0 0 41 52 75 69 85 31 65 12 83
case uint8/3x4/0..1,a#5=last
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str 0..1,a
in a bool 4 : 1 0 1 1
in value uint8 3 : 255 0 73
out uint8 3,4 : 255 0 0 73 255 75 0 73 31 65 12 83
case uint8/3x4/0..1,a#5=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str 0..1,a
in a bool 4 : 1 0 1 1
in value uint8 1 : 255
out uint8 3,4 : 255 0 255 255 255 75 255 255 31 65 12 83
case bool/3x4/0..1,a#5=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str 0..1,a
in a bool 4 : 1 0 1 1
arg value bool 1
out bool 3,4 : 1 0 1 1 1 0 1 1 0 0 0 0
case bool/3x4/0..1,a#5=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str 0..1,a
in a bool 4 : 1 0 1 1
in value bool 2,3 : 1 0 1 1 1 0
out bool 3,4 : 1 0 0 1 1 0 1 0 0 0 0 0
case bool/3x4/0..1,a#5=last
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str 0..1,a
in a bool 4 : 1 0 1 1
in value bool 3 : 0 1 1
out bool 3,4 : 0 0 1 1 0 0 1 1 0 0 0 0
case bool/3x4/0..1,a#5=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str 0..1,a
in a bool 4 : 1 0 1 1
in value bool 1 : 1
out bool 3,4 : 1 0 1 1 1 0 1 1 0 0 0 0
case float32/3x4/a,_|2#6=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,_|2
in a bool 3 : 1 1 1
arg value int 7
out float32 3,4 : 40e00000 3febcd8a 40e00000 3fa7246b 40e00000 3fb0b7b7 40e00000 bfa7b416 40e00000 bf8f3d84 40e00000 3ffb6c62
case float32/3x4/a,_|2#6=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,_|2
in a bool 3 : 1 1 1
in value float32 3,2 : bfef8039 3da651ff bf6fabd7 3f41b72c 3f89213f bee243e9
out float32 3,4 : bfef8039 3febcd8a 3da651ff 3fa7246b bf6fabd7 3fb0b7b7 3f41b72c bfa7b416 3f89213f bf8f3d84 bee243e9 3ffb6c62
case float32/3x4/a,_|2#6=last
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,_|2
in a bool 3 : 1 1 1
in value float32 2 : bf8c19d1 3f23d02a
out float32 3,4 : bf8c19d1 3febcd8a 3f23d02a 3fa7246b bf8c19d1 3fb0b7b7 3f23d02a bfa7b416 bf8c19d1 bf8f3d84 3f23d02a 3ffb6c62
case float32/3x4/a,_|2#6=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,_|2
in a bool 3 : 1 1 1
in value float32 1 : bfe0db5d
out float32 3,4 : bfe0db5d 3febcd8a bfe0db5d 3fa7246b bfe0db5d 3fb0b7b7 bfe0db5d bfa7b416 bfe0db5d bf8f3d84 bfe0db5d 3ffb6c62
case uint8/3x4/a,_|2#6=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,_|2
in a bool 3 : 1 1 1
arg value int 7
out uint8 3,4 : 7 0 7 28 7 75 7 33 7 65 7 83
case uint8/3x4/a,_|2#6=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,_|2
in a bool 3 : 1 1 1
in value uint8 3,2 : 255 0 84 19 3 39
out uint8 3,4 : 255 0 0 28 84 75 19 33 3 65 39 83
case uint8/3x4/a,_|2#6=last
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,_|2
in a bool 3 : 1 1 1
in value uint8 2 : 255 0
out uint8 3,4 : 255 0 0 28 255 75 0 33 255 65 0 83
case uint8/3x4/a,_|2#6=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,_|2
in a bool 3 : 1 1 1
in value uint8 1 : 255
out uint8 3,4 : 255 0 255 28 255 75 255 33 255 65 255 83
case bool/3x4/a,_|2#6=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,_|2
in a bool 3 : 1 1 1
arg value bool 1
out bool 3,4 : 1 0 1 0 1 0 1 1 1 0 1 0
case bool/3x4/a,_|2#6=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,_|2
in a bool 3 : 1 1 1
in value bool 3,2 : 0 1 0 0 0 1
out bool 3,4 : 0 0 1 0 0 0 0 1 0 0 1 0
case bool/3x4/a,_|2#6=last
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,_|2
in a bool 3 : 1 1 1
in value bool 2 : 0 0
out bool 3,4 : 0 0 0 0 0 0 0 1 0 0 0 0
case bool/3x4/a,_|2#6=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,_|2
in a bool 3 : 1 1 1
in value bool 1 : 1
out bool 3,4 : 1 0 1 0 1 0 1 1 1 0 1 0
case float32/3x4/a#7=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a bool 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
arg value int 7
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/a#7=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a bool 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
in value float32 0 :
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/a#7=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a bool 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
in value float32 1 : bfe0db5d
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case uint8/3x4/a#7=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a bool 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
arg value int 7
out uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
case uint8/3x4/a#7=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a bool 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
in value uint8 0 :
out uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
case uint8/3x4/a#7=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a bool 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
in value uint8 1 : 255
out uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
case bool/3x4/a#7=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a bool 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
arg value bool 1
out bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
case bool/3x4/a#7=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a bool 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
in value bool 0 :
out bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
case bool/3x4/a#7=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a bool 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
in value bool 1 : 1
out bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
case float32/3x4/a#8=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a int64 2 : 2 0
arg value int 7
out float32 3,4 : 40e00000 40e00000 40e00000 40e00000 bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 40e00000 40e00000 40e00000 40e00000
case float32/3x4/a#8=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a int64 2 : 2 0
in value float32 2,4 : be38d102 3ce307f3 3f9ad2a1 bfb501f8 bfa62f0d bfef798b bf584a0a 3fbf9c70
out float32 3,4 : bfa62f0d bfef798b bf584a0a 3fbf9c70 bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 be38d102 3ce307f3 3f9ad2a1 bfb501f8
case float32/3x4/a#8=last
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a int64 2 : 2 0
in value float32 4 : bf1dc2b8 3ed93854 3fb0dc9e 3ec2939a
out float32 3,4 : bf1dc2b8 3ed93854 3fb0dc9e 3ec2939a bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 bf1dc2b8 3ed93854 3fb0dc9e 3ec2939a
case float32/3x4/a#8=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a int64 2 : 2 0
in value float32 1 : bfe0db5d
out float32 3,4 : bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 bfe0db5d bfe0db5d bfe0db5d bfe0db5d
case uint8/3x4/a#8=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a int64 2 : 2 0
arg value int 7
out uint8 3,4 : 7 7 7 7 42 75 83 33 7 7 7 7
case uint8/3x4/a#8=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a int64 2 : 2 0
in value uint8 2,4 : 255 0 38 37 89 2 98 17
out uint8 3,4 : 89 2 98 17 42 75 83 33 255 0 38 37
case uint8/3x4/a#8=last
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a int64 2 : 2 0
in value uint8 4 : 255 0 100 68
out uint8 3,4 : 255 0 100 68 42 75 83 33 255 0 100 68
case uint8/3x4/a#8=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a int64 2 : 2 0
in value uint8 1 : 255
out uint8 3,4 : 255 255 255 255 42 75 83 33 255 255 255 255
case bool/3x4/a#8=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a int64 2 : 2 0
arg value bool 1
out bool 3,4 : 1 1 1 1 1 0 1 1 1 1 1 1
case bool/3x4/a#8=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a int64 2 : 2 0
in value bool 2,4 : 1 0 1 1 0 0 1 0
out bool 3,4 : 0 0 1 0 1 0 1 1 1 0 1 1
case bool/3x4/a#8=last
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a int64 2 : 2 0
in value bool 4 : 0 0 1 0
out bool 3,4 : 0 0 1 0 1 0 1 1 0 0 1 0
case bool/3x4/a#8=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a int64 2 : 2 0
in value bool 1 : 1
out bool 3,4 : 1 1 1 1 1 0 1 1 1 1 1 1
case float32/3x4/a#9=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a int64 4 : -1 0 2 2
arg value int 7
out float32 3,4 : 40e00000 40e00000 40e00000 40e00000 bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 40e00000 40e00000 40e00000 40e00000
case float32/3x4/a#9=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a int64 4 : -1 0 2 2
in value float32 4,4 : 3f4a6c7d bfa7978d 3ff68db0 3f4059e7 3f9eca0f bfc19e2e 3d7c5783 3e616e89 3fbb1012 3f3bccd1 bfe112d6 bff59319 3f305838 bf18d817 3ed7251c bfa1259f
out float32 3,4 : 3f9eca0f bfc19e2e 3d7c5783 3e616e89 bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3f305838 bf18d817 3ed7251c bfa1259f
case float32/3x4/a#9=last
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a int64 4 : -1 0 2 2
in value float32 4 : 3e9bb506 bfac147d bfde1a28 3fd61146
out float32 3,4 : 3e9bb506 bfac147d bfde1a28 3fd61146 bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3e9bb506 bfac147d bfde1a28 3fd61146
case float32/3x4/a#9=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a int64 4 : -1 0 2 2
in value float32 1 : bfe0db5d
out float32 3,4 : bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 bfe0db5d bfe0db5d bfe0db5d bfe0db5d
case uint8/3x4/a#9=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a int64 4 : -1 0 2 2
arg value int 7
out uint8 3,4 : 7 7 7 7 42 75 83 33 7 7 7 7
case uint8/3x4/a#9=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a int64 4 : -1 0 2 2
in value uint8 4,4 : 255 0 99 39 19 31 10 5 60 5 28 47 57 5 75 31
out uint8 3,4 : 19 31 10 5 42 75 83 33 57 5 75 31
case uint8/3x4/a#9=last
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a int64 4 : -1 0 2 2
in value uint8 4 : 255 0 74 10
out uint8 3,4 : 255 0 74 10 42 75 83 33 255 0 74 10
case uint8/3x4/a#9=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a
in a int64 4 : -1 0 2 2
in value uint8 1 : 255
out uint8 3,4 : 255 255 255 255 42 75 83 33 255 255 255 255
case bool/3x4/a#9=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a int64 4 : -1 0 2 2
arg value bool 1
out bool 3,4 : 1 1 1 1 1 0 1 1 1 1 1 1
case bool/3x4/a#9=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a int64 4 : -1 0 2 2
in value bool 4,4 : 1 0 0 1 0 0 0 0 1 0 1 1 0 1 0 0
out bool 3,4 : 0 0 0 0 1 0 1 1 0 1 0 0
case bool/3x4/a#9=last
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a int64 4 : -1 0 2 2
in value bool 4 : 1 1 0 1
out bool 3,4 : 1 1 0 1 1 0 1 1 1 1 0 1
case bool/3x4/a#9=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a int64 4 : -1 0 2 2
in value bool 1 : 1
out bool 3,4 : 1 1 1 1 1 0 1 1 1 1 1 1
case float32/3x4/_,a#10=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a int64 3 : 3 -4 1
arg value int 7
out float32 3,4 : 40e00000 40e00000 bffbf4cb 40e00000 40e00000 40e00000 bf0a5755 40e00000 40e00000 40e00000 bf9cdd24 40e00000
case float32/3x4/_,a#10=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a int64 3 : 3 -4 1
in value float32 3,3 : bfc30125 3e567772 bf9cc400 bfb60a0b 3fa43544 be3cb08f bf66cda8 3f9bf20b 3f2e2a4e
out float32 3,4 : 3e567772 bf9cc400 bffbf4cb bfc30125 3fa43544 be3cb08f bf0a5755 bfb60a0b 3f9bf20b 3f2e2a4e bf9cdd24 bf66cda8
case float32/3x4/_,a#10=last
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a int64 3 : 3 -4 1
in value float32 3 : 3fd3c779 3f10e9a2 bfc5f922
out float32 3,4 : 3f10e9a2 bfc5f922 bffbf4cb 3fd3c779 3f10e9a2 bfc5f922 bf0a5755 3fd3c779 3f10e9a2 bfc5f922 bf9cdd24 3fd3c779
case float32/3x4/_,a#10=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a int64 3 : 3 -4 1
in value float32 1 : bfe0db5d
out float32 3,4 : bfe0db5d bfe0db5d bffbf4cb bfe0db5d bfe0db5d bfe0db5d bf0a5755 bfe0db5d bfe0db5d bfe0db5d bf9cdd24 bfe0db5d
case uint8/3x4/_,a#10=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str _,a
in a int64 3 : 3 -4 1
arg value int 7
out uint8 3,4 : 7 7 87 7 7 7 83 7 7 7 12 7
case uint8/3x4/_,a#10=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str _,a
in a int64 3 : 3 -4 1
in value uint8 3,3 : 255 0 66 58 82 35 59 45 79
out uint8 3,4 : 0 66 87 255 82 35 83 58 45 79 12 59
case uint8/3x4/_,a#10=last
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str _,a
in a int64 3 : 3 -4 1
in value uint8 3 : 255 0 51
out uint8 3,4 : 0 51 87 255 0 51 83 255 0 51 12 255
case uint8/3x4/_,a#10=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str _,a
in a int64 3 : 3 -4 1
in value uint8 1 : 255
out uint8 3,4 : 255 255 87 255 255 255 83 255 255 255 12 255
case bool/3x4/_,a#10=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _,a
in a int64 3 : 3 -4 1
arg value bool 1
out bool 3,4 : 1 1 0 1 1 1 1 1 1 1 0 1
case bool/3x4/_,a#10=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _,a
in a int64 3 : 3 -4 1
in value bool 3,3 : 0 1 1 0 0 1 1 1 1
out bool 3,4 : 1 1 0 0 0 1 1 0 1 1 0 1
case bool/3x4/_,a#10=last
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _,a
in a int64 3 : 3 -4 1
in value bool 3 : 1 1 1
out bool 3,4 : 1 1 0 1 1 1 1 1 1 1 0 1
case bool/3x4/_,a#10=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _,a
in a int64 3 : 3 -4 1
in value bool 1 : 1
out bool 3,4 : 1 1 0 1 1 1 1 1 1 1 0 1
case float32/3x4/_|-1,a#11=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _|-1,a
in a int64 2 : 0 3
arg value int 7
out float32 3,4 : 40e00000 3febcd8a bffbf4cb 40e00000 40e00000 3fb0b7b7 bf0a5755 40e00000 40e00000 bf8f3d84 bf9cdd24 40e00000
case float32/3x4/_|-1,a#11=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _|-1,a
in a int64 2 : 0 3
in value float32 3,2 : bfaefbd6 bfdbf2e9 3f9cf95e bf854c8f bf28356d 3f099596
out float32 3,4 : bf28356d 3febcd8a bffbf4cb 3f099596 3f9cf95e 3fb0b7b7 bf0a5755 bf854c8f bfaefbd6 bf8f3d84 bf9cdd24 bfdbf2e9
case float32/3x4/_|-1,a#11=last
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _|-1,a
in a int64 2 : 0 3
in value float32 2 : 3f00432b 3fb86850
out float32 3,4 : 3f00432b 3febcd8a bffbf4cb 3fb86850 3f00432b 3fb0b7b7 bf0a5755 3fb86850 3f00432b bf8f3d84 bf9cdd24 3fb86850
case float32/3x4/_|-1,a#11=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _|-1,a
in a int64 2 : 0 3
in value float32 1 : bfe0db5d
out float32 3,4 : bfe0db5d 3febcd8a bffbf4cb bfe0db5d bfe0db5d 3fb0b7b7 bf0a5755 bfe0db5d bfe0db5d bf8f3d84 bf9cdd24 bfe0db5d
case uint8/3x4/_|-1,a#11=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str _|-1,a
in a int64 2 : 0 3
arg value int 7
out uint8 3,4 : 7 0 87 7 7 75 83 7 7 65 12 7
case uint8/3x4/_|-1,a#11=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str _|-1,a
in a int64 2 : 0 3
in value uint8 3,2 : 255 0 42 77 26 90
out uint8 3,4 : 26 0 87 90 42 75 83 77 255 65 12 0
case uint8/3x4/_|-1,a#11=last
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str _|-1,a
in a int64 2 : 0 3
in value uint8 2 : 255 0
out uint8 3,4 : 255 0 87 0 255 75 83 0 255 65 12 0
case uint8/3x4/_|-1,a#11=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str _|-1,a
in a int64 2 : 0 3
in value uint8 1 : 255
out uint8 3,4 : 255 0 87 255 255 75 83 255 255 65 12 255
case bool/3x4/_|-1,a#11=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _|-1,a
in a int64 2 : 0 3
arg value bool 1
out bool 3,4 : 1 0 0 1 1 0 1 1 1 0 0 1
case bool/3x4/_|-1,a#11=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _|-1,a
in a int64 2 : 0 3
in value bool 3,2 : 0 0 0 1 0 0
out bool 3,4 : 0 0 0 0 0 0 1 1 0 0 0 0
case bool/3x4/_|-1,a#11=last
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _|-1,a
in a int64 2 : 0 3
in value bool 2 : 0 0
out bool 3,4 : 0 0 0 0 0 0 1 0 0 0 0 0
case bool/3x4/_|-1,a#11=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _|-1,a
in a int64 2 : 0 3
in value bool 1 : 1
out bool 3,4 : 1 0 0 1 1 0 1 1 1 0 0 1
case float32/3x4/1,a#12=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str 1,a
in a int64 3 : 3 3 0
arg value int 7
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b 40e00000 3fb0b7b7 bf0a5755 40e00000 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/1,a#12=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str 1,a
in a int64 3 : 3 3 0
in value float32 3 : 3eab5f32 3fd5fcfa 3f8c7bb3
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b 3f8c7bb3 3fb0b7b7 bf0a5755 3fd5fcfa 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/1,a#12=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str 1,a
in a int64 3 : 3 3 0
in value float32 1 : bfe0db5d
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfe0db5d 3fb0b7b7 bf0a5755 bfe0db5d 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case uint8/3x4/1,a#12=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str 1,a
in a int64 3 : 3 3 0
arg value int 7
out uint8 3,4 : 255 0 87 28 7 75 83 7 31 65 12 83
case uint8/3x4/1,a#12=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str 1,a
in a int64 3 : 3 3 0
in value uint8 3 : 255 0 73
out uint8 3,4 : 255 0 87 28 73 75 83 0 31 65 12 83
case uint8/3x4/1,a#12=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str 1,a
in a int64 3 : 3 3 0
in value uint8 1 : 255
out uint8 3,4 : 255 0 87 28 255 75 83 255 31 65 12 83
case bool/3x4/1,a#12=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str 1,a
in a int64 3 : 3 3 0
arg value bool 1
out bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
case bool/3x4/1,a#12=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str 1,a
in a int64 3 : 3 3 0
in value bool 3 : 0 0 1
out bool 3,4 : 0 0 0 0 1 0 1 0 0 0 0 0
case bool/3x4/1,a#12=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str 1,a
in a int64 3 : 3 3 0
in value bool 1 : 1
out bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
case float32/3x4/a,2#13=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,2
in a int64 2 : 2 -1
arg value int 7
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 40e00000 3ffb6c62
case float32/3x4/a,2#13=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,2
in a int64 2 : 2 -1
in value float32 2 : 3fee7809 3ffa59a8
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 3ffa59a8 3ffb6c62
case float32/3x4/a,2#13=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,2
in a int64 2 : 2 -1
in value float32 1 : bfe0db5d
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bfe0db5d 3ffb6c62
case uint8/3x4/a,2#13=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,2
in a int64 2 : 2 -1
arg value int 7
out uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 7 83
case uint8/3x4/a,2#13=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,2
in a int64 2 : 2 -1
in value uint8 2 : 255 0
out uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 0 83
case uint8/3x4/a,2#13=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,2
in a int64 2 : 2 -1
in value uint8 1 : 255
out uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 255 83
case bool/3x4/a,2#13=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,2
in a int64 2 : 2 -1
arg value bool 1
out bool 3,4 : 0 0 0 0 1 0 1 1 0 0 1 0
case bool/3x4/a,2#13=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,2
in a int64 2 : 2 -1
in value bool 2 : 1 0
out bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
case bool/3x4/a,2#13=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,2
in a int64 2 : 2 -1
in value bool 1 : 1
out bool 3,4 : 0 0 0 0 1 0 1 1 0 0 1 0
case float32/3x4/a,1..2#14=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,1..2
in a int64 2 : 1 0
arg value int 7
out float32 3,4 : 3f456c53 40e00000 40e00000 3fa7246b bfd79ea6 40e00000 40e00000 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/a,1..2#14=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,1..2
in a int64 2 : 1 0
in value float32 2,2 : bfa540aa 3fec94f3 3dad246d bfe2d41e
out float32 3,4 : 3f456c53 3dad246d bfe2d41e 3fa7246b bfd79ea6 bfa540aa 3fec94f3 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/a,1..2#14=last
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,1..2
in a int64 2 : 1 0
in value float32 2 : bffa37f8 bfc83eb7
out float32 3,4 : 3f456c53 bffa37f8 bfc83eb7 3fa7246b bfd79ea6 bffa37f8 bfc83eb7 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/a,1..2#14=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,1..2
in a int64 2 : 1 0
in value float32 1 : bfe0db5d
out float32 3,4 : 3f456c53 bfe0db5d bfe0db5d 3fa7246b bfd79ea6 bfe0db5d bfe0db5d bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case uint8/3x4/a,1..2#14=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,1..2
in a int64 2 : 1 0
arg value int 7
out uint8 3,4 : 255 7 7 28 42 7 7 33 31 65 12 83
case uint8/3x4/a,1..2#14=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,1..2
in a int64 2 : 1 0
in value uint8 2,2 : 255 0 16 47
out uint8 3,4 : 255 16 47 28 42 255 0 33 31 65 12 83
case uint8/3x4/a,1..2#14=last
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,1..2
in a int64 2 : 1 0
in value uint8 2 : 255 0
out uint8 3,4 : 255 255 0 28 42 255 0 33 31 65 12 83
case uint8/3x4/a,1..2#14=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,1..2
in a int64 2 : 1 0
in value uint8 1 : 255
out uint8 3,4 : 255 255 255 28 42 255 255 33 31 65 12 83
case bool/3x4/a,1..2#14=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,1..2
in a int64 2 : 1 0
arg value bool 1
out bool 3,4 : 0 1 1 0 1 1 1 1 0 0 0 0
case bool/3x4/a,1..2#14=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,1..2
in a int64 2 : 1 0
in value bool 2,2 : 0 1 1 0
out bool 3,4 : 0 1 0 0 1 0 1 1 0 0 0 0
case bool/3x4/a,1..2#14=last
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,1..2
in a int64 2 : 1 0
in value bool 2 : 1 1
out bool 3,4 : 0 1 1 0 1 1 1 1 0 0 0 0
case bool/3x4/a,1..2#14=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,1..2
in a int64 2 : 1 0
in value bool 1 : 1
out bool 3,4 : 0 1 1 0 1 1 1 1 0 0 0 0
case float32/3x4/_,a#15=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a int64 2,2 : 0 1 2 3
arg value int 7
out float32 3,4 : 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000
case float32/3x4/_,a#15=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a int64 2,2 : 0 1 2 3
in value float32 3,2,2 : 3f2ea31e bf978bbb 3f9785b8 3fb49135 bf955900 3e1c2e35 bff276b8 3fbd71aa 3d075aff 3f17978c 3fd8d27e bfda70d2
out float32 3,4 : 3f2ea31e bf978bbb 3f9785b8 3fb49135 bf955900 3e1c2e35 bff276b8 3fbd71aa 3d075aff 3f17978c 3fd8d27e bfda70d2
case float32/3x4/_,a#15=last
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a int64 2,2 : 0 1 2 3
in value float32 2 : bfa5ce16 bf32def8
out float32 3,4 : bfa5ce16 bf32def8 bfa5ce16 bf32def8 bfa5ce16 bf32def8 bfa5ce16 bf32def8 bfa5ce16 bf32def8 bfa5ce16 bf32def8
case float32/3x4/_,a#15=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a int64 2,2 : 0 1 2 3
in value float32 1 : bfe0db5d
out float32 3,4 : bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d
case uint8/3x4/_,a#15=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str _,a
in a int64 2,2 : 0 1 2 3
arg value int 7
out uint8 3,4 : 7 7 7 7 7 7 7 7 7 7 7 7
case uint8/3x4/_,a#15=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str _,a
in a int64 2,2 : 0 1 2 3
in value uint8 3,2,2 : 255 0 87 23 45 62 27 65 26 35 52 45
out uint8 3,4 : 255 0 87 23 45 62 27 65 26 35 52 45
case uint8/3x4/_,a#15=last
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str _,a
in a int64 2,2 : 0 1 2 3
in value uint8 2 : 255 0
out uint8 3,4 : 255 0 255 0 255 0 255 0 255 0 255 0
case uint8/3x4/_,a#15=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str _,a
in a int64 2,2 : 0 1 2 3
in value uint8 1 : 255
out uint8 3,4 : 255 255 255 255 255 255 255 255 255 255 255 255
case bool/3x4/_,a#15=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _,a
in a int64 2,2 : 0 1 2 3
arg value bool 1
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case bool/3x4/_,a#15=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _,a
in a int64 2,2 : 0 1 2 3
in value bool 3,2,2 : 0 1 1 0 1 0 0 0 0 1 0 1
out bool 3,4 : 0 1 1 0 1 0 0 0 0 1 0 1
case bool/3x4/_,a#15=last
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _,a
in a int64 2,2 : 0 1 2 3
in value bool 2 : 1 1
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case bool/3x4/_,a#15=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _,a
in a int64 2,2 : 0 1 2 3
in value bool 1 : 1
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case float32/3x4/a,b#16=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b
in a int64 3 : 0 2 1
in b int64 3 : 1 -1 0
arg value int 7
out float32 3,4 : 3f456c53 40e00000 bffbf4cb 3fa7246b 40e00000 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 40e00000
case float32/3x4/a,b#16=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b
in a int64 3 : 0 2 1
in b int64 3 : 1 -1 0
in value float32 3 : 3fe6460b 3f9cc427 bff7a635
out float32 3,4 : 3f456c53 3fe6460b bffbf4cb 3fa7246b bff7a635 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3f9cc427
case float32/3x4/a,b#16=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b
in a int64 3 : 0 2 1
in b int64 3 : 1 -1 0
in value float32 1 : bfe0db5d
out float32 3,4 : 3f456c53 bfe0db5d bffbf4cb 3fa7246b bfe0db5d 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 bfe0db5d
case uint8/3x4/a,b#16=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,b
in a int64 3 : 0 2 1
in b int64 3 : 1 -1 0
arg value int 7
out uint8 3,4 : 255 7 87 28 7 75 83 33 31 65 12 7
case uint8/3x4/a,b#16=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,b
in a int64 3 : 0 2 1
in b int64 3 : 1 -1 0
in value uint8 3 : 255 0 60
out uint8 3,4 : 255 255 87 28 60 75 83 33 31 65 12 0
case uint8/3x4/a,b#16=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,b
in a int64 3 : 0 2 1
in b int64 3 : 1 -1 0
in value uint8 1 : 255
out uint8 3,4 : 255 255 87 28 255 75 83 33 31 65 12 255
case bool/3x4/a,b#16=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b
in a int64 3 : 0 2 1
in b int64 3 : 1 -1 0
arg value bool 1
out bool 3,4 : 0 1 0 0 1 0 1 1 0 0 0 1
case bool/3x4/a,b#16=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b
in a int64 3 : 0 2 1
in b int64 3 : 1 -1 0
in value bool 3 : 1 0 1
out bool 3,4 : 0 1 0 0 1 0 1 1 0 0 0 0
case bool/3x4/a,b#16=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b
in a int64 3 : 0 2 1
in b int64 3 : 1 -1 0
in value bool 1 : 1
out bool 3,4 : 0 1 0 0 1 0 1 1 0 0 0 1
case float32/3x4/a,b#17=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b
in a int64 2,1 : 0 -1
in b int64 2 : 1 3
arg value int 7
out float32 3,4 : 3f456c53 40e00000 bffbf4cb 40e00000 bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 40e00000 bf9cdd24 40e00000
case float32/3x4/a,b#17=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b
in a int64 2,1 : 0 -1
in b int64 2 : 1 3
in value float32 2,2 : bf39c657 bfd3c163 3fc76eed 3e67b579
out float32 3,4 : 3f456c53 bf39c657 bffbf4cb bfd3c163 bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 3fc76eed bf9cdd24 3e67b579
case float32/3x4/a,b#17=last
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b
in a int64 2,1 : 0 -1
in b int64 2 : 1 3
in value float32 2 : 3f35be90 3f93da74
out float32 3,4 : 3f456c53 3f35be90 bffbf4cb 3f93da74 bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 3f35be90 bf9cdd24 3f93da74
case float32/3x4/a,b#17=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b
in a int64 2,1 : 0 -1
in b int64 2 : 1 3
in value float32 1 : bfe0db5d
out float32 3,4 : 3f456c53 bfe0db5d bffbf4cb bfe0db5d bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bfe0db5d bf9cdd24 bfe0db5d
case uint8/3x4/a,b#17=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,b
in a int64 2,1 : 0 -1
in b int64 2 : 1 3
arg value int 7
out uint8 3,4 : 255 7 87 7 42 75 83 33 31 7 12 7
case uint8/3x4/a,b#17=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,b
in a int64 2,1 : 0 -1
in b int64 2 : 1 3
in value uint8 2,2 : 255 0 51 91
out uint8 3,4 : 255 255 87 0 42 75 83 33 31 51 12 91
case uint8/3x4/a,b#17=last
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,b
in a int64 2,1 : 0 -1
in b int64 2 : 1 3
in value uint8 2 : 255 0
out uint8 3,4 : 255 255 87 0 42 75 83 33 31 255 12 0
case uint8/3x4/a,b#17=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,b
in a int64 2,1 : 0 -1
in b int64 2 : 1 3
in value uint8 1 : 255
out uint8 3,4 : 255 255 87 255 42 75 83 33 31 255 12 255
case bool/3x4/a,b#17=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b
in a int64 2,1 : 0 -1
in b int64 2 : 1 3
arg value bool 1
out bool 3,4 : 0 1 0 1 1 0 1 1 0 1 0 1
case bool/3x4/a,b#17=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b
in a int64 2,1 : 0 -1
in b int64 2 : 1 3
in value bool 2,2 : 0 0 0 1
out bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 1
case bool/3x4/a,b#17=last
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b
in a int64 2,1 : 0 -1
in b int64 2 : 1 3
in value bool 2 : 1 1
out bool 3,4 : 0 1 0 1 1 0 1 1 0 1 0 1
case bool/3x4/a,b#17=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b
in a int64 2,1 : 0 -1
in b int64 2 : 1 3
in value bool 1 : 1
out bool 3,4 : 0 1 0 1 1 0 1 1 0 1 0 1
case float32/3x4/a,b#18=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b
in a int64 1 : 2
in b int64 4 : 0 1 2 3
arg value int 7
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 40e00000 40e00000 40e00000 40e00000
case float32/3x4/a,b#18=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b
in a int64 1 : 2
in b int64 4 : 0 1 2 3
in value float32 4 : 3ff5c455 be8639c2 3ffb0d88 bf2df1c2
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3ff5c455 be8639c2 3ffb0d88 bf2df1c2
case float32/3x4/a,b#18=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b
in a int64 1 : 2
in b int64 4 : 0 1 2 3
in value float32 1 : bfe0db5d
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 bfe0db5d bfe0db5d bfe0db5d bfe0db5d
case uint8/3x4/a,b#18=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,b
in a int64 1 : 2
in b int64 4 : 0 1 2 3
arg value int 7
out uint8 3,4 : 255 0 87 28 42 75 83 33 7 7 7 7
case uint8/3x4/a,b#18=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,b
in a int64 1 : 2
in b int64 4 : 0 1 2 3
in value uint8 4 : 255 0 4 8
out uint8 3,4 : 255 0 87 28 42 75 83 33 255 0 4 8
case uint8/3x4/a,b#18=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,b
in a int64 1 : 2
in b int64 4 : 0 1 2 3
in value uint8 1 : 255
out uint8 3,4 : 255 0 87 28 42 75 83 33 255 255 255 255
case bool/3x4/a,b#18=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b
in a int64 1 : 2
in b int64 4 : 0 1 2 3
arg value bool 1
out bool 3,4 : 0 0 0 0 1 0 1 1 1 1 1 1
case bool/3x4/a,b#18=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b
in a int64 1 : 2
in b int64 4 : 0 1 2 3
in value bool 4 : 1 0 1 0
out bool 3,4 : 0 0 0 0 1 0 1 1 1 0 1 0
case bool/3x4/a,b#18=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b
in a int64 1 : 2
in b int64 4 : 0 1 2 3
in value bool 1 : 1
out bool 3,4 : 0 0 0 0 1 0 1 1 1 1 1 1
case float32/3x4/b,a#19=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str b,a
in a int64 2 : 0 1
in b int64 2 : 2 2
arg value int 7
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 40e00000 40e00000 bf9cdd24 3ffb6c62
case float32/3x4/b,a#19=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str b,a
in a int64 2 : 0 1
in b int64 2 : 2 2
in value float32 2 : 3dc522be 3ff9c0f3
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3dc522be 3ff9c0f3 bf9cdd24 3ffb6c62
case float32/3x4/b,a#19=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str b,a
in a int64 2 : 0 1
in b int64 2 : 2 2
in value float32 1 : bfe0db5d
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 bfe0db5d bfe0db5d bf9cdd24 3ffb6c62
case uint8/3x4/b,a#19=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str b,a
in a int64 2 : 0 1
in b int64 2 : 2 2
arg value int 7
out uint8 3,4 : 255 0 87 28 42 75 83 33 7 7 12 83
case uint8/3x4/b,a#19=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str b,a
in a int64 2 : 0 1
in b int64 2 : 2 2
in value uint8 2 : 255 0
out uint8 3,4 : 255 0 87 28 42 75 83 33 255 0 12 83
case uint8/3x4/b,a#19=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str b,a
in a int64 2 : 0 1
in b int64 2 : 2 2
in value uint8 1 : 255
out uint8 3,4 : 255 0 87 28 42 75 83 33 255 255 12 83
case bool/3x4/b,a#19=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str b,a
in a int64 2 : 0 1
in b int64 2 : 2 2
arg value bool 1
out bool 3,4 : 0 0 0 0 1 0 1 1 1 1 0 0
case bool/3x4/b,a#19=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str b,a
in a int64 2 : 0 1
in b int64 2 : 2 2
in value bool 2 : 1 0
out bool 3,4 : 0 0 0 0 1 0 1 1 1 0 0 0
case bool/3x4/b,a#19=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str b,a
in a int64 2 : 0 1
in b int64 2 : 2 2
in value bool 1 : 1
out bool 3,4 : 0 0 0 0 1 0 1 1 1 1 0 0
case float32/3x4/a,b,new#20=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b,new
in a int64 2 : 0 2
in b int64 2 : 1 3
arg value int 7
out float32 3,4 : 3f456c53 40e00000 bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 40e00000
case float32/3x4/a,b,new#20=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b,new
in a int64 2 : 0 2
in b int64 2 : 1 3
in value float32 2,1 : 3faf81ad 3f4c7653
out float32 3,4 : 3f456c53 3faf81ad bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3f4c7653
case float32/3x4/a,b,new#20=last
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b,new
in a int64 2 : 0 2
in b int64 2 : 1 3
in value float32 1 : 3fe22d33
out float32 3,4 : 3f456c53 3fe22d33 bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3fe22d33
case float32/3x4/a,b,new#20=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b,new
in a int64 2 : 0 2
in b int64 2 : 1 3
in value float32 1 : bfe0db5d
out float32 3,4 : 3f456c53 bfe0db5d bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 bfe0db5d
case uint8/3x4/a,b,new#20=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,b,new
in a int64 2 : 0 2
in b int64 2 : 1 3
arg value int 7
out uint8 3,4 : 255 7 87 28 42 75 83 33 31 65 12 7
case uint8/3x4/a,b,new#20=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,b,new
in a int64 2 : 0 2
in b int64 2 : 1 3
in value uint8 2,1 : 255 0
out uint8 3,4 : 255 255 87 28 42 75 83 33 31 65 12 0
case uint8/3x4/a,b,new#20=last
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,b,new
in a int64 2 : 0 2
in b int64 2 : 1 3
in value uint8 1 : 255
out uint8 3,4 : 255 255 87 28 42 75 83 33 31 65 12 255
case uint8/3x4/a,b,new#20=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,b,new
in a int64 2 : 0 2
in b int64 2 : 1 3
in value uint8 1 : 255
out uint8 3,4 : 255 255 87 28 42 75 83 33 31 65 12 255
case bool/3x4/a,b,new#20=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b,new
in a int64 2 : 0 2
in b int64 2 : 1 3
arg value bool 1
out bool 3,4 : 0 1 0 0 1 0 1 1 0 0 0 1
case bool/3x4/a,b,new#20=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b,new
in a int64 2 : 0 2
in b int64 2 : 1 3
in value bool 2,1 : 0 1
out bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 1
case bool/3x4/a,b,new#20=last
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b,new
in a int64 2 : 0 2
in b int64 2 : 1 3
in value bool 1 : 0
out bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
case bool/3x4/a,b,new#20=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b,new
in a int64 2 : 0 2
in b int64 2 : 1 3
in value bool 1 : 1
out bool 3,4 : 0 1 0 0 1 0 1 1 0 0 0 1
case float32/3x4/rest,a#21=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str rest,a
in a int64 2 : 1 2
arg value int 7
out float32 3,4 : 3f456c53 40e00000 40e00000 3fa7246b bfd79ea6 40e00000 40e00000 bfa7b416 3fe76dd6 40e00000 40e00000 3ffb6c62
case float32/3x4/rest,a#21=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str rest,a
in a int64 2 : 1 2
in value float32 3,2 : 3f5b8e4f 3fc030aa bd9d80e2 3f59e9ff 3fca92de 3ffdc6be
out float32 3,4 : 3f456c53 3f5b8e4f 3fc030aa 3fa7246b bfd79ea6 bd9d80e2 3f59e9ff bfa7b416 3fe76dd6 3fca92de 3ffdc6be 3ffb6c62
case float32/3x4/rest,a#21=last
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str rest,a
in a int64 2 : 1 2
in value float32 2 : be3966cc bee936b3
out float32 3,4 : 3f456c53 be3966cc bee936b3 3fa7246b bfd79ea6 be3966cc bee936b3 bfa7b416 3fe76dd6 be3966cc bee936b3 3ffb6c62
case float32/3x4/rest,a#21=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str rest,a
in a int64 2 : 1 2
in value float32 1 : bfe0db5d
out float32 3,4 : 3f456c53 bfe0db5d bfe0db5d 3fa7246b bfd79ea6 bfe0db5d bfe0db5d bfa7b416 3fe76dd6 bfe0db5d bfe0db5d 3ffb6c62
case uint8/3x4/rest,a#21=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str rest,a
in a int64 2 : 1 2
arg value int 7
out uint8 3,4 : 255 7 7 28 42 7 7 33 31 7 7 83
case uint8/3x4/rest,a#21=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str rest,a
in a int64 2 : 1 2
in value uint8 3,2 : 255 0 56 81 37 83
out uint8 3,4 : 255 255 0 28 42 56 81 33 31 37 83 83
case uint8/3x4/rest,a#21=last
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str rest,a
in a int64 2 : 1 2
in value uint8 2 : 255 0
out uint8 3,4 : 255 255 0 28 42 255 0 33 31 255 0 83
case uint8/3x4/rest,a#21=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str rest,a
in a int64 2 : 1 2
in value uint8 1 : 255
out uint8 3,4 : 255 255 255 28 42 255 255 33 31 255 255 83
case bool/3x4/rest,a#21=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str rest,a
in a int64 2 : 1 2
arg value bool 1
out bool 3,4 : 0 1 1 0 1 1 1 1 0 1 1 0
case bool/3x4/rest,a#21=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str rest,a
in a int64 2 : 1 2
in value bool 3,2 : 1 0 0 0 1 1
out bool 3,4 : 0 1 0 0 1 0 0 1 0 1 1 0
case bool/3x4/rest,a#21=last
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str rest,a
in a int64 2 : 1 2
in value bool 2 : 1 0
out bool 3,4 : 0 1 0 0 1 1 0 1 0 1 0 0
case bool/3x4/rest,a#21=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str rest,a
in a int64 2 : 1 2
in value bool 1 : 1
out bool 3,4 : 0 1 1 0 1 1 1 1 0 1 1 0
case float32/3x4/a,rest#22=number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,rest
in a bool 3 : 1 1 1
arg value int 7
out float32 3,4 : 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000
case float32/3x4/a,rest#22=each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,rest
in a bool 3 : 1 1 1
in value float32 3,4 : be3b78e7 bf41b68b 3fa772e4 bf047941 bf955e75 3f060bee 3fd8bf1e bf05d245 3fca04c4 3ff70aab bf071136 bfe862df
out float32 3,4 : be3b78e7 bf41b68b 3fa772e4 bf047941 bf955e75 3f060bee 3fd8bf1e bf05d245 3fca04c4 3ff70aab bf071136 bfe862df
case float32/3x4/a,rest#22=last
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,rest
in a bool 3 : 1 1 1
in value float32 4 : 3fc9e474 bf6765ec bfc34653 bfe4b0d1
out float32 3,4 : 3fc9e474 bf6765ec bfc34653 bfe4b0d1 3fc9e474 bf6765ec bfc34653 bfe4b0d1 3fc9e474 bf6765ec bfc34653 bfe4b0d1
case float32/3x4/a,rest#22=one
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,rest
in a bool 3 : 1 1 1
in value float32 1 : bfe0db5d
out float32 3,4 : bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d
case uint8/3x4/a,rest#22=number
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,rest
in a bool 3 : 1 1 1
arg value int 7
out uint8 3,4 : 7 7 7 7 7 7 7 7 7 7 7 7
case uint8/3x4/a,rest#22=each
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,rest
in a bool 3 : 1 1 1
in value uint8 3,4 : 255 0 8 87 70 75 60 83 96 48 45 3
out uint8 3,4 : 255 0 8 87 70 75 60 83 96 48 45 3
case uint8/3x4/a,rest#22=last
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,rest
in a bool 3 : 1 1 1
in value uint8 4 : 255 0 49 79
out uint8 3,4 : 255 0 49 79 255 0 49 79 255 0 49 79
case uint8/3x4/a,rest#22=one
tol 0
in x uint8 3,4 : 255 0 87 28 42 75 83 33 31 65 12 83
arg index str a,rest
in a bool 3 : 1 1 1
in value uint8 1 : 255
out uint8 3,4 : 255 255 255 255 255 255 255 255 255 255 255 255
case bool/3x4/a,rest#22=number
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,rest
in a bool 3 : 1 1 1
arg value bool 1
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case bool/3x4/a,rest#22=each
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,rest
in a bool 3 : 1 1 1
in value bool 3,4 : 1 0 1 1 0 1 1 1 1 1 1 0
out bool 3,4 : 1 0 1 1 0 1 1 1 1 1 1 0
case bool/3x4/a,rest#22=last
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,rest
in a bool 3 : 1 1 1
in value bool 4 : 1 0 1 1
out bool 3,4 : 1 0 1 1 1 0 1 1 1 0 1 1
case bool/3x4/a,rest#22=one
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,rest
in a bool 3 : 1 1 1
in value bool 1 : 1
out bool 3,4 : 1 1 1 1 1 1 1 1 1 1 1 1
case float32/2x3x4/a#0=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a
in a bool 2,3,4 : 1 1 0 1 1 0 0 0 0 0 1 1 1 0 0 1 1 1 1 0 0 0 0 1
arg value int 7
out float32 2,3,4 : 40e00000 40e00000 3f5c9e11 40e00000 40e00000 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 40e00000 40e00000 40e00000 3f93f523 bf91df52 40e00000 40e00000 40e00000 40e00000 bfcf7610 3f33e1df 3f33f6d1 3fa97e50 40e00000
case float32/2x3x4/a#0=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a
in a bool 2,3,4 : 1 1 0 1 1 0 0 0 0 0 1 1 1 0 0 1 1 1 1 0 0 0 0 1
in value float32 12 : 3f9de2ea bf998268 bf345aac bf725481 bfb219fe 3e8c7c3d bf9cd42d 3e71d3f3 bef89dd7 bea563c6 3fc18fcb 3fe4a51c
out float32 2,3,4 : 3f9de2ea bf998268 3f5c9e11 bf345aac bf725481 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bfb219fe 3e8c7c3d bf9cd42d 3f93f523 bf91df52 3e71d3f3 bef89dd7 bea563c6 3fc18fcb bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3fe4a51c
case float32/2x3x4/a#0=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a
in a bool 2,3,4 : 1 1 0 1 1 0 0 0 0 0 1 1 1 0 0 1 1 1 1 0 0 0 0 1
in value float32 1 : bfe0db5d
out float32 2,3,4 : bfe0db5d bfe0db5d 3f5c9e11 bfe0db5d bfe0db5d bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bfe0db5d bfe0db5d bfe0db5d 3f93f523 bf91df52 bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfcf7610 3f33e1df 3f33f6d1 3fa97e50 bfe0db5d
case uint8/2x3x4/a#0=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a
in a bool 2,3,4 : 1 1 0 1 1 0 0 0 0 0 1 1 1 0 0 1 1 1 1 0 0 0 0 1
arg value int 7
out uint8 2,3,4 : 7 7 46 7 7 49 82 24 63 42 7 7 7 32 99 7 7 7 7 6 38 84 46 7
case uint8/2x3x4/a#0=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a
in a bool 2,3,4 : 1 1 0 1 1 0 0 0 0 0 1 1 1 0 0 1 1 1 1 0 0 0 0 1
in value uint8 12 : 255 0 33 68 9 45 44 15 84 92 22 95
out uint8 2,3,4 : 255 0 46 33 68 49 82 24 63 42 9 45 44 32 99 15 84 92 22 6 38 84 46 95
case uint8/2x3x4/a#0=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a
in a bool 2,3,4 : 1 1 0 1 1 0 0 0 0 0 1 1 1 0 0 1 1 1 1 0 0 0 0 1
in value uint8 1 : 255
out uint8 2,3,4 : 255 255 46 255 255 49 82 24 63 42 255 255 255 32 99 255 255 255 255 6 38 84 46 255
case bool/2x3x4/a#0=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a
in a bool 2,3,4 : 1 1 0 1 1 0 0 0 0 0 1 1 1 0 0 1 1 1 1 0 0 0 0 1
arg value bool 1
out bool 2,3,4 : 1 1 0 1 1 1 0 1 1 1 1 1 1 1 0 1 1 1 1 1 1 1 0 1
case bool/2x3x4/a#0=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a
in a bool 2,3,4 : 1 1 0 1 1 0 0 0 0 0 1 1 1 0 0 1 1 1 1 0 0 0 0 1
in value bool 12 : 0 0 1 0 1 1 1 0 0 0 0 0
out bool 2,3,4 : 0 0 0 1 0 1 0 1 1 1 1 1 1 1 0 0 0 0 0 1 1 1 0 0
case bool/2x3x4/a#0=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a
in a bool 2,3,4 : 1 1 0 1 1 0 0 0 0 0 1 1 1 0 0 1 1 1 1 0 0 0 0 1
in value bool 1 : 1
out bool 2,3,4 : 1 1 0 1 1 1 0 1 1 1 1 1 1 1 0 1 1 1 1 1 1 1 0 1
case float32/2x3x4/a#1=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a
in a bool 2,3 : 1 0 0 1 0 0
arg value int 7
out float32 2,3,4 : 40e00000 40e00000 40e00000 40e00000 bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 40e00000 40e00000 40e00000 40e00000 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/a#1=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a
in a bool 2,3 : 1 0 0 1 0 0
in value float32 2,4 : bf212ce1 be8c6827 3f53fe89 3e9539bd 3f99f3f8 bf8c84ed bf2bbe4d 3e151ace
out float32 2,3,4 : bf212ce1 be8c6827 3f53fe89 3e9539bd bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 3f99f3f8 bf8c84ed bf2bbe4d 3e151ace 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/a#1=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a
in a bool 2,3 : 1 0 0 1 0 0
in value float32 4 : bdcc1f2c bf2e88e7 3fe58804 bfde83aa
out float32 2,3,4 : bdcc1f2c bf2e88e7 3fe58804 bfde83aa bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 bdcc1f2c bf2e88e7 3fe58804 bfde83aa 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/a#1=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a
in a bool 2,3 : 1 0 0 1 0 0
in value float32 1 : bfe0db5d
out float32 2,3,4 : bfe0db5d bfe0db5d bfe0db5d bfe0db5d bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 bfe0db5d bfe0db5d bfe0db5d bfe0db5d 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case uint8/2x3x4/a#1=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a
in a bool 2,3 : 1 0 0 1 0 0
arg value int 7
out uint8 2,3,4 : 7 7 7 7 67 49 82 24 63 42 20 12 7 7 7 7 85 90 69 6 38 84 46 43
case uint8/2x3x4/a#1=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a
in a bool 2,3 : 1 0 0 1 0 0
in value uint8 2,4 : 255 0 51 36 73 24 10 65
out uint8 2,3,4 : 255 0 51 36 67 49 82 24 63 42 20 12 73 24 10 65 85 90 69 6 38 84 46 43
case uint8/2x3x4/a#1=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a
in a bool 2,3 : 1 0 0 1 0 0
in value uint8 4 : 255 0 87 61
out uint8 2,3,4 : 255 0 87 61 67 49 82 24 63 42 20 12 255 0 87 61 85 90 69 6 38 84 46 43
case uint8/2x3x4/a#1=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a
in a bool 2,3 : 1 0 0 1 0 0
in value uint8 1 : 255
out uint8 2,3,4 : 255 255 255 255 67 49 82 24 63 42 20 12 255 255 255 255 85 90 69 6 38 84 46 43
case bool/2x3x4/a#1=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a
in a bool 2,3 : 1 0 0 1 0 0
arg value bool 1
out bool 2,3,4 : 1 1 1 1 1 1 0 1 1 1 1 1 1 1 1 1 0 0 1 1 1 1 0 1
case bool/2x3x4/a#1=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a
in a bool 2,3 : 1 0 0 1 0 0
in value bool 2,4 : 0 0 0 0 1 1 1 0
out bool 2,3,4 : 0 0 0 0 1 1 0 1 1 1 1 1 1 1 1 0 0 0 1 1 1 1 0 1
case bool/2x3x4/a#1=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a
in a bool 2,3 : 1 0 0 1 0 0
in value bool 4 : 1 0 1 0
out bool 2,3,4 : 1 0 1 0 1 1 0 1 1 1 1 1 1 0 1 0 0 0 1 1 1 1 0 1
case bool/2x3x4/a#1=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a
in a bool 2,3 : 1 0 0 1 0 0
in value bool 1 : 1
out bool 2,3,4 : 1 1 1 1 1 1 0 1 1 1 1 1 1 1 1 1 0 0 1 1 1 1 0 1
case float32/2x3x4/_,a#2=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
arg value int 7
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 40e00000 40e00000 bf0b18af 40e00000 bf6367fe 40e00000 40e00000 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 40e00000 40e00000 3fab730a 40e00000 bfcf7610 40e00000 40e00000 3fa97e50 3f8f2105
case float32/2x3x4/_,a#2=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
in value float32 2,5 : 3ec8a03a 3fcf875a bf8b9a94 3f2638ed 3ebe0b68 3f7c2130 bfcb2c12 3f5a60a8 3fc67430 3f0f7f4f
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 3ec8a03a 3fcf875a bf0b18af bf8b9a94 bf6367fe 3f2638ed 3ebe0b68 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 3f7c2130 bfcb2c12 3fab730a 3f5a60a8 bfcf7610 3fc67430 3f0f7f4f 3fa97e50 3f8f2105
case float32/2x3x4/_,a#2=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
in value float32 5 : bf124b41 bfcb3b28 3fbb5129 3eb24074 3f5ce6f9
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 bf124b41 bfcb3b28 bf0b18af 3fbb5129 bf6367fe 3eb24074 3f5ce6f9 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bf124b41 bfcb3b28 3fab730a 3fbb5129 bfcf7610 3eb24074 3f5ce6f9 3fa97e50 3f8f2105
case float32/2x3x4/_,a#2=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
in value float32 1 : bfe0db5d
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 bfe0db5d bfe0db5d bf0b18af bfe0db5d bf6367fe bfe0db5d bfe0db5d bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe0db5d bfe0db5d 3fab730a bfe0db5d bfcf7610 bfe0db5d bfe0db5d 3fa97e50 3f8f2105
case uint8/2x3x4/_,a#2=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
arg value int 7
out uint8 2,3,4 : 255 0 46 7 7 49 7 24 7 7 20 12 7 32 99 7 7 90 7 6 7 7 46 43
case uint8/2x3x4/_,a#2=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
in value uint8 2,5 : 255 0 55 41 67 40 59 50 74 79
out uint8 2,3,4 : 255 0 46 255 0 49 55 24 41 67 20 12 7 32 99 40 59 90 50 6 74 79 46 43
case uint8/2x3x4/_,a#2=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
in value uint8 5 : 255 0 69 69 23
out uint8 2,3,4 : 255 0 46 255 0 49 69 24 69 23 20 12 7 32 99 255 0 90 69 6 69 23 46 43
case uint8/2x3x4/_,a#2=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
in value uint8 1 : 255
out uint8 2,3,4 : 255 0 46 255 255 49 255 24 255 255 20 12 7 32 99 255 255 90 255 6 255 255 46 43
case bool/2x3x4/_,a#2=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
arg value bool 1
out bool 2,3,4 : 0 1 0 1 1 1 1 1 1 1 1 1 1 1 0 1 1 0 1 1 1 1 0 1
case bool/2x3x4/_,a#2=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
in value bool 2,5 : 0 1 1 0 1 0 1 0 1 0
out bool 2,3,4 : 0 1 0 0 1 1 1 1 0 1 1 1 1 1 0 0 1 0 0 1 1 0 0 1
case bool/2x3x4/_,a#2=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
in value bool 5 : 1 0 0 0 1
out bool 2,3,4 : 0 1 0 1 0 1 0 1 0 1 1 1 1 1 0 1 0 0 0 1 0 1 0 1
case bool/2x3x4/_,a#2=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
in value bool 1 : 1
out bool 2,3,4 : 0 1 0 1 1 1 1 1 1 1 1 1 1 1 0 1 1 0 1 1 1 1 0 1
case float32/2x3x4/1,a#3=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 1,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
arg value int 7
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 40e00000 40e00000 3fab730a 40e00000 bfcf7610 40e00000 40e00000 3fa97e50 3f8f2105
case float32/2x3x4/1,a#3=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 1,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
in value float32 5 : bf964040 bfba1377 bf59352b 3f89d1e5 3e1b28c4
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bf964040 bfba1377 3fab730a bf59352b bfcf7610 3f89d1e5 3e1b28c4 3fa97e50 3f8f2105
case float32/2x3x4/1,a#3=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 1,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
in value float32 1 : bfe0db5d
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe0db5d bfe0db5d 3fab730a bfe0db5d bfcf7610 bfe0db5d bfe0db5d 3fa97e50 3f8f2105
case uint8/2x3x4/1,a#3=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str 1,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
arg value int 7
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 7 7 90 7 6 7 7 46 43
case uint8/2x3x4/1,a#3=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str 1,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
in value uint8 5 : 255 0 95 97 56
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 255 0 90 95 6 97 56 46 43
case uint8/2x3x4/1,a#3=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str 1,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
in value uint8 1 : 255
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 255 255 90 255 6 255 255 46 43
case bool/2x3x4/1,a#3=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 1,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
arg value bool 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 1 1 0 1 1 1 1 0 1
case bool/2x3x4/1,a#3=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 1,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
in value bool 5 : 1 0 1 0 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 1 0 0 1 1 0 1 0 1
case bool/2x3x4/1,a#3=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 1,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
in value bool 1 : 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 1 1 0 1 1 1 1 0 1
case float32/2x3x4/a,0#4=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a,0
in a bool 2,3 : 1 0 0 1 0 0
arg value int 7
out float32 2,3,4 : 40e00000 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 40e00000 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/a,0#4=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a,0
in a bool 2,3 : 1 0 0 1 0 0
in value float32 2 : 3f504689 bfe2ced4
out float32 2,3,4 : 3f504689 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 bfe2ced4 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/a,0#4=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a,0
in a bool 2,3 : 1 0 0 1 0 0
in value float32 1 : bfe0db5d
out float32 2,3,4 : bfe0db5d bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 bfe0db5d 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case uint8/2x3x4/a,0#4=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a,0
in a bool 2,3 : 1 0 0 1 0 0
arg value int 7
out uint8 2,3,4 : 7 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
case uint8/2x3x4/a,0#4=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a,0
in a bool 2,3 : 1 0 0 1 0 0
in value uint8 2 : 255 0
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 0 32 99 33 85 90 69 6 38 84 46 43
case uint8/2x3x4/a,0#4=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a,0
in a bool 2,3 : 1 0 0 1 0 0
in value uint8 1 : 255
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 255 32 99 33 85 90 69 6 38 84 46 43
case bool/2x3x4/a,0#4=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a,0
in a bool 2,3 : 1 0 0 1 0 0
arg value bool 1
out bool 2,3,4 : 1 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case bool/2x3x4/a,0#4=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a,0
in a bool 2,3 : 1 0 0 1 0 0
in value bool 2 : 1 1
out bool 2,3,4 : 1 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case bool/2x3x4/a,0#4=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a,0
in a bool 2,3 : 1 0 0 1 0 0
in value bool 1 : 1
out bool 2,3,4 : 1 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case float32/2x3x4/_,a#5=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a bool 3 : 0 1 0
arg value int 7
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e 40e00000 40e00000 40e00000 40e00000 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 40e00000 40e00000 40e00000 40e00000 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/_,a#5=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a bool 3 : 0 1 0
in value float32 2,1,4 : 3f9649d8 bff05199 3e9016c7 bf931515 bf9d1464 bff039e3 3ff26f15 bf730581
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e 3f9649d8 bff05199 3e9016c7 bf931515 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 bf9d1464 bff039e3 3ff26f15 bf730581 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/_,a#5=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a bool 3 : 0 1 0
in value float32 4 : bfc861c5 bfc5e4d1 3f7f3159 bf4ea6af
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bfc861c5 bfc5e4d1 3f7f3159 bf4ea6af 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 bfc861c5 bfc5e4d1 3f7f3159 bf4ea6af 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/_,a#5=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a bool 3 : 0 1 0
in value float32 1 : bfe0db5d
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bfe0db5d bfe0db5d bfe0db5d bfe0db5d 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 bfe0db5d bfe0db5d bfe0db5d bfe0db5d 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case uint8/2x3x4/_,a#5=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a
in a bool 3 : 0 1 0
arg value int 7
out uint8 2,3,4 : 255 0 46 0 7 7 7 7 63 42 20 12 7 32 99 33 7 7 7 7 38 84 46 43
case uint8/2x3x4/_,a#5=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a
in a bool 3 : 0 1 0
in value uint8 2,1,4 : 255 0 41 52 69 85 37 95
out uint8 2,3,4 : 255 0 46 0 255 0 41 52 63 42 20 12 7 32 99 33 69 85 37 95 38 84 46 43
case uint8/2x3x4/_,a#5=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a
in a bool 3 : 0 1 0
in value uint8 4 : 255 0 73 0
out uint8 2,3,4 : 255 0 46 0 255 0 73 0 63 42 20 12 7 32 99 33 255 0 73 0 38 84 46 43
case uint8/2x3x4/_,a#5=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a
in a bool 3 : 0 1 0
in value uint8 1 : 255
out uint8 2,3,4 : 255 0 46 0 255 255 255 255 63 42 20 12 7 32 99 33 255 255 255 255 38 84 46 43
case bool/2x3x4/_,a#5=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a
in a bool 3 : 0 1 0
arg value bool 1
out bool 2,3,4 : 0 1 0 0 1 1 1 1 1 1 1 1 1 1 0 0 1 1 1 1 1 1 0 1
case bool/2x3x4/_,a#5=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a
in a bool 3 : 0 1 0
in value bool 2,1,4 : 1 0 1 1 1 0 1 0
out bool 2,3,4 : 0 1 0 0 1 0 1 1 1 1 1 1 1 1 0 0 1 0 1 0 1 1 0 1
case bool/2x3x4/_,a#5=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a
in a bool 3 : 0 1 0
in value bool 4 : 0 1 1 1
out bool 2,3,4 : 0 1 0 0 0 1 1 1 1 1 1 1 1 1 0 0 0 1 1 1 1 1 0 1
case bool/2x3x4/_,a#5=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a
in a bool 3 : 0 1 0
in value bool 1 : 1
out bool 2,3,4 : 0 1 0 0 1 1 1 1 1 1 1 1 1 1 0 0 1 1 1 1 1 1 0 1
case float32/2x3x4/_,a,1..2#6=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,1..2
in a bool 3 : 0 1 0
arg value int 7
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 40e00000 40e00000 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 40e00000 40e00000 bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/_,a,1..2#6=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,1..2
in a bool 3 : 0 1 0
in value float32 2,1,2 : bfef8039 3da651ff bf6fabd7 3f41b72c
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bfef8039 3da651ff bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 bf6fabd7 3f41b72c bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/_,a,1..2#6=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,1..2
in a bool 3 : 0 1 0
in value float32 2 : bf8c19d1 3f23d02a
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf8c19d1 3f23d02a bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 bf8c19d1 3f23d02a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/_,a,1..2#6=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,1..2
in a bool 3 : 0 1 0
in value float32 1 : bfe0db5d
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bfe0db5d bfe0db5d bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 bfe0db5d bfe0db5d bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case uint8/2x3x4/_,a,1..2#6=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a,1..2
in a bool 3 : 0 1 0
arg value int 7
out uint8 2,3,4 : 255 0 46 0 67 7 7 24 63 42 20 12 7 32 99 33 85 7 7 6 38 84 46 43
case uint8/2x3x4/_,a,1..2#6=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a,1..2
in a bool 3 : 0 1 0
in value uint8 2,1,2 : 255 0 84 19
out uint8 2,3,4 : 255 0 46 0 67 255 0 24 63 42 20 12 7 32 99 33 85 84 19 6 38 84 46 43
case uint8/2x3x4/_,a,1..2#6=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a,1..2
in a bool 3 : 0 1 0
in value uint8 2 : 255 0
out uint8 2,3,4 : 255 0 46 0 67 255 0 24 63 42 20 12 7 32 99 33 85 255 0 6 38 84 46 43
case uint8/2x3x4/_,a,1..2#6=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a,1..2
in a bool 3 : 0 1 0
in value uint8 1 : 255
out uint8 2,3,4 : 255 0 46 0 67 255 255 24 63 42 20 12 7 32 99 33 85 255 255 6 38 84 46 43
case bool/2x3x4/_,a,1..2#6=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a,1..2
in a bool 3 : 0 1 0
arg value bool 1
out bool 2,3,4 : 0 1 0 0 1 1 1 1 1 1 1 1 1 1 0 0 0 1 1 1 1 1 0 1
case bool/2x3x4/_,a,1..2#6=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a,1..2
in a bool 3 : 0 1 0
in value bool 2,1,2 : 0 1 0 0
out bool 2,3,4 : 0 1 0 0 1 0 1 1 1 1 1 1 1 1 0 0 0 0 0 1 1 1 0 1
case bool/2x3x4/_,a,1..2#6=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a,1..2
in a bool 3 : 0 1 0
in value bool 2 : 0 0
out bool 2,3,4 : 0 1 0 0 1 0 0 1 1 1 1 1 1 1 0 0 0 0 0 1 1 1 0 1
case bool/2x3x4/_,a,1..2#6=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a,1..2
in a bool 3 : 0 1 0
in value bool 1 : 1
out bool 2,3,4 : 0 1 0 0 1 1 1 1 1 1 1 1 1 1 0 0 0 1 1 1 1 1 0 1
case float32/2x3x4/rest,a#7=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,a
in a bool 4 : 0 1 0 0
arg value int 7
out float32 2,3,4 : 3fb48075 40e00000 3f5c9e11 beaebb7e bffc41a2 40e00000 bfe55ba0 bf6367fe 3fb4b95c 40e00000 bbbb4cc4 3f90a365 be91adfc 40e00000 bf91df52 bfe62094 3f79e312 40e00000 3f46680a bfcf7610 3f33e1df 40e00000 3fa97e50 3f8f2105
case float32/2x3x4/rest,a#7=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,a
in a bool 4 : 0 1 0 0
in value float32 2,3,1 : bfb8e72f 3e753796 bf410abc bfe581d9 bfd2c9f3 3ff7fefc
out float32 2,3,4 : 3fb48075 bfb8e72f 3f5c9e11 beaebb7e bffc41a2 3e753796 bfe55ba0 bf6367fe 3fb4b95c bf410abc bbbb4cc4 3f90a365 be91adfc bfe581d9 bf91df52 bfe62094 3f79e312 bfd2c9f3 3f46680a bfcf7610 3f33e1df 3ff7fefc 3fa97e50 3f8f2105
case float32/2x3x4/rest,a#7=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,a
in a bool 4 : 0 1 0 0
in value float32 1 : bfdb9d0a
out float32 2,3,4 : 3fb48075 bfdb9d0a 3f5c9e11 beaebb7e bffc41a2 bfdb9d0a bfe55ba0 bf6367fe 3fb4b95c bfdb9d0a bbbb4cc4 3f90a365 be91adfc bfdb9d0a bf91df52 bfe62094 3f79e312 bfdb9d0a 3f46680a bfcf7610 3f33e1df bfdb9d0a 3fa97e50 3f8f2105
case float32/2x3x4/rest,a#7=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,a
in a bool 4 : 0 1 0 0
in value float32 1 : bfe0db5d
out float32 2,3,4 : 3fb48075 bfe0db5d 3f5c9e11 beaebb7e bffc41a2 bfe0db5d bfe55ba0 bf6367fe 3fb4b95c bfe0db5d bbbb4cc4 3f90a365 be91adfc bfe0db5d bf91df52 bfe62094 3f79e312 bfe0db5d 3f46680a bfcf7610 3f33e1df bfe0db5d 3fa97e50 3f8f2105
case uint8/2x3x4/rest,a#7=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,a
in a bool 4 : 0 1 0 0
arg value int 7
out uint8 2,3,4 : 255 7 46 0 67 7 82 24 63 7 20 12 7 7 99 33 85 7 69 6 38 7 46 43
case uint8/2x3x4/rest,a#7=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,a
in a bool 4 : 0 1 0 0
in value uint8 2,3,1 : 255 0 11 100 9 12
out uint8 2,3,4 : 255 255 46 0 67 0 82 24 63 11 20 12 7 100 99 33 85 9 69 6 38 12 46 43
case uint8/2x3x4/rest,a#7=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,a
in a bool 4 : 0 1 0 0
in value uint8 1 : 255
out uint8 2,3,4 : 255 255 46 0 67 255 82 24 63 255 20 12 7 255 99 33 85 255 69 6 38 255 46 43
case uint8/2x3x4/rest,a#7=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,a
in a bool 4 : 0 1 0 0
in value uint8 1 : 255
out uint8 2,3,4 : 255 255 46 0 67 255 82 24 63 255 20 12 7 255 99 33 85 255 69 6 38 255 46 43
case bool/2x3x4/rest,a#7=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,a
in a bool 4 : 0 1 0 0
arg value bool 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 1 1 1 1 1 0 1
case bool/2x3x4/rest,a#7=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,a
in a bool 4 : 0 1 0 0
in value bool 2,3,1 : 1 0 0 1 0 1
out bool 2,3,4 : 0 1 0 0 1 0 0 1 1 0 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case bool/2x3x4/rest,a#7=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,a
in a bool 4 : 0 1 0 0
in value bool 1 : 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 1 1 1 1 1 0 1
case bool/2x3x4/rest,a#7=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,a
in a bool 4 : 0 1 0 0
in value bool 1 : 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 1 1 1 1 1 0 1
case float32/2x3x4/a#8=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a
in a int64 3 : 1 0 1
arg value int 7
out float32 2,3,4 : 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000
case float32/2x3x4/a#8=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a
in a int64 3 : 1 0 1
in value float32 3,3,4 : be38d102 3ce307f3 3f9ad2a1 bfb501f8 bfa62f0d bfef798b bf584a0a 3fbf9c70 bfe893f3 3fef6bb5 bf9ee117 bf85fb0f 3fd822b2 bf4e479f 3f96dcbc bfa3b744 bfaec283 bf848056 bf96df70 bfdd60af 3f99e9de 3fed3e6f 3ff369e0 bf49ff87 bf97a8ed 3ff84381 3f66a805 3f894b5c 3f3513ae bf054bd5 bf8855cb 3f364aa9 bec498d4 be7d34b0 3fcddeb1 bf47ab82
out float32 2,3,4 : 3fd822b2 bf4e479f 3f96dcbc bfa3b744 bfaec283 bf848056 bf96df70 bfdd60af 3f99e9de 3fed3e6f 3ff369e0 bf49ff87 bf97a8ed 3ff84381 3f66a805 3f894b5c 3f3513ae bf054bd5 bf8855cb 3f364aa9 bec498d4 be7d34b0 3fcddeb1 bf47ab82
case float32/2x3x4/a#8=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a
in a int64 3 : 1 0 1
in value float32 4 : bf1dc2b8 3ed93854 3fb0dc9e 3ec2939a
out float32 2,3,4 : bf1dc2b8 3ed93854 3fb0dc9e 3ec2939a bf1dc2b8 3ed93854 3fb0dc9e 3ec2939a bf1dc2b8 3ed93854 3fb0dc9e 3ec2939a bf1dc2b8 3ed93854 3fb0dc9e 3ec2939a bf1dc2b8 3ed93854 3fb0dc9e 3ec2939a bf1dc2b8 3ed93854 3fb0dc9e 3ec2939a
case float32/2x3x4/a#8=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a
in a int64 3 : 1 0 1
in value float32 1 : bfe0db5d
out float32 2,3,4 : bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d
case uint8/2x3x4/a#8=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a
in a int64 3 : 1 0 1
arg value int 7
out uint8 2,3,4 : 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7
case uint8/2x3x4/a#8=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a
in a int64 3 : 1 0 1
in value uint8 3,3,4 : 255 0 38 37 89 2 98 17 97 12 95 38 31 18 51 40 61 92 14 45 40 60 90 97 10 91 59 42 63 78 99 23 85 42 55 97
out uint8 2,3,4 : 31 18 51 40 61 92 14 45 40 60 90 97 10 91 59 42 63 78 99 23 85 42 55 97
case uint8/2x3x4/a#8=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a
in a int64 3 : 1 0 1
in value uint8 4 : 255 0 100 68
out uint8 2,3,4 : 255 0 100 68 255 0 100 68 255 0 100 68 255 0 100 68 255 0 100 68 255 0 100 68
case uint8/2x3x4/a#8=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a
in a int64 3 : 1 0 1
in value uint8 1 : 255
out uint8 2,3,4 : 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255
case bool/2x3x4/a#8=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a
in a int64 3 : 1 0 1
arg value bool 1
out bool 2,3,4 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case bool/2x3x4/a#8=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a
in a int64 3 : 1 0 1
in value bool 3,3,4 : 1 0 1 1 0 0 1 0 1 1 1 1 0 0 0 1 1 1 0 1 0 1 1 0 0 1 1 1 0 0 0 1 0 1 1 0
out bool 2,3,4 : 0 0 0 1 1 1 0 1 0 1 1 0 0 1 1 1 0 0 0 1 0 1 1 0
case bool/2x3x4/a#8=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a
in a int64 3 : 1 0 1
in value bool 4 : 0 0 1 0
out bool 2,3,4 : 0 0 1 0 0 0 1 0 0 0 1 0 0 0 1 0 0 0 1 0 0 0 1 0
case bool/2x3x4/a#8=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a
in a int64 3 : 1 0 1
in value bool 1 : 1
out bool 2,3,4 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case float32/2x3x4/_,a#9=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a int64 2 : 2 -3
arg value int 7
out float32 2,3,4 : 40e00000 40e00000 40e00000 40e00000 bffc41a2 bf0b18af bfe55ba0 bf6367fe 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 3f79e312 3fab730a 3f46680a bfcf7610 40e00000 40e00000 40e00000 40e00000
case float32/2x3x4/_,a#9=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a int64 2 : 2 -3
in value float32 2,2,4 : 3f4a6c7d bfa7978d 3ff68db0 3f4059e7 3f9eca0f bfc19e2e 3d7c5783 3e616e89 3fbb1012 3f3bccd1 bfe112d6 bff59319 3f305838 bf18d817 3ed7251c bfa1259f
out float32 2,3,4 : 3f9eca0f bfc19e2e 3d7c5783 3e616e89 bffc41a2 bf0b18af bfe55ba0 bf6367fe 3f4a6c7d bfa7978d 3ff68db0 3f4059e7 3f305838 bf18d817 3ed7251c bfa1259f 3f79e312 3fab730a 3f46680a bfcf7610 3fbb1012 3f3bccd1 bfe112d6 bff59319
case float32/2x3x4/_,a#9=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a int64 2 : 2 -3
in value float32 4 : 3e9bb506 bfac147d bfde1a28 3fd61146
out float32 2,3,4 : 3e9bb506 bfac147d bfde1a28 3fd61146 bffc41a2 bf0b18af bfe55ba0 bf6367fe 3e9bb506 bfac147d bfde1a28 3fd61146 3e9bb506 bfac147d bfde1a28 3fd61146 3f79e312 3fab730a 3f46680a bfcf7610 3e9bb506 bfac147d bfde1a28 3fd61146
case float32/2x3x4/_,a#9=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a int64 2 : 2 -3
in value float32 1 : bfe0db5d
out float32 2,3,4 : bfe0db5d bfe0db5d bfe0db5d bfe0db5d bffc41a2 bf0b18af bfe55ba0 bf6367fe bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d 3f79e312 3fab730a 3f46680a bfcf7610 bfe0db5d bfe0db5d bfe0db5d bfe0db5d
case uint8/2x3x4/_,a#9=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a
in a int64 2 : 2 -3
arg value int 7
out uint8 2,3,4 : 7 7 7 7 67 49 82 24 7 7 7 7 7 7 7 7 85 90 69 6 7 7 7 7
case uint8/2x3x4/_,a#9=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a
in a int64 2 : 2 -3
in value uint8 2,2,4 : 255 0 99 39 19 31 10 5 60 5 28 47 57 5 75 31
out uint8 2,3,4 : 19 31 10 5 67 49 82 24 255 0 99 39 57 5 75 31 85 90 69 6 60 5 28 47
case uint8/2x3x4/_,a#9=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a
in a int64 2 : 2 -3
in value uint8 4 : 255 0 74 10
out uint8 2,3,4 : 255 0 74 10 67 49 82 24 255 0 74 10 255 0 74 10 85 90 69 6 255 0 74 10
case uint8/2x3x4/_,a#9=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a
in a int64 2 : 2 -3
in value uint8 1 : 255
out uint8 2,3,4 : 255 255 255 255 67 49 82 24 255 255 255 255 255 255 255 255 85 90 69 6 255 255 255 255
case bool/2x3x4/_,a#9=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a
in a int64 2 : 2 -3
arg value bool 1
out bool 2,3,4 : 1 1 1 1 1 1 0 1 1 1 1 1 1 1 1 1 0 0 1 1 1 1 1 1
case bool/2x3x4/_,a#9=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a
in a int64 2 : 2 -3
in value bool 2,2,4 : 1 0 0 1 0 0 0 0 1 0 1 1 0 1 0 0
out bool 2,3,4 : 0 0 0 0 1 1 0 1 1 0 0 1 0 1 0 0 0 0 1 1 1 0 1 1
case bool/2x3x4/_,a#9=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a
in a int64 2 : 2 -3
in value bool 4 : 1 1 0 1
out bool 2,3,4 : 1 1 0 1 1 1 0 1 1 1 0 1 1 1 0 1 0 0 1 1 1 1 0 1
case bool/2x3x4/_,a#9=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a
in a int64 2 : 2 -3
in value bool 1 : 1
out bool 2,3,4 : 1 1 1 1 1 1 0 1 1 1 1 1 1 1 1 1 0 0 1 1 1 1 1 1
case float32/2x3x4/rest,a#10=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,a
in a int64 2 : 3 0
arg value int 7
out float32 2,3,4 : 40e00000 bff4b6ac 3f5c9e11 40e00000 40e00000 bf0b18af bfe55ba0 40e00000 40e00000 bf344a09 bbbb4cc4 40e00000 40e00000 3f93f523 bf91df52 40e00000 40e00000 3fab730a 3f46680a 40e00000 40e00000 3f33f6d1 3fa97e50 40e00000
case float32/2x3x4/rest,a#10=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,a
in a int64 2 : 3 0
in value float32 2,3,2 : bfc30125 3e567772 bf9cc400 bfb60a0b 3fa43544 be3cb08f bf66cda8 3f9bf20b 3f2e2a4e 3fbc7b3d 3fcc3cf4 bfa1bfb0
out float32 2,3,4 : 3e567772 bff4b6ac 3f5c9e11 bfc30125 bfb60a0b bf0b18af bfe55ba0 bf9cc400 be3cb08f bf344a09 bbbb4cc4 3fa43544 3f9bf20b 3f93f523 bf91df52 bf66cda8 3fbc7b3d 3fab730a 3f46680a 3f2e2a4e bfa1bfb0 3f33f6d1 3fa97e50 3fcc3cf4
case float32/2x3x4/rest,a#10=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,a
in a int64 2 : 3 0
in value float32 2 : 3fd3c779 3f10e9a2
out float32 2,3,4 : 3f10e9a2 bff4b6ac 3f5c9e11 3fd3c779 3f10e9a2 bf0b18af bfe55ba0 3fd3c779 3f10e9a2 bf344a09 bbbb4cc4 3fd3c779 3f10e9a2 3f93f523 bf91df52 3fd3c779 3f10e9a2 3fab730a 3f46680a 3fd3c779 3f10e9a2 3f33f6d1 3fa97e50 3fd3c779
case float32/2x3x4/rest,a#10=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,a
in a int64 2 : 3 0
in value float32 1 : bfe0db5d
out float32 2,3,4 : bfe0db5d bff4b6ac 3f5c9e11 bfe0db5d bfe0db5d bf0b18af bfe55ba0 bfe0db5d bfe0db5d bf344a09 bbbb4cc4 bfe0db5d bfe0db5d 3f93f523 bf91df52 bfe0db5d bfe0db5d 3fab730a 3f46680a bfe0db5d bfe0db5d 3f33f6d1 3fa97e50 bfe0db5d
case uint8/2x3x4/rest,a#10=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,a
in a int64 2 : 3 0
arg value int 7
out uint8 2,3,4 : 7 0 46 7 7 49 82 7 7 42 20 7 7 32 99 7 7 90 69 7 7 84 46 7
case uint8/2x3x4/rest,a#10=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,a
in a int64 2 : 3 0
in value uint8 2,3,2 : 255 0 66 58 82 35 59 45 79 63 57 82
out uint8 2,3,4 : 0 0 46 255 58 49 82 66 35 42 20 82 45 32 99 59 63 90 69 79 82 84 46 57
case uint8/2x3x4/rest,a#10=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,a
in a int64 2 : 3 0
in value uint8 2 : 255 0
out uint8 2,3,4 : 0 0 46 255 0 49 82 255 0 42 20 255 0 32 99 255 0 90 69 255 0 84 46 255
case uint8/2x3x4/rest,a#10=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,a
in a int64 2 : 3 0
in value uint8 1 : 255
out uint8 2,3,4 : 255 0 46 255 255 49 82 255 255 42 20 255 255 32 99 255 255 90 69 255 255 84 46 255
case bool/2x3x4/rest,a#10=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,a
in a int64 2 : 3 0
arg value bool 1
out bool 2,3,4 : 1 1 0 1 1 1 0 1 1 1 1 1 1 1 0 1 1 0 1 1 1 1 0 1
case bool/2x3x4/rest,a#10=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,a
in a int64 2 : 3 0
in value bool 2,3,2 : 0 1 1 0 0 1 1 1 1 0 0 0
out bool 2,3,4 : 1 1 0 0 0 1 0 1 1 1 1 0 1 1 0 1 0 0 1 1 0 1 0 0
case bool/2x3x4/rest,a#10=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,a
in a int64 2 : 3 0
in value bool 2 : 1 1
out bool 2,3,4 : 1 1 0 1 1 1 0 1 1 1 1 1 1 1 0 1 1 0 1 1 1 1 0 1
case bool/2x3x4/rest,a#10=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,a
in a int64 2 : 3 0
in value bool 1 : 1
out bool 2,3,4 : 1 1 0 1 1 1 0 1 1 1 1 1 1 1 0 1 1 0 1 1 1 1 0 1
case float32/2x3x4/a,b#11=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a,b
in a int64 2 : 0 1
in b int64 2 : 2 -1
arg value int 7
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 40e00000 40e00000 40e00000 40e00000 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 40e00000 40e00000 40e00000 40e00000
case float32/2x3x4/a,b#11=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a,b
in a int64 2 : 0 1
in b int64 2 : 2 -1
in value float32 2,4 : bfaefbd6 bfdbf2e9 3f9cf95e bf854c8f bf28356d 3f099596 3fb91b82 3fb85a55
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe bfaefbd6 bfdbf2e9 3f9cf95e bf854c8f be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 bf28356d 3f099596 3fb91b82 3fb85a55
case float32/2x3x4/a,b#11=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a,b
in a int64 2 : 0 1
in b int64 2 : 2 -1
in value float32 4 : 3f00432b 3fb86850 3f00a1df 3feabf92
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3f00432b 3fb86850 3f00a1df 3feabf92 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f00432b 3fb86850 3f00a1df 3feabf92
case float32/2x3x4/a,b#11=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a,b
in a int64 2 : 0 1
in b int64 2 : 2 -1
in value float32 1 : bfe0db5d
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe bfe0db5d bfe0db5d bfe0db5d bfe0db5d be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 bfe0db5d bfe0db5d bfe0db5d bfe0db5d
case uint8/2x3x4/a,b#11=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a,b
in a int64 2 : 0 1
in b int64 2 : 2 -1
arg value int 7
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 7 7 7 7 7 32 99 33 85 90 69 6 7 7 7 7
case uint8/2x3x4/a,b#11=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a,b
in a int64 2 : 0 1
in b int64 2 : 2 -1
in value uint8 2,4 : 255 0 42 77 26 90 98 6
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 255 0 42 77 7 32 99 33 85 90 69 6 26 90 98 6
case uint8/2x3x4/a,b#11=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a,b
in a int64 2 : 0 1
in b int64 2 : 2 -1
in value uint8 4 : 255 0 93 8
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 255 0 93 8 7 32 99 33 85 90 69 6 255 0 93 8
case uint8/2x3x4/a,b#11=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a,b
in a int64 2 : 0 1
in b int64 2 : 2 -1
in value uint8 1 : 255
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 255 255 255 255 7 32 99 33 85 90 69 6 255 255 255 255
case bool/2x3x4/a,b#11=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a,b
in a int64 2 : 0 1
in b int64 2 : 2 -1
arg value bool 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 1 1
case bool/2x3x4/a,b#11=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a,b
in a int64 2 : 0 1
in b int64 2 : 2 -1
in value bool 2,4 : 0 0 0 1 0 0 0 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 0 0 0 1 1 1 0 0 0 0 1 1 0 0 0 1
case bool/2x3x4/a,b#11=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a,b
in a int64 2 : 0 1
in b int64 2 : 2 -1
in value bool 4 : 0 0 0 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 0 0 0 1 1 1 0 0 0 0 1 1 0 0 0 1
case bool/2x3x4/a,b#11=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a,b
in a int64 2 : 0 1
in b int64 2 : 2 -1
in value bool 1 : 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 1 1
case float32/2x3x4/_,a,b#12=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,b
in a int64 3 : 0 2 2
in b int64 3 : 3 -2 0
arg value int 7
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 40e00000 bffc41a2 bf0b18af bfe55ba0 bf6367fe 40e00000 bf344a09 40e00000 3f90a365 be91adfc 3f93f523 bf91df52 40e00000 3f79e312 3fab730a 3f46680a bfcf7610 40e00000 3f33f6d1 40e00000 3f8f2105
case float32/2x3x4/_,a,b#12=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,b
in a int64 3 : 0 2 2
in b int64 3 : 3 -2 0
in value float32 2,3 : 3eab5f32 3fd5fcfa 3f8c7bb3 3f92235b 3fb62683 bf3296ac
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 3eab5f32 bffc41a2 bf0b18af bfe55ba0 bf6367fe 3f8c7bb3 bf344a09 3fd5fcfa 3f90a365 be91adfc 3f93f523 bf91df52 3f92235b 3f79e312 3fab730a 3f46680a bfcf7610 bf3296ac 3f33f6d1 3fb62683 3f8f2105
case float32/2x3x4/_,a,b#12=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,b
in a int64 3 : 0 2 2
in b int64 3 : 3 -2 0
in value float32 3 : be977b96 3e9f39be 3fdf25c8
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 be977b96 bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fdf25c8 bf344a09 3e9f39be 3f90a365 be91adfc 3f93f523 bf91df52 be977b96 3f79e312 3fab730a 3f46680a bfcf7610 3fdf25c8 3f33f6d1 3e9f39be 3f8f2105
case float32/2x3x4/_,a,b#12=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,b
in a int64 3 : 0 2 2
in b int64 3 : 3 -2 0
in value float32 1 : bfe0db5d
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 bfe0db5d bffc41a2 bf0b18af bfe55ba0 bf6367fe bfe0db5d bf344a09 bfe0db5d 3f90a365 be91adfc 3f93f523 bf91df52 bfe0db5d 3f79e312 3fab730a 3f46680a bfcf7610 bfe0db5d 3f33f6d1 bfe0db5d 3f8f2105
case uint8/2x3x4/_,a,b#12=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a,b
in a int64 3 : 0 2 2
in b int64 3 : 3 -2 0
arg value int 7
out uint8 2,3,4 : 255 0 46 7 67 49 82 24 7 42 7 12 7 32 99 7 85 90 69 6 7 84 7 43
case uint8/2x3x4/_,a,b#12=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a,b
in a int64 3 : 0 2 2
in b int64 3 : 3 -2 0
in value uint8 2,3 : 255 0 73 51 30 51
out uint8 2,3,4 : 255 0 46 255 67 49 82 24 73 42 0 12 7 32 99 51 85 90 69 6 51 84 30 43
case uint8/2x3x4/_,a,b#12=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a,b
in a int64 3 : 0 2 2
in b int64 3 : 3 -2 0
in value uint8 3 : 255 0 52
out uint8 2,3,4 : 255 0 46 255 67 49 82 24 52 42 0 12 7 32 99 255 85 90 69 6 52 84 0 43
case uint8/2x3x4/_,a,b#12=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a,b
in a int64 3 : 0 2 2
in b int64 3 : 3 -2 0
in value uint8 1 : 255
out uint8 2,3,4 : 255 0 46 255 67 49 82 24 255 42 255 12 7 32 99 255 85 90 69 6 255 84 255 43
case bool/2x3x4/_,a,b#12=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a,b
in a int64 3 : 0 2 2
in b int64 3 : 3 -2 0
arg value bool 1
out bool 2,3,4 : 0 1 0 1 1 1 0 1 1 1 1 1 1 1 0 1 0 0 1 1 1 1 1 1
case bool/2x3x4/_,a,b#12=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a,b
in a int64 3 : 0 2 2
in b int64 3 : 3 -2 0
in value bool 2,3 : 0 0 1 1 0 0
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 0 1 1 1 0 1 0 0 1 1 0 1 0 1
case bool/2x3x4/_,a,b#12=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a,b
in a int64 3 : 0 2 2
in b int64 3 : 3 -2 0
in value bool 3 : 0 0 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 0 1 1 1 0 0 0 0 1 1 1 1 0 1
case bool/2x3x4/_,a,b#12=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a,b
in a int64 3 : 0 2 2
in b int64 3 : 3 -2 0
in value bool 1 : 1
out bool 2,3,4 : 0 1 0 1 1 1 0 1 1 1 1 1 1 1 0 1 0 0 1 1 1 1 1 1
case float32/2x3x4/1,a,b#13=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 1,a,b
in a int64 2 : 0 2
in b int64 2 : 3 3
arg value int 7
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 40e00000 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 40e00000
case float32/2x3x4/1,a,b#13=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 1,a,b
in a int64 2 : 0 2
in b int64 2 : 3 3
in value float32 2 : 3fee7809 3ffa59a8
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 3fee7809 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3ffa59a8
case float32/2x3x4/1,a,b#13=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 1,a,b
in a int64 2 : 0 2
in b int64 2 : 3 3
in value float32 1 : bfe0db5d
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe0db5d 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 bfe0db5d
case uint8/2x3x4/1,a,b#13=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str 1,a,b
in a int64 2 : 0 2
in b int64 2 : 3 3
arg value int 7
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 7 85 90 69 6 38 84 46 7
case uint8/2x3x4/1,a,b#13=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str 1,a,b
in a int64 2 : 0 2
in b int64 2 : 3 3
in value uint8 2 : 255 0
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 255 85 90 69 6 38 84 46 0
case uint8/2x3x4/1,a,b#13=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str 1,a,b
in a int64 2 : 0 2
in b int64 2 : 3 3
in value uint8 1 : 255
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 255 85 90 69 6 38 84 46 255
case bool/2x3x4/1,a,b#13=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 1,a,b
in a int64 2 : 0 2
in b int64 2 : 3 3
arg value bool 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 1 0 0 1 1 1 1 0 1
case bool/2x3x4/1,a,b#13=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 1,a,b
in a int64 2 : 0 2
in b int64 2 : 3 3
in value bool 2 : 1 0
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 1 0 0 1 1 1 1 0 0
case bool/2x3x4/1,a,b#13=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 1,a,b
in a int64 2 : 0 2
in b int64 2 : 3 3
in value bool 1 : 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 1 0 0 1 1 1 1 0 1
case float32/2x3x4/_,a,^1#14=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,^1
in a int64 2 : 2 0
arg value int 7
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 40e00000 bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 40e00000 be91adfc 3f93f523 bf91df52 40e00000 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 40e00000
case float32/2x3x4/_,a,^1#14=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,^1
in a int64 2 : 2 0
in value float32 2,2 : bfa540aa 3fec94f3 3dad246d bfe2d41e
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 3fec94f3 bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 bfa540aa be91adfc 3f93f523 bf91df52 bfe2d41e 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3dad246d
case float32/2x3x4/_,a,^1#14=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,^1
in a int64 2 : 2 0
in value float32 2 : bffa37f8 bfc83eb7
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 bfc83eb7 bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 bffa37f8 be91adfc 3f93f523 bf91df52 bfc83eb7 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 bffa37f8
case float32/2x3x4/_,a,^1#14=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,^1
in a int64 2 : 2 0
in value float32 1 : bfe0db5d
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 bfe0db5d bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 bfe0db5d be91adfc 3f93f523 bf91df52 bfe0db5d 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 bfe0db5d
case uint8/2x3x4/_,a,^1#14=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a,^1
in a int64 2 : 2 0
arg value int 7
out uint8 2,3,4 : 255 0 46 7 67 49 82 24 63 42 20 7 7 32 99 7 85 90 69 6 38 84 46 7
case uint8/2x3x4/_,a,^1#14=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a,^1
in a int64 2 : 2 0
in value uint8 2,2 : 255 0 16 47
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 255 7 32 99 47 85 90 69 6 38 84 46 16
case uint8/2x3x4/_,a,^1#14=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a,^1
in a int64 2 : 2 0
in value uint8 2 : 255 0
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 255 7 32 99 0 85 90 69 6 38 84 46 255
case uint8/2x3x4/_,a,^1#14=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,a,^1
in a int64 2 : 2 0
in value uint8 1 : 255
out uint8 2,3,4 : 255 0 46 255 67 49 82 24 63 42 20 255 7 32 99 255 85 90 69 6 38 84 46 255
case bool/2x3x4/_,a,^1#14=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a,^1
in a int64 2 : 2 0
arg value bool 1
out bool 2,3,4 : 0 1 0 1 1 1 0 1 1 1 1 1 1 1 0 1 0 0 1 1 1 1 0 1
case bool/2x3x4/_,a,^1#14=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a,^1
in a int64 2 : 2 0
in value bool 2,2 : 0 1 1 0
out bool 2,3,4 : 0 1 0 1 1 1 0 1 1 1 1 0 1 1 0 0 0 0 1 1 1 1 0 1
case bool/2x3x4/_,a,^1#14=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a,^1
in a int64 2 : 2 0
in value bool 2 : 1 1
out bool 2,3,4 : 0 1 0 1 1 1 0 1 1 1 1 1 1 1 0 1 0 0 1 1 1 1 0 1
case bool/2x3x4/_,a,^1#14=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a,^1
in a int64 2 : 2 0
in value bool 1 : 1
out bool 2,3,4 : 0 1 0 1 1 1 0 1 1 1 1 1 1 1 0 1 0 0 1 1 1 1 0 1
case float32/2x3x4/0..0,a,b#15=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 0..0,a,b
in a int64 2 : 1 1
in b int64 2,1 : 0 3
arg value int 7
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e 40e00000 bf0b18af bfe55ba0 40e00000 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/0..0,a,b#15=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 0..0,a,b
in a int64 2 : 1 1
in b int64 2,1 : 0 3
in value float32 1,2,2 : 3f2ea31e bf978bbb 3f9785b8 3fb49135
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bf978bbb bf0b18af bfe55ba0 3fb49135 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/0..0,a,b#15=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 0..0,a,b
in a int64 2 : 1 1
in b int64 2,1 : 0 3
in value float32 2 : bfa5ce16 bf32def8
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bf32def8 bf0b18af bfe55ba0 bf32def8 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/0..0,a,b#15=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 0..0,a,b
in a int64 2 : 1 1
in b int64 2,1 : 0 3
in value float32 1 : bfe0db5d
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bfe0db5d bf0b18af bfe55ba0 bfe0db5d 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case uint8/2x3x4/0..0,a,b#15=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str 0..0,a,b
in a int64 2 : 1 1
in b int64 2,1 : 0 3
arg value int 7
out uint8 2,3,4 : 255 0 46 0 7 49 82 7 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
case uint8/2x3x4/0..0,a,b#15=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str 0..0,a,b
in a int64 2 : 1 1
in b int64 2,1 : 0 3
in value uint8 1,2,2 : 255 0 87 23
out uint8 2,3,4 : 255 0 46 0 0 49 82 23 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
case uint8/2x3x4/0..0,a,b#15=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str 0..0,a,b
in a int64 2 : 1 1
in b int64 2,1 : 0 3
in value uint8 2 : 255 0
out uint8 2,3,4 : 255 0 46 0 0 49 82 0 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
case uint8/2x3x4/0..0,a,b#15=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str 0..0,a,b
in a int64 2 : 1 1
in b int64 2,1 : 0 3
in value uint8 1 : 255
out uint8 2,3,4 : 255 0 46 0 255 49 82 255 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
case bool/2x3x4/0..0,a,b#15=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 0..0,a,b
in a int64 2 : 1 1
in b int64 2,1 : 0 3
arg value bool 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case bool/2x3x4/0..0,a,b#15=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 0..0,a,b
in a int64 2 : 1 1
in b int64 2,1 : 0 3
in value bool 1,2,2 : 0 1 1 0
out bool 2,3,4 : 0 1 0 0 1 1 0 0 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case bool/2x3x4/0..0,a,b#15=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 0..0,a,b
in a int64 2 : 1 1
in b int64 2,1 : 0 3
in value bool 2 : 1 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case bool/2x3x4/0..0,a,b#15=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 0..0,a,b
in a int64 2 : 1 1
in b int64 2,1 : 0 3
in value bool 1 : 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case float32/2x3x4/a,b,_|-1#16=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a,b,_|-1
in a int64 2 : 1 0
in b int64 2 : 0 2
arg value int 7
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/a,b,_|-1#16=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a,b,_|-1
in a int64 2 : 1 0
in b int64 2 : 0 2
in value float32 2,4 : 3fe6460b 3f9cc427 bff7a635 bf8cdcb0 be4bbe73 3fa8dcf9 bf5f823e 3f5c2324
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3f5c2324 bf5f823e 3fa8dcf9 be4bbe73 bf8cdcb0 bff7a635 3f9cc427 3fe6460b 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/a,b,_|-1#16=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a,b,_|-1
in a int64 2 : 1 0
in b int64 2 : 0 2
in value float32 4 : 3eb82fa2 3da83391 bf0232c9 3e00a988
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3e00a988 bf0232c9 3da83391 3eb82fa2 3e00a988 bf0232c9 3da83391 3eb82fa2 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/a,b,_|-1#16=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a,b,_|-1
in a int64 2 : 1 0
in b int64 2 : 0 2
in value float32 1 : bfe0db5d
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case uint8/2x3x4/a,b,_|-1#16=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a,b,_|-1
in a int64 2 : 1 0
in b int64 2 : 0 2
arg value int 7
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 7 7 7 7 7 7 7 7 85 90 69 6 38 84 46 43
case uint8/2x3x4/a,b,_|-1#16=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a,b,_|-1
in a int64 2 : 1 0
in b int64 2 : 0 2
in value uint8 2,4 : 255 0 60 90 76 14 7 12
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 12 7 14 76 90 60 0 255 85 90 69 6 38 84 46 43
case uint8/2x3x4/a,b,_|-1#16=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a,b,_|-1
in a int64 2 : 1 0
in b int64 2 : 0 2
in value uint8 4 : 255 0 86 63
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 86 0 255 63 86 0 255 85 90 69 6 38 84 46 43
case uint8/2x3x4/a,b,_|-1#16=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str a,b,_|-1
in a int64 2 : 1 0
in b int64 2 : 0 2
in value uint8 1 : 255
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 255 255 255 255 255 255 255 255 85 90 69 6 38 84 46 43
case bool/2x3x4/a,b,_|-1#16=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a,b,_|-1
in a int64 2 : 1 0
in b int64 2 : 0 2
arg value bool 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 1 1 0 0 1 1 1 1 0 1
case bool/2x3x4/a,b,_|-1#16=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a,b,_|-1
in a int64 2 : 1 0
in b int64 2 : 0 2
in value bool 2,4 : 1 0 1 1 1 0 1 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 0 1 1 1 0 1 0 0 1 1 1 1 0 1
case bool/2x3x4/a,b,_|-1#16=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a,b,_|-1
in a int64 2 : 1 0
in b int64 2 : 0 2
in value bool 4 : 1 1 0 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 0 1 1 1 0 1 1 0 0 1 1 1 1 0 1
case bool/2x3x4/a,b,_|-1#16=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a,b,_|-1
in a int64 2 : 1 0
in b int64 2 : 0 2
in value bool 1 : 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 1 1 0 0 1 1 1 1 0 1
case float32/2x3x4/rest,1,a#17=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,1,a
in a int64 2 : 0 3
arg value int 7
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e 40e00000 bf0b18af bfe55ba0 40e00000 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 40e00000 3fab730a 3f46680a 40e00000 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/rest,1,a#17=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,1,a
in a int64 2 : 0 3
in value float32 2,2 : bf39c657 bfd3c163 3fc76eed 3e67b579
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bf39c657 bf0b18af bfe55ba0 bfd3c163 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3fc76eed 3fab730a 3f46680a 3e67b579 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/rest,1,a#17=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,1,a
in a int64 2 : 0 3
in value float32 2 : 3f35be90 3f93da74
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e 3f35be90 bf0b18af bfe55ba0 3f93da74 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f35be90 3fab730a 3f46680a 3f93da74 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/rest,1,a#17=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,1,a
in a int64 2 : 0 3
in value float32 1 : bfe0db5d
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bfe0db5d bf0b18af bfe55ba0 bfe0db5d 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 bfe0db5d 3fab730a 3f46680a bfe0db5d 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case uint8/2x3x4/rest,1,a#17=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,1,a
in a int64 2 : 0 3
arg value int 7
out uint8 2,3,4 : 255 0 46 0 7 49 82 7 63 42 20 12 7 32 99 33 7 90 69 7 38 84 46 43
case uint8/2x3x4/rest,1,a#17=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,1,a
in a int64 2 : 0 3
in value uint8 2,2 : 255 0 51 91
out uint8 2,3,4 : 255 0 46 0 255 49 82 0 63 42 20 12 7 32 99 33 51 90 69 91 38 84 46 43
case uint8/2x3x4/rest,1,a#17=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,1,a
in a int64 2 : 0 3
in value uint8 2 : 255 0
out uint8 2,3,4 : 255 0 46 0 255 49 82 0 63 42 20 12 7 32 99 33 255 90 69 0 38 84 46 43
case uint8/2x3x4/rest,1,a#17=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,1,a
in a int64 2 : 0 3
in value uint8 1 : 255
out uint8 2,3,4 : 255 0 46 0 255 49 82 255 63 42 20 12 7 32 99 33 255 90 69 255 38 84 46 43
case bool/2x3x4/rest,1,a#17=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,1,a
in a int64 2 : 0 3
arg value bool 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 1 0 1 1 1 1 0 1
case bool/2x3x4/rest,1,a#17=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,1,a
in a int64 2 : 0 3
in value bool 2,2 : 0 0 0 1
out bool 2,3,4 : 0 1 0 0 0 1 0 0 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case bool/2x3x4/rest,1,a#17=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,1,a
in a int64 2 : 0 3
in value bool 2 : 1 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 1 0 1 1 1 1 0 1
case bool/2x3x4/rest,1,a#17=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,1,a
in a int64 2 : 0 3
in value bool 1 : 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 1 0 1 1 1 1 0 1
case float32/2x3x4/rest#18=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest
arg value int 7
out float32 2,3,4 : 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000
case float32/2x3x4/rest#18=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest
in value float32 2,3,4 : 3ff5c455 be8639c2 3ffb0d88 bf2df1c2 3d07e17e bcb6f5e2 3fe1f95e bfa7d5e1 3f02d57e 3e6a6b8d bfc8af14 be4a25d7 bf5b361c bfac1ca7 bfcff551 3f05a096 3fa9d699 3f4fb284 3f94cba2 3fb15a1d bfcc46f0 bdf8a512 bfde69c2 bf8f965b
out float32 2,3,4 : 3ff5c455 be8639c2 3ffb0d88 bf2df1c2 3d07e17e bcb6f5e2 3fe1f95e bfa7d5e1 3f02d57e 3e6a6b8d bfc8af14 be4a25d7 bf5b361c bfac1ca7 bfcff551 3f05a096 3fa9d699 3f4fb284 3f94cba2 3fb15a1d bfcc46f0 bdf8a512 bfde69c2 bf8f965b
case float32/2x3x4/rest#18=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest
in value float32 4 : 3fab2e09 bf8656e7 bfe1aa9f bfa5eb99
out float32 2,3,4 : 3fab2e09 bf8656e7 bfe1aa9f bfa5eb99 3fab2e09 bf8656e7 bfe1aa9f bfa5eb99 3fab2e09 bf8656e7 bfe1aa9f bfa5eb99 3fab2e09 bf8656e7 bfe1aa9f bfa5eb99 3fab2e09 bf8656e7 bfe1aa9f bfa5eb99 3fab2e09 bf8656e7 bfe1aa9f bfa5eb99
case float32/2x3x4/rest#18=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest
in value float32 1 : bfe0db5d
out float32 2,3,4 : bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d
case uint8/2x3x4/rest#18=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest
arg value int 7
out uint8 2,3,4 : 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7
case uint8/2x3x4/rest#18=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest
in value uint8 2,3,4 : 255 0 4 8 68 47 32 89 58 39 30 1 19 76 92 41 25 34 29 92 88 74 47 22
out uint8 2,3,4 : 255 0 4 8 68 47 32 89 58 39 30 1 19 76 92 41 25 34 29 92 88 74 47 22
case uint8/2x3x4/rest#18=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest
in value uint8 4 : 255 0 0 88
out uint8 2,3,4 : 255 0 0 88 255 0 0 88 255 0 0 88 255 0 0 88 255 0 0 88 255 0 0 88
case uint8/2x3x4/rest#18=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest
in value uint8 1 : 255
out uint8 2,3,4 : 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255
case bool/2x3x4/rest#18=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest
arg value bool 1
out bool 2,3,4 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case bool/2x3x4/rest#18=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest
in value bool 2,3,4 : 1 0 1 0 1 0 0 0 1 1 1 0 0 1 1 1 0 1 1 0 0 0 1 1
out bool 2,3,4 : 1 0 1 0 1 0 0 0 1 1 1 0 0 1 1 1 0 1 1 0 0 0 1 1
case bool/2x3x4/rest#18=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest
in value bool 4 : 0 0 0 1
out bool 2,3,4 : 0 0 0 1 0 0 0 1 0 0 0 1 0 0 0 1 0 0 0 1 0 0 0 1
case bool/2x3x4/rest#18=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest
in value bool 1 : 1
out bool 2,3,4 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case float32/2x3x4/rest,0#19=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,0
arg value int 7
out float32 2,3,4 : 40e00000 bff4b6ac 3f5c9e11 beaebb7e 40e00000 bf0b18af bfe55ba0 bf6367fe 40e00000 bf344a09 bbbb4cc4 3f90a365 40e00000 3f93f523 bf91df52 bfe62094 40e00000 3fab730a 3f46680a bfcf7610 40e00000 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/rest,0#19=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,0
in value float32 2,3 : 3dc522be 3ff9c0f3 bf5041f6 3fc33a4d bf946849 bf5b487d
out float32 2,3,4 : 3dc522be bff4b6ac 3f5c9e11 beaebb7e 3ff9c0f3 bf0b18af bfe55ba0 bf6367fe bf5041f6 bf344a09 bbbb4cc4 3f90a365 3fc33a4d 3f93f523 bf91df52 bfe62094 bf946849 3fab730a 3f46680a bfcf7610 bf5b487d 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/rest,0#19=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,0
in value float32 3 : be9bfac9 be9fe4c8 3f3df431
out float32 2,3,4 : be9bfac9 bff4b6ac 3f5c9e11 beaebb7e be9fe4c8 bf0b18af bfe55ba0 bf6367fe 3f3df431 bf344a09 bbbb4cc4 3f90a365 be9bfac9 3f93f523 bf91df52 bfe62094 be9fe4c8 3fab730a 3f46680a bfcf7610 3f3df431 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/rest,0#19=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,0
in value float32 1 : bfe0db5d
out float32 2,3,4 : bfe0db5d bff4b6ac 3f5c9e11 beaebb7e bfe0db5d bf0b18af bfe55ba0 bf6367fe bfe0db5d bf344a09 bbbb4cc4 3f90a365 bfe0db5d 3f93f523 bf91df52 bfe62094 bfe0db5d 3fab730a 3f46680a bfcf7610 bfe0db5d 3f33f6d1 3fa97e50 3f8f2105
case uint8/2x3x4/rest,0#19=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,0
arg value int 7
out uint8 2,3,4 : 7 0 46 0 7 49 82 24 7 42 20 12 7 32 99 33 7 90 69 6 7 84 46 43
case uint8/2x3x4/rest,0#19=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,0
in value uint8 2,3 : 255 0 46 64 36 80
out uint8 2,3,4 : 255 0 46 0 0 49 82 24 46 42 20 12 64 32 99 33 36 90 69 6 80 84 46 43
case uint8/2x3x4/rest,0#19=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,0
in value uint8 3 : 255 0 2
out uint8 2,3,4 : 255 0 46 0 0 49 82 24 2 42 20 12 255 32 99 33 0 90 69 6 2 84 46 43
case uint8/2x3x4/rest,0#19=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,0
in value uint8 1 : 255
out uint8 2,3,4 : 255 0 46 0 255 49 82 24 255 42 20 12 255 32 99 33 255 90 69 6 255 84 46 43
case bool/2x3x4/rest,0#19=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,0
arg value bool 1
out bool 2,3,4 : 1 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 1 0 1 1 1 1 0 1
case bool/2x3x4/rest,0#19=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,0
in value bool 2,3 : 1 0 1 0 1 0
out bool 2,3,4 : 1 1 0 0 0 1 0 1 1 1 1 1 0 1 0 0 1 0 1 1 0 1 0 1
case bool/2x3x4/rest,0#19=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,0
in value bool 3 : 1 0 1
out bool 2,3,4 : 1 1 0 0 0 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case bool/2x3x4/rest,0#19=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,0
in value bool 1 : 1
out bool 2,3,4 : 1 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 1 0 1 1 1 1 0 1
case float32/2x3x4/0,rest,^1#20=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 0,rest,^1
arg value int 7
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 40e00000 bffc41a2 bf0b18af bfe55ba0 40e00000 3fb4b95c bf344a09 bbbb4cc4 40e00000 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/0,rest,^1#20=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 0,rest,^1
in value float32 3 : 3faf81ad 3f4c7653 3fc76432
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 3faf81ad bffc41a2 bf0b18af bfe55ba0 3f4c7653 3fb4b95c bf344a09 bbbb4cc4 3fc76432 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/0,rest,^1#20=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 0,rest,^1
in value float32 1 : bfe0db5d
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 bfe0db5d bffc41a2 bf0b18af bfe55ba0 bfe0db5d 3fb4b95c bf344a09 bbbb4cc4 bfe0db5d be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case uint8/2x3x4/0,rest,^1#20=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str 0,rest,^1
arg value int 7
out uint8 2,3,4 : 255 0 46 7 67 49 82 7 63 42 20 7 7 32 99 33 85 90 69 6 38 84 46 43
case uint8/2x3x4/0,rest,^1#20=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str 0,rest,^1
in value uint8 3 : 255 0 8
out uint8 2,3,4 : 255 0 46 255 67 49 82 0 63 42 20 8 7 32 99 33 85 90 69 6 38 84 46 43
case uint8/2x3x4/0,rest,^1#20=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str 0,rest,^1
in value uint8 1 : 255
out uint8 2,3,4 : 255 0 46 255 67 49 82 255 63 42 20 255 7 32 99 33 85 90 69 6 38 84 46 43
case bool/2x3x4/0,rest,^1#20=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 0,rest,^1
arg value bool 1
out bool 2,3,4 : 0 1 0 1 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case bool/2x3x4/0,rest,^1#20=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 0,rest,^1
in value bool 3 : 0 1 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case bool/2x3x4/0,rest,^1#20=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 0,rest,^1
in value bool 1 : 1
out bool 2,3,4 : 0 1 0 1 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case float32/2x3x4/rest,new#21=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,new
arg value int 7
out float32 2,3,4 : 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000
case float32/2x3x4/rest,new#21=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,new
in value float32 2,3,4,1 : 3f5b8e4f 3fc030aa bd9d80e2 3f59e9ff 3fca92de 3ffdc6be bf15b664 3dd36980 bfce91a4 bf690684 bfe51055 3fd444d4 bfc33c19 3f781ad7 3fed6898 3fc33a16 bf63334e bfb0045f bf902c7e 3fa847dd 3f228f57 be3d345f 3fe9fb72 3eb42c61
out float32 2,3,4 : 3f5b8e4f 3fc030aa bd9d80e2 3f59e9ff 3fca92de 3ffdc6be bf15b664 3dd36980 bfce91a4 bf690684 bfe51055 3fd444d4 bfc33c19 3f781ad7 3fed6898 3fc33a16 bf63334e bfb0045f bf902c7e 3fa847dd 3f228f57 be3d345f 3fe9fb72 3eb42c61
case float32/2x3x4/rest,new#21=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,new
in value float32 1 : be3966cc
out float32 2,3,4 : be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc be3966cc
case float32/2x3x4/rest,new#21=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,new
in value float32 1 : bfe0db5d
out float32 2,3,4 : bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d
case uint8/2x3x4/rest,new#21=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,new
arg value int 7
out uint8 2,3,4 : 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7
case uint8/2x3x4/rest,new#21=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,new
in value uint8 2,3,4,1 : 255 0 56 81 37 83 74 88 74 40 1 15 28 21 68 15 28 33 32 27 95 73 76 59
out uint8 2,3,4 : 255 0 56 81 37 83 74 88 74 40 1 15 28 21 68 15 28 33 32 27 95 73 76 59
case uint8/2x3x4/rest,new#21=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,new
in value uint8 1 : 255
out uint8 2,3,4 : 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255
case uint8/2x3x4/rest,new#21=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str rest,new
in value uint8 1 : 255
out uint8 2,3,4 : 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255
case bool/2x3x4/rest,new#21=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,new
arg value bool 1
out bool 2,3,4 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case bool/2x3x4/rest,new#21=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,new
in value bool 2,3,4,1 : 1 0 0 0 1 1 0 1 0 0 0 1 0 0 1 0 1 1 1 0 0 0 1 1
out bool 2,3,4 : 1 0 0 0 1 1 0 1 0 0 0 1 0 0 1 0 1 1 1 0 0 0 1 1
case bool/2x3x4/rest,new#21=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,new
in value bool 1 : 1
out bool 2,3,4 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case bool/2x3x4/rest,new#21=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,new
in value bool 1 : 1
out bool 2,3,4 : 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case float32/2x3x4/1,rest#22=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 1,rest
arg value int 7
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000 40e00000
case float32/2x3x4/1,rest#22=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 1,rest
in value float32 3,4 : be3b78e7 bf41b68b 3fa772e4 bf047941 bf955e75 3f060bee 3fd8bf1e bf05d245 3fca04c4 3ff70aab bf071136 bfe862df
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be3b78e7 bf41b68b 3fa772e4 bf047941 bf955e75 3f060bee 3fd8bf1e bf05d245 3fca04c4 3ff70aab bf071136 bfe862df
case float32/2x3x4/1,rest#22=last
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 1,rest
in value float32 4 : 3fc9e474 bf6765ec bfc34653 bfe4b0d1
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 3fc9e474 bf6765ec bfc34653 bfe4b0d1 3fc9e474 bf6765ec bfc34653 bfe4b0d1 3fc9e474 bf6765ec bfc34653 bfe4b0d1
case float32/2x3x4/1,rest#22=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 1,rest
in value float32 1 : bfe0db5d
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d bfe0db5d
case uint8/2x3x4/1,rest#22=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str 1,rest
arg value int 7
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 7 7 7 7 7 7 7 7 7 7 7
case uint8/2x3x4/1,rest#22=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str 1,rest
in value uint8 3,4 : 255 0 8 87 70 75 60 83 96 48 45 3
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 255 0 8 87 70 75 60 83 96 48 45 3
case uint8/2x3x4/1,rest#22=last
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str 1,rest
in value uint8 4 : 255 0 49 79
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 255 0 49 79 255 0 49 79 255 0 49 79
case uint8/2x3x4/1,rest#22=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str 1,rest
in value uint8 1 : 255
out uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 255 255 255 255 255 255 255 255 255 255 255 255
case bool/2x3x4/1,rest#22=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 1,rest
arg value bool 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case bool/2x3x4/1,rest#22=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 1,rest
in value bool 3,4 : 1 0 1 1 0 1 1 1 1 1 1 0
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 0 1 1 0 1 1 1 1 1 1 0
case bool/2x3x4/1,rest#22=last
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 1,rest
in value bool 4 : 1 0 1 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 0 1 1 1 0 1 1 1 0 1 1
case bool/2x3x4/1,rest#22=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 1,rest
in value bool 1 : 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
case float32/2x3x4/_,1,2,rest#23=number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,1,2,rest
arg value int 7
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af 40e00000 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 40e00000 bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/_,1,2,rest#23=each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,1,2,rest
in value float32 2 : bf8fb7ad be0549dd
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bf8fb7ad bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a be0549dd bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/_,1,2,rest#23=one
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,1,2,rest
in value float32 1 : bfe0db5d
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe0db5d bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a bfe0db5d bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case uint8/2x3x4/_,1,2,rest#23=number
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,1,2,rest
arg value int 7
out uint8 2,3,4 : 255 0 46 0 67 49 7 24 63 42 20 12 7 32 99 33 85 90 7 6 38 84 46 43
case uint8/2x3x4/_,1,2,rest#23=each
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,1,2,rest
in value uint8 2 : 255 0
out uint8 2,3,4 : 255 0 46 0 67 49 255 24 63 42 20 12 7 32 99 33 85 90 0 6 38 84 46 43
case uint8/2x3x4/_,1,2,rest#23=one
tol 0
in x uint8 2,3,4 : 255 0 46 0 67 49 82 24 63 42 20 12 7 32 99 33 85 90 69 6 38 84 46 43
arg index str _,1,2,rest
in value uint8 1 : 255
out uint8 2,3,4 : 255 0 46 0 67 49 255 24 63 42 20 12 7 32 99 33 85 90 255 6 38 84 46 43
case bool/2x3x4/_,1,2,rest#23=number
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,1,2,rest
arg value bool 1
out bool 2,3,4 : 0 1 0 0 1 1 1 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case bool/2x3x4/_,1,2,rest#23=each
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,1,2,rest
in value bool 2 : 0 1
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case bool/2x3x4/_,1,2,rest#23=one
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,1,2,rest
in value bool 1 : 1
out bool 2,3,4 : 0 1 0 0 1 1 1 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case complex128/3x4/_,1=number
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str _,1
arg value complex 3ff0000000000000 4000000000000000
out complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff0000000000000 4000000000000000 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3ff0000000000000 4000000000000000 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3ff0000000000000 4000000000000000 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
case complex128/3x4/_,1=real
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str _,1
arg value int 7
out complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 401c000000000000 0000000000000000 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 401c000000000000 0000000000000000 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 401c000000000000 0000000000000000 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
case complex128/3x4/_,1=half
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str _,1
arg value float 3fe0000000000000
out complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3fe0000000000000 0000000000000000 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fe0000000000000 0000000000000000 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe0000000000000 0000000000000000 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
case complex128/3x4/1=number
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str 1
arg value complex 3ff0000000000000 4000000000000000
out complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3ff0000000000000 4000000000000000 3ff0000000000000 4000000000000000 3ff0000000000000 4000000000000000 3ff0000000000000 4000000000000000 bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
case complex128/3x4/1=real
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str 1
arg value int 7
out complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 401c000000000000 0000000000000000 401c000000000000 0000000000000000 401c000000000000 0000000000000000 401c000000000000 0000000000000000 bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
case complex128/3x4/1=half
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str 1
arg value float 3fe0000000000000
out complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fe0000000000000 0000000000000000 3fe0000000000000 0000000000000000 3fe0000000000000 0000000000000000 3fe0000000000000 0000000000000000 bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
case complex128/3x4/_|-1,_|2=number
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str _|-1,_|2
arg value complex 3ff0000000000000 4000000000000000
out complex128 3,4 : 3ff0000000000000 4000000000000000 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3ff0000000000000 4000000000000000 bffec34a412bab28 bfe2c67cc57f5e20 3ff0000000000000 4000000000000000 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3ff0000000000000 4000000000000000 3ff7e137e58624d4 3fff4fec2a19619c 3ff0000000000000 4000000000000000 3fe9a315a6c5cabc 3ffa7e69a802da04 3ff0000000000000 4000000000000000 3ff2e63c5506c6ac 3fdb6288f8edeaa8
case complex128/3x4/_|-1,_|2=real
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str _|-1,_|2
arg value int 7
out complex128 3,4 : 401c000000000000 0000000000000000 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 401c000000000000 0000000000000000 bffec34a412bab28 bfe2c67cc57f5e20 401c000000000000 0000000000000000 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 401c000000000000 0000000000000000 3ff7e137e58624d4 3fff4fec2a19619c 401c000000000000 0000000000000000 3fe9a315a6c5cabc 3ffa7e69a802da04 401c000000000000 0000000000000000 3ff2e63c5506c6ac 3fdb6288f8edeaa8
case complex128/3x4/_|-1,_|2=half
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str _|-1,_|2
arg value float 3fe0000000000000
out complex128 3,4 : 3fe0000000000000 0000000000000000 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe0000000000000 0000000000000000 bffec34a412bab28 bfe2c67cc57f5e20 3fe0000000000000 0000000000000000 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fe0000000000000 0000000000000000 3ff7e137e58624d4 3fff4fec2a19619c 3fe0000000000000 0000000000000000 3fe9a315a6c5cabc 3ffa7e69a802da04 3fe0000000000000 0000000000000000 3ff2e63c5506c6ac 3fdb6288f8edeaa8
case complex128/3x4/^1,0=number
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str ^1,0
arg value complex 3ff0000000000000 4000000000000000
out complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c 3ff0000000000000 4000000000000000 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
case complex128/3x4/^1,0=real
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str ^1,0
arg value int 7
out complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c 401c000000000000 0000000000000000 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
case complex128/3x4/^1,0=half
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str ^1,0
arg value float 3fe0000000000000
out complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c 3fe0000000000000 0000000000000000 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
case complex128/3x4/0,1..2=number
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str 0,1..2
arg value complex 3ff0000000000000 4000000000000000
out complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff0000000000000 4000000000000000 3ff0000000000000 4000000000000000 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
case complex128/3x4/0,1..2=real
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str 0,1..2
arg value int 7
out complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 401c000000000000 0000000000000000 401c000000000000 0000000000000000 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
case complex128/3x4/0,1..2=half
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str 0,1..2
arg value float 3fe0000000000000
out complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3fe0000000000000 0000000000000000 3fe0000000000000 0000000000000000 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
case complex128/3x4/1=float32
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str 1
in value float32 4 : bfcb55f2 bf983cf2 bf6ccc34 3f72b66a
out complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 bff96abe40000000 0000000000000000 bff3079e40000000 0000000000000000 bfed998680000000 0000000000000000 3fee56cd40000000 0000000000000000 bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
case complex64/3x4/_,1=number
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str _,1
arg value complex 3ff0000000000000 4000000000000000
out complex64 3,4 : bd6fe614 bfe8fa4f 3f800000 40000000 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3f800000 40000000 bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 3f800000 40000000 3efeba2a 3e5bba0c bec92707 bd5d5990
case complex64/3x4/_,1=real
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str _,1
arg value int 7
out complex64 3,4 : bd6fe614 bfe8fa4f 40e00000 00000000 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 40e00000 00000000 bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 40e00000 00000000 3efeba2a 3e5bba0c bec92707 bd5d5990
case complex64/3x4/_,1=half
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str _,1
arg value float 3fe0000000000000
out complex64 3,4 : bd6fe614 bfe8fa4f 3f000000 00000000 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3f000000 00000000 bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 3f000000 00000000 3efeba2a 3e5bba0c bec92707 bd5d5990
case complex64/3x4/1=number
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str 1
arg value complex 3ff0000000000000 4000000000000000
out complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3f800000 40000000 3f800000 40000000 3f800000 40000000 3f800000 40000000 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
case complex64/3x4/1=real
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str 1
arg value int 7
out complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 40e00000 00000000 40e00000 00000000 40e00000 00000000 40e00000 00000000 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
case complex64/3x4/1=half
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str 1
arg value float 3fe0000000000000
out complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3f000000 00000000 3f000000 00000000 3f000000 00000000 3f000000 00000000 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
case complex64/3x4/_|-1,_|2=number
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str _|-1,_|2
arg value complex 3ff0000000000000 4000000000000000
out complex64 3,4 : 3f800000 40000000 3fc0f64e bfa6164d 3f800000 40000000 bffe0346 bf459c5a 3f800000 40000000 3fb76861 bf7af12f 3f800000 40000000 bf619fc7 3ea32246 3f800000 40000000 bf8da10c bfbe1633 3f800000 40000000 bec92707 bd5d5990
case complex64/3x4/_|-1,_|2=real
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str _|-1,_|2
arg value int 7
out complex64 3,4 : 40e00000 00000000 3fc0f64e bfa6164d 40e00000 00000000 bffe0346 bf459c5a 40e00000 00000000 3fb76861 bf7af12f 40e00000 00000000 bf619fc7 3ea32246 40e00000 00000000 bf8da10c bfbe1633 40e00000 00000000 bec92707 bd5d5990
case complex64/3x4/_|-1,_|2=half
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str _|-1,_|2
arg value float 3fe0000000000000
out complex64 3,4 : 3f000000 00000000 3fc0f64e bfa6164d 3f000000 00000000 bffe0346 bf459c5a 3f000000 00000000 3fb76861 bf7af12f 3f000000 00000000 bf619fc7 3ea32246 3f000000 00000000 bf8da10c bfbe1633 3f000000 00000000 bec92707 bd5d5990
case complex64/3x4/^1,0=number
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str ^1,0
arg value complex 3ff0000000000000 4000000000000000
out complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3f800000 40000000 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
case complex64/3x4/^1,0=real
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str ^1,0
arg value int 7
out complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 40e00000 00000000 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
case complex64/3x4/^1,0=half
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str ^1,0
arg value float 3fe0000000000000
out complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3f000000 00000000 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
case complex64/3x4/0,1..2=number
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str 0,1..2
arg value complex 3ff0000000000000 4000000000000000
out complex64 3,4 : bd6fe614 bfe8fa4f 3f800000 40000000 3f800000 40000000 bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
case complex64/3x4/0,1..2=real
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str 0,1..2
arg value int 7
out complex64 3,4 : bd6fe614 bfe8fa4f 40e00000 00000000 40e00000 00000000 bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
case complex64/3x4/0,1..2=half
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str 0,1..2
arg value float 3fe0000000000000
out complex64 3,4 : bd6fe614 bfe8fa4f 3f000000 00000000 3f000000 00000000 bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
case complex64/3x4/1=float32
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str 1
in value float32 4 : 3e82177b 3ed10cc3 3faec34d 3f25f0f1
out complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3e82177b 00000000 3ed10cc3 00000000 3faec34d 00000000 3f25f0f1 00000000 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
"""
