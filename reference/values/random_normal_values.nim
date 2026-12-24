## NumPy's values for `random_normal`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const randomNormalCases* = """
nimarray-reference 1
numpy 2.5.5
function random_normal
case 0/0.0+1.0/6
tol 2
in seed uint32 - : 0
arg loc float 0000000000000000
arg scale float 3ff0000000000000
arg size ints 6
out float64 6 : 3ffc398ef3e5cfa5 3fd99c2cfacc8953 3fef51d25222c9ab 4001ed5969e3314e 3ffde1847cb13dda bfef45dc42a58c82
case 0/10.0+0.5/6
tol 2
in seed uint32 - : 0
arg loc float 4024000000000000
arg scale float 3fe0000000000000
arg size ints 6
out float64 6 : 4025c398ef3e5cfa 40246670b3eb3225 4024fa8e9291164d 40263dab2d3c662a 4025de1847cb13de 402305d11dead39c
case 0/-3.0+100.0/6
tol 2
in seed uint32 - : 0
arg loc float c008000000000000
arg scale float 4059000000000000
arg size ints 6
out float64 6 : 4065acf7ae8b8a39 4042820323efcb49 4057b7ec502b2d8e 406ba2dbb572fd0a 4066f82f816a7852 c0592e94141155c6
case 0/2.0+0.0/6
tol 2
in seed uint32 - : 0
arg loc float 4000000000000000
arg scale float 0000000000000000
arg size ints 6
out float64 6 : 4000000000000000 4000000000000000 4000000000000000 4000000000000000 4000000000000000 4000000000000000
case 0/one
tol 2
in seed uint32 - : 0
arg loc float 3ff0000000000000
arg scale float 4000000000000000
arg size none
out float64 - : 40121cc779f2e7d2
case 0/2x2
tol 2
in seed uint32 - : 0
arg loc float 3ff0000000000000
arg scale float 4000000000000000
arg size ints 2,2
out float64 2,2 : 40121cc779f2e7d2 3ffcce167d6644aa 4007a8e9291164d6 4015ed5969e3314e
case 42/0.0+1.0/6
tol 2
in seed uint32 - : 42
arg loc float 0000000000000000
arg scale float 3ff0000000000000
arg size ints 6
out float64 6 : 3fdfca2a28a9307c bfc1b2a505de052a 3fe4b9dd50245e68 3ff85e548e01aa2b bfcdf8bcdf57a640 bfcdf8332670db3b
case 42/10.0+0.5/6
tol 2
in seed uint32 - : 42
arg loc float 4024000000000000
arg scale float 3fe0000000000000
arg size ints 6
out float64 6 : 40247f28a8a2a4c2 4023dc9ab5f443f6 4024a5ceea8122f3 402585e548e01aa3 4023c40e864150b4 4023c40f99b31e4a
case 42/-3.0+100.0/6
tol 2
in seed uint32 - : 42
arg loc float c008000000000000
arg scale float 4059000000000000
arg size ints 6
out float64 6 : 404755f0efc42de1 c030d390ec957409 404ee269cd38d382 4062a9b20ef14cf2 c03a6a538e7c79e2 c03a69e7f6082b46
case 42/2.0+0.0/6
tol 2
in seed uint32 - : 42
arg loc float 4000000000000000
arg scale float 0000000000000000
arg size ints 6
out float64 6 : 4000000000000000 4000000000000000 4000000000000000 4000000000000000 4000000000000000 4000000000000000
case 42/one
tol 2
in seed uint32 - : 42
arg loc float 3ff0000000000000
arg scale float 4000000000000000
arg size none
out float64 - : 3fffe5151454983e
case 42/2x2
tol 2
in seed uint32 - : 42
arg loc float 3ff0000000000000
arg scale float 4000000000000000
arg size ints 2,2
out float64 2,2 : 3fffe5151454983e 3fe726ad7d10fd6b 40025ceea8122f34 40102f2a4700d516
case array3/0.0+1.0/6
tol 2
in seed int64 3 : 1 2 3
arg loc float 0000000000000000
arg scale float 3ff0000000000000
arg size ints 6
out float64 6 : 3fecc12ffa7a487f 3fd056a6b13638a6 3fee748a9cfae4c8 bfacff1ee5573d3f 3fe182ca3011e805 3fbd78c1a54ca678
case array3/10.0+0.5/6
tol 2
in seed int64 3 : 1 2 3
arg loc float 4024000000000000
arg scale float 3fe0000000000000
arg size ints 6
out float64 6 : 4024e6097fd3d244 4024415a9ac4d8e3 4024f3a454e7d726 4023f180708d5461 40248c1651808f40 40241d78c1a54ca6
case array3/-3.0+100.0/6
tol 2
in seed int64 3 : 1 2 3
arg loc float c008000000000000
arg scale float 4059000000000000
arg size ints 6
out float64 6 : 4055b6ed7baf88a3 4036876474e4b883 40570b0c4aa402bc c02153a8119613ec 4049dc5beb1bfa88 402106574923e20e
case array3/2.0+0.0/6
tol 2
in seed int64 3 : 1 2 3
arg loc float 4000000000000000
arg scale float 0000000000000000
arg size ints 6
out float64 6 : 4000000000000000 4000000000000000 4000000000000000 4000000000000000 4000000000000000 4000000000000000
case array3/one
tol 2
in seed int64 3 : 1 2 3
arg loc float 3ff0000000000000
arg scale float 4000000000000000
arg size none
out float64 - : 40066097fd3d2440
case array3/2x2
tol 2
in seed int64 3 : 1 2 3
arg loc float 3ff0000000000000
arg scale float 4000000000000000
arg size ints 2,2
out float64 2,2 : 40066097fd3d2440 3ff82b53589b1c53 40073a454e7d7264 3fec601c23551858
"""
