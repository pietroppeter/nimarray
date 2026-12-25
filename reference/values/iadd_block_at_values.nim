## NumPy's values for `iadd_block_at`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const iaddBlockAtCases* = """
nimarray-reference 1
numpy 2.5.5
function iadd_block_at
case float64/3x4/a,b#0/number
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a int64 2 : 2 0
in b int64 3 : 3 0 1
arg x2 int 7
out float64 3,4 : 402090c644792b9e 401999de3c02b508 bfd9fef7d913e190 4015c3734719fdd4 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 401c836f5a125e64 4019b97957e2e174 bfdad52b7a054c50 401543fc41f6d926
case float64/3x4/a,b#0/each
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a int64 2 : 2 0
in b int64 3 : 3 0 1
in x2 float64 2,3 : bfefcd1b0a2013e4 3febf167a1215930 bfd32c64b014ecf8 3ffe4dd15d4b5e72 3ff0ee9691fc11e4 3ffe3c9751fba1ac
out float64 3,4 : 4002ba645ae2b76b 3ff4a410420675ce bfd9fef7d913e190 3fd56e79e6cd5708 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3ff0067138da262a bfebca6798f36adc bfdad52b7a054c50 c0056b4e3e9a52ac
case int16/3x4/a,b#0/number
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a int64 2 : 2 0
in b int64 3 : 3 0 1
arg x2 int 7
out int16 3,4 : -32762 -32761 19 55 -10 -34 -66 -64 76 -69 -67 -74
case int16/3x4/a,b#0/each
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a int64 2 : 2 0
in b int64 3 : 3 0 1
in x2 int16 2,3 : 32767 -32768 19 -9 51 -92
out int16 3,4 : -32718 32676 19 39 -10 -34 -66 -64 -32699 -57 -67 32686
case float64/3x4/a,b#1/number
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a int64 3 : 1 1 -1
in b int64 2 : -4 2
arg x2 int 7
out float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 4015b9330598668c bff0f4abb7a2aad4 4021ee04c59b79c7 bfc490ae41d96f10 401c836f5a125e64 bfe2343540e8f460 401a52ad485fab3b bffaf00ef8249b66
case float64/3x4/a,b#1/each
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a int64 3 : 1 1 -1
in b int64 2 : -4 2
in x2 float64 3,2 : bffcd250ad00b542 bff21a58fb7c06d2 bff7748518fd24b6 3ff14a7139a9745c 3fa3286954c2e6c0 bfff809d30fa71ea
out float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 c00847dc814dc542 bff0f4abb7a2aad4 40085d4bb342a14a bfc490ae41d96f10 3fc53805977c8640 bfe2343540e8f460 c0031af407bde27f bffaf00ef8249b66
case int16/3x4/a,b#1/number
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a int64 3 : 1 1 -1
in b int64 2 : -4 2
arg x2 int 7
out int16 3,4 : 32767 -32768 19 48 -3 -34 -59 -64 76 -76 -60 -81
case int16/3x4/a,b#1/each
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a int64 3 : 1 1 -1
in b int64 2 : -4 2
in x2 int16 3,2 : 32767 -32768 -58 -66 -27 87
out int16 3,4 : 32767 -32768 19 48 -68 -34 -132 -64 42 -76 20 -81
case float64/3x4/a,b#2/number
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a bool 3 : 1 0 1
in b int64 2 : 1 2
arg x2 int 7
out float64 3,4 : 3ff4863223c95cf2 401999de3c02b508 401a6010826ec1e7 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 4019b97957e2e174 401a52ad485fab3b bffaf00ef8249b66
case float64/3x4/a,b#2/each
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a bool 3 : 1 0 1
in b int64 2 : 1 2
in x2 float64 2,2 : 3ff1132b9f0d408e bfca6fe7fe972790 bfe3ff85c1a9d2e4 3ff1b5497662785e
out float64 3,4 : 3ff4863223c95cf2 3fddea923c6052c0 bfe39b75ec2fbaac bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bff319dd814963a2 3fe5fffd2fc24a94 bffaf00ef8249b66
case int16/3x4/a,b#2/number
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a bool 3 : 1 0 1
in b int64 2 : 1 2
arg x2 int 7
out int16 3,4 : 32767 -32761 26 48 -10 -34 -66 -64 69 -69 -60 -81
case int16/3x4/a,b#2/each
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a bool 3 : 1 0 1
in b int64 2 : 1 2
in x2 int16 2,2 : 32767 -32768 76 -59
out int16 3,4 : 32767 -1 -32749 48 -10 -34 -66 -64 69 0 -126 -81
case float64/3x4/a,b#3/number
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a bool 3 : 1 0 1
in b bool 4 : 0 1 1 1
arg x2 int 7
out float64 3,4 : 3ff4863223c95cf2 401999de3c02b508 401a6010826ec1e7 4015c3734719fdd4 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 4019b97957e2e174 401a52ad485fab3b 401543fc41f6d926
case float64/3x4/a,b#3/each
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a bool 3 : 1 0 1
in b bool 4 : 0 1 1 1
in x2 float64 2,3 : bfc57b504db22770 bfded0b593429e00 bff0f634f0e60210 bfec7ab9428847b8 bfe3f90461880608 3fc4ef6c0283d6c0
out float64 3,4 : 3ff4863223c95cf2 bfe88fe23356e198 bfec67d6b62b3fc8 c004f433ea3f0560 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bff7577741b89e0c bff0b1cd0f455618 bff8522177d4208e
case int16/3x4/a,b#3/number
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a bool 3 : 1 0 1
in b bool 4 : 0 1 1 1
arg x2 int 7
out int16 3,4 : 32767 -32761 26 55 -10 -34 -66 -64 69 -69 -60 -74
case int16/3x4/a,b#3/each
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a bool 3 : 1 0 1
in b bool 4 : 0 1 1 1
in x2 int16 2,3 : 32767 -32768 -90 -80 67 20
out int16 3,4 : 32767 -1 -32749 -42 -10 -34 -66 -64 69 -156 0 -61
case float64/3x4/a,b#4/number
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a int64 0 :
in b int64 2 : 1 2
arg x2 int 7
out float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
case float64/3x4/a,b#4/each
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a int64 0 :
in b int64 2 : 1 2
in x2 float64 0,2 :
out float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
case int16/3x4/a,b#4/number
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a int64 0 :
in b int64 2 : 1 2
arg x2 int 7
out int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
case int16/3x4/a,b#4/each
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a int64 0 :
in b int64 2 : 1 2
in x2 int16 0,2 :
out int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
case float64/2x3x4/a,b#5/number
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str a,b
in a int64 2 : 1 0
in b int64 2 : 2 2
arg x2 int 7
out float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 4019835ac193d920 4019a6631a7b9579 401d30080c31b76a 4016e7bb85db04df 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 40187c5e4c419822 4021e3b93caa3ea1 402060342d757495 4021631da41c4e06
case float64/2x3x4/a,b#5/each
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str a,b
in a int64 2 : 1 0
in b int64 2 : 2 2
in x2 float64 2,2,4 : 3ff8739b68d93d44 3ff0ce6f57798bbc 3ffde103d3f4c230 3fe20b85d29a980c 3fe1c61fc4e350b4 bff79c98fb9af068 3ffe66c88408ccda 3fe4434709950c34 3fecaf2b9c96f5d0 bf9bbadb6aa86b80 bffd4e6f66ce11ee bfefc3a5bb5cc0f4 3ff637c9a909099c 3fd3cd7dda36aa48 3fff87f0e18b4ec4 3fc298333404cbb0
out float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 3fe88a695eb0dc34 bfd1cc507e0ffe28 4002240889291636 bff20e0b8213530e 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfd4addbb21fdc78 3fde04c3a6dc1288 4008b434f7da38c1 40029d4852d67b25
case int16/2x3x4/a,b#5/number
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str a,b
in a int64 2 : 1 0
in b int64 2 : 2 2
arg x2 int 7
out int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -46 -67 -84 13 -76 -39 48 -59 -59 -72 3 -76 0 54 -11 -85
case int16/2x3x4/a,b#5/each
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str a,b
in a int64 2 : 1 0
in b int64 2 : 2 2
in x2 int16 2,2,4 : 32767 -32768 81 -41 -87 50 98 96 26 -62 -87 -31 12 65 -42 63
out int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -41 -9 -133 69 -76 -39 48 -59 -59 -72 3 -76 -94 97 80 4
case float64/2x3x4/_,a,b#6/number
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str _,a,b
in a int64 2 : 2 0
in b int64 2 : 3 1
arg x2 int 7
out float64 2,3,4 : 3ff94896ef89c2f0 40182a13633218ba 3febc623284eeab4 401edd37e356dada bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 4019a6631a7b9579 3fd30080c31b76a0 4016e7bb85db04df 3ff4fdf9de6aa548 401618c387793b54 bfee80e3ff7816a4 4018d17323ab0d4c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 4021e3b93caa3ea1 3ff301a16baba4a8 4021631da41c4e06
case float64/2x3x4/_,a,b#6/each
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str _,a,b
in a int64 2 : 2 0
in b int64 2 : 3 1
in x2 float64 2,2,2 : 3ff7735e74fd15e6 3fda0f6265443f70 3ffcc17f0c8d3a92 bff967241572fdba 3fe470b2e254e1f0 3ff8be0e2226d402 bffd9cff2b847d04 3fda267cd86df6e0
out float64 2,3,4 : 3ff94896ef89c2f0 c0045f6b44554d6a 3febc623284eeab4 40041b2f4cf452fd bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfc714d7e604d200 3fd30080c31b76a0 3fc8926463494b10 3ff4fdf9de6aa548 bff11352abff94f8 bfee80e3ff7816a4 c0052b994e6c23e9 bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 400bedec03bc6486 3ff301a16baba4a8 4002a8a349067094
case int16/2x3x4/_,a,b#6/number
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str _,a,b
in a int64 2 : 2 0
in b int64 2 : 3 1
arg x2 int 7
out int16 2,3,4 : 32767 -32761 62 -35 -11 -58 23 -54 -53 -67 -91 13 -76 -32 48 -52 -59 -72 3 -76 -7 54 -18 -85
case int16/2x3x4/_,a,b#6/each
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str _,a,b
in a int64 2 : 2 0
in b int64 2 : 3 1
in x2 int16 2,2,2 : 32767 -32768 25 -8 95 46 2 18
out int16 2,3,4 : 32767 32760 62 -17 -11 -58 23 -54 -53 32694 -91 -32763 -76 -21 48 -57 -59 -72 3 -76 -7 93 -18 3
case float64/2x3x4/a,_,b#7/number
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str a,_,b
in a int64 3 : 1 0 1
in b int64 2 : 0 3
arg x2 int 7
out float64 2,3,4 : 40212912ddf1385e bfeeaf64e66f3a34 3febc623284eeab4 401edd37e356dada 40150a6a367d9331 bfe24e3d2648efec bfe3fa5050a46f98 4021e75f263b7e89 4019835ac193d920 bfe2cce72c235438 3fd30080c31b76a0 4016e7bb85db04df 40209fbf3bcd54a9 bff79cf1e21b12b0 bfee80e3ff7816a4 4018d17323ab0d4c 4017108c065a1182 bfe0d0dbfab53f48 3fe468057fbdfeec 40180906165d8448 40187c5e4c419822 3fff1dc9e551f50a 3ff301a16baba4a8 4021631da41c4e06
case float64/2x3x4/a,_,b#7/each
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str a,_,b
in a int64 3 : 1 0 1
in b int64 2 : 0 3
in x2 float64 3,3,2 : bfc7591bef49ef80 bfe99582fb59e108 3fe042d5a6530cd8 bfdba511dc3e9bd8 3fc15b629434e8e0 3ff03398cbac5384 3ff2b0ed556b089e bff1058d79b74124 3ff762881c2d4f0e bfd7580fa9d50eb8 bfd097a429def238 3ffd50e1f73b909c 3fe970b591ff96bc bff935d3450baca0 bff75ae3bd53f6ee 3ffde2efc3d26c70 bfe69f9d2f20ebc4 3fed320a28ec4e30
out float64 2,3,4 : 4005fcc2227a65c7 bfeeaf64e66f3a34 3febc623284eeab4 bfd642b7b16f56f0 bfd1cf3c277190b8 bfe24e3d2648efec bfe3fa5050a46f98 3ff964f54766b098 bfec30fc0850b020 bfe2cce72c235438 3fd30080c31b76a0 3fe1dfa01d4f4830 4000db2a53b53853 bff79cf1e21b12b0 bfee80e3ff7816a4 c002f8035b2fbbb7 c0058c59d1f5d873 bfe0d0dbfab53f48 3fe468057fbdfeec 3fec0e103a90fb1c bff95e55668a155a 3fff1dc9e551f50a 3ff301a16baba4a8 4004d8f91aac4ba4
case int16/2x3x4/a,_,b#7/number
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str a,_,b
in a int64 3 : 1 0 1
in b int64 2 : 0 3
arg x2 int 7
out int16 2,3,4 : -32762 -32768 62 -35 -4 -58 23 -47 -46 -74 -91 13 -69 -39 48 -52 -52 -72 3 -69 0 47 -18 -85
case int16/2x3x4/a,_,b#7/each
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str a,_,b
in a int64 3 : 1 0 1
in b int64 2 : 0 3
in x2 int16 3,3,2 : 32767 -32768 -3 86 94 -58 81 -44 0 -47 56 -56 56 58 81 -24 17 39
out int16 2,3,4 : -32688 -32768 62 -86 -11 -58 23 -101 3 -74 -91 -50 -20 -39 48 -1 22 -72 3 -100 10 47 -18 -53
case float64/2x3x4/rest,a,b#8/number
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str rest,a,b
in a int64 2 : 0 1
in b bool 4 : 1 0 0 1
arg x2 int 7
out float64 2,3,4 : 40212912ddf1385e bfeeaf64e66f3a34 3febc623284eeab4 401edd37e356dada 40150a6a367d9331 bfe24e3d2648efec bfe3fa5050a46f98 4021e75f263b7e89 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 40209fbf3bcd54a9 bff79cf1e21b12b0 bfee80e3ff7816a4 4018d17323ab0d4c 4017108c065a1182 bfe0d0dbfab53f48 3fe468057fbdfeec 40180906165d8448 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
case float64/2x3x4/rest,a,b#8/each
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str rest,a,b
in a int64 2 : 0 1
in b bool 4 : 1 0 0 1
in x2 float64 2,2,2 : 3ffce1a1743bc46c 3febd2f4c5626f18 3ff91c7b7996c9e8 bfefe297efbba130 3ffe807b39c6d41c bff0d66d9980e9ba 3ff948ae61b91146 bfefb771b5c9a1e8
out float64 2,3,4 : 400b151c31e2c3ae bfeeaf64e66f3a34 3febc623284eeab4 3ff95e59f00ca2f4 bfc5cedd63974aa0 bfe24e3d2648efec bfe3fa5050a46f98 3fee935a73fc475c bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 4009bf3a8c18bcb2 bff79cf1e21b12b0 bfee80e3ff7816a4 bffd90a10ad4b488 3fd62b79ec855d38 bfe0d0dbfab53f48 3fe468057fbdfeec bfffb7a0816ebfd6 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
case int16/2x3x4/rest,a,b#8/number
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str rest,a,b
in a int64 2 : 0 1
in b bool 4 : 1 0 0 1
arg x2 int 7
out int16 2,3,4 : -32762 -32768 62 -35 -4 -58 23 -47 -53 -74 -91 6 -69 -39 48 -52 -52 -72 3 -69 -7 47 -18 -92
case int16/2x3x4/rest,a,b#8/each
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str rest,a,b
in a int64 2 : 0 1
in b bool 4 : 1 0 0 1
in x2 int16 2,2,2 : 32767 -32768 14 74 -27 -35 42 -28
out int16 2,3,4 : -2 -32768 62 32726 3 -58 23 20 -53 -74 -91 6 -103 -39 48 -94 -17 -72 3 -104 -7 47 -18 -92
"""
