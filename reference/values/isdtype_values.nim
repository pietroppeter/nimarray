## NumPy's values for `isdtype`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const isdtypeCases* = """
nimarray-reference 1
numpy 2.5.5
function isdtype
case bool/bool
tol 0
in x bool 0 :
arg kind str bool
out bool - : 1
case bool/signed-integer
tol 0
in x bool 0 :
arg kind str signed-integer
out bool - : 0
case bool/unsigned-integer
tol 0
in x bool 0 :
arg kind str unsigned-integer
out bool - : 0
case bool/integral
tol 0
in x bool 0 :
arg kind str integral
out bool - : 0
case bool/real-floating
tol 0
in x bool 0 :
arg kind str real-floating
out bool - : 0
case bool/complex-floating
tol 0
in x bool 0 :
arg kind str complex-floating
out bool - : 0
case bool/numeric
tol 0
in x bool 0 :
arg kind str numeric
out bool - : 0
case int8/bool
tol 0
in x int8 0 :
arg kind str bool
out bool - : 0
case int8/signed-integer
tol 0
in x int8 0 :
arg kind str signed-integer
out bool - : 1
case int8/unsigned-integer
tol 0
in x int8 0 :
arg kind str unsigned-integer
out bool - : 0
case int8/integral
tol 0
in x int8 0 :
arg kind str integral
out bool - : 1
case int8/real-floating
tol 0
in x int8 0 :
arg kind str real-floating
out bool - : 0
case int8/complex-floating
tol 0
in x int8 0 :
arg kind str complex-floating
out bool - : 0
case int8/numeric
tol 0
in x int8 0 :
arg kind str numeric
out bool - : 1
case int16/bool
tol 0
in x int16 0 :
arg kind str bool
out bool - : 0
case int16/signed-integer
tol 0
in x int16 0 :
arg kind str signed-integer
out bool - : 1
case int16/unsigned-integer
tol 0
in x int16 0 :
arg kind str unsigned-integer
out bool - : 0
case int16/integral
tol 0
in x int16 0 :
arg kind str integral
out bool - : 1
case int16/real-floating
tol 0
in x int16 0 :
arg kind str real-floating
out bool - : 0
case int16/complex-floating
tol 0
in x int16 0 :
arg kind str complex-floating
out bool - : 0
case int16/numeric
tol 0
in x int16 0 :
arg kind str numeric
out bool - : 1
case int32/bool
tol 0
in x int32 0 :
arg kind str bool
out bool - : 0
case int32/signed-integer
tol 0
in x int32 0 :
arg kind str signed-integer
out bool - : 1
case int32/unsigned-integer
tol 0
in x int32 0 :
arg kind str unsigned-integer
out bool - : 0
case int32/integral
tol 0
in x int32 0 :
arg kind str integral
out bool - : 1
case int32/real-floating
tol 0
in x int32 0 :
arg kind str real-floating
out bool - : 0
case int32/complex-floating
tol 0
in x int32 0 :
arg kind str complex-floating
out bool - : 0
case int32/numeric
tol 0
in x int32 0 :
arg kind str numeric
out bool - : 1
case int64/bool
tol 0
in x int64 0 :
arg kind str bool
out bool - : 0
case int64/signed-integer
tol 0
in x int64 0 :
arg kind str signed-integer
out bool - : 1
case int64/unsigned-integer
tol 0
in x int64 0 :
arg kind str unsigned-integer
out bool - : 0
case int64/integral
tol 0
in x int64 0 :
arg kind str integral
out bool - : 1
case int64/real-floating
tol 0
in x int64 0 :
arg kind str real-floating
out bool - : 0
case int64/complex-floating
tol 0
in x int64 0 :
arg kind str complex-floating
out bool - : 0
case int64/numeric
tol 0
in x int64 0 :
arg kind str numeric
out bool - : 1
case uint8/bool
tol 0
in x uint8 0 :
arg kind str bool
out bool - : 0
case uint8/signed-integer
tol 0
in x uint8 0 :
arg kind str signed-integer
out bool - : 0
case uint8/unsigned-integer
tol 0
in x uint8 0 :
arg kind str unsigned-integer
out bool - : 1
case uint8/integral
tol 0
in x uint8 0 :
arg kind str integral
out bool - : 1
case uint8/real-floating
tol 0
in x uint8 0 :
arg kind str real-floating
out bool - : 0
case uint8/complex-floating
tol 0
in x uint8 0 :
arg kind str complex-floating
out bool - : 0
case uint8/numeric
tol 0
in x uint8 0 :
arg kind str numeric
out bool - : 1
case uint16/bool
tol 0
in x uint16 0 :
arg kind str bool
out bool - : 0
case uint16/signed-integer
tol 0
in x uint16 0 :
arg kind str signed-integer
out bool - : 0
case uint16/unsigned-integer
tol 0
in x uint16 0 :
arg kind str unsigned-integer
out bool - : 1
case uint16/integral
tol 0
in x uint16 0 :
arg kind str integral
out bool - : 1
case uint16/real-floating
tol 0
in x uint16 0 :
arg kind str real-floating
out bool - : 0
case uint16/complex-floating
tol 0
in x uint16 0 :
arg kind str complex-floating
out bool - : 0
case uint16/numeric
tol 0
in x uint16 0 :
arg kind str numeric
out bool - : 1
case uint32/bool
tol 0
in x uint32 0 :
arg kind str bool
out bool - : 0
case uint32/signed-integer
tol 0
in x uint32 0 :
arg kind str signed-integer
out bool - : 0
case uint32/unsigned-integer
tol 0
in x uint32 0 :
arg kind str unsigned-integer
out bool - : 1
case uint32/integral
tol 0
in x uint32 0 :
arg kind str integral
out bool - : 1
case uint32/real-floating
tol 0
in x uint32 0 :
arg kind str real-floating
out bool - : 0
case uint32/complex-floating
tol 0
in x uint32 0 :
arg kind str complex-floating
out bool - : 0
case uint32/numeric
tol 0
in x uint32 0 :
arg kind str numeric
out bool - : 1
case uint64/bool
tol 0
in x uint64 0 :
arg kind str bool
out bool - : 0
case uint64/signed-integer
tol 0
in x uint64 0 :
arg kind str signed-integer
out bool - : 0
case uint64/unsigned-integer
tol 0
in x uint64 0 :
arg kind str unsigned-integer
out bool - : 1
case uint64/integral
tol 0
in x uint64 0 :
arg kind str integral
out bool - : 1
case uint64/real-floating
tol 0
in x uint64 0 :
arg kind str real-floating
out bool - : 0
case uint64/complex-floating
tol 0
in x uint64 0 :
arg kind str complex-floating
out bool - : 0
case uint64/numeric
tol 0
in x uint64 0 :
arg kind str numeric
out bool - : 1
case float32/bool
tol 0
in x float32 0 :
arg kind str bool
out bool - : 0
case float32/signed-integer
tol 0
in x float32 0 :
arg kind str signed-integer
out bool - : 0
case float32/unsigned-integer
tol 0
in x float32 0 :
arg kind str unsigned-integer
out bool - : 0
case float32/integral
tol 0
in x float32 0 :
arg kind str integral
out bool - : 0
case float32/real-floating
tol 0
in x float32 0 :
arg kind str real-floating
out bool - : 1
case float32/complex-floating
tol 0
in x float32 0 :
arg kind str complex-floating
out bool - : 0
case float32/numeric
tol 0
in x float32 0 :
arg kind str numeric
out bool - : 1
case float64/bool
tol 0
in x float64 0 :
arg kind str bool
out bool - : 0
case float64/signed-integer
tol 0
in x float64 0 :
arg kind str signed-integer
out bool - : 0
case float64/unsigned-integer
tol 0
in x float64 0 :
arg kind str unsigned-integer
out bool - : 0
case float64/integral
tol 0
in x float64 0 :
arg kind str integral
out bool - : 0
case float64/real-floating
tol 0
in x float64 0 :
arg kind str real-floating
out bool - : 1
case float64/complex-floating
tol 0
in x float64 0 :
arg kind str complex-floating
out bool - : 0
case float64/numeric
tol 0
in x float64 0 :
arg kind str numeric
out bool - : 1
case complex64/bool
tol 0
in x complex64 0 :
arg kind str bool
out bool - : 0
case complex64/signed-integer
tol 0
in x complex64 0 :
arg kind str signed-integer
out bool - : 0
case complex64/unsigned-integer
tol 0
in x complex64 0 :
arg kind str unsigned-integer
out bool - : 0
case complex64/integral
tol 0
in x complex64 0 :
arg kind str integral
out bool - : 0
case complex64/real-floating
tol 0
in x complex64 0 :
arg kind str real-floating
out bool - : 0
case complex64/complex-floating
tol 0
in x complex64 0 :
arg kind str complex-floating
out bool - : 1
case complex64/numeric
tol 0
in x complex64 0 :
arg kind str numeric
out bool - : 1
case complex128/bool
tol 0
in x complex128 0 :
arg kind str bool
out bool - : 0
case complex128/signed-integer
tol 0
in x complex128 0 :
arg kind str signed-integer
out bool - : 0
case complex128/unsigned-integer
tol 0
in x complex128 0 :
arg kind str unsigned-integer
out bool - : 0
case complex128/integral
tol 0
in x complex128 0 :
arg kind str integral
out bool - : 0
case complex128/real-floating
tol 0
in x complex128 0 :
arg kind str real-floating
out bool - : 0
case complex128/complex-floating
tol 0
in x complex128 0 :
arg kind str complex-floating
out bool - : 1
case complex128/numeric
tol 0
in x complex128 0 :
arg kind str numeric
out bool - : 1
"""
