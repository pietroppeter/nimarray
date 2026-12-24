## The Mandelbrot set of the post *A Mandelbrot set, broadcast*, written with nimarray and
## without a loop over points. A complex number is two real arrays, because the library has
## no complex dtype yet. The same file runs on Nim, with `nim js` and on Nimony, and it is
## the code of the explorer in the page.
import nimarray

type Window* = object
  ## A piece of the plane: its centre, its width, and how many points it is sampled at.
  x*, y*, width*: float
  rows*, columns*: int

proc window*(rows, columns: int; x = -0.6; y = 0.0; width = 3.2): Window =
  ## The whole set, when nothing else is said.
  Window(x: x, y: y, width: width, rows: rows, columns: columns)

proc across*(w: Window): Array {.raises: ArrayError.} =
  ## The real part of every column: shape (columns). Points are as far apart both ways.
  let half = w.width / 2.0
  linspace(w.x - half, w.x + half, w.columns)

proc down*(w: Window): Array {.raises: ArrayError.} =
  ## The imaginary part of every row, the largest on top: shape (rows, 1).
  let half = w.width / float(w.columns - 1) * float(w.rows - 1) / 2.0
  expandDims(linspace(w.y + half, w.y - half, w.rows), 1)

proc turn*(zr, zi, stayed: var Array; cr, ci: Array) {.raises: ArrayError.} =
  ## One turn of z = z * z + c for every point at once, and one more in `stayed` for each
  ## point whose z is still within 2 of the origin.
  (zr, zi) = (zr * zr - zi * zi + cr, 2.0 * zr * zi + ci)
  stayed = stayed + (zr * zr + zi * zi <= 4.0)

proc turns*(cr, ci: Array; limit: int): Array {.raises: ArrayError.} =
  ## For every point c = cr + i ci, how many of the first `limit` turns leave z within 2 of
  ## the origin. A point of the set stays for all of them.
  var zr = asarray(0.0, backend = cr.backend)
  var zi = zr
  result = asarray(0, backend = cr.backend)
  for k in 1 .. limit: turn(zr, zi, result, cr, ci)

proc turns*(w: Window; limit: int): Array {.raises: ArrayError.} =
  turns(across(w), down(w), limit)

proc turnsOfTheLiving*(w: Window; limit: int): Array {.raises: ArrayError.} =
  ## The same counts, and a point that has left is not computed again: each turn keeps the
  ## points that stay. An array cannot be written at a list of places yet, so the points are
  ## kept in the order they leave, and sorted back into the picture at the end.
  let everyone = zeros(@[w.rows, w.columns])
  let cr0 = reshape(across(w) + everyone, @[-1])
  let ci0 = reshape(down(w) + everyone, @[-1])
  var cr = cr0
  var ci = ci0
  var zr = cr0
  var zi = ci0
  var place = arange(w.rows * w.columns)
  var leftAt: seq[Array] = @[]      # the places of the points that left, turn by turn
  var stayed: seq[Array] = @[]      # and how many turns they had stayed
  for turn in 0 ..< limit:
    let (rr, ii) = (zr * zr, zi * zi)
    let near = rr + ii <= 4.0
    let gone = nonzero(logicalNot(near))[0]
    if size(gone) > 0:
      leftAt.add take(place, gone)
      stayed.add full(@[size(gone)], turn)
      let stay = nonzero(near)[0]
      place = take(place, stay)
      if size(place) == 0: break
      cr = take(cr, stay)
      ci = take(ci, stay)
      zi = 2.0 * take(zr, stay) * take(zi, stay) + ci
      zr = take(rr, stay) - take(ii, stay) + cr
    else:
      zi = 2.0 * zr * zi + ci
      zr = rr - ii + cr
  if size(place) > 0:
    leftAt.add place
    stayed.add full(@[size(place)], limit)
  reshape(take(concat(stayed), argsort(concat(leftAt))), @[w.rows, w.columns])
