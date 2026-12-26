## The blocks of the pages and the page itself (`usePage`, `usePost`).
##
## A page is Markdown in `nbText`, nimib's blocks, tabelline's `nbTable`, and the blocks here:
##
## - `nbTitle kicker, title, lede`: the top of a page (a post gets it from `usePost`)
## - `nbToc`: the contents, from the `##` and `###` headings
## - `nbNote text, kind, title`: a sheet set apart (`nkPlain`, `nkInfo`, `nkReference`, `nkNim`,
##   `nkDone`, `nkWarning`, `nkQuestion`)
## - `nbCards what: nbCard(title, href, small, kind): ...`: a grid of cards; `nbPostCard` is the
##   card of a devlog post, `kindTag(kind)` the tag of its kind, `nbKinds` their legend
## - `nbKindFilter posts`: the kinds of post as tags to press, which show only the posts of one kind
## - `nbPostDays posts`: the posts day by day, a tile each, with its number, in the colour of its kind
## - `nbFold label: ...`: blocks folded away under a line to press
## - `nbHumanDecisions phase`: the decisions Pietro took in a phase, for the post that ends it
## - `nb.builtWith(path, what)`: one more file in *Everything else this page was built with*, the
##   fold at the end of a post (its data folder is already there)
## - `nbSvg svg, caption`: a drawing the page made itself (SVG text), with a caption
## - `nbArray a, caption`: a narry array, drawn by the library
## - `nbFigure caption: code`: a drawing and, under it, the code that drew it, as written
## - `nbHowMade text`: the fold *How this picture was made* under a drawing: the steps in words, the
##   code (`codeOf(file, names)` takes it from the file that has it) and the references
## - `nbShown code, printed`: Nim code and what it prints, run elsewhere (the user guide's examples)
## - `nbPipeline stages`: the parts of the library as tiles: purple while built, malachite when
##   done; with a link each, `(name, status, href)`, the whole tile is the link
## - `nbPhases phases`: the phases of the roadmap, a sheet each, with a small tile for every step
## - `status(s)`: a status as Markdown-safe text for a table cell
## - colour swatches: a small dot of the colour beside a CSS colour, written `#205ea6`
##   (or `rgb(...)`, `hsl(...)`...) as inline code in any Markdown of a page; in a tabelline
##   table, `fmtSwatch(t, "column")`; `swatch(colour)` is the dot itself
##
## No HTML in a page, no CSS, no colours: what is needed twice becomes a block here, and its CSS
## goes in `theme.nim`, from the tokens. Code fences in Markdown are highlighted at build time
## (Nim, Python, C, shell, TOML, YAML, JSON and more).

import std/[json, os, osproc, strutils, strformat, tables, times, algorithm, sequtils, base64]
import nimib
import theme, review
import tabelline
import nimaki
import narry/backend
import narry/draw
import ../tools/humandecisions
export theme, os   # os: every page builds paths with `/`

const
  repoUrl* = "https://github.com/pietroppeter/narry"
  siteUrl* = "https://pietroppeter.github.io/narry/"
  docsDir* = currentSourcePath().parentDir
  repoDir* = docsDir.parentDir

type Pin* = object
  ## What narry is measured against: `reference/PIN`, read when the pages are compiled, so
  ## every page shows the same pin (in its footer) and a new pin is one file to change.
  arrayApi*, numpy*, scipy*, scikitLearn*, nim*, nimony*, nimonyDate*: string

proc readPin(text: string): Pin =
  for line in text.splitLines:
    let kv = line.split('=', maxsplit = 1)
    if line.startsWith("#") or kv.len != 2: continue
    case kv[0]
    of "ARRAY_API": result.arrayApi = kv[1]
    of "NUMPY": result.numpy = kv[1]
    of "SCIPY": result.scipy = kv[1]
    of "SCIKIT_LEARN": result.scikitLearn = kv[1]
    of "NIM": result.nim = kv[1]
    of "NIMONY": result.nimony = kv[1]
    of "NIMONY_DATE": result.nimonyDate = kv[1]
    else: discard

const pin* = readPin(staticRead(repoDir / "reference" / "PIN"))

const
  arrayApiUrl* = "https://data-apis.org/array-api/"
  nimonyUrl* = "https://github.com/nim-lang/nimony"

func wholeNumber*(x: float): string =
  ## A float as a whole number in a sentence: `6`. Nim's `{x:.0f}` writes `6.`, with its point.
  let r = x + (if x < 0: -0.5 else: 0.5)
  $int(r)

func shortNimony*(p: Pin): string = p.nimony[0 ..< min(7, p.nimony.len)]
func link*(p: Pin): string =
  ## The pin in a sentence, as Markdown.
  "the [Array API standard](" & arrayApiUrl & p.arrayApi & "/) " & p.arrayApi & ", NumPy " & p.numpy &
    ", Nim " & p.nim & " and [Nimony](" & nimonyUrl & "/tree/" & p.nimony & ") at `" & p.shortNimony & "`"

func esc*(s: string): string = s.multiReplace(("&", "&amp;"), ("<", "&lt;"), (">", "&gt;"), ("\"", "&quot;"))
# --------------------------------------------------------------------------------- colour swatches

const colourFunctions = ["rgb(", "rgba(", "hsl(", "hsla(", "hwb(", "lab(", "lch(", "oklab(", "oklch(", "color("]

func isColour*(s: string): bool =
  ## A CSS colour written out: `#fff`, `#1f1f1f`, `#1f1f1f80`, or a colour function of numbers
  ## (`rgb(32 94 166)`, `oklch(...)`). Not a name, not `var(...)`: what a swatch can show for sure.
  if s.len in [4, 5, 7, 9] and s[0] == '#':
    return s.allCharsInSet({'#'} + HexDigits) and s.count('#') == 1
  let lower = s.toLowerAscii
  for f in colourFunctions:
    if lower.startsWith(f) and lower.endsWith(")") and lower.count('(') == 1 and
       lower[f.len ..< ^1].anyIt(it in Digits) and
       lower.allCharsInSet(Letters + Digits + {'(', ')', ' ', ',', '.', '%', '/', '-', '+'}):
      return true

func swatch*(colour: string): string =
  ## A small dot of `colour` (a colour `isColour` accepts), to put before the colour's text.
  doAssert colour.isColour, "swatch: not a colour: " & colour
  "<span class=\"swatch\" style=\"--swatch:" & esc(colour) & "\" aria-hidden=\"true\"></span>"

func withSwatches*(text: string): string =
  ## Plain text with a swatch before each word that is a colour (`#fff #f58518`), escaped for HTML.
  for i, word in pairs(text.split(' ')):
    if i > 0: result.add ' '
    result.add (if word.isColour: swatch(word) & esc(word) else: esc(word))

func swatchCodes(html: string): string =
  ## Markdown's inline code that holds just a colour (`#205ea6`) gets its swatch, so a page
  ## never needs HTML or CSS to show one.
  var at = 0
  while true:
    let open = html.find("<code>", at)
    if open < 0: break
    let close = html.find("</code>", open)
    if close < 0: break
    result.add html[at ..< open]
    let inner = html[open + 6 ..< close]
    if inner.isColour: result.add swatch(inner)
    result.add html[open .. close + 6]
    at = close + 7
  result.add html[at .. ^1]

proc fmtSwatch*(t: sink Tabella, columns: ColSel, rows = allRows()): Tabella =
  ## A tabelline column whose text holds colours (one, or several apart by spaces) shows each with
  ## its swatch; other words are left as they are: `t.fmtSwatch("default")`.
  fmt(t, columns, proc (v: Value, ctx: RenderContext): string =
    (if ctx == rcHtml: withSwatches($v) else: $v), rows)

func inline(md: string): string =
  ## Markdown for one line: the text without its paragraph.
  markdownToHtml(md).strip.replace("<p>", "").replace("</p>", "")

# ----------------------------------------------------------------------------- headings and TOC

func slugify*(s: string): string =
  ## The anchor of a heading: lowercase words joined by `-`.
  var last = '-'
  for c in s.toLowerAscii:
    if c in {'a'..'z', '0'..'9'}:
      result.add c
      last = c
    elif last != '-':
      result.add '-'
      last = '-'
  result = result.strip(chars = {'-'})

func stripInline(s: string): string =
  ## Heading text without Markdown marks or tags, for anchors and the contents.
  var inTag = false
  for c in s:
    if c == '<': inTag = true
    elif c == '>': inTag = false
    elif not inTag and c notin {'*', '`', '_'}: result.add c

func headingsOf*(markdownText: string): seq[(int, string)] =
  ## The `##` and `###` headings of a Markdown text, with their level (outside code fences).
  var fence = false
  for line in markdownText.splitLines:
    if line.strip.startsWith("```"): fence = not fence
    if fence: continue
    if line.startsWith("## "): result.add (2, line[3 .. ^1].strip.stripInline)
    elif line.startsWith("### "): result.add (3, line[4 .. ^1].strip.stripInline)

func unescapeHtml(s: string): string =
  s.multiReplace(("&lt;", "<"), ("&gt;", ">"), ("&quot;", "\""), ("&#39;", "'"), ("&amp;", "&"))

func addHeadingIds(html: string, up = false, numbered = false): string =
  ## `<h2>Text</h2>` becomes `<h2 id="text">Text</h2>`; on a page with contents (`up`), also a
  ## way back to them, and its number on a `numbered` page: both drawn by CSS, so the heading's
  ## text stays the same for anchors and quotes. An `h2` keeps its three tiles, so its number is
  ## drawn in an empty span after them.
  result = html
  for tag in ["h2", "h3"]:
    var res = ""
    var i = 0
    let open = "<" & tag & ">"
    let close = "</" & tag & ">"
    while true:
      let a = result.find(open, i)
      if a < 0: break
      let b = result.find(close, a)
      if b < 0: break
      let inner = result[a + open.len ..< b]
      res.add result[i ..< a] & "<" & tag & (if numbered: " class=\"numbered\"" else: "") & " id=\"" & slugify(unescapeHtml(stripInline(inner))) & "\">" &
        (if numbered and tag == "h2": "<span class=\"num\"></span>" else: "") & inner &
        (if up: "<a class=\"up\" href=\"#contents\" aria-label=\"Back to the contents\"></a>" else: "") & close
      i = b + close.len
    res.add result[i .. ^1]
    result = res

# --------------------------------------------------------------------------------- highlighting


type Lang = object
  names: seq[string]       ## the tags of a fence
  keywords, literals: seq[string]
  comments: seq[string]    ## what starts a comment that runs to the end of the line
  types: bool              ## Capitalised words are types (or constructors)
  atSign: bool             ## @words are meta (attributes, decorators, module attributes)

const langs = [
  Lang(names: @["rust", "rs"], comments: @["//"], types: true,
       keywords: @["as", "async", "await", "break", "const", "continue", "crate", "dyn", "else", "enum", "extern",
                   "fn", "for", "if", "impl", "in", "let", "loop", "match", "mod", "move", "mut", "pub", "ref",
                   "return", "self", "Self", "static", "struct", "super", "trait", "type", "unsafe", "use",
                   "where", "while"],
       literals: @["true", "false", "None", "Some", "Ok", "Err"]),
  Lang(names: @["wgsl"], comments: @["//"], atSign: true,
       keywords: @["const", "else", "fn", "for", "if", "let", "return", "struct", "var", "while"],
       literals: @["true", "false"]),
  Lang(names: @["js", "javascript", "ts", "typescript", "mjs"], comments: @["//"],
       keywords: @["async", "await", "break", "case", "catch", "class", "const", "continue", "default", "else",
                   "export", "extends", "for", "from", "function", "if", "import", "in", "instanceof", "let",
                   "new", "of", "return", "static", "switch", "this", "throw", "try", "typeof", "var", "while", "yield",
                   "interface", "type", "enum", "readonly", "as", "implements", "private", "public", "keyof"],
       literals: @["true", "false", "null", "undefined", "Infinity", "NaN"]),
  Lang(names: @["mermaid", "mmd"], comments: @["%%"],
       keywords: @["flowchart", "graph", "subgraph", "end", "pie", "title", "showData", "sequenceDiagram",
                   "participant", "actor", "classDiagram", "stateDiagram", "stateDiagram-v2", "erDiagram",
                   "gantt", "section", "timeline", "mindmap", "gitGraph", "journey", "quadrantChart", "xychart-beta",
                   "sankey-beta", "packet-beta", "block-beta", "architecture-beta", "kanban", "radar-beta",
                   "treemap-beta", "requirementDiagram", "C4Context", "accTitle", "accDescr", "classDef", "class",
                   "style", "linkStyle", "click", "direction", "note", "loop", "alt", "else", "opt", "par"],
       literals: @["TB", "TD", "BT", "LR", "RL"]),
  Lang(names: @["python", "py"], comments: @["#"], atSign: true,
       keywords: @["and", "as", "assert", "break", "class", "continue", "def", "del", "elif", "else", "except",
                   "finally", "for", "from", "global", "if", "import", "in", "is", "lambda", "not", "or", "pass",
                   "raise", "return", "try", "while", "with", "yield"],
       literals: @["True", "False", "None"]),
  Lang(names: @["sh", "bash", "shell", "console"], comments: @["#"],
       keywords: @["if", "then", "else", "elif", "fi", "for", "in", "do", "done", "while", "case", "esac",
                   "function", "export", "set", "cd"]),
  Lang(names: @["toml", "yaml", "yml"], comments: @["#"], literals: @["true", "false", "null"]),
  Lang(names: @["json"], literals: @["true", "false", "null"]),
  Lang(names: @["julia", "jl"], comments: @["#"], types: true,
       keywords: @["struct", "mutable", "function", "end", "for", "in", "if", "else", "return", "abstract", "type", "where"],
       literals: @["true", "false", "nothing"]),
  Lang(names: @["cpp", "c++"], comments: @["//"], types: true,
       keywords: @["auto", "const", "for", "if", "else", "return", "template", "class", "struct", "using", "namespace",
                   "int", "double", "float", "void"],
       literals: @["true", "false", "nullptr"]),
  Lang(names: @["fortran", "f90"], comments: @["!"],
       keywords: @["program", "end", "real", "integer", "dimension", "allocatable", "do", "if", "then", "else", "print",
                   "implicit", "none", "subroutine", "function", "intent", "in", "out"]),
  Lang(names: @["r"], comments: @["#"],
       keywords: @["function", "if", "else", "for", "in", "return"], literals: @["TRUE", "FALSE", "NULL", "NA"]),
  Lang(names: @["c", "h"], comments: @["//"],
       keywords: @["break", "case", "const", "continue", "default", "do", "else", "enum", "extern", "for", "goto",
                   "if", "return", "sizeof", "static", "struct", "switch", "typedef", "union", "while",
                   "int", "char", "void", "long", "short", "unsigned", "float", "double"],
       literals: @["NULL", "true", "false"]),
]

func langOf(name: string): int =
  for i, l in langs:
    if name in l.names: return i
  -1

func highlightOther*(code, lang: string): string =
  ## A small highlighter for the code that pages show but do not run: keywords, literals,
  ## strings, numbers, comments, types and function calls, with the classes of the Nim code.
  ## An unknown language is shown plain.
  let li = langOf(lang)
  if li < 0: return esc(code)
  let l = langs[li]
  func span(cls, s: string): string = "<span class=\"hljs-" & cls & "\">" & esc(s) & "</span>"
  const wordStart = {'a'..'z', 'A'..'Z', '_'}
  const wordChars = wordStart + {'0'..'9'}
  var i = 0
  while i < code.len:
    let c = code[i]
    var isComment = false
    for m in l.comments:
      # a shell `#` is a comment only at the start of a word: `$#` and `a#b` are not
      if code.continuesWith(m, i) and (m != "#" or i == 0 or code[i - 1] in {' ', '\t', '\n'}): isComment = true
    if isComment:
      var j = i
      while j < code.len and code[j] != '\n': inc j
      result.add span("comment", code[i ..< j]); i = j
    elif c == '"' or (c == '\'' and l.names[0] in ["js", "python", "sh", "toml"]):
      var j = i + 1
      while j < code.len and code[j] != c and (code[j] != '\n' or c == '"' and l.names[0] in ["rust"]):
        if code[j] == '\\': inc j
        inc j
      j = min(j + 1, code.len)
      result.add span("string", code[i ..< j]); i = j
    elif c in {'0'..'9'} and (i == 0 or code[i - 1] notin wordChars):
      var j = i
      while j < code.len and (code[j] in {'0'..'9', '_', 'x', 'o', 'b', 'e', 'a'..'f', 'A'..'F'} or
          (code[j] == '.' and j + 1 < code.len and code[j + 1] in {'0'..'9'})): inc j
      result.add span("number", code[i ..< j]); i = j
    elif c == '@' and l.atSign and i + 1 < code.len and code[i + 1] in wordStart:
      var j = i + 1
      while j < code.len and code[j] in wordChars: inc j
      result.add span("meta", code[i ..< j]); i = j
    elif c in wordStart:
      var j = i
      while j < code.len and code[j] in wordChars: inc j
      let w = code[i ..< j]
      if w in l.keywords: result.add span("keyword", w)
      elif w in l.literals: result.add span("literal", w)
      elif l.names[0] in ["toml"] and (code.continuesWith(":", j) or code.continuesWith(" =", j) or code.continuesWith("=", j)):
        result.add span("keyword", w)
      elif l.types and w[0] in {'A'..'Z'}: result.add span("type", w)
      elif j < code.len and code[j] == '(': result.add span("built_in", w)
      else: result.add esc(w)
      i = j
    elif (c == '|' and code.continuesWith("|>", i)) or (c == '-' and code.continuesWith("->", i)) or
         (c == '<' and code.continuesWith("<-", i)):
      result.add span("meta", code[i .. i + 1]); i += 2
    else:
      result.add esc($c); inc i

func highlightFences(html: string): string =
  ## Code fences in Markdown, highlighted like the code that ran: Nim with nimib's highlighter,
  ## the others with `highlightOther`.
  result = html
  const openStart = "<pre><code class=\"language-"
  const close = "</code></pre>"
  var res = ""
  var i = 0
  while true:
    let a = result.find(openStart, i)
    if a < 0: break
    let q = result.find("\">", a + openStart.len)
    let b = result.find(close, a)
    if q < 0 or b < 0: break
    let lang = result[a + openStart.len ..< q]
    let code = unescapeHtml(result[q + 2 ..< b]).strip(leading = false, chars = {'\n'})
    res.add result[i ..< a]
    res.add "<pre><code class=\"nohighlight " & esc(lang) & " hljs\">" &
      (if lang == "nim": highlightNim(code) else: highlightOther(code, lang)) & close
    i = b + close.len
  res.add result[i .. ^1]
  result = res

func wrapTables(html: string): string =
  ## A Markdown table in a box of its own, so a wide one scrolls sideways inside it.
  html.replace("<table>", "<div class=\"md-table\"><table>").replace("</table>", "</table></div>")

# ------------------------------------------------------------------------------------- the title

newNbBlock(NbTitle):
  kicker: string
  title: string
  lede: string
  toHtml:
    (if blk.kicker.len > 0: &"""<p class="kicker">{blk.kicker}</p>""" & "\n" else: "") &
      &"<h1>{inline(blk.title)}</h1>\n" &
      (if blk.lede.len > 0: &"""<div class="lede">{markdownToHtml(blk.lede)}</div>""" else: "")

proc addTitle*(nb: var Nb, kicker, title: string, lede = "") =
  nb.add newNbTitle(kicker = esc(kicker), title = title, lede = lede)

template nbTitle*(tkicker, ttitle: string, tlede = "") =
  ## The top of a page: a small line above (the kicker: what kind of page, a date), the title,
  ## and the lede, a paragraph that says what the page is for. Title and lede in Markdown.
  nb.addTitle(tkicker, ttitle, tlede)

# ---------------------------------------------------------------------------------- the contents

newNbBlock(NbToc):
  title: string
  numbered: bool
  toHtml:
    var items = ""
    var openSub = false
    var section, part = 0
    let numbered = blk.numbered or nb.doc.context{"numbered"}.getBool   # a post is numbered by `usePost`
    for b in nb.doc.blocksFlattened:
      if not (b of NbText): continue
      for (level, text) in headingsOf(b.NbText.text):
        if level == 2: (inc section; part = 0)
        else: inc part
        let number = if not numbered: ""
                     elif level == 2: &"""<span class="number">{section}</span> """
                     else: &"""<span class="number">{section}.{part}</span> """
        let link = &"""<a href="#{slugify(text)}">{number}{esc(text)}</a>"""
        if level == 2:
          if openSub: (items.add "</ol>"; openSub = false)
          if items.len > 0: items.add "</li>"
          items.add "<li>" & link
        else:
          if not openSub: (items.add "<ol>"; openSub = true)
          items.add "<li>" & link & "</li>"
    if openSub: items.add "</ol>"
    if items.len > 0: items.add "</li>"
    &"""<nav class="toc{(if numbered: " numbered" else: "")}" id="contents" aria-label="{blk.title}"><p class="toc-title">{blk.title}</p><ol>{items}</ol></nav>"""

proc addToc*(nb: var Nb, title = "Contents", numbered = false) =
  nb.doc.context["toc"] = %true   # the headings get their arrow back to it (`addHeadingIds`)
  if numbered: nb.doc.context["numbered"] = %true
  nb.add newNbToc(title = title, numbered = numbered)

template nbToc*(ttitle = "Contents", tnumbered = false) =
  ## The contents of the page: its `##` and `###` headings, found when the page is saved, each
  ## with its number (2, 2.1), as at its heading. Every page is numbered (`usePage`), so
  ## `tnumbered` no longer changes anything.
  nb.addToc(ttitle, tnumbered)

# ----------------------------------------------------------------------------------------- notes

type NoteKind* = enum
  ## What a note is about; its colour follows (`theme.nim`).
  nkPlain = "plain"        ## an aside
  nkInfo = "info"          ## information, a page to go to
  nkReference = "reference"  ## about the reference: what the Array API standard says, what NumPy does
  nkNim = "nim"            ## about Nim and Nimony: how narry does it, and why
  nkDone = "done"          ## what is done, what works, what was verified
  nkWarning = "warning"    ## something to watch out for
  nkQuestion = "question"  ## an open question, for Pietro or for a later step

newNbBlock(NbNote):
  text: string
  level: NoteKind
  title: string
  toHtml:
    &"""<div class="note {blk.level}">""" &
      (if blk.title.len > 0: &"""<span class="head">{inline(blk.title)}</span>""" else: "") &
      wrapTables(highlightFences(swatchCodes(markdownToHtml(blk.text)))) & "</div>"

proc addNote*(nb: var Nb, text: string, kind = nkPlain, title = "") =
  nb.add newNbNote(text = text, level = kind, title = title)

template nbNote*(ttext: string, tkind = nkPlain, ttitle = "") =
  ## A note beside the text, in Markdown, of a kind: `nbNote "Still to decide.", nkQuestion`.
  nb.addNote(ttext, tkind, ttitle)

# ----------------------------------------------------------------------------------------- cards

newNbBlock(NbCards of NbContainer):
  label: string
  toHtml:
    &"""<div class="cards" role="list" aria-label="{esc(blk.label)}">""" & nbContainerToHtml(blk, nb) & "</div>"

newNbBlock(NbCard of NbContainer):
  title: string
  href: string
  small: string
  level: NoteKind
  toHtml:
    let title = if blk.href.len > 0: &"""<a href="{blk.href}">{inline(blk.title)}</a>""" else: inline(blk.title)
    &"""<div class="note {blk.level}" role="listitem">""" &
      (if blk.small.len > 0: &"""<span class="num">{esc(blk.small)}</span>""" else: "") &
      &"""<span class="head">{title}</span>""" & nbContainerToHtml(blk, nb) & "</div>"

func kindTag*(kind: string): string =
  ## The kind of a post or of a step (`research`, `plan`, `build`, `tooling`, `performance`, `side`)
  ## as a small tag: its word, and a tile in the colour of the kind. For a table cell or a
  ## sentence, as `status`.
  &"""<span class="kind {kind}">{kind}</span>"""

const postCodes* = [("research", "research"), ("plan", "plan"), ("build", "build"), ("tooling", "tool"),
  ("performance", "perf"), ("side", "side"), ("release", "release")]
  ## Each kind of post and its code, the word before the dot in a post's number (`perf.3`; decision 0098).

func kindCode*(kind: string): string =
  ## The code of a kind: `tool` for `tooling`.
  for (k, code) in postCodes:
    if k == kind: return code

func kindOf(code: string): string =
  for (k, c) in postCodes:
    if c == code: return k

func refTag*(reference, kind: string): string =
  ## The number of a post as a tag, `perf.3`, in the colour of its code. A post that changed kind
  ## keeps its number, so the tag of its kind follows. A post without a number has its kind alone.
  if reference.len == 0: return kindTag(kind)
  let numbered = kindOf(reference.split('.')[0])
  &"""<span class="kind ref {numbered}">{reference}</span>""" & (if numbered == kind: "" else: " " & kindTag(kind))

newNbBlock(NbPostCard):
  title: string
  href: string
  reference: string
  stamp: string
  postKind: string
  lede: string
  toHtml:
    let id = if blk.reference.len > 0: &""" id="{blk.reference}"""" else: ""
    &"""<div class="note post {blk.postKind}" role="listitem"{id}>""" &
      &"""<span class="num">{refTag(blk.reference, blk.postKind)}<span>{esc(blk.stamp)}</span></span>""" &
      &"""<span class="head"><a href="{blk.href}">{inline(blk.title)}</a></span><p>{inline(blk.lede)}</p></div>"""

template nbPostCard*(tpost: untyped, tfolder: string) =
  ## The card of a devlog post (a `Post`), inside `nbCards`: its number as a tag (`refTag`), its date, its
  ## title as a link and its lede. The card's edge has the colour of the kind, and its number is
  ## an anchor (`devlog/#side.16`). `tfolder` is the way from the page to the devlog, such as `"../devlog/"`.
  nb.add newNbPostCard(title = tpost.title, href = tfolder & tpost.slug & "/", reference = tpost.reference,
                       stamp = tpost.stamp, postKind = tpost.kind, lede = tpost.lede)

template nbCards*(what: string, body: untyped) =
  ## A grid of cards (`nbCard`), such as the pages on the home page. `what` names it for a
  ## screen reader.
  let cards = newNbCards(label = what)
  nb.withContainer(cards):
    body
  nb.add cards

template nbCard*(heading, link, tsmall: string, tkind: NoteKind, body: untyped) =
  ## A card: a title (a link when `link` is not empty), a small line above it (or ""), a kind
  ## and blocks inside.
  let card = newNbCard(title = heading, href = link, small = tsmall, level = tkind)
  nb.withContainer(card):
    body
  nb.add card

template nbCard*(heading, link: string, body: untyped) =
  ## A card of kind `nkInfo` with a link.
  nbCard(heading, link, "", nkInfo, body)

# ------------------------------------------------------------------------------------------ fold

newNbBlock(NbFold of NbContainer):
  label: string
  toHtml:
    &"""<details class="fold"><summary>{inline(blk.label)}</summary>""" & nbContainerToHtml(blk, nb) & "</details>"

template nbFold*(tlabel: string, body: untyped) =
  ## Blocks folded away under a line to press: long listings, raw data, the detail of a proof.
  let fold = newNbFold(label = tlabel)
  nb.withContainer(fold):
    body
  nb.add fold

proc phaseDecisions(phase: int): tuple[shown, folded: string, nFolded: int] =
  let all = readDecisions()
  let n = all.count(phase = phase)
  doAssert n > 0, "no human decision is recorded for phase " & $phase
  let (own, chose, ok, handed) = (all.count(phase = phase, weight = dwOwn), all.count(phase = phase, weight = dwChose),
                                  all.count(phase = phase, weight = dwOk), all.count(phase = phase, weight = dwHanded))
  const href = "../../decisions/"
  result.shown = &"Phase {phase} has {n} [human decisions](../../human-decisions/): {own} of Pietro's own, " &
    &"{chose} chosen among options, {ok} accepted as recommended, {handed} left to the agents.\n"
  if own + chose > 0: result.shown.add "\n**Decided by Pietro**\n\n" & all.ofPhase(phase, {dwOwn, dwChose}, href)
  if handed > 0: result.shown.add "\n**Left to the agents**\n\n" & all.ofPhase(phase, {dwHanded}, href)
  (result.folded, result.nFolded) = (all.ofPhase(phase, {dwOk}, href), ok)

template nbHumanDecisions*(tphase: int) =
  ## The human decisions of a phase, one line each, read from the record: his own and the ones he
  ## left to the agents in sight, the ones he accepted as recommended folded. For the post that
  ## ends the phase, which adds in words what they say together (decision 0044).
  let decided = phaseDecisions(tphase)
  nbText decided.shown
  if decided.nFolded > 0:
    nbFold "Accepted as recommended (" & $decided.nFolded & ")":
      nbText decided.folded

# ------------------------------------------------------------------------------------- diagrams

proc nextFigure*(nb: var Nb): int =
  ## The number of the figure about to be added, on a page whose figures are numbered (every
  ## page: `usePage`), and 0 on any other. Figures are counted straight through the page, 1, 2, 3.
  if not nb.doc.context{"numbered"}.getBool: return 0
  result = nb.doc.context{"figures"}.getInt + 1
  nb.doc.context["figures"] = %result

func figureOpen(class: string, number: int): string =
  ## The opening tag of a figure; a numbered one can be linked to, `#figure-3`.
  if number > 0: &"""<figure class="{class}" id="figure-{number}">""" else: &"""<figure class="{class}">"""

func figureCaption(caption: string, number: int): string =
  ## The caption of a figure, after its number when it has one: *Figure 3*, a link to the figure itself.
  ## A numbered figure without a caption still shows its number.
  let name = if number > 0: &"""<a class="figure-number" href="#figure-{number}">Figure {number}</a>""" else: ""
  if name.len == 0 and caption.len == 0: ""
  else: "<figcaption>" & name & (if name.len > 0 and caption.len > 0: " " else: "") & inline(caption) & "</figcaption>"

newNbBlock(NbSvg):
  svg: string
  caption: string
  code: string
  number: int
  toHtml:
    figureOpen("diagram", blk.number) & blk.svg &
      (if blk.code.len > 0: "<pre class=\"drawn\"><code class=\"nohighlight nim hljs\">" & highlightNim(blk.code) & "</code></pre>"
       else: "") & figureCaption(blk.caption, blk.number) & "</figure>"

proc addSvg*(nb: var Nb, svg: string, caption = "", code = "") =
  doAssert svg.strip.startsWith("<svg"), "nbSvg: the text must be one <svg> element"
  doAssert "<script" notin svg.toLowerAscii, "nbSvg: no scripts in a drawing"
  nb.add newNbSvg(svg = svg.strip, caption = caption, code = code.strip, number = nb.nextFigure)

template nbSvg*(tsvg: string, tcaption = "", tcode = "") =
  ## A drawing made by the page itself: SVG text written by code, shown inline with a caption in
  ## Markdown. A drawing takes its colours from the tokens (`currentColor`, `var(--primary)`).
  ## `tcode` is the Nim that drew it, shown under the drawing.
  nb.addSvg(tsvg, tcaption, tcode)

proc siteDrawing*(options = drawOptions()): DrawOptions =
  ## The options of a drawing of an array on this site: the pages have the colours, so the
  ## drawing carries none of its own.
  result = options
  result.style = false

template nbArray*(a: Array, tcaption = "", options = drawOptions()) =
  ## A narry array, drawn by the library (`draw` of `narry/draw`) in the colours of the
  ## look, with a caption. For a page that is not about drawing; one that is uses `nbFigure`.
  nb.addSvg(draw(a, siteDrawing(options)), tcaption)

template nbFigure*(tcaption: string, body: untyped) =
  ## A drawing with, under it, the code that drew it, as it is written in the page, and then
  ## the caption. The code is Nim whose last line gives the SVG text of a drawing, such as
  ## `draw(a, memory = true)`; the page takes the drawing's own colours away and gives it the
  ## colours of the look (`withoutStyle`).
  let figureCode = getCode(body)
  let figureSvg: string = block:
    body
  nb.addSvg(withoutStyle(figureSvg), tcaption, figureCode)

proc declares(line, name: string): bool =
  ## Whether a line without indentation starts the declaration of `name`, or starts with `name` itself.
  var rest = line
  for word in ["proc ", "func ", "template ", "macro ", "iterator ", "let ", "const ", "var ", "type "]:
    if line.startsWith(word):
      rest = line[word.len .. ^1]
      break
  rest.startsWith(name) and (rest.len == name.len or rest[name.len] notin IdentChars or name[^1] notin IdentChars)

proc declaration(lines: seq[string]; name, file: string): string =
  ## A declaration of a Nim file, as it is written there, with the lines indented under it.
  var i = 0
  while i < lines.len and not lines[i].declares(name): inc i
  doAssert i < lines.len, "codeOf: " & file & " has no " & name
  result = lines[i]
  for j in i + 1 ..< lines.len:
    if lines[j].len > 0 and lines[j][0] notin {' ', ')', ']', '}'}: break
    result.add "\n" & lines[j]
  result = result.strip(leading = false)

proc codeFrom*(notebook, file: string; names: varargs[string]): string =
  ## What `codeOf` gives, for the notebook at the path `notebook`.
  let data = notebook.parentDir / "data" / notebook.splitFile.name / file
  let full = if file.len == 0: notebook elif fileExists(data): data else: repoDir / file
  doAssert fileExists(full), "codeOf: no file " & file
  let path = full.relativePath(repoDir).replace('\\', '/')
  let lines = readFile(full).splitLines
  var parts: seq[string] = @[]
  for name in names: parts.add declaration(lines, name, path)
  let where = if file.len == 0: "In the notebook of this page" else: "In"
  &"\n{where} [`{path.extractFilename}`]({repoUrl}/blob/main/{path}):\n\n```nim\n" & parts.join("\n\n") & "\n```\n"

template codeOf*(file: string; names: varargs[string]): string =
  ## Declarations of a Nim file as Markdown: a link to the file and their code, read when the page
  ## is built, so it is the code that ran. `file` is in the post's data folder, or a path from the
  ## root of the repository; `""` is the notebook itself. A name is a procedure, a type or a value
  ## declared at the start of a line.
  codeFrom(nb.doc.thisFile.string, file, names)

template nbHowMade*(ttext: string) =
  ## The fold under an interesting picture that says how it was made (Pietro, 25 December 2026):
  ## Markdown with the steps in words, the code (`codeOf`) and the references. A picture of
  ## `nbFigure` shows its code already.
  nbFold "How this picture was made":
    nbText ttext

newNbBlock(NbShown):
  code: string
  printed: string
  toHtml:
    "<pre><code class=\"nohighlight nim hljs\">" & highlightNim(blk.code) & "</code></pre>" &
      (if blk.printed.len > 0: "<pre class=\"nb-output\">" & esc(blk.printed) & "</pre>" else: "")

template nbShown*(tcode, tprinted: string) =
  ## Nim code and what it prints, for code that was run somewhere else than in the page: the
  ## examples of the user guide, which `tools/guide.nim` runs on the three targets. It looks
  ## as `nbCode` does.
  nb.add newNbShown(code = tcode.strip, printed = tprinted.strip(leading = false))

proc mathsHead(pageFile: string): string =
  ## What a page with formulas adds to its head: KaTeX, from `docs/assets/katex/` (nothing remote), and a few lines
  ## that draw each formula once the page is read. With `-d:singleFile`, all of it inlined, the fonts too.
  const draw = """<script>document.addEventListener("DOMContentLoaded",function(){document.querySelectorAll(".maths-tex").forEach(function(el){try{katex.render(el.getAttribute("data-tex"),el,{displayMode:true,throwOnError:false})}catch(e){}})})</script>"""
  let dir = assetsDir / "katex"
  when singleFile:
    var css = readFile(dir / "katex.min.css")
    for kind, file in walkDir(dir / "fonts"):
      let name = "fonts/" & file.extractFilename
      if name in css: css = css.replace("url(" & name & ")", "url(data:font/woff2;base64," & encode(readFile(file)) & ")")
    "<style>" & css & "</style>\n<script>" & readFile(dir / "katex.min.js") & "</script>\n" & draw
  else:
    &"""<link rel="stylesheet" href="{assetHref("katex/katex.min.css", pageFile)}">""" & "\n" &
      &"""<script defer src="{assetHref("katex/katex.min.js", pageFile)}"></script>""" & "\n" & draw

newNbBlock(NbMath):
  tex: string
  caption: string
  toHtml:
    "<figure class=\"maths\"><div class=\"maths-tex\" data-tex=\"" & esc(blk.tex) & "\"><code>" & esc(blk.tex) & "</code></div>" &
      (if blk.caption.len > 0: "<figcaption>" & inline(blk.caption) & "</figcaption>" else: "") & "</figure>"

template nbMath*(ttex: string, tcaption = "") =
  ## A formula on a line of its own, written in LaTeX and drawn by KaTeX in the reader's browser, from the site's own
  ## assets (Pietro, 25 December 2026: nimib's `useLatex` takes KaTeX from another site). Without JavaScript the
  ## reader sees the LaTeX. `tcaption`, in Markdown, says what the letters are. The first formula of a page adds
  ## KaTeX to its head.
  if nb.doc.context{"maths"}.isNil:
    nb.doc.context["maths"] = %true
    nb.doc.context["stylesheet"] = %(nb.doc.context["stylesheet"].getStr & "\n" & mathsHead(nb.doc.filename))
  nb.add newNbMath(tex = ttex.strip, caption = tcaption)

template nbAppScriptJs*(tjs: string) =
  ## The script of an interactive figure, as JavaScript that was already compiled from Nim
  ## (`nbAppScript` compiles a file beside the notebook).
  nb.add newNbAppScript(js = tjs)

template nbMermaid*(text: string, caption = "") =
  ## A diagram drawn by nimaki from Mermaid text when the page is built, in the colours of the
  ## look (`.pele` in theme.nim), with its caption, and its text folded under it.
  let drawing = try: nimaki.render(text).svg
                except CatchableError as e: raiseAssert "nbMermaid: nimaki cannot draw it: " & e.msg & "\n" & text
  nbSvg drawing, caption
  nbFold "The Mermaid text of this diagram":
    nbText "```mermaid\n" & text.strip & "\n```\n"

# --------------------------------------------------------------------------- interactive figures
#
# A figure that answers when it is pressed. Its code is Nim, compiled with `nim js` when the
# page is built and inlined in the page (no remote assets, and it works in a single file): the
# code fills every `<div class="app" data-app="NAME">` it knows. What the figure shows before
# the script runs (or without JavaScript) is `still`, a drawing made at build time.

newNbBlock(NbInteractive):
  app: string
  still: string
  caption: string
  number: int
  toHtml:
    figureOpen("interactive", blk.number) & &"""<div class="app" data-app="{esc(blk.app)}">{blk.still}</div>""" &
      figureCaption(blk.caption, blk.number) & "</figure>"

template nbInteractive*(tapp: string, tstill = "", tcaption = "") =
  ## An interactive figure, filled by the script of `nbAppScript`: `tapp` is the name the script
  ## looks for, `tstill` what is shown until it runs, `tcaption` a caption in Markdown.
  nb.add newNbInteractive(app = tapp, still = tstill, caption = tcaption, number = nb.nextFigure)

newNbBlock(NbAppScript):
  js: string
  toHtml:
    "<script>\n" & blk.js.replace("</script", "<\\/script") & "\n</script>"

proc compileJs*(nimFile: string): string =
  ## The JavaScript of a Nim program, compiled now with `nim js -d:release`.
  let outFile = getTempDir() / ("narry_" & nimFile.extractFilename.changeFileExt("js"))
  let (output, code) = execCmdEx("nim js -d:release --hints:off --warnings:off " &
                                 "--out:" & quoteShell(outFile) & " " & quoteShell(nimFile))
  doAssert code == 0, "nbAppScript: nim js failed on " & nimFile & "\n" & output
  result = readFile(outFile)

template nbAppScript*(nimFile: string) =
  ## Compiles `nimFile` (a path beside the notebook) with `nim js` and puts its JavaScript in
  ## the page, once, after the figures it fills.
  nb.add newNbAppScript(js = compileJs(nb.doc.thisFile.string.parentDir / nimFile))

# ------------------------------------------------------------------------ a look beside another
#
# The blocks of the post *The look, iterated*: a look is data (`LookCandidate`, theme.nim), shown
# as a small page in a frame, in light and in dark, whatever the page itself wears.

func looksStyle(looks: openArray[LookCandidate]): string =
  ## The classes that give an element a look's colours, shapes or fonts, and the faces of its
  ## fonts: the page that shows looks carries them itself, so it does not depend on the theme.
  result = "<style>\n"
  for (family, file, weight, style) in postFaces:
    result.add &"@font-face{{font-family:'{family}';src:url(FONTS/{file}) format('woff2');" &
      &"font-weight:{weight};font-style:{style};font-display:swap}}\n"
  for c in looks:
    result.add &".colours-{c.id} {{ {c.coloursCss} }}\n.colours-{c.id}.dark {{ {c.coloursCss(dark = true)} }}\n"
    result.add &".shapes-{c.id} {{ {c.shapesCss} }}\n.fonts-{c.id} {{ {c.fontsCss} }}\n"
  result.add "</style>"

newNbBlock(NbLooksStyle):
  styleText: string
  toHtml:
    blk.styleText

template nbLooks*(looks: openArray[LookCandidate]) =
  ## Once in a page that shows looks, before the first of them: what `nbLookSpecimen` and
  ## `nbFontSample` need (it shows nothing itself).
  nb.add newNbLooksStyle(styleText = looksStyle(looks).replace("FONTS", assetHref("fonts", nb.doc.filename)))

func specimenPage(c: LookCandidate, mode: string): string =
  let nimCode = highlightNim("let a = arange(6).reshape(2, 3)\necho a.sum(axis = 0)  # [3, 5, 7]")
  &"""<div class="specimen colours-{c.id} shapes-{c.id} fonts-{c.id}{(if mode == "dark": " dark" else: "")}">""" &
    &"""<div class="masthead"><span class="wordmark">{c.wordmark}narry</span>""" &
    &"""<span class="section">{esc(c.name)}</span><span class="cadence">{mode}</span></div>""" &
    "<h2>Two shapes become one</h2>" &
    "<p>Broadcasting stretches a shape of <code>(3, 1)</code> over one of <code>(1, 4)</code>, " &
    "as <a>the standard</a> says.</p>" &
    """<div class="note reference"><span class="head">The reference</span><p>NumPy answers with a shape of (3, 4).</p></div>""" &
    """<div class="note nim"><span class="head">Nim</span><p>The same code on Nim 2 and on Nimony.</p></div>""" &
    """<ol class="pipeline"><li class="done">creation</li><li class="started">broadcasting</li><li>linear algebra</li></ol>""" &
    &"""<pre><code class="nohighlight nim hljs">{nimCode}</code></pre>""" &
    """<div class="md-table"><table><thead><tr><th>function</th><th>Nim 2</th><th>Nimony</th></tr></thead><tbody>""" &
    """<tr><td><code>sum</code></td><td><span class="status done">done</span></td><td><span class="status done">done</span></td></tr>""" &
    """<tr><td><code>matmul</code></td><td><span class="status started">started</span></td><td><span class="status">planned</span></td></tr>""" &
    "</tbody></table></div><hr></div>"

newNbBlock(NbLookSpecimen):
  id: string
  name: string
  light: string
  dark: string
  toHtml:
    &"""<div class="looks-pair" role="img" aria-label="A small page in the look {esc(blk.name)}, in light and in dark">""" &
      &"""<div aria-hidden="true" style="display:contents">{blk.light}{blk.dark}</div></div>""" &
      &"""<p class="looks-caption">{esc(blk.name)}, light and dark.</p>"""

template nbLookSpecimen*(c: LookCandidate) =
  ## A look as a small page in a frame: its wordmark, a heading, text, two notes, three steps,
  ## code and a table, once in light and once in dark. Needs `nbLooks` before it.
  nb.add newNbLookSpecimen(id = c.id, name = c.name, light = specimenPage(c, "light"), dark = specimenPage(c, "dark"))

newNbBlock(NbFontSample):
  id: string
  who: string
  toHtml:
    &"""<div class="font-sample fonts-{blk.id}"><p class="who">{esc(blk.who)}</p>""" &
      """<p class="big">A 3 by 4 array holds 12 numbers</p>""" &
      """<p class="text">The text of a post is set like this: <em>emphasis is italic</em>, <strong>strong is heavier</strong>, """ &
      """and figures sit in a line, 0 1 2 3 4 5 6 7 8 9. Is the l of float64 a 1, and is O a 0?</p>""" &
      """<pre><code>a[1, 0:3] = [0.5, 1e-3, 100]  # Il1 O0 -> != </code></pre></div>"""

template nbFontSample*(c: LookCandidate) =
  ## The three typefaces of a look (headings, text, code) in the colours the page wears.
  nb.add newNbFontSample(id = c.id, who = c.name & ": " & c.fontNames.join(", "))

# -------------------------------------------------------------------------------------- pipeline

type Status* = enum
  ## How far a step, a stage or a module is.
  stPlanned = "planned", stStarted = "started", stDone = "done", stBlocked = "blocked",
  stLeftOut = "left out"  ## of a name of the standard: not here, by a decision

func toStatus*(s: string): Status =
  ## A status from its word; anything unknown is `planned`.
  for st in Status:
    if $st == s.strip.toLowerAscii: return st
  stPlanned

func status*(s: Status): string =
  ## A status as a table cell or a word in a sentence: `<span class="status done">done</span>`.
  &"""<span class="status {($s).replace(' ', '-')}">{s}</span>"""

newNbBlock(NbPipeline):
  stages: seq[string]
  states: seq[string]
  hrefs: seq[string]
  label: string     # a caption above the tiles, such as "Creation functions · 16"
  group: string     # a class for the list, or ""
  toHtml:
    var items = ""
    for i, s in blk.stages:
      let href = if i < blk.hrefs.len: blk.hrefs[i] else: ""
      if href.len > 0:
        items.add &"""<li class="{blk.states[i]} linked" title="{blk.states[i]}"><a href="{esc(href)}">{esc(s)}</a></li>"""
      else:
        items.add &"""<li class="{blk.states[i]}" title="{blk.states[i]}">{esc(s)}</li>"""
    let cls = if blk.group.len > 0: "pipeline " & blk.group else: "pipeline"
    let aria = if blk.label.len > 0: blk.label else: "The parts of the library and how far each is"
    let caption = if blk.label.len > 0: &"""<p class="pipeline-label">{esc(blk.label)}</p>""" else: ""
    &"""{caption}<ol class="{cls}" aria-label="{esc(aria)}">{items}</ol>"""

proc addPipeline*(nb: var Nb, stages: openArray[(string, Status)]) =
  var names, states: seq[string]
  for (name, st) in stages:
    names.add name
    states.add $st
  nb.add newNbPipeline(stages = names, states = states)

template nbPipeline*(tstages: openArray[(string, Status)]) =
  ## The steps, in order, as tiles: grey (planned), glowing purple (started), malachite
  ## (done). `nbPipeline [("concepts", stStarted), ("creation", stPlanned)]`.
  nb.addPipeline(tstages)

proc addPipeline*(nb: var Nb, stages: openArray[(string, Status, string)], label = "", kind = "") =
  var names, states, hrefs: seq[string]
  for (name, st, href) in stages:
    names.add name
    states.add $st
    hrefs.add href
  nb.add newNbPipeline(stages = names, states = states, hrefs = hrefs, label = label, group = kind)

template nbPipeline*(tstages: openArray[(string, Status, string)], label = "", kind = "") =
  ## The same tiles, each a link: `nbPipeline [("creation", stDone, "../coverage/#creation")]`,
  ## with a caption above them (`label`); `kind` is a class for the list.
  nb.addPipeline(tstages, label, kind)

# ---------------------------------------------------------------------------------------- phases

const postKinds* = ["research", "plan", "build", "tooling", "performance", "side"]
  ## `side` is a side quest (the page Side quests has the guidelines)

type PhaseTile* = object
  ## A phase of the roadmap at a glance: `atAGlance` in `site.nim` makes them.
  title*, gives*, href*: string
  status*: Status
  steps*: seq[tuple[kind: string, status: Status]]  ## one for each step, in the order of the roadmap; the kind is its post's
  now*: seq[string]    ## the titles of the steps under way

newNbBlock(NbPhases):
  phases: seq[PhaseTile]
  toHtml:
    var items = ""
    var met: seq[string]   # the kinds the legend names
    var waiting = false
    for p in blk.phases:
      var tiles = ""
      var done = 0
      for s in p.steps:
        if s.status == stDone: inc done
        else: waiting = true
        if s.kind notin met: met.add s.kind
        tiles.add &"""<i class="{s.kind} {($s.status).replace(' ', '-')}"></i>"""
      let now = if p.now.len > 0: &"""<p class="now">Now: {esc(p.now.join("; "))}</p>""" else: ""
      items.add &"""<li class="{p.status}"><p class="name"><a href="{esc(p.href)}">{esc(p.title)}</a></p>""" &
        &"""<p class="gives">{esc(p.gives)}</p>{now}""" &
        &"""<div class="steps"><span class="mosaic" aria-hidden="true">{tiles}</span>""" &
        &"""<span class="count">{done} of {p.steps.len} steps</span></div></li>"""
    var legend = ""
    for kind in postKinds:
      if kind in met: legend.add &"""<li><i class="{kind} done"></i>{(if kind == "side": "side quest" else: kind)}</li>"""
    if waiting: legend.add """<li><i class="planned"></i>still to come</li>"""
    &"""<ul class="phase-kinds" aria-label="What the colours of the tiles mean">{legend}</ul>""" &
      &"""<ol class="phases" aria-label="The phases of the work and how far each is">{items}</ol>"""

template nbPhases*(tphases: seq[PhaseTile]) =
  ## The phases, a sheet each, which is a link: its name, what it gives, the steps under way, and a
  ## mosaic with a small tile for every step, in the colour of its kind (full when done, half full
  ## under way, an outline before), under a legend of the kinds. `nbPhases loadRoadmap().atAGlance("roadmap/")`.
  nb.add newNbPhases(phases = tphases)

# ---------------------------------------------------------------------------------- devlog posts

type Post* = object
  ## A devlog post, read from the first lines of its source:
  ## `## devlog: 12 Nov 2026 17:45 research.14 | Title | Lede.` and `## kind: research`.
  slug*, date*, title*, lede*, kind*, file*: string
  reference*: string  ## `research.14`: the code of its kind and its number; never changes (decision 0098)
  hour*: string       ## what orders the posts of a day, never shown: `17:45` (UTC), or the letter of a post of the first three days
  day*: DateTime

const firstLine = "the first line must be `## devlog: 26 Dec 2026 17:45 side.17 | title | lede`: the day, the hour (UTC) and the post's number"
let lastLettered = parse("25 Dec 2026", "d MMM yyyy")
  ## until this day a letter ordered the posts, and pull requests were open with one

proc readPost*(path: string): Post =
  ## The post in a source file; `slug` is empty when the file is not a post.
  let lines = readFile(path).splitLines
  if lines.len == 0 or not lines[0].startsWith("## devlog:"): return
  let parts = lines[0]["## devlog:".len .. ^1].split('|')
  doAssert parts.len >= 3, path & ": " & firstLine
  let stamp = parts[0].strip.splitWhitespace
  doAssert stamp.len in 4 .. 5, path & ": " & firstLine
  result = Post(slug: path.splitFile.name.replace('_', '-'), date: stamp[0 .. 2].join(" "),
                title: parts[1].strip, lede: parts[2 .. ^1].join("|").strip, file: path,
                day: parse(stamp[0 .. 2].join(" "), "d MMM yyyy"),
                hour: stamp[3], reference: (if stamp.len > 4: stamp[4] else: ""), kind: "research")
  if lines.len > 1 and lines[1].startsWith("## kind:"):
    result.kind = lines[1]["## kind:".len .. ^1].strip
    doAssert result.kind in postKinds, path & ": kind must be one of " & postKinds.join(", ")
  let timed = result.hour.len == 5 and result.hour[2] == ':' and result.hour[0 .. 1].allCharsInSet(Digits) and
              result.hour[3 .. 4].allCharsInSet(Digits)
  let lettered = result.day <= lastLettered and result.hour.allCharsInSet({'A' .. 'Z'})
  doAssert timed or lettered, path & ": " & firstLine
  if result.reference.len == 0:   # a letter alone: a post begun before there were numbers
    doAssert lettered, path & ": " & firstLine
  else:
    let named = result.reference.split('.')
    doAssert named.len == 2 and kindOf(named[0]).len > 0 and named[1].len > 0 and named[1].allCharsInSet(Digits) and
      named[1][0] != '0', path & ": the number of a post is a code and a number, such as " & kindCode(result.kind) & ".7"

func number(p: Post): int =
  ## The 14 of `research.14`.
  parseInt(p.reference.split('.')[1])

func dayOrder(p: Post): (string, int, string, string) =
  ## The key that orders the posts: the day, then a letter (AA comes after Z) before an hour, then the number.
  (p.day.format("yyyyMMdd"), (if ':' in p.hour: 3 else: p.hour.len), p.hour, p.reference)

proc devlogPosts*(): seq[Post] =
  ## Every post of `docs/devlog/`, newest first (same day: by hour, latest first). Two posts with
  ## one number fail the build, which says the next free one.
  for kind, path in walkDir(docsDir / "devlog"):
    if kind != pcFile or not path.endsWith(".nim") or path.splitFile.name == "index": continue
    let p = readPost(path)
    if p.slug.len > 0: result.add p
  result.sort(proc (a, b: Post): int = cmp(b.dayOrder, a.dayOrder))
  var files: Table[string, string]
  var last: CountTable[string]
  for p in result:
    if p.reference.len > 0:
      let code = p.reference.split('.')[0]
      last[code] = max(last.getOrDefault(code), p.number)
  for p in result:
    if p.reference.len == 0: continue
    let code = p.reference.split('.')[0]
    doAssert p.reference notin files, p.file & " and " & files[p.reference] & " are both " & p.reference &
      ": the next free one here is " & code & "." & $(last[code] + 1) & " (count the open pull requests too)"
    files[p.reference] = p.file

func stamp*(p: Post): string =
  ## `12 Nov 2026`, the date beside the post's number; a post still without one shows its letter.
  p.date & (if p.reference.len > 0: "" else: " " & p.hour)

newNbBlock(NbKinds):
  items: string
  inputs: string
  toHtml:
    &"""{blk.inputs}<ul class="kinds" aria-label="The kinds of post">{blk.items}</ul>"""

const kindMeanings* = [("research", "what exists, and what it teaches"), ("plan", "what comes next"),
  ("build", "a piece of the library"), ("tooling", "what the work stands on"),
  ("performance", "how fast it is, and why"),
  ("side", "a side quest")]
  ## The kinds a post can have (`postKinds`), each with what it means, in a few words.

template nbKinds*() =
  ## The legend of the kinds of post: each code as a tag, with what it means.
  var items = ""
  for (k, meaning) in kindMeanings: items.add "<li><span class=\"kind ref " & k & "\">" & kindCode(k) & "</span> " & esc(meaning) & "</li>"
  nb.add newNbKinds(items = items)

func filterTag(kind, text: string): string =
  ## A tag to press: it shows only the posts of `kind` (`all` shows every post). It is the label of a radio button.
  "<label class=\"kind ref " & kind & "\" for=\"only-" & kind & "\">" & text & "</label>"

proc addKindFilter*(nb: var Nb, posts: seq[Post], legend: bool) =
  var count: CountTable[string]
  for p in posts: count.inc p.kind
  var items = "<li>" & filterTag("all", "all " & $posts.len) & "</li>"
  var inputs = ""
  if legend:   # the radio buttons are in the page once; every tag, here and further down, is a label of one
    inputs = "<input class=\"only\" type=\"radio\" name=\"only\" id=\"only-all\" checked aria-label=\"Show every post\">"
    for k in postKinds:
      if k in count: inputs.add "<input class=\"only\" type=\"radio\" name=\"only\" id=\"only-" & k & "\" aria-label=\"Show only the posts of kind " & k & "\">"
  for (k, meaning) in kindMeanings:
    if k notin count: continue
    items.add "<li>" & filterTag(k, kindCode(k) & (if legend: "" else: " " & $count[k])) & (if legend: " " & esc(meaning) else: "") & "</li>"
  for k in postKinds:   # a kind with posts and no line in the legend still has its tag
    var listed = false
    for (known, _) in kindMeanings: listed = listed or known == k
    if k in count and not listed: items.add "<li>" & filterTag(k, kindCode(k) & (if legend: "" else: " " & $count[k])) & "</li>"
  nb.add newNbKinds(items = items, inputs = inputs)

template nbKindFilter*(tposts: seq[Post], legend = false) =
  ## The codes of the posts as tags to press: pressing `side` leaves only the side quests among the
  ## cards (`nbPostCard`) and the tiles (`nbPostDays`) of the page, and `all` brings every post back.
  ## It needs no script: the tags are labels of radio buttons, and the rules are CSS. A page calls it once with
  ## `legend = true`, which also says what each kind means, and then again wherever the tags help, with how many posts each has.
  nb.addKindFilter(tposts, legend)

newNbBlock(NbPostDays):
  items: string
  toHtml:
    &"""<ol class="days" aria-label="The posts, day by day">{blk.items}</ol>"""

proc addPostDays*(nb: var Nb, posts: seq[Post]) =
  var items = ""
  var i = posts.high               # the posts come newest first, a timeline goes the other way
  while i >= 0:
    let day = posts[i].day
    if i < posts.high:
      let quiet = (day - posts[i + 1].day).inDays - 1
      if quiet > 0: items.add "<li class=\"quiet\">" & (if quiet == 1: "a day" else: $quiet & " days") & " without a post</li>"
    var tiles = ""
    var n = 0
    while i >= 0 and posts[i].day == day:
      let p = posts[i]
      let (code, shown) = if p.reference.len > 0: (kindOf(p.reference.split('.')[0]), $p.number) else: (p.kind, p.hour)
      let name = if p.reference.len > 0: p.reference & " · " & p.title else: p.title
      tiles.add &"""<a class="kind-tile {code}" href="{p.slug}/" title="{esc(name)}" aria-label="{esc(name)}">{esc(shown)}</a>"""
      inc n
      dec i
    items.add &"""<li><span class="day">{posts[i + 1].date}<b>{n}</b></span><span class="tiles">{tiles}</span></li>"""
  nb.add newNbPostDays(items = items)

template nbPostDays*(tposts: seq[Post]) =
  ## The posts as a timeline, for the devlog page: a row per day, the oldest first, and a tile per
  ## post with its number, in the colour of its kind and a link to it. Days without a post are one line.
  nb.addPostDays(tposts)

# -------------------------------------------------------------------------------------- the page

const lookHeadScript = """<script>
(function () {
  var look = 'light';
  try {
    var q = new URLSearchParams(location.search).get('look');
    if (q === 'light' || q === 'dark') localStorage.setItem('narry-look', q);
    var kept = localStorage.getItem('narry-look');
    look = q || kept ||
      (window.matchMedia && matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light');
  } catch (e) {}
  document.documentElement.dataset.look = (look === 'dark') ? 'dark' : 'light';
})();
</script>"""

const bodyScript = """<script>
(function () {
  var root = document.documentElement;
  var b = document.querySelector('button.look');
  if (!b) return;
  function show() {
    var dark = root.dataset.look === 'dark';
    b.textContent = dark ? '☀ light' : '☾ dark';
    b.setAttribute('aria-label', dark ? 'Switch to the light look' : 'Switch to the dark look');
  }
  b.hidden = false;
  b.addEventListener('click', function () {
    root.dataset.look = root.dataset.look === 'dark' ? 'light' : 'dark';
    try { localStorage.setItem('narry-look', root.dataset.look); } catch (e) {}
    show();
  });
  show();
})();
(function () {
  // a link to something inside a closed fold (nbFold) opens the fold, then goes there
  function reveal() {
    var id = decodeURIComponent(location.hash.slice(1));
    var el = id && document.getElementById(id);
    if (!el) return;
    var shut = false;
    for (var d = el.closest('details.fold'); d; d = d.parentElement && d.parentElement.closest('details.fold')) {
      if (!d.open) { d.open = true; shut = true; }
    }
    if (shut) el.scrollIntoView();
  }
  window.addEventListener('hashchange', reveal);
  reveal();
})();
</script>"""

func pageText(blk: JsonNode, nb: Nb): string =
  wrapTables(highlightFences(swatchCodes(addHeadingIds(markdownToHtml(blk{"text"}.getStr), nb.doc.context{"toc"}.getBool,
                                                nb.doc.context{"numbered"}.getBool))))

func pageHeader(blk: JsonNode, nb: Nb): string =
  let c = nb.doc.context
  let home = c{"home_href"}.getStr
  let backLabel = esc(c{"back_label"}.getStr)
  let back = if home.len > 0: &"""<a href="{home}">← {backLabel}</a>""" else: ""
  let wordmark = wordmarkSvg & "narry"      # the mark: four tiles, a 2 by 2 array (theme.nim)
  let wordmarkHref = c{"wordmark_href"}.getStr
  let mark = if wordmarkHref.len > 0: &"""<a class="wordmark" href="{wordmarkHref}">{wordmark}</a>"""
             else: &"""<span class="wordmark">{wordmark}</span>"""
  let section = c{"section"}.getStr
  let cadence = c{"cadence"}.getStr
  &"""<header>
<nav class="crumbs">{back}<span class="grow"></span><button type="button" class="look" hidden>☾ dark</button><a href="{repoUrl}">GitHub ↗</a></nav>
<div class="masthead">{mark}""" &
    (if section.len > 0: &"""<span class="section">{esc(section)}</span>""" else: "") &
    (if cadence.len > 0: &"""<span class="cadence">{esc(cadence)}</span>""" else: "") & "</div>\n</header>"

# ------------------------------------------------------------------------------------ built with
# Every post ends with everything else it was built with (Pietro, 24 December 2026; yammy's docs
# do it with their page *How docs are made*): the files of its data folder, and any other file
# the post names with `nb.builtWith`, each folded, read from the repository when the page is
# built. `usePost` finds the folder: a post has nothing to do for it.

const
  builtShownLines = 400     # a longer file shows its first lines and links the rest
  builtFirstLines = 40

func firstSentence(text: string): string =
  ## The first sentence of a comment: up to a full stop that ends a line or is followed by a space.
  let t = text.splitWhitespace.join(" ")
  for i, c in t:
    if c in {'.', ':'} and (i == t.high or t[i + 1] == ' '):
      return t[0 ..< i] & "."
  t

proc aboutFile*(path, text: string): string =
  ## What a file says it is: the first sentence of the comment at its top (`##` in Nim, `#` in a
  ## script, `//` in JavaScript, the docstring in Python, `"about"` in JSON), or "".
  let ext = path.splitFile.ext
  var lines: seq[string] = @[]
  case ext
  of ".json":
    try:
      let j = parseJson(text)
      if j.kind == JObject: return firstSentence(j{"about"}.getStr)
    except CatchableError: discard
    return ""
  of ".nim", ".nims":
    for line in text.splitLines:
      if line.startsWith("## port-") or line.startsWith("## devlog:") or line.startsWith("## kind:"): continue
      if line.startsWith("##") and line.len > 2: lines.add line[2 .. ^1]
      elif lines.len > 0 or not line.startsWith("##"): break
  of ".py", ".sh":
    var inScript = false   # the block `# /// script` ... `# ///` of a uv script is not a comment
    var inDoc = false
    for line in text.splitLines:
      if inDoc:
        if "\"\"\"" in line:
          lines.add line.split("\"\"\"")[0]
          break
        lines.add line
      elif line.startsWith("#!"): continue
      elif line.startsWith("# ///"): inScript = not inScript
      elif inScript: continue
      elif line.startsWith("\"\"\""):
        let rest = line[3 .. ^1]
        if "\"\"\"" in rest:
          lines.add rest.split("\"\"\"")[0]
          break
        lines.add rest
        inDoc = true
      elif line.startsWith("#") and line.strip.len > 1: lines.add line[1 .. ^1]
      elif lines.len > 0 or line.strip.len > 0: break
  of ".js", ".cjs", ".mjs":
    for line in text.splitLines:
      if line.startsWith("//") and line.strip.len > 2: lines.add line[2 .. ^1]
      elif lines.len > 0 or line.strip.len > 0: break
  else: discard
  firstSentence(lines.join(" "))

proc builtFileHtml(path, what: string): string =
  ## One file, folded: its name, what it is, and its text (highlighted where the page knows how).
  let full = repoDir / path
  doAssert fileExists(full), "builtWith: no file " & path
  let url = &"{repoUrl}/blob/main/{path}"
  let name = path.extractFilename
  let ext = path.splitFile.ext.toLowerAscii
  if ext in [".png", ".jpg", ".jpeg", ".gif", ".webp", ".pdf", ".woff2", ".wav"]:
    return &"""<p class="built-file"><a href="{url}"><code>{esc(name)}</code></a>""" &
      (if what.len > 0: " " & inline(what) else: "") & "</p>"
  let text = readFile(full)
  let about = if what.len > 0: what else: aboutFile(path, text)
  var lines = text.strip(leading = false).splitLines
  let total = lines.len
  let cut = total > builtShownLines
  if cut: lines.setLen builtFirstLines
  let code = lines.join("\n")
  let lang = case ext
    of ".nim", ".nims": "nim"
    of ".py": "python"
    of ".sh": "sh"
    of ".json": "json"
    else: ""
  let shown = if lang == "nim": highlightNim(code)
              elif lang.len > 0: highlightOther(code, lang)
              else: esc(code)
  let count = if total == 1: "1 line" else: $total & " lines"
  &"""<details class="fold built-file"><summary><code>{esc(name)}</code><span class="lines">{count}</span></summary>""" &
    "<p>" & (if about.len > 0: inline(about) & " " else: "") & &"""<a href="{url}">{esc(path)}</a></p>""" &
    &"""<pre><code class="nohighlight {lang} hljs">{shown}</code></pre>""" &
    (if cut: &"""<p>The first {builtFirstLines} lines of {total}: <a href="{url}">the whole file</a>.</p>""" else: "") &
    "</details>"

proc renderBuiltWith(nb: var Nb) =
  ## Writes the fold of the footer from the list in the page's context.
  let items = nb.doc.context{"built_items"}
  if items.isNil or items.len == 0:
    nb.doc.context["built_html"] = %""
    return
  var html = ""
  for item in items:
    html.add builtFileHtml(item["path"].getStr, item["what"].getStr)
  let count = if items.len == 1: "1 file" else: $items.len & " files"
  nb.doc.context["built_html"] = %(
    &"""<details class="fold built" id="built-with"><summary>Everything else this page was built with ({count})</summary>""" &
    "<p>Data, scripts and code beside the notebook, read from the repository when the page was built. " &
    &"""The blocks and the look every page shares are in <a href="{repoUrl}/blob/main/docs/blocks.nim">docs/blocks.nim</a> """ &
    &"""and <a href="{repoUrl}/blob/main/docs/theme.nim">docs/theme.nim</a>.</p>""" &
    html & "</details>")

proc builtWith*(nb: var Nb, path: string, what = "") =
  ## Adds a file to *Everything else this page was built with*, the fold at the end of a page:
  ## `path` from the root of the repository, or a folder for every file in it; `what` says what
  ## it is when the file's first comment does not (or should not) say it. A post's own data
  ## folder is already there: call this for what lives elsewhere, such as a tool in `tools/`.
  var paths: seq[string] = @[]
  if dirExists(repoDir / path):
    for file in walkDirRec(repoDir / path):
      paths.add file.relativePath(repoDir).replace('\\', '/')
    paths.sort()
  else: paths.add path
  if nb.doc.context{"built_items"}.isNil: nb.doc.context["built_items"] = newJArray()
  for p in paths:
    var found = false
    for item in nb.doc.context["built_items"]:
      if item["path"].getStr == p:
        found = true
        if what.len > 0: item["what"] = %what
    if not found: nb.doc.context["built_items"].add %*{"path": p, "what": what}
  nb.renderBuiltWith()

func pageFooter(blk: JsonNode, nb: Nb): string =
  let source = nb.doc.context{"source_path"}.getStr
  let highlighted = nb.doc.context{"source_highlighted"}.getStr   # the notebook itself, set by nbInit
  "<footer><p>Written in Nim with <a href=\"https://github.com/pietroppeter/nimib\">nimib</a> 🐳, tables by " &
    "<a href=\"https://github.com/pietroppeter/tabelline\">tabelline</a>. The code on this page ran when it was built" &
    (if source.len > 0: &""" from <a href="{repoUrl}/blob/main/{source}">{source}</a>.""" else: ".") & "</p>" &
    &"<p>Measured against the <a href=\"{arrayApiUrl}{pin.arrayApi}/\">Array API standard</a> {pin.arrayApi} and " &
    &"NumPy {pin.numpy}, on Nim {pin.nim} and <a href=\"{nimonyUrl}/tree/{pin.nimony}\">Nimony</a> at " &
    &"<code>{pin.shortNimony}</code> ({pin.nimonyDate}). Programs written with it are measured against " &
    &"scikit-learn {pin.scikitLearn} and SciPy {pin.scipy}.</p>" &
    "<p>narry is an independent experiment by Pietro Peterlongo with Claude. It is not affiliated with " &
    "the Consortium for Python Data API Standards, NumPy, SciPy, scikit-learn or the Nim project.</p>" &
    nb.doc.context{"built_html"}.getStr &
    (if highlighted.len == 0: "" else:
      """<details class="fold source"><summary>Show the nimib source of this page</summary>""" &
      """<pre><code class="nohighlight nim hljs">""" & highlighted & "</code></pre></details>") &
    "</footer>" & bodyScript

func emptyPartial(blk: JsonNode, nb: Nb): string = ""

proc sharedReviewScript*(nb: Nb): string =
  ## The review mode's script: the shared copy, `docs/assets/review.js`, or "" (inlined) with
  ## `-d:singleFile`.
  when singleFile: "" else: assetHref("review.js", nb.doc.filename)

proc agentLinks(pageFile, markdown: string): string =
  ## The two links of the llms.txt proposal in a page's head: `describedby` names the
  ## `llms.txt` that covers the page, `alternate` its twin in Markdown, when it has one. A page
  ## that must work alone (`-d:singleFile`) names the one on the site.
  let llms = when singleFile: siteUrl & "llms.txt"
             else: relativePath(docsDir / "llms.txt", absolutePath(pageFile).parentDir).replace('\\', '/')
  result = &"""<link rel="describedby" type="text/markdown" href="{llms}" title="llms.txt">""" & "\n"
  if markdown.len > 0:
    result.add &"""<link rel="alternate" type="text/markdown" href="{markdown}">""" & "\n"

proc usePage*(nb: var Nb, section = "", cadence = "", title = "", description = "",
              homeHref = "", backLabel = "narry", wordmarkHref = "", review = true,
              reviewPage = "", markdown = "", library = "") =
  ## The page: the look (`theme.nim`), the header (a way back, the mode switch, the wordmark,
  ## then `section`, the part of the site the page belongs to, and `cadence`, how the page lives:
  ## kept up to date, or dated) and the footer. `homeHref` links back, with `backLabel` as its
  ## text; `wordmarkHref` makes the wordmark a link. Every page has the review mode
  ## (`review.nim`): its version line under the lede and **✎ Review**; `review = false` leaves
  ## it out, `reviewPage` keeps the key its comments are stored under when the file is renamed.
  ## `library`, such as `"narry " & narryVersion`, adds *Written for narry 0.1.0* beside
  ## the page's revision, on a page that sets it.
  ## The head names the `llms.txt` that covers the page and, when the page has a twin in
  ## Markdown, `markdown`: the twin's file, beside the page (decision 0031).
  ## Set `nb.doc.filename` before calling it.
  let desc = if description.len > 0: "<meta name=\"description\" content=\"" & esc(description) & "\">\n" else: ""
  nb.doc.context["title"] = %(if title.len > 0: title else: "narry")
  nb.doc.context["stylesheet"] = %(desc & agentLinks(nb.doc.filename, markdown) &
    """<link rel="icon" href="data:image/svg+xml,<svg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 100 100%22><text y=%22.9em%22 font-size=%2280%22>❄️</text></svg>">""" &
    "\n" & lookHeadScript & "\n" & siteCss(nb.doc.filename, extra = reviewCss))
  nb.doc.context["highlight"] = %""
  nb.doc.context["nb_style"] = %""
  nb.doc.context["disableHighlightJs"] = %true
  let file = nb.doc.thisFile.string
  if file.isRelativeTo(repoDir):
    nb.doc.context["source_path"] = %file.relativePath(repoDir).replace('\\', '/')
  for (key, value) in [("section", section), ("cadence", cadence), ("home_href", homeHref),
                       ("back_label", backLabel), ("wordmark_href", wordmarkHref)]:
    nb.doc.context[key] = %value
  nb.doc.context["numbered"] = %true   # every section of every page has its number: Roadmap, section 2.1
  nb.backend.partials["header"] = pageHeader
  nb.backend.partials["footer"] = pageFooter
  nb.backend.partials["nbText"] = pageText
  nb.backend.partials["left"] = emptyPartial
  nb.backend.partials["right"] = emptyPartial
  if review: nb.review(page = reviewPage, script = sharedReviewScript(nb), css = false, library = library)

func longDate*(p: Post): string =
  ## `12 November 2026`
  p.day.format("d MMMM yyyy")

proc usePost*(nb: var Nb, toc = true) =
  ## A devlog post: reads the first lines of the notebook (`## devlog: ...`, `## kind: ...`),
  ## writes the page to `docs/devlog/<slug>/index.html`, and adds the title (number and date,
  ## title, lede) and, unless `toc = false`, the contents. Call it right after `nbInit`.
  let p = readPost(nb.doc.thisFile.string)
  doAssert p.slug.len > 0, nb.doc.thisFile.string & ": " & firstLine
  nb.doc.filename = docsDir / "devlog" / p.slug / "index.html"
  nb.usePage(section = "Devlog", cadence = "dated post", title = p.title & " · narry",
             description = p.lede, homeHref = "../", backLabel = "Devlog", wordmarkHref = "../../")
  nb.add newNbTitle(kicker = &"""{refTag(p.reference, p.kind)} · {p.longDate}""",
                    title = p.title, lede = p.lede)
  if toc: nb.addToc()   # with numbers, as on every page: `side.19`, section 2.1
  let data = "docs/devlog/data" / nb.doc.thisFile.string.splitFile.name
  if dirExists(repoDir / data): nb.builtWith(data)   # everything else the post was built with
