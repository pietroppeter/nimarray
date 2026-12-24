# Writes surface.json: how each library spells the things a formula is made of. The cells are
# typed here by hand, each read from the library's own source or documents at the commit named
# in "libraries"; this script only lays them out as data and checks that no cell is missing.
#
#   python3 surface.py > surface.json
import json, sys

libraries = [
    # name, what it is, where it was read, commit or version, link
    ("nimarray", "this library, on the branch of the step Operators and brackets", "src/nimarray/operators.nim, brackets.nim", "pull request 61", "https://github.com/pietroppeter/nimarray/pull/61"),
    ("Arraymancer", "Nim's tensor library: any number of axes", "src/arraymancer/tensor/operators_*.nim, accessors_macros_*.nim, docs/", "544515d", "https://github.com/mratsim/Arraymancer/tree/544515d"),
    ("neo", "Nim: vectors and matrices over BLAS", "neo/dense.nim, README.md", "6c6a81c", "https://github.com/andreaferretti/neo/tree/6c6a81c"),
    ("manu", "Nim: matrices, a port of Java's JAMA", "manu/matrix.nim", "7da3cb3", "https://github.com/planetis-m/manu/tree/7da3cb3"),
    ("NumPy", "Python's array", "doc/source/user/basics.indexing.rst, PEP 465", "2.5.5", "https://numpy.org/doc/stable/user/basics.indexing.html"),
    ("Array API standard", "what Python's array libraries agreed on", "spec/2025.12/API_specification/indexing.rst, array_object.py", "2025.12", "https://data-apis.org/array-api/2025.12/API_specification/indexing.html"),
    ("Julia", "arrays are in the language", "doc/src/manual/arrays.md, mathematical-operations.md", "703e205", "https://github.com/JuliaLang/julia/blob/703e205/doc/src/manual/arrays.md"),
    ("R", "vectors and matrices are in the language", "doc/manual/R-lang.texi", "f9af50d", "https://github.com/wch/r-source/blob/f9af50d/doc/manual/R-lang.texi"),
    ("ndarray", "Rust's array crate", "src/doc/ndarray_for_numpy_users/mod.rs, src/impl_ops.rs", "53df84a", "https://github.com/rust-ndarray/ndarray/blob/53df84a/src/doc/ndarray_for_numpy_users/mod.rs"),
]
order = [l[0] for l in libraries]

# For each thing: its question, then one cell per library, in the order above: (code, note).
things = [
    ("product", "Multiplying", "Two arrays, item by item; and a matrix product.", [
        ("a * b\na @ b", "`@` in parentheses beside another operator; `matmul(a, b)` too"),
        ("a *. b\na * b", "`*` is the matrix product; a dot marks item by item"),
        ("a |*| b\na * b", "`*` is the matrix product"),
        ("a *. b\na * b", "`*` is the matrix product"),
        ("a * b\na @ b", "`@` since Python 3.5, as strong as `*`"),
        ("a * b\na @ b", "as NumPy"),
        ("a .* b\na * b", "`*` is the matrix product; a dot in front broadcasts any operator"),
        ("a * b\na %*% b", "`%*%` is as strong as `*`"),
        ("&a * &b\na.dot(&b)", "no operator for the matrix product"),
    ]),
    ("division", "Dividing whole numbers", "The quotient and the remainder of -7 by 2, on arrays.", [
        ("a // b\na % b", "rounds down, as Python: -4 and 1. No `div`, no `mod`"),
        ("a div 2\na mod b", "Nim's own: towards zero, -3 and -1. `div` only by one number"),
        ("", "none"),
        ("", "none"),
        ("a // b\na % b", "rounds down: -4 and 1"),
        ("a // b\na % b", "rounds down; the remainder has the sign of the divisor"),
        ("a .÷ b\na .% b", "towards zero: -3 and -1. `fld.(a, b)` and `mod.(a, b)` round down"),
        ("a %/% b\na %% b", "rounds down: -4 and 1"),
        ("&a / &b\n&a % &b", "Rust's own on integers: towards zero"),
    ]),
    ("power", "A power", "Every item squared.", [
        ("a * a", "no power yet; `^` is planned"),
        ("a ^. 2.0", "floats, to one number"),
        ("", "none"),
        ("", "none"),
        ("a ** 2", ""),
        ("a ** 2", ""),
        ("a .^ 2", "`a ^ 2` is the matrix times itself"),
        ("a ^ 2", ""),
        ("a.mapv(|x| x.powi(2))", "no operator"),
    ]),
    ("compare", "Comparing", "Which items are equal; and whether the two arrays are equal.", [
        ("a == b\ntoBool(all(a == b))", "`==` answers with an array of bools"),
        ("a ==. b\na == b", "`==` answers with one bool; a dot for item by item"),
        ("a == b", "one bool; `=~` for nearly equal. Nothing item by item"),
        ("", "none"),
        ("a == b\nnp.array_equal(a, b)", "`==` answers with an array of bools"),
        ("a == b\nall(a == b)", "as NumPy"),
        ("a .== b\na == b", "`==` answers with one Bool"),
        ("a == b\nidentical(a, b)", "`==` answers item by item"),
        ("a == b", "one bool. Item by item is `Zip` or `mapv`"),
    ]),
    ("inplace", "Changing an array where it is", "Adding b into a's own numbers.", [
        ("a += b", "writes into `a`'s numbers; everything that shares them sees it"),
        ("a += b\na +.= b", "on a `var`; the dotted one broadcasts"),
        ("a += b", "on a `var`"),
        ("a += b\na *.= b", "on a `var`"),
        ("a += b", "writes into `a`'s numbers"),
        ("a += b", "allowed; the standard advises against it on what may be a view"),
        ("a .+= b", "`a += b` makes a new array and gives it the name `a`"),
        ("a <- a + b", "nothing in place: R copies"),
        ("a += &b", "on a `mut`"),
    ]),
    ("element", "One element", "Row 1, column 2 (the second and third, counting from 0): reading it, and adding 1 to it.", [
        ("a[1, 2]\na[1, 2] += 1", "an array with no axes that shares the numbers; `toFloat(a[1, 2])` is the number"),
        ("a[1, 2]\na[1, 2] += 1.0", "the number itself (decided when compiling: every index is a whole number)"),
        ("m[1, 2]\nm[1, 2] += 1.0", "the number itself"),
        ("m[1, 2]\nm[1, 2] += 1.0", "the number itself"),
        ("a[1, 2]\na[1, 2] += 1", "a NumPy number, a copy. Python turns `+=` into a read, an addition and a write"),
        ("a[1, 2]", "\"the result must be a zero-dimensional array\"; shared or copied is left open"),
        ("a[2, 3]\na[2, 3] += 1", "the number itself; counts from 1"),
        ("a[2, 3]\na[2, 3] <- a[2, 3] + 1", "a vector of length one (R has no single numbers); counts from 1"),
        ("a[[1, 2]]\na[[1, 2]] += 1.", "the element, as a place"),
    ]),
    ("range", "A range of rows", "The first two rows.", [
        ("a[0 .. 1]\na[0 ..< 2]", "from 0; `..` includes its end; shares the numbers"),
        ("a[0..1, _]\na[0..<2, _]", "from 0; `..` includes its end; shares the numbers"),
        ("m[0 .. 1, All]", "from 0; includes its end; shares the numbers"),
        ("m[0 .. 1, 0 .. ^1]", "from 0; includes its end; a copy"),
        ("a[0:2]", "from 0; the end is left out; shares the numbers"),
        ("a[0:2]", "from 0; the end is left out; shared or copied is left open"),
        ("a[1:2, :]", "from 1; includes its end; a copy (`@view a[1:2, :]` shares)"),
        ("a[1:2, ]", "from 1; includes its end; a copy"),
        ("a.slice(s![0..2, ..])", "from 0; the end is left out (`..=` includes it); shares the numbers"),
    ]),
    ("end", "Counting from the end", "The last item; and all but the last.", [
        ("a[^1]\na[0 .. ^2]", "Nim's `^`. A negative number is refused"),
        ("a[^1]\na[_..^2]", "Nim's `^`"),
        ("v[^1]", "Nim's `^`, on a vector"),
        ("m[0 .. ^2, 0 .. ^1]", "Nim's `^`, in a range"),
        ("a[-1]\na[:-1]", "a negative number counts from the end"),
        ("a[-1]\na[:-1]", "as NumPy"),
        ("a[end]\na[1:end-1]", "the word `end`"),
        ("a[length(a)]\na[-length(a)]", "a negative number means \"all but this one\""),
        ("a[a.len() - 1]\na.slice(s![..-1])", "a negative number only inside `s![]`"),
    ]),
    ("whole", "A whole axis", "The first column: every row, one column.", [
        ("a[_, 0]", "`_`, as Arraymancer"),
        ("a[_, 0]", "`_`"),
        ("m.column(0)\nm[All, 0 .. 0]", "the type `All`"),
        ("m[0 .. ^1, 0 .. 0]", "a full range"),
        ("a[:, 0]", "a colon alone"),
        ("a[:, 0]", "as NumPy"),
        ("a[:, 1]", "a colon alone"),
        ("a[, 1]", "nothing at all"),
        ("a.column(0)\na.slice(s![.., 0])", "`..`"),
    ]),
    ("step", "A step", "Every other item; and the items backwards.", [
        ("a[_ | 2]\na[^1 .. 0 | -1]", "a bar, as Arraymancer"),
        ("a[_.._|2]\na[^1..0|-1]", "a bar"),
        ("", "none"),
        ("", "none (a list of indices instead: `m[[0, 2], [1]]`)"),
        ("a[::2]\na[::-1]", "a second colon"),
        ("a[::2]\na[::-1]", "as NumPy"),
        ("a[1:2:end]\na[end:-1:1]", "the step goes in the middle"),
        ("a[seq(1, n, by = 2)]\nrev(a)", "a function"),
        ("a.slice(s![..;2])\na.slice(s![..;-1])", "a semicolon"),
    ]),
    ("mask", "A mask", "The items greater than zero; and setting the negative ones to zero.", [
        ("where(a < 0, zerosLike(a), a)", "no mask between brackets yet"),
        ("a[a >. 0]\na[a <. 0] = 0", ""),
        ("", "none"),
        ("", "none"),
        ("a[a > 0]\na[a < 0] = 0", ""),
        ("a[a > 0]", "a mask alone between the brackets"),
        ("a[a .> 0]\na[a .< 0] .= 0", ""),
        ("a[a > 0]\na[a < 0] <- 0", ""),
        ("a.mapv_inplace(|x| x.max(0.))", "no mask between brackets"),
    ]),
    ("newaxis", "A new axis", "A list of n numbers as a column, n by 1.", [
        ("a[_, newaxis]", "or `expandDims(a, 1)`"),
        ("a.unsqueeze(1)", ""),
        ("", "a vector and a matrix are two types"),
        ("", "a matrix only"),
        ("a[:, None]", "or `np.newaxis`, or `np.expand_dims(a, 1)`"),
        ("a[:, None]", "or `expand_dims(a, axis=1)`"),
        ("reshape(a, :, 1)", ""),
        ("dim(a) <- c(n, 1)", ""),
        ("a.slice(s![.., NewAxis])", "or `a.insert_axis(Axis(1))`"),
    ]),
    ("transpose", "Rows as columns", "The transpose of a matrix.", [
        ("a.T", "two axes only, as the standard; `matrixTranspose(a)` is the function"),
        ("a.transpose", ""),
        ("m.t", "shares the numbers; `m.T` copies"),
        ("m.transpose", ""),
        ("a.T", ""),
        ("a.T", "two axes only; `a.mT` for a stack of matrices"),
        ("a'", "`transpose(a)`; `'` also conjugates complex numbers"),
        ("t(a)", ""),
        ("a.t()", ""),
    ]),
]

out = {"about": "How each library spells the things a formula is made of: typed by hand in surface.py, each cell read from the library's own source or documents.",
       "libraries": [{"name": n, "what": w, "read": r, "at": at, "link": link} for n, w, r, at, link in libraries],
       "things": []}
for key, title, question, cells in things:
    if len(cells) != len(order):
        sys.exit(f"ERROR {key}: {len(cells)} cells for {len(order)} libraries")
    out["things"].append({"key": key, "title": title, "question": question,
                          "cells": [{"library": lib, "code": code, "note": note} for lib, (code, note) in zip(order, cells)]})
json.dump(out, sys.stdout, indent=1, ensure_ascii=False)
