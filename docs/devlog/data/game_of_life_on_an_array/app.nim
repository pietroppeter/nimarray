## The board of the post *Game of Life on an array* that plays in the page, compiled with
## `nim js` when the page is built. It is nimarray in the browser: the board is a real
## `Array` of bytes on the CPU backend, a generation is `step` or `stepRound` of life.nim,
## exactly as the post shows them, and the picture is the library's `draw`.
import std/[dom, strutils]
import nimarray
import nimarray/draw
import life

const
  side = 40           ## cells on each side, inside the border
  every = 120         ## milliseconds between two generations while it plays

type
  Game = ref object
    root: Element
    board: Array
    generation: int
    round: bool       ## whether the world has no edges
    playing: bool
    seed: int
    note: string

proc start(g: Game; pattern: openArray[string]; row, column: int; note: string) =
  g.board = board(side, side)
  place(g.board, pattern, row, column)
  g.generation = 0
  g.note = note

proc scatter(g: Game) =
  ## Three cells in ten alive, from a small Lehmer generator that goes on where it stopped.
  var cells: seq[seq[int]] = @[]
  for r in 0 ..< side:
    var row: seq[int] = @[]
    for c in 0 ..< side:
      g.seed = (g.seed * 75) mod 65537
      row.add(if g.seed mod 10 < 3: 1 else: 0)
    cells.add row
  g.board = board(side, side)
  g.board[1 .. ^2, 1 .. ^2] = asarray(cells, dtUint8)
  g.generation = 0
  g.note = "Three cells in ten alive, at random. Most of it dies in a few generations; what is left blinks, sits still or walks away."

proc advance(g: Game) =
  g.board = if g.round: stepRound(g.board) else: step(g.board)
  inc g.generation

proc button(what, label: string; on = false): string =
  "<button type=\"button\" data-do=\"" & what & "\"" & (if on: " class=\"app-on\"" else: "") & ">" & label & "</button>"

proc render(g: Game) =
  let inside = g.board[1 .. ^2, 1 .. ^2]
  var html = "<p class=\"app-facts\"><span>generation <b>" & $g.generation & "</b></span> <span>alive <b>" &
    $population(g.board) & "</b> of " & $(side * side) & "</span> <span>each generation is <b>" &
    (if g.round: "board = stepRound(board)" else: "board = step(board)") & "</b></span></p>"
  html.add "<div class=\"app-drawing\">" &
    draw(inside, drawOptions(numbers = false, style = false, tap = true, header = false, arrows = false)) & "</div>"
  html.add "<p class=\"app-note\">" & g.note & "</p>"
  html.add "<div class=\"app-buttons\">" & button("step", "one generation") &
    button("play", if g.playing: "pause" else: "play", g.playing) &
    button("round", if g.round: "edges: none (round world)" else: "edges: dead border", g.round) & "</div>"
  html.add "<div class=\"app-buttons\">" & button("glider", "glider") & button("gun", "glider gun") &
    button("pentomino", "R-pentomino") & button("random", "random") & button("clear", "clear") & "</div>"
  g.root.innerHTML = html.cstring

proc attr(node: Element; name: string): string =
  ## The attribute `name` of the element or of the nearest one around it that has it.
  var n = node
  while n != nil and n != document.documentElement:
    if n.hasAttribute(name.cstring): return $n.getAttribute(name.cstring)
    n = Element(n.parentNode)
  result = ""

proc press(g: Game; target: Element) =
  let what = target.attr("data-do")
  let cell = target.attr("data-i")
  case what
  of "step": g.playing = false; g.advance()
  of "play": g.playing = not g.playing
  of "round": g.round = not g.round
  of "glider": g.start(glider, 1, 1, "A glider: five cells that are themselves again four generations later, one cell down and one to the right. With a dead border it ends as a block in the corner; on a round world it comes back.")
  of "gun": g.start(gliderGun, 2, 2, "Bill Gosper's glider gun: every thirty generations it makes a glider. On a round world the gliders come back and hit the gun.")
  of "pentomino": g.start(rPentomino, side div 2 - 1, side div 2 - 1, "The R-pentomino: five cells. On a board without end it settles after 1103 generations; this one is small, so the edges change its story.")
  of "random": g.scatter()
  of "clear":
    g.board = board(side, side)
    g.generation = 0
    g.playing = false
    g.note = "An empty board. Tap cells to bring them to life, then press play."
  else:
    if cell.len == 0: return
    let i = parseInt(cell)
    let (r, c) = (i div side + 1, i mod side + 1)
    g.board[r, c] = 1 - toInt(g.board[r, c])
  g.render()

proc main() =
  for root in document.querySelectorAll(".app[data-app=\"life\"]"):
    let g = Game(root: root, seed: 1970)
    g.start(gliderGun, 2, 2, "Bill Gosper's glider gun. Press play, or tap a cell to change it.")
    root.addEventListener("click", proc (ev: Event) = g.press(Element(ev.target)))
    discard window.setInterval(proc () =
      if g.playing:
        g.advance()
        g.render(), every)
    g.render()

# the script comes after the figure in the page, so it is there already
main()
