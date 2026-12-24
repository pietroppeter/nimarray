## NumPy's values for `finfo`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const finfoCases* = """
nimarray-reference 1
numpy 2.5.5
function finfo
case float32/bits
tol 0
in x float32 0 :
arg field str bits
out int64 - : 32
case float32/eps
tol 0
in x float32 0 :
arg field str eps
out float32 - : 34000000
case float32/max
tol 0
in x float32 0 :
arg field str max
out float32 - : 7f7fffff
case float32/min
tol 0
in x float32 0 :
arg field str min
out float32 - : ff7fffff
case float32/smallest_normal
tol 0
in x float32 0 :
arg field str smallest_normal
out float32 - : 00800000
case float64/bits
tol 0
in x float64 0 :
arg field str bits
out int64 - : 64
case float64/eps
tol 0
in x float64 0 :
arg field str eps
out float64 - : 3cb0000000000000
case float64/max
tol 0
in x float64 0 :
arg field str max
out float64 - : 7fefffffffffffff
case float64/min
tol 0
in x float64 0 :
arg field str min
out float64 - : ffefffffffffffff
case float64/smallest_normal
tol 0
in x float64 0 :
arg field str smallest_normal
out float64 - : 0010000000000000
case complex64/bits
tol 0
in x complex64 0 :
arg field str bits
out int64 - : 32
case complex64/eps
tol 0
in x complex64 0 :
arg field str eps
out float32 - : 34000000
case complex64/max
tol 0
in x complex64 0 :
arg field str max
out float32 - : 7f7fffff
case complex64/min
tol 0
in x complex64 0 :
arg field str min
out float32 - : ff7fffff
case complex64/smallest_normal
tol 0
in x complex64 0 :
arg field str smallest_normal
out float32 - : 00800000
case complex128/bits
tol 0
in x complex128 0 :
arg field str bits
out int64 - : 64
case complex128/eps
tol 0
in x complex128 0 :
arg field str eps
out float64 - : 3cb0000000000000
case complex128/max
tol 0
in x complex128 0 :
arg field str max
out float64 - : 7fefffffffffffff
case complex128/min
tol 0
in x complex128 0 :
arg field str min
out float64 - : ffefffffffffffff
case complex128/smallest_normal
tol 0
in x complex128 0 :
arg field str smallest_normal
out float64 - : 0010000000000000
"""
