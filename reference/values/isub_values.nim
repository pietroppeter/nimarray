## NumPy's values for `isub`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const isubCases* = """
nimarray-reference 1
numpy 2.5.5
function isub
case float64/3x4
tol 0
in x1 float64 3,4 : bfccb21002dcbf90 3fefd8d54946ff80 3ffde6e5a1d8efd0 3ff9c7db332ef526 3ffc855f7f3cf63c 3fd334b8ff2432b0 3ff31481261e9d0c bff755712aec7de0 3ff899cc67b58be6 bff12709fac520f8 3ff68e630c0a87e2 bfb9e0fe47baa4a0
arg view str whole
in x2 float64 3,4 : bfe455afc506df6c bff5209776b86a2e 3ffa5d4f740babce bff1d66514004f34 bfcd375572316570 bfca9a0b5352a150 bffaf5303a14bbe0 3ff142a9ec166fcc bff899d01cbf4cb8 3ffa11a2a51c30d6 bffa401784601dda bffcc09db61151e0
out float64 3,4 : 3fda5257889f5f10 400286810dadf4f7 3fcc4cb16e6a2010 4005cf202397a22d 4000162516c19175 3fe040df5466c1ac 400704d8b019ac76 c0044c0d8b8176d6 400899ce423a6c4f c0059c564ff0a8e7 4008673d483552de 3ffb228dd195a796
case float64/3x4-row
tol 0
in x1 float64 3,4 : bfccb21002dcbf90 3fefd8d54946ff80 3ffde6e5a1d8efd0 3ff9c7db332ef526 3ffc855f7f3cf63c 3fd334b8ff2432b0 3ff31481261e9d0c bff755712aec7de0 3ff899cc67b58be6 bff12709fac520f8 3ff68e630c0a87e2 bfb9e0fe47baa4a0
arg view str whole
in x2 float64 4 : bff3215f3125c90e bfeb3730b1d3ed08 3ffda9d7cebd4742 3fe137613460ebb4
out float64 3,4 : 3fef163a61946238 3ffd8802fd8d7644 3f8e86e98dd44700 3ff12c2a98fe7f4c 4007d35f58315fa5 3ff268c698b30330 bfe52aad513d546c bffff121c51cf3ba 4005dd95cc6daa7a bfcc5b8d0ed953a0 bfdc6dd30acafd80 bfe47380fd584048
case float64/3x4-number
tol 0
in x1 float64 3,4 : bfccb21002dcbf90 3fefd8d54946ff80 3ffde6e5a1d8efd0 3ff9c7db332ef526 3ffc855f7f3cf63c 3fd334b8ff2432b0 3ff31481261e9d0c bff755712aec7de0 3ff899cc67b58be6 bff12709fac520f8 3ff68e630c0a87e2 bfb9e0fe47baa4a0
arg view str whole
arg x2 int 3
out float64 3,4 : c009cb21002dcbf9 c00009caadae4020 bff2191a5e271030 bff63824ccd10ada bff37aa080c309c4 c0059968e01b79aa bffceb7ed9e162f4 c011d55c4abb1f78 bff76633984a741a c01049c27eb1483e bff9719cf3f5781e c008cf07f23dd525
case float64/3x4-reversed
tol 0
in x1 float64 3,4 : bfccb21002dcbf90 3fefd8d54946ff80 3ffde6e5a1d8efd0 3ff9c7db332ef526 3ffc855f7f3cf63c 3fd334b8ff2432b0 3ff31481261e9d0c bff755712aec7de0 3ff899cc67b58be6 bff12709fac520f8 3ff68e630c0a87e2 bfb9e0fe47baa4a0
arg view str reversed
in x2 float64 3,4 : bfe455afc506df6c bff5209776b86a2e 3ffa5d4f740babce bff1d66514004f34 bfcd375572316570 bfca9a0b5352a150 bffaf5303a14bbe0 3ff142a9ec166fcc bff899d01cbf4cb8 3ffa11a2a51c30d6 bffa401784601dda bffcc09db61151e0
out float64 3,4 : 40016252251c7dce 3fcfcc6bdf9a49b0 bfce776340091f60 3ff038552f84a4ea 4000162516c19175 3fe040df5466c1ac 400704d8b019ac76 c0044c0d8b8176d6 3ff5038e1c63b4c6 bfe44a7000f1622c 400c137e931c86d5 400b443c74a02383
case float64/3x4-every-second-number
tol 0
in x1 float64 3,4 : bfccb21002dcbf90 3fefd8d54946ff80 3ffde6e5a1d8efd0 3ff9c7db332ef526 3ffc855f7f3cf63c 3fd334b8ff2432b0 3ff31481261e9d0c bff755712aec7de0 3ff899cc67b58be6 bff12709fac520f8 3ff68e630c0a87e2 bfb9e0fe47baa4a0
arg view str every-second
arg x2 int 3
out float64 2,4 : c009cb21002dcbf9 c00009caadae4020 bff2191a5e271030 bff63824ccd10ada bff76633984a741a c01049c27eb1483e bff9719cf3f5781e c008cf07f23dd525
case float32/3x4
tol 0
in x1 float32 3,4 : 3d8eec10 3e22c493 bf3045e8 bfc28629 bfefd1b4 bfe199e4 3f1b6a0a 3f51a810 3fcb751c bf22bc74 3e820269 bf49d8ec
arg view str whole
in x2 float32 3,4 : 3e97140f bf8c23cc 3f7123a6 bf2f7e12 3fb9f63f bfcf93d4 3e709ec7 bc061f38 3f3f9305 3f3c8eb2 bfff14f5 3fbb596f
out float32 3,4 : be66b216 3fa07c5e bfd0b4c7 bf558e40 c054e3fa be103080 3ebe84b0 3f53c08d 3f575733 bfafa593 400fcac8 c01022f2
case float32/3x4-row
tol 0
in x1 float32 3,4 : 3d8eec10 3e22c493 bf3045e8 bfc28629 bfefd1b4 bfe199e4 3f1b6a0a 3f51a810 3fcb751c bf22bc74 3e820269 bf49d8ec
arg view str whole
in x2 float32 4 : 3f51176e 3fb81f22 3f025f8e 3fa90ab6
out float32 3,4 : bf3f39ec bfa3c690 bf9952bb c035c870 c02c2eb6 c04cdc83 3dc853e0 bf006d5c 3f45d2ca c004beae be82bcb3 c006fb96
case float32/3x4-number
tol 0
in x1 float32 3,4 : 3d8eec10 3e22c493 bf3045e8 bfc28629 bfefd1b4 bfe199e4 3f1b6a0a 3f51a810 3fcb751c bf22bc74 3e820269 bf49d8ec
arg view str whole
arg x2 int 3
out float32 3,4 : c03b88a0 c035d3b7 c06c117a c090a18a c09bf46d c0986679 c019257e c00b95fc bfb48ae4 c068af1d c02fbfb3 c072763b
case float32/3x4-reversed
tol 0
in x1 float32 3,4 : 3d8eec10 3e22c493 bf3045e8 bfc28629 bfefd1b4 bfe199e4 3f1b6a0a 3f51a810 3fcb751c bf22bc74 3e820269 bf49d8ec
arg view str reversed
in x2 float32 3,4 : 3e97140f bf8c23cc 3f7123a6 bf2f7e12 3fb9f63f bfcf93d4 3e709ec7 bc061f38 3f3f9305 3f3c8eb2 bfff14f5 3fbb596f
out float32 3,4 : 3fa5b018 3eeb1648 bf302272 bdd2d6d0 c054e3fa be103080 3ebe84b0 3f53c08d bf2db583 bf13dd8d 3fa6f201 c03eefcc
case float32/3x4-every-second-number
tol 0
in x1 float32 3,4 : 3d8eec10 3e22c493 bf3045e8 bfc28629 bfefd1b4 bfe199e4 3f1b6a0a 3f51a810 3fcb751c bf22bc74 3e820269 bf49d8ec
arg view str every-second
arg x2 int 3
out float32 2,4 : c03b88a0 c035d3b7 c06c117a c090a18a bfb48ae4 c068af1d c02fbfb3 c072763b
case int8/3x4
tol 0
in x1 int8 3,4 : 127 -128 37 65 -96 90 66 -74 -85 46 82 -32
arg view str whole
in x2 int8 3,4 : 127 -128 13 -2 -27 87 84 80 92 82 -81 -61
out int8 3,4 : 0 0 24 67 -69 3 -18 102 79 -36 -93 29
case int8/3x4-row
tol 0
in x1 int8 3,4 : 127 -128 37 65 -96 90 66 -74 -85 46 82 -32
arg view str whole
in x2 int8 4 : 127 -128 -8 -61
out int8 3,4 : 0 0 45 126 33 -38 74 -13 44 -82 90 29
case int8/3x4-number
tol 0
in x1 int8 3,4 : 127 -128 37 65 -96 90 66 -74 -85 46 82 -32
arg view str whole
arg x2 int 3
out int8 3,4 : 124 125 34 62 -99 87 63 -77 -88 43 79 -35
case int8/3x4-reversed
tol 0
in x1 int8 3,4 : 127 -128 37 65 -96 90 66 -74 -85 46 82 -32
arg view str reversed
in x2 int8 3,4 : 127 -128 13 -2 -27 87 84 80 92 82 -81 -61
out int8 3,4 : 44 -82 69 -30 -69 3 -18 102 35 46 118 126
case int8/3x4-every-second-number
tol 0
in x1 int8 3,4 : 127 -128 37 65 -96 90 66 -74 -85 46 82 -32
arg view str every-second
arg x2 int 3
out int8 2,4 : 124 125 34 62 -88 43 79 -35
case int64/3x4
tol 0
in x1 int64 3,4 : 9223372036854775807 -9223372036854775808 91 8 69 31 77 -26 -67 41 48 90
arg view str whole
in x2 int64 3,4 : 9223372036854775807 -9223372036854775808 -11 40 -16 46 -84 68 39 5 -55 -70
out int64 3,4 : 0 0 102 -32 85 -15 161 -94 -106 36 103 160
case int64/3x4-row
tol 0
in x1 int64 3,4 : 9223372036854775807 -9223372036854775808 91 8 69 31 77 -26 -67 41 48 90
arg view str whole
in x2 int64 4 : 9223372036854775807 -9223372036854775808 93 63
out int64 3,4 : 0 0 -2 -55 -9223372036854775738 -9223372036854775777 -16 -89 9223372036854775742 -9223372036854775767 -45 27
case int64/3x4-number
tol 0
in x1 int64 3,4 : 9223372036854775807 -9223372036854775808 91 8 69 31 77 -26 -67 41 48 90
arg view str whole
arg x2 int 3
out int64 3,4 : 9223372036854775804 9223372036854775805 88 5 66 28 74 -29 -70 38 45 87
case int64/3x4-reversed
tol 0
in x1 int64 3,4 : 9223372036854775807 -9223372036854775808 91 8 69 31 77 -26 -67 41 48 90
arg view str reversed
in x2 int64 3,4 : 9223372036854775807 -9223372036854775808 -11 40 -16 46 -84 68 39 5 -55 -70
out int64 3,4 : 9223372036854775742 -9223372036854775767 59 50 85 -15 161 -94 9223372036854775768 9223372036854775803 146 78
case int64/3x4-every-second-number
tol 0
in x1 int64 3,4 : 9223372036854775807 -9223372036854775808 91 8 69 31 77 -26 -67 41 48 90
arg view str every-second
arg x2 int 3
out int64 2,4 : 9223372036854775804 9223372036854775805 88 5 -70 38 45 87
case uint8/3x4
tol 0
in x1 uint8 3,4 : 255 0 73 35 51 78 53 67 31 80 53 61
arg view str whole
in x2 uint8 3,4 : 255 0 28 9 69 63 93 32 66 11 65 28
out uint8 3,4 : 0 0 45 26 238 15 216 35 221 69 244 33
case uint8/3x4-row
tol 0
in x1 uint8 3,4 : 255 0 73 35 51 78 53 67 31 80 53 61
arg view str whole
in x2 uint8 4 : 255 0 79 5
out uint8 3,4 : 0 0 250 30 52 78 230 62 32 80 230 56
case uint8/3x4-number
tol 0
in x1 uint8 3,4 : 255 0 73 35 51 78 53 67 31 80 53 61
arg view str whole
arg x2 int 3
out uint8 3,4 : 252 253 70 32 48 75 50 64 28 77 50 58
case uint8/3x4-reversed
tol 0
in x1 uint8 3,4 : 255 0 73 35 51 78 53 67 31 80 53 61
arg view str reversed
in x2 uint8 3,4 : 255 0 28 9 69 63 93 32 66 11 65 28
out uint8 3,4 : 32 80 25 52 238 15 216 35 189 245 8 7
case uint8/3x4-every-second-number
tol 0
in x1 uint8 3,4 : 255 0 73 35 51 78 53 67 31 80 53 61
arg view str every-second
arg x2 int 3
out uint8 2,4 : 252 253 70 32 28 77 50 58
case uint64/3x4
tol 0
in x1 uint64 3,4 : 18446744073709551615 0 68 13 3 41 66 69 73 30 78 76
arg view str whole
in x2 uint64 3,4 : 18446744073709551615 0 10 47 77 83 69 2 0 20 99 11
out uint64 3,4 : 0 0 58 18446744073709551582 18446744073709551542 18446744073709551574 18446744073709551613 67 73 10 18446744073709551595 65
case uint64/3x4-row
tol 0
in x1 uint64 3,4 : 18446744073709551615 0 68 13 3 41 66 69 73 30 78 76
arg view str whole
in x2 uint64 4 : 18446744073709551615 0 32 94
out uint64 3,4 : 0 0 36 18446744073709551535 4 41 34 18446744073709551591 74 30 46 18446744073709551598
case uint64/3x4-number
tol 0
in x1 uint64 3,4 : 18446744073709551615 0 68 13 3 41 66 69 73 30 78 76
arg view str whole
arg x2 int 3
out uint64 3,4 : 18446744073709551612 18446744073709551613 65 10 0 38 63 66 70 27 75 73
case uint64/3x4-reversed
tol 0
in x1 uint64 3,4 : 18446744073709551615 0 68 13 3 41 66 69 73 30 78 76
arg view str reversed
in x2 uint64 3,4 : 18446744073709551615 0 10 47 77 83 69 2 0 20 99 11
out uint64 3,4 : 74 30 68 29 18446744073709551542 18446744073709551574 18446744073709551613 67 18446744073709551615 18446744073709551596 18446744073709551585 2
case uint64/3x4-every-second-number
tol 0
in x1 uint64 3,4 : 18446744073709551615 0 68 13 3 41 66 69 73 30 78 76
arg view str every-second
arg x2 int 3
out uint64 2,4 : 18446744073709551612 18446744073709551613 65 10 70 27 75 73
case float32/scalar/a#0/number
tol 0
in x float32 - : 3fe9b3d1
arg index str a
in a bool - : 1
arg x2 int 1
out float32 - : 3f5367a2
case float32/scalar/a#0/each
tol 0
in x float32 - : 3fe9b3d1
arg index str a
in a bool - : 1
in x2 float32 1 : 3f4097d2
out float32 - : 3f8967e8
case float32/scalar/a#1/number
tol 0
in x float32 - : 3fe9b3d1
arg index str a
in a bool - : 0
arg x2 int 1
out float32 - : 3fe9b3d1
case float32/scalar/a#1/each
tol 0
in x float32 - : 3fe9b3d1
arg index str a
in a bool - : 0
in x2 float32 0 :
out float32 - : 3fe9b3d1
case float32/7/a#0/number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a bool 7 : 1 1 1 1 1 1 0
arg x2 int 1
out float32 7 : c01bfcaa 3f7cc524 be395754 bf47be0b 3dda0720 bfd8694a bfda8508
case float32/7/a#0/each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a bool 7 : 1 1 1 1 1 1 0
in x2 float32 6 : 3f4097d2 bf1e15ef 3fb23f6f bec05989 bff46dac 3ece87cd
out float32 7 : c00c229e 4026b6c5 bf12d4b3 3f186eb9 4041070f bf8c0b3e bfda8508
case float32/7/a#1/number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a bool 7 : 0 0 0 0 0 0 0
arg x2 int 1
out float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
case float32/7/a#1/each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a bool 7 : 0 0 0 0 0 0 0
in x2 float32 0 :
out float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
case float32/7/a#2/number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a bool 7 : 1 1 1 1 1 1 1
arg x2 int 1
out float32 7 : c01bfcaa 3f7cc524 be395754 bf47be0b 3dda0720 bfd8694a c02d4284
case float32/7/a#2/each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a bool 7 : 1 1 1 1 1 1 1
in x2 float32 7 : 3f6fbcab bfef7540 bdafbd43 bfb0a3f1 bd8ada80 bf271bd3 bff7fc48
out float32 7 : c017ebd4 4076ebe9 3f67a1d3 3fccc4eb 3f964e1a bd1b6c20 3e6bba00
case float32/7/a#3/number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a int64 4 : 2 0 0 -1
arg x2 int 1
out float32 7 : c01bfcaa 3ffe6292 be395754 3e6107d3 3f8da072 bf30d295 c02d4284
case float32/7/a#3/each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a int64 4 : 2 0 0 -1
in x2 float32 4 : 3fa9d3d5 beee6b0f 3f1bc757 be863e9d
out float32 7 : c002ee7f 3ffe6292 bf01fd7f 3e6107d3 3f8da072 bf30d295 bfb8f561
case float32/7/a#4/number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a int64 2,2 : 0 1 6 -7
arg x2 int 1
out float32 7 : c01bfcaa 3f7cc524 3f51aa2b 3e6107d3 3f8da072 bf30d295 c02d4284
case float32/7/a#4/each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a int64 2,2 : 0 1 6 -7
in x2 float32 2,2 : bff44e4f 3f923b4c 3fef503e bfb0a069
out float32 7 : bd6b1d40 3f584e8c 3f51aa2b 3e6107d3 3f8da072 bf30d295 c064eaa3
case float32/7/a#5/number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a uint8 2 : 6 1
arg x2 int 1
out float32 7 : bfb7f953 3f7cc524 3f51aa2b 3e6107d3 3f8da072 bf30d295 c02d4284
case float32/7/a#5/each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a uint8 2 : 6 1
in x2 float32 2 : bf812349 bef38032
out float32 7 : bfb7f953 401da14f 3f51aa2b 3e6107d3 3f8da072 bf30d295 bf32c37e
case float32/7/a#6/number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a int64 0 :
arg x2 int 1
out float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
case float32/7/a#6/each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a
in a int64 0 :
in x2 float32 0 :
out float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
case float32/7/new,a#7/number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str new,a
in a int64 2 : 3 1
arg x2 int 1
out float32 7 : bfb7f953 3f7cc524 3f51aa2b bf47be0b 3f8da072 bf30d295 bfda8508
case float32/7/new,a#7/each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str new,a
in a int64 2 : 3 1
in x2 float32 1,2 : bec83570 bfcb0b12
out float32 7 : bfb7f953 4064b6d2 3f51aa2b 3f1c5cad 3f8da072 bf30d295 bfda8508
case float32/7/a,new#8/number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a,new
in a bool 7 : 1 1 0 1 1 0 1
arg x2 int 1
out float32 7 : c01bfcaa 3f7cc524 3f51aa2b bf47be0b 3dda0720 bf30d295 c02d4284
case float32/7/a,new#8/each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str a,new
in a bool 7 : 1 1 0 1 1 0 1
in x2 float32 5,1 : 3fa012e1 3ccd0cdc bf877bf3 bee44aa2 bf6fbda5
out float32 7 : c02c061a 3ffb2e5f 3f51aa2b 3fa39ced 3fc6b31a bf30d295 bf454c6b
case float32/7/rest,a#9/number
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str rest,a
in a int64 2 : 5 5
arg x2 int 1
out float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bfd8694a bfda8508
case float32/7/rest,a#9/each
tol 0
in x float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 bf30d295 bfda8508
arg index str rest,a
in a int64 2 : 5 5
in x2 float32 2 : 3f3c5517 bf49666e
out float32 7 : bfb7f953 3ffe6292 3f51aa2b 3e6107d3 3f8da072 3dc49ec8 bfda8508
case float32/3x4/a#0/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a bool 3,4 : 1 0 1 0 0 1 1 1 1 1 1 0
arg x2 int 1
out float32 3,4 : be6a4eb4 3febcd8a c03dfa66 3fa7246b bfd79ea6 3ec2dedc bfc52baa c013da0b 3f4edbac c0079ec2 c00e6e92 3ffb6c62
case float32/3x4/a#0/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a bool 3,4 : 1 0 1 0 0 1 1 1 1 1 1 0
in x2 float32 8 : 3f4097d2 bf1e15ef 3fb23f6f bec05989 bff46dac 3ece87cd 3fe67863 bef9bf85
out float32 3,4 : 3c9a9020 3febcd8a bface9d4 3fa7246b bfd79ea6 bc43dc00 be28aa42 3f19732c 3fb3cbe3 c03adaf4 bf3cda86 3ffb6c62
case float32/3x4/a#1/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a bool 3 : 1 1 1
arg x2 int 1
out float32 3,4 : be6a4eb4 3f579b14 c03dfa66 3e9c91ac c02bcf53 3ec2dedc bfc52baa c013da0b 3f4edbac c0079ec2 c00e6e92 3f76d8c4
case float32/3x4/a#1/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a bool 3 : 1 1 1
in x2 float32 3,4 : bfe2ff29 bfde40fa 3fa997aa 3f9f3bc6 3eb0e625 bfb61eae 3e2fe644 3fc17880 bf034b13 be2f7cb0 3e9c28b1 3fb13036
out float32 3,4 : 4022daa9 40650742 c052c63a 3d7d14a0 c001ec18 40336b32 bf3650e6 c034964b 401489b0 bf729bdc bfc3e750 3f147858
case float32/3x4/_,a#2/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a bool 4 : 1 0 1 1
arg x2 int 1
out float32 3,4 : be6a4eb4 3febcd8a c03dfa66 3e9c91ac c02bcf53 3fb0b7b7 bfc52baa c013da0b 3f4edbac bf8f3d84 c00e6e92 3f76d8c4
case float32/3x4/_,a#2/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a bool 4 : 1 0 1 1
in x2 float32 3,3 : 3f6fbcab bfef7540 bdafbd43 bfb0a3f1 bd8ada80 bf271bd3 bff7fc48 bc2b90f9 bed6ae00
out float32 3,4 : be294160 3febcd8a bdc7f8b0 3fb2203f be9bead4 3fb0b7b7 bef1f80a bf284c59 406fb50f bf8f3d84 bf9b8602 40188bf1
case float32/3x4/1,a#3/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str 1,a
in a bool 4 : 1 0 1 1
arg x2 int 1
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b c02bcf53 3fb0b7b7 bfc52baa c013da0b 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/1,a#3/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str 1,a
in a bool 4 : 1 0 1 1
in x2 float32 3 : 3fa9d3d5 beee6b0f 3f1bc757
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b c040b93e 3fb0b7b7 bd990e6c bff597c2 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/a,^1#4/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,^1
in a bool 3 : 1 1 1
arg x2 int 1
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3e9c91ac bfd79ea6 3fb0b7b7 bf0a5755 c013da0b 3fe76dd6 bf8f3d84 bf9cdd24 3f76d8c4
case float32/3x4/a,^1#4/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,^1
in a bool 3 : 1 1 1
in x2 float32 3 : bff44e4f 3f923b4c 3fef503e
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 404db95d bfd79ea6 3fb0b7b7 bf0a5755 c01cf7b1 3fe76dd6 bf8f3d84 bf9cdd24 3dc1c240
case float32/3x4/0..1,a#5/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str 0..1,a
in a bool 4 : 1 0 1 1
arg x2 int 1
out float32 3,4 : be6a4eb4 3febcd8a c03dfa66 3e9c91ac c02bcf53 3fb0b7b7 bfc52baa c013da0b 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/0..1,a#5/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str 0..1,a
in a bool 4 : 1 0 1 1
in x2 float32 2,3 : bf812349 bef38032 3fc494f5 3ec43c55 3fb2977e 3b19d823
out float32 3,4 : 3fe3d972 3febcd8a bfbf14be be6b8450 c00456de 3fb0b7b7 bff7c328 bfa80102 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/a,_|2#6/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,_|2
in a bool 3 : 1 1 1
arg x2 int 1
out float32 3,4 : be6a4eb4 3febcd8a c03dfa66 3fa7246b c02bcf53 3fb0b7b7 bfc52baa bfa7b416 3f4edbac bf8f3d84 c00e6e92 3ffb6c62
case float32/3x4/a,_|2#6/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,_|2
in a bool 3 : 1 1 1
in x2 float32 3,2 : 3fd4471d 3fb8e508 bfec838a 3f5b1adf 3fe85190 bf53ad8d
out float32 3,4 : bf6321e7 3febcd8a c05a6cea 3fa7246b 3e272720 3fb0b7b7 bfb2b91a bfa7b416 bbe3ba00 bf8f3d84 becc1976 3ffb6c62
case float32/3x4/a#7/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a bool 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
arg x2 int 1
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/a#7/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a bool 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
in x2 float32 0 :
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/a#8/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a int64 2 : 2 0
arg x2 int 1
out float32 3,4 : be6a4eb4 3f579b14 c03dfa66 3e9c91ac bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3f4edbac c0079ec2 c00e6e92 3f76d8c4
case float32/3x4/a#8/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a int64 2 : 2 0
in x2 float32 2,4 : 3fa012e1 3ccd0cdc bf877bf3 bee44aa2 bf6fbda5 bfee9136 3e46bc50 3d017c70
out float32 3,4 : 3fda94fc 406d2f60 c00a662a 3fa31888 bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3f0eb5ea bf9271b7 be2b0988 401a3f85
case float32/3x4/a#9/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a int64 4 : -1 0 2 2
arg x2 int 1
out float32 3,4 : be6a4eb4 3f579b14 c03dfa66 3e9c91ac bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3f4edbac c0079ec2 c00e6e92 3f76d8c4
case float32/3x4/a#9/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a
in a int64 4 : -1 0 2 2
in x2 float32 4,4 : 3f3c5517 bf49666e bf7963fc 3fd84bd6 bffe3d35 bfbdacfa 3feb6988 bf9d039b 3f975b46 bf9ac625 bf4a67d0 3fc20b45 3f995c52 3df57ee4 3cdee188 3fe82f30
out float32 3,4 : 403079af 4054bd42 c073af2a 40221403 bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3f1c2308 bf9e9572 bfa058aa 3e19e990
case float32/3x4/_,a#10/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a int64 3 : 3 -4 1
arg x2 int 1
out float32 3,4 : be6a4eb4 3f579b14 bffbf4cb 3e9c91ac c02bcf53 3ec2dedc bf0a5755 c013da0b 3f4edbac c0079ec2 bf9cdd24 3f76d8c4
case float32/3x4/_,a#10/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a int64 3 : 3 -4 1
in x2 float32 3,3 : bf9bfc2b 3f30c391 3f552e41 3fa08346 bfd7fcaf bf66fc7b 3f9cdfc3 3f132c53 3f1763b8
out float32 3,4 : 3da54610 3f81366a bffbf4cb 4021904b 3b3c1200 40121afa bf0a5755 c0241bae 3f9dd7ac bfdaef60 bf9cdd24 3f3d193e
case float32/3x4/_|-1,a#11/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _|-1,a
in a int64 2 : 0 3
arg x2 int 1
out float32 3,4 : be6a4eb4 3febcd8a bffbf4cb 3e9c91ac c02bcf53 3fb0b7b7 bf0a5755 c013da0b 3f4edbac bf8f3d84 bf9cdd24 3f76d8c4
case float32/3x4/_|-1,a#11/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _|-1,a
in a int64 2 : 0 3
in x2 float32 3,2 : 3e3cbc81 3f211958 3fb6fac2 3f783d14 bfc289cf bf8d7178
out float32 3,4 : 40129ffc 3febcd8a bffbf4cb 401a4af2 c0474cb4 3fb0b7b7 bf0a5755 c011e950 3fcfd646 bf8f3d84 bf9cdd24 3faadfb6
case float32/3x4/1,a#12/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str 1,a
in a int64 3 : 3 3 0
arg x2 int 1
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b c02bcf53 3fb0b7b7 bf0a5755 c013da0b 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/1,a#12/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str 1,a
in a int64 3 : 3 3 0
in x2 float32 3 : bfff123b 3f4970aa bff235d1
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b 3e54b958 3fb0b7b7 bf0a5755 c0063636 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/a,2#13/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,2
in a int64 2 : 2 -1
arg x2 int 1
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 c00e6e92 3ffb6c62
case float32/3x4/a,2#13/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,2
in a int64 2 : 2 -1
in x2 float32 2 : 3f0a64d8 3f6d0daa
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 c009b1fc 3ffb6c62
case float32/3x4/a,1..2#14/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,1..2
in a int64 2 : 1 0
arg x2 int 1
out float32 3,4 : 3f456c53 3f579b14 c03dfa66 3fa7246b bfd79ea6 3ec2dedc bfc52baa bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/a,1..2#14/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,1..2
in a int64 2 : 1 0
in x2 float32 2,2 : 3e58d2e5 3f26de5b bf6299e9 bf0859d9
out float32 3,4 : 3f456c53 402e8d3f bfb7c7de 3fa7246b bfd79ea6 3f959d5a bf989ad8 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
case float32/3x4/_,a#15/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a int64 2,2 : 0 1 2 3
arg x2 int 1
out float32 3,4 : be6a4eb4 3f579b14 c03dfa66 3e9c91ac c02bcf53 3ec2dedc bfc52baa c013da0b 3f4edbac c0079ec2 c00e6e92 3f76d8c4
case float32/3x4/_,a#15/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str _,a
in a int64 2,2 : 0 1 2 3
in x2 float32 3,2,2 : 3e934aea 3fc9e218 3fe70ec9 3e9daef4 3e36d373 3e93753c 3ed88737 bfff240e 3faefc27 3fda4d1d 3f2a49b1 bf9178e4
out float32 3,4 : 3ef78dbc 3e87adc8 c07181ca 3f7f715c bfee7914 3f8bda68 bf769af0 3f2edff0 3ee1c6bc c034c550 bff201fc 404672a3
case float32/3x4/a,b#16/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b
in a int64 3 : 0 2 1
in b int64 3 : 1 -1 0
arg x2 int 1
out float32 3,4 : 3f456c53 3f579b14 bffbf4cb 3fa7246b c02bcf53 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3f76d8c4
case float32/3x4/a,b#16/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b
in a int64 3 : 0 2 1
in b int64 3 : 1 -1 0
in x2 float32 3 : bfb606bf bfb6aa18 3f574289
out float32 3,4 : 3f456c53 4050ea24 bffbf4cb 3fa7246b c0219ff5 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 40590b3d
case float32/3x4/a,b#17/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b
in a int64 2,1 : 0 -1
in b int64 2 : 1 3
arg x2 int 1
out float32 3,4 : 3f456c53 3f579b14 bffbf4cb 3e9c91ac bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 c0079ec2 bf9cdd24 3f76d8c4
case float32/3x4/a,b#17/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b
in a int64 2,1 : 0 -1
in b int64 2 : 1 3
in x2 float32 2,2 : bf8dd32a bf89ca4e 3fa2e5c1 3f30ad41
out float32 3,4 : 3f456c53 403cd05a bffbf4cb 4018775c bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 c01911a2 bf9cdd24 3fa315c2
case float32/3x4/a,b#18/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b
in a int64 1 : 2
in b int64 4 : 0 1 2 3
arg x2 int 1
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3f4edbac c0079ec2 c00e6e92 3f76d8c4
case float32/3x4/a,b#18/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b
in a int64 1 : 2
in b int64 4 : 0 1 2 3
in x2 float32 4 : bf453315 3e32b0be bfe1c993 3fa70ad3
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 402503b0 bfa5939c 3f09d8de 3f28c31e
case float32/3x4/b,a#19/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str b,a
in a int64 2 : 0 1
in b int64 2 : 2 2
arg x2 int 1
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3f4edbac c0079ec2 bf9cdd24 3ffb6c62
case float32/3x4/b,a#19/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str b,a
in a int64 2 : 0 1
in b int64 2 : 2 2
in x2 float32 2 : bfe16749 bfe20feb
out float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 40646a90 3f25a4ce bf9cdd24 3ffb6c62
case float32/3x4/a,b,new#20/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b,new
in a int64 2 : 0 2
in b int64 2 : 1 3
arg x2 int 1
out float32 3,4 : 3f456c53 3f579b14 bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3f76d8c4
case float32/3x4/a,b,new#20/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,b,new
in a int64 2 : 0 2
in b int64 2 : 1 3
in x2 float32 2,1 : be342f7d bfd80ebf
out float32 3,4 : 3f456c53 400129bd bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 4069bd90
case float32/3x4/rest,a#21/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str rest,a
in a int64 2 : 1 2
arg x2 int 1
out float32 3,4 : 3f456c53 3f579b14 c03dfa66 3fa7246b bfd79ea6 3ec2dedc bfc52baa bfa7b416 3fe76dd6 c0079ec2 c00e6e92 3ffb6c62
case float32/3x4/rest,a#21/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str rest,a
in a int64 2 : 1 2
in x2 float32 3,2 : 3f5e1738 bfd99008 be650a5a bf2c850b bf97424b bde3447c
out float32 3,4 : 3f456c53 3f7983dc be89930c 3fa7246b bfd79ea6 3fcd5902 3e08b6d8 bfa7b416 3fe76dd6 3d804c70 bf8ea8dc 3ffb6c62
case float32/3x4/a,rest#22/number
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,rest
in a bool 3 : 1 1 1
arg x2 int 1
out float32 3,4 : be6a4eb4 3f579b14 c03dfa66 3e9c91ac c02bcf53 3ec2dedc bfc52baa c013da0b 3f4edbac c0079ec2 c00e6e92 3f76d8c4
case float32/3x4/a,rest#22/each
tol 0
in x float32 3,4 : 3f456c53 3febcd8a bffbf4cb 3fa7246b bfd79ea6 3fb0b7b7 bf0a5755 bfa7b416 3fe76dd6 bf8f3d84 bf9cdd24 3ffb6c62
arg index str a,rest
in a bool 3 : 1 1 1
in x2 float32 3,4 : bfbdf52e bf3e8126 bf3cb58e bfe9c882 bfbb7794 3d01858f bf05c41c 3efcb994 3ecbd189 3f60a94a bf66bd84 3f96015e
out float32 3,4 : 401055ac 4025870e bf9d9a04 40487676 be613890 3facab8b bc926720 bfe6e27b 3fb47974 bfff9229 bea5f988 3f4ad608
case float32/2x3x4/a#0/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a
in a bool 2,3,4 : 1 1 0 1 1 0 0 0 0 0 1 1 1 0 0 1 1 1 1 0 0 0 0 1
arg x2 int 1
out float32 2,3,4 : 3ed201d4 c03a5b56 3f5c9e11 bfabaee0 c03e20d1 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bf80bb4d 3e051b28 bfa46b7f 3f93f523 bf91df52 c033104a bcc39dc0 3eadcc28 be665fd8 bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3df21050
case float32/2x3x4/a#0/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a
in a bool 2,3,4 : 1 1 0 1 1 0 0 0 0 0 1 1 1 0 0 1 1 1 1 0 0 0 0 1
in x2 float32 12 : 3f4097d2 bf1e15ef 3fb23f6f bec05989 bff46dac 3ece87cd 3fe67863 bef9bf85 3fba8ec2 bf958858 3fdd080e 3ffe0074
out float32 2,3,4 : 3f286918 bfa5abb4 3f5c9e11 bfddee4e bfcc2b40 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 3ff3b25f 3f3a02e4 c00571f1 3f93f523 bf91df52 bfa7b0b3 bef674e4 40207db1 bf73a812 bfcf7610 3f33e1df 3f33f6d1 3fa97e50 bf5dbede
case float32/2x3x4/a#1/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a
in a bool 2,3 : 1 0 0 1 0 0
arg x2 int 1
out float32 2,3,4 : 3ed201d4 c03a5b56 be0d87bc bfabaee0 bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 bfa46b7f 3e1fa918 c008efa9 c033104a 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/a#1/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a
in a bool 2,3 : 1 0 0 1 0 0
in x2 float32 2,4 : bfe2ff29 bfde40fa 3fa997aa 3f9f3bc6 3eb0e625 bfb61eae 3e2fe644 3fc17880
out float32 2,3,4 : 404bbfcf be33ad90 beed2286 bfcaeaa6 bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 bf214a10 402509e8 bfa7dc1a c053cc8a 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/_,a#2/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
arg x2 int 1
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 bfabaee0 c03e20d1 bf0b18af c032add0 bf6367fe 3ed2e570 bfda2504 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 c033104a bcc39dc0 3fab730a be665fd8 bfcf7610 be983c42 be98125e 3fa97e50 3f8f2105
case float32/2x3x4/_,a#2/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
in x2 float32 2,5 : 3f6fbcab bfef7540 bdafbd43 bfb0a3f1 bd8ada80 bf271bd3 bff7fc48 bc2b90f9 bed6ae00 3be07e01
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 bfa38d35 bdccc620 bf0b18af bfda5fcc bf6367fe 4032aea6 bf22eeb9 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bf9292aa 403a76e8 3fab730a 3f49164e bfcf7610 3f8f9c70 3f3235d5 3fa97e50 3f8f2105
case float32/2x3x4/1,a#3/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 1,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
arg x2 int 1
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 c033104a bcc39dc0 3fab730a be665fd8 bfcf7610 be983c42 be98125e 3fa97e50 3f8f2105
case float32/2x3x4/1,a#3/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 1,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
in x2 float32 5 : 3fa9d3d5 beee6b0f 3f1bc757 be863e9d bfe79abc
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 c047fa34 3fb88c4d 3fab730a 3e2a82cc bfcf7610 3f77012e 4020cb12 3fa97e50 3f8f2105
case float32/2x3x4/a,0#4/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a,0
in a bool 2,3 : 1 0 0 1 0 0
arg x2 int 1
out float32 2,3,4 : 3ed201d4 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 bfa46b7f 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/a,0#4/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a,0
in a bool 2,3 : 1 0 0 1 0 0
in x2 float32 2 : bff44e4f 3f923b4c
out float32 2,3,4 : 40546762 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 bfb6a6cb 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/_,a#5/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a bool 3 : 0 1 0
arg x2 int 1
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e c03e20d1 bfc58c58 c032add0 bff1b3ff 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 bcc39dc0 3eadcc28 be665fd8 c027bb08 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/_,a#5/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a bool 3 : 0 1 0
in x2 float32 2,1,4 : bf812349 bef38032 3fc494f5 3ec43c55 3fb2977e 3b19d823 be99bdde 3eaf56f1
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bf763cb2 bd8ac4b0 c054f84a bfa2c314 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 bed697d4 3fab261e 3f89a37c bffb4bcc 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/_,a,1..2#6/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,1..2
in a bool 3 : 0 1 0
arg x2 int 1
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bfc58c58 c032add0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3eadcc28 be665fd8 bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/_,a,1..2#6/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,1..2
in a bool 3 : 0 1 0
in x2 float32 2,1,2 : 3fd4471d 3fb8e508 bfec838a 3f5b1adf
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 c00ce9ba c04f2054 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 404bfb4a bda596a8 bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/rest,a#7/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,a
in a bool 4 : 0 1 0 0
arg x2 int 1
out float32 2,3,4 : 3fb48075 c03a5b56 3f5c9e11 beaebb7e bffc41a2 bfc58c58 bfe55ba0 bf6367fe 3fb4b95c bfda2504 bbbb4cc4 3f90a365 be91adfc 3e1fa918 bf91df52 bfe62094 3f79e312 3eadcc28 3f46680a bfcf7610 3f33e1df be98125e 3fa97e50 3f8f2105
case float32/2x3x4/rest,a#7/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,a
in a bool 4 : 0 1 0 0
in x2 float32 2,3,1 : bec83570 bfcb0b12 bfcbaa2c bfeee34b 3f53cc95 bf4d2a2e
out float32 2,3,4 : 3fb48075 bfc2a950 3f5c9e11 beaebb7e bffc41a2 3f857eba bfe55ba0 bf6367fe 3fb4b95c 3f630a4f bbbb4cc4 3f90a365 be91adfc 40416c37 bf91df52 bfe62094 3f79e312 3f03197f 3f46680a bfcf7610 3f33e1df 3fc09080 3fa97e50 3f8f2105
case float32/2x3x4/a#8/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a
in a int64 3 : 1 0 1
arg x2 int 1
out float32 2,3,4 : 3ed201d4 c03a5b56 be0d87bc bfabaee0 c03e20d1 bfc58c58 c032add0 bff1b3ff 3ed2e570 bfda2504 bf80bb4d 3e051b28 bfa46b7f 3e1fa918 c008efa9 c033104a bcc39dc0 3eadcc28 be665fd8 c027bb08 be983c42 be98125e 3ea5f940 3df21050
case float32/2x3x4/a#8/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a
in a int64 3 : 1 0 1
in x2 float32 3,3,4 : 3fa012e1 3ccd0cdc bf877bf3 bee44aa2 bf6fbda5 bfee9136 3e46bc50 3d017c70 bee457eb bf938a0c beece8fa bdf9b90c bff3ab53 3fe34df7 bfac6572 bf565772 3eef06db bfe91061 3fcdbfa1 bf7a9bf7 beb9632e be163924 3fc32951 3fe512e1 bfffb5e5 bffded35 3e9c73e5 bff44a1d 3fcd1209 3ebfa3f0 3e3d1b26 3eefc072 bfa920fd bfa3894d 3f0ce376 3fe6e193
out float32 2,3,4 : 405415e4 c06c0252 400d5a3d 3efdf366 c01c01ac 3fa3840a c0598da0 3db99fc8 3fe31228 bf0ebbc0 bfc3e49e bf28def8 3fdb4a66 4048f12c bfb8fc4b 3de29890 bf204100 3f77141c 3f172140 c005b316 400188f6 3ffd84b6 3f46192a bf2f811c
case float32/2x3x4/_,a#9/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a int64 2 : 2 -3
arg x2 int 1
out float32 2,3,4 : 3ed201d4 c03a5b56 be0d87bc bfabaee0 bffc41a2 bf0b18af bfe55ba0 bf6367fe 3ed2e570 bfda2504 bf80bb4d 3e051b28 bfa46b7f 3e1fa918 c008efa9 c033104a 3f79e312 3fab730a 3f46680a bfcf7610 be983c42 be98125e 3ea5f940 3df21050
case float32/2x3x4/_,a#9/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a
in a int64 2 : 2 -3
in x2 float32 2,2,4 : 3f3c5517 bf49666e bf7963fc 3fd84bd6 bffe3d35 bfbdacfa 3feb6988 bf9d039b 3f975b46 bf9ac625 bf4a67d0 3fc20b45 3f995c52 3df57ee4 3cdee188 3fe82f30
out float32 2,3,4 : 40595ed5 bedc26c8 bf7a34ff 3f62a977 bffc41a2 bf0b18af bfe55ba0 bf6367fe 3f2d1da1 3da8e328 3f77ed62 bf0f50e2 bfbdc7d1 3f849d35 bf955ad8 c06727e2 3f79e312 3fab730a 3f46680a bfcf7610 bef5a95a 3ff4c18e 4007591c becba900
case float32/2x3x4/rest,a#10/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,a
in a int64 2 : 3 0
arg x2 int 1
out float32 2,3,4 : 3ed201d4 bff4b6ac 3f5c9e11 bfabaee0 c03e20d1 bf0b18af bfe55ba0 bff1b3ff 3ed2e570 bf344a09 bbbb4cc4 3e051b28 bfa46b7f 3f93f523 bf91df52 c033104a bcc39dc0 3fab730a 3f46680a c027bb08 be983c42 3f33f6d1 3fa97e50 3df21050
case float32/2x3x4/rest,a#10/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,a
in a int64 2 : 3 0
in x2 float32 2,3,2 : bf9bfc2b 3f30c391 3f552e41 3fa08346 bfd7fcaf bf66fc7b 3f9cdfc3 3f132c53 3f1763b8 bfd6928e 3fed8a9d 3f254999
out float32 2,3,4 : 3f383d59 bff4b6ac 3f5c9e11 3f609a97 c04e6274 bf0b18af bfe55ba0 bfdc4b20 40141bcd bf344a09 bbbb4cc4 4034500a bf5c0351 3f93f523 bf91df52 c041802c 4029c20c 3fab730a 3f46680a c00d93f6 3d698460 3f33f6d1 3fa97e50 bf3cd330
case float32/2x3x4/a,b#11/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a,b
in a int64 2 : 0 1
in b int64 2 : 2 -1
arg x2 int 1
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3ed2e570 bfda2504 bf80bb4d 3e051b28 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 be983c42 be98125e 3ea5f940 3df21050
case float32/2x3x4/a,b#11/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a,b
in a int64 2 : 0 1
in b int64 2 : 2 -1
in x2 float32 2,4 : 3e3cbc81 3f211958 3fb6fac2 3f783d14 bfc289cf bf8d7178 3f0b9b94 bf8034bf
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3f9d21cc bfaab1b0 bfb7b60f 3e2426d8 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 400e3d5f 3fe76ce0 3f47610c 4007aae2
case float32/2x3x4/_,a,b#12/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,b
in a int64 3 : 0 2 2
in b int64 3 : 3 -2 0
arg x2 int 1
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 bfabaee0 bffc41a2 bf0b18af bfe55ba0 bf6367fe 3ed2e570 bf344a09 bf80bb4d 3f90a365 be91adfc 3f93f523 bf91df52 c033104a 3f79e312 3fab730a 3f46680a bfcf7610 be983c42 3f33f6d1 3ea5f940 3f8f2105
case float32/2x3x4/_,a,b#12/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,b
in a int64 3 : 0 2 2
in b int64 3 : 3 -2 0
in x2 float32 2,3 : bfff123b 3f4970aa bff235d1 3f1f56f0 bfab6f33 bf8d5cb6
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 3fd3635c bffc41a2 bf0b18af bfe55ba0 bf6367fe 40537796 bf344a09 bf4ae744 3f90a365 be91adfc 3f93f523 bf91df52 c01ae606 3f79e312 3fab730a 3f46680a bfcf7610 3fe74da6 3f33f6d1 402a76c2 3f8f2105
case float32/2x3x4/1,a,b#13/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 1,a,b
in a int64 2 : 0 2
in b int64 2 : 3 3
arg x2 int 1
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 c033104a 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3df21050
case float32/2x3x4/1,a,b#13/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 1,a,b
in a int64 2 : 0 2
in b int64 2 : 3 3
in x2 float32 2 : 3f0a64d8 3f6d0daa
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 c015a980 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3e44d180
case float32/2x3x4/_,a,^1#14/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,^1
in a int64 2 : 2 0
arg x2 int 1
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 bfabaee0 bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3e051b28 be91adfc 3f93f523 bf91df52 c033104a 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3df21050
case float32/2x3x4/_,a,^1#14/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,a,^1
in a int64 2 : 2 0
in x2 float32 2,2 : 3e58d2e5 3f26de5b bf6299e9 bf0859d9
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 bf7e3c1a bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f6b1211 be91adfc 3f93f523 bf91df52 bfa1f3a8 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 400036fd
case float32/2x3x4/0..0,a,b#15/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 0..0,a,b
in a int64 2 : 1 1
in b int64 2,1 : 0 3
arg x2 int 1
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e c03e20d1 bf0b18af bfe55ba0 bff1b3ff 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/0..0,a,b#15/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 0..0,a,b
in a int64 2 : 1 1
in b int64 2,1 : 0 3
in x2 float32 1,2,2 : 3e934aea 3fc9e218 3fe70ec9 3e9daef4
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e c06311dd bf0b18af bfe55ba0 bf991fbc 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/a,b,_|-1#16/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a,b,_|-1
in a int64 2 : 1 0
in b int64 2 : 0 2
arg x2 int 1
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3ed2e570 bfda2504 bf80bb4d 3e051b28 bfa46b7f 3e1fa918 c008efa9 c033104a 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/a,b,_|-1#16/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str a,b,_|-1
in a int64 2 : 1 0
in b int64 2 : 0 2
in x2 float32 2,4 : bfb606bf bfb6aa18 3f574289 3e22a8bf 3f381819 3feb4f31 bf4a6f2c bf8e6156
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 40218d59 3db12918 bfec0a7e 3ed25d62 bee3025c 3ea14f7a 3e932b18 bec06754 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/rest,1,a#17/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,1,a
in a int64 2 : 0 3
arg x2 int 1
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e c03e20d1 bf0b18af bfe55ba0 bff1b3ff 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 bcc39dc0 3fab730a 3f46680a c027bb08 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/rest,1,a#17/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,1,a
in a int64 2 : 0 3
in x2 float32 2,2 : bf8dd32a bf89ca4e 3fa2e5c1 3f30ad41
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bf5cdcf0 bf0b18af bfe55ba0 3e40b278 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 be97d0e0 3fab730a 3f46680a c013e658 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/rest#18/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest
arg x2 int 1
out float32 2,3,4 : 3ed201d4 c03a5b56 be0d87bc bfabaee0 c03e20d1 bfc58c58 c032add0 bff1b3ff 3ed2e570 bfda2504 bf80bb4d 3e051b28 bfa46b7f 3e1fa918 c008efa9 c033104a bcc39dc0 3eadcc28 be665fd8 c027bb08 be983c42 be98125e 3ea5f940 3df21050
case float32/2x3x4/rest#18/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest
in x2 float32 2,3,4 : bf453315 3e32b0be bfe1c993 3fa70ad3 bfaf750a 3f4195ae bf4a4bed 3ff139c1 3f0f699a 3f98d8ca 3df283fd 3e92da8f bfecb0bf 3f40f3ff bf933ca4 3f5bc9bb bed5c408 3f4a0610 becc03cc bf098af9 3ea9bd8c bfe67243 bfb8c399 bf801845
out float32 2,3,4 : 400b8d00 c0058662 40280c4e bfd2b9b2 bf199930 bfa6572e bf8035aa c03176e0 3f5a091e bff2fdce bdfe38c9 3f57d982 3fc84540 3ecdec8e 3c2ea900 c02a02b9 3fb2628b 3f0ce004 3f9634f8 bf8ab094 3ebe0632 402036d6 403120f4 40079ca5
case float32/2x3x4/rest,0#19/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,0
arg x2 int 1
out float32 2,3,4 : 3ed201d4 bff4b6ac 3f5c9e11 beaebb7e c03e20d1 bf0b18af bfe55ba0 bf6367fe 3ed2e570 bf344a09 bbbb4cc4 3f90a365 bfa46b7f 3f93f523 bf91df52 bfe62094 bcc39dc0 3fab730a 3f46680a bfcf7610 be983c42 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/rest,0#19/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,0
in x2 float32 2,3 : bfe16749 bfe20feb be9d485d bf1166d8 bfedd9f6 bf9c9dc0
out float32 2,3,4 : 404af3df bff4b6ac 3f5c9e11 beaebb7e be518db8 bf0b18af bfe55ba0 bf6367fe 3fdc0b73 bf344a09 bbbb4cc4 3f90a365 3e911fb4 3f93f523 bf91df52 bfe62094 403565c0 3fab730a 3f46680a bfcf7610 3ff68eb0 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/0,rest,^1#20/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 0,rest,^1
arg x2 int 1
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 bfabaee0 bffc41a2 bf0b18af bfe55ba0 bff1b3ff 3fb4b95c bf344a09 bbbb4cc4 3e051b28 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/0,rest,^1#20/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 0,rest,^1
in x2 float32 3 : be342f7d bfd80ebf 3f2f89ea
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 be29477f bffc41a2 bf0b18af bfe55ba0 3f4cb580 3fb4b95c bf344a09 bbbb4cc4 3ee379c0 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/rest,new#21/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,new
arg x2 int 1
out float32 2,3,4 : 3ed201d4 c03a5b56 be0d87bc bfabaee0 c03e20d1 bfc58c58 c032add0 bff1b3ff 3ed2e570 bfda2504 bf80bb4d 3e051b28 bfa46b7f 3e1fa918 c008efa9 c033104a bcc39dc0 3eadcc28 be665fd8 c027bb08 be983c42 be98125e 3ea5f940 3df21050
case float32/2x3x4/rest,new#21/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str rest,new
in x2 float32 2,3,4,1 : 3f5e1738 bfd99008 be650a5a bf2c850b bf97424b bde3447c 3f36b703 bfdd881f 3fb0853c bfb01396 bfdc7104 3fdb7e22 bfda6bf1 3f33d6f3 3fb9a09a 3fba477b 3dcf67ed be115c49 3f9b4509 bf6f2b53 3f8254e6 bf48e9a0 3e9ebe4f 3fcaf288
out float32 2,3,4 : 3f0ae9b2 be593520 3f8af054 3eaa4e98 bf49feae bedd603f c0205b91 3f57a840 3d068400 3f2bdd23 3fdbb5b7 bf15b57a 3fb60072 3ee826a6 c025bff6 c0503408 3f5ff614 3fbd9e93 bee04410 bf2fc0cd bea18fda 3fbe7038 3f81cebc beef460c
case float32/2x3x4/1,rest#22/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 1,rest
arg x2 int 1
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 bfa46b7f 3e1fa918 c008efa9 c033104a bcc39dc0 3eadcc28 be665fd8 c027bb08 be983c42 be98125e 3ea5f940 3df21050
case float32/2x3x4/1,rest#22/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str 1,rest
in x2 float32 3,4 : bfbdf52e bf3e8126 bf3cb58e bfe9c882 bfbb7794 3d01858f bf05c41c 3efcb994 3ecbd189 3f60a94a bf66bd84 3f96015e
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 3f9989af 3ff335b6 bece122c 3ce9fb80 401c348e 3fa766de 3fa61613 c007523a 3e9bf235 be32c9e4 400e6e89 bd5c0b20
case float32/2x3x4/_,1,2,rest#23/number
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,1,2,rest
arg x2 int 1
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af c032add0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a be665fd8 bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
case float32/2x3x4/_,1,2,rest#23/each
tol 0
in x float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af bfe55ba0 bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f46680a bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
arg index str _,1,2,rest
in x2 float32 2 : 3fc32815 be795575
out float32 2,3,4 : 3fb48075 bff4b6ac 3f5c9e11 beaebb7e bffc41a2 bf0b18af c05441da bf6367fe 3fb4b95c bf344a09 bbbb4cc4 3f90a365 be91adfc 3f93f523 bf91df52 bfe62094 3f79e312 3fab730a 3f825eb4 bfcf7610 3f33e1df 3f33f6d1 3fa97e50 3f8f2105
"""
