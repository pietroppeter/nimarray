---
title: Random numbers are NumPy's legacy ones, drawn from a generator the program makes
domain: The design of the library
status: accepted
date: 2026-12-24
---

## Context

The Array API standard has no random numbers. scikit-learn has them everywhere: its estimators
take `random_state`, and its tests are written with a seed and the numbers that seed gives. To
check a port of scikit-learn number by number, the port must draw the numbers NumPy draws.

- NumPy has two generators. The legacy one, `np.random.RandomState`, is the Mersenne Twister
  MT19937 with NumPy's old ways of making floats, integers and normal numbers from it; NumPy
  [froze its stream](https://numpy.org/neps/nep-0019-rng-policy.html) so that old results stay
  reproducible. The new one, `np.random.default_rng()`, is PCG64 with faster methods, and its
  stream may change between versions of NumPy. scikit-learn's `check_random_state` returns a
  `RandomState`.
- scikit-learn 1.10.0 writes a call of a method of `RandomState` 2,255 times (counted by
  `docs/devlog/data/the_same_random_numbers/count_draws.py`). Eleven methods make 95 in 100 of
  them: `randn`, `rand`, `randint`, `uniform`, `random_sample`, `normal`, `choice`,
  `permutation`, `standard_normal`, `shuffle`, `exponential`.
- How others spell a draw: NumPy's legacy `rng.randn(2, 3)` on a generator, or `np.random.randn`
  on one hidden in the module; NumPy's new `rng.standard_normal((2, 3))`; Julia's
  `randn(rng, 2, 3)`; PyTorch's `torch.randn(2, 3, generator=g)`; JAX's
  `jax.random.normal(key, (2, 3))`, where nothing is hidden and the key is passed every time;
  Arraymancer's `randomNormalTensor(2, 3)`, on Nim's own generator.
- The stream of words, the floats in [0, 1), the integers, the shuffles and the choices are
  made with integer arithmetic and with float arithmetic that every machine rounds the same
  way. A normal draw is `sqrt(-2 log(r) / r) * x`, and an exponential one `-log(1 - x)`: the
  logarithm is one of the functions decision 0009 lets be 2 units in the last place away,
  because no two maths libraries agree on it. Measured on 100,000 draws from seed 0
  (`normals.json` in the same folder): compiled to C on the machine the reference values were
  stored on, every draw is NumPy's bits; in JavaScript and on Nimony about 3 normal draws in
  100 are not, the farthest 3 units away, and 7 exponential ones in 100, 1 unit away.

## Decision

- nimarray has NumPy's legacy generator: `randomState(seed)` gives a `RandomState`, and the
  draws are calls on it, with NumPy's names in camelCase (`rng.randn(2, 3)`,
  `rng.randomSample(@[2, 3])`, `rng.randint(0, 10, 5)`, `rng.permutation(8)`,
  `rng.shuffle(x)`, `rng.choice(10, 3, replace = false)`, `rng.normal(0.0, 1.0, 5)`,
  `rng.uniform(-1.0, 1.0, 5)`, `rng.exponential(1.0, 5)`). A draw without a size is one number.
- It is part of `import nimarray` (the module is `src/nimarray/random.nim`).
- There is no generator hidden in the library, and no generator without a seed: the same
  program draws the same numbers every time, and two parts of a program share a generator only
  by passing it.
- The numbers are made in plain Nim and handed to the backend whole: no backend has a request
  for random numbers.
- The same as NumPy means the same bits for everything that does not go through a logarithm.
  `standardNormal`, `randn` and `normal` may be 4 units in the last place away, `exponential`
  2: the draws are the same ones (which pairs are kept never depends on the logarithm), and
  the measurement is the one above. This adds a line to decision 0009's list.

Proposed by the step `random`. The first two points are the public interface. Pietro was asked
about them on a card with three options: these names in `import nimarray`, the same names in
`import nimarray/random`, or the names of NumPy's new generator on the old stream. Before
answering it he handed the choice over ("Keep working and take decision yourself. I will review
tomorrow", 24 December 2026), and the agents took the first option, the one recommended.

**Pietro's answer**, 25 December 2026. He asked why NumPy recommends the new generator: "The old one is definitely important for
reproducibility but I imagine in the future sklearn will switch to the new one". Asked then for the old one now, and the
new one beside it as a later step: yes.

## Consequences

- A line of scikit-learn that draws keeps its words: `rng.randn(n_samples, n_features)` is
  `rng.randn(nSamples, nFeatures)`.
- NumPy's new generator is not here yet. It has a step of its own on the roadmap, before the first release; the
  names it would use (`random`, `integers`, `standardNormal`) do not clash with these.
- The rarer distributions (binomial, Poisson, gamma, a normal of several dimensions, which needs
  linear algebra) are not here: each is a port of NumPy's legacy code for it, checked the same
  way, when a step that uses scikit-learn needs it.
- A test of a port that compares normal draws compares within a tolerance in a browser and on
  Nimony, and to the bit when compiled to C on Linux.
- Making the numbers outside the backend means a backend on a GPU receives them from the CPU.
  A backend that draws its own would not draw NumPy's.
