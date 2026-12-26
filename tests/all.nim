## Every test in one program: `nim r tests/all.nim` on Nim, `sh tools/nimonytest.sh` on Nimony,
## `nim js -d:nodejs -r tests/all.nim` on JavaScript.
## A test is a module of asserts that runs when it is imported; a new one adds its name here.
when defined(nimony):
  import std/syncio   # Nimony's `echo` lives here; Nim's is in `system`
import test_version
import test_two_compilers
import test_dtypes
import test_casting
import test_backends
import test_views
import test_first_lines
import test_orders
import test_functions
import test_operators
import test_withnumbers
import test_indexing
import test_elementwise
import test_complex
import test_shapes
import test_referee
import test_attributes
import test_formulas
import test_fits
import test_decompositions
import test_factors
import test_optimize
import test_logistic_regression
import test_linear_models
import test_scipy_elementwise
import test_scipy_linalg
import test_triangles
import test_draw
import test_open
import test_random
import test_reuse
import test_tape
import test_pieces
import test_copies
import test_nan
import test_identities
import test_float32
import test_half_the_digits
import test_short_rows
import test_wide
import test_linalg
import test_fourier
import test_systems
import test_one_loop

echo "ok: 43 test files"
