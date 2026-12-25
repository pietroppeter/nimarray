# Changelog

Every release of nimarray, newest first. A version is `MAJOR.MINOR.PATCH` and its tag is
`vMAJOR.MINOR.PATCH`; how the numbers move is decision 0077 (*Versions and releases*, on the
site's Decisions page).

## 0.1.0 (25 December 2026)

The first version: an array for Nim to try, and to argue about. It is an experiment, and names and syntax
can still change. The user guide on the site is where to start.

**Measured against:** the Array API standard 2025.12 and NumPy 2.5.5. **Compiles on:** Nim 2.4 or later, for C
and for a web page (`nim js`), and Nimony at commit `26f2211`.

### What is here

- **One array type**, `Array`, whose element type (bool, integers, floats, complex numbers) and backend are values.
- **185 of the 226 names of the standard**: creation, elementwise functions, broadcasting, reductions, sorting,
  sets, searching, shapes, the matrix product, casts and the limits of a dtype.
- **Operators and brackets**, as Nim writes them: `a[1 .. ^1, _]`, masks, lists of positions, writes in place. Views copy nothing.
- **`randomState`**: NumPy's random numbers, the same from the same seed.
- **`import nimarray/draw`**: an array as an SVG picture or as text, with its memory if you ask.
- **One loop for a whole formula**, on Nimony, experimental: a module that says `oneLoop()` gets one loop with no temporary
  arrays for each long formula, and the same answers to the last bit (`import nimarray/oneloop`; decision 0062).
- **Backends from outside**: a program can add its own when it is built.

### What is missing

- Linear algebra beyond products, and Fourier transforms.
- Speed: plain Nim on one thread, in most cases slower than NumPy on large arrays.
- A second backend that computes: beside the CPU one there is only a small one that records.
