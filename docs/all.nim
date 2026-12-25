## Builds every page in one program: `nim r docs/all.nim`.
## A page is a nimib notebook in docs/ or docs/devlog/; each renders when its module is
## initialised, in import order. A new page adds its name to the first import. A post adds
## nothing: every notebook in docs/devlog/ is found and imported, so two branches that each add
## a post do not meet in this file.
import std/[macros, os, algorithm, strutils]
{.warning[UnusedImport]: off.}
import index, guide, roadmap, coverage, benchmark, api, backends, side_quests, two_compilers, upstream, switches, agents, decisions, human_decisions
import llms   # not a page: the files for agents (llms.txt, the Reference in Markdown and JSON)
import devlog/index as devlogIndex

macro importPosts(): untyped =
  ## An import for every docs/devlog/*.nim but the index, sorted by name.
  var names: seq[string]
  for kind, path in walkDir(currentSourcePath().parentDir / "devlog"):
    if kind == pcFile and path.endsWith(".nim") and path.extractFilename != "index.nim":
      names.add path.changeFileExt("")
  names.sort()
  result = newStmtList()
  for name in names:
    # the whole path: an import made by a macro is not looked up beside this file
    result.add newTree(nnkImportStmt, newLit(name))

importPosts()
