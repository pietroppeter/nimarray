## The guide's examples on complex numbers: how one is typed, its two parts, what is refused.
import nimarray

# ---- make
let z = asarray(@[3 + 4'j, 1 - 1'j, 2'j])
echo z, " ", dtype(z)
echo abs(z)
echo z * 1'j + 1

# ---- wave
let turns = arange(4) / 4
let circle = exp(2'j * pi * turns)
echo real(round(circle))
echo imag(round(circle))

# ---- parts
z.real += 10
imag(z)[0] = 0
echo z
echo conj(z)
echo complex(asarray(@[1.0, 2.0]), asarray(@[0.5, -0.5]))

# ---- number
let w = toComplexes(z)[1]
echo w, " ", w.re, " ", w.im, " ", abs(3 + 4'j)

# ---- refuse
echo fails(sort(z)), " ", fails(max(z)), " ", fails(astype(z, dtFloat64))
echo sort(abs(asarray(@[3 + 4'j, 1'j])))
