## The Game of Life as a programmer writes it without an array library: a seq of rows and
## two loops over the cells. The referee of check.nim, and the loop that measure.sh times
## beside nimarray. A board has the same border of dead cells as in life.nim.

type Grid* = seq[seq[int]]

proc grid*(rows, columns: int): Grid =
  ## An empty grid with `rows` by `columns` cells inside its border.
  result = @[]
  for r in 0 ..< rows + 2:
    var row: seq[int] = @[]
    for c in 0 ..< columns + 2: row.add 0
    result.add row

proc step*(g: Grid): Grid =
  ## The next generation: for each cell inside the border, count the eight around it.
  result = grid(g.len - 2, g[0].len - 2)
  for r in 1 ..< g.len - 1:
    for c in 1 ..< g[0].len - 1:
      let around = g[r - 1][c - 1] + g[r - 1][c] + g[r - 1][c + 1] +
                   g[r][c - 1] + g[r][c + 1] +
                   g[r + 1][c - 1] + g[r + 1][c] + g[r + 1][c + 1]
      if around == 3 or (g[r][c] == 1 and around == 2): result[r][c] = 1

proc stepRound*(g: Grid): Grid =
  ## The next generation on a world without edges: a neighbour past an edge is the cell
  ## at the opposite one. The border is left dead.
  let rows = g.len - 2
  let columns = g[0].len - 2
  result = grid(rows, columns)
  for r in 0 ..< rows:
    for c in 0 ..< columns:
      var around = 0
      for dr in -1 .. 1:
        for dc in -1 .. 1:
          if dr != 0 or dc != 0:
            around += g[(r + dr + rows) mod rows + 1][(c + dc + columns) mod columns + 1]
      if around == 3 or (g[r + 1][c + 1] == 1 and around == 2): result[r + 1][c + 1] = 1

proc randomGrid*(rows, columns, seed: int): Grid =
  ## A grid with about three cells in ten alive, the same on every target: the numbers
  ## come from a small Lehmer generator (times 75, modulo 65537; the seed from 1 to 65536),
  ## whose products fit the 32 bits of an `int` of `nim js`.
  result = grid(rows, columns)
  var x = seed
  for r in 1 .. rows:
    for c in 1 .. columns:
      x = (x * 75) mod 65537
      if x mod 10 < 3: result[r][c] = 1
