## NumPy's values for `ifftshift`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const ifftshiftCases* = """
nimarray-reference 1
numpy 2.5.5
function ifftshift
case float64/1/axes-all
tol 0
in x float64 1 : 3fe05759cce61e64
arg axes none
out float64 1 : 3fe05759cce61e64
case float64/1/axes-axis0
tol 0
in x float64 1 : 3fe05759cce61e64
arg axes int 0
out float64 1 : 3fe05759cce61e64
case float64/1/axes-axis-1
tol 0
in x float64 1 : 3fe05759cce61e64
arg axes int -1
out float64 1 : 3fe05759cce61e64
case float64/1/axes-axes0
tol 0
in x float64 1 : 3fe05759cce61e64
arg axes ints 0
out float64 1 : 3fe05759cce61e64
case float64/4/axes-all
tol 0
in x float64 4 : 3fd891dd426b1860 bfb301c3f04db3c0 3fe154c1c2a80db0 bffe2344d4e3fce6
arg axes none
out float64 4 : 3fe154c1c2a80db0 bffe2344d4e3fce6 3fd891dd426b1860 bfb301c3f04db3c0
case float64/4/axes-axis0
tol 0
in x float64 4 : 3fd891dd426b1860 bfb301c3f04db3c0 3fe154c1c2a80db0 bffe2344d4e3fce6
arg axes int 0
out float64 4 : 3fe154c1c2a80db0 bffe2344d4e3fce6 3fd891dd426b1860 bfb301c3f04db3c0
case float64/4/axes-axis-1
tol 0
in x float64 4 : 3fd891dd426b1860 bfb301c3f04db3c0 3fe154c1c2a80db0 bffe2344d4e3fce6
arg axes int -1
out float64 4 : 3fe154c1c2a80db0 bffe2344d4e3fce6 3fd891dd426b1860 bfb301c3f04db3c0
case float64/4/axes-axes0
tol 0
in x float64 4 : 3fd891dd426b1860 bfb301c3f04db3c0 3fe154c1c2a80db0 bffe2344d4e3fce6
arg axes ints 0
out float64 4 : 3fe154c1c2a80db0 bffe2344d4e3fce6 3fd891dd426b1860 bfb301c3f04db3c0
case float64/5/axes-all
tol 0
in x float64 5 : bff79e58ec1af154 bff34dffcd99b0d2 bfcfd92cf1477a60 bff4c35f09bca928 3fc67373ecd0b560
arg axes none
out float64 5 : bfcfd92cf1477a60 bff4c35f09bca928 3fc67373ecd0b560 bff79e58ec1af154 bff34dffcd99b0d2
case float64/5/axes-axis0
tol 0
in x float64 5 : bff79e58ec1af154 bff34dffcd99b0d2 bfcfd92cf1477a60 bff4c35f09bca928 3fc67373ecd0b560
arg axes int 0
out float64 5 : bfcfd92cf1477a60 bff4c35f09bca928 3fc67373ecd0b560 bff79e58ec1af154 bff34dffcd99b0d2
case float64/5/axes-axis-1
tol 0
in x float64 5 : bff79e58ec1af154 bff34dffcd99b0d2 bfcfd92cf1477a60 bff4c35f09bca928 3fc67373ecd0b560
arg axes int -1
out float64 5 : bfcfd92cf1477a60 bff4c35f09bca928 3fc67373ecd0b560 bff79e58ec1af154 bff34dffcd99b0d2
case float64/5/axes-axes0
tol 0
in x float64 5 : bff79e58ec1af154 bff34dffcd99b0d2 bfcfd92cf1477a60 bff4c35f09bca928 3fc67373ecd0b560
arg axes ints 0
out float64 5 : bfcfd92cf1477a60 bff4c35f09bca928 3fc67373ecd0b560 bff79e58ec1af154 bff34dffcd99b0d2
case float64/3x4/axes-all
tol 0
in x float64 3,4 : 3fd5e6b280c686f8 bfdb9124d3cd9640 bfa5c67e91fa58c0 3ff8dc95466d1694 bfb703a9d684e300 3ff3ec7404429506 bfdcc69f11e3dcb0 bff27a7232004880 bffe3904506eec3e 3ff3f12351759e9e bff7e8c0dd8438ee bffdd32a082df186
arg axes none
out float64 3,4 : bfdcc69f11e3dcb0 bff27a7232004880 bfb703a9d684e300 3ff3ec7404429506 bff7e8c0dd8438ee bffdd32a082df186 bffe3904506eec3e 3ff3f12351759e9e bfa5c67e91fa58c0 3ff8dc95466d1694 3fd5e6b280c686f8 bfdb9124d3cd9640
case float64/3x4/axes-axis0
tol 0
in x float64 3,4 : 3fd5e6b280c686f8 bfdb9124d3cd9640 bfa5c67e91fa58c0 3ff8dc95466d1694 bfb703a9d684e300 3ff3ec7404429506 bfdcc69f11e3dcb0 bff27a7232004880 bffe3904506eec3e 3ff3f12351759e9e bff7e8c0dd8438ee bffdd32a082df186
arg axes int 0
out float64 3,4 : bfb703a9d684e300 3ff3ec7404429506 bfdcc69f11e3dcb0 bff27a7232004880 bffe3904506eec3e 3ff3f12351759e9e bff7e8c0dd8438ee bffdd32a082df186 3fd5e6b280c686f8 bfdb9124d3cd9640 bfa5c67e91fa58c0 3ff8dc95466d1694
case float64/3x4/axes-axis-1
tol 0
in x float64 3,4 : 3fd5e6b280c686f8 bfdb9124d3cd9640 bfa5c67e91fa58c0 3ff8dc95466d1694 bfb703a9d684e300 3ff3ec7404429506 bfdcc69f11e3dcb0 bff27a7232004880 bffe3904506eec3e 3ff3f12351759e9e bff7e8c0dd8438ee bffdd32a082df186
arg axes int -1
out float64 3,4 : bfa5c67e91fa58c0 3ff8dc95466d1694 3fd5e6b280c686f8 bfdb9124d3cd9640 bfdcc69f11e3dcb0 bff27a7232004880 bfb703a9d684e300 3ff3ec7404429506 bff7e8c0dd8438ee bffdd32a082df186 bffe3904506eec3e 3ff3f12351759e9e
case float64/3x4/axes-axes0
tol 0
in x float64 3,4 : 3fd5e6b280c686f8 bfdb9124d3cd9640 bfa5c67e91fa58c0 3ff8dc95466d1694 bfb703a9d684e300 3ff3ec7404429506 bfdcc69f11e3dcb0 bff27a7232004880 bffe3904506eec3e 3ff3f12351759e9e bff7e8c0dd8438ee bffdd32a082df186
arg axes ints 0
out float64 3,4 : bfb703a9d684e300 3ff3ec7404429506 bfdcc69f11e3dcb0 bff27a7232004880 bffe3904506eec3e 3ff3f12351759e9e bff7e8c0dd8438ee bffdd32a082df186 3fd5e6b280c686f8 bfdb9124d3cd9640 bfa5c67e91fa58c0 3ff8dc95466d1694
case float64/3x4/axes-axes0+1
tol 0
in x float64 3,4 : 3fd5e6b280c686f8 bfdb9124d3cd9640 bfa5c67e91fa58c0 3ff8dc95466d1694 bfb703a9d684e300 3ff3ec7404429506 bfdcc69f11e3dcb0 bff27a7232004880 bffe3904506eec3e 3ff3f12351759e9e bff7e8c0dd8438ee bffdd32a082df186
arg axes ints 0,1
out float64 3,4 : bfdcc69f11e3dcb0 bff27a7232004880 bfb703a9d684e300 3ff3ec7404429506 bff7e8c0dd8438ee bffdd32a082df186 bffe3904506eec3e 3ff3f12351759e9e bfa5c67e91fa58c0 3ff8dc95466d1694 3fd5e6b280c686f8 bfdb9124d3cd9640
case float64/2x3x5/axes-all
tol 0
in x float64 2,3,5 : 3fecdb5175115784 bff2c1818a0c9456 bfe5a49f7c4da2cc 3ff3e6af94db60ac 3f72c2ec4f157400 3ff0af9276926b36 3fc4b31072d7ac40 3fb8ed8fe23045e0 3fd66e245a4eba80 3fefb6f269dfe20c 3fb7dff6c0f4cb60 bffb514948bfbe24 3ff44ef8876cc572 3ff9730a2873e3ee 3ff86f70dcc6719e bffe657572639a4a 3ff62855f5db9388 3fd14204094ab018 bfe647b09fb6262c 3fd6166736090580 bffce54a1bdf0768 3fc538619fe0eb40 bff07c458f6a502c bfd4a67a6ab729e8 3fdb9ade76007348 3fb7ff2c73ae1560 3fe9af53d32c8da4 bfea5e68e5f0d9e0 bff8ab4706c6977e bfed55c81389bea4
arg axes none
out float64 2,3,5 : bff07c458f6a502c bfd4a67a6ab729e8 3fdb9ade76007348 bffce54a1bdf0768 3fc538619fe0eb40 bfea5e68e5f0d9e0 bff8ab4706c6977e bfed55c81389bea4 3fb7ff2c73ae1560 3fe9af53d32c8da4 3fd14204094ab018 bfe647b09fb6262c 3fd6166736090580 bffe657572639a4a 3ff62855f5db9388 3fb8ed8fe23045e0 3fd66e245a4eba80 3fefb6f269dfe20c 3ff0af9276926b36 3fc4b31072d7ac40 3ff44ef8876cc572 3ff9730a2873e3ee 3ff86f70dcc6719e 3fb7dff6c0f4cb60 bffb514948bfbe24 bfe5a49f7c4da2cc 3ff3e6af94db60ac 3f72c2ec4f157400 3fecdb5175115784 bff2c1818a0c9456
case float64/2x3x5/axes-axis0
tol 0
in x float64 2,3,5 : 3fecdb5175115784 bff2c1818a0c9456 bfe5a49f7c4da2cc 3ff3e6af94db60ac 3f72c2ec4f157400 3ff0af9276926b36 3fc4b31072d7ac40 3fb8ed8fe23045e0 3fd66e245a4eba80 3fefb6f269dfe20c 3fb7dff6c0f4cb60 bffb514948bfbe24 3ff44ef8876cc572 3ff9730a2873e3ee 3ff86f70dcc6719e bffe657572639a4a 3ff62855f5db9388 3fd14204094ab018 bfe647b09fb6262c 3fd6166736090580 bffce54a1bdf0768 3fc538619fe0eb40 bff07c458f6a502c bfd4a67a6ab729e8 3fdb9ade76007348 3fb7ff2c73ae1560 3fe9af53d32c8da4 bfea5e68e5f0d9e0 bff8ab4706c6977e bfed55c81389bea4
arg axes int 0
out float64 2,3,5 : bffe657572639a4a 3ff62855f5db9388 3fd14204094ab018 bfe647b09fb6262c 3fd6166736090580 bffce54a1bdf0768 3fc538619fe0eb40 bff07c458f6a502c bfd4a67a6ab729e8 3fdb9ade76007348 3fb7ff2c73ae1560 3fe9af53d32c8da4 bfea5e68e5f0d9e0 bff8ab4706c6977e bfed55c81389bea4 3fecdb5175115784 bff2c1818a0c9456 bfe5a49f7c4da2cc 3ff3e6af94db60ac 3f72c2ec4f157400 3ff0af9276926b36 3fc4b31072d7ac40 3fb8ed8fe23045e0 3fd66e245a4eba80 3fefb6f269dfe20c 3fb7dff6c0f4cb60 bffb514948bfbe24 3ff44ef8876cc572 3ff9730a2873e3ee 3ff86f70dcc6719e
case float64/2x3x5/axes-axis-1
tol 0
in x float64 2,3,5 : 3fecdb5175115784 bff2c1818a0c9456 bfe5a49f7c4da2cc 3ff3e6af94db60ac 3f72c2ec4f157400 3ff0af9276926b36 3fc4b31072d7ac40 3fb8ed8fe23045e0 3fd66e245a4eba80 3fefb6f269dfe20c 3fb7dff6c0f4cb60 bffb514948bfbe24 3ff44ef8876cc572 3ff9730a2873e3ee 3ff86f70dcc6719e bffe657572639a4a 3ff62855f5db9388 3fd14204094ab018 bfe647b09fb6262c 3fd6166736090580 bffce54a1bdf0768 3fc538619fe0eb40 bff07c458f6a502c bfd4a67a6ab729e8 3fdb9ade76007348 3fb7ff2c73ae1560 3fe9af53d32c8da4 bfea5e68e5f0d9e0 bff8ab4706c6977e bfed55c81389bea4
arg axes int -1
out float64 2,3,5 : bfe5a49f7c4da2cc 3ff3e6af94db60ac 3f72c2ec4f157400 3fecdb5175115784 bff2c1818a0c9456 3fb8ed8fe23045e0 3fd66e245a4eba80 3fefb6f269dfe20c 3ff0af9276926b36 3fc4b31072d7ac40 3ff44ef8876cc572 3ff9730a2873e3ee 3ff86f70dcc6719e 3fb7dff6c0f4cb60 bffb514948bfbe24 3fd14204094ab018 bfe647b09fb6262c 3fd6166736090580 bffe657572639a4a 3ff62855f5db9388 bff07c458f6a502c bfd4a67a6ab729e8 3fdb9ade76007348 bffce54a1bdf0768 3fc538619fe0eb40 bfea5e68e5f0d9e0 bff8ab4706c6977e bfed55c81389bea4 3fb7ff2c73ae1560 3fe9af53d32c8da4
case float64/2x3x5/axes-axes0
tol 0
in x float64 2,3,5 : 3fecdb5175115784 bff2c1818a0c9456 bfe5a49f7c4da2cc 3ff3e6af94db60ac 3f72c2ec4f157400 3ff0af9276926b36 3fc4b31072d7ac40 3fb8ed8fe23045e0 3fd66e245a4eba80 3fefb6f269dfe20c 3fb7dff6c0f4cb60 bffb514948bfbe24 3ff44ef8876cc572 3ff9730a2873e3ee 3ff86f70dcc6719e bffe657572639a4a 3ff62855f5db9388 3fd14204094ab018 bfe647b09fb6262c 3fd6166736090580 bffce54a1bdf0768 3fc538619fe0eb40 bff07c458f6a502c bfd4a67a6ab729e8 3fdb9ade76007348 3fb7ff2c73ae1560 3fe9af53d32c8da4 bfea5e68e5f0d9e0 bff8ab4706c6977e bfed55c81389bea4
arg axes ints 0
out float64 2,3,5 : bffe657572639a4a 3ff62855f5db9388 3fd14204094ab018 bfe647b09fb6262c 3fd6166736090580 bffce54a1bdf0768 3fc538619fe0eb40 bff07c458f6a502c bfd4a67a6ab729e8 3fdb9ade76007348 3fb7ff2c73ae1560 3fe9af53d32c8da4 bfea5e68e5f0d9e0 bff8ab4706c6977e bfed55c81389bea4 3fecdb5175115784 bff2c1818a0c9456 bfe5a49f7c4da2cc 3ff3e6af94db60ac 3f72c2ec4f157400 3ff0af9276926b36 3fc4b31072d7ac40 3fb8ed8fe23045e0 3fd66e245a4eba80 3fefb6f269dfe20c 3fb7dff6c0f4cb60 bffb514948bfbe24 3ff44ef8876cc572 3ff9730a2873e3ee 3ff86f70dcc6719e
case float64/2x3x5/axes-axes0+1
tol 0
in x float64 2,3,5 : 3fecdb5175115784 bff2c1818a0c9456 bfe5a49f7c4da2cc 3ff3e6af94db60ac 3f72c2ec4f157400 3ff0af9276926b36 3fc4b31072d7ac40 3fb8ed8fe23045e0 3fd66e245a4eba80 3fefb6f269dfe20c 3fb7dff6c0f4cb60 bffb514948bfbe24 3ff44ef8876cc572 3ff9730a2873e3ee 3ff86f70dcc6719e bffe657572639a4a 3ff62855f5db9388 3fd14204094ab018 bfe647b09fb6262c 3fd6166736090580 bffce54a1bdf0768 3fc538619fe0eb40 bff07c458f6a502c bfd4a67a6ab729e8 3fdb9ade76007348 3fb7ff2c73ae1560 3fe9af53d32c8da4 bfea5e68e5f0d9e0 bff8ab4706c6977e bfed55c81389bea4
arg axes ints 0,1
out float64 2,3,5 : bffce54a1bdf0768 3fc538619fe0eb40 bff07c458f6a502c bfd4a67a6ab729e8 3fdb9ade76007348 3fb7ff2c73ae1560 3fe9af53d32c8da4 bfea5e68e5f0d9e0 bff8ab4706c6977e bfed55c81389bea4 bffe657572639a4a 3ff62855f5db9388 3fd14204094ab018 bfe647b09fb6262c 3fd6166736090580 3ff0af9276926b36 3fc4b31072d7ac40 3fb8ed8fe23045e0 3fd66e245a4eba80 3fefb6f269dfe20c 3fb7dff6c0f4cb60 bffb514948bfbe24 3ff44ef8876cc572 3ff9730a2873e3ee 3ff86f70dcc6719e 3fecdb5175115784 bff2c1818a0c9456 bfe5a49f7c4da2cc 3ff3e6af94db60ac 3f72c2ec4f157400
case float64/2x3x5/axes-axes2+0
tol 0
in x float64 2,3,5 : 3fecdb5175115784 bff2c1818a0c9456 bfe5a49f7c4da2cc 3ff3e6af94db60ac 3f72c2ec4f157400 3ff0af9276926b36 3fc4b31072d7ac40 3fb8ed8fe23045e0 3fd66e245a4eba80 3fefb6f269dfe20c 3fb7dff6c0f4cb60 bffb514948bfbe24 3ff44ef8876cc572 3ff9730a2873e3ee 3ff86f70dcc6719e bffe657572639a4a 3ff62855f5db9388 3fd14204094ab018 bfe647b09fb6262c 3fd6166736090580 bffce54a1bdf0768 3fc538619fe0eb40 bff07c458f6a502c bfd4a67a6ab729e8 3fdb9ade76007348 3fb7ff2c73ae1560 3fe9af53d32c8da4 bfea5e68e5f0d9e0 bff8ab4706c6977e bfed55c81389bea4
arg axes ints 2,0
out float64 2,3,5 : 3fd14204094ab018 bfe647b09fb6262c 3fd6166736090580 bffe657572639a4a 3ff62855f5db9388 bff07c458f6a502c bfd4a67a6ab729e8 3fdb9ade76007348 bffce54a1bdf0768 3fc538619fe0eb40 bfea5e68e5f0d9e0 bff8ab4706c6977e bfed55c81389bea4 3fb7ff2c73ae1560 3fe9af53d32c8da4 bfe5a49f7c4da2cc 3ff3e6af94db60ac 3f72c2ec4f157400 3fecdb5175115784 bff2c1818a0c9456 3fb8ed8fe23045e0 3fd66e245a4eba80 3fefb6f269dfe20c 3ff0af9276926b36 3fc4b31072d7ac40 3ff44ef8876cc572 3ff9730a2873e3ee 3ff86f70dcc6719e 3fb7dff6c0f4cb60 bffb514948bfbe24
case float64/0x3/axes-all
tol 0
in x float64 0,3 :
arg axes none
out float64 0,3 :
case float64/0x3/axes-axis0
tol 0
in x float64 0,3 :
arg axes int 0
out float64 0,3 :
case float64/0x3/axes-axis-1
tol 0
in x float64 0,3 :
arg axes int -1
out float64 0,3 :
case float64/0x3/axes-axes0
tol 0
in x float64 0,3 :
arg axes ints 0
out float64 0,3 :
case float64/0x3/axes-axes0+1
tol 0
in x float64 0,3 :
arg axes ints 0,1
out float64 0,3 :
case int32/1/axes-all
tol 0
in x int32 1 : 2147483647
arg axes none
out int32 1 : 2147483647
case int32/1/axes-axis0
tol 0
in x int32 1 : 2147483647
arg axes int 0
out int32 1 : 2147483647
case int32/1/axes-axis-1
tol 0
in x int32 1 : 2147483647
arg axes int -1
out int32 1 : 2147483647
case int32/1/axes-axes0
tol 0
in x int32 1 : 2147483647
arg axes ints 0
out int32 1 : 2147483647
case int32/4/axes-all
tol 0
in x int32 4 : 2147483647 -2147483648 -87 51
arg axes none
out int32 4 : -87 51 2147483647 -2147483648
case int32/4/axes-axis0
tol 0
in x int32 4 : 2147483647 -2147483648 -87 51
arg axes int 0
out int32 4 : -87 51 2147483647 -2147483648
case int32/4/axes-axis-1
tol 0
in x int32 4 : 2147483647 -2147483648 -87 51
arg axes int -1
out int32 4 : -87 51 2147483647 -2147483648
case int32/4/axes-axes0
tol 0
in x int32 4 : 2147483647 -2147483648 -87 51
arg axes ints 0
out int32 4 : -87 51 2147483647 -2147483648
case int32/5/axes-all
tol 0
in x int32 5 : 2147483647 -2147483648 97 46 54
arg axes none
out int32 5 : 97 46 54 2147483647 -2147483648
case int32/5/axes-axis0
tol 0
in x int32 5 : 2147483647 -2147483648 97 46 54
arg axes int 0
out int32 5 : 97 46 54 2147483647 -2147483648
case int32/5/axes-axis-1
tol 0
in x int32 5 : 2147483647 -2147483648 97 46 54
arg axes int -1
out int32 5 : 97 46 54 2147483647 -2147483648
case int32/5/axes-axes0
tol 0
in x int32 5 : 2147483647 -2147483648 97 46 54
arg axes ints 0
out int32 5 : 97 46 54 2147483647 -2147483648
case int32/3x4/axes-all
tol 0
in x int32 3,4 : 2147483647 -2147483648 -37 -40 -26 -74 55 42 -71 -88 71 -65
arg axes none
out int32 3,4 : 55 42 -26 -74 71 -65 -71 -88 -37 -40 2147483647 -2147483648
case int32/3x4/axes-axis0
tol 0
in x int32 3,4 : 2147483647 -2147483648 -37 -40 -26 -74 55 42 -71 -88 71 -65
arg axes int 0
out int32 3,4 : -26 -74 55 42 -71 -88 71 -65 2147483647 -2147483648 -37 -40
case int32/3x4/axes-axis-1
tol 0
in x int32 3,4 : 2147483647 -2147483648 -37 -40 -26 -74 55 42 -71 -88 71 -65
arg axes int -1
out int32 3,4 : -37 -40 2147483647 -2147483648 55 42 -26 -74 71 -65 -71 -88
case int32/3x4/axes-axes0
tol 0
in x int32 3,4 : 2147483647 -2147483648 -37 -40 -26 -74 55 42 -71 -88 71 -65
arg axes ints 0
out int32 3,4 : -26 -74 55 42 -71 -88 71 -65 2147483647 -2147483648 -37 -40
case int32/3x4/axes-axes0+1
tol 0
in x int32 3,4 : 2147483647 -2147483648 -37 -40 -26 -74 55 42 -71 -88 71 -65
arg axes ints 0,1
out int32 3,4 : 55 42 -26 -74 71 -65 -71 -88 -37 -40 2147483647 -2147483648
case int32/2x3x5/axes-all
tol 0
in x int32 2,3,5 : 2147483647 -2147483648 -97 2 -6 60 85 46 -42 -55 -12 -50 62 47 -100 -10 81 97 18 -45 -67 -96 100 92 -30 -46 -88 35 -81 -91
arg axes none
out int32 2,3,5 : 100 92 -30 -67 -96 35 -81 -91 -46 -88 97 18 -45 -10 81 46 -42 -55 60 85 62 47 -100 -12 -50 -97 2 -6 2147483647 -2147483648
case int32/2x3x5/axes-axis0
tol 0
in x int32 2,3,5 : 2147483647 -2147483648 -97 2 -6 60 85 46 -42 -55 -12 -50 62 47 -100 -10 81 97 18 -45 -67 -96 100 92 -30 -46 -88 35 -81 -91
arg axes int 0
out int32 2,3,5 : -10 81 97 18 -45 -67 -96 100 92 -30 -46 -88 35 -81 -91 2147483647 -2147483648 -97 2 -6 60 85 46 -42 -55 -12 -50 62 47 -100
case int32/2x3x5/axes-axis-1
tol 0
in x int32 2,3,5 : 2147483647 -2147483648 -97 2 -6 60 85 46 -42 -55 -12 -50 62 47 -100 -10 81 97 18 -45 -67 -96 100 92 -30 -46 -88 35 -81 -91
arg axes int -1
out int32 2,3,5 : -97 2 -6 2147483647 -2147483648 46 -42 -55 60 85 62 47 -100 -12 -50 97 18 -45 -10 81 100 92 -30 -67 -96 35 -81 -91 -46 -88
case int32/2x3x5/axes-axes0
tol 0
in x int32 2,3,5 : 2147483647 -2147483648 -97 2 -6 60 85 46 -42 -55 -12 -50 62 47 -100 -10 81 97 18 -45 -67 -96 100 92 -30 -46 -88 35 -81 -91
arg axes ints 0
out int32 2,3,5 : -10 81 97 18 -45 -67 -96 100 92 -30 -46 -88 35 -81 -91 2147483647 -2147483648 -97 2 -6 60 85 46 -42 -55 -12 -50 62 47 -100
case int32/2x3x5/axes-axes0+1
tol 0
in x int32 2,3,5 : 2147483647 -2147483648 -97 2 -6 60 85 46 -42 -55 -12 -50 62 47 -100 -10 81 97 18 -45 -67 -96 100 92 -30 -46 -88 35 -81 -91
arg axes ints 0,1
out int32 2,3,5 : -67 -96 100 92 -30 -46 -88 35 -81 -91 -10 81 97 18 -45 60 85 46 -42 -55 -12 -50 62 47 -100 2147483647 -2147483648 -97 2 -6
case int32/2x3x5/axes-axes2+0
tol 0
in x int32 2,3,5 : 2147483647 -2147483648 -97 2 -6 60 85 46 -42 -55 -12 -50 62 47 -100 -10 81 97 18 -45 -67 -96 100 92 -30 -46 -88 35 -81 -91
arg axes ints 2,0
out int32 2,3,5 : 97 18 -45 -10 81 100 92 -30 -67 -96 35 -81 -91 -46 -88 -97 2 -6 2147483647 -2147483648 46 -42 -55 60 85 62 47 -100 -12 -50
case int32/0x3/axes-all
tol 0
in x int32 0,3 :
arg axes none
out int32 0,3 :
case int32/0x3/axes-axis0
tol 0
in x int32 0,3 :
arg axes int 0
out int32 0,3 :
case int32/0x3/axes-axis-1
tol 0
in x int32 0,3 :
arg axes int -1
out int32 0,3 :
case int32/0x3/axes-axes0
tol 0
in x int32 0,3 :
arg axes ints 0
out int32 0,3 :
case int32/0x3/axes-axes0+1
tol 0
in x int32 0,3 :
arg axes ints 0,1
out int32 0,3 :
case bool/1/axes-all
tol 0
in x bool 1 : 0
arg axes none
out bool 1 : 0
case bool/1/axes-axis0
tol 0
in x bool 1 : 0
arg axes int 0
out bool 1 : 0
case bool/1/axes-axis-1
tol 0
in x bool 1 : 0
arg axes int -1
out bool 1 : 0
case bool/1/axes-axes0
tol 0
in x bool 1 : 0
arg axes ints 0
out bool 1 : 0
case bool/4/axes-all
tol 0
in x bool 4 : 0 0 1 1
arg axes none
out bool 4 : 1 1 0 0
case bool/4/axes-axis0
tol 0
in x bool 4 : 0 0 1 1
arg axes int 0
out bool 4 : 1 1 0 0
case bool/4/axes-axis-1
tol 0
in x bool 4 : 0 0 1 1
arg axes int -1
out bool 4 : 1 1 0 0
case bool/4/axes-axes0
tol 0
in x bool 4 : 0 0 1 1
arg axes ints 0
out bool 4 : 1 1 0 0
case bool/5/axes-all
tol 0
in x bool 5 : 0 1 1 1 0
arg axes none
out bool 5 : 1 1 0 0 1
case bool/5/axes-axis0
tol 0
in x bool 5 : 0 1 1 1 0
arg axes int 0
out bool 5 : 1 1 0 0 1
case bool/5/axes-axis-1
tol 0
in x bool 5 : 0 1 1 1 0
arg axes int -1
out bool 5 : 1 1 0 0 1
case bool/5/axes-axes0
tol 0
in x bool 5 : 0 1 1 1 0
arg axes ints 0
out bool 5 : 1 1 0 0 1
case bool/3x4/axes-all
tol 0
in x bool 3,4 : 1 1 1 1 0 0 0 1 0 1 0 1
arg axes none
out bool 3,4 : 0 1 0 0 0 1 0 1 1 1 1 1
case bool/3x4/axes-axis0
tol 0
in x bool 3,4 : 1 1 1 1 0 0 0 1 0 1 0 1
arg axes int 0
out bool 3,4 : 0 0 0 1 0 1 0 1 1 1 1 1
case bool/3x4/axes-axis-1
tol 0
in x bool 3,4 : 1 1 1 1 0 0 0 1 0 1 0 1
arg axes int -1
out bool 3,4 : 1 1 1 1 0 1 0 0 0 1 0 1
case bool/3x4/axes-axes0
tol 0
in x bool 3,4 : 1 1 1 1 0 0 0 1 0 1 0 1
arg axes ints 0
out bool 3,4 : 0 0 0 1 0 1 0 1 1 1 1 1
case bool/3x4/axes-axes0+1
tol 0
in x bool 3,4 : 1 1 1 1 0 0 0 1 0 1 0 1
arg axes ints 0,1
out bool 3,4 : 0 1 0 0 0 1 0 1 1 1 1 1
case bool/2x3x5/axes-all
tol 0
in x bool 2,3,5 : 0 0 1 1 1 0 0 0 1 0 0 0 0 1 0 0 0 0 0 0 0 0 0 1 0 0 1 1 0 0
arg axes none
out bool 2,3,5 : 0 1 0 0 0 1 0 0 0 1 0 0 0 0 0 0 1 0 0 0 0 1 0 0 0 1 1 1 0 0
case bool/2x3x5/axes-axis0
tol 0
in x bool 2,3,5 : 0 0 1 1 1 0 0 0 1 0 0 0 0 1 0 0 0 0 0 0 0 0 0 1 0 0 1 1 0 0
arg axes int 0
out bool 2,3,5 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 0 0 0 1 1 1 0 0 0 1 0 0 0 0 1 0
case bool/2x3x5/axes-axis-1
tol 0
in x bool 2,3,5 : 0 0 1 1 1 0 0 0 1 0 0 0 0 1 0 0 0 0 0 0 0 0 0 1 0 0 1 1 0 0
arg axes int -1
out bool 2,3,5 : 1 1 1 0 0 0 1 0 0 0 0 1 0 0 0 0 0 0 0 0 0 1 0 0 0 1 0 0 0 1
case bool/2x3x5/axes-axes0
tol 0
in x bool 2,3,5 : 0 0 1 1 1 0 0 0 1 0 0 0 0 1 0 0 0 0 0 0 0 0 0 1 0 0 1 1 0 0
arg axes ints 0
out bool 2,3,5 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 0 0 0 1 1 1 0 0 0 1 0 0 0 0 1 0
case bool/2x3x5/axes-axes0+1
tol 0
in x bool 2,3,5 : 0 0 1 1 1 0 0 0 1 0 0 0 0 1 0 0 0 0 0 0 0 0 0 1 0 0 1 1 0 0
arg axes ints 0,1
out bool 2,3,5 : 0 0 0 1 0 0 1 1 0 0 0 0 0 0 0 0 0 0 1 0 0 0 0 1 0 0 0 1 1 1
case bool/2x3x5/axes-axes2+0
tol 0
in x bool 2,3,5 : 0 0 1 1 1 0 0 0 1 0 0 0 0 1 0 0 0 0 0 0 0 0 0 1 0 0 1 1 0 0
arg axes ints 2,0
out bool 2,3,5 : 0 0 0 0 0 0 1 0 0 0 1 0 0 0 1 1 1 1 0 0 0 1 0 0 0 0 1 0 0 0
case bool/0x3/axes-all
tol 0
in x bool 0,3 :
arg axes none
out bool 0,3 :
case bool/0x3/axes-axis0
tol 0
in x bool 0,3 :
arg axes int 0
out bool 0,3 :
case bool/0x3/axes-axis-1
tol 0
in x bool 0,3 :
arg axes int -1
out bool 0,3 :
case bool/0x3/axes-axes0
tol 0
in x bool 0,3 :
arg axes ints 0
out bool 0,3 :
case bool/0x3/axes-axes0+1
tol 0
in x bool 0,3 :
arg axes ints 0,1
out bool 0,3 :
case complex64/1/axes-all
tol 0
in x complex64 1 : 3fdc22d7 3e32665a
arg axes none
out complex64 1 : 3fdc22d7 3e32665a
case complex64/1/axes-axis0
tol 0
in x complex64 1 : 3fdc22d7 3e32665a
arg axes int 0
out complex64 1 : 3fdc22d7 3e32665a
case complex64/1/axes-axis-1
tol 0
in x complex64 1 : 3fdc22d7 3e32665a
arg axes int -1
out complex64 1 : 3fdc22d7 3e32665a
case complex64/1/axes-axes0
tol 0
in x complex64 1 : 3fdc22d7 3e32665a
arg axes ints 0
out complex64 1 : 3fdc22d7 3e32665a
case complex64/4/axes-all
tol 0
in x complex64 4 : 3f61b5e1 3ff998db 3f8ff1ce bf4b89a4 3ebb78bf 3c1ba59b 3fe1e32b 3fdcc4b5
arg axes none
out complex64 4 : 3ebb78bf 3c1ba59b 3fe1e32b 3fdcc4b5 3f61b5e1 3ff998db 3f8ff1ce bf4b89a4
case complex64/4/axes-axis0
tol 0
in x complex64 4 : 3f61b5e1 3ff998db 3f8ff1ce bf4b89a4 3ebb78bf 3c1ba59b 3fe1e32b 3fdcc4b5
arg axes int 0
out complex64 4 : 3ebb78bf 3c1ba59b 3fe1e32b 3fdcc4b5 3f61b5e1 3ff998db 3f8ff1ce bf4b89a4
case complex64/4/axes-axis-1
tol 0
in x complex64 4 : 3f61b5e1 3ff998db 3f8ff1ce bf4b89a4 3ebb78bf 3c1ba59b 3fe1e32b 3fdcc4b5
arg axes int -1
out complex64 4 : 3ebb78bf 3c1ba59b 3fe1e32b 3fdcc4b5 3f61b5e1 3ff998db 3f8ff1ce bf4b89a4
case complex64/4/axes-axes0
tol 0
in x complex64 4 : 3f61b5e1 3ff998db 3f8ff1ce bf4b89a4 3ebb78bf 3c1ba59b 3fe1e32b 3fdcc4b5
arg axes ints 0
out complex64 4 : 3ebb78bf 3c1ba59b 3fe1e32b 3fdcc4b5 3f61b5e1 3ff998db 3f8ff1ce bf4b89a4
case complex64/5/axes-all
tol 0
in x complex64 5 : bfa901c8 3f89d19a bf8bb71a bf972783 bf5bd405 bfd1a43a 3fc138ab bfea689a 3f0c5e26 3f0b3281
arg axes none
out complex64 5 : bf5bd405 bfd1a43a 3fc138ab bfea689a 3f0c5e26 3f0b3281 bfa901c8 3f89d19a bf8bb71a bf972783
case complex64/5/axes-axis0
tol 0
in x complex64 5 : bfa901c8 3f89d19a bf8bb71a bf972783 bf5bd405 bfd1a43a 3fc138ab bfea689a 3f0c5e26 3f0b3281
arg axes int 0
out complex64 5 : bf5bd405 bfd1a43a 3fc138ab bfea689a 3f0c5e26 3f0b3281 bfa901c8 3f89d19a bf8bb71a bf972783
case complex64/5/axes-axis-1
tol 0
in x complex64 5 : bfa901c8 3f89d19a bf8bb71a bf972783 bf5bd405 bfd1a43a 3fc138ab bfea689a 3f0c5e26 3f0b3281
arg axes int -1
out complex64 5 : bf5bd405 bfd1a43a 3fc138ab bfea689a 3f0c5e26 3f0b3281 bfa901c8 3f89d19a bf8bb71a bf972783
case complex64/5/axes-axes0
tol 0
in x complex64 5 : bfa901c8 3f89d19a bf8bb71a bf972783 bf5bd405 bfd1a43a 3fc138ab bfea689a 3f0c5e26 3f0b3281
arg axes ints 0
out complex64 5 : bf5bd405 bfd1a43a 3fc138ab bfea689a 3f0c5e26 3f0b3281 bfa901c8 3f89d19a bf8bb71a bf972783
case complex64/3x4/axes-all
tol 0
in x complex64 3,4 : bed5715a 3fa6e4af 3fcab9b7 befba523 bf17fa21 bf316c2f 3fd59f81 3fa4e245 bd961ec6 bfcaeb29 bf49f2e9 bf5bfec5 3ff85a69 3eae5e91 bf47a6eb 3fd661d5 be6c57f2 3f82b99e bffeda76 bf0037ea 3f592187 bfa517ea bef668bd bff3ba97
arg axes none
out complex64 3,4 : 3ff85a69 3eae5e91 bf47a6eb 3fd661d5 bd961ec6 bfcaeb29 bf49f2e9 bf5bfec5 3f592187 bfa517ea bef668bd bff3ba97 be6c57f2 3f82b99e bffeda76 bf0037ea bf17fa21 bf316c2f 3fd59f81 3fa4e245 bed5715a 3fa6e4af 3fcab9b7 befba523
case complex64/3x4/axes-axis0
tol 0
in x complex64 3,4 : bed5715a 3fa6e4af 3fcab9b7 befba523 bf17fa21 bf316c2f 3fd59f81 3fa4e245 bd961ec6 bfcaeb29 bf49f2e9 bf5bfec5 3ff85a69 3eae5e91 bf47a6eb 3fd661d5 be6c57f2 3f82b99e bffeda76 bf0037ea 3f592187 bfa517ea bef668bd bff3ba97
arg axes int 0
out complex64 3,4 : bd961ec6 bfcaeb29 bf49f2e9 bf5bfec5 3ff85a69 3eae5e91 bf47a6eb 3fd661d5 be6c57f2 3f82b99e bffeda76 bf0037ea 3f592187 bfa517ea bef668bd bff3ba97 bed5715a 3fa6e4af 3fcab9b7 befba523 bf17fa21 bf316c2f 3fd59f81 3fa4e245
case complex64/3x4/axes-axis-1
tol 0
in x complex64 3,4 : bed5715a 3fa6e4af 3fcab9b7 befba523 bf17fa21 bf316c2f 3fd59f81 3fa4e245 bd961ec6 bfcaeb29 bf49f2e9 bf5bfec5 3ff85a69 3eae5e91 bf47a6eb 3fd661d5 be6c57f2 3f82b99e bffeda76 bf0037ea 3f592187 bfa517ea bef668bd bff3ba97
arg axes int -1
out complex64 3,4 : bf17fa21 bf316c2f 3fd59f81 3fa4e245 bed5715a 3fa6e4af 3fcab9b7 befba523 3ff85a69 3eae5e91 bf47a6eb 3fd661d5 bd961ec6 bfcaeb29 bf49f2e9 bf5bfec5 3f592187 bfa517ea bef668bd bff3ba97 be6c57f2 3f82b99e bffeda76 bf0037ea
case complex64/3x4/axes-axes0
tol 0
in x complex64 3,4 : bed5715a 3fa6e4af 3fcab9b7 befba523 bf17fa21 bf316c2f 3fd59f81 3fa4e245 bd961ec6 bfcaeb29 bf49f2e9 bf5bfec5 3ff85a69 3eae5e91 bf47a6eb 3fd661d5 be6c57f2 3f82b99e bffeda76 bf0037ea 3f592187 bfa517ea bef668bd bff3ba97
arg axes ints 0
out complex64 3,4 : bd961ec6 bfcaeb29 bf49f2e9 bf5bfec5 3ff85a69 3eae5e91 bf47a6eb 3fd661d5 be6c57f2 3f82b99e bffeda76 bf0037ea 3f592187 bfa517ea bef668bd bff3ba97 bed5715a 3fa6e4af 3fcab9b7 befba523 bf17fa21 bf316c2f 3fd59f81 3fa4e245
case complex64/3x4/axes-axes0+1
tol 0
in x complex64 3,4 : bed5715a 3fa6e4af 3fcab9b7 befba523 bf17fa21 bf316c2f 3fd59f81 3fa4e245 bd961ec6 bfcaeb29 bf49f2e9 bf5bfec5 3ff85a69 3eae5e91 bf47a6eb 3fd661d5 be6c57f2 3f82b99e bffeda76 bf0037ea 3f592187 bfa517ea bef668bd bff3ba97
arg axes ints 0,1
out complex64 3,4 : 3ff85a69 3eae5e91 bf47a6eb 3fd661d5 bd961ec6 bfcaeb29 bf49f2e9 bf5bfec5 3f592187 bfa517ea bef668bd bff3ba97 be6c57f2 3f82b99e bffeda76 bf0037ea bf17fa21 bf316c2f 3fd59f81 3fa4e245 bed5715a 3fa6e4af 3fcab9b7 befba523
case complex64/2x3x5/axes-all
tol 0
in x complex64 2,3,5 : bf1aa2ff bf2e66f6 3fcd4e9b 3e826055 bff84153 3fc41526 bf930a06 3ee58215 3fea76b3 beb32e19 3f82fffb 3f57ba79 3fa3677c bf0ce8b6 be4a3e01 3f27ae23 bfb0ac5f 3ff299c5 bf861f05 3fcd43d6 3f905ce1 3f021a0d 3fbf144d 3d7e2aee bf34f7c4 3e6b6ff3 bfa50f6e bf54e6b1 bfe82750 3d62b69a 3f97d86a bf24ce7b bf02201f 3fcb303a 3eddce52 bfbd8afe bf1acd8d bfae8526 bf105da3 3c660bb1 bf2d7eaf 3d22d169 bff58914 3f6008a2 3e661a9c 3dd2214e bd68ade3 3f21d6ce bfd5e88a be3506b3 bf8ce924 be62e7b1 3e60f1ce bf8dfac1 bf2ac2ba bed8c87a 3fa26214 3fac4f42 bf8ba88a bf3cb518
arg axes none
out complex64 2,3,5 : 3e661a9c 3dd2214e bd68ade3 3f21d6ce bfd5e88a be3506b3 bf2d7eaf 3d22d169 bff58914 3f6008a2 bf2ac2ba bed8c87a 3fa26214 3fac4f42 bf8ba88a bf3cb518 bf8ce924 be62e7b1 3e60f1ce bf8dfac1 3eddce52 bfbd8afe bf1acd8d bfae8526 bf105da3 3c660bb1 3f97d86a bf24ce7b bf02201f 3fcb303a be4a3e01 3f27ae23 bfb0ac5f 3ff299c5 bf861f05 3fcd43d6 3f82fffb 3f57ba79 3fa3677c bf0ce8b6 bf34f7c4 3e6b6ff3 bfa50f6e bf54e6b1 bfe82750 3d62b69a 3f905ce1 3f021a0d 3fbf144d 3d7e2aee bff84153 3fc41526 bf930a06 3ee58215 3fea76b3 beb32e19 bf1aa2ff bf2e66f6 3fcd4e9b 3e826055
case complex64/2x3x5/axes-axis0
tol 0
in x complex64 2,3,5 : bf1aa2ff bf2e66f6 3fcd4e9b 3e826055 bff84153 3fc41526 bf930a06 3ee58215 3fea76b3 beb32e19 3f82fffb 3f57ba79 3fa3677c bf0ce8b6 be4a3e01 3f27ae23 bfb0ac5f 3ff299c5 bf861f05 3fcd43d6 3f905ce1 3f021a0d 3fbf144d 3d7e2aee bf34f7c4 3e6b6ff3 bfa50f6e bf54e6b1 bfe82750 3d62b69a 3f97d86a bf24ce7b bf02201f 3fcb303a 3eddce52 bfbd8afe bf1acd8d bfae8526 bf105da3 3c660bb1 bf2d7eaf 3d22d169 bff58914 3f6008a2 3e661a9c 3dd2214e bd68ade3 3f21d6ce bfd5e88a be3506b3 bf8ce924 be62e7b1 3e60f1ce bf8dfac1 bf2ac2ba bed8c87a 3fa26214 3fac4f42 bf8ba88a bf3cb518
arg axes int 0
out complex64 2,3,5 : 3f97d86a bf24ce7b bf02201f 3fcb303a 3eddce52 bfbd8afe bf1acd8d bfae8526 bf105da3 3c660bb1 bf2d7eaf 3d22d169 bff58914 3f6008a2 3e661a9c 3dd2214e bd68ade3 3f21d6ce bfd5e88a be3506b3 bf8ce924 be62e7b1 3e60f1ce bf8dfac1 bf2ac2ba bed8c87a 3fa26214 3fac4f42 bf8ba88a bf3cb518 bf1aa2ff bf2e66f6 3fcd4e9b 3e826055 bff84153 3fc41526 bf930a06 3ee58215 3fea76b3 beb32e19 3f82fffb 3f57ba79 3fa3677c bf0ce8b6 be4a3e01 3f27ae23 bfb0ac5f 3ff299c5 bf861f05 3fcd43d6 3f905ce1 3f021a0d 3fbf144d 3d7e2aee bf34f7c4 3e6b6ff3 bfa50f6e bf54e6b1 bfe82750 3d62b69a
case complex64/2x3x5/axes-axis-1
tol 0
in x complex64 2,3,5 : bf1aa2ff bf2e66f6 3fcd4e9b 3e826055 bff84153 3fc41526 bf930a06 3ee58215 3fea76b3 beb32e19 3f82fffb 3f57ba79 3fa3677c bf0ce8b6 be4a3e01 3f27ae23 bfb0ac5f 3ff299c5 bf861f05 3fcd43d6 3f905ce1 3f021a0d 3fbf144d 3d7e2aee bf34f7c4 3e6b6ff3 bfa50f6e bf54e6b1 bfe82750 3d62b69a 3f97d86a bf24ce7b bf02201f 3fcb303a 3eddce52 bfbd8afe bf1acd8d bfae8526 bf105da3 3c660bb1 bf2d7eaf 3d22d169 bff58914 3f6008a2 3e661a9c 3dd2214e bd68ade3 3f21d6ce bfd5e88a be3506b3 bf8ce924 be62e7b1 3e60f1ce bf8dfac1 bf2ac2ba bed8c87a 3fa26214 3fac4f42 bf8ba88a bf3cb518
arg axes int -1
out complex64 2,3,5 : bff84153 3fc41526 bf930a06 3ee58215 3fea76b3 beb32e19 bf1aa2ff bf2e66f6 3fcd4e9b 3e826055 be4a3e01 3f27ae23 bfb0ac5f 3ff299c5 bf861f05 3fcd43d6 3f82fffb 3f57ba79 3fa3677c bf0ce8b6 bf34f7c4 3e6b6ff3 bfa50f6e bf54e6b1 bfe82750 3d62b69a 3f905ce1 3f021a0d 3fbf144d 3d7e2aee 3eddce52 bfbd8afe bf1acd8d bfae8526 bf105da3 3c660bb1 3f97d86a bf24ce7b bf02201f 3fcb303a 3e661a9c 3dd2214e bd68ade3 3f21d6ce bfd5e88a be3506b3 bf2d7eaf 3d22d169 bff58914 3f6008a2 bf2ac2ba bed8c87a 3fa26214 3fac4f42 bf8ba88a bf3cb518 bf8ce924 be62e7b1 3e60f1ce bf8dfac1
case complex64/2x3x5/axes-axes0
tol 0
in x complex64 2,3,5 : bf1aa2ff bf2e66f6 3fcd4e9b 3e826055 bff84153 3fc41526 bf930a06 3ee58215 3fea76b3 beb32e19 3f82fffb 3f57ba79 3fa3677c bf0ce8b6 be4a3e01 3f27ae23 bfb0ac5f 3ff299c5 bf861f05 3fcd43d6 3f905ce1 3f021a0d 3fbf144d 3d7e2aee bf34f7c4 3e6b6ff3 bfa50f6e bf54e6b1 bfe82750 3d62b69a 3f97d86a bf24ce7b bf02201f 3fcb303a 3eddce52 bfbd8afe bf1acd8d bfae8526 bf105da3 3c660bb1 bf2d7eaf 3d22d169 bff58914 3f6008a2 3e661a9c 3dd2214e bd68ade3 3f21d6ce bfd5e88a be3506b3 bf8ce924 be62e7b1 3e60f1ce bf8dfac1 bf2ac2ba bed8c87a 3fa26214 3fac4f42 bf8ba88a bf3cb518
arg axes ints 0
out complex64 2,3,5 : 3f97d86a bf24ce7b bf02201f 3fcb303a 3eddce52 bfbd8afe bf1acd8d bfae8526 bf105da3 3c660bb1 bf2d7eaf 3d22d169 bff58914 3f6008a2 3e661a9c 3dd2214e bd68ade3 3f21d6ce bfd5e88a be3506b3 bf8ce924 be62e7b1 3e60f1ce bf8dfac1 bf2ac2ba bed8c87a 3fa26214 3fac4f42 bf8ba88a bf3cb518 bf1aa2ff bf2e66f6 3fcd4e9b 3e826055 bff84153 3fc41526 bf930a06 3ee58215 3fea76b3 beb32e19 3f82fffb 3f57ba79 3fa3677c bf0ce8b6 be4a3e01 3f27ae23 bfb0ac5f 3ff299c5 bf861f05 3fcd43d6 3f905ce1 3f021a0d 3fbf144d 3d7e2aee bf34f7c4 3e6b6ff3 bfa50f6e bf54e6b1 bfe82750 3d62b69a
case complex64/2x3x5/axes-axes0+1
tol 0
in x complex64 2,3,5 : bf1aa2ff bf2e66f6 3fcd4e9b 3e826055 bff84153 3fc41526 bf930a06 3ee58215 3fea76b3 beb32e19 3f82fffb 3f57ba79 3fa3677c bf0ce8b6 be4a3e01 3f27ae23 bfb0ac5f 3ff299c5 bf861f05 3fcd43d6 3f905ce1 3f021a0d 3fbf144d 3d7e2aee bf34f7c4 3e6b6ff3 bfa50f6e bf54e6b1 bfe82750 3d62b69a 3f97d86a bf24ce7b bf02201f 3fcb303a 3eddce52 bfbd8afe bf1acd8d bfae8526 bf105da3 3c660bb1 bf2d7eaf 3d22d169 bff58914 3f6008a2 3e661a9c 3dd2214e bd68ade3 3f21d6ce bfd5e88a be3506b3 bf8ce924 be62e7b1 3e60f1ce bf8dfac1 bf2ac2ba bed8c87a 3fa26214 3fac4f42 bf8ba88a bf3cb518
arg axes ints 0,1
out complex64 2,3,5 : bf2d7eaf 3d22d169 bff58914 3f6008a2 3e661a9c 3dd2214e bd68ade3 3f21d6ce bfd5e88a be3506b3 bf8ce924 be62e7b1 3e60f1ce bf8dfac1 bf2ac2ba bed8c87a 3fa26214 3fac4f42 bf8ba88a bf3cb518 3f97d86a bf24ce7b bf02201f 3fcb303a 3eddce52 bfbd8afe bf1acd8d bfae8526 bf105da3 3c660bb1 3f82fffb 3f57ba79 3fa3677c bf0ce8b6 be4a3e01 3f27ae23 bfb0ac5f 3ff299c5 bf861f05 3fcd43d6 3f905ce1 3f021a0d 3fbf144d 3d7e2aee bf34f7c4 3e6b6ff3 bfa50f6e bf54e6b1 bfe82750 3d62b69a bf1aa2ff bf2e66f6 3fcd4e9b 3e826055 bff84153 3fc41526 bf930a06 3ee58215 3fea76b3 beb32e19
case complex64/2x3x5/axes-axes2+0
tol 0
in x complex64 2,3,5 : bf1aa2ff bf2e66f6 3fcd4e9b 3e826055 bff84153 3fc41526 bf930a06 3ee58215 3fea76b3 beb32e19 3f82fffb 3f57ba79 3fa3677c bf0ce8b6 be4a3e01 3f27ae23 bfb0ac5f 3ff299c5 bf861f05 3fcd43d6 3f905ce1 3f021a0d 3fbf144d 3d7e2aee bf34f7c4 3e6b6ff3 bfa50f6e bf54e6b1 bfe82750 3d62b69a 3f97d86a bf24ce7b bf02201f 3fcb303a 3eddce52 bfbd8afe bf1acd8d bfae8526 bf105da3 3c660bb1 bf2d7eaf 3d22d169 bff58914 3f6008a2 3e661a9c 3dd2214e bd68ade3 3f21d6ce bfd5e88a be3506b3 bf8ce924 be62e7b1 3e60f1ce bf8dfac1 bf2ac2ba bed8c87a 3fa26214 3fac4f42 bf8ba88a bf3cb518
arg axes ints 2,0
out complex64 2,3,5 : 3eddce52 bfbd8afe bf1acd8d bfae8526 bf105da3 3c660bb1 3f97d86a bf24ce7b bf02201f 3fcb303a 3e661a9c 3dd2214e bd68ade3 3f21d6ce bfd5e88a be3506b3 bf2d7eaf 3d22d169 bff58914 3f6008a2 bf2ac2ba bed8c87a 3fa26214 3fac4f42 bf8ba88a bf3cb518 bf8ce924 be62e7b1 3e60f1ce bf8dfac1 bff84153 3fc41526 bf930a06 3ee58215 3fea76b3 beb32e19 bf1aa2ff bf2e66f6 3fcd4e9b 3e826055 be4a3e01 3f27ae23 bfb0ac5f 3ff299c5 bf861f05 3fcd43d6 3f82fffb 3f57ba79 3fa3677c bf0ce8b6 bf34f7c4 3e6b6ff3 bfa50f6e bf54e6b1 bfe82750 3d62b69a 3f905ce1 3f021a0d 3fbf144d 3d7e2aee
case complex64/0x3/axes-all
tol 0
in x complex64 0,3 :
arg axes none
out complex64 0,3 :
case complex64/0x3/axes-axis0
tol 0
in x complex64 0,3 :
arg axes int 0
out complex64 0,3 :
case complex64/0x3/axes-axis-1
tol 0
in x complex64 0,3 :
arg axes int -1
out complex64 0,3 :
case complex64/0x3/axes-axes0
tol 0
in x complex64 0,3 :
arg axes ints 0
out complex64 0,3 :
case complex64/0x3/axes-axes0+1
tol 0
in x complex64 0,3 :
arg axes ints 0,1
out complex64 0,3 :
"""
