## Traces the still pictures of the post *Rays through a glass ball* and writes them as PPM files in the folder it is given.
## pictures.sh turns them into the JPEG files the page shows.
import std/os
import narry
import tracer

let folder = paramStr(1)
const rows = 480
const columns = 640

proc save(name: string; picture: Array) =
  ## Rows, columns, 3 colours from 0 to 1.
  let s = shape(picture)
  var text = "P6\n" & $s[1] & " " & $s[0] & "\n255\n"
  for x in toFloats(picture): text.add char(int(x * 255.0 + 0.5))
  writeFile(folder / name & ".ppm", text)

proc shown(light: Array; finer: int): Array =
  ## Light for each ray, as a picture.
  sqrt(clip(mean(reshape(light.T, [rows, finer, columns, finer, 3]), axis = [1, 3]), 0.0, 1.0))

proc ratherThan(a, b: seq[Array]): Array =
  ## Four pictures, two by two, with a white line between them.
  let tall = ones([rows, 12, 3])
  let first = concat([a[0], tall, a[1]], axis = 1)
  let second = concat([b[0], tall, b[1]], axis = 1)
  concat([first, ones([12, shape(first)[1], 3]), second], axis = 0)

let like = zeros([1])
save("ball", picture(camera(), scene(), rows, columns, like, finer = 3))

# four stuffs
proc of0(index: float): Array = picture(camera(0.45), scene(index), rows, columns, like, finer = 2)
save("stuffs", ratherThan(@[of0(1.0), of0(1.33)], @[of0(1.5), of0(2.42)]))

# the light of the ball, taken apart: what is mirrored, what comes straight through, what bounced inside, and the sum
block:
  let s = scene()
  let rays = eye(camera(), s, rows * 2, columns * 2, like, 0, rows * 2)
  let meets = distance(rays, s.glass) < 1e5
  let c = vector(s.glass.x, s.glass.y, s.glass.z, like)
  let safe = Rays(start: where(meets, rays.start, c - 2.0 * rays.way), way: rays.way)
  let m = meet(safe, where(meets, distance(rays, s.glass), 1.0), s.glass, s.index, 1)
  let mirrored = m.share * colours(m.mirrored, s)
  let once = (1.0 - m.share) * (1.0 - m.share) * colours(m.through[0], s)
  let twice = (1.0 - m.share) * m.share * colours(m.through[1], s)
  proc alone(light: Array): Array = shown(where(meets, light, 0.02), 2)
  save("parts", ratherThan(@[alone(mirrored), alone(once)], @[alone(twice), alone(mirrored + once + twice)]))

# the mistake: the glass was drawn over whatever stood before it
block:
  let s = scene(index = 1.0)
  let view = camera(0.82)
  let rays = eye(view, s, rows * 2, columns * 2, like, 0, rows * 2)
  let far = distance(rays, s.glass)
  let mask = reshape(far < 1e5, [-1])
  var wrong = colours(rays, s)
  wrong[_, mask] = seenInGlass(Rays(start: rays.start[_, mask], way: rays.way[_, mask]), far[_, mask], s)
  let right = shown(trace(rays, s), 2)
  save("mistake", concat([shown(wrong, 2), ones([rows, 12, 3]), right], axis = 1))
