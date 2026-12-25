## NumPy's values for `matrix_transpose`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const matrixTransposeCases* = """
nimarray-reference 1
numpy 2.5.5
function matrix_transpose
case float64/2x3x4
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
out float64 2,4,3 : bfd50da51354a070 3fd549b8354202e8 bfcdb5a02e652020 bfff6f9d13a9a25a bfd316e791d66508 3fd544ad41f1c638 3ff1c87556c3451a 3ff4ae4786d6167c 3fdb988dff5f3608 3fecd6445962a858 bfcfb7d7dd1c8cb0 bff2e3cab35adcf0 bff0f872639b00a4 bffad0fd6c2ad1c2 bfaec0bb42eb6a00 bfde59f7dbc5a0a0 3fef47f3eb61c6d8 3ff8461bcab6f038 3fdea5a96ee32830 bffabeaa8749f06c 3ffaf9ab55f3b9b0 3fffb50eaf334fdc 3ff1717974ad57a0 3fec87056e5cc180
case float64/3x4
tol 0
in x float64 3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0
out float64 4,3 : bfd50da51354a070 3fd549b8354202e8 bfcdb5a02e652020 bfff6f9d13a9a25a bfd316e791d66508 3fd544ad41f1c638 3ff1c87556c3451a 3ff4ae4786d6167c 3fdb988dff5f3608 3fecd6445962a858 bfcfb7d7dd1c8cb0 bff2e3cab35adcf0
case int16/2x3x4
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
out int16 2,4,3 : 32767 -49 -7 -32768 -64 -86 -98 92 97 -32 20 76 -73 -5 -8 -10 -37 -69 -97 31 -62 3 -67 -17
case int16/3x4
tol 0
in x int16 3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76
out int16 4,3 : 32767 -49 -7 -32768 -64 -86 -98 92 97 -32 20 76
case bool/2x3x4
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
out bool 2,4,3 : 1 1 1 1 0 0 1 0 1 1 1 0 1 0 1 1 0 0 0 0 0 1 1 1
case bool/3x4
tol 0
in x bool 3,4 : 1 1 1 1 1 0 0 1 1 0 1 0
out bool 4,3 : 1 1 1 1 0 0 1 0 1 1 1 0
case complex128/2x3x4
tol 0
in x complex128 2,3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8 bff96abe317136e4 bff8a54073fcdc1a bff3079e4faa10f8 3fbdd2b8ea79dbc0 bfed998678d1166c 3fe23565561c6c0c 3fee56cd487cb914 bfe2b32c392ffe98 3ffe0b2e7a694b60 3fd67544bdf3f3c0 3ff6a50087bc40fa bff8c2f00f5181a6 bff0abd4624ee396 3fe2d3b2acd0c350 bfdd35df626c7c08 bfbd1c88919a92c0 3fc098748a77ace0 bffbc0930a1b5ad2 3fd22ea0edaab440 3fd8f26fe04700e0 3ff8c4f273f2e328 3fdaee3bc53d1c78 3ffec63444d51d3c bffbba9c126e4d68
out complex128 2,4,3 : bff439a4e199abe6 bfceecfc02d08ee0 3fff0380d523151a bfe8fcddeab5069c bfff971de15a2810 bff1ac7825631ea0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fe9a315a6c5cabc 3ffa7e69a802da04 3fe5b803f8d8817c bffa80de59fcb540 3fd36238b7a70a50 bfea7bff18446804 bfee4bceb7a2aa0c bfccf34b8bc0cb30 bffec34a412bab28 bfe2c67cc57f5e20 3ff7e137e58624d4 3fff4fec2a19619c 3ff2e63c5506c6ac 3fdb6288f8edeaa8 bff96abe317136e4 bff8a54073fcdc1a 3ffe0b2e7a694b60 3fd67544bdf3f3c0 3fc098748a77ace0 bffbc0930a1b5ad2 bff3079e4faa10f8 3fbdd2b8ea79dbc0 3ff6a50087bc40fa bff8c2f00f5181a6 3fd22ea0edaab440 3fd8f26fe04700e0 bfed998678d1166c 3fe23565561c6c0c bff0abd4624ee396 3fe2d3b2acd0c350 3ff8c4f273f2e328 3fdaee3bc53d1c78 3fee56cd487cb914 bfe2b32c392ffe98 bfdd35df626c7c08 bfbd1c88919a92c0 3ffec63444d51d3c bffbba9c126e4d68
case complex64/2x3x4
tol 0
in x complex64 2,3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990 3e82177b bee0f7d8 3ed10cc3 3f72a8a7 3faec34d bfc01ce6 3f25f0f1 be5c0396 3fc53f3f be183e1c bfce4adb bf84740b 3fb5634e bf1fcf80 3f303a77 3ff89788 3f1a25b3 be817555 bf8c16f9 bf5b06e9 bf516576 3f9de8fb 3f49c10d bfe44d96
out complex64 2,4,3 : bd6fe614 bfe8fa4f 3ff3f099 bcc0bb5e 3eb4b6ca bee408f0 3fc0f64e bfa6164d 3fb76861 bf7af12f bf8da10c bfbe1633 3f13ea0a 3f4effdd bfdc2314 bfc148e0 3efeba2a 3e5bba0c bffe0346 bf459c5a bf619fc7 3ea32246 bec92707 bd5d5990 3e82177b bee0f7d8 3fc53f3f be183e1c 3f1a25b3 be817555 3ed10cc3 3f72a8a7 bfce4adb bf84740b bf8c16f9 bf5b06e9 3faec34d bfc01ce6 3fb5634e bf1fcf80 bf516576 3f9de8fb 3f25f0f1 be5c0396 3f303a77 3ff89788 3f49c10d bfe44d96
"""
