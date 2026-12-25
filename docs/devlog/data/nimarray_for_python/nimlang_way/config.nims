# The hook has no option for Nim's flags yet, so they are here; Nim reads this file from the folders above a source.
switch("mm", "arc")
switch("define", "useMalloc")
switch("define", "noSignalHandler")
switch("warnings", "off")
switch("path", getEnv("NIMARRAY_SRC"))
# Nim keeps one cache for each name of a program: two targets built at once would write over each other's.
switch("nimcache", getEnv("NIMARRAY_CACHE"))
