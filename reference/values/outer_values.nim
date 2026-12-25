## NumPy's values for `outer`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const outerCases* = """
nimarray-reference 1
numpy 2.5.5
function outer
case int8/3+4
tol 0
in x1 int8 3 : 127 -128 69
in x2 int8 4 : 127 -128 45 69
out int8 3,4 : 1 -128 83 59 -128 0 -128 -128 59 -128 33 -103
case int8/1+1
tol 0
in x1 int8 1 : 127
in x2 int8 1 : 127
out int8 1,1 : 1
case int8/4+1
tol 0
in x1 int8 4 : 127 -128 7 -41
in x2 int8 1 : 127
out int8 4,1 : 1 -128 121 -87
case int8/0+3
tol 0
in x1 int8 0 :
in x2 int8 3 : 127 -128 29
out int8 0,3 :
case int8/3+0
tol 0
in x1 int8 3 : 127 -128 69
in x2 int8 0 :
out int8 3,0 :
case int64/3+4
tol 0
in x1 int64 3 : 9223372036854775807 -9223372036854775808 52
in x2 int64 4 : 9223372036854775807 -9223372036854775808 80 12
out int64 3,4 : 1 -9223372036854775808 -80 -12 -9223372036854775808 0 0 0 -52 0 4160 624
case int64/1+1
tol 0
in x1 int64 1 : 9223372036854775807
in x2 int64 1 : 9223372036854775807
out int64 1,1 : 1
case int64/4+1
tol 0
in x1 int64 4 : 9223372036854775807 -9223372036854775808 51 -81
in x2 int64 1 : 9223372036854775807
out int64 4,1 : 1 -9223372036854775808 9223372036854775757 -9223372036854775727
case int64/0+3
tol 0
in x1 int64 0 :
in x2 int64 3 : 9223372036854775807 -9223372036854775808 -31
out int64 0,3 :
case int64/3+0
tol 0
in x1 int64 3 : 9223372036854775807 -9223372036854775808 52
in x2 int64 0 :
out int64 3,0 :
case uint8/3+4
tol 0
in x1 uint8 3 : 255 0 73
in x2 uint8 4 : 255 0 99 13
out uint8 3,4 : 1 0 157 243 0 0 0 0 183 0 59 181
case uint8/1+1
tol 0
in x1 uint8 1 : 255
in x2 uint8 1 : 255
out uint8 1,1 : 1
case uint8/4+1
tol 0
in x1 uint8 4 : 255 0 98 68
in x2 uint8 1 : 255
out uint8 4,1 : 1 0 158 188
case uint8/0+3
tol 0
in x1 uint8 0 :
in x2 uint8 3 : 255 0 1
out uint8 0,3 :
case uint8/3+0
tol 0
in x1 uint8 3 : 255 0 73
in x2 uint8 0 :
out uint8 3,0 :
case uint64/3+4
tol 0
in x1 uint64 3 : 18446744073709551615 0 88
in x2 uint64 4 : 18446744073709551615 0 16 11
out uint64 3,4 : 1 0 18446744073709551600 18446744073709551605 0 0 0 0 18446744073709551528 0 1408 968
case uint64/1+1
tol 0
in x1 uint64 1 : 18446744073709551615
in x2 uint64 1 : 18446744073709551615
out uint64 1,1 : 1
case uint64/4+1
tol 0
in x1 uint64 4 : 18446744073709551615 0 68 24
in x2 uint64 1 : 18446744073709551615
out uint64 4,1 : 1 0 18446744073709551548 18446744073709551592
case uint64/0+3
tol 0
in x1 uint64 0 :
in x2 uint64 3 : 18446744073709551615 0 56
out uint64 0,3 :
case uint64/3+0
tol 0
in x1 uint64 3 : 18446744073709551615 0 88
in x2 uint64 0 :
out uint64 3,0 :
case float32/3+4
tol 0
in x1 float32 3 : bfc46bac bdd3332b 3e913d27
in x2 float32 4 : 3fd7a231 bffa4972 3e96d86b bf2e6393
out float32 3,4 : c02572df 40400980 bee77a47 3f85cd95 be31e5c8 3e4e7c90 bcf8e50d 3d8fdeed 3ef4acc1 bf0dff63 3dab293a be45e01d
case float32/1+1
tol 0
in x1 float32 1 : 3f938c6a
in x2 float32 1 : 3fd4e5bf
out float32 1,1 : 3ff56965
case float32/4+1
tol 0
in x1 float32 4 : bf076f43 3f6bfc8e bf2827fa bf41d619
in x2 float32 1 : 3fd4e5bf
out float32 4,1 : bf61435e 3fc440ef bf8bd804 bfa13342
case float32/0+3
tol 0
in x1 float32 0 :
in x2 float32 3 : bf601998 3faf8b07 be304bc9
out float32 0,3 :
case float32/3+0
tol 0
in x1 float32 3 : bfc46bac bdd3332b 3e913d27
in x2 float32 0 :
out float32 3,0 :
case float64/3+4
tol 0
in x1 float64 3 : 3ff258f21448be20 bfd0f4d35ce13db8 bff7aa0b078a6250
in x2 float64 4 : 3fb296bce6146c60 bffb086bcfac7868 3ff7cc7309a711e6 bffc5a051edf5d50
out float64 3,4 : 3fb550ead142718a bffeffc09c3c4eff 3ffb4a4df608bfa1 c0004170ea31fa68 bf93b32d368caba2 3fdca61157c63be4 bfd9389b464df159 3fde0bd874ae6f77 bfbb7e3df22e8bf2 4003fdb38b470921 c001996905f68bb6 4004f75baf049cbd
case float64/1+1
tol 0
in x1 float64 1 : 3ff247a77fd127a4
in x2 float64 1 : 3fbd1089a58bba40
out float64 1,1 : 3fc09a6240ebd908
case float64/4+1
tol 0
in x1 float64 4 : bffbef55e78ebb18 bfdffd4c72861c90 3fe9a0874479a140 3fbc290511883b00
in x2 float64 1 : 3fbd1089a58bba40
out float64 4,1 : bfc95f55adf8f56c bfad0e1587efd7e2 3fb746b915873408 3f8993ba3bb864dc
case float64/0+3
tol 0
in x1 float64 0 :
in x2 float64 3 : 3fe4e40260c8d384 bffe947e4b7b5d14 bfefcdf72e6a24f4
out float64 0,3 :
case float64/3+0
tol 0
in x1 float64 3 : 3ff258f21448be20 bfd0f4d35ce13db8 bff7aa0b078a6250
in x2 float64 0 :
out float64 3,0 :
case mixed/int8+float32
tol 0
in x1 int8 3 : 127 -128 8
in x2 float32 3 : 3f6df450 3f621997 bf417a3d
out float32 3,3 : 42ec1867 42e05564 c2bff749 c2edf450 c2e21997 42c17a3d 40edf450 40e21997 c0c17a3d
case complex128/3+4
tol 0
in x1 complex128 3 : bfeabf4e056c4bc8 bffa421e151a7bda bff29867a6cd41b4 bffd29c254208b98 bfeabf756bc331b0 bfec35d7062b815c
in x2 complex128 4 : 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682
out complex128 3,4 : c00cb661efaa4f5e bffd47557a7aba5e bff5e929237a2fd6 40131614bf9e7ade 4004aa749f7737fb c004e4bc5d9189c8 3ff69013ceb19617 c012a5e04a757f3c c01199a0af84ca0a bffbb4f097036a1c bff0f54ad468dcb6 4016eae6e4009d5c 4005c75be58357dc c00abf6511356b02 3ff1eb156d4dc078 c0166c8a1b02d769 c004e6a37d78a5c0 bfdf14758eb24f94 3f9ba163b09db0c0 400a31e5155bc65e 3ff25218bd8c56a0 c001155f015fef76 3f93c42049abb200 c009b393a02180ff
case complex64/3+4
tol 0
in x1 complex64 3 : 3fb9559a 3f8b29e2 bf68c47b bfa5dc12 bfaa2f2c bfef98a4
in x2 complex64 4 : bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c
out complex64 3,4 : c066568c bf2c54c4 3fc3dcfa 3fbbde51 bfba63d5 403ff481 c069c502 bf09167a 4033ce94 3fc459ff bf5fe618 bfd1325e 400170b1 c0065542 40390b7e 3fb78fba 4082ce2e 400ce62c bfa41cfd c0173eb0 403a9fad c043ea43 408693cf 40039480
"""
