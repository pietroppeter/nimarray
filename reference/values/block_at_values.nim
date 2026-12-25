## NumPy's values for `block_at`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const blockAtCases* = """
nimarray-reference 1
numpy 2.5.5
function block_at
case float64/3x4/a,b#0
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a int64 2 : 2 0
in b int64 3 : 3 0 1
out float64 2,3 : bffaf00ef8249b66 3fc06deb424bcc90 bfe2343540e8f460 bff8f232e39808b0 3ff4863223c95cf2 bfe3310e1fea57bc
case int16/3x4/a,b#0
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a int64 2 : 2 0
in b int64 3 : 3 0 1
out int16 2,3 : -81 69 -76 48 32767 -32768
case float64/3x4/a,b#1
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a int64 3 : 1 1 -1
in b int64 2 : -4 2
out float64 3,2 : bff91b33e99e65ce 3fff70262cdbce38 bff91b33e99e65ce 3fff70262cdbce38 3fc06deb424bcc90 bfdad52b7a054c50
case int16/3x4/a,b#1
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a int64 3 : 1 1 -1
in b int64 2 : -4 2
out int16 3,2 : -10 -66 -10 -66 69 -67
case float64/3x4/a,b#2
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a bool 3 : 1 0 1
in b int64 2 : 1 2
out float64 2,2 : bfe3310e1fea57bc bfd9fef7d913e190 bfe2343540e8f460 bfdad52b7a054c50
case int16/3x4/a,b#2
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a bool 3 : 1 0 1
in b int64 2 : 1 2
out int16 2,2 : -32768 19 -76 -67
case float64/3x4/a,b#3
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a bool 3 : 1 0 1
in b bool 4 : 0 1 1 1
out float64 2,3 : bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
case int16/3x4/a,b#3
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a bool 3 : 1 0 1
in b bool 4 : 0 1 1 1
out int16 2,3 : -32768 19 48 -76 -67 -81
case float64/3x4/a,b#4
tol 0
in x float64 3,4 : 3ff4863223c95cf2 bfe3310e1fea57bc bfd9fef7d913e190 bff8f232e39808b0 bff91b33e99e65ce bff0f4abb7a2aad4 3fff70262cdbce38 bfc490ae41d96f10 3fc06deb424bcc90 bfe2343540e8f460 bfdad52b7a054c50 bffaf00ef8249b66
arg index str a,b
in a int64 0 :
in b int64 2 : 1 2
out float64 0,2 :
case int16/3x4/a,b#4
tol 0
in x int16 3,4 : 32767 -32768 19 48 -10 -34 -66 -64 69 -76 -67 -81
arg index str a,b
in a int64 0 :
in b int64 2 : 1 2
out int16 0,2 :
case float64/2x3x4/a,b#5
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str a,b
in a int64 2 : 1 0
in b int64 2 : 2 2
out float64 2,2,4 : bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84
case int16/2x3x4/a,b#5
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str a,b
in a int64 2 : 1 0
in b int64 2 : 2 2
out int16 2,2,4 : -7 47 -18 -92 -7 47 -18 -92 -53 -74 -91 6 -53 -74 -91 6
case float64/2x3x4/_,a,b#6
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str _,a,b
in a int64 2 : 2 0
in b int64 2 : 3 1
out float64 2,2,2 : bff46111e893ec84 bfe2cce72c235438 3fe6e9bf1ab6d6d0 bfeeaf64e66f3a34 3ffb18ed20e27030 3fff1dc9e551f50a bfe97466e2a7959c bff79cf1e21b12b0
case int16/2x3x4/_,a,b#6
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str _,a,b
in a int64 2 : 2 0
in b int64 2 : 3 1
out int16 2,2,2 : 6 -74 -42 -32768 -92 47 -59 -39
case float64/2x3x4/a,_,b#7
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str a,_,b
in a int64 3 : 1 0 1
in b int64 2 : 0 3
out float64 3,3,2 : 3ff4fdf9de6aa548 bfe97466e2a7959c bff3bdcfe697b9f8 bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3ffb18ed20e27030 3ff94896ef89c2f0 3fe6e9bf1ab6d6d0 bffbd6572609b33c 3fff3af931dbf446 bfe3e529f3613704 bff46111e893ec84 3ff4fdf9de6aa548 bfe97466e2a7959c bff3bdcfe697b9f8 bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3ffb18ed20e27030
case int16/2x3x4/a,_,b#7
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str a,_,b
in a int64 3 : 1 0 1
in b int64 2 : 0 3
out int16 3,3,2 : -76 -59 -59 -76 -7 -92 32767 -42 -11 -54 -53 6 -76 -59 -59 -76 -7 -92
case float64/2x3x4/rest,a,b#8
tol 0
in x float64 2,3,4 : 3ff94896ef89c2f0 bfeeaf64e66f3a34 3febc623284eeab4 3fe6e9bf1ab6d6d0 bffbd6572609b33c bfe24e3d2648efec bfe3fa5050a46f98 3fff3af931dbf446 bfe3e529f3613704 bfe2cce72c235438 3fd30080c31b76a0 bff46111e893ec84 3ff4fdf9de6aa548 bff79cf1e21b12b0 bfee80e3ff7816a4 bfe97466e2a7959c bff3bdcfe697b9f8 bfe0d0dbfab53f48 3fe468057fbdfeec bfefb7cf4d13ddc4 bfec1d0d9df33ef0 3fff1dc9e551f50a 3ff301a16baba4a8 3ffb18ed20e27030
arg index str rest,a,b
in a int64 2 : 0 1
in b bool 4 : 1 0 0 1
out float64 2,2,2 : 3ff94896ef89c2f0 3fe6e9bf1ab6d6d0 bffbd6572609b33c 3fff3af931dbf446 3ff4fdf9de6aa548 bfe97466e2a7959c bff3bdcfe697b9f8 bfefb7cf4d13ddc4
case int16/2x3x4/rest,a,b#8
tol 0
in x int16 2,3,4 : 32767 -32768 62 -42 -11 -58 23 -54 -53 -74 -91 6 -76 -39 48 -59 -59 -72 3 -76 -7 47 -18 -92
arg index str rest,a,b
in a int64 2 : 0 1
in b bool 4 : 1 0 0 1
out int16 2,2,2 : 32767 -42 -11 -54 -76 -59 -59 -76
"""
