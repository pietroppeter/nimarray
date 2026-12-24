## NumPy's values for `broadcast_to`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const broadcastToCases* = """
nimarray-reference 1
numpy 2.5.5
function broadcast_to
case float64/4-to-3x4
tol 0
in x float64 4 : 3ffd79c194c364f8 3ff53dd613f27bea 3fef1f9d0680e5f4 bff6d262214b3bdc
arg shape ints 3,4
out float64 3,4 : 3ffd79c194c364f8 3ff53dd613f27bea 3fef1f9d0680e5f4 bff6d262214b3bdc 3ffd79c194c364f8 3ff53dd613f27bea 3fef1f9d0680e5f4 bff6d262214b3bdc 3ffd79c194c364f8 3ff53dd613f27bea 3fef1f9d0680e5f4 bff6d262214b3bdc
case float64/3x1-to-3x4
tol 0
in x float64 3,1 : bff00c067ac44ba4 bff52cf503fa82de 3fe2a626fa6c5bd8
arg shape ints 3,4
out float64 3,4 : bff00c067ac44ba4 bff00c067ac44ba4 bff00c067ac44ba4 bff00c067ac44ba4 bff52cf503fa82de bff52cf503fa82de bff52cf503fa82de bff52cf503fa82de 3fe2a626fa6c5bd8 3fe2a626fa6c5bd8 3fe2a626fa6c5bd8 3fe2a626fa6c5bd8
case float64/1-to-2x3
tol 0
in x float64 1 : bff5a22326b5320a
arg shape ints 2,3
out float64 2,3 : bff5a22326b5320a bff5a22326b5320a bff5a22326b5320a bff5a22326b5320a bff5a22326b5320a bff5a22326b5320a
case float64/scalar-to-2x2
tol 0
in x float64 - : 3fd0d97a65bb2f20
arg shape ints 2,2
out float64 2,2 : 3fd0d97a65bb2f20 3fd0d97a65bb2f20 3fd0d97a65bb2f20 3fd0d97a65bb2f20
case float64/1x4-to-2x3x4
tol 0
in x float64 1,4 : 3ffa53cfa14a49cc 3ff28a65a96a7d8e 3fee9ca5a2d423ec 3fe82d2b0d47dd94
arg shape ints 2,3,4
out float64 2,3,4 : 3ffa53cfa14a49cc 3ff28a65a96a7d8e 3fee9ca5a2d423ec 3fe82d2b0d47dd94 3ffa53cfa14a49cc 3ff28a65a96a7d8e 3fee9ca5a2d423ec 3fe82d2b0d47dd94 3ffa53cfa14a49cc 3ff28a65a96a7d8e 3fee9ca5a2d423ec 3fe82d2b0d47dd94 3ffa53cfa14a49cc 3ff28a65a96a7d8e 3fee9ca5a2d423ec 3fe82d2b0d47dd94 3ffa53cfa14a49cc 3ff28a65a96a7d8e 3fee9ca5a2d423ec 3fe82d2b0d47dd94 3ffa53cfa14a49cc 3ff28a65a96a7d8e 3fee9ca5a2d423ec 3fe82d2b0d47dd94
case float64/2x1x4-to-2x3x4
tol 0
in x float64 2,1,4 : bff06cc9f50c8d8e 3fff579fd0548e34 3fe5c4be9ffb2aa0 bfe8075b0fae5680 3ff95b2a09f07268 bfd865d4eed75f80 bfffc6433c3d848c bffd9ec0b0aaa3ea
arg shape ints 2,3,4
out float64 2,3,4 : bff06cc9f50c8d8e 3fff579fd0548e34 3fe5c4be9ffb2aa0 bfe8075b0fae5680 bff06cc9f50c8d8e 3fff579fd0548e34 3fe5c4be9ffb2aa0 bfe8075b0fae5680 bff06cc9f50c8d8e 3fff579fd0548e34 3fe5c4be9ffb2aa0 bfe8075b0fae5680 3ff95b2a09f07268 bfd865d4eed75f80 bfffc6433c3d848c bffd9ec0b0aaa3ea 3ff95b2a09f07268 bfd865d4eed75f80 bfffc6433c3d848c bffd9ec0b0aaa3ea 3ff95b2a09f07268 bfd865d4eed75f80 bfffc6433c3d848c bffd9ec0b0aaa3ea
case int16/4-to-3x4
tol 0
in x int16 4 : 32767 -32768 37 26
arg shape ints 3,4
out int16 3,4 : 32767 -32768 37 26 32767 -32768 37 26 32767 -32768 37 26
case int16/3x1-to-3x4
tol 0
in x int16 3,1 : 32767 -32768 -24
arg shape ints 3,4
out int16 3,4 : 32767 32767 32767 32767 -32768 -32768 -32768 -32768 -24 -24 -24 -24
case int16/1-to-2x3
tol 0
in x int16 1 : 32767
arg shape ints 2,3
out int16 2,3 : 32767 32767 32767 32767 32767 32767
case int16/scalar-to-2x2
tol 0
in x int16 - : 32767
arg shape ints 2,2
out int16 2,2 : 32767 32767 32767 32767
case int16/1x4-to-2x3x4
tol 0
in x int16 1,4 : 32767 -32768 26 23
arg shape ints 2,3,4
out int16 2,3,4 : 32767 -32768 26 23 32767 -32768 26 23 32767 -32768 26 23 32767 -32768 26 23 32767 -32768 26 23 32767 -32768 26 23
case int16/2x1x4-to-2x3x4
tol 0
in x int16 2,1,4 : 32767 -32768 11 66 44 76 -97 -14
arg shape ints 2,3,4
out int16 2,3,4 : 32767 -32768 11 66 32767 -32768 11 66 32767 -32768 11 66 44 76 -97 -14 44 76 -97 -14 44 76 -97 -14
case bool/4-to-3x4
tol 0
in x bool 4 : 0 0 1 1
arg shape ints 3,4
out bool 3,4 : 0 0 1 1 0 0 1 1 0 0 1 1
case bool/3x1-to-3x4
tol 0
in x bool 3,1 : 0 0 0
arg shape ints 3,4
out bool 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
case bool/1-to-2x3
tol 0
in x bool 1 : 0
arg shape ints 2,3
out bool 2,3 : 0 0 0 0 0 0
case bool/scalar-to-2x2
tol 0
in x bool - : 1
arg shape ints 2,2
out bool 2,2 : 1 1 1 1
case bool/1x4-to-2x3x4
tol 0
in x bool 1,4 : 1 0 1 1
arg shape ints 2,3,4
out bool 2,3,4 : 1 0 1 1 1 0 1 1 1 0 1 1 1 0 1 1 1 0 1 1 1 0 1 1
case bool/2x1x4-to-2x3x4
tol 0
in x bool 2,1,4 : 1 1 0 0 0 1 0 1
arg shape ints 2,3,4
out bool 2,3,4 : 1 1 0 0 1 1 0 0 1 1 0 0 0 1 0 1 0 1 0 1 0 1 0 1
"""
