## NumPy's values for `set_block_at`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const setBlockAtCases* = """
nimarray-reference 1
numpy 2.5.5
function set_block_at
case float64/3x4/a,b#0=number
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a int64 2 : 2 0
in b int64 3 : 3 0 1
arg value int 7
out float64 3,4 : 401c000000000000 401c000000000000 bfd9fef7d913e190 401c000000000000 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 401c000000000000 401c000000000000 bfdad52b7a054c50 401c000000000000
case float64/3x4/a,b#0=each
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a int64 2 : 2 0
in b int64 3 : 3 0 1
in value float64 2,3 : bfefcd1b0a2013e4 3febf167a1215930 bfd32c64b014ecf8 3ffe4dd15d4b5e72 3ff0ee9691fc11e4 3ffe3c9751fba1ac
out float64 3,4 : 3ff0ee9691fc11e4 3ffe3c9751fba1ac bfd9fef7d913e190 3ffe4dd15d4b5e72 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3febf167a1215930 bfd32c64b014ecf8 bfdad52b7a054c50 bfefcd1b0a2013e4
case int16/3x4/a,b#0=number
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a int64 2 : 2 0
in b int64 3 : 3 0 1
arg value int 7
out int16 3,4 : 7 7 19 7 -10 -34 -66 -64 7 7 -67 7
case int16/3x4/a,b#0=each
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a int64 2 : 2 0
in b int64 3 : 3 0 1
in value int16 2,3 : 32767 -32768 19 -9 51 -92
out int16 3,4 : 51 -92 19 -9 -10 -34 -66 -64 -32768 19 -67 32767
case float64/3x4/a,b#1=number
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a int64 3 : 1 1 -1
in b int64 2 : -4 2
arg value int 7
out float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 401c000000000000 bff0f4abb7a2aad4 401c000000000000 bfc490ae41d96f10 401c000000000000 bfe2343540e8f460 401c000000000000 bffaf00ef8249b66
case float64/3x4/a,b#1=each
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a int64 3 : 1 1 -1
in b int64 2 : -4 2
in value float64 3,2 : bffcd250ad00b542 bff21a58fb7c06d2 bff7748518fd24b6 3ff14a7139a9745c 3fa3286954c2e6c0 bfff809d30fa71ea
out float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff7748518fd24b6 bff0f4abb7a2aad4 3ff14a7139a9745c bfc490ae41d96f10 3fa3286954c2e6c0 bfe2343540e8f460 bfff809d30fa71ea bffaf00ef8249b66
case int16/3x4/a,b#1=number
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a int64 3 : 1 1 -1
in b int64 2 : -4 2
arg value int 7
out int16 3,4 : 32767 -32768 19 48 7 -34 7 -64 7 -76 7 -81
case int16/3x4/a,b#1=each
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a int64 3 : 1 1 -1
in b int64 2 : -4 2
in value int16 3,2 : 32767 -32768 -58 -66 -27 87
out int16 3,4 : 32767 -32768 19 48 -58 -34 -66 -64 -27 -76 87 -81
case float64/3x4/a,b#2=number
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a bool 3 : 1 0 1
in b int64 2 : 1 2
arg value int 7
out float64 3,4 : 3ff4863223c95cf2 401c000000000000 401c000000000000 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 401c000000000000 401c000000000000 bffaf00ef8249b66
case float64/3x4/a,b#2=each
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a bool 3 : 1 0 1
in b int64 2 : 1 2
in value float64 2,2 : 3ff1132b9f0d408e bfca6fe7fe972790 bfe3ff85c1a9d2e4 3ff1b5497662785e
out float64 3,4 : 3ff4863223c95cf2 3ff1132b9f0d408e bfca6fe7fe972790 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe3ff85c1a9d2e4 3ff1b5497662785e bffaf00ef8249b66
case int16/3x4/a,b#2=number
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a bool 3 : 1 0 1
in b int64 2 : 1 2
arg value int 7
out int16 3,4 : 32767 7 7 48 -10 -34 -66 -64 69 7 7 -81
case int16/3x4/a,b#2=each
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a bool 3 : 1 0 1
in b int64 2 : 1 2
in value int16 2,2 : 32767 -32768 76 -59
out int16 3,4 : 32767 32767 -32768 48 -10 -34 -66 -64 69 76 -59 -81
case float64/3x4/a,b#3=number
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a bool 3 : 1 0 1
in b bool 4 : 0 1 1 1
arg value int 7
out float64 3,4 : 3ff4863223c95cf2 401c000000000000 401c000000000000 401c000000000000 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 401c000000000000 401c000000000000 401c000000000000
case float64/3x4/a,b#3=each
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a bool 3 : 1 0 1
in b bool 4 : 0 1 1 1
in value float64 2,3 : bfc57b504db22770 bfded0b593429e00 bff0f634f0e60210 bfec7ab9428847b8 bfe3f90461880608 3fc4ef6c0283d6c0
out float64 3,4 : 3ff4863223c95cf2 bfc57b504db22770 bfded0b593429e00 bff0f634f0e60210 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfec7ab9428847b8 bfe3f90461880608 3fc4ef6c0283d6c0
case int16/3x4/a,b#3=number
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a bool 3 : 1 0 1
in b bool 4 : 0 1 1 1
arg value int 7
out int16 3,4 : 32767 7 7 7 -10 -34 -66 -64 69 7 7 7
case int16/3x4/a,b#3=each
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a bool 3 : 1 0 1
in b bool 4 : 0 1 1 1
in value int16 2,3 : 32767 -32768 -90 -80 67 20
out int16 3,4 : 32767 32767 -32768 -90 -10 -34 -66 -64 69 -80 67 20
case float64/3x4/a,b#4=number
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a int64 0 :
in b int64 2 : 1 2
arg value int 7
out float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
case float64/3x4/a,b#4=each
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a int64 0 :
in b int64 2 : 1 2
in value float64 0,2 :
out float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
case int16/3x4/a,b#4=number
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a int64 0 :
in b int64 2 : 1 2
arg value int 7
out int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
case int16/3x4/a,b#4=each
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a int64 0 :
in b int64 2 : 1 2
in value int16 0,2 :
out int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
case float64/2x3x4/a,b#5=number
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str a,b
in a int64 2 : 1 0
in b int64 2 : 2 2
arg value int 7
out float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 401c000000000000 401c000000000000 401c000000000000 401c000000000000 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 401c000000000000 401c000000000000 401c000000000000 401c000000000000
case float64/2x3x4/a,b#5=each
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str a,b
in a int64 2 : 1 0
in b int64 2 : 2 2
in value float64 2,2,4 : 3ff8739b68d93d44 3ff0ce6f57798bbc 3ffde103d3f4c230 3fe20b85d29a980c 3fe1c61fc4e350b4 bff79c98fb9af068 3ffe66c88408ccda 3fe4434709950c34 3fecaf2b9c96f5d0 bf9bbadb6aa86b80 bffd4e6f66ce11ee bfefc3a5bb5cc0f4 3ff637c9a909099c 3fd3cd7dda36aa48 3fff87f0e18b4ec4 3fc298333404cbb0
out float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 3ff637c9a909099c 3fd3cd7dda36aa48 3fff87f0e18b4ec4 3fc298333404cbb0 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 3fe1c61fc4e350b4 bff79c98fb9af068 3ffe66c88408ccda 3fe4434709950c34
case int16/2x3x4/a,b#5=number
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str a,b
in a int64 2 : 1 0
in b int64 2 : 2 2
arg value int 7
out int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 7 7 7 7 -76 -39 48 -59 -59 -72 3 -76 7 7 7 7
case int16/2x3x4/a,b#5=each
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str a,b
in a int64 2 : 1 0
in b int64 2 : 2 2
in value int16 2,2,4 : 32767 -32768 81 -41 -87 50 98 96 26 -62 -87 -31 12 65 -42 63
out int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 12 65 -42 63 -76 -39 48 -59 -59 -72 3 -76 -87 50 98 96
case float64/2x3x4/_,a,b#6=number
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str _,a,b
in a int64 2 : 2 0
in b int64 2 : 3 1
arg value int 7
out float64 2,3,4 : 3ff94896ef89c2f0 401c000000000000 3febc623284eeab4 401c000000000000 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 401c000000000000 3fd30080c31b76a0 401c000000000000 3ff4fdf9de6aa548 401c000000000000 bfee80e3ff7816a4 401c000000000000 bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 401c000000000000 3ff301a16baba4a8 401c000000000000
case float64/2x3x4/_,a,b#6=each
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str _,a,b
in a int64 2 : 2 0
in b int64 2 : 3 1
in value float64 2,2,2 : 3ff7735e74fd15e6 3fda0f6265443f70 3ffcc17f0c8d3a92 bff967241572fdba 3fe470b2e254e1f0 3ff8be0e2226d402 bffd9cff2b847d04 3fda267cd86df6e0
out float64 2,3,4 : 3ff94896ef89c2f0 bff967241572fdba 3febc623284eeab4 3ffcc17f0c8d3a92 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 3fda0f6265443f70 3fd30080c31b76a0 3ff7735e74fd15e6 3ff4fdf9de6aa548 3fda267cd86df6e0 bfee80e3ff7816a4 bffd9cff2b847d04 bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3ff8be0e2226d402 3ff301a16baba4a8 3fe470b2e254e1f0
case int16/2x3x4/_,a,b#6=number
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str _,a,b
in a int64 2 : 2 0
in b int64 2 : 3 1
arg value int 7
out int16 2,3,4 : 32767 7 62 7 -11 -58 23 -54 -53 7 -91 7 -76 7 48 7 -59 -72 3 -76 -7 7 -18 7
case int16/2x3x4/_,a,b#6=each
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str _,a,b
in a int64 2 : 2 0
in b int64 2 : 3 1
in value int16 2,2,2 : 32767 -32768 25 -8 95 46 2 18
out int16 2,3,4 : 32767 -8 62 25 -11 -58 23 -54 -53 -32768 -91 32767 -76 18 48 2 -59 -72 3 -76 -7 46 -18 95
case float64/2x3x4/a,_,b#7=number
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str a,_,b
in a int64 3 : 1 0 1
in b int64 2 : 0 3
arg value int 7
out float64 2,3,4 : 401c000000000000 bfeeaf64e66f3a34 3febc623284eeab4 401c000000000000 401c000000000000 bfe24e3d2648efec bfe3fa5050a46f98 401c000000000000 401c000000000000 bfe2cce72c235438 3fd30080c31b76a0 401c000000000000 401c000000000000 bff79cf1e21b12b0 bfee80e3ff7816a4 401c000000000000 401c000000000000 bfe0d0dbfab53f48 3fe468057fbdfeec 401c000000000000 401c000000000000 3fff1dc9e551f50a 3ff301a16baba4a8 401c000000000000
case float64/2x3x4/a,_,b#7=each
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str a,_,b
in a int64 3 : 1 0 1
in b int64 2 : 0 3
in value float64 3,3,2 : bfc7591bef49ef80 bfe99582fb59e108 3fe042d5a6530cd8 bfdba511dc3e9bd8 3fc15b629434e8e0 3ff03398cbac5384 3ff2b0ed556b089e bff1058d79b74124 3ff762881c2d4f0e bfd7580fa9d50eb8 bfd097a429def238 3ffd50e1f73b909c 3fe970b591ff96bc bff935d3450baca0 bff75ae3bd53f6ee 3ffde2efc3d26c70 bfe69f9d2f20ebc4 3fed320a28ec4e30
out float64 2,3,4 : 3ff2b0ed556b089e bfeeaf64e66f3a34 3febc623284eeab4 bff1058d79b74124 3ff762881c2d4f0e bfe24e3d2648efec bfe3fa5050a46f98 bfd7580fa9d50eb8 bfd097a429def238 bfe2cce72c235438 3fd30080c31b76a0 3ffd50e1f73b909c 3fe970b591ff96bc bff79cf1e21b12b0 bfee80e3ff7816a4 bff935d3450baca0 bff75ae3bd53f6ee bfe0d0dbfab53f48 3fe468057fbdfeec 3ffde2efc3d26c70 bfe69f9d2f20ebc4 3fff1dc9e551f50a 3ff301a16baba4a8 3fed320a28ec4e30
case int16/2x3x4/a,_,b#7=number
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str a,_,b
in a int64 3 : 1 0 1
in b int64 2 : 0 3
arg value int 7
out int16 2,3,4 : 7 -32768 62 7 7 -58 23 7 7 -74 -91 7 7 -39 48 7 7 -72 3 7 7 47 -18 7
case int16/2x3x4/a,_,b#7=each
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str a,_,b
in a int64 3 : 1 0 1
in b int64 2 : 0 3
in value int16 3,3,2 : 32767 -32768 -3 86 94 -58 81 -44 0 -47 56 -56 56 58 81 -24 17 39
out int16 2,3,4 : 81 -32768 62 -44 0 -58 23 -47 56 -74 -91 -56 56 -39 48 58 81 -72 3 -24 17 47 -18 39
case float64/2x3x4/rest,a,b#8=number
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str rest,a,b
in a int64 2 : 0 1
in b bool 4 : 1 0 0 1
arg value int 7
out float64 2,3,4 : 401c000000000000 bfeeaf64e66f3a34 3febc623284eeab4 401c000000000000 401c000000000000 bfe24e3d2648efec bfe3fa5050a46f98 401c000000000000 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 401c000000000000 bff79cf1e21b12b0 bfee80e3ff7816a4 401c000000000000 401c000000000000 bfe0d0dbfab53f48 3fe468057fbdfeec 401c000000000000 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
case float64/2x3x4/rest,a,b#8=each
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str rest,a,b
in a int64 2 : 0 1
in b bool 4 : 1 0 0 1
in value float64 2,2,2 : 3ffce1a1743bc46c 3febd2f4c5626f18 3ff91c7b7996c9e8 bfefe297efbba130 3ffe807b39c6d41c bff0d66d9980e9ba 3ff948ae61b91146 bfefb771b5c9a1e8
out float64 2,3,4 : 3ffce1a1743bc46c bfeeaf64e66f3a34 3febc623284eeab4 3febd2f4c5626f18 3ff91c7b7996c9e8 bfe24e3d2648efec bfe3fa5050a46f98 bfefe297efbba130 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ffe807b39c6d41c bff79cf1e21b12b0 bfee80e3ff7816a4 bff0d66d9980e9ba 3ff948ae61b91146 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb771b5c9a1e8 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
case int16/2x3x4/rest,a,b#8=number
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str rest,a,b
in a int64 2 : 0 1
in b bool 4 : 1 0 0 1
arg value int 7
out int16 2,3,4 : 7 -32768 62 7 7 -58 23 7 -53 -74 -91 6 7 -39 48 7 7 -72 3 7 -7 47 -18 -92
case int16/2x3x4/rest,a,b#8=each
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str rest,a,b
in a int64 2 : 0 1
in b bool 4 : 1 0 0 1
in value int16 2,2,2 : 32767 -32768 14 74 -27 -35 42 -28
out int16 2,3,4 : 32767 -32768 62 -32768 14 -58 23 74 -53 -74 -91 6 -27 -39 48 -35 42 -72 3 -28 -7 47 -18 -92
"""
