## NumPy's values for `stack`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const stackCases* = """
nimarray-reference 1
numpy 2.5.5
function stack
case bool/2x3+2x3-axis0
tol 0
in x0 bool 2,3 : 1 0 0 1 1 1
in x1 bool 2,3 : 1 0 1 1 0 0
arg axis int 0
out bool 2,2,3 : 1 0 0 1 1 1 1 0 1 1 0 0
case bool/2x3+2x3-axis1
tol 0
in x0 bool 2,3 : 1 0 0 1 1 1
in x1 bool 2,3 : 1 0 1 1 0 0
arg axis int 1
out bool 2,2,3 : 1 0 0 1 0 1 1 1 1 1 0 0
case bool/2x3+2x3-axis-1
tol 0
in x0 bool 2,3 : 1 0 0 1 1 1
in x1 bool 2,3 : 1 0 1 1 0 0
arg axis int -1
out bool 2,3,2 : 1 1 0 0 0 1 1 1 1 0 1 0
case bool/2x3+2x3-axis-2
tol 0
in x0 bool 2,3 : 1 0 0 1 1 1
in x1 bool 2,3 : 1 0 1 1 0 0
arg axis int -2
out bool 2,2,3 : 1 0 0 1 0 1 1 1 1 1 0 0
case bool/2x3+2x3-axis2
tol 0
in x0 bool 2,3 : 1 0 0 1 1 1
in x1 bool 2,3 : 1 0 1 1 0 0
arg axis int 2
out bool 2,3,2 : 1 1 0 0 0 1 1 1 1 0 1 0
case bool/rows
tol 0
in x0 bool 4 : 0 1 0 0
in x1 bool 4 : 0 0 1 0
in x2 bool 4 : 0 1 0 0
arg axis int 0
out bool 3,4 : 0 1 0 0 0 0 1 0 0 1 0 0
case int8/2x3+2x3-axis0
tol 0
in x0 int8 2,3 : 127 -128 23 19 73 -99
in x1 int8 2,3 : 127 -128 19 65 -53 -84
arg axis int 0
out int8 2,2,3 : 127 -128 23 19 73 -99 127 -128 19 65 -53 -84
case int8/2x3+2x3-axis1
tol 0
in x0 int8 2,3 : 127 -128 23 19 73 -99
in x1 int8 2,3 : 127 -128 19 65 -53 -84
arg axis int 1
out int8 2,2,3 : 127 -128 23 127 -128 19 19 73 -99 65 -53 -84
case int8/2x3+2x3-axis-1
tol 0
in x0 int8 2,3 : 127 -128 23 19 73 -99
in x1 int8 2,3 : 127 -128 19 65 -53 -84
arg axis int -1
out int8 2,3,2 : 127 127 -128 -128 23 19 19 65 73 -53 -99 -84
case int8/2x3+2x3-axis-2
tol 0
in x0 int8 2,3 : 127 -128 23 19 73 -99
in x1 int8 2,3 : 127 -128 19 65 -53 -84
arg axis int -2
out int8 2,2,3 : 127 -128 23 127 -128 19 19 73 -99 65 -53 -84
case int8/2x3+2x3-axis2
tol 0
in x0 int8 2,3 : 127 -128 23 19 73 -99
in x1 int8 2,3 : 127 -128 19 65 -53 -84
arg axis int 2
out int8 2,3,2 : 127 127 -128 -128 23 19 19 65 73 -53 -99 -84
case int8/rows
tol 0
in x0 int8 4 : 127 -128 -3 20
in x1 int8 4 : 20 -3 -128 127
in x2 int8 4 : 127 -128 -3 20
arg axis int 0
out int8 3,4 : 127 -128 -3 20 20 -3 -128 127 127 -128 -3 20
case int64/2x3+2x3-axis0
tol 0
in x0 int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
in x1 int64 2,3 : 9223372036854775807 -9223372036854775808 -58 -4 83 -74
arg axis int 0
out int64 2,2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12 9223372036854775807 -9223372036854775808 -58 -4 83 -74
case int64/2x3+2x3-axis1
tol 0
in x0 int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
in x1 int64 2,3 : 9223372036854775807 -9223372036854775808 -58 -4 83 -74
arg axis int 1
out int64 2,2,3 : 9223372036854775807 -9223372036854775808 -15 9223372036854775807 -9223372036854775808 -58 37 -76 12 -4 83 -74
case int64/2x3+2x3-axis-1
tol 0
in x0 int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
in x1 int64 2,3 : 9223372036854775807 -9223372036854775808 -58 -4 83 -74
arg axis int -1
out int64 2,3,2 : 9223372036854775807 9223372036854775807 -9223372036854775808 -9223372036854775808 -15 -58 37 -4 -76 83 12 -74
case int64/2x3+2x3-axis-2
tol 0
in x0 int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
in x1 int64 2,3 : 9223372036854775807 -9223372036854775808 -58 -4 83 -74
arg axis int -2
out int64 2,2,3 : 9223372036854775807 -9223372036854775808 -15 9223372036854775807 -9223372036854775808 -58 37 -76 12 -4 83 -74
case int64/2x3+2x3-axis2
tol 0
in x0 int64 2,3 : 9223372036854775807 -9223372036854775808 -15 37 -76 12
in x1 int64 2,3 : 9223372036854775807 -9223372036854775808 -58 -4 83 -74
arg axis int 2
out int64 2,3,2 : 9223372036854775807 9223372036854775807 -9223372036854775808 -9223372036854775808 -15 -58 37 -4 -76 83 12 -74
case int64/rows
tol 0
in x0 int64 4 : 9223372036854775807 -9223372036854775808 86 -17
in x1 int64 4 : -17 86 -9223372036854775808 9223372036854775807
in x2 int64 4 : 9223372036854775807 -9223372036854775808 86 -17
arg axis int 0
out int64 3,4 : 9223372036854775807 -9223372036854775808 86 -17 -17 86 -9223372036854775808 9223372036854775807 9223372036854775807 -9223372036854775808 86 -17
case uint8/2x3+2x3-axis0
tol 0
in x0 uint8 2,3 : 255 0 53 39 5 34
in x1 uint8 2,3 : 255 0 100 52 75 81
arg axis int 0
out uint8 2,2,3 : 255 0 53 39 5 34 255 0 100 52 75 81
case uint8/2x3+2x3-axis1
tol 0
in x0 uint8 2,3 : 255 0 53 39 5 34
in x1 uint8 2,3 : 255 0 100 52 75 81
arg axis int 1
out uint8 2,2,3 : 255 0 53 255 0 100 39 5 34 52 75 81
case uint8/2x3+2x3-axis-1
tol 0
in x0 uint8 2,3 : 255 0 53 39 5 34
in x1 uint8 2,3 : 255 0 100 52 75 81
arg axis int -1
out uint8 2,3,2 : 255 255 0 0 53 100 39 52 5 75 34 81
case uint8/2x3+2x3-axis-2
tol 0
in x0 uint8 2,3 : 255 0 53 39 5 34
in x1 uint8 2,3 : 255 0 100 52 75 81
arg axis int -2
out uint8 2,2,3 : 255 0 53 255 0 100 39 5 34 52 75 81
case uint8/2x3+2x3-axis2
tol 0
in x0 uint8 2,3 : 255 0 53 39 5 34
in x1 uint8 2,3 : 255 0 100 52 75 81
arg axis int 2
out uint8 2,3,2 : 255 255 0 0 53 100 39 52 5 75 34 81
case uint8/rows
tol 0
in x0 uint8 4 : 255 0 54 17
in x1 uint8 4 : 17 54 0 255
in x2 uint8 4 : 255 0 54 17
arg axis int 0
out uint8 3,4 : 255 0 54 17 17 54 0 255 255 0 54 17
case uint64/2x3+2x3-axis0
tol 0
in x0 uint64 2,3 : 18446744073709551615 0 67 1 77 85
in x1 uint64 2,3 : 18446744073709551615 0 90 72 10 39
arg axis int 0
out uint64 2,2,3 : 18446744073709551615 0 67 1 77 85 18446744073709551615 0 90 72 10 39
case uint64/2x3+2x3-axis1
tol 0
in x0 uint64 2,3 : 18446744073709551615 0 67 1 77 85
in x1 uint64 2,3 : 18446744073709551615 0 90 72 10 39
arg axis int 1
out uint64 2,2,3 : 18446744073709551615 0 67 18446744073709551615 0 90 1 77 85 72 10 39
case uint64/2x3+2x3-axis-1
tol 0
in x0 uint64 2,3 : 18446744073709551615 0 67 1 77 85
in x1 uint64 2,3 : 18446744073709551615 0 90 72 10 39
arg axis int -1
out uint64 2,3,2 : 18446744073709551615 18446744073709551615 0 0 67 90 1 72 77 10 85 39
case uint64/2x3+2x3-axis-2
tol 0
in x0 uint64 2,3 : 18446744073709551615 0 67 1 77 85
in x1 uint64 2,3 : 18446744073709551615 0 90 72 10 39
arg axis int -2
out uint64 2,2,3 : 18446744073709551615 0 67 18446744073709551615 0 90 1 77 85 72 10 39
case uint64/2x3+2x3-axis2
tol 0
in x0 uint64 2,3 : 18446744073709551615 0 67 1 77 85
in x1 uint64 2,3 : 18446744073709551615 0 90 72 10 39
arg axis int 2
out uint64 2,3,2 : 18446744073709551615 18446744073709551615 0 0 67 90 1 72 77 10 85 39
case uint64/rows
tol 0
in x0 uint64 4 : 18446744073709551615 0 33 82
in x1 uint64 4 : 82 33 0 18446744073709551615
in x2 uint64 4 : 18446744073709551615 0 33 82
arg axis int 0
out uint64 3,4 : 18446744073709551615 0 33 82 82 33 0 18446744073709551615 18446744073709551615 0 33 82
case float32/2x3+2x3-axis0
tol 0
in x0 float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
in x1 float32 2,3 : 3ff923e9 3ee04c2f bfaaf0a4 bffa59c1 be4489bc 3f9e4ca3
arg axis int 0
out float32 2,2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47 3ff923e9 3ee04c2f bfaaf0a4 bffa59c1 be4489bc 3f9e4ca3
case float32/2x3+2x3-axis1
tol 0
in x0 float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
in x1 float32 2,3 : 3ff923e9 3ee04c2f bfaaf0a4 bffa59c1 be4489bc 3f9e4ca3
arg axis int 1
out float32 2,2,3 : beeec1c3 3e827051 be092e01 3ff923e9 3ee04c2f bfaaf0a4 3ff8cf07 bf47e1d5 3f519a47 bffa59c1 be4489bc 3f9e4ca3
case float32/2x3+2x3-axis-1
tol 0
in x0 float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
in x1 float32 2,3 : 3ff923e9 3ee04c2f bfaaf0a4 bffa59c1 be4489bc 3f9e4ca3
arg axis int -1
out float32 2,3,2 : beeec1c3 3ff923e9 3e827051 3ee04c2f be092e01 bfaaf0a4 3ff8cf07 bffa59c1 bf47e1d5 be4489bc 3f519a47 3f9e4ca3
case float32/2x3+2x3-axis-2
tol 0
in x0 float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
in x1 float32 2,3 : 3ff923e9 3ee04c2f bfaaf0a4 bffa59c1 be4489bc 3f9e4ca3
arg axis int -2
out float32 2,2,3 : beeec1c3 3e827051 be092e01 3ff923e9 3ee04c2f bfaaf0a4 3ff8cf07 bf47e1d5 3f519a47 bffa59c1 be4489bc 3f9e4ca3
case float32/2x3+2x3-axis2
tol 0
in x0 float32 2,3 : beeec1c3 3e827051 be092e01 3ff8cf07 bf47e1d5 3f519a47
in x1 float32 2,3 : 3ff923e9 3ee04c2f bfaaf0a4 bffa59c1 be4489bc 3f9e4ca3
arg axis int 2
out float32 2,3,2 : beeec1c3 3ff923e9 3e827051 3ee04c2f be092e01 bfaaf0a4 3ff8cf07 bffa59c1 bf47e1d5 be4489bc 3f519a47 3f9e4ca3
case float32/rows
tol 0
in x0 float32 4 : 3f9c8420 3ecd15a1 3f8da70f 3e3a8df1
in x1 float32 4 : 3e3a8df1 3f8da70f 3ecd15a1 3f9c8420
in x2 float32 4 : 3f9c8420 3ecd15a1 3f8da70f 3e3a8df1
arg axis int 0
out float32 3,4 : 3f9c8420 3ecd15a1 3f8da70f 3e3a8df1 3e3a8df1 3f8da70f 3ecd15a1 3f9c8420 3f9c8420 3ecd15a1 3f8da70f 3e3a8df1
case float64/2x3+2x3-axis0
tol 0
in x0 float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
in x1 float64 2,3 : bfe429165e7d14f8 bfcc49e2db6fa3d0 3fc37f74589ffac0 bfdea9a7f9cb8b50 3fee2ecf6f6320d4 3ff360508c37b5ba
arg axis int 0
out float64 2,2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538 bfe429165e7d14f8 bfcc49e2db6fa3d0 3fc37f74589ffac0 bfdea9a7f9cb8b50 3fee2ecf6f6320d4 3ff360508c37b5ba
case float64/2x3+2x3-axis1
tol 0
in x0 float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
in x1 float64 2,3 : bfe429165e7d14f8 bfcc49e2db6fa3d0 3fc37f74589ffac0 bfdea9a7f9cb8b50 3fee2ecf6f6320d4 3ff360508c37b5ba
arg axis int 1
out float64 2,2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bfe429165e7d14f8 bfcc49e2db6fa3d0 3fc37f74589ffac0 bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538 bfdea9a7f9cb8b50 3fee2ecf6f6320d4 3ff360508c37b5ba
case float64/2x3+2x3-axis-1
tol 0
in x0 float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
in x1 float64 2,3 : bfe429165e7d14f8 bfcc49e2db6fa3d0 3fc37f74589ffac0 bfdea9a7f9cb8b50 3fee2ecf6f6320d4 3ff360508c37b5ba
arg axis int -1
out float64 2,3,2 : 3ff1b0afc9c3002a bfe429165e7d14f8 bfaec44533e326c0 bfcc49e2db6fa3d0 bfeb49aa6bf4959c 3fc37f74589ffac0 bffdd2b59bcaee46 bfdea9a7f9cb8b50 bfe21daab94108ac 3fee2ecf6f6320d4 bfffc27f239c3538 3ff360508c37b5ba
case float64/2x3+2x3-axis-2
tol 0
in x0 float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
in x1 float64 2,3 : bfe429165e7d14f8 bfcc49e2db6fa3d0 3fc37f74589ffac0 bfdea9a7f9cb8b50 3fee2ecf6f6320d4 3ff360508c37b5ba
arg axis int -2
out float64 2,2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bfe429165e7d14f8 bfcc49e2db6fa3d0 3fc37f74589ffac0 bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538 bfdea9a7f9cb8b50 3fee2ecf6f6320d4 3ff360508c37b5ba
case float64/2x3+2x3-axis2
tol 0
in x0 float64 2,3 : 3ff1b0afc9c3002a bfaec44533e326c0 bfeb49aa6bf4959c bffdd2b59bcaee46 bfe21daab94108ac bfffc27f239c3538
in x1 float64 2,3 : bfe429165e7d14f8 bfcc49e2db6fa3d0 3fc37f74589ffac0 bfdea9a7f9cb8b50 3fee2ecf6f6320d4 3ff360508c37b5ba
arg axis int 2
out float64 2,3,2 : 3ff1b0afc9c3002a bfe429165e7d14f8 bfaec44533e326c0 bfcc49e2db6fa3d0 bfeb49aa6bf4959c 3fc37f74589ffac0 bffdd2b59bcaee46 bfdea9a7f9cb8b50 bfe21daab94108ac 3fee2ecf6f6320d4 bfffc27f239c3538 3ff360508c37b5ba
case float64/rows
tol 0
in x0 float64 4 : bfbb6c3af869bfa0 bfe2cbd798b642c4 bff1a656b0966a70 bff8bc86bcfb7aaa
in x1 float64 4 : bff8bc86bcfb7aaa bff1a656b0966a70 bfe2cbd798b642c4 bfbb6c3af869bfa0
in x2 float64 4 : bfbb6c3af869bfa0 bfe2cbd798b642c4 bff1a656b0966a70 bff8bc86bcfb7aaa
arg axis int 0
out float64 3,4 : bfbb6c3af869bfa0 bfe2cbd798b642c4 bff1a656b0966a70 bff8bc86bcfb7aaa bff8bc86bcfb7aaa bff1a656b0966a70 bfe2cbd798b642c4 bfbb6c3af869bfa0 bfbb6c3af869bfa0 bfe2cbd798b642c4 bff1a656b0966a70 bff8bc86bcfb7aaa
case mixed/int8+float32
tol 0
in x0 int8 3 : 127 -128 -81
in x1 float32 3 : 3f12d38d 3d464c01 3fb47f0a
arg axis int 0
out float32 2,3 : 42fe0000 c3000000 c2a20000 3f12d38d 3d464c01 3fb47f0a
case complex128/2x3+2x3/axis-1
tol 0
in x0 complex128 2,3 : bffbb3ded8250720 bfb4387003a9f1c0 bfd2c5707d619f60 3ff6483b47d2d026 3ff7730ce7ca1724 3ffc94abba983dc4 bffd87f72d2a92f8 3fe799bc352abb4c 3ff8b0fb72aef8f8 bff388c1e5abb5f6 bfe848012036f2a0 bffdafadab34acac
in x1 complex128 2,3 : 3fddece229b714f0 bff3c2c4116c305e bfed133e1840c7ec 3ff7ef25d5308876 3ff33580a534f66c 3ff3fac34ce8af8e 3ffc26330935ef3a bff809913a729ab2 bfed4125092b0b5c 3fdaec5a2f39ad50 3ff1fe103e096484 bfe72e221cc88774
arg axis int 1
out complex128 2,2,3 : bffbb3ded8250720 bfb4387003a9f1c0 bfd2c5707d619f60 3ff6483b47d2d026 3ff7730ce7ca1724 3ffc94abba983dc4 3fddece229b714f0 bff3c2c4116c305e bfed133e1840c7ec 3ff7ef25d5308876 3ff33580a534f66c 3ff3fac34ce8af8e bffd87f72d2a92f8 3fe799bc352abb4c 3ff8b0fb72aef8f8 bff388c1e5abb5f6 bfe848012036f2a0 bffdafadab34acac 3ffc26330935ef3a bff809913a729ab2 bfed4125092b0b5c 3fdaec5a2f39ad50 3ff1fe103e096484 bfe72e221cc88774
case complex64/2x3+2x3/axis-1
tol 0
in x0 complex64 2,3 : 3f45943d bfe304e0 3fd52be5 3d1c839f bf1a8612 3f4e8008 3f366da3 bfc54d12 3e8f2a13 be4d99c6 3f9171c7 bf60ae70
in x1 complex64 2,3 : 3f4473a0 3fca03f0 bf0cdbea 3ff1a38d beb8878b 3fee27b8 bfd8f018 3f45746a bea3716f 3f77f3e3 be247733 3f2fe2be
arg axis int 1
out complex64 2,2,3 : 3f45943d bfe304e0 3fd52be5 3d1c839f bf1a8612 3f4e8008 3f4473a0 3fca03f0 bf0cdbea 3ff1a38d beb8878b 3fee27b8 3f366da3 bfc54d12 3e8f2a13 be4d99c6 3f9171c7 bf60ae70 bfd8f018 3f45746a bea3716f 3f77f3e3 be247733 3f2fe2be
"""
