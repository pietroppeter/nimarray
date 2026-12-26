## Flakes that touch: no two in the same place, none outside the glass, and enough friction to make a heap. Plain Nim, on rows of floats:
## each flake looks at its neighbours one by one. The way is that of position based dynamics (M. Müller and others, 2007), with the
## friction of M. Macklin and others (2014).
import std/math

type
  Heap* = object
    wide*: float             ## the room a flake takes: a ball of this radius
    grip*: float             ## the friction: a heap stands until its slope is about this
    x*, was*: seq[float]     ## every x, then every y, then every z; and where each was before the step
    touches*: seq[float]     ## 1 for a flake that touches the glass or another one
    head, next: seq[int32]   ## the flakes of each small box, as a chain
    boxOf: seq[int32]
    near: seq[int32]         ## the pairs that may touch, one after the other
    across: int

proc newHeap*(x: seq[float]; wide, grip: float): Heap =
  let across = max(1, int(1.0 / (1.25 * wide)))
  result = Heap(wide: wide, grip: grip, x: x, was: x, across: across)
  let n = x.len div 3
  result.touches = newSeq[float](n)
  result.next = newSeq[int32](n)
  result.boxOf = newSeq[int32](n)
  result.head = newSeq[int32](across * across * across)
  for i in 0 ..< result.head.len: result.head[i] = -1'i32

# every place below is inside its row, so nothing is checked: in a browser the checks cost more than the work. (Nimony has no such switch.)
when not defined(nimony):
  {.push checks: off.}

proc place(h: Heap; v: float): int {.inline.} = max(0, min(h.across - 1, int((v + 1.0) / 2.0 * float(h.across))))

proc hold(h: var Heap) =
  ## Every flake inside the glass, and held there by friction.
  let (most, n) = (1.0 - h.wide, h.next.len)
  for i in 0 ..< n:
    let (k, l, m) = (i, n + i, 2 * n + i)
    let far = sqrt(h.x[k] * h.x[k] + h.x[l] * h.x[l] + h.x[m] * h.x[m])
    if far <= most: continue
    h.touches[i] = 1.0
    let (nx, ny, nz) = (h.x[k] / far, h.x[l] / far, h.x[m] / far)
    let deep = far - most
    h.x[k] -= nx * deep
    h.x[l] -= ny * deep
    h.x[m] -= nz * deep
    # what is left of the step runs along the glass: friction takes away as much as the push allows
    let (dx, dy, dz) = (h.x[k] - h.was[k], h.x[l] - h.was[l], h.x[m] - h.was[m])
    let off = dx * nx + dy * ny + dz * nz
    let (tx, ty, tz) = (dx - off * nx, dy - off * ny, dz - off * nz)
    let slid = sqrt(tx * tx + ty * ty + tz * tz)
    if slid > 0.0:
      let part = min(1.0, h.grip * deep / slid)
      h.x[k] -= tx * part
      h.x[l] -= ty * part
      h.x[m] -= tz * part

proc part(h: var Heap; i, j: int) {.inline.} =
  ## Two flakes that overlap move apart, half each.
  let n = h.next.len
  let (a, b) = (i, j)
  let (dx, dy, dz) = (h.x[a] - h.x[b], h.x[n + i] - h.x[n + j], h.x[2 * n + i] - h.x[2 * n + j])
  let far2 = dx * dx + dy * dy + dz * dz
  let room = 2.0 * h.wide
  if far2 >= room * room or far2 == 0.0: return
  h.touches[i] = 1.0
  h.touches[j] = 1.0
  let far = sqrt(far2)
  let (nx, ny, nz) = (dx / far, dy / far, dz / far)
  let deep = room - far
  var (px, py, pz) = (nx * deep, ny * deep, nz * deep)
  let (mx, my, mz) = (h.x[a] - h.was[a] - h.x[b] + h.was[b], h.x[n + i] - h.was[n + i] - h.x[n + j] + h.was[n + j],
                      h.x[2 * n + i] - h.was[2 * n + i] - h.x[2 * n + j] + h.was[2 * n + j])
  let off = mx * nx + my * ny + mz * nz
  let (tx, ty, tz) = (mx - off * nx, my - off * ny, mz - off * nz)
  let slid = sqrt(tx * tx + ty * ty + tz * tz)
  if slid > 0.0:
    let part = min(1.0, h.grip * deep / slid)
    px -= tx * part
    py -= ty * part
    pz -= tz * part
  h.x[a] += px * 0.5
  h.x[n + i] += py * 0.5
  h.x[2 * n + i] += pz * 0.5
  h.x[b] -= px * 0.5
  h.x[n + j] -= py * 0.5
  h.x[2 * n + j] -= pz * 0.5

proc go*(h: var Heap; to: seq[float]) =
  ## Where the flakes would go if nothing was in the way.
  swap(h.x, h.was)
  for i in 0 ..< to.len: h.x[i] = to[i]

proc settle*(h: var Heap; turns: int; least: float) =
  ## Moves the flakes of `x` until none overlap much. One that ends up less than `least` from where it was stays there, so that a heap at
  ## rest does not tremble.
  let n = h.next.len
  for i in 0 ..< n:
    h.touches[i] = 0.0
    let box = int32((h.place(h.x[i]) * h.across + h.place(h.x[n + i])) * h.across + h.place(h.x[2 * n + i]))
    h.boxOf[i] = box
    h.next[i] = h.head[box]
    h.head[box] = int32(i)
  # every pair that is near enough to meet while the flakes settle, once
  let reach = 2.0 * h.wide * 1.25
  var pairs = 0
  for i in 0 ..< n:
    let box = int(h.boxOf[i])
    let (bx, by, bz) = (box div (h.across * h.across), box div h.across mod h.across, box mod h.across)
    let (x, y, z) = (h.x[i], h.x[n + i], h.x[2 * n + i])
    for cx in max(0, bx - 1) .. min(h.across - 1, bx + 1):
      for cy in max(0, by - 1) .. min(h.across - 1, by + 1):
        for cz in max(0, bz - 1) .. min(h.across - 1, bz + 1):
          var j = int(h.head[(cx * h.across + cy) * h.across + cz])
          while j > i:       # a chain starts with its last flake: each pair is met once
            let (dx, dy, dz) = (x - h.x[j], y - h.x[n + j], z - h.x[2 * n + j])
            if dx * dx + dy * dy + dz * dz < reach * reach:
              if 2 * pairs + 2 > h.near.len: h.near.setLen(2 * h.near.len + 256)
              h.near[2 * pairs] = int32(i)
              h.near[2 * pairs + 1] = int32(j)
              inc pairs
            j = int(h.next[j])
  for turn in 1 .. turns:
    for k in 0 ..< pairs: h.part(int(h.near[2 * k]), int(h.near[2 * k + 1]))
    h.hold()
  for i in 0 ..< n:
    h.head[h.boxOf[i]] = -1'i32
    if h.touches[i] == 0.0: continue
    let (k, l, m) = (i, n + i, 2 * n + i)
    let (dx, dy, dz) = (h.x[k] - h.was[k], h.x[l] - h.was[l], h.x[m] - h.was[m])
    if dx * dx + dy * dy + dz * dz < least * least:
      h.x[k] = h.was[k]
      h.x[l] = h.was[l]
      h.x[m] = h.was[m]

when not defined(nimony):
  {.pop.}
