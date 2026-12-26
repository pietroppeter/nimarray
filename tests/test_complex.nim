## Complex numbers: what the referee's values do not say. What fails, with an answer to write instead
## (no order, no silent cast to a real number), that the real and the imaginary part are places in the
## array and not copies, what a number typed in a program is, and that a number alone and an array of one
## answer alike. The values are the referee's business (tests/test_referee.nim).
import std/assertions
when defined(nimony): import std/syncio
import narry
import narry/defaults

include narry/compat/canfail

proc numbers() =
  # a number as a program types it
  let z = 1 + 2'j
  assert z.re == 1.0 and z.im == 2.0
  assert $z == "1.0+2.0j" and $(1 - 2'j) == "1.0-2.0j" and $(0.5'j) == "0.0+0.5j" and $(-z) == "-1.0-2.0j"
  assert z == complex(1.0, 2.0) and not (z == conj(z)) and conj(conj(z)) == z
  assert z * 2 == 2 * z and z * 0.5 == 0.5 * z and z + 1 == 1.0 + z and 1 - z == -(z - 1)
  assert 1'j * 1'j == complex(-1.0, 0.0) and z / z == complex(1.0, 0.0) and 1 / 2'j == complex(0.0, -0.5)
  assert abs(3 - 4'j) == 5.0 and exp(0'j) == complex(1.0, 0.0)
  # what overflows in the textbook formulas does not here
  let size = abs(complex(3.0e200, 4.0e200)) / 5.0e200
  assert size > 0.999999999999 and size < 1.000000000001 and complex(1.0e200, 1.0e200) / complex(1.0e200, 1.0e200) == complex(1.0, 0.0)

proc arrays() {.canFail.} =
  for backend in Backend:
    if not held(dtComplex128, backend): continue
    let z = asarray(@[1 + 2'j, 3 - 4'j, 0.5'j], backend = backend)
    assert dtype(z) == dtComplex128 and backend(z) == backend and shape(z) == @[3]
    assert $z == "[1.0+2.0j, 3.0-4.0j, 0.0+0.5j]"
    assert toComplexes(z)[1] == 3 - 4'j and toComplexes(z)[2] == 0.5'j and toComplex(sum(z)) == 4 - 1.5'j
    # a number beside an array takes the array's precision; beside a real one it makes it complex
    let single = asarray(@[1.0, 2.0], dtFloat32, backend)
    assert dtype(single + 1'j) == dtComplex64 and dtype(2'j * asarray(@[1, 2], backend = backend)) == dtComplex128
    assert dtype(astype(z, dtComplex64) * (1 + 1'j)) == dtComplex64 and dtype(z * 2) == dtComplex128
    # the parts, the modulus and the variance are real numbers
    for y in [real(z), imag(z), abs(z), variance(z), std(z)]: assert dtype(y) == dtFloat64
    assert dtype(abs(astype(z, dtComplex64))) == dtFloat32 and dtype(real(astype(z, dtComplex64))) == dtFloat32
    assert toBool(all(complex(real(z), imag(z)) == z))
    let x = asarray(@[1.0, 2.0], backend = backend)
    assert toBool(all(conj(x) == x)) and toBool(all(real(x) == x)) and toBool(all(imag(x) == 0.0))
    assert toBool(all(complex(x, 1) == x + 1'j)) and toBool(all(complex(0, x) == x * 1'j))
    # a number alone and an array of one number answer alike
    let (a, b) = (0.1 + 0.7'j, 1.3 - 2.9'j)
    let (one, two) = (asarray(@[a], backend = backend), asarray(@[b], backend = backend))
    assert toComplexes(one * two)[0] == a * b and toComplexes(one / two)[0] == a / b and toComplexes(exp(one))[0] == exp(a)
    when defined(nimony) and defined(narryLibrary):
      # the library was built by Nim 2, with C's `hypot`; the number alone gets Nimony's own (the page Nim 2 and Nimony)
      assert abs(toFloats(abs(one))[0] - abs(a)) <= 1e-15
    else:
      assert toFloats(abs(one))[0] == abs(a)

proc refused() {.canFail.} =
  for backend in Backend:
    if not held(dtComplex128, backend): continue
    let z = asarray(@[1 + 2'j, 3 - 4'j], backend = backend)
    let mask = z == z
    # complex numbers have no order (decision 0052)
    assert fails(z < z) and fails(z <= z) and fails(z > z) and fails(z >= z) and fails(max(z)) and fails(min(z))
    assert fails(argmax(z)) and fails(argmin(z)) and fails(sort(z)) and fails(argsort(z)) and fails(maximum(z, z)) and
      fails(minimum(z, z)) and fails(clip(z, 0.0, 1.0)) and fails(searchsorted(z, z)) and fails(uniqueValues(z))
    # and no function that rounds towards an end, or an angle of two sides
    assert fails(floor(z)) and fails(ceil(z)) and fails(trunc(z)) and fails(z // z) and fails(z % z) and fails(atan2(z, z)) and
      fails(hypot(z, z)) and fails(logaddexp(z, z)) and fails(signbit(z)) and fails(z and z)
    # nor a real number that they are, but for zero or not
    for d in DType:
      if isComplex(d): assert dtype(astype(z, d)) == d
      elif d == dtBool: assert toBool(all(astype(z, d)))
      else: assert fails(astype(z, d))
    assert fails(toFloats(z)) and fails(toFloat(sum(z))) and fails(toFloats(z[mask]))
    # what is meant can be said
    assert toFloats(max(abs(z))) == @[5.0] and toFloats(sort(real(z))) == @[1.0, 3.0]
    # two parts make a complex number, and must be real
    assert fails(complex(z, z)) and fails(complex(real(z), asarray(@[1.0, 2.0, 3.0], backend = backend)))

proc places() {.canFail.} =
  # the parts are views: they share the array's numbers, and are written
  var z = asarray(@[@[1 + 2'j, 3 - 4'j], @[0.5'j, 7 + 0'j]])
  let x = real(z)
  z[0, 0] = 10 + 1'j
  assert toFloats(x) == @[10.0, 3.0, 0.0, 7.0]
  z.real[1] = 5
  z.imag += 1
  imag(z)[_, 0] *= 2
  assert $z == "[[10.0+4.0j, 3.0-3.0j], [5.0+3.0j, 5.0+1.0j]]"
  # through a view of a view too: a row, turned, its imaginary part
  z.T[_ | -1].imag -= 1
  assert $imag(z) == "[[3.0, -4.0], [2.0, 0.0]]"
  z[_, 1].real[_] = 0.0
  assert $z == "[[10.0+3.0j, 0.0-4.0j], [5.0+2.0j, 0.0+0.0j]]"
  # writing a real array or a real number makes the imaginary part zero; a complex one has no place in a real array
  z[0] = asarray(@[1, 2])
  z[1, 0] = 3
  assert $z == "[[1.0+0.0j, 2.0+0.0j], [3.0+0.0j, 0.0+0.0j]]"
  var r = asarray(@[1.0, 2.0])
  assert refuses((r[0] = 1'j)) and refuses(r += 1'j) and refuses(r *= z[0])
  # the imaginary part of a real array is zeros nobody can write, as in NumPy; its real part is itself
  assert refuses((imag(r)[0] = 1)) and refuses((r.imag += 1))
  r.real += 1
  assert toFloats(r) == @[2.0, 3.0]
  # a part of what a mask picked is a part of a copy (decision 0053)
  let some = abs(z) > 1
  assert refuses((z[some].real += 1)) and refuses((real(z[some])[0] = 1))
  z[some] += 1'j
  assert $z == "[[1.0+0.0j, 2.0+1.0j], [3.0+1.0j, 0.0+0.0j]]"
  # a locked array locks its parts
  z.writeable = false
  assert refuses((z.real += 1)) and refuses((z[0, 0] = 1'j))

proc strides() {.canFail.} =
  # the numbers lie as NumPy's do, two floats each, and a part steps over the other
  let z = zeros(@[2, 3], dtComplex64)
  assert strides(z) == @[3, 1] and strides(real(z)) == @[6, 2] and strides(imag(z)) == @[6, 2]
  assert strides(imag(z).T) == @[2, 6]
  assert strides(conj(z.T)) == @[1, 3]          # a new array keeps its argument's order

numbers()
when defined(narryStop):
  arrays()
  refused()
  places()
  strides()
else:
  try:
    arrays()
    refused()
    places()
    strides()
  except ArrayError as error:
    echo error.msg
    assert false
