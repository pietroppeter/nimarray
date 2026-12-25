## Internal: what lets a list in brackets stand beside a named argument on Nimony. Included at
## the end of `functions.nim`, on Nimony only.
##
## upstream: Nimony, src/nimony/semcall.nim
##
## `zeros([2], backend = b)` stops the compiler at the pin (*[Bug] addArgsInstConverters*). A list
## in brackets becomes an `openArray` by a conversion, so Nimony tries every overload a second time,
## and puts the arguments in each one's order as it goes. It then builds the call with the order of
## the last one it tried, not of the one it chose; if the last has no argument of that name, the
## order is empty. So the last overload of each name has every argument there is. Nobody can call
## it: it wants a `Nothing`, which only this file makes. The program
## `reference/differences/list_and_name.nim` says when Nimony no longer needs it.

type Nothing = object

proc zeros*(shape, dtype, backend, like: Nothing) = discard
proc ones*(shape, dtype, backend, like: Nothing) = discard
proc empty*(shape, dtype, backend, like: Nothing) = discard
proc full*(shape, fillValue, dtype, backend, like: Nothing) = discard
