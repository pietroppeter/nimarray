## NumPy's values for `ipow`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const ipowCases* = """
nimarray-reference 1
numpy 2.5.5
function ipow
case float64/3x4-whole-2
tol 0
in x1 float64 3,4 : bfccb21002dcbf90 3fefd8d54946ff80 3ffde6e5a1d8efd0 3ff9c7db332ef526 3ffc855f7f3cf63c 3fd334b8ff2432b0 3ff31481261e9d0c bff755712aec7de0 3ff899cc67b58be6 bff12709fac520f8 3ff68e630c0a87e2 bfb9e0fe47baa4a0
arg view str whole
arg x2 int 2
out float64 3,4 : 3fa9bb7ad72a29ec 3fefb1da82e465aa 400bf10240bf98c4 4004c526b4237bf9 40096b930199571c 3fb70de518cb5fd1 3ff6c0cd017a788e 400103b6d07834af 4002e995cb49b57e 3ff26354758fa088 3fffcc838197d5a5 3f84edbb3fe4698e
case float64/3x4-every-second-2
tol 0
in x1 float64 3,4 : bfccb21002dcbf90 3fefd8d54946ff80 3ffde6e5a1d8efd0 3ff9c7db332ef526 3ffc855f7f3cf63c 3fd334b8ff2432b0 3ff31481261e9d0c bff755712aec7de0 3ff899cc67b58be6 bff12709fac520f8 3ff68e630c0a87e2 bfb9e0fe47baa4a0
arg view str every-second
arg x2 int 2
out float64 2,4 : 3fa9bb7ad72a29ec 3fefb1da82e465aa 400bf10240bf98c4 4004c526b4237bf9 4002e995cb49b57e 3ff26354758fa088 3fffcc838197d5a5 3f84edbb3fe4698e
case float32/3x4-whole-2
tol 0
in x1 float32 3,4 : 3d8eec10 3e22c493 bf3045e8 bfc28629 bfefd1b4 bfe199e4 3f1b6a0a 3f51a810 3fcb751c bf22bc74 3e820269 bf49d8ec
arg view str whole
arg x2 int 2
out float32 3,4 : 3b9f9577 3ccefac2 3ef2c064 4013cf9c 4060a93a 4046cfdf 3ebcb328 3f2bb3d8 4021b2f0 3ecee61b 3d840ce5 3f1f265a
case float32/3x4-every-second-2
tol 0
in x1 float32 3,4 : 3d8eec10 3e22c493 bf3045e8 bfc28629 bfefd1b4 bfe199e4 3f1b6a0a 3f51a810 3fcb751c bf22bc74 3e820269 bf49d8ec
arg view str every-second
arg x2 int 2
out float32 2,4 : 3b9f9577 3ccefac2 3ef2c064 4013cf9c 4021b2f0 3ecee61b 3d840ce5 3f1f265a
case int8/3x4-whole-2
tol 0
in x1 int8 3,4 : 127 -128 37 65 -96 90 66 -74 -85 46 82 -32
arg view str whole
arg x2 int 2
out int8 3,4 : 1 0 89 -127 0 -92 4 100 57 68 68 0
case int8/3x4-every-second-2
tol 0
in x1 int8 3,4 : 127 -128 37 65 -96 90 66 -74 -85 46 82 -32
arg view str every-second
arg x2 int 2
out int8 2,4 : 1 0 89 -127 57 68 68 0
case uint64/3x4-whole-2
tol 0
in x1 uint64 3,4 : 18446744073709551615 0 68 13 3 41 66 69 73 30 78 76
arg view str whole
arg x2 int 2
out uint64 3,4 : 1 0 4624 169 9 1681 4356 4761 5329 900 6084 5776
case uint64/3x4-every-second-2
tol 0
in x1 uint64 3,4 : 18446744073709551615 0 68 13 3 41 66 69 73 30 78 76
arg view str every-second
arg x2 int 2
out uint64 2,4 : 1 0 4624 169 5329 900 6084 5776
"""
