## The builder's patterns: a house, a church, a fir and a lamp, each once, around its own middle. A shape is a table of corners and a
## table of faces; a face names four corners, a paint and its turn to be drawn (what is stuck on a wall comes after the wall).

type
  Paint* = enum
    snow, ice, path, rock, grass, water, earth, plaster, ochre, brick, timber, stone, slate, tiled, door, window, needles, trunk, metal, lamp
  Shape* = object
    corners*: seq[array[3, float]]
    faces*: seq[array[4, int]]
    paints*: seq[Paint]
    turns*: seq[int]

proc face*(s: var Shape; a, b, c, d: array[3, float]; paint: Paint; turn: int) =
  ## Four corners, counted against the clock as seen from outside.
  let k = s.corners.len
  for p in [a, b, c, d]: s.corners.add p
  s.faces.add [k, k + 1, k + 2, k + 3]
  s.paints.add paint
  s.turns.add turn

proc box*(s: var Shape; x0, x1, y0, y1, z0, z1: float; paint: Paint; turn: int; top = true) =
  s.face([x0, y0, z0], [x1, y0, z0], [x1, y0, z1], [x0, y0, z1], paint, turn)
  s.face([x1, y0, z0], [x1, y1, z0], [x1, y1, z1], [x1, y0, z1], paint, turn)
  s.face([x1, y1, z0], [x0, y1, z0], [x0, y1, z1], [x1, y1, z1], paint, turn)
  s.face([x0, y1, z0], [x0, y0, z0], [x0, y0, z1], [x0, y1, z1], paint, turn)
  if top: s.face([x0, y0, z1], [x1, y0, z1], [x1, y1, z1], [x0, y1, z1], paint, turn)

proc pane(s: var Shape; side: int; at, z, w, h, out0: float; paint: Paint; turn = 2) =
  ## A window or a door on a wall: side 0 looks south, 1 east, 2 north, 3 west.
  let (a, b) = (at - w / 2, at + w / 2)
  case side
  of 0: s.face([a, -out0, z], [b, -out0, z], [b, -out0, z + h], [a, -out0, z + h], paint, turn)
  of 1: s.face([out0, a, z], [out0, b, z], [out0, b, z + h], [out0, a, z + h], paint, turn)
  of 2: s.face([b, out0, z], [a, out0, z], [a, out0, z + h], [b, out0, z + h], paint, turn)
  else: s.face([-out0, b, z], [-out0, a, z], [-out0, a, z + h], [-out0, b, z + h], paint, turn)

proc gable(s: var Shape; w, d, wall, ridge, over: float; walls, roof: Paint) =
  ## A box with a pointed roof whose ridge runs from west to east.
  s.box(-w, w, -d, d, -0.5, wall, walls, 0, top = false)
  s.face([w, -d, wall], [w, d, wall], [w, 0.0, ridge], [w, 0.0, ridge], walls, 0)
  s.face([-w, d, wall], [-w, -d, wall], [-w, 0.0, ridge], [-w, 0.0, ridge], walls, 0)
  let (e, slope, thick) = (w + over, (ridge - wall) / d, 0.07)
  let (dd, low) = (d + over, wall - over * slope)
  s.face([-e, -dd, low], [e, -dd, low], [e, -dd, low + thick], [-e, -dd, low + thick], roof, 3)
  s.face([e, dd, low], [-e, dd, low], [-e, dd, low + thick], [e, dd, low + thick], roof, 3)
  for side in [-1.0, 1.0]:      # the edges of the roof at the two ends
    let x = side * e
    if side > 0:
      s.face([x, -dd, low], [x, 0.0, ridge], [x, 0.0, ridge + thick], [x, -dd, low + thick], roof, 3)
      s.face([x, 0.0, ridge], [x, dd, low], [x, dd, low + thick], [x, 0.0, ridge + thick], roof, 3)
    else:
      s.face([x, 0.0, ridge], [x, -dd, low], [x, -dd, low + thick], [x, 0.0, ridge + thick], roof, 3)
      s.face([x, dd, low], [x, 0.0, ridge], [x, 0.0, ridge + thick], [x, dd, low + thick], roof, 3)
  s.face([-e, -dd, low + thick], [e, -dd, low + thick], [e, 0.0, ridge + thick], [-e, 0.0, ridge + thick], roof, 4)
  s.face([e, dd, low + thick], [-e, dd, low + thick], [-e, 0.0, ridge + thick], [e, 0.0, ridge + thick], roof, 4)

proc house*(walls, roof: Paint; floors: int): Shape =
  ## A house one unit wide, its door to the south.
  result = Shape()
  let wall = 0.55 * float(floors)
  result.gable(0.62, 0.45, wall, wall + 0.52, 0.10, walls, roof)
  result.pane(0, 0.0, 0.0, 0.20, 0.38, 0.455, door)
  for f in 0 ..< floors:
    let z = 0.17 + 0.55 * float(f)
    for at in [-0.38, 0.38]:
      result.pane(0, at, z, 0.19, 0.24, 0.455, window)
      result.pane(2, at, z, 0.19, 0.24, 0.455, window)
    if f > 0: result.pane(0, 0.0, z, 0.19, 0.24, 0.455, window)
    for side in [1, 3]:
      for at in [-0.2, 0.2]: result.pane(side, at, z, 0.17, 0.24, 0.625, window)
  for side in [1, 3]: result.pane(side, 0.0, wall + 0.08, 0.15, 0.18, 0.625, window)
  result.box(0.24, 0.42, 0.06, 0.24, wall + 0.2, wall + 0.72, stone, 5)

proc church*(): Shape =
  ## A nave with its ridge from west to east, and a tower with a spire at the west end.
  result = Shape()
  result.gable(1.0, 0.52, 0.85, 1.62, 0.08, plaster, slate)
  for side in [0, 2]:
    for at in [-0.4, 0.05, 0.5]: result.pane(side, at, 0.28, 0.16, 0.42, 0.525, window)
  result.pane(1, 0.0, 0.0, 0.26, 0.48, 1.005, door)
  result.pane(1, 0.0, 0.82, 0.22, 0.24, 1.005, window)
  result.box(-1.42, -0.84, -0.29, 0.29, -0.5, 2.1, plaster, 6, top = false)
  for z in [0.95, 1.65]:
    result.face([-1.21, -0.295, z], [-1.05, -0.295, z], [-1.05, -0.295, z + 0.27], [-1.21, -0.295, z + 0.27], window, 7)
    result.face([-1.05, 0.295, z], [-1.21, 0.295, z], [-1.21, 0.295, z + 0.27], [-1.05, 0.295, z + 0.27], window, 7)
    result.face([-1.425, 0.08, z], [-1.425, -0.08, z], [-1.425, -0.08, z + 0.27], [-1.425, 0.08, z + 0.27], window, 7)
  result.face([-0.835, -0.08, 1.7], [-0.835, 0.08, 1.7], [-0.835, 0.08, 1.95], [-0.835, -0.08, 1.95], window, 7)
  let tip = [-1.13, 0.0, 3.5]
  let foot = [[-1.50, -0.37, 2.06], [-0.76, -0.37, 2.06], [-0.76, 0.37, 2.06], [-1.50, 0.37, 2.06]]
  for k in 0 .. 3: result.face(foot[k], foot[(k + 1) mod 4], tip, tip, slate, 8)

proc fir*(): Shape =
  ## Three cones of five sides on a stump.
  result = Shape()
  const ring = [(1.0, 0.0), (0.309, 0.951), (-0.809, 0.588), (-0.809, -0.588), (0.309, -0.951)]
  result.box(-0.05, 0.05, -0.05, 0.05, -0.3, 0.25, trunk, 0, top = false)
  var turn = 1
  for (low, high, wide) in [(0.16, 0.85, 0.36), (0.50, 1.18, 0.28), (0.86, 1.5, 0.19)]:
    for k in 0 .. 4:
      let (a, b) = (ring[k], ring[(k + 1) mod 5])
      result.face([a[0] * wide, a[1] * wide, low], [b[0] * wide, b[1] * wide, low], [0.0, 0.0, high], [0.0, 0.0, high], needles, turn)
    inc turn

proc lantern*(): Shape =
  result = Shape()
  result.box(-0.04, 0.04, -0.04, 0.04, -0.3, 0.9, metal, 0, top = false)
  result.box(-0.10, 0.10, -0.10, 0.10, 0.9, 1.15, lamp, 1)
