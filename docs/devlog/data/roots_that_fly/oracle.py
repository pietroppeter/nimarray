# /// script
# dependencies = ["mpmath==1.3.0"]
# ///
# The roots with 60 digits, from the exact coefficients, for check.nim of the post Roots that fly: writes expected.nim beside this file.
#   uv run docs/devlog/data/roots_that_fly/oracle.py
from pathlib import Path
from mpmath import mp, mpf, polyroots

mp.dps = 60


def coefficients(roots):
    c = [mpf(1)]
    for r in roots:
        c = [a - r * b for a, b in zip(c + [mpf(0)], [mpf(0)] + c)]
    return c


def roots(c):
    return sorted(polyroots(c, maxsteps=1000, extraprec=600), key=lambda z: (z.real, z.imag))


starts = {
    "oneToTwenty": coefficients([mpf(k) for k in range(1, 21)]),
    "centred": coefficients([mpf(k) - mpf(21) / 2 for k in range(1, 21)]),
    "circle": [mpf(1)] + [mpf(0)] * 19 + [mpf(-1)],
}


def after(name, by):
    c = list(starts[name])
    c[1] += by
    return roots(c)


def complex_pairs(by):
    return sum(1 for z in after("oneToTwenty", by) if z.imag > mpf(10) ** -25)


def first_meeting(sign):
    # The smallest change after which two roots have met and left the line, by halving.
    low, high = mpf(2) ** -36, mpf(2) ** -30
    for _ in range(60):
        middle = (low + high) / 2
        if complex_pairs(sign * middle):
            high = middle
        else:
            low = middle
    z = [z for z in after("oneToTwenty", sign * high) if z.imag > mpf(10) ** -25][0]
    return high, z.real


lines = [
    "## The roots with 60 digits, from exact coefficients, after a change in the coefficient of x¹⁹. Written by oracle.py; do not edit.",
    "import starts",
    "",
    "type Expected* = object",
    "  start*: Start",
    "  by*: float            ## the change",
    "  roots*: seq[float]    ## a real and an imaginary part for each",
    "",
    "proc expected*(): seq[Expected] =",
    "  result = @[]",
]
for name in starts:
    for sign in (-1, 1):
        for power in (-40, -30, -23, -15, -5):
            by = sign * mpf(2) ** power
            flat = ", ".join(repr(float(x)) for z in after(name, by) for x in (z.real, z.imag))
            lines.append(f"  result.add Expected(start: {name}, by: {float(by)!r}, roots: @[{flat}])")
lines += ["", "const"]
for sign, word in ((-1, "Down"), (1, "Up")):
    by, place = first_meeting(sign)
    lines.append(f"  meets{word}* = (by: {float(by)!r}, at: {float(place)!r})    ## the smallest change that makes two roots meet, and where")
Path(__file__).with_name("expected.nim").write_text("\n".join(lines) + "\n")
print(lines[-2], lines[-1], sep="\n")
