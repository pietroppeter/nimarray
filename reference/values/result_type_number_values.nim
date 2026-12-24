## NumPy's values for `result_type_number`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const resultTypeNumberCases* = """
nimarray-reference 1
numpy 2.5.5
function result_type_number
case bool+True
tol 0
in x bool 0 :
arg number bool 1
out bool 0 :
case bool+1
tol 0
in x bool 0 :
arg number int 1
out int64 0 :
case bool+-1
tol 0
in x bool 0 :
arg number int -1
out int64 0 :
case bool+300
tol 0
in x bool 0 :
arg number int 300
out int64 0 :
case bool+1.5
tol 0
in x bool 0 :
arg number float 3ff8000000000000
out float64 0 :
case int8+True
tol 0
in x int8 0 :
arg number bool 1
out int8 0 :
case int8+1
tol 0
in x int8 0 :
arg number int 1
out int8 0 :
case int8+-1
tol 0
in x int8 0 :
arg number int -1
out int8 0 :
case int8+300
tol 0
in x int8 0 :
arg number int 300
out int8 0 :
case int8+1.5
tol 0
in x int8 0 :
arg number float 3ff8000000000000
out float64 0 :
case int16+True
tol 0
in x int16 0 :
arg number bool 1
out int16 0 :
case int16+1
tol 0
in x int16 0 :
arg number int 1
out int16 0 :
case int16+-1
tol 0
in x int16 0 :
arg number int -1
out int16 0 :
case int16+300
tol 0
in x int16 0 :
arg number int 300
out int16 0 :
case int16+1.5
tol 0
in x int16 0 :
arg number float 3ff8000000000000
out float64 0 :
case int32+True
tol 0
in x int32 0 :
arg number bool 1
out int32 0 :
case int32+1
tol 0
in x int32 0 :
arg number int 1
out int32 0 :
case int32+-1
tol 0
in x int32 0 :
arg number int -1
out int32 0 :
case int32+300
tol 0
in x int32 0 :
arg number int 300
out int32 0 :
case int32+1.5
tol 0
in x int32 0 :
arg number float 3ff8000000000000
out float64 0 :
case int64+True
tol 0
in x int64 0 :
arg number bool 1
out int64 0 :
case int64+1
tol 0
in x int64 0 :
arg number int 1
out int64 0 :
case int64+-1
tol 0
in x int64 0 :
arg number int -1
out int64 0 :
case int64+300
tol 0
in x int64 0 :
arg number int 300
out int64 0 :
case int64+1.5
tol 0
in x int64 0 :
arg number float 3ff8000000000000
out float64 0 :
case uint8+True
tol 0
in x uint8 0 :
arg number bool 1
out uint8 0 :
case uint8+1
tol 0
in x uint8 0 :
arg number int 1
out uint8 0 :
case uint8+-1
tol 0
in x uint8 0 :
arg number int -1
out uint8 0 :
case uint8+300
tol 0
in x uint8 0 :
arg number int 300
out uint8 0 :
case uint8+1.5
tol 0
in x uint8 0 :
arg number float 3ff8000000000000
out float64 0 :
case uint16+True
tol 0
in x uint16 0 :
arg number bool 1
out uint16 0 :
case uint16+1
tol 0
in x uint16 0 :
arg number int 1
out uint16 0 :
case uint16+-1
tol 0
in x uint16 0 :
arg number int -1
out uint16 0 :
case uint16+300
tol 0
in x uint16 0 :
arg number int 300
out uint16 0 :
case uint16+1.5
tol 0
in x uint16 0 :
arg number float 3ff8000000000000
out float64 0 :
case uint32+True
tol 0
in x uint32 0 :
arg number bool 1
out uint32 0 :
case uint32+1
tol 0
in x uint32 0 :
arg number int 1
out uint32 0 :
case uint32+-1
tol 0
in x uint32 0 :
arg number int -1
out uint32 0 :
case uint32+300
tol 0
in x uint32 0 :
arg number int 300
out uint32 0 :
case uint32+1.5
tol 0
in x uint32 0 :
arg number float 3ff8000000000000
out float64 0 :
case uint64+True
tol 0
in x uint64 0 :
arg number bool 1
out uint64 0 :
case uint64+1
tol 0
in x uint64 0 :
arg number int 1
out uint64 0 :
case uint64+-1
tol 0
in x uint64 0 :
arg number int -1
out uint64 0 :
case uint64+300
tol 0
in x uint64 0 :
arg number int 300
out uint64 0 :
case uint64+1.5
tol 0
in x uint64 0 :
arg number float 3ff8000000000000
out float64 0 :
case float32+True
tol 0
in x float32 0 :
arg number bool 1
out float32 0 :
case float32+1
tol 0
in x float32 0 :
arg number int 1
out float32 0 :
case float32+-1
tol 0
in x float32 0 :
arg number int -1
out float32 0 :
case float32+300
tol 0
in x float32 0 :
arg number int 300
out float32 0 :
case float32+1.5
tol 0
in x float32 0 :
arg number float 3ff8000000000000
out float32 0 :
case float64+True
tol 0
in x float64 0 :
arg number bool 1
out float64 0 :
case float64+1
tol 0
in x float64 0 :
arg number int 1
out float64 0 :
case float64+-1
tol 0
in x float64 0 :
arg number int -1
out float64 0 :
case float64+300
tol 0
in x float64 0 :
arg number int 300
out float64 0 :
case float64+1.5
tol 0
in x float64 0 :
arg number float 3ff8000000000000
out float64 0 :
case complex64+True
tol 0
in x complex64 0 :
arg number bool 1
out complex64 0 :
case complex64+1
tol 0
in x complex64 0 :
arg number int 1
out complex64 0 :
case complex64+-1
tol 0
in x complex64 0 :
arg number int -1
out complex64 0 :
case complex64+300
tol 0
in x complex64 0 :
arg number int 300
out complex64 0 :
case complex64+1.5
tol 0
in x complex64 0 :
arg number float 3ff8000000000000
out complex64 0 :
case complex128+True
tol 0
in x complex128 0 :
arg number bool 1
out complex128 0 :
case complex128+1
tol 0
in x complex128 0 :
arg number int 1
out complex128 0 :
case complex128+-1
tol 0
in x complex128 0 :
arg number int -1
out complex128 0 :
case complex128+300
tol 0
in x complex128 0 :
arg number int 300
out complex128 0 :
case complex128+1.5
tol 0
in x complex128 0 :
arg number float 3ff8000000000000
out complex128 0 :
case bool+complex
tol 0
in x bool 0 :
arg number complex 0000000000000000 3ff0000000000000
out complex128 0 :
case int8+complex
tol 0
in x int8 0 :
arg number complex 0000000000000000 3ff0000000000000
out complex128 0 :
case int64+complex
tol 0
in x int64 0 :
arg number complex 0000000000000000 3ff0000000000000
out complex128 0 :
case uint8+complex
tol 0
in x uint8 0 :
arg number complex 0000000000000000 3ff0000000000000
out complex128 0 :
case float32+complex
tol 0
in x float32 0 :
arg number complex 0000000000000000 3ff0000000000000
out complex64 0 :
case float64+complex
tol 0
in x float64 0 :
arg number complex 0000000000000000 3ff0000000000000
out complex128 0 :
case complex64+complex
tol 0
in x complex64 0 :
arg number complex 0000000000000000 3ff0000000000000
out complex64 0 :
case complex128+complex
tol 0
in x complex128 0 :
arg number complex 0000000000000000 3ff0000000000000
out complex128 0 :
"""
