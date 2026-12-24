## The second layer of the toy, for the post Labels and chunks: labels along the axes of a
## Named array (xarray calls them coordinates), picking by label, and arithmetic that first
## lines the two arrays up by their labels. Not xarray's code: only the idea.
import std/[tables, sequtils]
import named

type Labelled* = object
  values*: Named
  labels*: Table[string, seq[string]]   ## for an axis name, the label of each position

func sel*(a: Labelled; dim, label: string): Labelled =
  ## The part of the array where the axis called `dim` has this label.
  let at = a.labels[dim].find(label)
  doAssert at >= 0, "no " & dim & " is labelled " & label
  result = Labelled(values: a.values.pick(dim, at), labels: a.labels)
  result.labels.del dim

func align*(a, b: Labelled): (Labelled, Labelled) =
  ## Both arrays, cut down and reordered so that along every axis they share, the same
  ## position has the same label: only the labels both have are kept (an inner join).
  result = (a, b)
  for dim, mine in a.labels:
    if dim notin b.labels: continue
    let theirs = b.labels[dim]
    let both = mine.filterIt(it in theirs)
    result[0].values = result[0].values.take(dim, both.mapIt(mine.find(it)))
    result[1].values = result[1].values.take(dim, both.mapIt(theirs.find(it)))
    result[0].labels[dim] = both
    result[1].labels[dim] = both

func `-`*(a, b: Labelled): Labelled =
  ## Line up by label, then subtract by name.
  let (x, y) = align(a, b)
  result = Labelled(values: x.values - y.values, labels: x.labels)
  for dim, labels in y.labels:
    if dim notin result.labels: result.labels[dim] = labels
