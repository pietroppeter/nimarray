## The look of the pages, in one place: fonts, colours, every CSS rule.
##
## The look is called **Abaco** (abacus, in Italian): beads on rods in a wooden frame, the oldest
## array there is. A rod is an axis, a bead is an element, and sliding beads is how numbers were
## computed before anything else. Two modes: *light* (the default: a page without JavaScript is
## light), boxwood and paper on a desk, and *dark*, the same abacus under a lamp. The header
## switches them and the browser remembers; the first visit follows the system.
##
## Six values per mode, and every other colour is mixed from them in the browser, as in
## tabelline's pages, so tabelline's tables (`optCssTheme()`) and the review mode read them as
## they are:
##
## - paper is boxwood, ink is walnut;
## - primary is peony pink, the colour of the reference: what is about the Array API standard
##   and NumPy, and what is being built now (it glows);
## - secondary is indigo, nimarray's colour: what is about Nim and Nimony, links and places;
## - warning is brass (never text), success is jade: how a step went.
##
## Shape says the kind of thing: three beads on a rod are a place (a section heading); a rod
## with its beads is a rule (the edge of the masthead and the footer); a sheet with square
## shoulders, like the frame, is something set apart (notes, cards, code); a bead is a step,
## glowing peony while it is built and jade once it is done. No other module writes CSS or
## names a colour: pages use `blocks.nim`.

import std/[os, strformat, strutils, json, tables]
when defined(singleFile): import std/base64

const
  lookName* = "Abaco"
  singleFile* = defined(singleFile)
    ## `-d:singleFile`: every page is one file, its style, fonts and scripts inlined
  assetsDir* = currentSourcePath().parentDir / "assets"
    ## `docs/assets/`: the files the pages share (deployed with them)
  fontDir = assetsDir / "fonts"

const
  latin = "U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+0304,U+0308," &
    "U+0329,U+2000-206F,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD"
    ## the Latin subset
  latinExt = "U+0100-02BA,U+02BD-02C5,U+02C7-02CC,U+02CE-02D7,U+02DD-02FF,U+0304,U+0308," &
    "U+0329,U+1D00-1DBF,U+1E00-1E9F,U+1EF2-1EFF,U+2020,U+20A0-20AB,U+20AD-20C4,U+2113," &
    "U+2C60-2C7F,U+A720-A7FF"
    ## Latin Extended

func face(family, file, weight, style: string, range = ""): string =
  when singleFile:
    let src = "data:font/woff2;base64," & encode(staticRead(fontDir / file))
  else:
    discard fontDir   # the font file, beside site.css
    let src = "fonts/" & file
  result = &"@font-face{{font-family:'{family}';src:url({src}) format('woff2');" &
    &"font-weight:{weight};font-style:{style};font-display:swap"
  if range.len > 0: result.add ";unicode-range:" & range
  result.add "}\n"

const fonts =
  # headings: a grotesque with some character
  face("Bricolage Grotesque", "bricolage-grotesque-latin-wght-normal.woff2", "200 800", "normal", latin) &
  face("Bricolage Grotesque", "bricolage-grotesque-latin-ext-wght-normal.woff2", "200 800", "normal", latinExt) &
  # text: a calm serif, for long reading on a phone
  face("Source Serif 4", "source-serif-4-latin-wght-normal.woff2", "200 900", "normal", latin) &
  face("Source Serif 4", "source-serif-4-latin-ext-wght-normal.woff2", "200 900", "normal", latinExt) &
  face("Source Serif 4", "source-serif-4-latin-wght-italic.woff2", "200 900", "italic", latin) &
  face("Source Serif 4", "source-serif-4-latin-ext-wght-italic.woff2", "200 900", "italic", latinExt) &
  # code
  face("JetBrains Mono", "jetbrains-mono-latin-wght-normal.woff2", "100 800", "normal")

const tryFaces* = [
  ## The typefaces of the looks that the post *The look, iterated* offers beside Abaco's (Latin
  ## only): family, file, weights, style. A browser fetches a face only when a page uses it.
  ("Fraunces", "fraunces-latin-wght-normal.woff2", "100 900", "normal"),
  ("Literata", "literata-latin-wght-normal.woff2", "200 900", "normal"),
  ("Literata", "literata-latin-wght-italic.woff2", "200 900", "italic"),
  ("Commit Mono", "commit-mono-latin-400-normal.woff2", "400", "normal"),
  ("Commit Mono", "commit-mono-latin-700-normal.woff2", "700", "normal"),
  ("Space Grotesk", "space-grotesk-latin-wght-normal.woff2", "300 700", "normal"),
  ("Atkinson Hyperlegible Next", "atkinson-hyperlegible-next-latin-wght-normal.woff2", "200 800", "normal"),
  ("Atkinson Hyperlegible Next", "atkinson-hyperlegible-next-latin-wght-italic.woff2", "200 800", "italic"),
  ("Atkinson Hyperlegible Mono", "atkinson-hyperlegible-mono-latin-wght-normal.woff2", "200 800", "normal"),
  ("IBM Plex Sans", "ibm-plex-sans-latin-wght-normal.woff2", "100 700", "normal"),
  ("IBM Plex Serif", "ibm-plex-serif-latin-400-normal.woff2", "400", "normal"),
  ("IBM Plex Serif", "ibm-plex-serif-latin-400-italic.woff2", "400", "italic"),
  ("IBM Plex Serif", "ibm-plex-serif-latin-600-normal.woff2", "600", "normal"),
  ("IBM Plex Mono", "ibm-plex-mono-latin-400-normal.woff2", "400", "normal"),
  ("IBM Plex Mono", "ibm-plex-mono-latin-600-normal.woff2", "600", "normal")]

func tryFontsCss*(): string =
  ## The `@font-face` rules of `tryFaces`, for a style sheet that sits in `docs/assets/`.
  for (family, file, weight, style) in tryFaces: result.add face(family, file, weight, style)

# ------------------------------------------------------------------------------------ the palette

type Look* = object
  ## The six values a mode gives, and `lift`, what the paper is mixed with for a raised sheet.
  paper*, ink*, primary*, secondary*, warning*, success*, lift*: string

const
  light* = Look(paper: "#F5F1E6",      # boxwood, pale
                 ink: "#2A211C",        # walnut
                 primary: "#B8346F",    # peony pink
                 secondary: "#2F4FA8",  # indigo
                 warning: "#D9A21B",    # brass
                 success: "#2E8B6A",    # jade
                 lift: "#FFFFFF")
  dark* = Look(paper: "#1C1613",       # walnut under a lamp
                ink: "#EFE7DA",
                primary: "#F283B1",     # peony in the lamplight
                secondary: "#8FA8F2",   # indigo, lifted
                warning: "#EDBE4A", success: "#6CC9A4", lift: "#3A2E27")

  neutralSteps* = [0, 4, 8, 14, 25, 40, 55, 65, 80, 100]  ## ink in paper, % per step `--neutral-0`..`--neutral-9`
  softShare* = 20   ## % of a colour in paper, for `--x-soft`
  textShare* = 55   ## % of a colour in ink, for `--x-text`

func derivedCss*(): string =
  ## The colours mixed from the six values. A custom property is computed where it is declared,
  ## so an element that sets the six values for itself (`.specimen`, in the post about the look)
  ## declares these again.
  for i, s in neutralSteps:
    result.add &"--neutral-{i}: color-mix(in oklab, var(--ink) {s}%, var(--paper));\n"
  result.add "--shade: var(--neutral-1); --line: var(--neutral-3); --muted: var(--neutral-7);\n"
  result.add "--surface: color-mix(in oklab, var(--lift) 60%, var(--paper));\n"
  for role in ["primary", "secondary", "warning", "success"]:
    result.add &"--{role}-soft: color-mix(in oklab, var(--{role}) {softShare}%, var(--paper));\n"
    if role != "warning":
      result.add &"--{role}-text: color-mix(in oklab, var(--{role}) {textShare}%, var(--ink));\n"

func tokensCss(): string =
  result = derivedCss()
  result.add "--font: 'Source Serif 4', Georgia, 'Times New Roman', serif;\n"
  result.add "--display: 'Bricolage Grotesque', system-ui, -apple-system, 'Segoe UI', sans-serif;\n"
  result.add "--mono: 'JetBrains Mono', ui-monospace, 'SF Mono', Menlo, Consolas, monospace;\n"
  result.add "--sheet: 6px;\n"   # the radius of a sheet: square shoulders, like the frame
  result.add "--dot: 50%;\n"     # the radius of a dot (a step, the kind of a note): round, a bead
  result.add "--paper-image: none;\n"   # what is drawn on the paper, under everything: nothing

func lookCss*(l: Look): string =
  &"--paper: {l.paper}; --ink: {l.ink}; --primary: {l.primary}; --secondary: {l.secondary}; " &
    &"--warning: {l.warning}; --success: {l.success}; --lift: {l.lift};"

const tokens =
  "html {\n" & lookCss(light) & "\n" & tokensCss() & "--code-share: 60%; --glow: 0; color-scheme: light; }\n" &
  "html[data-look=\"dark\"] {\n" & lookCss(dark) & "\n--code-share: 85%; --glow: 1; color-scheme: dark; }\n"

# --------------------------------------------------------------------------------------- the marks

func svgUrl*(svg: string): string =
  ## An SVG as a CSS `url(...)`, for a mask: its colour is the background it masks.
  "url(\"data:image/svg+xml," &
    svg.multiReplace(("<", "%3C"), (">", "%3E"), ("#", "%23"), ("\"", "'")) & "\")"

const
  beadsMark = svgUrl("""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 12"><path d="M0 6h24" stroke="#000" stroke-width="1.4"/><circle cx="5" cy="6" r="3.6"/><circle cx="12.5" cy="6" r="3.6"/><circle cx="20" cy="6" r="3.6"/></svg>""")
    ## three beads on a rod: a place
  rodLine = svgUrl("""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 8"><path d="M0 4h32" stroke="#000" stroke-width="1.2"/><ellipse cx="8" cy="4" rx="4.2" ry="3"/></svg>""")
    ## a rod with a bead, repeated: under the masthead, above the footer, as a rule

const marks = &"""html {{ --beads-mark: {beadsMark}; --rod-line: {rodLine}; }}
"""

# ------------------------------------------------------------------------------------- the rules

const rules = """
*, *::before, *::after { box-sizing: border-box; }
html { -webkit-text-size-adjust: 100%; text-size-adjust: 100%; scroll-behavior: smooth; }
html { background: var(--paper-image), var(--paper); }
body { margin: 0 auto; max-width: 44rem; padding: 0 1.1rem 3rem; color: var(--ink);
  font: 400 18px/1.62 var(--font); overflow-wrap: break-word; font-optical-sizing: auto; }
[hidden] { display: none !important; }
a { color: var(--secondary-text); text-decoration-color: color-mix(in oklab, var(--secondary) 55%, transparent);
  text-decoration-thickness: 1.5px; text-underline-offset: 3px; }
a:hover { color: var(--ink); text-decoration-color: var(--secondary); }
::selection { background: var(--secondary-soft); }
img, svg { max-width: 100%; height: auto; }
hr { border: 0; height: 8px; margin: 2.2rem 0; background: var(--line);
  -webkit-mask: var(--rod-line) 0 50% / 32px 8px repeat-x; mask: var(--rod-line) 0 50% / 32px 8px repeat-x; }
strong { font-weight: 650; }

/* the header: a way back, the mode switch, the wordmark and where the page belongs */
body > header { padding: .7rem 0 0; }
.crumbs { display: flex; align-items: center; gap: .8rem; font: 500 .88rem var(--display); }
.crumbs a { color: var(--muted); text-decoration: none; min-height: 44px; display: inline-flex; align-items: center; }
.crumbs a:hover { color: var(--ink); }
.crumbs .grow { flex: 1; }
.look { font: inherit; color: var(--muted); background: transparent; border: 1px solid var(--line); border-radius: 999px;
  min-width: 44px; min-height: 34px; padding: 0 .8rem; cursor: pointer; }
.look:hover { color: var(--ink); border-color: var(--ink); }
.masthead { position: relative; display: flex; flex-wrap: wrap; align-items: center; gap: .2rem .8rem; margin: .4rem 0 0;
  padding-bottom: 1rem; font-family: var(--display); }
.masthead::after { content: ""; position: absolute; left: 0; right: 0; bottom: 0; height: 8px; background: var(--ink);
  -webkit-mask: var(--rod-line) 0 50% / 32px 8px repeat-x; mask: var(--rod-line) 0 50% / 32px 8px repeat-x; }
.wordmark { display: inline-flex; align-items: center; gap: .45rem; font-weight: 750; font-size: 1.3rem;
  letter-spacing: -.02em; color: var(--ink); text-decoration: none; }
.wordmark svg { width: 1.6rem; height: 1.6rem; flex: none; }
.wordmark .bead { fill: var(--secondary); }
.wordmark .bead.one { fill: var(--primary); }
.wordmark .frame { fill: none; stroke: var(--ink); stroke-width: 2; }
.masthead .section { color: var(--muted); font-size: .95rem; }
.masthead .cadence { color: var(--muted); font-size: .74rem; margin-left: auto; text-transform: uppercase; letter-spacing: .08em; }

/* the title of a page */
.kicker { margin: 2.1rem 0 .3rem; font: 600 .8rem var(--display); letter-spacing: .09em; text-transform: uppercase; color: var(--muted); }
.kicker .kind { color: var(--ink); background: var(--secondary-soft); padding: .12rem .55rem; border-radius: 999px; }
.kicker .kind.build { background: var(--primary-soft); }
.kicker .kind.side { background: var(--success-soft); }
.kicker .kind.plan { background: var(--success-soft); }
.kicker .kind.tooling { background: var(--shade); }
.kicker .kind.article { background: var(--warning-soft); }
h1 { font: 760 2.35rem/1.08 var(--display); letter-spacing: -.03em; margin: .25rem 0 .7rem; text-wrap: balance; }
.lede { font-size: 1.16rem; line-height: 1.5; color: var(--neutral-8); font-style: italic; }
.lede p { margin: 0 0 .6rem; }

/* headings: the wave is a place */
h2 { font: 720 1.5rem/1.2 var(--display); letter-spacing: -.02em; margin: 2.7rem 0 .7rem; padding-top: .4rem; text-wrap: balance; }
h2::before { content: ""; display: inline-block; width: 1.05em; height: .55em; margin-right: .45rem; vertical-align: .08em;
  background: var(--secondary); -webkit-mask: var(--beads-mark) center / contain no-repeat; mask: var(--beads-mark) center / contain no-repeat; }
h3 { font: 650 1.16rem/1.3 var(--display); letter-spacing: -.01em; margin: 1.9rem 0 .5rem; }
h4 { font: 650 1rem/1.3 var(--display); margin: 1.4rem 0 .4rem; }
h2 a.up, h3 a.up { margin-left: .5rem; text-decoration: none; color: var(--line); font-weight: 400; }
h2 a.up::after, h3 a.up::after { content: "↑"; }
h2 a.up:hover, h3 a.up:hover { color: var(--ink); }
p { margin: 0 0 1rem; }
ul, ol { padding-left: 1.4rem; margin: 0 0 1rem; }
li { margin: .25rem 0; }
li::marker { color: var(--secondary); }
blockquote { margin: 1.2rem 0; padding: .2rem 1rem; border-left: 3px solid var(--secondary); color: var(--neutral-8); font-style: italic; }
blockquote p { margin: .6rem 0; }

/* code: small, in its own rounded box, scrolling sideways inside it */
code, pre { font-variant-ligatures: none; }   /* `->` and `=>` as they are typed */
code { font-family: var(--mono); font-size: .8em; background: var(--shade); padding: .1em .32em; border-radius: 5px; }
pre { margin: 1rem 0; overflow-x: auto; max-width: 100%; background: var(--shade); border-radius: var(--sheet); }
body pre > code { display: block; overflow-x: auto; padding: .8rem .95rem; background: transparent; border-radius: 0;
  font: 400 13px/1.55 var(--mono); white-space: pre; tab-size: 2; }
body pre.nb-output { padding: .65rem .95rem; font: 400 12.5px/1.5 var(--mono); white-space: pre; background: var(--surface);
  border: 1px solid var(--line); border-radius: 0 0 var(--sheet) var(--sheet); margin-top: -.75rem; }
pre:has(+ pre.nb-output) { border-radius: var(--sheet) var(--sheet) 0 0; }
/* the colours of code: a role's colour, `--code-share` of it in the ink (more at night) */
.hljs-keyword, .hljs-meta { color: color-mix(in oklab, var(--secondary) var(--code-share), var(--ink)); font-weight: 600; }
.hljs-string { color: color-mix(in oklab, var(--success) var(--code-share), var(--ink)); }
.hljs-comment { color: var(--muted); font-style: italic; }
.hljs-number, .hljs-literal { color: color-mix(in oklab, var(--primary) var(--code-share), var(--ink)); }
.hljs-type, .hljs-title { color: color-mix(in oklab, var(--warning) var(--code-share), var(--ink)); }
.hljs-built_in { color: var(--neutral-8); font-weight: 600; }

/* tables written in Markdown (tabelline's bring their own rules and read the same tokens) */
.md-table { overflow-x: auto; margin: 1.2rem 0; }
.md-table table { border-collapse: collapse; width: 100%; font-size: .9rem; line-height: 1.4; }
.md-table th { text-align: left; font: 650 .8rem var(--display); letter-spacing: .03em; border-bottom: 2px solid var(--ink); padding: .4rem .6rem .4rem 0; vertical-align: bottom; }
.md-table td { border-bottom: 1px solid var(--line); padding: .45rem .6rem .45rem 0; vertical-align: top; }
.tabella { margin: 1.2rem 0 1.4rem; font-size: .9rem; line-height: 1.4; }
.tabella .tb_title { font-family: var(--display); font-weight: 650; }
.tabella td code { overflow-wrap: anywhere; }  /* long names in a cell wrap on a phone */

/* figures: they take the page's colours, and switch with it */
figure { margin: 1.4rem 0; }
figcaption { color: var(--muted); font: 500 .86rem/1.4 var(--display); margin-top: .6rem; }
figure.diagram { padding: 1rem; background: var(--surface); border: 1px solid var(--line); border-radius: var(--sheet); overflow-x: auto; }
figure.diagram svg { display: block; margin: 0 auto; }
/* a diagram drawn by nimaki (nbMermaid): its --pele-* variables read the tokens of the look */
.pele {
  --pele-bg: var(--surface); --pele-fg: var(--ink); --pele-muted: var(--muted); --pele-line: var(--neutral-7);
  --pele-surface: var(--paper); --pele-surface-alt: var(--shade); --pele-border: var(--neutral-6);
  --pele-accent: var(--secondary); --pele-critical: var(--primary); --pele-radius: var(--sheet); --pele-font-mono: var(--mono);
  --pele-series-1: var(--secondary); --pele-series-2: var(--primary); --pele-series-3: var(--success);
  --pele-series-4: var(--warning); --pele-series-5: color-mix(in oklab, var(--secondary) 50%, var(--ink));
  --pele-series-6: color-mix(in oklab, var(--primary) 50%, var(--paper));
  --pele-series-7: color-mix(in oklab, var(--success) 50%, var(--ink)); --pele-series-8: var(--neutral-5);
}
/* a colour swatch (swatch, fmtSwatch and inline code holding a colour, in blocks.nim): a dot of
   the colour, round like a bead, ringed so a colour near the paper's still shows */
.swatch { display: inline-block; width: .8em; height: .8em; margin: 0 .35em 0 0; vertical-align: -.08em;
  background: var(--swatch); border: 1px solid var(--neutral-4); border-radius: 50%; }

/* the contents of a page */
.toc { margin: 1.6rem 0; padding: .85rem 1.1rem; background: var(--surface); border-radius: var(--sheet); border: 1px solid var(--line); }
.toc-title { font: 650 .8rem var(--display); letter-spacing: .09em; text-transform: uppercase; color: var(--muted); margin: 0 0 .4rem; padding: 0; }
.toc-title::before { content: none; }
.toc ol { margin: 0; padding-left: 1.3rem; font-family: var(--display); font-size: .95rem; }
.toc ol ol { font-size: .9rem; }
.toc a { color: var(--ink); text-decoration: none; }
.toc a:hover { text-decoration: underline; }

/* notes and cards: a sheet set apart, with the square shoulders of the frame, tinted with the colour of its kind */
.note { margin: 1.2rem 0; padding: .75rem 1.05rem .15rem; background: var(--surface); border: 1px solid var(--line);
  border-radius: var(--sheet); }
.note .head { display: flex; align-items: center; gap: .5rem; font: 650 .98rem/1.3 var(--display); margin-bottom: .35rem; }
.note .head::before { content: ""; width: .6rem; height: .6rem; border-radius: var(--dot); background: var(--neutral-5); flex: none; }
.note .num { display: block; font: 600 .72rem var(--display); letter-spacing: .09em; text-transform: uppercase; color: var(--muted); }
.note.info .head::before { background: var(--ink); }
.note.reference { border-color: color-mix(in oklab, var(--primary) 45%, var(--paper)); background: var(--primary-soft); }
.note.reference .head::before { background: var(--primary); box-shadow: 0 0 calc(.15rem + var(--glow) * .45rem) var(--primary); }
.note.nim { border-color: color-mix(in oklab, var(--secondary) 45%, var(--paper)); background: var(--secondary-soft); }
.note.nim .head::before { background: var(--secondary); }
.note.done { border-color: color-mix(in oklab, var(--success) 45%, var(--paper)); background: var(--success-soft); }
.note.done .head::before { background: var(--success); }
.note.warning { border-color: var(--warning); background: var(--warning-soft); }
.note.warning .head::before { background: var(--warning); }
.note.question { border-style: dashed; border-color: var(--neutral-6); background: transparent; }
.note.question .head::before { background: transparent; border: 1.5px dashed var(--ink); }
.cards { display: grid; grid-template-columns: repeat(auto-fill, minmax(15rem, 1fr)); gap: .9rem; margin: 1.2rem 0; }
.cards .note { margin: 0; transition: transform .15s ease; }
.cards .note:hover { transform: translateY(-2px); }
.cards .note .head a { color: var(--ink); text-decoration: none; }
.cards .note .head a::after { content: " →"; color: var(--secondary); }
.cards .note p { font-size: .94rem; line-height: 1.45; }

/* something folded away */
details.fold { margin: 1rem 0; border-top: 1px solid var(--line); border-bottom: 1px solid var(--line); }
details.fold > summary { cursor: pointer; padding: .6rem 0; font: 600 .95rem var(--display); min-height: 44px;
  display: flex; align-items: center; gap: .45rem; list-style: none; }
details.fold > summary::-webkit-details-marker { display: none; }
details.fold > summary::before { content: "▸"; color: var(--secondary); transition: transform .15s ease; }
details.fold[open] > summary::before { transform: rotate(90deg); }
details.fold[open] > summary { border-bottom: 1px dashed var(--line); margin-bottom: .8rem; }

/* the chain: one bead per step; it glows as peony while it is built and turns to jade when done */
.pipeline { display: flex; flex-wrap: wrap; gap: .5rem .35rem; margin: 1.4rem 0; padding: 0; list-style: none; font: 600 .82rem var(--display); }
.pipeline li { display: flex; align-items: center; gap: .45rem; margin: 0; padding: .38rem .75rem; border: 1px solid var(--line); border-radius: 999px; color: var(--muted); }
.pipeline li::before { content: ""; width: .62rem; height: .62rem; border-radius: var(--dot); background: var(--neutral-2); border: 1px solid var(--neutral-4); }
.pipeline li.started { color: var(--ink); border-color: var(--primary); }
.pipeline li.started::before { background: var(--primary); border-color: var(--primary); box-shadow: 0 0 .45rem var(--primary); }
.pipeline li.done { color: var(--ink); border-color: var(--success); background: var(--success-soft); }
.pipeline li.done::before { background: var(--success); border-color: var(--success); }
.pipeline li.blocked { color: var(--ink); border-color: var(--warning); background: var(--warning-soft); }
.pipeline li.blocked::before { background: var(--warning); border-color: var(--warning); }
.pipeline li.linked { position: relative; }
.pipeline li.linked a { color: inherit; text-decoration: none; }
.pipeline li.linked a::after { content: ""; position: absolute; inset: 0; border-radius: 999px; }
.pipeline li.linked:hover, .pipeline li.linked:focus-within { border-color: var(--secondary); }
.pipeline li.linked a:focus-visible { outline: none; }
.pipeline li.linked:focus-within { outline: 2px solid var(--secondary); outline-offset: 2px; }
.pipeline-label { margin: 1.4rem 0 -.8rem; color: var(--muted); font: 600 .72rem var(--display); letter-spacing: .08em; text-transform: uppercase; }
.pipeline-legend { color: var(--muted); font-size: .85rem; margin-top: -.8rem; }

/* a status, in words and a colour */
.status { font: 600 .76rem var(--display); letter-spacing: .03em; padding: .1rem .5rem; white-space: nowrap; background: var(--shade); border-radius: 999px; }
.status.done { background: var(--success-soft); }
.status.started { background: var(--primary-soft); }
.status.blocked { background: var(--warning-soft); }

/* the footer */
body > footer { margin-top: 3.5rem; padding-top: 1.2rem; position: relative; color: var(--muted); font-size: .86rem; line-height: 1.5; }
body > footer::before { content: ""; position: absolute; left: 0; right: 0; top: 0; height: 8px; background: var(--line);
  -webkit-mask: var(--rod-line) 0 50% / 32px 8px repeat-x; mask: var(--rod-line) 0 50% / 32px 8px repeat-x; }
body > footer p { margin: 0 0 .5rem; }
body > footer a { color: var(--muted); }
/* the notebook that made the page, folded at its foot */
body > footer details.source { margin-top: .8rem; color: var(--ink); }
body > footer details.source > summary { color: var(--muted); font-size: .86rem; }

@media (max-width: 480px) {
  body { font-size: 17px; padding: 0 .95rem 3rem; }
  h1 { font-size: 1.95rem; }
  h2 { font-size: 1.32rem; }
  .masthead .cadence { margin-left: 0; }
}
@media (prefers-reduced-motion: reduce) {
  html { scroll-behavior: auto; }
  .cards .note, details.fold > summary::before { transition: none; }
}
@media print {
  .crumbs, .rv-enter .rv-toggle { display: none; }
  body { max-width: none; }
}
"""

# ------------------------------------------------------------------------------- a look, as data

type LookCandidate* = object
  ## A look written as data: what the post *The look, iterated* compares. `light` and `dark` are
  ## its six colours, `names` what each colour is called, `display`, `font` and `mono` its
  ## typefaces as CSS font stacks, and its shapes: `sheet` and `dot` (two radii), `paperImage`
  ## (what is drawn on the paper), `beadsMark` (before a heading), `rodLine` (a rule) and
  ## `wordmark`, three drawings as SVG text.
  id*, name*, means*, idea*, night*, shapes*: string
  light*, dark*: Look
  names*: Table[string, string]
  display*, font*, mono*: string
  fontNames*: seq[string]
  sheet*, dot*, paperImage*: string
  beadsMark*, rodLine*, wordmark*: string

proc readLooks*(text: string): seq[LookCandidate] =
  ## The looks of a `looks.json`.
  for l in parseJson(text)["looks"]: result.add l.to(LookCandidate)

func coloursCss*(c: LookCandidate, dark = false): string =
  ## The declarations that give an element the colours of `c`, in one mode.
  if dark: lookCss(c.dark) & " --code-share: 85%; --glow: 1; color-scheme: dark;"
  else: lookCss(c.light) & " --code-share: 60%; --glow: 0; color-scheme: light;"

func shapesCss*(c: LookCandidate): string =
  &"--sheet: {c.sheet}; --dot: {c.dot}; --paper-image: {c.paperImage}; " &
    &"--beads-mark: {svgUrl(c.beadsMark)}; --rod-line: {svgUrl(c.rodLine)};"

func fontsCss*(c: LookCandidate): string =
  &"--font: {c.font}; --display: {c.display}; --mono: {c.mono};"

# -------------------------------------------------------------------------- trying another look
#
# The post *The look, iterated* shows other looks beside Abaco and lets a reader wear one on
# every page (blocks.nim: `nbLookSpecimen`, `nbLookPicker`, `nbFontSample`). The looks themselves
# are data of that post; these are the rules of its blocks, from the tokens like every other.

const tryLooks* = readLooks(staticRead(
  currentSourcePath().parentDir / "devlog" / "data" / "the_look_iterated" / "looks.json"))
  ## The looks a reader can wear while the choice is open. The first is the look of the site.
  ## TEMPORARY, with `tryCss`, `tryFaces` and the try-out scripts of blocks.nim: the pull request
  ## that applies Pietro's choice removes them (the post keeps its own copy of what it shows).

func tryCssOf(looks: openArray[LookCandidate]): string =
  ## A look worn by the whole page: `<html data-try-colours="telaio" data-try-shapes=...
  ## data-try-fonts=...>`, set by the script in the head of every page (blocks.nim).
  for c in looks:
    result.add &"html:root[data-try-colours=\"{c.id}\"] {{ {c.coloursCss} }}\n"
    result.add &"html:root[data-try-colours=\"{c.id}\"][data-look=\"dark\"] {{ {c.coloursCss(dark = true)} }}\n"
    result.add &"html:root[data-try-shapes=\"{c.id}\"] {{ {c.shapesCss} }}\n"
    result.add &"html:root[data-try-fonts=\"{c.id}\"] {{ {c.fontsCss} }}\n"

const tryCss = tryCssOf(tryLooks)

const tryRules = """
/* a specimen: a small page in a frame, in the look whose classes it carries */
.looks-pair { display: grid; grid-template-columns: repeat(auto-fit, minmax(17rem, 1fr)); gap: .8rem; margin: 1.4rem 0 .6rem; }
.specimen { """ & derivedCss().replace("\n", " ") & """
  background: var(--paper-image), var(--paper); color: var(--ink); font: 400 15px/1.5 var(--font);
  border: 1px solid var(--neutral-4); border-radius: 10px; padding: .2rem .9rem .9rem; min-width: 0; color-scheme: light; }
.specimen.dark { color-scheme: dark; }
.specimen .masthead { margin-top: .5rem; padding-bottom: .8rem; }
.specimen .wordmark { font-size: 1.1rem; }
.specimen h2 { font-size: 1.22rem; margin: 1rem 0 .45rem; padding: 0; }
.specimen p { margin: 0 0 .6rem; }
.specimen a { text-decoration: underline; }
.specimen .note { margin: .6rem 0; padding: .5rem .8rem .05rem; }
.specimen .note .head { font-size: .9rem; margin-bottom: .15rem; }
.specimen .pipeline { margin: .8rem 0; font-size: .74rem; gap: .35rem .3rem; }
.specimen .pipeline li { padding: .28rem .6rem; }
.specimen pre { margin: .7rem 0; }
.specimen pre > code { font-size: 12px; padding: .6rem .75rem; }
.specimen .md-table { margin: .7rem 0; }
.specimen .md-table table { font-size: .82rem; }
.specimen hr { margin: .9rem 0 0; }
.looks-caption { display: flex; flex-wrap: wrap; align-items: center; gap: .5rem .8rem; margin: 0 0 1.6rem;
  color: var(--muted); font: 500 .86rem/1.4 var(--display); }
/* the buttons that put a look on: one of a group is pressed */
.wear { font: 600 .86rem var(--display); color: var(--ink); background: var(--surface); border: 1px solid var(--neutral-5);
  border-radius: 999px; min-height: 44px; padding: 0 1rem; cursor: pointer; }
.wear:hover { border-color: var(--ink); }
.wear[aria-pressed="true"] { background: var(--ink); color: var(--paper); border-color: var(--ink); }
.picker { margin: 1.4rem 0; padding: .9rem 1.05rem; background: var(--surface); border: 1px solid var(--line); border-radius: var(--sheet); }
.picker[data-off] { display: none; }
.picker .row { display: flex; flex-wrap: wrap; align-items: center; gap: .45rem; margin: 0 0 .7rem; }
.picker .row > span { flex: 0 0 100%; font: 650 .74rem var(--display); letter-spacing: .09em; text-transform: uppercase; color: var(--muted); }
.picker .now { margin: .2rem 0 0; font: 500 .9rem/1.4 var(--display); }
/* the typefaces of a look, in the page's own colours */
.font-sample { margin: 1rem 0; padding: .8rem 1rem .3rem; background: var(--surface); border: 1px solid var(--line); border-radius: var(--sheet); }
.font-sample .who { font: 600 .72rem var(--display); letter-spacing: .09em; text-transform: uppercase; color: var(--muted); margin: 0 0 .3rem; }
.font-sample .big { font: 720 1.5rem/1.2 var(--display); letter-spacing: -.02em; margin: 0 0 .4rem; }
.font-sample .text { font: 400 1rem/1.6 var(--font); margin: 0 0 .5rem; }
.font-sample pre { margin: 0 0 .6rem; }
.font-sample pre > code { font-family: var(--mono); }
/* on every page, while a look is being tried: what is worn, and the way back */
.trying { display: flex; flex-wrap: wrap; align-items: center; gap: .3rem .8rem; margin: 0 -1.1rem; padding: .45rem 1.1rem;
  background: var(--warning-soft); border-bottom: 1px solid var(--warning); font: 500 .82rem/1.35 var(--display); }
.trying a { color: var(--ink); }
.trying button { font: inherit; font-weight: 650; color: var(--ink); background: transparent; border: 1px solid var(--neutral-6);
  border-radius: 999px; min-height: 32px; padding: 0 .7rem; cursor: pointer; }
@media print { .trying, .picker { display: none; } }
"""

func scoped*(rules, scope: string): string =
  ## Puts `scope` before every selector of `rules`; `html` itself becomes `scope`. Rules inside
  ## `@media` are scoped too; comments are kept. (Used by the review mode, `review.nim`.)
  var i = 0
  while i < rules.len:
    if rules.continuesWith("/*", i):
      let e = rules.find("*/", i) + 2
      result.add rules[i ..< e]; i = e
    elif rules[i] in {'}', '\n', ' '}:
      result.add rules[i]; inc i
    elif rules.continuesWith("@media", i):
      let e = rules.find('{', i) + 1
      result.add rules[i ..< e]; i = e
    else:
      let e = rules.find('{', i)
      var sels: seq[string]
      for s in rules[i ..< e].split(','):
        let s = s.strip
        sels.add(if s == "html": scope else: scope & " " & s)
      let close = rules.find('}', e)
      result.add sels.join(", ") & " " & rules[e .. close]; i = close + 1

const css* = fonts & tokens & marks & rules & tryRules & tryFontsCss() & tryCss
  ## All the CSS of a page.

const wordmarkSvg* = """<svg viewBox="0 0 32 32" aria-hidden="true">""" &
  """<rect class="frame" x="3" y="3" width="26" height="26" rx="3"/>""" &
  """<circle class="bead" cx="10.5" cy="10.5" r="3.4"/><circle class="bead one" cx="21.5" cy="10.5" r="3.4"/>""" &
  """<circle class="bead" cx="10.5" cy="21.5" r="3.4"/><circle class="bead" cx="21.5" cy="21.5" r="3.4"/></svg>"""
  ## nimarray's mark: a frame with two rods of two beads, a 2 by 2 array, one bead in the
  ## reference's peony. The header puts it before the name; its colours come from the tokens.

proc assetHref*(name, pageFile: string): string =
  ## The link from a page (its HTML file) to a file the pages share, `docs/assets/<name>`.
  relativePath(assetsDir / name, absolutePath(pageFile).parentDir).replace('\\', '/')

proc siteCss*(pageFile: string, extra = ""): string =
  ## What a page puts in its head for its style: a link to `docs/assets/site.css` (written when
  ## it changed), relative to the page; with `-d:singleFile`, the CSS itself. `extra` is CSS of
  ## other modules every page has (the review mode's).
  when singleFile:
    "<style>\n" & css & extra & "</style>"
  else:
    let file = assetsDir / "site.css"
    if not fileExists(file) or readFile(file) != css & extra: writeFile(file, css & extra)
    &"""<link rel="stylesheet" href="{assetHref("site.css", pageFile)}">"""

const tokenColours* = ["--paper", "--shade", "--line", "--muted", "--ink", "--surface",
  "--primary", "--primary-soft", "--primary-text", "--secondary", "--secondary-soft", "--secondary-text",
  "--warning", "--warning-soft", "--success", "--success-soft", "--success-text"]
  ## The tokens a page may name in a table colour, as `tint("--secondary")`.

func tint*(token: string): string =
  ## A token as a CSS colour, for tabelline's colour arguments: `style.fill(tint("--secondary-soft"))`.
  doAssert token in tokenColours, "not a token: " & token
  "var(" & token & ")"
