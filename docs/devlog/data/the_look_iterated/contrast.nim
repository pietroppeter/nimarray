## How readable a look is. The pages mix their colours in the browser, in the Oklab colour
## space (`color-mix(in oklab, ...)`, see docs/theme.nim); this module makes the same mixes and
## measures the contrast of a text colour on its paper as WCAG 2 defines it: 4.5 to 1 is level
## AA for text, 7 to 1 is level AAA.
##
## Oklab's two matrices are Björn Ottosson's (https://bottosson.github.io/posts/oklab/); the
## relative luminance and the ratio are from https://www.w3.org/TR/WCAG22/#dfn-contrast-ratio.

import std/[math, strutils]

type
  Rgb* = array[3, float]   ## sRGB, each channel from 0 to 1
  Lab = array[3, float]    ## Oklab: lightness, green to red, blue to yellow

func rgb*(hex: string): Rgb =
  ## `#B8346F` as sRGB.
  let h = hex.strip(chars = {'#'})
  for i in 0 .. 2: result[i] = parseHexInt(h[2 * i .. 2 * i + 1]) / 255

func linear(c: float): float =
  ## An sRGB channel as light: the curve of the screen undone.
  if c <= 0.04045: c / 12.92 else: pow((c + 0.055) / 1.055, 2.4)

func screen(c: float): float =
  let c = clamp(c, 0.0, 1.0)
  if c <= 0.0031308: 12.92 * c else: 1.055 * pow(c, 1 / 2.4) - 0.055

const
  toLms = [[0.4122214708, 0.5363325363, 0.0514459929],
           [0.2119034982, 0.6806995451, 0.1073969566],
           [0.0883024619, 0.2817188376, 0.6299787005]]
  toLab = [[0.2104542553, 0.7936177850, -0.0040720468],
           [1.9779984951, -2.4285922050, 0.4505937099],
           [0.0259040371, 0.7827717662, -0.8086757660]]
  fromLab = [[1.0, 0.3963377774, 0.2158037573],
             [1.0, -0.1055613458, -0.0638541728],
             [1.0, -0.0894841775, -1.2914855480]]
  fromLms = [[4.0767416621, -3.3077115913, 0.2309699292],
             [-1.2684380046, 2.6097574011, -0.3413193965],
             [-0.0041960863, -0.7034186147, 1.7076147010]]

func times(m: array[3, array[3, float]], v: array[3, float]): array[3, float] =
  ## A 3 by 3 matrix times a vector: the first matmul of this repository.
  for i in 0 .. 2:
    for j in 0 .. 2: result[i] += m[i][j] * v[j]

func oklab(c: Rgb): Lab =
  var lms = toLms.times([linear(c[0]), linear(c[1]), linear(c[2])])
  for x in lms.mitems: x = cbrt(x)
  toLab.times(lms)

func srgb(c: Lab): Rgb =
  var lms = fromLab.times(c)
  for x in lms.mitems: x = x * x * x
  let light = fromLms.times(lms)
  [screen(light[0]), screen(light[1]), screen(light[2])]

func mix*(a, b: Rgb, share: float): Rgb =
  ## `color-mix(in oklab, a share%, b)`.
  let (x, y, t) = (oklab(a), oklab(b), share / 100)
  srgb([x[0] * t + y[0] * (1 - t), x[1] * t + y[1] * (1 - t), x[2] * t + y[2] * (1 - t)])

func luminance(c: Rgb): float =
  0.2126 * linear(c[0]) + 0.7152 * linear(c[1]) + 0.0722 * linear(c[2])

func contrast*(a, b: Rgb): float =
  ## The WCAG contrast ratio of two colours, from 1 (the same) to 21 (black on white).
  let (x, y) = (luminance(a), luminance(b))
  (max(x, y) + 0.05) / (min(x, y) + 0.05)
