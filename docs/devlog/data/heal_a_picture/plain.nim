## The two turns of heal.nim with loops over pixels and no array library: what the post checks
## nimarray against, and times it against. A picture is a seq, row by row.

proc plainClose*(p: seq[float]; rows, columns: int): seq[float] =
  ## Every missing pixel with a neighbour that is there becomes the mean of those.
  result = p
  for r in 0 ..< rows:
    for c in 0 ..< columns:
      let i = r * columns + c
      if p[i] == p[i]: continue
      var total = 0.0
      var count = 0
      if r > 0 and p[i - columns] == p[i - columns]: (total += p[i - columns]; inc count)
      if r < rows - 1 and p[i + columns] == p[i + columns]: (total += p[i + columns]; inc count)
      if c > 0 and p[i - 1] == p[i - 1]: (total += p[i - 1]; inc count)
      if c < columns - 1 and p[i + 1] == p[i + 1]: (total += p[i + 1]; inc count)
      if count > 0: result[i] = total / float(count)

proc plainPlaces*(p: seq[float]): seq[int] =
  ## Where the missing pixels are.
  result = @[]
  for i in 0 ..< p.len:
    if p[i] != p[i]: result.add i

proc plainSettle*(p: var seq[float]; at: seq[int]; next: var seq[float]; rows, columns: int): float =
  ## One turn in the hole. The means go into `next` first, so that no pixel reads one that has
  ## moved already.
  result = 0.0
  for k in 0 ..< at.len:
    let i = at[k]
    let (r, c) = (i div columns, i mod columns)
    let up = if r > 0: i - columns else: i
    let down = if r < rows - 1: i + columns else: i
    let left = if c > 0: i - 1 else: i
    let right = if c < columns - 1: i + 1 else: i
    next[k] = (p[up] + p[down] + p[left] + p[right]) / 4.0
  for k in 0 ..< at.len:
    result = max(result, abs(next[k] - p[at[k]]))
    p[at[k]] = next[k]
