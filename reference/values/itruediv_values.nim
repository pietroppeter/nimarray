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
case complex128/3x4-whole-complex
tol 0
in x1 complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg view str whole
arg x2 complex 3fe0000000000000 c000000000000000
out complex128 3,4 : bfa1edbf88417a35 bfe3f1ede378a5fd bfd8fff12b40d1e7 3feb09c933ded749 3feb7fe0cc529bb5 3fbfe04e4abcce87 3fa98ddf340b8ba6 bfef2981bdfbd956 3fe30e68a099adb8 3fea3fe6acfca9ab 3fadfeedeb88ed71 3fdd5e3c4e23fc38 3fdb34f6c308bd76 3fa71ef5588aae53 bfe7d9fe4bf85334 3fedd7b7788439a1 3fd266f236ae44e9 bff0f1fe1417f857 bfe5eb51d5cd4bed 3fe24c5f48d63859 bf7443f385c1d0b5 bfde378ac41ce83c bfaff211781ae1d3 3fe366049ae73233
case complex128/3x4-whole-real
tol 0
in x1 complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg view str whole
arg x2 int 3
out complex128 3,4 : bfdaf78682223a88 bfb49dfd5735b495 3fdfe2641348fc10 3fd9ade3d8cad3b2 3fccf55aa120aca5 bfe1ab3ee6a878d5 bfe4823180c7c770 bfc908a65ca9d2d5 3fe4ad008e176366 bfd0a893f1ce0468 3fd434227e55826d 3fa32907207f5caa 3fb9d84b9f896315 bfd1a7ff6582f002 3fdfd6f53208311a 3fe4dff2c6bb9668 bfe50f6940e6c560 bfd790a031d97e2a 3fd11763c483dc7d 3fe1a99bc5573c02 bfd43289cfc1c6b2 bfb34cdd07d5dcca 3fd932fb1c0908e5 3fc241b0a5f3f1c5
case complex128/3x4-whole-array
tol 0
in x1 complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg view str whole
in x2 complex128 3,4 : bff96abe317136e4 bff8a54073fcdc1a bff3079e4faa10f8 3fbdd2b8ea79dbc0 bfed998678d1166c 3fe23565561c6c0c 3fee56cd487cb914 bfe2b32c392ffe98 3ffe0b2e7a694b60 3fd67544bdf3f3c0 3ff6a50087bc40fa bff8c2f00f5181a6 bff0abd4624ee396 3fe2d3b2acd0c350 bfdd35df626c7c08 bfbd1c88919a92c0 3fc098748a77ace0 bffbc0930a1b5ad2 3fd22ea0edaab440 3fd8f26fe04700e0 3ff8c4f273f2e328 3fdaee3bc53d1c78 3ffec63444d51d3c bffbba9c126e4d68
out complex128 3,4 : 3fdf1cdca6c31d6f bfd46f3d7bfe19ef bff2580980d2e33a bff1fd68e5338403 bff54dd54b05ac53 3fef1829b61fa76f bff31757a687b43e bff5ab309a2dcaad 3fed83f84ed92083 bfe2d2c05a59895a 3fd0f9e202cf6299 3fd7a3d1802faa00 bfe1ef8174c477ed 3fde94d15a8b19df c01056d05d0ff259 c00a291ce5d5ee53 3fe18ed838a12a21 bff2de74ed68a213 400e055e4d124bdf 3fe5c02368d74c89 bfe36833183b1637 3f93326caab84b0b 3fcd3963769b9b34 3fdb676a81fa537a
case complex128/3x4-reversed-complex
tol 0
in x1 complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg view str reversed
arg x2 complex 3fe0000000000000 c000000000000000
out complex128 3,4 : 3fd266f236ae44e9 bff0f1fe1417f857 bfe5eb51d5cd4bed 3fe24c5f48d63859 bf7443f385c1d0b5 bfde378ac41ce83c bfaff211781ae1d3 3fe366049ae73233 3fe30e68a099adb8 3fea3fe6acfca9ab 3fadfeedeb88ed71 3fdd5e3c4e23fc38 3fdb34f6c308bd76 3fa71ef5588aae53 bfe7d9fe4bf85334 3fedd7b7788439a1 bfa1edbf88417a35 bfe3f1ede378a5fd bfd8fff12b40d1e7 3feb09c933ded749 3feb7fe0cc529bb5 3fbfe04e4abcce87 3fa98ddf340b8ba6 bfef2981bdfbd956
case complex128/3x4-reversed-real
tol 0
in x1 complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg view str reversed
arg x2 int 3
out complex128 3,4 : bfe50f6940e6c560 bfd790a031d97e2a 3fd11763c483dc7d 3fe1a99bc5573c02 bfd43289cfc1c6b2 bfb34cdd07d5dcca 3fd932fb1c0908e5 3fc241b0a5f3f1c5 3fe4ad008e176366 bfd0a893f1ce0468 3fd434227e55826d 3fa32907207f5caa 3fb9d84b9f896315 bfd1a7ff6582f002 3fdfd6f53208311a 3fe4dff2c6bb9668 bfdaf78682223a88 bfb49dfd5735b495 3fdfe2641348fc10 3fd9ade3d8cad3b2 3fccf55aa120aca5 bfe1ab3ee6a878d5 bfe4823180c7c770 bfc908a65ca9d2d5
case complex128/3x4-reversed-array
tol 0
in x1 complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg view str reversed
in x2 complex128 3,4 : bff96abe317136e4 bff8a54073fcdc1a bff3079e4faa10f8 3fbdd2b8ea79dbc0 bfed998678d1166c 3fe23565561c6c0c 3fee56cd487cb914 bfe2b32c392ffe98 3ffe0b2e7a694b60 3fd67544bdf3f3c0 3ff6a50087bc40fa bff8c2f00f5181a6 bff0abd4624ee396 3fe2d3b2acd0c350 bfdd35df626c7c08 bfbd1c88919a92c0 3fc098748a77ace0 bffbc0930a1b5ad2 3fd22ea0edaab440 3fd8f26fe04700e0 3ff8c4f273f2e328 3fdaee3bc53d1c78 3ffec63444d51d3c bffbba9c126e4d68
out complex128 3,4 : 3fef9e82ebcbebd1 bfd0d1075d35ab13 bfe107384c982632 bff71c10705fce38 3fe444ec0a90c2b0 3fe44b17eca0ab19 3fe670e7df24911b 3fec461d862e85c8 3fed83f84ed92083 bfe2d2c05a59895a 3fd0f9e202cf6299 3fd7a3d1802faa00 bfe1ef8174c477ed 3fde94d15a8b19df c01056d05d0ff259 c00a291ce5d5ee53 3fb597cc8ffed98e bfe785c885275914 400ebc0c1b24e018 bff08c218413bf55 3fc19722f2a2cca7 bff1b7c1f2714ca7 bfd999bb8b217c8c bfe54b9173366b39
case complex128/3x4-every-second-complex
tol 0
in x1 complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg view str every-second
arg x2 complex 3fe0000000000000 c000000000000000
out complex128 2,4 : bfa1edbf88417a35 bfe3f1ede378a5fd bfd8fff12b40d1e7 3feb09c933ded749 3feb7fe0cc529bb5 3fbfe04e4abcce87 3fa98ddf340b8ba6 bfef2981bdfbd956 3fd266f236ae44e9 bff0f1fe1417f857 bfe5eb51d5cd4bed 3fe24c5f48d63859 bf7443f385c1d0b5 bfde378ac41ce83c bfaff211781ae1d3 3fe366049ae73233
case complex128/3x4-every-second-real
tol 0
in x1 complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg view str every-second
arg x2 int 3
out complex128 2,4 : bfdaf78682223a88 bfb49dfd5735b495 3fdfe2641348fc10 3fd9ade3d8cad3b2 3fccf55aa120aca5 bfe1ab3ee6a878d5 bfe4823180c7c770 bfc908a65ca9d2d5 bfe50f6940e6c560 bfd790a031d97e2a 3fd11763c483dc7d 3fe1a99bc5573c02 bfd43289cfc1c6b2 bfb34cdd07d5dcca 3fd932fb1c0908e5 3fc241b0a5f3f1c5
case complex64/3x4-whole-complex
tol 0
in x1 complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg view str whole
arg x2 complex 3fe0000000000000 c000000000000000
out complex64 3,4 : 3f59825d be777f20 3f49b85a 3f0e8838 bea00509 3ebbeb4c 3e04e6fe bf8328db 3e70ed78 3f64e1c2 3f213ec4 3f0f18b0 3f021e38 bf7caaa2 be81db5f bec128ef 3e80922e 3de8db66 3f1194a6 bf320636 bd2ddc2b 3e84cbf7 bcaa4f86 be43d48b
case complex64/3x4-whole-real
tol 0
in x1 complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg view str whole
arg x2 int 3
out complex64 3,4 : bc9feeb8 bf1b518a 3f00a434 bedd7312 3e45380e 3e89ffe9 bf295784 be83bd92 3f22a066 bc007cea 3ef48b2c bea74b75 bf12c20e bf00db40 be966a85 3dd98308 3df0f3b8 be1805f6 bebcd6bb befd72ef 3e29d172 3d927c08 be061a05 bc93910b
case complex64/3x4-whole-array
tol 0
in x1 complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg view str whole
in x2 complex64 3,4 : 3e82177b bee0f7d8 3ed10cc3 3f72a8a7 3faec34d bfc01ce6 3f25f0f1 be5c0396 3fc53f3f be183e1c bfce4adb bf84740b 3fb5634e bf1fcf80 3f303a77 3ff89788 3f1a25b3 be817555 bf8c16f9 bf5b06e9 bf516576 3f9de8fb 3f49c10d bfe44d96
out complex64 3,4 : 4042fb23 bff2906f bf13a9bc bfeb5fb5 bdd34a27 3ef527ae c019c6f6 bffe5f2a 3f9d0700 3dd321af beb4bed9 3f55babe bf1f8e16 bfab89f5 3b3aa1de 3ee8dd55 3f432928 bed6ce54 3fa4982e 3eb40cc3 bd84f197 beb8714d bd65b437 be482e7a
case complex64/3x4-reversed-complex
tol 0
in x1 complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg view str reversed
arg x2 complex 3fe0000000000000 c000000000000000
out complex64 3,4 : 3e80922e 3de8db66 3f1194a6 bf320636 bd2ddc2b 3e84cbf7 bcaa4f86 be43d48b 3e70ed78 3f64e1c2 3f213ec4 3f0f18b0 3f021e38 bf7caaa2 be81db5f bec128ef 3f59825d be777f20 3f49b85a 3f0e8838 bea00509 3ebbeb4c 3e04e6fe bf8328db
case complex64/3x4-reversed-real
tol 0
in x1 complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg view str reversed
arg x2 int 3
out complex64 3,4 : 3df0f3b8 be1805f6 bebcd6bb befd72ef 3e29d172 3d927c08 be061a05 bc93910b 3f22a066 bc007cea 3ef48b2c bea74b75 bf12c20e bf00db40 be966a85 3dd98308 bc9feeb8 bf1b518a 3f00a434 bedd7312 3e45380e 3e89ffe9 bf295784 be83bd92
case complex64/3x4-reversed-array
tol 0
in x1 complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg view str reversed
in x2 complex64 3,4 : 3e82177b bee0f7d8 3ed10cc3 3f72a8a7 3faec34d bfc01ce6 3f25f0f1 be5c0396 3fc53f3f be183e1c bfce4adb bf84740b 3fb5634e bf1fcf80 3f303a77 3ff89788 3f1a25b3 be817555 bf8c16f9 bf5b06e9 bf516576 3f9de8fb 3f49c10d bfe44d96
out complex64 3,4 : 3f8dca16 3e26a0f1 bfdf70ac 3ed4ad4e 3db1b524 3e814dc0 bf056d45 be832328 3f9d0700 3dd321af beb4bed9 3f55babe bf1f8e16 bfab89f5 3b3aa1de 3ee8dd55 3f7f11de c026ae89 be8f331c 3fb3bd6e 3e7555f2 bf209037 bd499d9f bf8ba166
case complex64/3x4-every-second-complex
tol 0
in x1 complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg view str every-second
arg x2 complex 3fe0000000000000 c000000000000000
out complex64 2,4 : 3f59825d be777f20 3f49b85a 3f0e8838 bea00509 3ebbeb4c 3e04e6fe bf8328db 3e80922e 3de8db66 3f1194a6 bf320636 bd2ddc2b 3e84cbf7 bcaa4f86 be43d48b
case complex64/3x4-every-second-real
tol 0
in x1 complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg view str every-second
arg x2 int 3
out complex64 2,4 : bc9feeb8 bf1b518a 3f00a434 bedd7312 3e45380e 3e89ffe9 bf295784 be83bd92 3df0f3b8 be1805f6 bebcd6bb befd72ef 3e29d172 3d927c08 be061a05 bc93910b
"""
