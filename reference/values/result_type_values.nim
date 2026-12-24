## NumPy's values for `result_type`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const resultTypeCases* = """
nimarray-reference 1
numpy 2.5.5
function result_type
case bool+bool
tol 0
in x1 bool 0 :
in x2 bool 0 :
out bool 0 :
case bool+int8
tol 0
in x1 bool 0 :
in x2 int8 0 :
out int8 0 :
case bool+int16
tol 0
in x1 bool 0 :
in x2 int16 0 :
out int16 0 :
case bool+int32
tol 0
in x1 bool 0 :
in x2 int32 0 :
out int32 0 :
case bool+int64
tol 0
in x1 bool 0 :
in x2 int64 0 :
out int64 0 :
case bool+uint8
tol 0
in x1 bool 0 :
in x2 uint8 0 :
out uint8 0 :
case bool+uint16
tol 0
in x1 bool 0 :
in x2 uint16 0 :
out uint16 0 :
case bool+uint32
tol 0
in x1 bool 0 :
in x2 uint32 0 :
out uint32 0 :
case bool+uint64
tol 0
in x1 bool 0 :
in x2 uint64 0 :
out uint64 0 :
case bool+float32
tol 0
in x1 bool 0 :
in x2 float32 0 :
out float32 0 :
case bool+float64
tol 0
in x1 bool 0 :
in x2 float64 0 :
out float64 0 :
case bool+complex64
tol 0
in x1 bool 0 :
in x2 complex64 0 :
out complex64 0 :
case bool+complex128
tol 0
in x1 bool 0 :
in x2 complex128 0 :
out complex128 0 :
case int8+bool
tol 0
in x1 int8 0 :
in x2 bool 0 :
out int8 0 :
case int8+int8
tol 0
in x1 int8 0 :
in x2 int8 0 :
out int8 0 :
case int8+int16
tol 0
in x1 int8 0 :
in x2 int16 0 :
out int16 0 :
case int8+int32
tol 0
in x1 int8 0 :
in x2 int32 0 :
out int32 0 :
case int8+int64
tol 0
in x1 int8 0 :
in x2 int64 0 :
out int64 0 :
case int8+uint8
tol 0
in x1 int8 0 :
in x2 uint8 0 :
out int16 0 :
case int8+uint16
tol 0
in x1 int8 0 :
in x2 uint16 0 :
out int32 0 :
case int8+uint32
tol 0
in x1 int8 0 :
in x2 uint32 0 :
out int64 0 :
case int8+float32
tol 0
in x1 int8 0 :
in x2 float32 0 :
out float32 0 :
case int8+float64
tol 0
in x1 int8 0 :
in x2 float64 0 :
out float64 0 :
case int8+complex64
tol 0
in x1 int8 0 :
in x2 complex64 0 :
out complex64 0 :
case int8+complex128
tol 0
in x1 int8 0 :
in x2 complex128 0 :
out complex128 0 :
case int16+bool
tol 0
in x1 int16 0 :
in x2 bool 0 :
out int16 0 :
case int16+int8
tol 0
in x1 int16 0 :
in x2 int8 0 :
out int16 0 :
case int16+int16
tol 0
in x1 int16 0 :
in x2 int16 0 :
out int16 0 :
case int16+int32
tol 0
in x1 int16 0 :
in x2 int32 0 :
out int32 0 :
case int16+int64
tol 0
in x1 int16 0 :
in x2 int64 0 :
out int64 0 :
case int16+uint8
tol 0
in x1 int16 0 :
in x2 uint8 0 :
out int16 0 :
case int16+uint16
tol 0
in x1 int16 0 :
in x2 uint16 0 :
out int32 0 :
case int16+uint32
tol 0
in x1 int16 0 :
in x2 uint32 0 :
out int64 0 :
case int16+float32
tol 0
in x1 int16 0 :
in x2 float32 0 :
out float32 0 :
case int16+float64
tol 0
in x1 int16 0 :
in x2 float64 0 :
out float64 0 :
case int16+complex64
tol 0
in x1 int16 0 :
in x2 complex64 0 :
out complex64 0 :
case int16+complex128
tol 0
in x1 int16 0 :
in x2 complex128 0 :
out complex128 0 :
case int32+bool
tol 0
in x1 int32 0 :
in x2 bool 0 :
out int32 0 :
case int32+int8
tol 0
in x1 int32 0 :
in x2 int8 0 :
out int32 0 :
case int32+int16
tol 0
in x1 int32 0 :
in x2 int16 0 :
out int32 0 :
case int32+int32
tol 0
in x1 int32 0 :
in x2 int32 0 :
out int32 0 :
case int32+int64
tol 0
in x1 int32 0 :
in x2 int64 0 :
out int64 0 :
case int32+uint8
tol 0
in x1 int32 0 :
in x2 uint8 0 :
out int32 0 :
case int32+uint16
tol 0
in x1 int32 0 :
in x2 uint16 0 :
out int32 0 :
case int32+uint32
tol 0
in x1 int32 0 :
in x2 uint32 0 :
out int64 0 :
case int32+float32
tol 0
in x1 int32 0 :
in x2 float32 0 :
out float64 0 :
case int32+float64
tol 0
in x1 int32 0 :
in x2 float64 0 :
out float64 0 :
case int32+complex64
tol 0
in x1 int32 0 :
in x2 complex64 0 :
out complex128 0 :
case int32+complex128
tol 0
in x1 int32 0 :
in x2 complex128 0 :
out complex128 0 :
case int64+bool
tol 0
in x1 int64 0 :
in x2 bool 0 :
out int64 0 :
case int64+int8
tol 0
in x1 int64 0 :
in x2 int8 0 :
out int64 0 :
case int64+int16
tol 0
in x1 int64 0 :
in x2 int16 0 :
out int64 0 :
case int64+int32
tol 0
in x1 int64 0 :
in x2 int32 0 :
out int64 0 :
case int64+int64
tol 0
in x1 int64 0 :
in x2 int64 0 :
out int64 0 :
case int64+uint8
tol 0
in x1 int64 0 :
in x2 uint8 0 :
out int64 0 :
case int64+uint16
tol 0
in x1 int64 0 :
in x2 uint16 0 :
out int64 0 :
case int64+uint32
tol 0
in x1 int64 0 :
in x2 uint32 0 :
out int64 0 :
case int64+float32
tol 0
in x1 int64 0 :
in x2 float32 0 :
out float64 0 :
case int64+float64
tol 0
in x1 int64 0 :
in x2 float64 0 :
out float64 0 :
case int64+complex64
tol 0
in x1 int64 0 :
in x2 complex64 0 :
out complex128 0 :
case int64+complex128
tol 0
in x1 int64 0 :
in x2 complex128 0 :
out complex128 0 :
case uint8+bool
tol 0
in x1 uint8 0 :
in x2 bool 0 :
out uint8 0 :
case uint8+int8
tol 0
in x1 uint8 0 :
in x2 int8 0 :
out int16 0 :
case uint8+int16
tol 0
in x1 uint8 0 :
in x2 int16 0 :
out int16 0 :
case uint8+int32
tol 0
in x1 uint8 0 :
in x2 int32 0 :
out int32 0 :
case uint8+int64
tol 0
in x1 uint8 0 :
in x2 int64 0 :
out int64 0 :
case uint8+uint8
tol 0
in x1 uint8 0 :
in x2 uint8 0 :
out uint8 0 :
case uint8+uint16
tol 0
in x1 uint8 0 :
in x2 uint16 0 :
out uint16 0 :
case uint8+uint32
tol 0
in x1 uint8 0 :
in x2 uint32 0 :
out uint32 0 :
case uint8+uint64
tol 0
in x1 uint8 0 :
in x2 uint64 0 :
out uint64 0 :
case uint8+float32
tol 0
in x1 uint8 0 :
in x2 float32 0 :
out float32 0 :
case uint8+float64
tol 0
in x1 uint8 0 :
in x2 float64 0 :
out float64 0 :
case uint8+complex64
tol 0
in x1 uint8 0 :
in x2 complex64 0 :
out complex64 0 :
case uint8+complex128
tol 0
in x1 uint8 0 :
in x2 complex128 0 :
out complex128 0 :
case uint16+bool
tol 0
in x1 uint16 0 :
in x2 bool 0 :
out uint16 0 :
case uint16+int8
tol 0
in x1 uint16 0 :
in x2 int8 0 :
out int32 0 :
case uint16+int16
tol 0
in x1 uint16 0 :
in x2 int16 0 :
out int32 0 :
case uint16+int32
tol 0
in x1 uint16 0 :
in x2 int32 0 :
out int32 0 :
case uint16+int64
tol 0
in x1 uint16 0 :
in x2 int64 0 :
out int64 0 :
case uint16+uint8
tol 0
in x1 uint16 0 :
in x2 uint8 0 :
out uint16 0 :
case uint16+uint16
tol 0
in x1 uint16 0 :
in x2 uint16 0 :
out uint16 0 :
case uint16+uint32
tol 0
in x1 uint16 0 :
in x2 uint32 0 :
out uint32 0 :
case uint16+uint64
tol 0
in x1 uint16 0 :
in x2 uint64 0 :
out uint64 0 :
case uint16+float32
tol 0
in x1 uint16 0 :
in x2 float32 0 :
out float32 0 :
case uint16+float64
tol 0
in x1 uint16 0 :
in x2 float64 0 :
out float64 0 :
case uint16+complex64
tol 0
in x1 uint16 0 :
in x2 complex64 0 :
out complex64 0 :
case uint16+complex128
tol 0
in x1 uint16 0 :
in x2 complex128 0 :
out complex128 0 :
case uint32+bool
tol 0
in x1 uint32 0 :
in x2 bool 0 :
out uint32 0 :
case uint32+int8
tol 0
in x1 uint32 0 :
in x2 int8 0 :
out int64 0 :
case uint32+int16
tol 0
in x1 uint32 0 :
in x2 int16 0 :
out int64 0 :
case uint32+int32
tol 0
in x1 uint32 0 :
in x2 int32 0 :
out int64 0 :
case uint32+int64
tol 0
in x1 uint32 0 :
in x2 int64 0 :
out int64 0 :
case uint32+uint8
tol 0
in x1 uint32 0 :
in x2 uint8 0 :
out uint32 0 :
case uint32+uint16
tol 0
in x1 uint32 0 :
in x2 uint16 0 :
out uint32 0 :
case uint32+uint32
tol 0
in x1 uint32 0 :
in x2 uint32 0 :
out uint32 0 :
case uint32+uint64
tol 0
in x1 uint32 0 :
in x2 uint64 0 :
out uint64 0 :
case uint32+float32
tol 0
in x1 uint32 0 :
in x2 float32 0 :
out float64 0 :
case uint32+float64
tol 0
in x1 uint32 0 :
in x2 float64 0 :
out float64 0 :
case uint32+complex64
tol 0
in x1 uint32 0 :
in x2 complex64 0 :
out complex128 0 :
case uint32+complex128
tol 0
in x1 uint32 0 :
in x2 complex128 0 :
out complex128 0 :
case uint64+bool
tol 0
in x1 uint64 0 :
in x2 bool 0 :
out uint64 0 :
case uint64+uint8
tol 0
in x1 uint64 0 :
in x2 uint8 0 :
out uint64 0 :
case uint64+uint16
tol 0
in x1 uint64 0 :
in x2 uint16 0 :
out uint64 0 :
case uint64+uint32
tol 0
in x1 uint64 0 :
in x2 uint32 0 :
out uint64 0 :
case uint64+uint64
tol 0
in x1 uint64 0 :
in x2 uint64 0 :
out uint64 0 :
case uint64+float32
tol 0
in x1 uint64 0 :
in x2 float32 0 :
out float64 0 :
case uint64+float64
tol 0
in x1 uint64 0 :
in x2 float64 0 :
out float64 0 :
case uint64+complex64
tol 0
in x1 uint64 0 :
in x2 complex64 0 :
out complex128 0 :
case uint64+complex128
tol 0
in x1 uint64 0 :
in x2 complex128 0 :
out complex128 0 :
case float32+bool
tol 0
in x1 float32 0 :
in x2 bool 0 :
out float32 0 :
case float32+int8
tol 0
in x1 float32 0 :
in x2 int8 0 :
out float32 0 :
case float32+int16
tol 0
in x1 float32 0 :
in x2 int16 0 :
out float32 0 :
case float32+int32
tol 0
in x1 float32 0 :
in x2 int32 0 :
out float64 0 :
case float32+int64
tol 0
in x1 float32 0 :
in x2 int64 0 :
out float64 0 :
case float32+uint8
tol 0
in x1 float32 0 :
in x2 uint8 0 :
out float32 0 :
case float32+uint16
tol 0
in x1 float32 0 :
in x2 uint16 0 :
out float32 0 :
case float32+uint32
tol 0
in x1 float32 0 :
in x2 uint32 0 :
out float64 0 :
case float32+uint64
tol 0
in x1 float32 0 :
in x2 uint64 0 :
out float64 0 :
case float32+float32
tol 0
in x1 float32 0 :
in x2 float32 0 :
out float32 0 :
case float32+float64
tol 0
in x1 float32 0 :
in x2 float64 0 :
out float64 0 :
case float32+complex64
tol 0
in x1 float32 0 :
in x2 complex64 0 :
out complex64 0 :
case float32+complex128
tol 0
in x1 float32 0 :
in x2 complex128 0 :
out complex128 0 :
case float64+bool
tol 0
in x1 float64 0 :
in x2 bool 0 :
out float64 0 :
case float64+int8
tol 0
in x1 float64 0 :
in x2 int8 0 :
out float64 0 :
case float64+int16
tol 0
in x1 float64 0 :
in x2 int16 0 :
out float64 0 :
case float64+int32
tol 0
in x1 float64 0 :
in x2 int32 0 :
out float64 0 :
case float64+int64
tol 0
in x1 float64 0 :
in x2 int64 0 :
out float64 0 :
case float64+uint8
tol 0
in x1 float64 0 :
in x2 uint8 0 :
out float64 0 :
case float64+uint16
tol 0
in x1 float64 0 :
in x2 uint16 0 :
out float64 0 :
case float64+uint32
tol 0
in x1 float64 0 :
in x2 uint32 0 :
out float64 0 :
case float64+uint64
tol 0
in x1 float64 0 :
in x2 uint64 0 :
out float64 0 :
case float64+float32
tol 0
in x1 float64 0 :
in x2 float32 0 :
out float64 0 :
case float64+float64
tol 0
in x1 float64 0 :
in x2 float64 0 :
out float64 0 :
case float64+complex64
tol 0
in x1 float64 0 :
in x2 complex64 0 :
out complex128 0 :
case float64+complex128
tol 0
in x1 float64 0 :
in x2 complex128 0 :
out complex128 0 :
case complex64+bool
tol 0
in x1 complex64 0 :
in x2 bool 0 :
out complex64 0 :
case complex64+int8
tol 0
in x1 complex64 0 :
in x2 int8 0 :
out complex64 0 :
case complex64+int16
tol 0
in x1 complex64 0 :
in x2 int16 0 :
out complex64 0 :
case complex64+int32
tol 0
in x1 complex64 0 :
in x2 int32 0 :
out complex128 0 :
case complex64+int64
tol 0
in x1 complex64 0 :
in x2 int64 0 :
out complex128 0 :
case complex64+uint8
tol 0
in x1 complex64 0 :
in x2 uint8 0 :
out complex64 0 :
case complex64+uint16
tol 0
in x1 complex64 0 :
in x2 uint16 0 :
out complex64 0 :
case complex64+uint32
tol 0
in x1 complex64 0 :
in x2 uint32 0 :
out complex128 0 :
case complex64+uint64
tol 0
in x1 complex64 0 :
in x2 uint64 0 :
out complex128 0 :
case complex64+float32
tol 0
in x1 complex64 0 :
in x2 float32 0 :
out complex64 0 :
case complex64+float64
tol 0
in x1 complex64 0 :
in x2 float64 0 :
out complex128 0 :
case complex64+complex64
tol 0
in x1 complex64 0 :
in x2 complex64 0 :
out complex64 0 :
case complex64+complex128
tol 0
in x1 complex64 0 :
in x2 complex128 0 :
out complex128 0 :
case complex128+bool
tol 0
in x1 complex128 0 :
in x2 bool 0 :
out complex128 0 :
case complex128+int8
tol 0
in x1 complex128 0 :
in x2 int8 0 :
out complex128 0 :
case complex128+int16
tol 0
in x1 complex128 0 :
in x2 int16 0 :
out complex128 0 :
case complex128+int32
tol 0
in x1 complex128 0 :
in x2 int32 0 :
out complex128 0 :
case complex128+int64
tol 0
in x1 complex128 0 :
in x2 int64 0 :
out complex128 0 :
case complex128+uint8
tol 0
in x1 complex128 0 :
in x2 uint8 0 :
out complex128 0 :
case complex128+uint16
tol 0
in x1 complex128 0 :
in x2 uint16 0 :
out complex128 0 :
case complex128+uint32
tol 0
in x1 complex128 0 :
in x2 uint32 0 :
out complex128 0 :
case complex128+uint64
tol 0
in x1 complex128 0 :
in x2 uint64 0 :
out complex128 0 :
case complex128+float32
tol 0
in x1 complex128 0 :
in x2 float32 0 :
out complex128 0 :
case complex128+float64
tol 0
in x1 complex128 0 :
in x2 float64 0 :
out complex128 0 :
case complex128+complex64
tol 0
in x1 complex128 0 :
in x2 complex64 0 :
out complex128 0 :
case complex128+complex128
tol 0
in x1 complex128 0 :
in x2 complex128 0 :
out complex128 0 :
"""
