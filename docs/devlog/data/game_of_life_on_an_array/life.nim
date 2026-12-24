## Conway's Game of Life, written with nimarray: the code of the post *Game of Life on an
## array*. A board is an array of 0 and 1 (`uint8`), with a border of cells that stay dead.
## The same file compiles on Nim 2, with `nim js` and on Nimony. Nothing here is a loop over
## cells: every line works on the whole board.
import nimarray

proc neighbours*(board: Array): Array {.raises: ArrayError.} =
  ## For every cell inside the border, how many of the eight cells around it are alive.
  ## Each term is a view: the inside of the board, moved by one step in one of the eight
  ## directions. Nothing is copied to make them; adding them makes the counts.
  board[0 .. ^3, 0 .. ^3] + board[0 .. ^3, 1 .. ^2] + board[0 .. ^3, 2 .. ^1] +
  board[1 .. ^2, 0 .. ^3] +                           board[1 .. ^2, 2 .. ^1] +
  board[2 .. ^1, 0 .. ^3] + board[2 .. ^1, 1 .. ^2] + board[2 .. ^1, 2 .. ^1]

proc step*(board: Array): Array {.raises: ArrayError.} =
  ## The next generation, as a new board. A cell is alive in it when it has three
  ## neighbours alive, or when it is alive and has two. The border stays dead.
  let around = neighbours(board)
  let alive = board[1 .. ^2, 1 .. ^2] == 1
  result = zerosLike(board)
  result[1 .. ^2, 1 .. ^2] = (around == 3) or (alive and (around == 2))

proc stepJoined*(board: Array): Array {.raises: ArrayError.} =
  ## The same generation without writing into an array: the inside is computed, and the
  ## dead border is joined around it with `concat`. For a backend whose arrays are not
  ## written to, such as the tape.
  let around = neighbours(board)
  let alive = board[1 .. ^2, 1 .. ^2] == 1
  let inside = astype((around == 3) or (alive and (around == 2)), dtUint8)
  let column = zerosLike(inside[_, 0 .. 0])
  let row = zerosLike(board[0 .. 0, _])
  concat(@[row, concat(@[column, inside, column], axis = 1), row], axis = 0)

proc wrap*(board: Array) {.raises: ArrayError.} =
  ## Makes the world of a board round: the border becomes a copy of the opposite edge of
  ## the inside, so a cell on the left edge has the right edge as its neighbours. Four
  ## writes: two rows, then two columns, which carry the corners with them.
  board[0, _] = board[^2, _]
  board[^1, _] = board[1, _]
  board[_, 0] = board[_, ^2]
  board[_, ^1] = board[_, 1]

proc stepRound*(board: Array): Array {.raises: ArrayError.} =
  ## The next generation on a world without edges: the board's border is filled from the
  ## opposite edges, before and after.
  wrap(board)
  result = step(board)
  wrap(result)

proc board*(rows, columns: int): Array {.raises: ArrayError.} =
  ## An empty board with `rows` by `columns` cells inside its border.
  zeros(@[rows + 2, columns + 2], dtUint8)

proc place*(board: Array; pattern: openArray[string]; row, column: int) {.raises: ArrayError.} =
  ## Writes a pattern on the board, its top left corner at `row`, `column` of the inside.
  ## The pattern is text, a line for each row: `O` is a cell alive, anything else a dead one.
  var cells: seq[seq[int]] = @[]
  for line in pattern:
    var row: seq[int] = @[]
    for c in line: row.add(if c == 'O': 1 else: 0)
    cells.add row
  board[row + 1 .. row + pattern.len, column + 1 .. column + pattern[0].len] = asarray(cells, dtUint8)

proc population*(board: Array): int {.raises: ArrayError.} =
  ## How many cells are alive inside the border.
  toInt(sum(board[1 .. ^2, 1 .. ^2]))

const
  blinker* = ["OOO"]
  glider* = [".O.",
             "..O",
             "OOO"]
  rPentomino* = [".OO",
                 "OO.",
                 ".O."]
  gliderGun* = ["........................O...........",
                "......................O.O...........",
                "............OO......OO............OO",
                "...........O...O....OO............OO",
                "OO........O.....O...OO..............",
                "OO........O...O.OO....O.O...........",
                "..........O.....O.......O...........",
                "...........O...O....................",
                "............OO......................"]
