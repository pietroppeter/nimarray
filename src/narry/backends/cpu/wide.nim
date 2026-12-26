## Internal: the matrix product of two tables in blocks, with a kernel as wide as the processor's registers. For Nim 2
## on C with gcc or clang, on a processor of Intel's or AMD's with 64 bits; everything else keeps the loops of
## `product.nim`.
##
## The way is Goto's, as BLIS and Mamy Ratsimbazafy's Laser tell it (the posts A matrix product that fits the cache and
## A product as wide as the processor): the steps of `k` go a block at a time, a block of each table is copied in the
## order in which it will be read, and a small kernel makes a tile of the answer at a time, which stays in the
## processor's registers for all the steps of the block. A register holds four `float64` on a processor with AVX2 and
## eight on one with AVX-512, and the program asks the processor it runs on which it has. No instruction is named and
## there is no assembly: the registers are the C compiler's vector types.
##
## Every item of the answer still takes its products from the first to the last, each one rounded and each sum rounded
## (`compat/contraction.nim`), so the bits are the ones of the other loops.
when not defined(nimony) and not defined(js):
  include widebody
