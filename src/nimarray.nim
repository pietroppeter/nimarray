## nimarray: an array for Nim and Nimony, with the functions of the Array API standard and
## NumPy's values.
##
## The entry point. An array is one type, `Array`; what it holds is its dtype and where its
## numbers live is its backend, both values (decisions 0011 and 0015). This file and everything
## it imports compile on Nim 2.4, on Nimony and with `nim js` (decisions 0002 and 0008).

import nimarray/[version, dtypes, complexnumbers, values, scalars, shapes, reshaping, ops, backend, functions, linalg, decompositions, fourier, limits, operators, withnumbers, brackets, random]
import nimarray/compat/[failing, single, printing, inplace]
export version, dtypes, complexnumbers, values, scalars, shapes, reshaping, ops, backend, functions, linalg, decompositions, fourier, limits, operators, withnumbers, brackets, random, failing, single, printing, inplace
