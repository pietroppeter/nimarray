## Builds nimarray's CPU backend as a static library with a C interface (decision 0003):
##
##   nim r tools/library.nim                    # build/libnimarray.a and build/nimarray.h
##   nim r tools/library.nim --out:some/folder
##   nim r tools/library.nim --debug            # quick to build, slow to run
##   nim r tools/library.nim --header           # writes the codes of src/nimarray/nimarray.h again, and builds nothing
##
## Then a program links it, on Nim or on Nimony, and compiles without the loops of the backend:
##
##   nim c -d:nimarrayLibrary=$PWD/build/libnimarray.a program.nim
##
## The library has a Nim runtime inside, and so has the program. So that the two never meet, the objects are
## joined into one, and every name in it is made private, apart from those that start with `nimarray_`. On Linux
## `ld -r` and `objcopy` do it, on macOS Apple's `ld` alone.
import std/[algorithm, os, osproc, parseopt, sequtils, strutils, times]
import ../src/nimarray/[dtypes, ops, shapes, version]

const root = currentSourcePath.parentDir.parentDir

proc run(command: string) =
  let (output, code) = execCmdEx(command)
  if code != 0: quit("ERROR " & command & "\n" & output)

proc q(path: string): string = quoteShell(path)

var folder = root / "build"
var fast, rewrite = false
for kind, key, val in getopt():
  if kind == cmdLongOption and key == "out": folder = absolutePath(val)
  elif kind == cmdLongOption and key == "debug": fast = true
  elif kind == cmdLongOption and key == "header": rewrite = true
  else: quit("usage: nim r tools/library.nim [--out:folder] [--debug] [--header]")

# ---- The header agrees with the library

const header = root / "src/nimarray/nimarray.h"
const codesFrom = "/* ---- codes: written by tools/library.nim --header, from the enums of nimarray */\n"
const codesTo = "/* ---- end of the codes */"

proc snake(s: string): string =
  ## `bLessEqual` without its first letter, as C writes it: `LESS_EQUAL`.
  for i, c in s:
    if i > 0 and c.isUpperAscii: result.add '_'
    result.add c.toUpperAscii

proc codes[T: enum](what, prefix: string; drop: int): string =
  ## An enum of nimarray as an enum of C.
  var line = "typedef enum {\n "
  for x in T:
    let item = " NIMARRAY_" & prefix & snake(($x)[drop .. ^1]) & " = " & $ord(x) & (if x == high(T): "" else: ",")
    if line.len - line.rfind('\n') + item.len > 110: line.add "\n "
    line.add item
  result = line & "\n} nimarray_" & what & ";\n"

let written = codes[DType]("dtype_code", "", 2) & codes[UnaryOp]("unary_op", "", 1) & codes[BinaryOp]("binary_op", "", 1) &
  codes[ReduceOp]("reduce_op", "REDUCE_", 1) & codes[CopyMode]("copy_mode", "", 0) & codes[Place]("place", "", 0)
var text = readFile(header)
let first = text.find(codesFrom) + codesFrom.len
let last = text.find(codesTo)
if rewrite:
  writeFile(header, text[0 ..< first] & written & text[last .. ^1])
  quit(0)
if text[first ..< last] != written: quit("ERROR nimarray.h has other codes than nimarray: nim r tools/library.nim --header")
if "#define NIMARRAY_ABI " & $nimarrayAbi & "\n" notin text: quit("ERROR NIMARRAY_ABI in nimarray.h is not nimarrayAbi")

proc signature(declaration: string): string =
  ## A function's name and how many arguments it takes: `nimarray_copy 1`.
  let open = declaration.find('(')
  var depth = 0
  var inside = ""
  for c in declaration[open .. ^1]:
    if c == ')': dec depth
    if depth == 0: break
    if c != '(' and depth == 1: inside.add c
    if c == '(': inc depth
  # Nim's `a, b: Handle; c: cint`, C's `nimarray a, nimarray b, int c`: an argument for each mark, and one
  let n = (if inside.strip in ["", "void"]: 0 else: inside.count({',', ';'}) + 1)
  result = declaration[0 ..< open].splitWhitespace[^1].strip(chars = {'*'}) & " " & $n

proc withoutComments(c: string): string =
  var rest = c
  while (let a = rest.find("/*"); a >= 0):
    result.add rest[0 ..< a]
    rest = rest[rest.find("*/") + 2 .. ^1]
  result.add rest

let inHeader = sorted(withoutComments(text[last .. ^1].replace(codesTo)).split(';').filterIt("nimarray_" in it and '(' in it).mapIt(signature(it)))
let inLibrary = sorted(readFile(root / "src/nimarray/capi.nim").split("\nproc nimarray_")[1 .. ^1].mapIt(signature("nimarray_" & it)))
if inHeader != inLibrary:
  quit("ERROR nimarray.h and capi.nim have other functions:\n  only in nimarray.h: " &
    inHeader.filterIt(it notin inLibrary).join(", ") & "\n  only in capi.nim: " & inLibrary.filterIt(it notin inHeader).join(", "))

# ---- The library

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
copyFile(header, folder / "nimarray.h")
echo library, ": ", formatFloat(getFileSize(library).float / 1e6, ffDecimal, 1), " MB in ",
  formatFloat(epochTime() - began, ffDecimal, 0), " s"
