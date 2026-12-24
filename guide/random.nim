## The guide's random numbers: a generator with a seed, and NumPy's draws from it.
import nimarray

# ---- seed
let rng = randomState(42)
echo rng.randint(0, 10, 5)
echo rng.randint(0, 10, 5)
echo randomState(42).randint(0, 10, 5)

# ---- floats
let dice = randomState(0)
echo round(dice.rand(2, 3) * 1000) / 1000
echo round(dice.randn(3) * 1000) / 1000
echo round(dice.normal(170.0, 8.0, 3) * 10) / 10
echo dice.randint(1, 7), " ", dice.choice(3)

# ---- order
let deck = randomState(0)
echo deck.permutation(6)
let cards = arange(6)
deck.shuffle(cards)
echo cards
echo deck.choice(6, 3, replace = false)
echo deck.choice(asarray(@[0.5, 1.5, 2.5]), 5, p = asarray(@[0.8, 0.1, 0.1]))

# ---- split
let points = reshape(arange(12), @[6, 2])
let order = randomState(0).permutation(6)
echo take(points, order[0 .. 3], 0)
echo take(points, order[4 .. 5], 0)
