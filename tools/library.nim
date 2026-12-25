## Builds nimarray's CPU backend as a static library with a C interface (decision 0003):
##
##   nim r tools/library.nim                    # build/libnimarray.a and build/nimarray.h
##   nim r tools/library.nim --out:some/folder
##
## Then a program links it, on Nim or on Nimony, and compiles without the loops of the backend:
##
##   nim c -d:nimarrayLibrary=$PWD/build/libnimarray.a program.nim
##
## The library has a Nim runtime inside, and so has the program. So that the two never meet, the objects are
## joined into one, and every name in it is made private, apart from those that start with `nimarray_`. On Linux
## `ld -r` and `objcopy` do it, on macOS Apple's `ld` alone.
import std/[os, osproc, parseopt, strutils, times]

const root = currentSourcePath.parentDir.parentDir

proc run(command: string) =
  let (output, code) = execCmdEx(command)
  if code != 0: quit("ERROR " & command & "\n" & output)

proc q(path: string): string = quoteShell(path)

var folder = root / "build"
var fast = false
for kind, key, val in getopt():
  if kind == cmdLongOption and key == "out": folder = absolutePath(val)
  elif kind == cmdLongOption and key == "debug": fast = true
  else: quit("usage: nim r tools/library.nim [--out:folder] [--debug]")

let began = epochTime()
let cache = folder / "libnimarray-objects"
createDir folder
removeDir cache
# useMalloc: memory may be given back on another thread than asked for it, one that Nim did not start
# noSignalHandler: what happens at a crash is the program's business, not the library's
run("nim c --hints:off --warnings:off --skipParentCfg:on --skipProjCfg:on --app:staticlib --noMain:on --nimMainPrefix:inside_nimarray_ " &
  "-d:useMalloc -d:noSignalHandler --mm:orc --threads:on --passC:-fPIC " & (if fast: "" else: "-d:release ") &
  "--nimcache:" & q(cache) & " --path:" & q(root / "src") & " -o:" & q(cache / "whole.a") & " " &
  q(root / "src/nimarray/capi.nim"))

let whole = cache / "nimarray.o"
var objects = ""
for file in walkFiles(cache / "*.o"): objects.add " " & q(file)
let library = folder / "libnimarray.a"
when defined(macosx):
  writeFile(cache / "names", "_nimarray_*\n")
  run("ld -r -exported_symbols_list " & q(cache / "names") & " -o " & q(whole) & objects)
else:
  run("ld -r -o " & q(whole) & objects)
  run("objcopy --wildcard --keep-global-symbol='nimarray_*' " & q(whole))
removeFile library
run("ar rcs " & q(library) & " " & q(whole))
copyFile(root / "src/nimarray/nimarray.h", folder / "nimarray.h")
echo library, ": ", formatFloat(getFileSize(library).float / 1e6, ffDecimal, 1), " MB in ",
  formatFloat(epochTime() - began, ffDecimal, 0), " s"
