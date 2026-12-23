# The library in src/; the pages' dependencies are on the path from nim.cfg.
import std/os
switch("path", thisDir() / "src")
switch("hints", "off")
