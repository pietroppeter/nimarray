## A piece of src/narry/backends/tape.nim as it was when this post was written; it has changed since.

  var start = 0
  while start < n:
    let stop = min(start + blockLen, n)
    for p in group:
      var x: seq[CpuArray] = @[]
      for q in t.reads[p]:
        if not inGroup[q] and shape(given[q]).len > 0: x.add slice(given[q], 0, start, stop, 1)
        else:
          x.add given[q]
          # read once: nobody else holds it now, and the answer may be written over it
          if inGroup[q] and t.readers[q] == 1: given[q] = none
      given[p] = compute(t.steps[p], x)
    var place = slice(row, 0, start, stop, 1)
    write(place, given[group[group.len - 1]])
    start = stop
