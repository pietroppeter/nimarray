## The guide's examples on Fourier transforms: a signal as a sum of waves.
import nimarray

let t = arange(200) / 200.0
let sound = sin(2.0 * pi * 5.0 * t) + sin(2.0 * pi * 12.0 * t) / 3.0

# ---- two waves
let waves = rfft(sound)
let strength = abs(waves) / 100.0
let pitch = rfftfreq(200, d = 1.0 / 200.0)
echo pitch[strength > 0.1]
echo round(strength[strength > 0.1] * 1000.0) / 1000.0

# ---- back
waves[pitch > 8.0] = 0.0
let slow = irfft(waves, n = 200)
echo toFloat(max(abs(slow - sin(2.0 * pi * 5.0 * t)))) < 1e-12

# ---- many
let pieces = reshape(sound, [4, 50])
echo rfft(pieces).shape, " ", rfft(pieces, axis = 0).shape
echo rfft(pieces, n = 64).shape
