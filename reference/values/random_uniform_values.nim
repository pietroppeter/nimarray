## NumPy's values for `random_uniform`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const randomUniformCases* = """
nimarray-reference 1
numpy 2.5.5
function random_uniform
case 0/0.0..1.0/6
tol 0
in seed uint32 - : 0
arg low float 0000000000000000
arg high float 3ff0000000000000
arg size ints 6
out float64 6 : 3fe18fe1565f12a8 3fe6e2d4cf608733 3fe349d66b6e894b 3fe16faedb6395f5 3fdb1d2904fd0ef6 3fe4ab2a21899b5b
case 0/-1.0..1.0/6
tol 0
in seed uint32 - : 0
arg low float bff0000000000000
arg high float 3ff0000000000000
arg size ints 6
out float64 6 : 3fb8fe1565f12a80 3fdb8b533d821ccc 3fca4eb35b744a58 3fb6faedb6395f50 bfc38b5bec0bc428 3fd2aca886266d6c
case 0/2.5..2.75/6
tol 0
in seed uint32 - : 0
arg low float 4004000000000000
arg high float 4006000000000000
arg size ints 6
out float64 6 : 400518fe1565f12a 40056e2d4cf60873 4005349d66b6e895 400516faedb6395f 4004d8e94827e878 40054ab2a21899b6
case 0/5.0..-5.0/6
tol 0
in seed uint32 - : 0
arg low float 4014000000000000
arg high float c014000000000000
arg size ints 6
out float64 6 : bfdf3d9abf6d7520 c001371406715200 bff071301928ae78 bfdcb9a923c7b720 3fe86e32e70eb530 bff757d2a7b008c8
case 0/10000000000.0..1000000000000.0/6
tol 0
in seed uint32 - : 0
arg low float 4202a05f20000000
arg high float 426d1a94a2000000
arg size ints 6
out float64 6 : 42601a9862c701a6 4264e5cbcab89640 4261a88896acddae 425ffb35b78fbb63 4258fed4a1146101 4262e6ab498bffaa
case 0/3.0..3.0/6
tol 0
in seed uint32 - : 0
arg low float 4008000000000000
arg high float 4008000000000000
arg size ints 6
out float64 6 : 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000
case 0/one
tol 0
in seed uint32 - : 0
arg low float c000000000000000
arg high float 4008000000000000
arg size none
out float64 - : 3fe7cf66afdb5d48
case 0/2x2x2
tol 0
in seed uint32 - : 0
arg low float 0000000000000000
arg high float 4024000000000000
arg size ints 2,2,2
out float64 2,2,2 : 4015f3d9abf6d752 401c9b8a0338a900 40181c4c064a2b9e 4015cb9a923c7b72 4010f239a31e295a 4019d5f4a9ec0232 401180e49e7cd823 4021d5e0b5244bda
case 42/0.0..1.0/6
tol 0
in seed uint32 - : 42
arg low float 0000000000000000
arg high float 3ff0000000000000
arg size ints 6
out float64 6 : 3fd7f8771e5f51ec 3fee6c4068bbd654 3fe76c7e8f1e6751 3fe32835d6632cb0 3fc3f86b37222184 3fc3f7a0e1997f4c
case 42/-1.0..1.0/6
tol 0
in seed uint32 - : 42
arg low float bff0000000000000
arg high float 3ff0000000000000
arg size ints 6
out float64 6 : bfd00f11c3415c28 3fecd880d177aca8 3fddb1fa3c799d44 3fc941aeb3196580 bfe603ca646eef3e bfe6042f8f33405a
case 42/2.5..2.75/6
tol 0
in seed uint32 - : 42
arg low float 4004000000000000
arg high float 4006000000000000
arg size ints 6
out float64 6 : 4004bfc3b8f2fa8f 4005e6c4068bbd65 400576c7e8f1e675 400532835d6632cb 40044fe1acdc8886 40044fde838665fd
case 42/5.0..-5.0/6
tol 0
in seed uint32 - : 42
arg low float 4014000000000000
arg high float c014000000000000
arg size ints 6
out float64 6 : 3ff412d63411b332 c012075082eacbe8 c0028f3c65cc024a bfef921a5fdfbee0 400b84bcfd8aab0e 400b853b73001070
case 42/10000000000.0..1000000000000.0/6
tol 0
in seed uint32 - : 42
arg low float 4202a05f20000000
arg high float 426d1a94a2000000
arg size ints 6
out float64 6 : 42562a489176b8e3 426baf0baeba3a25 426561bf743b2950 42618a416c5b621f 4243253e6e0b018e 424324883f8e6b99
case 42/3.0..3.0/6
tol 0
in seed uint32 - : 42
arg low float 4008000000000000
arg high float 4008000000000000
arg size ints 6
out float64 6 : 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000
case 42/one
tol 0
in seed uint32 - : 42
arg low float c000000000000000
arg high float 4008000000000000
arg size none
out float64 - : bfc04b58d046ccc8
case 42/2x2x2
tol 0
in seed uint32 - : 42
arg low float 0000000000000000
arg high float 4024000000000000
arg size ints 2,2,2
out float64 2,2,2 : 400df694e5f72667 402303a8417565f4 401d479e32e60125 4017f2434bfbf7dc 3ff8f68604eaa9e5 3ff8f58919ffdf1f 3fe29635a25eb566 402152d265d592d1
case array3/0.0..1.0/6
tol 0
in seed int64 3 : 1 2 3
arg low float 0000000000000000
arg high float 3ff0000000000000
arg size ints 6
out float64 6 : 3fe383fbc97230c2 3fec5fd27a5da181 3fde7c4d155e5af8 3fecb99df1bee0e1 3f9e2c52c40d5de0 3fed38b62b91861a
case array3/-1.0..1.0/6
tol 0
in seed int64 3 : 1 2 3
arg low float bff0000000000000
arg high float 3ff0000000000000
arg size ints 6
out float64 6 : 3fcc1fde4b918610 3fe8bfa4f4bb4302 bfa83b2eaa1a5080 3fe9733be37dc1c2 bfee1d3ad3bf2a22 3fea716c57230c34
case array3/2.5..2.75/6
tol 0
in seed int64 3 : 1 2 3
arg low float 4004000000000000
arg high float 4006000000000000
arg size ints 6
out float64 6 : 4005383fbc97230c 4005c5fd27a5da18 4004f3e268aaf2d8 4005cb99df1bee0e 40040f16296206af 4005d38b62b91862
case array3/5.0..-5.0/6
tol 0
in seed int64 3 : 1 2 3
arg low float 4014000000000000
arg high float c014000000000000
arg size ints 6
out float64 6 : bff193eaef3af3c8 c00eef8e31ea13c4 3fce49fa54a0e4a0 c00fd00adc5d3234 4012d244c4577a55 c01086e3b675e7a0
case array3/10000000000.0..1000000000000.0/6
tol 0
in seed int64 3 : 1 2 3
arg low float 4202a05f20000000
arg high float 426d1a94a2000000
arg size ints 6
out float64 6 : 4261dce35e9d7b93 4269d6d979d2913a 425c08009e44e3ed 426a27b36289aa1b 42223d9511998f36 426a9a22fea52698
case array3/3.0..3.0/6
tol 0
in seed int64 3 : 1 2 3
arg low float 4008000000000000
arg high float 4008000000000000
arg size ints 6
out float64 6 : 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000
case array3/one
tol 0
in seed int64 3 : 1 2 3
arg low float c000000000000000
arg high float 4008000000000000
arg size none
out float64 - : 3ff0c9f5779d79e4
case array3/2x2x2
tol 0
in seed int64 3 : 1 2 3
arg low float 0000000000000000
arg high float 4024000000000000
arg size ints 2,2,2
out float64 2,2,2 : 401864fabbcebcf2 4021bbe38c7a84f1 40130db02d5af8db 4021f402b7174c8d 3fd2dbb3ba885aac 40224371db3af3d0 4017ced053dbce2e 40230cc7b0520162
"""
