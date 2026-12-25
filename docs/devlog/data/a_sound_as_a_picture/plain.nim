## The fast Fourier transform with loops over two seqs of floats, for the timings and as a second
## opinion: the same joining of halves as `fourier` of sound.nim, one signal at a time, in place.
import std/math

type Turns* = object
  ## The turning factors for signals of n samples, made once.
  re*, im*: seq[float]

proc turnsFor*(n: int): Turns =
  result = Turns(re: @[], im: @[])
  for k in 0 ..< n div 2:
    result.re.add cos(2.0 * PI * float(k) / float(n))
    result.im.add -sin(2.0 * PI * float(k) / float(n))

proc plainFourier*(re, im: var seq[float]; start, n: int; turns: Turns) =
  ## Transforms the n numbers from `start` on. n is a power of two.
  # put every number where the halving of the places would send it
  var j = 0
  for i in 1 ..< n:
    var bit = n div 2
    while j >= bit and bit > 0:
      j = j - bit
      bit = bit div 2
    j = j + bit
    if i < j:
      let (a, b) = (re[start + i], im[start + i])
      re[start + i] = re[start + j]
      im[start + i] = im[start + j]
      re[start + j] = a
      im[start + j] = b
  # and join: pairs, fours, eights ...
  var found = 1
  while found < n:
    let stride = n div (2 * found)
    var first = 0
    while first < n:
      for k in 0 ..< found:
        let e = start + first + k
        let o = e + found
        let (wr, wi) = (turns.re[k * stride], turns.im[k * stride])
        let r = wr * re[o] - wi * im[o]
        let i = wr * im[o] + wi * re[o]
        re[o] = re[e] - r
        im[o] = im[e] - i
        re[e] = re[e] + r
        im[e] = im[e] + i
      first = first + 2 * found
    found = 2 * found
