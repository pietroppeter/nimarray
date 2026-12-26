## NumPy's values for `fftshift`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const fftshiftCases* = """
nimarray-reference 1
numpy 2.5.5
function fftshift
case float64/1/axes-all
tol 0
in x float64 1 : bfe951df303425c8
arg axes none
out float64 1 : bfe951df303425c8
case float64/1/axes-axis0
tol 0
in x float64 1 : bfe951df303425c8
arg axes int 0
out float64 1 : bfe951df303425c8
case float64/1/axes-axis-1
tol 0
in x float64 1 : bfe951df303425c8
arg axes int -1
out float64 1 : bfe951df303425c8
case float64/1/axes-axes0
tol 0
in x float64 1 : bfe951df303425c8
arg axes ints 0
out float64 1 : bfe951df303425c8
case float64/4/axes-all
tol 0
in x float64 4 : bfc4aa36f4e6f000 3fd1b20cf681e6f8 3fd67a7d465712c8 3fc8a4916145b5a0
arg axes none
out float64 4 : 3fd67a7d465712c8 3fc8a4916145b5a0 bfc4aa36f4e6f000 3fd1b20cf681e6f8
case float64/4/axes-axis0
tol 0
in x float64 4 : bfc4aa36f4e6f000 3fd1b20cf681e6f8 3fd67a7d465712c8 3fc8a4916145b5a0
arg axes int 0
out float64 4 : 3fd67a7d465712c8 3fc8a4916145b5a0 bfc4aa36f4e6f000 3fd1b20cf681e6f8
case float64/4/axes-axis-1
tol 0
in x float64 4 : bfc4aa36f4e6f000 3fd1b20cf681e6f8 3fd67a7d465712c8 3fc8a4916145b5a0
arg axes int -1
out float64 4 : 3fd67a7d465712c8 3fc8a4916145b5a0 bfc4aa36f4e6f000 3fd1b20cf681e6f8
case float64/4/axes-axes0
tol 0
in x float64 4 : bfc4aa36f4e6f000 3fd1b20cf681e6f8 3fd67a7d465712c8 3fc8a4916145b5a0
arg axes ints 0
out float64 4 : 3fd67a7d465712c8 3fc8a4916145b5a0 bfc4aa36f4e6f000 3fd1b20cf681e6f8
case float64/5/axes-all
tol 0
in x float64 5 : bfe6d7fcf98743b8 3ff965fa05a30aec 3fee1400e196ba98 3febe905008029fc bff66a9818bc1628
arg axes none
out float64 5 : 3febe905008029fc bff66a9818bc1628 bfe6d7fcf98743b8 3ff965fa05a30aec 3fee1400e196ba98
case float64/5/axes-axis0
tol 0
in x float64 5 : bfe6d7fcf98743b8 3ff965fa05a30aec 3fee1400e196ba98 3febe905008029fc bff66a9818bc1628
arg axes int 0
out float64 5 : 3febe905008029fc bff66a9818bc1628 bfe6d7fcf98743b8 3ff965fa05a30aec 3fee1400e196ba98
case float64/5/axes-axis-1
tol 0
in x float64 5 : bfe6d7fcf98743b8 3ff965fa05a30aec 3fee1400e196ba98 3febe905008029fc bff66a9818bc1628
arg axes int -1
out float64 5 : 3febe905008029fc bff66a9818bc1628 bfe6d7fcf98743b8 3ff965fa05a30aec 3fee1400e196ba98
case float64/5/axes-axes0
tol 0
in x float64 5 : bfe6d7fcf98743b8 3ff965fa05a30aec 3fee1400e196ba98 3febe905008029fc bff66a9818bc1628
arg axes ints 0
out float64 5 : 3febe905008029fc bff66a9818bc1628 bfe6d7fcf98743b8 3ff965fa05a30aec 3fee1400e196ba98
case float64/3x4/axes-all
tol 0
in x float64 3,4 : 3fe478dbcd566354 3ff77f0ef6964330 bff7a90c609c6840 3fde612387ccd728 3ff71d27116e60d6 bff33f5ae2146858 bfe7756a8a4e7e24 3fe2866c613319a4 bff4cf75c4af9d04 bff34e0b7012a7ee bfb0d000ec6bb720 bfd08200f3340230
arg axes none
out float64 3,4 : bfb0d000ec6bb720 bfd08200f3340230 bff4cf75c4af9d04 bff34e0b7012a7ee bff7a90c609c6840 3fde612387ccd728 3fe478dbcd566354 3ff77f0ef6964330 bfe7756a8a4e7e24 3fe2866c613319a4 3ff71d27116e60d6 bff33f5ae2146858
case float64/3x4/axes-axis0
tol 0
in x float64 3,4 : 3fe478dbcd566354 3ff77f0ef6964330 bff7a90c609c6840 3fde612387ccd728 3ff71d27116e60d6 bff33f5ae2146858 bfe7756a8a4e7e24 3fe2866c613319a4 bff4cf75c4af9d04 bff34e0b7012a7ee bfb0d000ec6bb720 bfd08200f3340230
arg axes int 0
out float64 3,4 : bff4cf75c4af9d04 bff34e0b7012a7ee bfb0d000ec6bb720 bfd08200f3340230 3fe478dbcd566354 3ff77f0ef6964330 bff7a90c609c6840 3fde612387ccd728 3ff71d27116e60d6 bff33f5ae2146858 bfe7756a8a4e7e24 3fe2866c613319a4
case float64/3x4/axes-axis-1
tol 0
in x float64 3,4 : 3fe478dbcd566354 3ff77f0ef6964330 bff7a90c609c6840 3fde612387ccd728 3ff71d27116e60d6 bff33f5ae2146858 bfe7756a8a4e7e24 3fe2866c613319a4 bff4cf75c4af9d04 bff34e0b7012a7ee bfb0d000ec6bb720 bfd08200f3340230
arg axes int -1
out float64 3,4 : bff7a90c609c6840 3fde612387ccd728 3fe478dbcd566354 3ff77f0ef6964330 bfe7756a8a4e7e24 3fe2866c613319a4 3ff71d27116e60d6 bff33f5ae2146858 bfb0d000ec6bb720 bfd08200f3340230 bff4cf75c4af9d04 bff34e0b7012a7ee
case float64/3x4/axes-axes0
tol 0
in x float64 3,4 : 3fe478dbcd566354 3ff77f0ef6964330 bff7a90c609c6840 3fde612387ccd728 3ff71d27116e60d6 bff33f5ae2146858 bfe7756a8a4e7e24 3fe2866c613319a4 bff4cf75c4af9d04 bff34e0b7012a7ee bfb0d000ec6bb720 bfd08200f3340230
arg axes ints 0
out float64 3,4 : bff4cf75c4af9d04 bff34e0b7012a7ee bfb0d000ec6bb720 bfd08200f3340230 3fe478dbcd566354 3ff77f0ef6964330 bff7a90c609c6840 3fde612387ccd728 3ff71d27116e60d6 bff33f5ae2146858 bfe7756a8a4e7e24 3fe2866c613319a4
case float64/3x4/axes-axes0+1
tol 0
in x float64 3,4 : 3fe478dbcd566354 3ff77f0ef6964330 bff7a90c609c6840 3fde612387ccd728 3ff71d27116e60d6 bff33f5ae2146858 bfe7756a8a4e7e24 3fe2866c613319a4 bff4cf75c4af9d04 bff34e0b7012a7ee bfb0d000ec6bb720 bfd08200f3340230
arg axes ints 0,1
out float64 3,4 : bfb0d000ec6bb720 bfd08200f3340230 bff4cf75c4af9d04 bff34e0b7012a7ee bff7a90c609c6840 3fde612387ccd728 3fe478dbcd566354 3ff77f0ef6964330 bfe7756a8a4e7e24 3fe2866c613319a4 3ff71d27116e60d6 bff33f5ae2146858
case float64/2x3x5/axes-all
tol 0
in x float64 2,3,5 : bff8acf55c9f7a7e bff60b29f6f58778 3fe07829fd0b0150 bff0c0b857a590ac bffc9167ce258b1c 3ff7f1e41167db18 bfdcf0c838820cd8 3fff842b032214d2 bfd2dfe8158346c8 bff9428c302c04b8 bfe11ffe5e16d26c 3ff1b8237b45b092 3fe5120508d652f8 3fdd80828bf2be78 bff385726f11bb7e bfef7b6804019d08 bffb20a5b4cdc1de 3fe8c7ef419af91c bfcfa16a086b6fc0 3ff28db8a19424d8 3fd122e720ba48c0 3ffc9c8b91bed0d0 3fe5a9e83ebe3320 3ff6216d503274d0 3ffe65a431d3fd9c bfcee2ce2e401aa0 3fe8ce929840d2b0 3fcbc807302f0bc0 bfc4e16f5ac49500 bffdc9beeaa1c1a6
arg axes none
out float64 2,3,5 : bfc4e16f5ac49500 bffdc9beeaa1c1a6 bfcee2ce2e401aa0 3fe8ce929840d2b0 3fcbc807302f0bc0 bfcfa16a086b6fc0 3ff28db8a19424d8 bfef7b6804019d08 bffb20a5b4cdc1de 3fe8c7ef419af91c 3ff6216d503274d0 3ffe65a431d3fd9c 3fd122e720ba48c0 3ffc9c8b91bed0d0 3fe5a9e83ebe3320 3fdd80828bf2be78 bff385726f11bb7e bfe11ffe5e16d26c 3ff1b8237b45b092 3fe5120508d652f8 bff0c0b857a590ac bffc9167ce258b1c bff8acf55c9f7a7e bff60b29f6f58778 3fe07829fd0b0150 bfd2dfe8158346c8 bff9428c302c04b8 3ff7f1e41167db18 bfdcf0c838820cd8 3fff842b032214d2
case float64/2x3x5/axes-axis0
tol 0
in x float64 2,3,5 : bff8acf55c9f7a7e bff60b29f6f58778 3fe07829fd0b0150 bff0c0b857a590ac bffc9167ce258b1c 3ff7f1e41167db18 bfdcf0c838820cd8 3fff842b032214d2 bfd2dfe8158346c8 bff9428c302c04b8 bfe11ffe5e16d26c 3ff1b8237b45b092 3fe5120508d652f8 3fdd80828bf2be78 bff385726f11bb7e bfef7b6804019d08 bffb20a5b4cdc1de 3fe8c7ef419af91c bfcfa16a086b6fc0 3ff28db8a19424d8 3fd122e720ba48c0 3ffc9c8b91bed0d0 3fe5a9e83ebe3320 3ff6216d503274d0 3ffe65a431d3fd9c bfcee2ce2e401aa0 3fe8ce929840d2b0 3fcbc807302f0bc0 bfc4e16f5ac49500 bffdc9beeaa1c1a6
arg axes int 0
out float64 2,3,5 : bfef7b6804019d08 bffb20a5b4cdc1de 3fe8c7ef419af91c bfcfa16a086b6fc0 3ff28db8a19424d8 3fd122e720ba48c0 3ffc9c8b91bed0d0 3fe5a9e83ebe3320 3ff6216d503274d0 3ffe65a431d3fd9c bfcee2ce2e401aa0 3fe8ce929840d2b0 3fcbc807302f0bc0 bfc4e16f5ac49500 bffdc9beeaa1c1a6 bff8acf55c9f7a7e bff60b29f6f58778 3fe07829fd0b0150 bff0c0b857a590ac bffc9167ce258b1c 3ff7f1e41167db18 bfdcf0c838820cd8 3fff842b032214d2 bfd2dfe8158346c8 bff9428c302c04b8 bfe11ffe5e16d26c 3ff1b8237b45b092 3fe5120508d652f8 3fdd80828bf2be78 bff385726f11bb7e
case float64/2x3x5/axes-axis-1
tol 0
in x float64 2,3,5 : bff8acf55c9f7a7e bff60b29f6f58778 3fe07829fd0b0150 bff0c0b857a590ac bffc9167ce258b1c 3ff7f1e41167db18 bfdcf0c838820cd8 3fff842b032214d2 bfd2dfe8158346c8 bff9428c302c04b8 bfe11ffe5e16d26c 3ff1b8237b45b092 3fe5120508d652f8 3fdd80828bf2be78 bff385726f11bb7e bfef7b6804019d08 bffb20a5b4cdc1de 3fe8c7ef419af91c bfcfa16a086b6fc0 3ff28db8a19424d8 3fd122e720ba48c0 3ffc9c8b91bed0d0 3fe5a9e83ebe3320 3ff6216d503274d0 3ffe65a431d3fd9c bfcee2ce2e401aa0 3fe8ce929840d2b0 3fcbc807302f0bc0 bfc4e16f5ac49500 bffdc9beeaa1c1a6
arg axes int -1
out float64 2,3,5 : bff0c0b857a590ac bffc9167ce258b1c bff8acf55c9f7a7e bff60b29f6f58778 3fe07829fd0b0150 bfd2dfe8158346c8 bff9428c302c04b8 3ff7f1e41167db18 bfdcf0c838820cd8 3fff842b032214d2 3fdd80828bf2be78 bff385726f11bb7e bfe11ffe5e16d26c 3ff1b8237b45b092 3fe5120508d652f8 bfcfa16a086b6fc0 3ff28db8a19424d8 bfef7b6804019d08 bffb20a5b4cdc1de 3fe8c7ef419af91c 3ff6216d503274d0 3ffe65a431d3fd9c 3fd122e720ba48c0 3ffc9c8b91bed0d0 3fe5a9e83ebe3320 bfc4e16f5ac49500 bffdc9beeaa1c1a6 bfcee2ce2e401aa0 3fe8ce929840d2b0 3fcbc807302f0bc0
case float64/2x3x5/axes-axes0
tol 0
in x float64 2,3,5 : bff8acf55c9f7a7e bff60b29f6f58778 3fe07829fd0b0150 bff0c0b857a590ac bffc9167ce258b1c 3ff7f1e41167db18 bfdcf0c838820cd8 3fff842b032214d2 bfd2dfe8158346c8 bff9428c302c04b8 bfe11ffe5e16d26c 3ff1b8237b45b092 3fe5120508d652f8 3fdd80828bf2be78 bff385726f11bb7e bfef7b6804019d08 bffb20a5b4cdc1de 3fe8c7ef419af91c bfcfa16a086b6fc0 3ff28db8a19424d8 3fd122e720ba48c0 3ffc9c8b91bed0d0 3fe5a9e83ebe3320 3ff6216d503274d0 3ffe65a431d3fd9c bfcee2ce2e401aa0 3fe8ce929840d2b0 3fcbc807302f0bc0 bfc4e16f5ac49500 bffdc9beeaa1c1a6
arg axes ints 0
out float64 2,3,5 : bfef7b6804019d08 bffb20a5b4cdc1de 3fe8c7ef419af91c bfcfa16a086b6fc0 3ff28db8a19424d8 3fd122e720ba48c0 3ffc9c8b91bed0d0 3fe5a9e83ebe3320 3ff6216d503274d0 3ffe65a431d3fd9c bfcee2ce2e401aa0 3fe8ce929840d2b0 3fcbc807302f0bc0 bfc4e16f5ac49500 bffdc9beeaa1c1a6 bff8acf55c9f7a7e bff60b29f6f58778 3fe07829fd0b0150 bff0c0b857a590ac bffc9167ce258b1c 3ff7f1e41167db18 bfdcf0c838820cd8 3fff842b032214d2 bfd2dfe8158346c8 bff9428c302c04b8 bfe11ffe5e16d26c 3ff1b8237b45b092 3fe5120508d652f8 3fdd80828bf2be78 bff385726f11bb7e
case float64/2x3x5/axes-axes0+1
tol 0
in x float64 2,3,5 : bff8acf55c9f7a7e bff60b29f6f58778 3fe07829fd0b0150 bff0c0b857a590ac bffc9167ce258b1c 3ff7f1e41167db18 bfdcf0c838820cd8 3fff842b032214d2 bfd2dfe8158346c8 bff9428c302c04b8 bfe11ffe5e16d26c 3ff1b8237b45b092 3fe5120508d652f8 3fdd80828bf2be78 bff385726f11bb7e bfef7b6804019d08 bffb20a5b4cdc1de 3fe8c7ef419af91c bfcfa16a086b6fc0 3ff28db8a19424d8 3fd122e720ba48c0 3ffc9c8b91bed0d0 3fe5a9e83ebe3320 3ff6216d503274d0 3ffe65a431d3fd9c bfcee2ce2e401aa0 3fe8ce929840d2b0 3fcbc807302f0bc0 bfc4e16f5ac49500 bffdc9beeaa1c1a6
arg axes ints 0,1
out float64 2,3,5 : bfcee2ce2e401aa0 3fe8ce929840d2b0 3fcbc807302f0bc0 bfc4e16f5ac49500 bffdc9beeaa1c1a6 bfef7b6804019d08 bffb20a5b4cdc1de 3fe8c7ef419af91c bfcfa16a086b6fc0 3ff28db8a19424d8 3fd122e720ba48c0 3ffc9c8b91bed0d0 3fe5a9e83ebe3320 3ff6216d503274d0 3ffe65a431d3fd9c bfe11ffe5e16d26c 3ff1b8237b45b092 3fe5120508d652f8 3fdd80828bf2be78 bff385726f11bb7e bff8acf55c9f7a7e bff60b29f6f58778 3fe07829fd0b0150 bff0c0b857a590ac bffc9167ce258b1c 3ff7f1e41167db18 bfdcf0c838820cd8 3fff842b032214d2 bfd2dfe8158346c8 bff9428c302c04b8
case float64/2x3x5/axes-axes2+0
tol 0
in x float64 2,3,5 : bff8acf55c9f7a7e bff60b29f6f58778 3fe07829fd0b0150 bff0c0b857a590ac bffc9167ce258b1c 3ff7f1e41167db18 bfdcf0c838820cd8 3fff842b032214d2 bfd2dfe8158346c8 bff9428c302c04b8 bfe11ffe5e16d26c 3ff1b8237b45b092 3fe5120508d652f8 3fdd80828bf2be78 bff385726f11bb7e bfef7b6804019d08 bffb20a5b4cdc1de 3fe8c7ef419af91c bfcfa16a086b6fc0 3ff28db8a19424d8 3fd122e720ba48c0 3ffc9c8b91bed0d0 3fe5a9e83ebe3320 3ff6216d503274d0 3ffe65a431d3fd9c bfcee2ce2e401aa0 3fe8ce929840d2b0 3fcbc807302f0bc0 bfc4e16f5ac49500 bffdc9beeaa1c1a6
arg axes ints 2,0
out float64 2,3,5 : bfcfa16a086b6fc0 3ff28db8a19424d8 bfef7b6804019d08 bffb20a5b4cdc1de 3fe8c7ef419af91c 3ff6216d503274d0 3ffe65a431d3fd9c 3fd122e720ba48c0 3ffc9c8b91bed0d0 3fe5a9e83ebe3320 bfc4e16f5ac49500 bffdc9beeaa1c1a6 bfcee2ce2e401aa0 3fe8ce929840d2b0 3fcbc807302f0bc0 bff0c0b857a590ac bffc9167ce258b1c bff8acf55c9f7a7e bff60b29f6f58778 3fe07829fd0b0150 bfd2dfe8158346c8 bff9428c302c04b8 3ff7f1e41167db18 bfdcf0c838820cd8 3fff842b032214d2 3fdd80828bf2be78 bff385726f11bb7e bfe11ffe5e16d26c 3ff1b8237b45b092 3fe5120508d652f8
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
in x int32 4 : 2147483647 -2147483648 -28 -21
arg axes none
out int32 4 : -28 -21 2147483647 -2147483648
case int32/4/axes-axis0
tol 0
in x int32 4 : 2147483647 -2147483648 -28 -21
arg axes int 0
out int32 4 : -28 -21 2147483647 -2147483648
case int32/4/axes-axis-1
tol 0
in x int32 4 : 2147483647 -2147483648 -28 -21
arg axes int -1
out int32 4 : -28 -21 2147483647 -2147483648
case int32/4/axes-axes0
tol 0
in x int32 4 : 2147483647 -2147483648 -28 -21
arg axes ints 0
out int32 4 : -28 -21 2147483647 -2147483648
case int32/5/axes-all
tol 0
in x int32 5 : 2147483647 -2147483648 -73 36 96
arg axes none
out int32 5 : 36 96 2147483647 -2147483648 -73
case int32/5/axes-axis0
tol 0
in x int32 5 : 2147483647 -2147483648 -73 36 96
arg axes int 0
out int32 5 : 36 96 2147483647 -2147483648 -73
case int32/5/axes-axis-1
tol 0
in x int32 5 : 2147483647 -2147483648 -73 36 96
arg axes int -1
out int32 5 : 36 96 2147483647 -2147483648 -73
case int32/5/axes-axes0
tol 0
in x int32 5 : 2147483647 -2147483648 -73 36 96
arg axes ints 0
out int32 5 : 36 96 2147483647 -2147483648 -73
case int32/3x4/axes-all
tol 0
in x int32 3,4 : 2147483647 -2147483648 -45 8 -37 48 -20 -28 19 -41 99 14
arg axes none
out int32 3,4 : 99 14 19 -41 -45 8 2147483647 -2147483648 -20 -28 -37 48
case int32/3x4/axes-axis0
tol 0
in x int32 3,4 : 2147483647 -2147483648 -45 8 -37 48 -20 -28 19 -41 99 14
arg axes int 0
out int32 3,4 : 19 -41 99 14 2147483647 -2147483648 -45 8 -37 48 -20 -28
case int32/3x4/axes-axis-1
tol 0
in x int32 3,4 : 2147483647 -2147483648 -45 8 -37 48 -20 -28 19 -41 99 14
arg axes int -1
out int32 3,4 : -45 8 2147483647 -2147483648 -20 -28 -37 48 99 14 19 -41
case int32/3x4/axes-axes0
tol 0
in x int32 3,4 : 2147483647 -2147483648 -45 8 -37 48 -20 -28 19 -41 99 14
arg axes ints 0
out int32 3,4 : 19 -41 99 14 2147483647 -2147483648 -45 8 -37 48 -20 -28
case int32/3x4/axes-axes0+1
tol 0
in x int32 3,4 : 2147483647 -2147483648 -45 8 -37 48 -20 -28 19 -41 99 14
arg axes ints 0,1
out int32 3,4 : 99 14 19 -41 -45 8 2147483647 -2147483648 -20 -28 -37 48
case int32/2x3x5/axes-all
tol 0
in x int32 2,3,5 : 2147483647 -2147483648 -37 -48 -98 69 69 66 -30 -71 -9 -89 17 -43 -80 -7 2 -19 -87 91 30 -5 -13 86 -52 -22 41 97 -51 58
arg axes none
out int32 2,3,5 : -51 58 -22 41 97 -87 91 -7 2 -19 86 -52 30 -5 -13 -43 -80 -9 -89 17 -48 -98 2147483647 -2147483648 -37 -30 -71 69 69 66
case int32/2x3x5/axes-axis0
tol 0
in x int32 2,3,5 : 2147483647 -2147483648 -37 -48 -98 69 69 66 -30 -71 -9 -89 17 -43 -80 -7 2 -19 -87 91 30 -5 -13 86 -52 -22 41 97 -51 58
arg axes int 0
out int32 2,3,5 : -7 2 -19 -87 91 30 -5 -13 86 -52 -22 41 97 -51 58 2147483647 -2147483648 -37 -48 -98 69 69 66 -30 -71 -9 -89 17 -43 -80
case int32/2x3x5/axes-axis-1
tol 0
in x int32 2,3,5 : 2147483647 -2147483648 -37 -48 -98 69 69 66 -30 -71 -9 -89 17 -43 -80 -7 2 -19 -87 91 30 -5 -13 86 -52 -22 41 97 -51 58
arg axes int -1
out int32 2,3,5 : -48 -98 2147483647 -2147483648 -37 -30 -71 69 69 66 -43 -80 -9 -89 17 -87 91 -7 2 -19 86 -52 30 -5 -13 -51 58 -22 41 97
case int32/2x3x5/axes-axes0
tol 0
in x int32 2,3,5 : 2147483647 -2147483648 -37 -48 -98 69 69 66 -30 -71 -9 -89 17 -43 -80 -7 2 -19 -87 91 30 -5 -13 86 -52 -22 41 97 -51 58
arg axes ints 0
out int32 2,3,5 : -7 2 -19 -87 91 30 -5 -13 86 -52 -22 41 97 -51 58 2147483647 -2147483648 -37 -48 -98 69 69 66 -30 -71 -9 -89 17 -43 -80
case int32/2x3x5/axes-axes0+1
tol 0
in x int32 2,3,5 : 2147483647 -2147483648 -37 -48 -98 69 69 66 -30 -71 -9 -89 17 -43 -80 -7 2 -19 -87 91 30 -5 -13 86 -52 -22 41 97 -51 58
arg axes ints 0,1
out int32 2,3,5 : -22 41 97 -51 58 -7 2 -19 -87 91 30 -5 -13 86 -52 -9 -89 17 -43 -80 2147483647 -2147483648 -37 -48 -98 69 69 66 -30 -71
case int32/2x3x5/axes-axes2+0
tol 0
in x int32 2,3,5 : 2147483647 -2147483648 -37 -48 -98 69 69 66 -30 -71 -9 -89 17 -43 -80 -7 2 -19 -87 91 30 -5 -13 86 -52 -22 41 97 -51 58
arg axes ints 2,0
out int32 2,3,5 : -87 91 -7 2 -19 86 -52 30 -5 -13 -51 58 -22 41 97 -48 -98 2147483647 -2147483648 -37 -30 -71 69 69 66 -43 -80 -9 -89 17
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
in x bool 1 : 1
arg axes none
out bool 1 : 1
case bool/1/axes-axis0
tol 0
in x bool 1 : 1
arg axes int 0
out bool 1 : 1
case bool/1/axes-axis-1
tol 0
in x bool 1 : 1
arg axes int -1
out bool 1 : 1
case bool/1/axes-axes0
tol 0
in x bool 1 : 1
arg axes ints 0
out bool 1 : 1
case bool/4/axes-all
tol 0
in x bool 4 : 1 1 0 0
arg axes none
out bool 4 : 0 0 1 1
case bool/4/axes-axis0
tol 0
in x bool 4 : 1 1 0 0
arg axes int 0
out bool 4 : 0 0 1 1
case bool/4/axes-axis-1
tol 0
in x bool 4 : 1 1 0 0
arg axes int -1
out bool 4 : 0 0 1 1
case bool/4/axes-axes0
tol 0
in x bool 4 : 1 1 0 0
arg axes ints 0
out bool 4 : 0 0 1 1
case bool/5/axes-all
tol 0
in x bool 5 : 1 1 1 0 0
arg axes none
out bool 5 : 0 0 1 1 1
case bool/5/axes-axis0
tol 0
in x bool 5 : 1 1 1 0 0
arg axes int 0
out bool 5 : 0 0 1 1 1
case bool/5/axes-axis-1
tol 0
in x bool 5 : 1 1 1 0 0
arg axes int -1
out bool 5 : 0 0 1 1 1
case bool/5/axes-axes0
tol 0
in x bool 5 : 1 1 1 0 0
arg axes ints 0
out bool 5 : 0 0 1 1 1
case bool/3x4/axes-all
tol 0
in x bool 3,4 : 1 1 1 1 0 1 0 0 0 0 1 1
arg axes none
out bool 3,4 : 1 1 0 0 1 1 1 1 0 0 0 1
case bool/3x4/axes-axis0
tol 0
in x bool 3,4 : 1 1 1 1 0 1 0 0 0 0 1 1
arg axes int 0
out bool 3,4 : 0 0 1 1 1 1 1 1 0 1 0 0
case bool/3x4/axes-axis-1
tol 0
in x bool 3,4 : 1 1 1 1 0 1 0 0 0 0 1 1
arg axes int -1
out bool 3,4 : 1 1 1 1 0 0 0 1 1 1 0 0
case bool/3x4/axes-axes0
tol 0
in x bool 3,4 : 1 1 1 1 0 1 0 0 0 0 1 1
arg axes ints 0
out bool 3,4 : 0 0 1 1 1 1 1 1 0 1 0 0
case bool/3x4/axes-axes0+1
tol 0
in x bool 3,4 : 1 1 1 1 0 1 0 0 0 0 1 1
arg axes ints 0,1
out bool 3,4 : 1 1 0 0 1 1 1 1 0 0 0 1
case bool/2x3x5/axes-all
tol 0
in x bool 2,3,5 : 1 0 1 0 0 0 1 1 1 0 0 1 0 1 1 1 1 1 1 0 1 0 0 1 1 1 0 0 1 1
arg axes none
out bool 2,3,5 : 1 1 1 0 0 1 0 1 1 1 1 1 1 0 0 1 1 0 1 0 0 0 1 0 1 1 0 0 1 1
case bool/2x3x5/axes-axis0
tol 0
in x bool 2,3,5 : 1 0 1 0 0 0 1 1 1 0 0 1 0 1 1 1 1 1 1 0 1 0 0 1 1 1 0 0 1 1
arg axes int 0
out bool 2,3,5 : 1 1 1 1 0 1 0 0 1 1 1 0 0 1 1 1 0 1 0 0 0 1 1 1 0 0 1 0 1 1
case bool/2x3x5/axes-axis-1
tol 0
in x bool 2,3,5 : 1 0 1 0 0 0 1 1 1 0 0 1 0 1 1 1 1 1 1 0 1 0 0 1 1 1 0 0 1 1
arg axes int -1
out bool 2,3,5 : 0 0 1 0 1 1 0 0 1 1 1 1 0 1 0 1 0 1 1 1 1 1 1 0 0 1 1 1 0 0
case bool/2x3x5/axes-axes0
tol 0
in x bool 2,3,5 : 1 0 1 0 0 0 1 1 1 0 0 1 0 1 1 1 1 1 1 0 1 0 0 1 1 1 0 0 1 1
arg axes ints 0
out bool 2,3,5 : 1 1 1 1 0 1 0 0 1 1 1 0 0 1 1 1 0 1 0 0 0 1 1 1 0 0 1 0 1 1
case bool/2x3x5/axes-axes0+1
tol 0
in x bool 2,3,5 : 1 0 1 0 0 0 1 1 1 0 0 1 0 1 1 1 1 1 1 0 1 0 0 1 1 1 0 0 1 1
arg axes ints 0,1
out bool 2,3,5 : 1 0 0 1 1 1 1 1 1 0 1 0 0 1 1 0 1 0 1 1 1 0 1 0 0 0 1 1 1 0
case bool/2x3x5/axes-axes2+0
tol 0
in x bool 2,3,5 : 1 0 1 0 0 0 1 1 1 0 0 1 0 1 1 1 1 1 1 0 1 0 0 1 1 1 0 0 1 1
arg axes ints 2,0
out bool 2,3,5 : 1 0 1 1 1 1 1 1 0 0 1 1 1 0 0 0 0 1 0 1 1 0 0 1 1 1 1 0 1 0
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
in x complex64 1 : bffa2e24 3fa164af
arg axes none
out complex64 1 : bffa2e24 3fa164af
case complex64/1/axes-axis0
tol 0
in x complex64 1 : bffa2e24 3fa164af
arg axes int 0
out complex64 1 : bffa2e24 3fa164af
case complex64/1/axes-axis-1
tol 0
in x complex64 1 : bffa2e24 3fa164af
arg axes int -1
out complex64 1 : bffa2e24 3fa164af
case complex64/1/axes-axes0
tol 0
in x complex64 1 : bffa2e24 3fa164af
arg axes ints 0
out complex64 1 : bffa2e24 3fa164af
case complex64/4/axes-all
tol 0
in x complex64 4 : bf9ee220 bf6fe5c6 3e903b1f bfee7138 3fa2b650 3ff3befe 3e34d9c7 3e3c5ab8
arg axes none
out complex64 4 : 3fa2b650 3ff3befe 3e34d9c7 3e3c5ab8 bf9ee220 bf6fe5c6 3e903b1f bfee7138
case complex64/4/axes-axis0
tol 0
in x complex64 4 : bf9ee220 bf6fe5c6 3e903b1f bfee7138 3fa2b650 3ff3befe 3e34d9c7 3e3c5ab8
arg axes int 0
out complex64 4 : 3fa2b650 3ff3befe 3e34d9c7 3e3c5ab8 bf9ee220 bf6fe5c6 3e903b1f bfee7138
case complex64/4/axes-axis-1
tol 0
in x complex64 4 : bf9ee220 bf6fe5c6 3e903b1f bfee7138 3fa2b650 3ff3befe 3e34d9c7 3e3c5ab8
arg axes int -1
out complex64 4 : 3fa2b650 3ff3befe 3e34d9c7 3e3c5ab8 bf9ee220 bf6fe5c6 3e903b1f bfee7138
case complex64/4/axes-axes0
tol 0
in x complex64 4 : bf9ee220 bf6fe5c6 3e903b1f bfee7138 3fa2b650 3ff3befe 3e34d9c7 3e3c5ab8
arg axes ints 0
out complex64 4 : 3fa2b650 3ff3befe 3e34d9c7 3e3c5ab8 bf9ee220 bf6fe5c6 3e903b1f bfee7138
case complex64/5/axes-all
tol 0
in x complex64 5 : be2e44fc 3e9c8e74 bd06d2e6 bfeaa849 3f1bbb1a 3fc3353d 3e19aa60 bf8c1d67 3fd68fad bf5cc629
arg axes none
out complex64 5 : 3e19aa60 bf8c1d67 3fd68fad bf5cc629 be2e44fc 3e9c8e74 bd06d2e6 bfeaa849 3f1bbb1a 3fc3353d
case complex64/5/axes-axis0
tol 0
in x complex64 5 : be2e44fc 3e9c8e74 bd06d2e6 bfeaa849 3f1bbb1a 3fc3353d 3e19aa60 bf8c1d67 3fd68fad bf5cc629
arg axes int 0
out complex64 5 : 3e19aa60 bf8c1d67 3fd68fad bf5cc629 be2e44fc 3e9c8e74 bd06d2e6 bfeaa849 3f1bbb1a 3fc3353d
case complex64/5/axes-axis-1
tol 0
in x complex64 5 : be2e44fc 3e9c8e74 bd06d2e6 bfeaa849 3f1bbb1a 3fc3353d 3e19aa60 bf8c1d67 3fd68fad bf5cc629
arg axes int -1
out complex64 5 : 3e19aa60 bf8c1d67 3fd68fad bf5cc629 be2e44fc 3e9c8e74 bd06d2e6 bfeaa849 3f1bbb1a 3fc3353d
case complex64/5/axes-axes0
tol 0
in x complex64 5 : be2e44fc 3e9c8e74 bd06d2e6 bfeaa849 3f1bbb1a 3fc3353d 3e19aa60 bf8c1d67 3fd68fad bf5cc629
arg axes ints 0
out complex64 5 : 3e19aa60 bf8c1d67 3fd68fad bf5cc629 be2e44fc 3e9c8e74 bd06d2e6 bfeaa849 3f1bbb1a 3fc3353d
case complex64/3x4/axes-all
tol 0
in x complex64 3,4 : bf97a1d8 bfbc716d 3f820b33 3fe18496 bed0f015 beb4aab1 bfe19bcb 3fedc468 3fb64c58 3fa9d138 3f209e94 3d696323 3e48f481 bf18c057 bef2711e bf82fe25 3e9346fb bf2a7301 bfe9a61b bf6bbd0e 3fe018b4 3f19cf58 3e4109fd 3f55a0db
arg axes none
out complex64 3,4 : 3fe018b4 3f19cf58 3e4109fd 3f55a0db 3e9346fb bf2a7301 bfe9a61b bf6bbd0e bed0f015 beb4aab1 bfe19bcb 3fedc468 bf97a1d8 bfbc716d 3f820b33 3fe18496 3e48f481 bf18c057 bef2711e bf82fe25 3fb64c58 3fa9d138 3f209e94 3d696323
case complex64/3x4/axes-axis0
tol 0
in x complex64 3,4 : bf97a1d8 bfbc716d 3f820b33 3fe18496 bed0f015 beb4aab1 bfe19bcb 3fedc468 3fb64c58 3fa9d138 3f209e94 3d696323 3e48f481 bf18c057 bef2711e bf82fe25 3e9346fb bf2a7301 bfe9a61b bf6bbd0e 3fe018b4 3f19cf58 3e4109fd 3f55a0db
arg axes int 0
out complex64 3,4 : 3e9346fb bf2a7301 bfe9a61b bf6bbd0e 3fe018b4 3f19cf58 3e4109fd 3f55a0db bf97a1d8 bfbc716d 3f820b33 3fe18496 bed0f015 beb4aab1 bfe19bcb 3fedc468 3fb64c58 3fa9d138 3f209e94 3d696323 3e48f481 bf18c057 bef2711e bf82fe25
case complex64/3x4/axes-axis-1
tol 0
in x complex64 3,4 : bf97a1d8 bfbc716d 3f820b33 3fe18496 bed0f015 beb4aab1 bfe19bcb 3fedc468 3fb64c58 3fa9d138 3f209e94 3d696323 3e48f481 bf18c057 bef2711e bf82fe25 3e9346fb bf2a7301 bfe9a61b bf6bbd0e 3fe018b4 3f19cf58 3e4109fd 3f55a0db
arg axes int -1
out complex64 3,4 : bed0f015 beb4aab1 bfe19bcb 3fedc468 bf97a1d8 bfbc716d 3f820b33 3fe18496 3e48f481 bf18c057 bef2711e bf82fe25 3fb64c58 3fa9d138 3f209e94 3d696323 3fe018b4 3f19cf58 3e4109fd 3f55a0db 3e9346fb bf2a7301 bfe9a61b bf6bbd0e
case complex64/3x4/axes-axes0
tol 0
in x complex64 3,4 : bf97a1d8 bfbc716d 3f820b33 3fe18496 bed0f015 beb4aab1 bfe19bcb 3fedc468 3fb64c58 3fa9d138 3f209e94 3d696323 3e48f481 bf18c057 bef2711e bf82fe25 3e9346fb bf2a7301 bfe9a61b bf6bbd0e 3fe018b4 3f19cf58 3e4109fd 3f55a0db
arg axes ints 0
out complex64 3,4 : 3e9346fb bf2a7301 bfe9a61b bf6bbd0e 3fe018b4 3f19cf58 3e4109fd 3f55a0db bf97a1d8 bfbc716d 3f820b33 3fe18496 bed0f015 beb4aab1 bfe19bcb 3fedc468 3fb64c58 3fa9d138 3f209e94 3d696323 3e48f481 bf18c057 bef2711e bf82fe25
case complex64/3x4/axes-axes0+1
tol 0
in x complex64 3,4 : bf97a1d8 bfbc716d 3f820b33 3fe18496 bed0f015 beb4aab1 bfe19bcb 3fedc468 3fb64c58 3fa9d138 3f209e94 3d696323 3e48f481 bf18c057 bef2711e bf82fe25 3e9346fb bf2a7301 bfe9a61b bf6bbd0e 3fe018b4 3f19cf58 3e4109fd 3f55a0db
arg axes ints 0,1
out complex64 3,4 : 3fe018b4 3f19cf58 3e4109fd 3f55a0db 3e9346fb bf2a7301 bfe9a61b bf6bbd0e bed0f015 beb4aab1 bfe19bcb 3fedc468 bf97a1d8 bfbc716d 3f820b33 3fe18496 3e48f481 bf18c057 bef2711e bf82fe25 3fb64c58 3fa9d138 3f209e94 3d696323
case complex64/2x3x5/axes-all
tol 0
in x complex64 2,3,5 : bfc26bc7 bf29394f bfb5b617 3fc45987 3ff6ff95 bfaa7cf4 3fec9114 3ec47946 3fad628e beae73f7 bfc68cf1 3fc4b2a9 3fd1cdde bdfe6d3c 3f29e42e bff693ed 3fa3e0c2 bfec3a34 3f492fd3 bdf26761 3f872e1b 3f09ffeb 3d2bf0b0 3e9b93f9 bfe13076 3efe2283 3f5c5659 bfc8d52d 3faea78c 3fac6396 3eb48598 3f8e65a1 bf93c07a 3ffe5418 3fb21a7c 3f46043e bfca9c56 3fc29d1b bfdfacd1 bff96e53 3f0f9530 bf265645 3e4478e5 bdbcdf1a 3fdf74ed 3cea0383 bd3850f4 bfffaed3 3f839058 bf5a1d5b bf2894c7 3ffb31d9 bf9294c1 bfbbbad3 3fe7fb0f 3feb80a9 bf1ee348 bff0e7df bfa13236 3fd9133c
arg axes none
out complex64 2,3,5 : bf1ee348 bff0e7df bfa13236 3fd9133c bf2894c7 3ffb31d9 bf9294c1 bfbbbad3 3fe7fb0f 3feb80a9 bfca9c56 3fc29d1b bfdfacd1 bff96e53 3eb48598 3f8e65a1 bf93c07a 3ffe5418 3fb21a7c 3f46043e bd3850f4 bfffaed3 3f839058 bf5a1d5b 3f0f9530 bf265645 3e4478e5 bdbcdf1a 3fdf74ed 3cea0383 3f5c5659 bfc8d52d 3faea78c 3fac6396 3f872e1b 3f09ffeb 3d2bf0b0 3e9b93f9 bfe13076 3efe2283 3fec9114 3ec47946 3fad628e beae73f7 bfc26bc7 bf29394f bfb5b617 3fc45987 3ff6ff95 bfaa7cf4 3fa3e0c2 bfec3a34 3f492fd3 bdf26761 bfc68cf1 3fc4b2a9 3fd1cdde bdfe6d3c 3f29e42e bff693ed
case complex64/2x3x5/axes-axis0
tol 0
in x complex64 2,3,5 : bfc26bc7 bf29394f bfb5b617 3fc45987 3ff6ff95 bfaa7cf4 3fec9114 3ec47946 3fad628e beae73f7 bfc68cf1 3fc4b2a9 3fd1cdde bdfe6d3c 3f29e42e bff693ed 3fa3e0c2 bfec3a34 3f492fd3 bdf26761 3f872e1b 3f09ffeb 3d2bf0b0 3e9b93f9 bfe13076 3efe2283 3f5c5659 bfc8d52d 3faea78c 3fac6396 3eb48598 3f8e65a1 bf93c07a 3ffe5418 3fb21a7c 3f46043e bfca9c56 3fc29d1b bfdfacd1 bff96e53 3f0f9530 bf265645 3e4478e5 bdbcdf1a 3fdf74ed 3cea0383 bd3850f4 bfffaed3 3f839058 bf5a1d5b bf2894c7 3ffb31d9 bf9294c1 bfbbbad3 3fe7fb0f 3feb80a9 bf1ee348 bff0e7df bfa13236 3fd9133c
arg axes int 0
out complex64 2,3,5 : 3eb48598 3f8e65a1 bf93c07a 3ffe5418 3fb21a7c 3f46043e bfca9c56 3fc29d1b bfdfacd1 bff96e53 3f0f9530 bf265645 3e4478e5 bdbcdf1a 3fdf74ed 3cea0383 bd3850f4 bfffaed3 3f839058 bf5a1d5b bf2894c7 3ffb31d9 bf9294c1 bfbbbad3 3fe7fb0f 3feb80a9 bf1ee348 bff0e7df bfa13236 3fd9133c bfc26bc7 bf29394f bfb5b617 3fc45987 3ff6ff95 bfaa7cf4 3fec9114 3ec47946 3fad628e beae73f7 bfc68cf1 3fc4b2a9 3fd1cdde bdfe6d3c 3f29e42e bff693ed 3fa3e0c2 bfec3a34 3f492fd3 bdf26761 3f872e1b 3f09ffeb 3d2bf0b0 3e9b93f9 bfe13076 3efe2283 3f5c5659 bfc8d52d 3faea78c 3fac6396
case complex64/2x3x5/axes-axis-1
tol 0
in x complex64 2,3,5 : bfc26bc7 bf29394f bfb5b617 3fc45987 3ff6ff95 bfaa7cf4 3fec9114 3ec47946 3fad628e beae73f7 bfc68cf1 3fc4b2a9 3fd1cdde bdfe6d3c 3f29e42e bff693ed 3fa3e0c2 bfec3a34 3f492fd3 bdf26761 3f872e1b 3f09ffeb 3d2bf0b0 3e9b93f9 bfe13076 3efe2283 3f5c5659 bfc8d52d 3faea78c 3fac6396 3eb48598 3f8e65a1 bf93c07a 3ffe5418 3fb21a7c 3f46043e bfca9c56 3fc29d1b bfdfacd1 bff96e53 3f0f9530 bf265645 3e4478e5 bdbcdf1a 3fdf74ed 3cea0383 bd3850f4 bfffaed3 3f839058 bf5a1d5b bf2894c7 3ffb31d9 bf9294c1 bfbbbad3 3fe7fb0f 3feb80a9 bf1ee348 bff0e7df bfa13236 3fd9133c
arg axes int -1
out complex64 2,3,5 : 3fec9114 3ec47946 3fad628e beae73f7 bfc26bc7 bf29394f bfb5b617 3fc45987 3ff6ff95 bfaa7cf4 3fa3e0c2 bfec3a34 3f492fd3 bdf26761 bfc68cf1 3fc4b2a9 3fd1cdde bdfe6d3c 3f29e42e bff693ed 3f5c5659 bfc8d52d 3faea78c 3fac6396 3f872e1b 3f09ffeb 3d2bf0b0 3e9b93f9 bfe13076 3efe2283 bfca9c56 3fc29d1b bfdfacd1 bff96e53 3eb48598 3f8e65a1 bf93c07a 3ffe5418 3fb21a7c 3f46043e bd3850f4 bfffaed3 3f839058 bf5a1d5b 3f0f9530 bf265645 3e4478e5 bdbcdf1a 3fdf74ed 3cea0383 bf1ee348 bff0e7df bfa13236 3fd9133c bf2894c7 3ffb31d9 bf9294c1 bfbbbad3 3fe7fb0f 3feb80a9
case complex64/2x3x5/axes-axes0
tol 0
in x complex64 2,3,5 : bfc26bc7 bf29394f bfb5b617 3fc45987 3ff6ff95 bfaa7cf4 3fec9114 3ec47946 3fad628e beae73f7 bfc68cf1 3fc4b2a9 3fd1cdde bdfe6d3c 3f29e42e bff693ed 3fa3e0c2 bfec3a34 3f492fd3 bdf26761 3f872e1b 3f09ffeb 3d2bf0b0 3e9b93f9 bfe13076 3efe2283 3f5c5659 bfc8d52d 3faea78c 3fac6396 3eb48598 3f8e65a1 bf93c07a 3ffe5418 3fb21a7c 3f46043e bfca9c56 3fc29d1b bfdfacd1 bff96e53 3f0f9530 bf265645 3e4478e5 bdbcdf1a 3fdf74ed 3cea0383 bd3850f4 bfffaed3 3f839058 bf5a1d5b bf2894c7 3ffb31d9 bf9294c1 bfbbbad3 3fe7fb0f 3feb80a9 bf1ee348 bff0e7df bfa13236 3fd9133c
arg axes ints 0
out complex64 2,3,5 : 3eb48598 3f8e65a1 bf93c07a 3ffe5418 3fb21a7c 3f46043e bfca9c56 3fc29d1b bfdfacd1 bff96e53 3f0f9530 bf265645 3e4478e5 bdbcdf1a 3fdf74ed 3cea0383 bd3850f4 bfffaed3 3f839058 bf5a1d5b bf2894c7 3ffb31d9 bf9294c1 bfbbbad3 3fe7fb0f 3feb80a9 bf1ee348 bff0e7df bfa13236 3fd9133c bfc26bc7 bf29394f bfb5b617 3fc45987 3ff6ff95 bfaa7cf4 3fec9114 3ec47946 3fad628e beae73f7 bfc68cf1 3fc4b2a9 3fd1cdde bdfe6d3c 3f29e42e bff693ed 3fa3e0c2 bfec3a34 3f492fd3 bdf26761 3f872e1b 3f09ffeb 3d2bf0b0 3e9b93f9 bfe13076 3efe2283 3f5c5659 bfc8d52d 3faea78c 3fac6396
case complex64/2x3x5/axes-axes0+1
tol 0
in x complex64 2,3,5 : bfc26bc7 bf29394f bfb5b617 3fc45987 3ff6ff95 bfaa7cf4 3fec9114 3ec47946 3fad628e beae73f7 bfc68cf1 3fc4b2a9 3fd1cdde bdfe6d3c 3f29e42e bff693ed 3fa3e0c2 bfec3a34 3f492fd3 bdf26761 3f872e1b 3f09ffeb 3d2bf0b0 3e9b93f9 bfe13076 3efe2283 3f5c5659 bfc8d52d 3faea78c 3fac6396 3eb48598 3f8e65a1 bf93c07a 3ffe5418 3fb21a7c 3f46043e bfca9c56 3fc29d1b bfdfacd1 bff96e53 3f0f9530 bf265645 3e4478e5 bdbcdf1a 3fdf74ed 3cea0383 bd3850f4 bfffaed3 3f839058 bf5a1d5b bf2894c7 3ffb31d9 bf9294c1 bfbbbad3 3fe7fb0f 3feb80a9 bf1ee348 bff0e7df bfa13236 3fd9133c
arg axes ints 0,1
out complex64 2,3,5 : bf2894c7 3ffb31d9 bf9294c1 bfbbbad3 3fe7fb0f 3feb80a9 bf1ee348 bff0e7df bfa13236 3fd9133c 3eb48598 3f8e65a1 bf93c07a 3ffe5418 3fb21a7c 3f46043e bfca9c56 3fc29d1b bfdfacd1 bff96e53 3f0f9530 bf265645 3e4478e5 bdbcdf1a 3fdf74ed 3cea0383 bd3850f4 bfffaed3 3f839058 bf5a1d5b 3f872e1b 3f09ffeb 3d2bf0b0 3e9b93f9 bfe13076 3efe2283 3f5c5659 bfc8d52d 3faea78c 3fac6396 bfc26bc7 bf29394f bfb5b617 3fc45987 3ff6ff95 bfaa7cf4 3fec9114 3ec47946 3fad628e beae73f7 bfc68cf1 3fc4b2a9 3fd1cdde bdfe6d3c 3f29e42e bff693ed 3fa3e0c2 bfec3a34 3f492fd3 bdf26761
case complex64/2x3x5/axes-axes2+0
tol 0
in x complex64 2,3,5 : bfc26bc7 bf29394f bfb5b617 3fc45987 3ff6ff95 bfaa7cf4 3fec9114 3ec47946 3fad628e beae73f7 bfc68cf1 3fc4b2a9 3fd1cdde bdfe6d3c 3f29e42e bff693ed 3fa3e0c2 bfec3a34 3f492fd3 bdf26761 3f872e1b 3f09ffeb 3d2bf0b0 3e9b93f9 bfe13076 3efe2283 3f5c5659 bfc8d52d 3faea78c 3fac6396 3eb48598 3f8e65a1 bf93c07a 3ffe5418 3fb21a7c 3f46043e bfca9c56 3fc29d1b bfdfacd1 bff96e53 3f0f9530 bf265645 3e4478e5 bdbcdf1a 3fdf74ed 3cea0383 bd3850f4 bfffaed3 3f839058 bf5a1d5b bf2894c7 3ffb31d9 bf9294c1 bfbbbad3 3fe7fb0f 3feb80a9 bf1ee348 bff0e7df bfa13236 3fd9133c
arg axes ints 2,0
out complex64 2,3,5 : bfca9c56 3fc29d1b bfdfacd1 bff96e53 3eb48598 3f8e65a1 bf93c07a 3ffe5418 3fb21a7c 3f46043e bd3850f4 bfffaed3 3f839058 bf5a1d5b 3f0f9530 bf265645 3e4478e5 bdbcdf1a 3fdf74ed 3cea0383 bf1ee348 bff0e7df bfa13236 3fd9133c bf2894c7 3ffb31d9 bf9294c1 bfbbbad3 3fe7fb0f 3feb80a9 3fec9114 3ec47946 3fad628e beae73f7 bfc26bc7 bf29394f bfb5b617 3fc45987 3ff6ff95 bfaa7cf4 3fa3e0c2 bfec3a34 3f492fd3 bdf26761 bfc68cf1 3fc4b2a9 3fd1cdde bdfe6d3c 3f29e42e bff693ed 3f5c5659 bfc8d52d 3faea78c 3fac6396 3f872e1b 3f09ffeb 3d2bf0b0 3e9b93f9 bfe13076 3efe2283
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
