## NumPy's values for `itruediv`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const itruedivCases* = """
nimarray-reference 1
numpy 2.5.5
function itruediv
case float64/3x4
tol 0
in x1 float64 3,4 : bfccb21002dcbf90 3fefd8d54946ff80 3ffde6e5a1d8efd0 3ff9c7db332ef526 3ffc855f7f3cf63c 3fd334b8ff2432b0 3ff31481261e9d0c bff755712aec7de0 3ff899cc67b58be6 bff12709fac520f8 3ff68e630c0a87e2 bfb9e0fe47baa4a0
arg view str whole
in x2 float64 3,4 : bfe455afc506df6c bff5209776b86a2e 3ffa5d4f740babce bff1d66514004f34 bfcd375572316570 bfca9a0b5352a150 bffaf5303a14bbe0 3ff142a9ec166fcc bff899d01cbf4cb8 3ffa11a2a51c30d6 bffa401784601dda bffcc09db61151e0
out float64 3,4 : 3fd6941daf4930fb bfe81e405b82adaa 3ff225945c8311c6 bff71ffd6879e5ae c01f3d151314436a bff71a77ed3774d0 bfe6a61c94f0d060 bff5a13e6c5bc130 bfeffffb2d85487d bfe50e130fb2ac1e bfeb7f280869a067 3faccd49d436d223
case float64/3x4-row
tol 0
in x1 float64 3,4 : bfccb21002dcbf90 3fefd8d54946ff80 3ffde6e5a1d8efd0 3ff9c7db332ef526 3ffc855f7f3cf63c 3fd334b8ff2432b0 3ff31481261e9d0c bff755712aec7de0 3ff899cc67b58be6 bff12709fac520f8 3ff68e630c0a87e2 bfb9e0fe47baa4a0
arg view str whole
in x2 float64 4 : bff3215f3125c90e bfeb3730b1d3ed08 3ffda9d7cebd4742 3fe137613460ebb4
out float64 3,4 : 3fc8000105e69468 bff2b9099f67d331 3ff020ee7b8fad8d 4007f59433486a93 bff7daa08e14d66c bfd69511187e1392 3fe495401e9a17c0 c005af6baf525c29 bff4934542ba2c37 3ff42af8386db699 3fe8553a4d9243b4 bfc80cf0a504775c
case float64/3x4-number
tol 0
in x1 float64 3,4 : bfccb21002dcbf90 3fefd8d54946ff80 3ffde6e5a1d8efd0 3ff9c7db332ef526 3ffc855f7f3cf63c 3fd334b8ff2432b0 3ff31481261e9d0c bff755712aec7de0 3ff899cc67b58be6 bff12709fac520f8 3ff68e630c0a87e2 bfb9e0fe47baa4a0
arg view str whole
arg x2 int 3
out float64 3,4 : bfb3216001e87fb5 3fd53b38db84aa55 3fe3ef43c13b4a8b 3fe12fe77774a36f 3fe30394ff7df97d 3fb99ba154304395 3fd970ac32d37c10 bfdf1c96e3e5fd2b 3fe066884523b299 bfd6deb7f906d6a0 3fde132ebab8b52d bfa140a98527186b
case float64/3x4-reversed
tol 0
in x1 float64 3,4 : bfccb21002dcbf90 3fefd8d54946ff80 3ffde6e5a1d8efd0 3ff9c7db332ef526 3ffc855f7f3cf63c 3fd334b8ff2432b0 3ff31481261e9d0c bff755712aec7de0 3ff899cc67b58be6 bff12709fac520f8 3ff68e630c0a87e2 bfb9e0fe47baa4a0
arg view str reversed
in x2 float64 3,4 : bfe455afc506df6c bff5209776b86a2e 3ffa5d4f740babce bff1d66514004f34 bfcd375572316570 bfca9a0b5352a150 bffaf5303a14bbe0 3ff142a9ec166fcc bff899d01cbf4cb8 3ffa11a2a51c30d6 bffa401784601dda bffcc09db61151e0
out float64 3,4 : c0035b4ef29a2590 3fe9fac97c304854 3feb60aedfcea826 3fb73689988feea9 c01f3d151314436a bff71a77ed3774d0 bfe6a61c94f0d060 bff5a13e6c5bc130 3fc2a9c3eb4532f1 3fe38bdec1aa7130 bff239c73813bffb bfecb14fe782273b
case float64/3x4-every-second-number
tol 0
in x1 float64 3,4 : bfccb21002dcbf90 3fefd8d54946ff80 3ffde6e5a1d8efd0 3ff9c7db332ef526 3ffc855f7f3cf63c 3fd334b8ff2432b0 3ff31481261e9d0c bff755712aec7de0 3ff899cc67b58be6 bff12709fac520f8 3ff68e630c0a87e2 bfb9e0fe47baa4a0
arg view str every-second
arg x2 int 3
out float64 2,4 : bfb3216001e87fb5 3fd53b38db84aa55 3fe3ef43c13b4a8b 3fe12fe77774a36f 3fe066884523b299 bfd6deb7f906d6a0 3fde132ebab8b52d bfa140a98527186b
case float32/3x4
tol 0
in x1 float32 3,4 : 3d8eec10 3e22c493 bf3045e8 bfc28629 bfefd1b4 bfe199e4 3f1b6a0a 3f51a810 3fcb751c bf22bc74 3e820269 bf49d8ec
arg view str whole
in x2 float32 3,4 : 3e97140f bf8c23cc 3f7123a6 bf2f7e12 3fb9f63f bfcf93d4 3e709ec7 bc061f38 3f3f9305 3f3c8eb2 bfff14f5 3fbb596f
out float32 3,4 : 3e722dec be14aaf8 bf3b22e4 400de196 bfa51216 3f8b1d34 4025590d c2c81638 4007f091 bf5cf16e be027a35 bf09e7bf
case float32/3x4-row
tol 0
in x1 float32 3,4 : 3d8eec10 3e22c493 bf3045e8 bfc28629 bfefd1b4 bfe199e4 3f1b6a0a 3f51a810 3fcb751c bf22bc74 3e820269 bf49d8ec
arg view str whole
in x2 float32 4 : 3f51176e 3fb81f22 3f025f8e 3fa90ab6
out float32 3,4 : 3daefc62 3de24f60 bfad1074 bf934b9d c012cf83 bf9cd615 3f9895ca 3f1ec0f8 3ff91a1a bee24416 3eff491a bf18d733
case float32/3x4-number
tol 0
in x1 float32 3,4 : 3d8eec10 3e22c493 bf3045e8 bfc28629 bfefd1b4 bfe199e4 3f1b6a0a 3f51a810 3fcb751c bf22bc74 3e820269 bf49d8ec
arg view str whole
arg x2 int 3
out float32 3,4 : 3cbe9015 3d590619 be6b07e0 bf01aec6 bf1fe123 bf166698 3e4f380d 3e8bc560 3f07a368 be58fb45 3dad588c be86909d
case float32/3x4-reversed
tol 0
in x1 float32 3,4 : 3d8eec10 3e22c493 bf3045e8 bfc28629 bfefd1b4 bfe199e4 3f1b6a0a 3f51a810 3fcb751c bf22bc74 3e820269 bf49d8ec
arg view str reversed
in x2 float32 3,4 : 3e97140f bf8c23cc 3f7123a6 bf2f7e12 3fb9f63f bfcf93d4 3e709ec7 bc061f38 3f3f9305 3f3c8eb2 bfff14f5 3fbb596f
out float32 3,4 : 40ac60b8 3f14a38d 3e8a0583 3f9338fe bfa51216 3f8b1d34 4025590d c2c81638 3dbefc7d 3e5cfc74 3eb0e855 bf84e6e1
case float32/3x4-every-second-number
tol 0
in x1 float32 3,4 : 3d8eec10 3e22c493 bf3045e8 bfc28629 bfefd1b4 bfe199e4 3f1b6a0a 3f51a810 3fcb751c bf22bc74 3e820269 bf49d8ec
arg view str every-second
arg x2 int 3
out float32 2,4 : 3cbe9015 3d590619 be6b07e0 bf01aec6 3f07a368 be58fb45 3dad588c be86909d
"""
