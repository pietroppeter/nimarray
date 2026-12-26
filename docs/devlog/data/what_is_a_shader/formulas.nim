## The formulas that the first figure offers. Each is one line, written once: Nim compiles it for narry, and `astToStr` keeps its
## text, which is WGSL as it stands, for the GPU.
import narry
import waves

type Formula* = object
  name*, line*, note*: string
  picture*: proc (x, y: Array; time: float; many: int): Array {.nimcall.}

template formula(called, says: string; body: untyped): Formula =
  Formula(name: called, line: astToStr(body), note: says,
          picture: proc (x {.inject.}, y {.inject.}: Array; time {.inject.}: float; many {.inject.}: int): Array {.nimcall.} = body)

let offered* = [
  formula("a ramp", "The answer is how far right the pixel is, and nothing else: blue on the left, purple on the right.", x),
  formula("stripes", "A sine goes up and down as the pixel moves right, so the ramp becomes stripes.", sin(9.0 * x)),
  formula("a weave", "Two sines multiplied, one of each direction.", sin(9.0 * x) * sin(9.0 * y)),
  formula("moving", "One more number goes in, the time. The stripes lean, and run.", sin(9.0 * x + 4.0 * y + 2.0 * time)),
  formula("a saddle", "The product of the two directions bends the stripes.", sin(9.0 * x * y + time)),
  formula("five waves", "Five waves in five directions, added: the function waves of this post.", waves(20.0 * x, 20.0 * y, time, many))]
