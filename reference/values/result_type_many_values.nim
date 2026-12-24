## NumPy's values for `result_type_many`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const resultTypeManyCases* = """
nimarray-reference 1
numpy 2.5.5
function result_type_many
case bool+bool+bool
tol 0
in x0 bool 0 :
in x1 bool 0 :
in x2 bool 0 :
out bool 0 :
case bool+bool+int8
tol 0
in x0 bool 0 :
in x1 bool 0 :
in x2 int8 0 :
out int8 0 :
case bool+bool+int16
tol 0
in x0 bool 0 :
in x1 bool 0 :
in x2 int16 0 :
out int16 0 :
case bool+bool+int32
tol 0
in x0 bool 0 :
in x1 bool 0 :
in x2 int32 0 :
out int32 0 :
case bool+bool+int64
tol 0
in x0 bool 0 :
in x1 bool 0 :
in x2 int64 0 :
out int64 0 :
case bool+bool+uint8
tol 0
in x0 bool 0 :
in x1 bool 0 :
in x2 uint8 0 :
out uint8 0 :
case bool+bool+uint16
tol 0
in x0 bool 0 :
in x1 bool 0 :
in x2 uint16 0 :
out uint16 0 :
case bool+bool+uint32
tol 0
in x0 bool 0 :
in x1 bool 0 :
in x2 uint32 0 :
out uint32 0 :
case bool+bool+uint64
tol 0
in x0 bool 0 :
in x1 bool 0 :
in x2 uint64 0 :
out uint64 0 :
case bool+bool+float32
tol 0
in x0 bool 0 :
in x1 bool 0 :
in x2 float32 0 :
out float32 0 :
case bool+bool+float64
tol 0
in x0 bool 0 :
in x1 bool 0 :
in x2 float64 0 :
out float64 0 :
case bool+bool+complex64
tol 0
in x0 bool 0 :
in x1 bool 0 :
in x2 complex64 0 :
out complex64 0 :
case bool+bool+complex128
tol 0
in x0 bool 0 :
in x1 bool 0 :
in x2 complex128 0 :
out complex128 0 :
case bool+int8+int8
tol 0
in x0 bool 0 :
in x1 int8 0 :
in x2 int8 0 :
out int8 0 :
case bool+int8+int16
tol 0
in x0 bool 0 :
in x1 int8 0 :
in x2 int16 0 :
out int16 0 :
case bool+int8+int32
tol 0
in x0 bool 0 :
in x1 int8 0 :
in x2 int32 0 :
out int32 0 :
case bool+int8+int64
tol 0
in x0 bool 0 :
in x1 int8 0 :
in x2 int64 0 :
out int64 0 :
case bool+int8+uint8
tol 0
in x0 bool 0 :
in x1 int8 0 :
in x2 uint8 0 :
out int16 0 :
case bool+int8+uint16
tol 0
in x0 bool 0 :
in x1 int8 0 :
in x2 uint16 0 :
out int32 0 :
case bool+int8+uint32
tol 0
in x0 bool 0 :
in x1 int8 0 :
in x2 uint32 0 :
out int64 0 :
case bool+int8+float32
tol 0
in x0 bool 0 :
in x1 int8 0 :
in x2 float32 0 :
out float32 0 :
case bool+int8+float64
tol 0
in x0 bool 0 :
in x1 int8 0 :
in x2 float64 0 :
out float64 0 :
case bool+int8+complex64
tol 0
in x0 bool 0 :
in x1 int8 0 :
in x2 complex64 0 :
out complex64 0 :
case bool+int8+complex128
tol 0
in x0 bool 0 :
in x1 int8 0 :
in x2 complex128 0 :
out complex128 0 :
case bool+int16+int16
tol 0
in x0 bool 0 :
in x1 int16 0 :
in x2 int16 0 :
out int16 0 :
case bool+int16+int32
tol 0
in x0 bool 0 :
in x1 int16 0 :
in x2 int32 0 :
out int32 0 :
case bool+int16+int64
tol 0
in x0 bool 0 :
in x1 int16 0 :
in x2 int64 0 :
out int64 0 :
case bool+int16+uint8
tol 0
in x0 bool 0 :
in x1 int16 0 :
in x2 uint8 0 :
out int16 0 :
case bool+int16+uint16
tol 0
in x0 bool 0 :
in x1 int16 0 :
in x2 uint16 0 :
out int32 0 :
case bool+int16+uint32
tol 0
in x0 bool 0 :
in x1 int16 0 :
in x2 uint32 0 :
out int64 0 :
case bool+int16+float32
tol 0
in x0 bool 0 :
in x1 int16 0 :
in x2 float32 0 :
out float32 0 :
case bool+int16+float64
tol 0
in x0 bool 0 :
in x1 int16 0 :
in x2 float64 0 :
out float64 0 :
case bool+int16+complex64
tol 0
in x0 bool 0 :
in x1 int16 0 :
in x2 complex64 0 :
out complex64 0 :
case bool+int16+complex128
tol 0
in x0 bool 0 :
in x1 int16 0 :
in x2 complex128 0 :
out complex128 0 :
case bool+int32+int32
tol 0
in x0 bool 0 :
in x1 int32 0 :
in x2 int32 0 :
out int32 0 :
case bool+int32+int64
tol 0
in x0 bool 0 :
in x1 int32 0 :
in x2 int64 0 :
out int64 0 :
case bool+int32+uint8
tol 0
in x0 bool 0 :
in x1 int32 0 :
in x2 uint8 0 :
out int32 0 :
case bool+int32+uint16
tol 0
in x0 bool 0 :
in x1 int32 0 :
in x2 uint16 0 :
out int32 0 :
case bool+int32+uint32
tol 0
in x0 bool 0 :
in x1 int32 0 :
in x2 uint32 0 :
out int64 0 :
case bool+int32+float32
tol 0
in x0 bool 0 :
in x1 int32 0 :
in x2 float32 0 :
out float64 0 :
case bool+int32+float64
tol 0
in x0 bool 0 :
in x1 int32 0 :
in x2 float64 0 :
out float64 0 :
case bool+int32+complex64
tol 0
in x0 bool 0 :
in x1 int32 0 :
in x2 complex64 0 :
out complex128 0 :
case bool+int32+complex128
tol 0
in x0 bool 0 :
in x1 int32 0 :
in x2 complex128 0 :
out complex128 0 :
case bool+int64+int64
tol 0
in x0 bool 0 :
in x1 int64 0 :
in x2 int64 0 :
out int64 0 :
case bool+int64+uint8
tol 0
in x0 bool 0 :
in x1 int64 0 :
in x2 uint8 0 :
out int64 0 :
case bool+int64+uint16
tol 0
in x0 bool 0 :
in x1 int64 0 :
in x2 uint16 0 :
out int64 0 :
case bool+int64+uint32
tol 0
in x0 bool 0 :
in x1 int64 0 :
in x2 uint32 0 :
out int64 0 :
case bool+int64+float32
tol 0
in x0 bool 0 :
in x1 int64 0 :
in x2 float32 0 :
out float64 0 :
case bool+int64+float64
tol 0
in x0 bool 0 :
in x1 int64 0 :
in x2 float64 0 :
out float64 0 :
case bool+int64+complex64
tol 0
in x0 bool 0 :
in x1 int64 0 :
in x2 complex64 0 :
out complex128 0 :
case bool+int64+complex128
tol 0
in x0 bool 0 :
in x1 int64 0 :
in x2 complex128 0 :
out complex128 0 :
case bool+uint8+uint8
tol 0
in x0 bool 0 :
in x1 uint8 0 :
in x2 uint8 0 :
out uint8 0 :
case bool+uint8+uint16
tol 0
in x0 bool 0 :
in x1 uint8 0 :
in x2 uint16 0 :
out uint16 0 :
case bool+uint8+uint32
tol 0
in x0 bool 0 :
in x1 uint8 0 :
in x2 uint32 0 :
out uint32 0 :
case bool+uint8+uint64
tol 0
in x0 bool 0 :
in x1 uint8 0 :
in x2 uint64 0 :
out uint64 0 :
case bool+uint8+float32
tol 0
in x0 bool 0 :
in x1 uint8 0 :
in x2 float32 0 :
out float32 0 :
case bool+uint8+float64
tol 0
in x0 bool 0 :
in x1 uint8 0 :
in x2 float64 0 :
out float64 0 :
case bool+uint8+complex64
tol 0
in x0 bool 0 :
in x1 uint8 0 :
in x2 complex64 0 :
out complex64 0 :
case bool+uint8+complex128
tol 0
in x0 bool 0 :
in x1 uint8 0 :
in x2 complex128 0 :
out complex128 0 :
case bool+uint16+uint16
tol 0
in x0 bool 0 :
in x1 uint16 0 :
in x2 uint16 0 :
out uint16 0 :
case bool+uint16+uint32
tol 0
in x0 bool 0 :
in x1 uint16 0 :
in x2 uint32 0 :
out uint32 0 :
case bool+uint16+uint64
tol 0
in x0 bool 0 :
in x1 uint16 0 :
in x2 uint64 0 :
out uint64 0 :
case bool+uint16+float32
tol 0
in x0 bool 0 :
in x1 uint16 0 :
in x2 float32 0 :
out float32 0 :
case bool+uint16+float64
tol 0
in x0 bool 0 :
in x1 uint16 0 :
in x2 float64 0 :
out float64 0 :
case bool+uint16+complex64
tol 0
in x0 bool 0 :
in x1 uint16 0 :
in x2 complex64 0 :
out complex64 0 :
case bool+uint16+complex128
tol 0
in x0 bool 0 :
in x1 uint16 0 :
in x2 complex128 0 :
out complex128 0 :
case bool+uint32+uint32
tol 0
in x0 bool 0 :
in x1 uint32 0 :
in x2 uint32 0 :
out uint32 0 :
case bool+uint32+uint64
tol 0
in x0 bool 0 :
in x1 uint32 0 :
in x2 uint64 0 :
out uint64 0 :
case bool+uint32+float32
tol 0
in x0 bool 0 :
in x1 uint32 0 :
in x2 float32 0 :
out float64 0 :
case bool+uint32+float64
tol 0
in x0 bool 0 :
in x1 uint32 0 :
in x2 float64 0 :
out float64 0 :
case bool+uint32+complex64
tol 0
in x0 bool 0 :
in x1 uint32 0 :
in x2 complex64 0 :
out complex128 0 :
case bool+uint32+complex128
tol 0
in x0 bool 0 :
in x1 uint32 0 :
in x2 complex128 0 :
out complex128 0 :
case bool+uint64+uint64
tol 0
in x0 bool 0 :
in x1 uint64 0 :
in x2 uint64 0 :
out uint64 0 :
case bool+uint64+float32
tol 0
in x0 bool 0 :
in x1 uint64 0 :
in x2 float32 0 :
out float64 0 :
case bool+uint64+float64
tol 0
in x0 bool 0 :
in x1 uint64 0 :
in x2 float64 0 :
out float64 0 :
case bool+uint64+complex64
tol 0
in x0 bool 0 :
in x1 uint64 0 :
in x2 complex64 0 :
out complex128 0 :
case bool+uint64+complex128
tol 0
in x0 bool 0 :
in x1 uint64 0 :
in x2 complex128 0 :
out complex128 0 :
case bool+float32+float32
tol 0
in x0 bool 0 :
in x1 float32 0 :
in x2 float32 0 :
out float32 0 :
case bool+float32+float64
tol 0
in x0 bool 0 :
in x1 float32 0 :
in x2 float64 0 :
out float64 0 :
case bool+float32+complex64
tol 0
in x0 bool 0 :
in x1 float32 0 :
in x2 complex64 0 :
out complex64 0 :
case bool+float32+complex128
tol 0
in x0 bool 0 :
in x1 float32 0 :
in x2 complex128 0 :
out complex128 0 :
case bool+float64+float64
tol 0
in x0 bool 0 :
in x1 float64 0 :
in x2 float64 0 :
out float64 0 :
case bool+float64+complex64
tol 0
in x0 bool 0 :
in x1 float64 0 :
in x2 complex64 0 :
out complex128 0 :
case bool+float64+complex128
tol 0
in x0 bool 0 :
in x1 float64 0 :
in x2 complex128 0 :
out complex128 0 :
case bool+complex64+complex64
tol 0
in x0 bool 0 :
in x1 complex64 0 :
in x2 complex64 0 :
out complex64 0 :
case bool+complex64+complex128
tol 0
in x0 bool 0 :
in x1 complex64 0 :
in x2 complex128 0 :
out complex128 0 :
case bool+complex128+complex128
tol 0
in x0 bool 0 :
in x1 complex128 0 :
in x2 complex128 0 :
out complex128 0 :
case int8+int8+int8
tol 0
in x0 int8 0 :
in x1 int8 0 :
in x2 int8 0 :
out int8 0 :
case int8+int8+int16
tol 0
in x0 int8 0 :
in x1 int8 0 :
in x2 int16 0 :
out int16 0 :
case int8+int8+int32
tol 0
in x0 int8 0 :
in x1 int8 0 :
in x2 int32 0 :
out int32 0 :
case int8+int8+int64
tol 0
in x0 int8 0 :
in x1 int8 0 :
in x2 int64 0 :
out int64 0 :
case int8+int8+uint8
tol 0
in x0 int8 0 :
in x1 int8 0 :
in x2 uint8 0 :
out int16 0 :
case int8+int8+uint16
tol 0
in x0 int8 0 :
in x1 int8 0 :
in x2 uint16 0 :
out int32 0 :
case int8+int8+uint32
tol 0
in x0 int8 0 :
in x1 int8 0 :
in x2 uint32 0 :
out int64 0 :
case int8+int8+float32
tol 0
in x0 int8 0 :
in x1 int8 0 :
in x2 float32 0 :
out float32 0 :
case int8+int8+float64
tol 0
in x0 int8 0 :
in x1 int8 0 :
in x2 float64 0 :
out float64 0 :
case int8+int8+complex64
tol 0
in x0 int8 0 :
in x1 int8 0 :
in x2 complex64 0 :
out complex64 0 :
case int8+int8+complex128
tol 0
in x0 int8 0 :
in x1 int8 0 :
in x2 complex128 0 :
out complex128 0 :
case int8+int16+int16
tol 0
in x0 int8 0 :
in x1 int16 0 :
in x2 int16 0 :
out int16 0 :
case int8+int16+int32
tol 0
in x0 int8 0 :
in x1 int16 0 :
in x2 int32 0 :
out int32 0 :
case int8+int16+int64
tol 0
in x0 int8 0 :
in x1 int16 0 :
in x2 int64 0 :
out int64 0 :
case int8+int16+uint8
tol 0
in x0 int8 0 :
in x1 int16 0 :
in x2 uint8 0 :
out int16 0 :
case int8+int16+uint16
tol 0
in x0 int8 0 :
in x1 int16 0 :
in x2 uint16 0 :
out int32 0 :
case int8+int16+uint32
tol 0
in x0 int8 0 :
in x1 int16 0 :
in x2 uint32 0 :
out int64 0 :
case int8+int16+float32
tol 0
in x0 int8 0 :
in x1 int16 0 :
in x2 float32 0 :
out float32 0 :
case int8+int16+float64
tol 0
in x0 int8 0 :
in x1 int16 0 :
in x2 float64 0 :
out float64 0 :
case int8+int16+complex64
tol 0
in x0 int8 0 :
in x1 int16 0 :
in x2 complex64 0 :
out complex64 0 :
case int8+int16+complex128
tol 0
in x0 int8 0 :
in x1 int16 0 :
in x2 complex128 0 :
out complex128 0 :
case int8+int32+int32
tol 0
in x0 int8 0 :
in x1 int32 0 :
in x2 int32 0 :
out int32 0 :
case int8+int32+int64
tol 0
in x0 int8 0 :
in x1 int32 0 :
in x2 int64 0 :
out int64 0 :
case int8+int32+uint8
tol 0
in x0 int8 0 :
in x1 int32 0 :
in x2 uint8 0 :
out int32 0 :
case int8+int32+uint16
tol 0
in x0 int8 0 :
in x1 int32 0 :
in x2 uint16 0 :
out int32 0 :
case int8+int32+uint32
tol 0
in x0 int8 0 :
in x1 int32 0 :
in x2 uint32 0 :
out int64 0 :
case int8+int32+float32
tol 0
in x0 int8 0 :
in x1 int32 0 :
in x2 float32 0 :
out float64 0 :
case int8+int32+float64
tol 0
in x0 int8 0 :
in x1 int32 0 :
in x2 float64 0 :
out float64 0 :
case int8+int32+complex64
tol 0
in x0 int8 0 :
in x1 int32 0 :
in x2 complex64 0 :
out complex128 0 :
case int8+int32+complex128
tol 0
in x0 int8 0 :
in x1 int32 0 :
in x2 complex128 0 :
out complex128 0 :
case int8+int64+int64
tol 0
in x0 int8 0 :
in x1 int64 0 :
in x2 int64 0 :
out int64 0 :
case int8+int64+uint8
tol 0
in x0 int8 0 :
in x1 int64 0 :
in x2 uint8 0 :
out int64 0 :
case int8+int64+uint16
tol 0
in x0 int8 0 :
in x1 int64 0 :
in x2 uint16 0 :
out int64 0 :
case int8+int64+uint32
tol 0
in x0 int8 0 :
in x1 int64 0 :
in x2 uint32 0 :
out int64 0 :
case int8+int64+float32
tol 0
in x0 int8 0 :
in x1 int64 0 :
in x2 float32 0 :
out float64 0 :
case int8+int64+float64
tol 0
in x0 int8 0 :
in x1 int64 0 :
in x2 float64 0 :
out float64 0 :
case int8+int64+complex64
tol 0
in x0 int8 0 :
in x1 int64 0 :
in x2 complex64 0 :
out complex128 0 :
case int8+int64+complex128
tol 0
in x0 int8 0 :
in x1 int64 0 :
in x2 complex128 0 :
out complex128 0 :
case int8+uint8+uint8
tol 0
in x0 int8 0 :
in x1 uint8 0 :
in x2 uint8 0 :
out int16 0 :
case int8+uint8+uint16
tol 0
in x0 int8 0 :
in x1 uint8 0 :
in x2 uint16 0 :
out int32 0 :
case int8+uint8+uint32
tol 0
in x0 int8 0 :
in x1 uint8 0 :
in x2 uint32 0 :
out int64 0 :
case int8+uint8+float32
tol 0
in x0 int8 0 :
in x1 uint8 0 :
in x2 float32 0 :
out float32 0 :
case int8+uint8+float64
tol 0
in x0 int8 0 :
in x1 uint8 0 :
in x2 float64 0 :
out float64 0 :
case int8+uint8+complex64
tol 0
in x0 int8 0 :
in x1 uint8 0 :
in x2 complex64 0 :
out complex64 0 :
case int8+uint8+complex128
tol 0
in x0 int8 0 :
in x1 uint8 0 :
in x2 complex128 0 :
out complex128 0 :
case int8+uint16+uint16
tol 0
in x0 int8 0 :
in x1 uint16 0 :
in x2 uint16 0 :
out int32 0 :
case int8+uint16+uint32
tol 0
in x0 int8 0 :
in x1 uint16 0 :
in x2 uint32 0 :
out int64 0 :
case int8+uint16+float32
tol 0
in x0 int8 0 :
in x1 uint16 0 :
in x2 float32 0 :
out float32 0 :
case int8+uint16+float64
tol 0
in x0 int8 0 :
in x1 uint16 0 :
in x2 float64 0 :
out float64 0 :
case int8+uint16+complex64
tol 0
in x0 int8 0 :
in x1 uint16 0 :
in x2 complex64 0 :
out complex64 0 :
case int8+uint16+complex128
tol 0
in x0 int8 0 :
in x1 uint16 0 :
in x2 complex128 0 :
out complex128 0 :
case int8+uint32+uint32
tol 0
in x0 int8 0 :
in x1 uint32 0 :
in x2 uint32 0 :
out int64 0 :
case int8+uint32+float32
tol 0
in x0 int8 0 :
in x1 uint32 0 :
in x2 float32 0 :
out float64 0 :
case int8+uint32+float64
tol 0
in x0 int8 0 :
in x1 uint32 0 :
in x2 float64 0 :
out float64 0 :
case int8+uint32+complex64
tol 0
in x0 int8 0 :
in x1 uint32 0 :
in x2 complex64 0 :
out complex128 0 :
case int8+uint32+complex128
tol 0
in x0 int8 0 :
in x1 uint32 0 :
in x2 complex128 0 :
out complex128 0 :
case int8+uint64+float32
tol 0
in x0 int8 0 :
in x1 uint64 0 :
in x2 float32 0 :
out float64 0 :
case int8+uint64+float64
tol 0
in x0 int8 0 :
in x1 uint64 0 :
in x2 float64 0 :
out float64 0 :
case int8+uint64+complex64
tol 0
in x0 int8 0 :
in x1 uint64 0 :
in x2 complex64 0 :
out complex128 0 :
case int8+uint64+complex128
tol 0
in x0 int8 0 :
in x1 uint64 0 :
in x2 complex128 0 :
out complex128 0 :
case int8+float32+float32
tol 0
in x0 int8 0 :
in x1 float32 0 :
in x2 float32 0 :
out float32 0 :
case int8+float32+float64
tol 0
in x0 int8 0 :
in x1 float32 0 :
in x2 float64 0 :
out float64 0 :
case int8+float32+complex64
tol 0
in x0 int8 0 :
in x1 float32 0 :
in x2 complex64 0 :
out complex64 0 :
case int8+float32+complex128
tol 0
in x0 int8 0 :
in x1 float32 0 :
in x2 complex128 0 :
out complex128 0 :
case int8+float64+float64
tol 0
in x0 int8 0 :
in x1 float64 0 :
in x2 float64 0 :
out float64 0 :
case int8+float64+complex64
tol 0
in x0 int8 0 :
in x1 float64 0 :
in x2 complex64 0 :
out complex128 0 :
case int8+float64+complex128
tol 0
in x0 int8 0 :
in x1 float64 0 :
in x2 complex128 0 :
out complex128 0 :
case int8+complex64+complex64
tol 0
in x0 int8 0 :
in x1 complex64 0 :
in x2 complex64 0 :
out complex64 0 :
case int8+complex64+complex128
tol 0
in x0 int8 0 :
in x1 complex64 0 :
in x2 complex128 0 :
out complex128 0 :
case int8+complex128+complex128
tol 0
in x0 int8 0 :
in x1 complex128 0 :
in x2 complex128 0 :
out complex128 0 :
case int16+int16+int16
tol 0
in x0 int16 0 :
in x1 int16 0 :
in x2 int16 0 :
out int16 0 :
case int16+int16+int32
tol 0
in x0 int16 0 :
in x1 int16 0 :
in x2 int32 0 :
out int32 0 :
case int16+int16+int64
tol 0
in x0 int16 0 :
in x1 int16 0 :
in x2 int64 0 :
out int64 0 :
case int16+int16+uint8
tol 0
in x0 int16 0 :
in x1 int16 0 :
in x2 uint8 0 :
out int16 0 :
case int16+int16+uint16
tol 0
in x0 int16 0 :
in x1 int16 0 :
in x2 uint16 0 :
out int32 0 :
case int16+int16+uint32
tol 0
in x0 int16 0 :
in x1 int16 0 :
in x2 uint32 0 :
out int64 0 :
case int16+int16+float32
tol 0
in x0 int16 0 :
in x1 int16 0 :
in x2 float32 0 :
out float32 0 :
case int16+int16+float64
tol 0
in x0 int16 0 :
in x1 int16 0 :
in x2 float64 0 :
out float64 0 :
case int16+int16+complex64
tol 0
in x0 int16 0 :
in x1 int16 0 :
in x2 complex64 0 :
out complex64 0 :
case int16+int16+complex128
tol 0
in x0 int16 0 :
in x1 int16 0 :
in x2 complex128 0 :
out complex128 0 :
case int16+int32+int32
tol 0
in x0 int16 0 :
in x1 int32 0 :
in x2 int32 0 :
out int32 0 :
case int16+int32+int64
tol 0
in x0 int16 0 :
in x1 int32 0 :
in x2 int64 0 :
out int64 0 :
case int16+int32+uint8
tol 0
in x0 int16 0 :
in x1 int32 0 :
in x2 uint8 0 :
out int32 0 :
case int16+int32+uint16
tol 0
in x0 int16 0 :
in x1 int32 0 :
in x2 uint16 0 :
out int32 0 :
case int16+int32+uint32
tol 0
in x0 int16 0 :
in x1 int32 0 :
in x2 uint32 0 :
out int64 0 :
case int16+int32+float32
tol 0
in x0 int16 0 :
in x1 int32 0 :
in x2 float32 0 :
out float64 0 :
case int16+int32+float64
tol 0
in x0 int16 0 :
in x1 int32 0 :
in x2 float64 0 :
out float64 0 :
case int16+int32+complex64
tol 0
in x0 int16 0 :
in x1 int32 0 :
in x2 complex64 0 :
out complex128 0 :
case int16+int32+complex128
tol 0
in x0 int16 0 :
in x1 int32 0 :
in x2 complex128 0 :
out complex128 0 :
case int16+int64+int64
tol 0
in x0 int16 0 :
in x1 int64 0 :
in x2 int64 0 :
out int64 0 :
case int16+int64+uint8
tol 0
in x0 int16 0 :
in x1 int64 0 :
in x2 uint8 0 :
out int64 0 :
case int16+int64+uint16
tol 0
in x0 int16 0 :
in x1 int64 0 :
in x2 uint16 0 :
out int64 0 :
case int16+int64+uint32
tol 0
in x0 int16 0 :
in x1 int64 0 :
in x2 uint32 0 :
out int64 0 :
case int16+int64+float32
tol 0
in x0 int16 0 :
in x1 int64 0 :
in x2 float32 0 :
out float64 0 :
case int16+int64+float64
tol 0
in x0 int16 0 :
in x1 int64 0 :
in x2 float64 0 :
out float64 0 :
case int16+int64+complex64
tol 0
in x0 int16 0 :
in x1 int64 0 :
in x2 complex64 0 :
out complex128 0 :
case int16+int64+complex128
tol 0
in x0 int16 0 :
in x1 int64 0 :
in x2 complex128 0 :
out complex128 0 :
case int16+uint8+uint8
tol 0
in x0 int16 0 :
in x1 uint8 0 :
in x2 uint8 0 :
out int16 0 :
case int16+uint8+uint16
tol 0
in x0 int16 0 :
in x1 uint8 0 :
in x2 uint16 0 :
out int32 0 :
case int16+uint8+uint32
tol 0
in x0 int16 0 :
in x1 uint8 0 :
in x2 uint32 0 :
out int64 0 :
case int16+uint8+float32
tol 0
in x0 int16 0 :
in x1 uint8 0 :
in x2 float32 0 :
out float32 0 :
case int16+uint8+float64
tol 0
in x0 int16 0 :
in x1 uint8 0 :
in x2 float64 0 :
out float64 0 :
case int16+uint8+complex64
tol 0
in x0 int16 0 :
in x1 uint8 0 :
in x2 complex64 0 :
out complex64 0 :
case int16+uint8+complex128
tol 0
in x0 int16 0 :
in x1 uint8 0 :
in x2 complex128 0 :
out complex128 0 :
case int16+uint16+uint16
tol 0
in x0 int16 0 :
in x1 uint16 0 :
in x2 uint16 0 :
out int32 0 :
case int16+uint16+uint32
tol 0
in x0 int16 0 :
in x1 uint16 0 :
in x2 uint32 0 :
out int64 0 :
case int16+uint16+float32
tol 0
in x0 int16 0 :
in x1 uint16 0 :
in x2 float32 0 :
out float32 0 :
case int16+uint16+float64
tol 0
in x0 int16 0 :
in x1 uint16 0 :
in x2 float64 0 :
out float64 0 :
case int16+uint16+complex64
tol 0
in x0 int16 0 :
in x1 uint16 0 :
in x2 complex64 0 :
out complex64 0 :
case int16+uint16+complex128
tol 0
in x0 int16 0 :
in x1 uint16 0 :
in x2 complex128 0 :
out complex128 0 :
case int16+uint32+uint32
tol 0
in x0 int16 0 :
in x1 uint32 0 :
in x2 uint32 0 :
out int64 0 :
case int16+uint32+float32
tol 0
in x0 int16 0 :
in x1 uint32 0 :
in x2 float32 0 :
out float64 0 :
case int16+uint32+float64
tol 0
in x0 int16 0 :
in x1 uint32 0 :
in x2 float64 0 :
out float64 0 :
case int16+uint32+complex64
tol 0
in x0 int16 0 :
in x1 uint32 0 :
in x2 complex64 0 :
out complex128 0 :
case int16+uint32+complex128
tol 0
in x0 int16 0 :
in x1 uint32 0 :
in x2 complex128 0 :
out complex128 0 :
case int16+uint64+float32
tol 0
in x0 int16 0 :
in x1 uint64 0 :
in x2 float32 0 :
out float64 0 :
case int16+uint64+float64
tol 0
in x0 int16 0 :
in x1 uint64 0 :
in x2 float64 0 :
out float64 0 :
case int16+uint64+complex64
tol 0
in x0 int16 0 :
in x1 uint64 0 :
in x2 complex64 0 :
out complex128 0 :
case int16+uint64+complex128
tol 0
in x0 int16 0 :
in x1 uint64 0 :
in x2 complex128 0 :
out complex128 0 :
case int16+float32+float32
tol 0
in x0 int16 0 :
in x1 float32 0 :
in x2 float32 0 :
out float32 0 :
case int16+float32+float64
tol 0
in x0 int16 0 :
in x1 float32 0 :
in x2 float64 0 :
out float64 0 :
case int16+float32+complex64
tol 0
in x0 int16 0 :
in x1 float32 0 :
in x2 complex64 0 :
out complex64 0 :
case int16+float32+complex128
tol 0
in x0 int16 0 :
in x1 float32 0 :
in x2 complex128 0 :
out complex128 0 :
case int16+float64+float64
tol 0
in x0 int16 0 :
in x1 float64 0 :
in x2 float64 0 :
out float64 0 :
case int16+float64+complex64
tol 0
in x0 int16 0 :
in x1 float64 0 :
in x2 complex64 0 :
out complex128 0 :
case int16+float64+complex128
tol 0
in x0 int16 0 :
in x1 float64 0 :
in x2 complex128 0 :
out complex128 0 :
case int16+complex64+complex64
tol 0
in x0 int16 0 :
in x1 complex64 0 :
in x2 complex64 0 :
out complex64 0 :
case int16+complex64+complex128
tol 0
in x0 int16 0 :
in x1 complex64 0 :
in x2 complex128 0 :
out complex128 0 :
case int16+complex128+complex128
tol 0
in x0 int16 0 :
in x1 complex128 0 :
in x2 complex128 0 :
out complex128 0 :
case int32+int32+int32
tol 0
in x0 int32 0 :
in x1 int32 0 :
in x2 int32 0 :
out int32 0 :
case int32+int32+int64
tol 0
in x0 int32 0 :
in x1 int32 0 :
in x2 int64 0 :
out int64 0 :
case int32+int32+uint8
tol 0
in x0 int32 0 :
in x1 int32 0 :
in x2 uint8 0 :
out int32 0 :
case int32+int32+uint16
tol 0
in x0 int32 0 :
in x1 int32 0 :
in x2 uint16 0 :
out int32 0 :
case int32+int32+uint32
tol 0
in x0 int32 0 :
in x1 int32 0 :
in x2 uint32 0 :
out int64 0 :
case int32+int32+float32
tol 0
in x0 int32 0 :
in x1 int32 0 :
in x2 float32 0 :
out float64 0 :
case int32+int32+float64
tol 0
in x0 int32 0 :
in x1 int32 0 :
in x2 float64 0 :
out float64 0 :
case int32+int32+complex64
tol 0
in x0 int32 0 :
in x1 int32 0 :
in x2 complex64 0 :
out complex128 0 :
case int32+int32+complex128
tol 0
in x0 int32 0 :
in x1 int32 0 :
in x2 complex128 0 :
out complex128 0 :
case int32+int64+int64
tol 0
in x0 int32 0 :
in x1 int64 0 :
in x2 int64 0 :
out int64 0 :
case int32+int64+uint8
tol 0
in x0 int32 0 :
in x1 int64 0 :
in x2 uint8 0 :
out int64 0 :
case int32+int64+uint16
tol 0
in x0 int32 0 :
in x1 int64 0 :
in x2 uint16 0 :
out int64 0 :
case int32+int64+uint32
tol 0
in x0 int32 0 :
in x1 int64 0 :
in x2 uint32 0 :
out int64 0 :
case int32+int64+float32
tol 0
in x0 int32 0 :
in x1 int64 0 :
in x2 float32 0 :
out float64 0 :
case int32+int64+float64
tol 0
in x0 int32 0 :
in x1 int64 0 :
in x2 float64 0 :
out float64 0 :
case int32+int64+complex64
tol 0
in x0 int32 0 :
in x1 int64 0 :
in x2 complex64 0 :
out complex128 0 :
case int32+int64+complex128
tol 0
in x0 int32 0 :
in x1 int64 0 :
in x2 complex128 0 :
out complex128 0 :
case int32+uint8+uint8
tol 0
in x0 int32 0 :
in x1 uint8 0 :
in x2 uint8 0 :
out int32 0 :
case int32+uint8+uint16
tol 0
in x0 int32 0 :
in x1 uint8 0 :
in x2 uint16 0 :
out int32 0 :
case int32+uint8+uint32
tol 0
in x0 int32 0 :
in x1 uint8 0 :
in x2 uint32 0 :
out int64 0 :
case int32+uint8+float32
tol 0
in x0 int32 0 :
in x1 uint8 0 :
in x2 float32 0 :
out float64 0 :
case int32+uint8+float64
tol 0
in x0 int32 0 :
in x1 uint8 0 :
in x2 float64 0 :
out float64 0 :
case int32+uint8+complex64
tol 0
in x0 int32 0 :
in x1 uint8 0 :
in x2 complex64 0 :
out complex128 0 :
case int32+uint8+complex128
tol 0
in x0 int32 0 :
in x1 uint8 0 :
in x2 complex128 0 :
out complex128 0 :
case int32+uint16+uint16
tol 0
in x0 int32 0 :
in x1 uint16 0 :
in x2 uint16 0 :
out int32 0 :
case int32+uint16+uint32
tol 0
in x0 int32 0 :
in x1 uint16 0 :
in x2 uint32 0 :
out int64 0 :
case int32+uint16+float32
tol 0
in x0 int32 0 :
in x1 uint16 0 :
in x2 float32 0 :
out float64 0 :
case int32+uint16+float64
tol 0
in x0 int32 0 :
in x1 uint16 0 :
in x2 float64 0 :
out float64 0 :
case int32+uint16+complex64
tol 0
in x0 int32 0 :
in x1 uint16 0 :
in x2 complex64 0 :
out complex128 0 :
case int32+uint16+complex128
tol 0
in x0 int32 0 :
in x1 uint16 0 :
in x2 complex128 0 :
out complex128 0 :
case int32+uint32+uint32
tol 0
in x0 int32 0 :
in x1 uint32 0 :
in x2 uint32 0 :
out int64 0 :
case int32+uint32+float32
tol 0
in x0 int32 0 :
in x1 uint32 0 :
in x2 float32 0 :
out float64 0 :
case int32+uint32+float64
tol 0
in x0 int32 0 :
in x1 uint32 0 :
in x2 float64 0 :
out float64 0 :
case int32+uint32+complex64
tol 0
in x0 int32 0 :
in x1 uint32 0 :
in x2 complex64 0 :
out complex128 0 :
case int32+uint32+complex128
tol 0
in x0 int32 0 :
in x1 uint32 0 :
in x2 complex128 0 :
out complex128 0 :
case int32+uint64+float32
tol 0
in x0 int32 0 :
in x1 uint64 0 :
in x2 float32 0 :
out float64 0 :
case int32+uint64+float64
tol 0
in x0 int32 0 :
in x1 uint64 0 :
in x2 float64 0 :
out float64 0 :
case int32+uint64+complex64
tol 0
in x0 int32 0 :
in x1 uint64 0 :
in x2 complex64 0 :
out complex128 0 :
case int32+uint64+complex128
tol 0
in x0 int32 0 :
in x1 uint64 0 :
in x2 complex128 0 :
out complex128 0 :
case int32+float32+float32
tol 0
in x0 int32 0 :
in x1 float32 0 :
in x2 float32 0 :
out float64 0 :
case int32+float32+float64
tol 0
in x0 int32 0 :
in x1 float32 0 :
in x2 float64 0 :
out float64 0 :
case int32+float32+complex64
tol 0
in x0 int32 0 :
in x1 float32 0 :
in x2 complex64 0 :
out complex128 0 :
case int32+float32+complex128
tol 0
in x0 int32 0 :
in x1 float32 0 :
in x2 complex128 0 :
out complex128 0 :
case int32+float64+float64
tol 0
in x0 int32 0 :
in x1 float64 0 :
in x2 float64 0 :
out float64 0 :
case int32+float64+complex64
tol 0
in x0 int32 0 :
in x1 float64 0 :
in x2 complex64 0 :
out complex128 0 :
case int32+float64+complex128
tol 0
in x0 int32 0 :
in x1 float64 0 :
in x2 complex128 0 :
out complex128 0 :
case int32+complex64+complex64
tol 0
in x0 int32 0 :
in x1 complex64 0 :
in x2 complex64 0 :
out complex128 0 :
case int32+complex64+complex128
tol 0
in x0 int32 0 :
in x1 complex64 0 :
in x2 complex128 0 :
out complex128 0 :
case int32+complex128+complex128
tol 0
in x0 int32 0 :
in x1 complex128 0 :
in x2 complex128 0 :
out complex128 0 :
case int64+int64+int64
tol 0
in x0 int64 0 :
in x1 int64 0 :
in x2 int64 0 :
out int64 0 :
case int64+int64+uint8
tol 0
in x0 int64 0 :
in x1 int64 0 :
in x2 uint8 0 :
out int64 0 :
case int64+int64+uint16
tol 0
in x0 int64 0 :
in x1 int64 0 :
in x2 uint16 0 :
out int64 0 :
case int64+int64+uint32
tol 0
in x0 int64 0 :
in x1 int64 0 :
in x2 uint32 0 :
out int64 0 :
case int64+int64+float32
tol 0
in x0 int64 0 :
in x1 int64 0 :
in x2 float32 0 :
out float64 0 :
case int64+int64+float64
tol 0
in x0 int64 0 :
in x1 int64 0 :
in x2 float64 0 :
out float64 0 :
case int64+int64+complex64
tol 0
in x0 int64 0 :
in x1 int64 0 :
in x2 complex64 0 :
out complex128 0 :
case int64+int64+complex128
tol 0
in x0 int64 0 :
in x1 int64 0 :
in x2 complex128 0 :
out complex128 0 :
case int64+uint8+uint8
tol 0
in x0 int64 0 :
in x1 uint8 0 :
in x2 uint8 0 :
out int64 0 :
case int64+uint8+uint16
tol 0
in x0 int64 0 :
in x1 uint8 0 :
in x2 uint16 0 :
out int64 0 :
case int64+uint8+uint32
tol 0
in x0 int64 0 :
in x1 uint8 0 :
in x2 uint32 0 :
out int64 0 :
case int64+uint8+float32
tol 0
in x0 int64 0 :
in x1 uint8 0 :
in x2 float32 0 :
out float64 0 :
case int64+uint8+float64
tol 0
in x0 int64 0 :
in x1 uint8 0 :
in x2 float64 0 :
out float64 0 :
case int64+uint8+complex64
tol 0
in x0 int64 0 :
in x1 uint8 0 :
in x2 complex64 0 :
out complex128 0 :
case int64+uint8+complex128
tol 0
in x0 int64 0 :
in x1 uint8 0 :
in x2 complex128 0 :
out complex128 0 :
case int64+uint16+uint16
tol 0
in x0 int64 0 :
in x1 uint16 0 :
in x2 uint16 0 :
out int64 0 :
case int64+uint16+uint32
tol 0
in x0 int64 0 :
in x1 uint16 0 :
in x2 uint32 0 :
out int64 0 :
case int64+uint16+float32
tol 0
in x0 int64 0 :
in x1 uint16 0 :
in x2 float32 0 :
out float64 0 :
case int64+uint16+float64
tol 0
in x0 int64 0 :
in x1 uint16 0 :
in x2 float64 0 :
out float64 0 :
case int64+uint16+complex64
tol 0
in x0 int64 0 :
in x1 uint16 0 :
in x2 complex64 0 :
out complex128 0 :
case int64+uint16+complex128
tol 0
in x0 int64 0 :
in x1 uint16 0 :
in x2 complex128 0 :
out complex128 0 :
case int64+uint32+uint32
tol 0
in x0 int64 0 :
in x1 uint32 0 :
in x2 uint32 0 :
out int64 0 :
case int64+uint32+float32
tol 0
in x0 int64 0 :
in x1 uint32 0 :
in x2 float32 0 :
out float64 0 :
case int64+uint32+float64
tol 0
in x0 int64 0 :
in x1 uint32 0 :
in x2 float64 0 :
out float64 0 :
case int64+uint32+complex64
tol 0
in x0 int64 0 :
in x1 uint32 0 :
in x2 complex64 0 :
out complex128 0 :
case int64+uint32+complex128
tol 0
in x0 int64 0 :
in x1 uint32 0 :
in x2 complex128 0 :
out complex128 0 :
case int64+uint64+float32
tol 0
in x0 int64 0 :
in x1 uint64 0 :
in x2 float32 0 :
out float64 0 :
case int64+uint64+float64
tol 0
in x0 int64 0 :
in x1 uint64 0 :
in x2 float64 0 :
out float64 0 :
case int64+uint64+complex64
tol 0
in x0 int64 0 :
in x1 uint64 0 :
in x2 complex64 0 :
out complex128 0 :
case int64+uint64+complex128
tol 0
in x0 int64 0 :
in x1 uint64 0 :
in x2 complex128 0 :
out complex128 0 :
case int64+float32+float32
tol 0
in x0 int64 0 :
in x1 float32 0 :
in x2 float32 0 :
out float64 0 :
case int64+float32+float64
tol 0
in x0 int64 0 :
in x1 float32 0 :
in x2 float64 0 :
out float64 0 :
case int64+float32+complex64
tol 0
in x0 int64 0 :
in x1 float32 0 :
in x2 complex64 0 :
out complex128 0 :
case int64+float32+complex128
tol 0
in x0 int64 0 :
in x1 float32 0 :
in x2 complex128 0 :
out complex128 0 :
case int64+float64+float64
tol 0
in x0 int64 0 :
in x1 float64 0 :
in x2 float64 0 :
out float64 0 :
case int64+float64+complex64
tol 0
in x0 int64 0 :
in x1 float64 0 :
in x2 complex64 0 :
out complex128 0 :
case int64+float64+complex128
tol 0
in x0 int64 0 :
in x1 float64 0 :
in x2 complex128 0 :
out complex128 0 :
case int64+complex64+complex64
tol 0
in x0 int64 0 :
in x1 complex64 0 :
in x2 complex64 0 :
out complex128 0 :
case int64+complex64+complex128
tol 0
in x0 int64 0 :
in x1 complex64 0 :
in x2 complex128 0 :
out complex128 0 :
case int64+complex128+complex128
tol 0
in x0 int64 0 :
in x1 complex128 0 :
in x2 complex128 0 :
out complex128 0 :
case uint8+uint8+uint8
tol 0
in x0 uint8 0 :
in x1 uint8 0 :
in x2 uint8 0 :
out uint8 0 :
case uint8+uint8+uint16
tol 0
in x0 uint8 0 :
in x1 uint8 0 :
in x2 uint16 0 :
out uint16 0 :
case uint8+uint8+uint32
tol 0
in x0 uint8 0 :
in x1 uint8 0 :
in x2 uint32 0 :
out uint32 0 :
case uint8+uint8+uint64
tol 0
in x0 uint8 0 :
in x1 uint8 0 :
in x2 uint64 0 :
out uint64 0 :
case uint8+uint8+float32
tol 0
in x0 uint8 0 :
in x1 uint8 0 :
in x2 float32 0 :
out float32 0 :
case uint8+uint8+float64
tol 0
in x0 uint8 0 :
in x1 uint8 0 :
in x2 float64 0 :
out float64 0 :
case uint8+uint8+complex64
tol 0
in x0 uint8 0 :
in x1 uint8 0 :
in x2 complex64 0 :
out complex64 0 :
case uint8+uint8+complex128
tol 0
in x0 uint8 0 :
in x1 uint8 0 :
in x2 complex128 0 :
out complex128 0 :
case uint8+uint16+uint16
tol 0
in x0 uint8 0 :
in x1 uint16 0 :
in x2 uint16 0 :
out uint16 0 :
case uint8+uint16+uint32
tol 0
in x0 uint8 0 :
in x1 uint16 0 :
in x2 uint32 0 :
out uint32 0 :
case uint8+uint16+uint64
tol 0
in x0 uint8 0 :
in x1 uint16 0 :
in x2 uint64 0 :
out uint64 0 :
case uint8+uint16+float32
tol 0
in x0 uint8 0 :
in x1 uint16 0 :
in x2 float32 0 :
out float32 0 :
case uint8+uint16+float64
tol 0
in x0 uint8 0 :
in x1 uint16 0 :
in x2 float64 0 :
out float64 0 :
case uint8+uint16+complex64
tol 0
in x0 uint8 0 :
in x1 uint16 0 :
in x2 complex64 0 :
out complex64 0 :
case uint8+uint16+complex128
tol 0
in x0 uint8 0 :
in x1 uint16 0 :
in x2 complex128 0 :
out complex128 0 :
case uint8+uint32+uint32
tol 0
in x0 uint8 0 :
in x1 uint32 0 :
in x2 uint32 0 :
out uint32 0 :
case uint8+uint32+uint64
tol 0
in x0 uint8 0 :
in x1 uint32 0 :
in x2 uint64 0 :
out uint64 0 :
case uint8+uint32+float32
tol 0
in x0 uint8 0 :
in x1 uint32 0 :
in x2 float32 0 :
out float64 0 :
case uint8+uint32+float64
tol 0
in x0 uint8 0 :
in x1 uint32 0 :
in x2 float64 0 :
out float64 0 :
case uint8+uint32+complex64
tol 0
in x0 uint8 0 :
in x1 uint32 0 :
in x2 complex64 0 :
out complex128 0 :
case uint8+uint32+complex128
tol 0
in x0 uint8 0 :
in x1 uint32 0 :
in x2 complex128 0 :
out complex128 0 :
case uint8+uint64+uint64
tol 0
in x0 uint8 0 :
in x1 uint64 0 :
in x2 uint64 0 :
out uint64 0 :
case uint8+uint64+float32
tol 0
in x0 uint8 0 :
in x1 uint64 0 :
in x2 float32 0 :
out float64 0 :
case uint8+uint64+float64
tol 0
in x0 uint8 0 :
in x1 uint64 0 :
in x2 float64 0 :
out float64 0 :
case uint8+uint64+complex64
tol 0
in x0 uint8 0 :
in x1 uint64 0 :
in x2 complex64 0 :
out complex128 0 :
case uint8+uint64+complex128
tol 0
in x0 uint8 0 :
in x1 uint64 0 :
in x2 complex128 0 :
out complex128 0 :
case uint8+float32+float32
tol 0
in x0 uint8 0 :
in x1 float32 0 :
in x2 float32 0 :
out float32 0 :
case uint8+float32+float64
tol 0
in x0 uint8 0 :
in x1 float32 0 :
in x2 float64 0 :
out float64 0 :
case uint8+float32+complex64
tol 0
in x0 uint8 0 :
in x1 float32 0 :
in x2 complex64 0 :
out complex64 0 :
case uint8+float32+complex128
tol 0
in x0 uint8 0 :
in x1 float32 0 :
in x2 complex128 0 :
out complex128 0 :
case uint8+float64+float64
tol 0
in x0 uint8 0 :
in x1 float64 0 :
in x2 float64 0 :
out float64 0 :
case uint8+float64+complex64
tol 0
in x0 uint8 0 :
in x1 float64 0 :
in x2 complex64 0 :
out complex128 0 :
case uint8+float64+complex128
tol 0
in x0 uint8 0 :
in x1 float64 0 :
in x2 complex128 0 :
out complex128 0 :
case uint8+complex64+complex64
tol 0
in x0 uint8 0 :
in x1 complex64 0 :
in x2 complex64 0 :
out complex64 0 :
case uint8+complex64+complex128
tol 0
in x0 uint8 0 :
in x1 complex64 0 :
in x2 complex128 0 :
out complex128 0 :
case uint8+complex128+complex128
tol 0
in x0 uint8 0 :
in x1 complex128 0 :
in x2 complex128 0 :
out complex128 0 :
case uint16+uint16+uint16
tol 0
in x0 uint16 0 :
in x1 uint16 0 :
in x2 uint16 0 :
out uint16 0 :
case uint16+uint16+uint32
tol 0
in x0 uint16 0 :
in x1 uint16 0 :
in x2 uint32 0 :
out uint32 0 :
case uint16+uint16+uint64
tol 0
in x0 uint16 0 :
in x1 uint16 0 :
in x2 uint64 0 :
out uint64 0 :
case uint16+uint16+float32
tol 0
in x0 uint16 0 :
in x1 uint16 0 :
in x2 float32 0 :
out float32 0 :
case uint16+uint16+float64
tol 0
in x0 uint16 0 :
in x1 uint16 0 :
in x2 float64 0 :
out float64 0 :
case uint16+uint16+complex64
tol 0
in x0 uint16 0 :
in x1 uint16 0 :
in x2 complex64 0 :
out complex64 0 :
case uint16+uint16+complex128
tol 0
in x0 uint16 0 :
in x1 uint16 0 :
in x2 complex128 0 :
out complex128 0 :
case uint16+uint32+uint32
tol 0
in x0 uint16 0 :
in x1 uint32 0 :
in x2 uint32 0 :
out uint32 0 :
case uint16+uint32+uint64
tol 0
in x0 uint16 0 :
in x1 uint32 0 :
in x2 uint64 0 :
out uint64 0 :
case uint16+uint32+float32
tol 0
in x0 uint16 0 :
in x1 uint32 0 :
in x2 float32 0 :
out float64 0 :
case uint16+uint32+float64
tol 0
in x0 uint16 0 :
in x1 uint32 0 :
in x2 float64 0 :
out float64 0 :
case uint16+uint32+complex64
tol 0
in x0 uint16 0 :
in x1 uint32 0 :
in x2 complex64 0 :
out complex128 0 :
case uint16+uint32+complex128
tol 0
in x0 uint16 0 :
in x1 uint32 0 :
in x2 complex128 0 :
out complex128 0 :
case uint16+uint64+uint64
tol 0
in x0 uint16 0 :
in x1 uint64 0 :
in x2 uint64 0 :
out uint64 0 :
case uint16+uint64+float32
tol 0
in x0 uint16 0 :
in x1 uint64 0 :
in x2 float32 0 :
out float64 0 :
case uint16+uint64+float64
tol 0
in x0 uint16 0 :
in x1 uint64 0 :
in x2 float64 0 :
out float64 0 :
case uint16+uint64+complex64
tol 0
in x0 uint16 0 :
in x1 uint64 0 :
in x2 complex64 0 :
out complex128 0 :
case uint16+uint64+complex128
tol 0
in x0 uint16 0 :
in x1 uint64 0 :
in x2 complex128 0 :
out complex128 0 :
case uint16+float32+float32
tol 0
in x0 uint16 0 :
in x1 float32 0 :
in x2 float32 0 :
out float32 0 :
case uint16+float32+float64
tol 0
in x0 uint16 0 :
in x1 float32 0 :
in x2 float64 0 :
out float64 0 :
case uint16+float32+complex64
tol 0
in x0 uint16 0 :
in x1 float32 0 :
in x2 complex64 0 :
out complex64 0 :
case uint16+float32+complex128
tol 0
in x0 uint16 0 :
in x1 float32 0 :
in x2 complex128 0 :
out complex128 0 :
case uint16+float64+float64
tol 0
in x0 uint16 0 :
in x1 float64 0 :
in x2 float64 0 :
out float64 0 :
case uint16+float64+complex64
tol 0
in x0 uint16 0 :
in x1 float64 0 :
in x2 complex64 0 :
out complex128 0 :
case uint16+float64+complex128
tol 0
in x0 uint16 0 :
in x1 float64 0 :
in x2 complex128 0 :
out complex128 0 :
case uint16+complex64+complex64
tol 0
in x0 uint16 0 :
in x1 complex64 0 :
in x2 complex64 0 :
out complex64 0 :
case uint16+complex64+complex128
tol 0
in x0 uint16 0 :
in x1 complex64 0 :
in x2 complex128 0 :
out complex128 0 :
case uint16+complex128+complex128
tol 0
in x0 uint16 0 :
in x1 complex128 0 :
in x2 complex128 0 :
out complex128 0 :
case uint32+uint32+uint32
tol 0
in x0 uint32 0 :
in x1 uint32 0 :
in x2 uint32 0 :
out uint32 0 :
case uint32+uint32+uint64
tol 0
in x0 uint32 0 :
in x1 uint32 0 :
in x2 uint64 0 :
out uint64 0 :
case uint32+uint32+float32
tol 0
in x0 uint32 0 :
in x1 uint32 0 :
in x2 float32 0 :
out float64 0 :
case uint32+uint32+float64
tol 0
in x0 uint32 0 :
in x1 uint32 0 :
in x2 float64 0 :
out float64 0 :
case uint32+uint32+complex64
tol 0
in x0 uint32 0 :
in x1 uint32 0 :
in x2 complex64 0 :
out complex128 0 :
case uint32+uint32+complex128
tol 0
in x0 uint32 0 :
in x1 uint32 0 :
in x2 complex128 0 :
out complex128 0 :
case uint32+uint64+uint64
tol 0
in x0 uint32 0 :
in x1 uint64 0 :
in x2 uint64 0 :
out uint64 0 :
case uint32+uint64+float32
tol 0
in x0 uint32 0 :
in x1 uint64 0 :
in x2 float32 0 :
out float64 0 :
case uint32+uint64+float64
tol 0
in x0 uint32 0 :
in x1 uint64 0 :
in x2 float64 0 :
out float64 0 :
case uint32+uint64+complex64
tol 0
in x0 uint32 0 :
in x1 uint64 0 :
in x2 complex64 0 :
out complex128 0 :
case uint32+uint64+complex128
tol 0
in x0 uint32 0 :
in x1 uint64 0 :
in x2 complex128 0 :
out complex128 0 :
case uint32+float32+float32
tol 0
in x0 uint32 0 :
in x1 float32 0 :
in x2 float32 0 :
out float64 0 :
case uint32+float32+float64
tol 0
in x0 uint32 0 :
in x1 float32 0 :
in x2 float64 0 :
out float64 0 :
case uint32+float32+complex64
tol 0
in x0 uint32 0 :
in x1 float32 0 :
in x2 complex64 0 :
out complex128 0 :
case uint32+float32+complex128
tol 0
in x0 uint32 0 :
in x1 float32 0 :
in x2 complex128 0 :
out complex128 0 :
case uint32+float64+float64
tol 0
in x0 uint32 0 :
in x1 float64 0 :
in x2 float64 0 :
out float64 0 :
case uint32+float64+complex64
tol 0
in x0 uint32 0 :
in x1 float64 0 :
in x2 complex64 0 :
out complex128 0 :
case uint32+float64+complex128
tol 0
in x0 uint32 0 :
in x1 float64 0 :
in x2 complex128 0 :
out complex128 0 :
case uint32+complex64+complex64
tol 0
in x0 uint32 0 :
in x1 complex64 0 :
in x2 complex64 0 :
out complex128 0 :
case uint32+complex64+complex128
tol 0
in x0 uint32 0 :
in x1 complex64 0 :
in x2 complex128 0 :
out complex128 0 :
case uint32+complex128+complex128
tol 0
in x0 uint32 0 :
in x1 complex128 0 :
in x2 complex128 0 :
out complex128 0 :
case uint64+uint64+uint64
tol 0
in x0 uint64 0 :
in x1 uint64 0 :
in x2 uint64 0 :
out uint64 0 :
case uint64+uint64+float32
tol 0
in x0 uint64 0 :
in x1 uint64 0 :
in x2 float32 0 :
out float64 0 :
case uint64+uint64+float64
tol 0
in x0 uint64 0 :
in x1 uint64 0 :
in x2 float64 0 :
out float64 0 :
case uint64+uint64+complex64
tol 0
in x0 uint64 0 :
in x1 uint64 0 :
in x2 complex64 0 :
out complex128 0 :
case uint64+uint64+complex128
tol 0
in x0 uint64 0 :
in x1 uint64 0 :
in x2 complex128 0 :
out complex128 0 :
case uint64+float32+float32
tol 0
in x0 uint64 0 :
in x1 float32 0 :
in x2 float32 0 :
out float64 0 :
case uint64+float32+float64
tol 0
in x0 uint64 0 :
in x1 float32 0 :
in x2 float64 0 :
out float64 0 :
case uint64+float32+complex64
tol 0
in x0 uint64 0 :
in x1 float32 0 :
in x2 complex64 0 :
out complex128 0 :
case uint64+float32+complex128
tol 0
in x0 uint64 0 :
in x1 float32 0 :
in x2 complex128 0 :
out complex128 0 :
case uint64+float64+float64
tol 0
in x0 uint64 0 :
in x1 float64 0 :
in x2 float64 0 :
out float64 0 :
case uint64+float64+complex64
tol 0
in x0 uint64 0 :
in x1 float64 0 :
in x2 complex64 0 :
out complex128 0 :
case uint64+float64+complex128
tol 0
in x0 uint64 0 :
in x1 float64 0 :
in x2 complex128 0 :
out complex128 0 :
case uint64+complex64+complex64
tol 0
in x0 uint64 0 :
in x1 complex64 0 :
in x2 complex64 0 :
out complex128 0 :
case uint64+complex64+complex128
tol 0
in x0 uint64 0 :
in x1 complex64 0 :
in x2 complex128 0 :
out complex128 0 :
case uint64+complex128+complex128
tol 0
in x0 uint64 0 :
in x1 complex128 0 :
in x2 complex128 0 :
out complex128 0 :
case float32+float32+float32
tol 0
in x0 float32 0 :
in x1 float32 0 :
in x2 float32 0 :
out float32 0 :
case float32+float32+float64
tol 0
in x0 float32 0 :
in x1 float32 0 :
in x2 float64 0 :
out float64 0 :
case float32+float32+complex64
tol 0
in x0 float32 0 :
in x1 float32 0 :
in x2 complex64 0 :
out complex64 0 :
case float32+float32+complex128
tol 0
in x0 float32 0 :
in x1 float32 0 :
in x2 complex128 0 :
out complex128 0 :
case float32+float64+float64
tol 0
in x0 float32 0 :
in x1 float64 0 :
in x2 float64 0 :
out float64 0 :
case float32+float64+complex64
tol 0
in x0 float32 0 :
in x1 float64 0 :
in x2 complex64 0 :
out complex128 0 :
case float32+float64+complex128
tol 0
in x0 float32 0 :
in x1 float64 0 :
in x2 complex128 0 :
out complex128 0 :
case float32+complex64+complex64
tol 0
in x0 float32 0 :
in x1 complex64 0 :
in x2 complex64 0 :
out complex64 0 :
case float32+complex64+complex128
tol 0
in x0 float32 0 :
in x1 complex64 0 :
in x2 complex128 0 :
out complex128 0 :
case float32+complex128+complex128
tol 0
in x0 float32 0 :
in x1 complex128 0 :
in x2 complex128 0 :
out complex128 0 :
case float64+float64+float64
tol 0
in x0 float64 0 :
in x1 float64 0 :
in x2 float64 0 :
out float64 0 :
case float64+float64+complex64
tol 0
in x0 float64 0 :
in x1 float64 0 :
in x2 complex64 0 :
out complex128 0 :
case float64+float64+complex128
tol 0
in x0 float64 0 :
in x1 float64 0 :
in x2 complex128 0 :
out complex128 0 :
case float64+complex64+complex64
tol 0
in x0 float64 0 :
in x1 complex64 0 :
in x2 complex64 0 :
out complex128 0 :
case float64+complex64+complex128
tol 0
in x0 float64 0 :
in x1 complex64 0 :
in x2 complex128 0 :
out complex128 0 :
case float64+complex128+complex128
tol 0
in x0 float64 0 :
in x1 complex128 0 :
in x2 complex128 0 :
out complex128 0 :
case complex64+complex64+complex64
tol 0
in x0 complex64 0 :
in x1 complex64 0 :
in x2 complex64 0 :
out complex64 0 :
case complex64+complex64+complex128
tol 0
in x0 complex64 0 :
in x1 complex64 0 :
in x2 complex128 0 :
out complex128 0 :
case complex64+complex128+complex128
tol 0
in x0 complex64 0 :
in x1 complex128 0 :
in x2 complex128 0 :
out complex128 0 :
case complex128+complex128+complex128
tol 0
in x0 complex128 0 :
in x1 complex128 0 :
in x2 complex128 0 :
out complex128 0 :
"""
