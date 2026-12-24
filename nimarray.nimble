# Package

version       = "0.0.1"
author        = "Pietro Peterlongo"
description   = "An array for Nim and Nimony: the functions of the Array API standard, with NumPy's values"
license       = "MIT"
srcDir        = "src"

# Dependencies
#
# The library needs only the standard library, and one source compiles on Nim 2.4 and on Nimony
# (decisions 0002 and 0006). The pages (docs/) use nimib and tabelline, pinned by commit in
# deps.lock and cloned by `sh tools/setup.sh`.

requires "nim >= 2.4.0"
