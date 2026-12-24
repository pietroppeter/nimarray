## The files for agents: `llms.txt` and what it leads to are whole, short and up to date
## (decision 0031).
##
##   nim r tools/agentfiles.nim            # checks the built site
##   nim r tools/agentfiles.nim --list     # and prints every file with its length
##
## Run it after building the pages (`nim r docs/all.nim`). It starts from `docs/llms.txt` and
## follows the links of every Markdown file it reaches. It fails when:
##
## - `llms.txt` is missing, has no `# ` title, or its `Base URL:` is not the site's address;
## - a link of `llms.txt`, or of a Markdown file it leads to, leads nowhere (a file of the
##   site, or a file of this repository on `main`, looked up in the checkout);
## - a file for agents (`.txt`, `.md`, `.json`) is longer than `limit` characters: an agent's
##   fetch tool hands over the start of a page and drops the rest, so a longer file is read
##   without its end. Split it (a module of the Reference: by section);
## - a page of the site is not in `llms.txt`: a new page adds its line to `sitePages`
##   (docs/site.nim), a post is found by itself;
## - a page does not name `llms.txt` in its head, or has a twin in Markdown beside it
##   (`index.md`) that its head does not name.
##
## It prints one `ERROR` line per problem and a summary last.
import std/[os, strutils, sets, unicode, algorithm, uri]

const
  root = currentSourcePath().parentDir.parentDir
  site = root / "docs"
  base = "https://pietroppeter.github.io/nimarray/"
  ownRaw = "https://raw.githubusercontent.com/pietroppeter/nimarray/main/"
  limit* = 80_000
    ## The longest a file for agents may be, in characters. The one fetch tool that was tried
    ## (the post Docs that agents can read) hands a model 100,000 characters of a page; the
    ## limit leaves a fifth of that for what the tool adds and for tools that give less.

func markdownLinks*(text: string): seq[string] =
  ## The targets of the `[text](target)` links of a Markdown text, code fences left out.
  var inFence = false
  for line in text.splitLines:
    if line.strip.startsWith("```"):
      inFence = not inFence
      continue
    if inFence: continue
    var i = line.find("](")
    while i >= 0:
      let stop = line.find(')', i)
      if stop < 0: break
      result.add line[i + 2 ..< stop]
      i = line.find("](", stop)

proc main() =
  var problems: seq[string]
  let llms = site / "llms.txt"
  if not fileExists(llms):
    quit "ERROR no docs/llms.txt: build the pages first (nim r docs/all.nim)"
  let text = readFile(llms)
  if not text.startsWith("# "): problems.add "llms.txt: the first line is not a `# ` title"
  if ("\nBase URL: " & base & "\n") notin text: problems.add "llms.txt: no line `Base URL: " & base & "`"

  # every file for agents that llms.txt reaches, and every page it names
  var files = @["llms.txt"]        # relative to docs/
  var pages: HashSet[string]       # pages named by llms.txt, as their index.html
  var seen = toHashSet(files)
  var next = 0
  while next < files.len:
    let file = files[next]
    inc next
    let body = readFile(site / file)
    if body.runeLen > limit:
      problems.add file & ": " & $body.runeLen & " characters, the limit is " & $limit & " (split it)"
    if not (file.endsWith(".md") or file.endsWith(".txt")): continue
    for link in markdownLinks(body):
      var href = link.split('#')[0].strip
      if href.startsWith(base): href = href[base.len .. ^1]
      if href.len == 0 or href.startsWith("mailto:"): continue
      if href.startsWith(ownRaw):
        if not fileExists(root / href[ownRaw.len .. ^1].decodeUrl):
          problems.add file & ": " & link & " (no such file in the repository)"
        continue
      if "://" in href: continue   # another site: tools/links.nim --external asks those of the pages
      var target = normalizedPath(file.parentDir / href.decodeUrl).replace('\\', '/')
      if target.startsWith("../"):
        problems.add file & ": " & link & " (leaves the site)"
        continue
      if target == "." or href.endsWith("/") or dirExists(site / target):
        target = (if target == ".": "" else: target.strip(leading = false, chars = {'/'}) & "/") & "index.html"
      if not fileExists(site / target):
        problems.add file & ": " & link & " (no " & target & ")"
      elif target.endsWith(".html"):
        if file == "llms.txt": pages.incl target
      elif target notin seen:
        seen.incl target
        files.add target

  # every page is in llms.txt and names it; a twin in Markdown is named too
  var nPages = 0
  for path in walkDirRec(site):
    if path.extractFilename != "index.html": continue
    let rel = path.relativePath(site).replace('\\', '/')
    if rel.startsWith("assets/"): continue
    inc nPages
    let html = readFile(path)
    if rel != "index.html" and rel notin pages:
      problems.add rel & ": the page is not in llms.txt (a living page adds its line to sitePages in docs/site.nim)"
    if "rel=\"describedby\"" notin html:
      problems.add rel & ": the head does not name llms.txt (rel=\"describedby\")"
    if fileExists(path.changeFileExt("md")) and "rel=\"alternate\" type=\"text/markdown\" href=\"index.md\"" notin html:
      problems.add rel & ": the page has a twin, index.md, that its head does not name (usePage's `markdown`)"

  for p in problems: echo "ERROR ", p
  var sizes: seq[(int, string)]
  for f in files: sizes.add (readFile(site / f).runeLen, f)
  sizes.sort(Descending)
  if "--list" in commandLineParams():
    for (n, f) in sizes: echo align($n, 8), "  ", f
  echo files.len, " files for agents, the longest ", sizes[0][1], " with ", sizes[0][0], " characters (limit ", limit, "), ",
       nPages, " pages, ", problems.len, " problems"
  if problems.len > 0: quit 1

when isMainModule: main()
