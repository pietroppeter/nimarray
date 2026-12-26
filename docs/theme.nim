## The look of the pages, in one place: fonts, colours, every CSS rule.
##
## The look is called **Tessere** (the tiles of a mosaic, in Italian). A mosaic is an array you
## can walk on: every tile holds one value, and the picture is all of them. Pietro chose it on
## 24 December 2026 among four (decision 0010; the post *The look, iterated* shows them). Two
## modes: *light* (the default: a page without JavaScript is light), a marble floor by day, and
## *dark*, the same floor by candlelight. The header switches them and the browser remembers;
## the first visit follows the system.
##
## Six values per mode, and every other colour is mixed from them in the browser, as in
## tabelline's pages, so tabelline's tables (`optCssTheme()`) and the review mode read them as
## they are:
##
## - paper is marble, ink is basalt;
## - primary is porphyry purple, the colour of the reference: what is about the Array API
##   standard and NumPy, and what is being built now (it glows);
## - secondary is blue glass, narry's colour: what is about Nim and Nimony, links and places;
## - warning is gold leaf (never text), success is malachite: how a step went.
##
## Shape says the kind of thing: three tiles in a row are a place (a section heading); a row of
## tiles is a rule (the edge of the masthead and the footer); a sheet with square corners is
## something set apart (notes, cards, code); a small tile is a step, glowing purple while it is
## built and malachite once it is done. No other module writes CSS or names a colour: pages use
## `blocks.nim`.

import std/[os, strformat, strutils, json, tables]
from narry/draw import drawCss
when defined(singleFile): import std/base64

const
  lookName* = "Tessere"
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
  # headings: a grotesque whose figures are its most recognisable part
  face("Space Grotesk", "space-grotesk-latin-wght-normal.woff2", "300 700", "normal", latin) &
  face("Space Grotesk", "space-grotesk-latin-ext-wght-normal.woff2", "300 700", "normal", latinExt) &
  # text: drawn so that similar letters cannot be mistaken, for long reading on a phone
  face("Atkinson Hyperlegible Next", "atkinson-hyperlegible-next-latin-wght-normal.woff2", "200 800", "normal", latin) &
  face("Atkinson Hyperlegible Next", "atkinson-hyperlegible-next-latin-ext-wght-normal.woff2", "200 800", "normal", latinExt) &
  face("Atkinson Hyperlegible Next", "atkinson-hyperlegible-next-latin-wght-italic.woff2", "200 800", "italic", latin) &
  face("Atkinson Hyperlegible Next", "atkinson-hyperlegible-next-latin-ext-wght-italic.woff2", "200 800", "italic", latinExt) &
  # code: the same hand, at one width
  face("Atkinson Hyperlegible Mono", "atkinson-hyperlegible-mono-latin-wght-normal.woff2", "200 800", "normal", latin) &
  face("Atkinson Hyperlegible Mono", "atkinson-hyperlegible-mono-latin-ext-wght-normal.woff2", "200 800", "normal", latinExt)

const postFaces* = [
  ## The typefaces of the looks that were not chosen (Latin only): family, file, weights, style.
  ## Only the post *The look, iterated* uses them, to keep showing the four looks it compared;
  ## its page declares them itself (blocks.nim), so no other page knows them.
  ("Bricolage Grotesque", "bricolage-grotesque-latin-wght-normal.woff2", "200 800", "normal"),
  ("Source Serif 4", "source-serif-4-latin-wght-normal.woff2", "200 900", "normal"),
  ("Source Serif 4", "source-serif-4-latin-wght-italic.woff2", "200 900", "italic"),
  ("JetBrains Mono", "jetbrains-mono-latin-wght-normal.woff2", "100 800", "normal"),
  ("Fraunces", "fraunces-latin-wght-normal.woff2", "100 900", "normal"),
  ("Literata", "literata-latin-wght-normal.woff2", "200 900", "normal"),
  ("Literata", "literata-latin-wght-italic.woff2", "200 900", "italic"),
  ("Commit Mono", "commit-mono-latin-400-normal.woff2", "400", "normal"),
  ("Commit Mono", "commit-mono-latin-700-normal.woff2", "700", "normal"),
  ("IBM Plex Sans", "ibm-plex-sans-latin-wght-normal.woff2", "100 700", "normal"),
  ("IBM Plex Serif", "ibm-plex-serif-latin-400-normal.woff2", "400", "normal"),
  ("IBM Plex Serif", "ibm-plex-serif-latin-400-italic.woff2", "400", "italic"),
  ("IBM Plex Serif", "ibm-plex-serif-latin-600-normal.woff2", "600", "normal"),
  ("IBM Plex Mono", "ibm-plex-mono-latin-400-normal.woff2", "400", "normal"),
  ("IBM Plex Mono", "ibm-plex-mono-latin-600-normal.woff2", "600", "normal")]

# ------------------------------------------------------------------------------------ the palette

type Look* = object
  ## The six values a mode gives, and `lift`, what the paper is mixed with for a raised sheet.
  paper*, ink*, primary*, secondary*, warning*, success*, lift*: string

const
  light* = Look(paper: "#F3F2EE",      # marble
                 ink: "#1F2024",        # basalt
                 primary: "#8E3A93",    # porphyry purple
                 secondary: "#0E6E9E",  # blue glass
                 warning: "#D9A91E",    # gold leaf
                 success: "#2F8A57",    # malachite
                 lift: "#FFFFFF")
  dark* = Look(paper: "#15161A",       # the same floor by candlelight
                ink: "#ECEAE4",
                primary: "#D68BE0",     # porphyry in the candlelight
                secondary: "#6FC3EC",   # blue glass, lit
                warning: "#EBC44E", success: "#7FCF9B", lift: "#30323A")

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
  result.add "--font: 'Atkinson Hyperlegible Next', system-ui, -apple-system, 'Segoe UI', sans-serif;\n"
  result.add "--display: 'Space Grotesk', system-ui, -apple-system, 'Segoe UI', sans-serif;\n"
  result.add "--mono: 'Atkinson Hyperlegible Mono', ui-monospace, 'SF Mono', Menlo, Consolas, monospace;\n"
  # the two ends of a photograph: light stays light when the page is dark (post Heal a picture)
  result.add &"--photo-dark: {light.ink}; --photo-light: {light.lift};\n"
  result.add "--sheet: 2px;\n"   # the radius of a sheet: square corners, like a tile
  result.add "--dot: 18%;\n"     # the radius of a dot (a step, the kind of a note): a small tile
  result.add "--paper-image: none;\n"   # what is drawn on the paper, under everything: nothing

const townColours*: array[7, (string, string)] = [
  ## The colours of the post *A town of arrays*, the same in both modes, as a photograph: lists, that its program reads from the page.
  # snow, ice, path, rock, grass, water, earth, plaster, ochre, brick, timber, stone, slate, tiles, door, window, needles, trunk, metal, lamp
  ("paints", "#F4F7FA #A9C6D8 #A8967F #7C7A7C #7E9A56 #3F7FA0 #6B5344 #F0E6D2 #E0A84E #B5523B #7A4E33 #9A938A #4C5763 #A8452F #4A2E20 " &
             "#2C3E50 #2F5D43 #5A4030 #2B2B30 #FFE3A0"),
  ("glow", "#FFC266"),
  ("mark", "#D8432B"),   # what a trade is about, painted on the land
  # one colour for each hour of `townHours` (view.nim): the sky above and near the ground, the light from everywhere, the sun or the moon
  ("high", "#6FAEDB #7DB2D6 #6C86B8 #33406F #18213F #0E1530"),
  ("low", "#D9ECF6 #E6EDF0 #F7C59F #B27C91 #3C4C78 #24305A"),
  ("dim", "#8FA6BC #8CA0B8 #7F88AE #5F6B9C #46558A #38467A"),
  ("bright", "#7F7764 #968466 #A8683C #3A3040 #2A3558 #2E3C66")]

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
  beadsMark = svgUrl("""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 12"><rect x=".5" y="3" width="6.6" height="6.6" rx=".8"/><rect x="8.7" y="1.8" width="6.6" height="6.6" rx=".8"/><rect x="16.9" y="3" width="6.6" height="6.6" rx=".8"/></svg>""")
    ## three tiles in a row, the middle one laid a little higher: a place
  rodLine = svgUrl("""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 8"><rect x="1" y="1.5" width="5" height="5" rx=".6"/><rect x="9" y="1.5" width="5" height="5" rx=".6"/><rect x="17" y="1.5" width="5" height="5" rx=".6"/><rect x="25" y="1.5" width="5" height="5" rx=".6"/></svg>""")
    ## a row of tiles, repeated: under the masthead, above the footer, as a rule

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
/* the kind of a post or of a step (kindTag, nbPostCard in blocks.nim): its word on a tag, with
   a small tile in the colour of the kind; the same colour edges the card of a post. The word is
   always there, so the colour is never the only sign. */
.kind, .kind-tile, .note.post, .mosaic i, .phase-kinds i { --kind: var(--neutral-6); }
.kind.build, .kind-tile.build, .mosaic i.build, .phase-kinds i.build, .note.post.build { --kind: var(--primary); }          /* the library grows: the colour of what is built */
.kind.research, .kind-tile.research, .mosaic i.research, .phase-kinds i.research, .note.post.research { --kind: var(--secondary); }  /* what exists, and what it teaches */
.kind.side, .kind-tile.side, .mosaic i.side, .phase-kinds i.side, .note.post.side { --kind: var(--warning); }            /* a side quest */
.kind.performance, .kind-tile.performance, .mosaic i.performance, .phase-kinds i.performance, .note.post.performance { --kind: color-mix(in oklab, var(--primary) 45%, var(--warning)); }  /* how fast, and why: between the purple and the gold */
.kind.tooling, .kind-tile.tooling, .mosaic i.tooling, .phase-kinds i.tooling, .note.post.tooling { --kind: var(--success); }      /* what the work stands on; plan stays grey until there is a plan post */
.kind { display: inline-flex; align-items: center; gap: .4em; padding: .1rem .5rem; white-space: nowrap; vertical-align: .05em;
  font: 600 .72rem/1.5 var(--display); letter-spacing: .07em; text-transform: uppercase; color: var(--ink);
  background: color-mix(in oklab, var(--kind) 16%, var(--paper)); border-radius: var(--sheet); }
.kind::before { content: ""; width: .6em; height: .6em; flex: none; background: var(--kind); border-radius: var(--dot); }
.note.post { border-left: 4px solid var(--kind); }
.note.post .head::before { content: none; }   /* the tag's tile says the kind: no second dot */
.note.post .num { display: flex; flex-wrap: wrap; align-items: center; gap: .35rem .6rem; margin-bottom: .3rem; }
.kinds { display: flex; flex-wrap: wrap; gap: .5rem; margin: 1rem 0 1.4rem; padding: 0; list-style: none; }
.kinds li { margin: 0; font-size: .9rem; color: var(--neutral-8); }
.kind.ref { letter-spacing: .02em; text-transform: none; font-size: .8rem; }   /* the number of a post, as it is typed: side.16 */
/* the timeline of the devlog (nbPostDays): a row per day, a tile per post */
.days { margin: 1.2rem 0 1.6rem; padding: 0; list-style: none; }
.days li { display: flex; gap: .4rem 1rem; margin: 0; padding: .7rem 0; border-top: 1px solid var(--line); }
.days .day { flex: 0 0 6.2rem; font: 600 .82rem/1.9 var(--display); color: var(--muted); }
.days .day b { display: block; font-size: 1.3rem; line-height: 1.1; color: var(--ink); }
.days .tiles { display: flex; flex-wrap: wrap; align-content: flex-start; gap: .3rem; }
.days .quiet { color: var(--muted); font-size: .86rem; font-style: italic; }
.kind-tile { display: grid; place-items: center; box-sizing: border-box; min-width: 2rem; height: 2rem; padding: 0 .2rem; border-radius: var(--dot);
  font: 600 .74rem/1 var(--display); color: var(--ink); text-decoration: none; border-bottom: 5px solid var(--kind);
  background: color-mix(in oklab, var(--kind) 26%, var(--paper)); }
.kind-tile:hover, .kind-tile:focus-visible { outline: 2px solid var(--secondary); outline-offset: 1px; }
h1 { font: 760 2.35rem/1.08 var(--display); letter-spacing: -.03em; margin: .25rem 0 .7rem; text-wrap: balance; }
.lede { font-size: 1.16rem; line-height: 1.5; color: var(--neutral-8); font-style: italic; }
.lede p { margin: 0 0 .6rem; }

/* headings: three tiles are a place */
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
.tabella td { overflow-wrap: anywhere; }  /* long names, paths and links in a cell wrap on a phone */

/* figures: they take the page's colours, and switch with it */
figure { margin: 1.4rem 0; }
figcaption { color: var(--muted); font: 500 .86rem/1.4 var(--display); margin-top: .6rem; }
.figure-number { font-weight: 700; color: var(--neutral-8); text-decoration: none; margin-right: .2rem; }   /* Figure 3, in a post */
.figure-number:hover { text-decoration: underline; }
figure.diagram { padding: 1rem; background: var(--surface); border: 1px solid var(--line); border-radius: var(--sheet); overflow-x: auto; }
figure.diagram svg { display: block; margin: 0 auto; }
figure.diagram pre.drawn { margin: .8rem 0 0; }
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
   the colour, round, ringed so a colour near the paper's still shows */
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
/* a page whose sections have numbers (nbToc numbered): 2, 2.1 */
.toc.numbered ol { list-style: none; padding-left: 0; }
.toc.numbered ol ol { padding-left: 1.6rem; }
.toc .number { color: var(--muted); font-variant-numeric: tabular-nums; margin-right: .25rem; }
main { counter-reset: section; }
h2.numbered { counter-increment: section; counter-reset: part; }
h3.numbered { counter-increment: part; }
h2.numbered .num::before { content: counter(section) "\2002"; color: var(--muted); }   /* after the three tiles */
h3.numbered::before { content: counter(section) "." counter(part) "\2002"; color: var(--muted); }

/* notes and cards: a sheet set apart, with square corners, tinted with the colour of its kind */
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

/* the chain: one tile per step; it glows purple while it is built and turns to malachite when done */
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

/* the phases at a glance: a sheet each, with a small tile for every step */
.phases { display: grid; gap: .6rem; margin: 1.4rem 0; padding: 0; list-style: none; }
.phases li { position: relative; margin: 0; padding: .7rem 1rem .75rem; background: var(--surface); border: 1px solid var(--line); border-radius: var(--sheet); }
.phases li.started { border: 2px solid var(--primary); }   /* no purple behind the tiles: purple is a kind */
.phases p { margin: 0; }
.phases .name { font: 650 1.02rem/1.3 var(--display); }
.phases .name a { color: var(--ink); text-decoration: none; }
.phases .name a::before { content: ""; position: absolute; inset: 0; }   /* the whole sheet is the link */
.phases .name a::after { content: " →"; color: var(--secondary); }
.phases li:hover { border-color: var(--secondary); }
.phases li:focus-within { outline: 2px solid var(--secondary); outline-offset: 2px; }
.phases .name a:focus-visible { outline: none; }
.phases .gives { font-size: .92rem; line-height: 1.45; margin-top: .15rem; }
.phases .now { font: 600 .84rem/1.4 var(--display); margin-top: .3rem; }
.phases .steps { display: flex; align-items: flex-end; justify-content: space-between; gap: 1rem; margin-top: .5rem; }
.phases .mosaic { display: flex; flex-wrap: wrap; gap: 3px; }
.mosaic i, .phase-kinds i { box-sizing: border-box; width: .82rem; height: .82rem; flex: none; border: 1.5px solid var(--kind); }
.mosaic i.done, .phase-kinds i.done { background: var(--kind); }
.mosaic i.started { background: linear-gradient(to top, var(--kind) 50%, transparent 50%); }
.mosaic i.blocked { border-style: dashed; }
.phase-kinds { display: flex; flex-wrap: wrap; gap: .3rem .95rem; margin: 1.2rem 0 -.6rem; padding: 0; list-style: none; }
.phase-kinds li { display: flex; align-items: center; gap: .4rem; margin: 0; font: 600 .82rem/1.4 var(--display); color: var(--neutral-8); }
.phases .count { flex: none; color: var(--muted); font: 600 .78rem/1 var(--display); font-variant-numeric: tabular-nums; }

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
/* everything else a page was built with: one fold, a fold per file inside */
body > footer details.built { margin-top: .8rem; color: var(--ink); }
body > footer details.built > summary { color: var(--muted); font-size: .86rem; }
body > footer details.source { margin-top: 0; border-top: 0; }
details.built-file { margin: 0; border-top: 0; }
details.built-file > summary { font: 500 .86rem var(--mono); min-height: 40px; }
details.built-file > summary .lines { margin-left: auto; color: var(--muted); font-size: .8rem; }
details.built-file > p, p.built-file { font-size: .86rem; overflow-wrap: anywhere; }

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

# --------------------------------------------------------------------------- a look beside another
#
# The rules of the blocks that show a look as data (blocks.nim: `nbLookSpecimen`,
# `nbFontSample`), used by the post *The look, iterated*.

const lookRules = """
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
/* the typefaces of a look, in the page's own colours */
.font-sample { margin: 1rem 0; padding: .8rem 1rem .3rem; background: var(--surface); border: 1px solid var(--line); border-radius: var(--sheet); }
.font-sample .who { font: 600 .72rem var(--display); letter-spacing: .09em; text-transform: uppercase; color: var(--muted); margin: 0 0 .3rem; }
.font-sample .big { font: 720 1.5rem/1.2 var(--display); letter-spacing: -.02em; margin: 0 0 .4rem; }
.font-sample .text { font: 400 1rem/1.6 var(--font); margin: 0 0 .5rem; }
.font-sample pre { margin: 0 0 .6rem; }
.font-sample pre > code { font-family: var(--mono); }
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

# The rules of the drawings of an array (the post *Pictures of an array*,
# docs/devlog/data/pictures_of_an_array/draw.nim) and of an interactive figure (`nbInteractive`).

func arrayRules(): string =
  result = """
/* an array drawn as tiles: the rules are the library's (drawCss, src/narry/draw.nim), put here
   by arrayRules; this gives its variables the tokens of the look */
.arr { --arr-paper: var(--paper); --arr-ink: var(--ink); --arr-muted: var(--muted); --arr-line: var(--neutral-5);
  --arr-faint: var(--neutral-4); --arr-shade: var(--secondary); --arr-mark: var(--warning);
  --arr-ax0: var(--primary); --arr-ax0-text: var(--primary-text); --arr-ax1: var(--secondary);
  --arr-ax1-text: var(--secondary-text); --arr-ax2: var(--success); --arr-ax2-text: var(--success-text);
  --arr-mono: var(--mono); --arr-sans: var(--display); }
/* a mosaic: an item is a tile of one of six colours */
.arr .m0 { fill: var(--secondary-soft); } .arr .m1 { fill: var(--primary); } .arr .m2 { fill: var(--warning); }
.arr .m3 { fill: var(--ink); } .arr .m4 { fill: var(--success); } .arr .m5 { fill: var(--secondary); }
/* a picture cut into piles: the tiles a pile does not read are dimmed, the chosen pile is framed */
.arr .dim { opacity: .16; }
.arr g[data-i] { cursor: pointer; }
/* an interactive figure: a drawing with buttons, made by code compiled with nim js */
figure.interactive { padding: 1rem; background: var(--surface); border: 1px solid var(--line); border-radius: var(--sheet); }
.app .app-code { margin: 0 0 .7rem; }
.app-facts { display: flex; flex-wrap: wrap; gap: .25rem .9rem; margin: .5rem 0; font: 500 .84rem/1.5 var(--display); color: var(--neutral-8); }
.app-facts b { font-family: var(--mono); font-weight: 600; color: var(--ink); }
.app-view, .app-copy { padding: 0 .45rem; color: var(--ink); }
.app-view { background: var(--success-soft); }
.app-copy { background: var(--warning-soft); }
.app-drawing { overflow-x: auto; margin: .7rem 0; }
.app-drawing svg { display: block; margin: 0 auto; }
.app-drawing [data-i] { cursor: pointer; }
.app-note, .app-where { margin: .45rem 0; font-size: .92rem; line-height: 1.45; }
.app-where { color: var(--neutral-8); }
.app-buttons { display: flex; flex-wrap: wrap; gap: .4rem; margin-top: .6rem; }
.app-buttons button { min-height: 44px; padding: 0 .7rem; font: 500 .84rem var(--mono); color: var(--ink); background: var(--paper);
  border: 1px solid var(--neutral-5); border-radius: var(--sheet); cursor: pointer; }
.app-buttons button:hover { border-color: var(--secondary); background: var(--secondary-soft); }
/* the keys of a telephone (the post Name that tune), and what was read wrong */
.app-keys.app-buttons { display: grid; grid-template-columns: repeat(3, 1fr); max-width: 260px; }
.app-keys button { font-size: 1.1rem; }
.app-facts u { text-decoration: none; background: var(--warning-soft); }
.app-buttons .app-back { font-family: var(--display); color: var(--neutral-8); border-style: dashed; }
/* cells of memory that are not numbers, and the walk of a question (the post Why arrays?) */
.arr .hdr rect { fill: var(--neutral-2); }
.arr .ptr rect { fill: var(--primary-soft); }
.arr .ptr text { fill: var(--primary-text); font-size: 13px; }
.arr .dim { opacity: .5; }
.arr text.mark { font-size: 14px; }
.app-slide { display: flex; align-items: center; gap: .6rem; max-width: 420px; margin: .3rem auto; font: 500 .84rem var(--display); color: var(--neutral-8); }
/* the town (the post A town of arrays): its colours are read by the program that paints it */
TOWN
.app-town svg, .app-town canvas { display: block; width: 100%; height: auto; aspect-ratio: 720 / 560; touch-action: pan-y; cursor: grab; }
.app-slide.app-named label { flex: 0 0 5.6rem; font: 600 .84rem/1.2 var(--display); color: var(--ink); }
.app-slide input { flex: 1; min-width: 0; height: 44px; margin: 0; accent-color: var(--primary); cursor: pointer; }
.app-legend { list-style: none; margin: .5rem 0; padding: 0; display: grid; gap: .45rem; font-size: .9rem; line-height: 1.4; }
.app-legend li { display: flex; gap: .6rem; align-items: flex-start; }
.app-legend svg { flex: none; }
/* the examples of the user guide, run in the reader's browser: one line each */
.guide-run { gap: .2rem; }
.guide-run li { display: block; padding: .1rem .6rem; border-left: 3px solid var(--line); font-size: .84rem; }
.guide-run li.same { border-color: var(--success); }
.guide-run li.differs { border-color: var(--warning); background: var(--warning-soft); }
.guide-run li b { font-family: var(--mono); font-weight: 600; }
.guide-run li pre { display: none; margin: .3rem 0; padding: .4rem .6rem; font: 400 12.5px/1.5 var(--mono); }
.guide-run li.differs pre { display: block; }
.app-steps { margin: .4rem 0 .5rem; padding-left: 1.3rem; font-size: .92rem; line-height: 1.45; }
.app-steps li { margin: .2rem 0; }
.arr .hit rect { stroke: var(--ink); stroke-width: 2; }
.app-title { margin: 1.1rem 0 .35rem; font: 600 .95rem/1.3 var(--display); color: var(--ink); }
.app-title span { margin-left: .4rem; font-weight: 500; font-size: .82rem; color: var(--neutral-8); }
.app-buttons .app-on { color: var(--ink); background: var(--secondary-soft); border-color: var(--secondary); border-width: 2px; }
/* arrays with many axes (the post Why so many dimensions?): a tile whose colour is its own numbers,
   the name over a grid, a shape read aloud, a sound as dots, and one line of buttons for each axis */
.arr rect[data-i] { cursor: pointer; }
.arr .shape rect { fill: var(--surface); stroke: var(--ax); stroke-width: 1.6; }
.arr .shape text.count { font: 600 15px var(--mono); fill: var(--ink); }
.arr .zero { stroke: var(--neutral-4); stroke-width: 1; }
.arr .wave { fill: none; stroke: var(--ax); stroke-width: 1; opacity: .55; }
.arr .dot { fill: var(--ax); }
/* a run of the benchmark (docs/benchmarks.nim): the sea is narry, the purple is NumPy, grey is a tie */
.bench .ours { fill: var(--secondary); } .bench .theirs { fill: var(--primary); } .bench .same { fill: var(--neutral-5); }
.bench .line { fill: none; stroke-width: 2; stroke-linejoin: round; }
.bench .line.ours { stroke: var(--secondary); } .bench .line.theirs { stroke: var(--primary); }
.bench .grid { stroke: var(--neutral-3); stroke-width: 1; } .bench .axis { stroke: var(--neutral-6); stroke-width: 1; }
.bench text.lab { font-size: 10.5px; } .bench text.name { font: 600 11.5px var(--mono); fill: var(--ink); }
/* a picture painted pixel by pixel, and the line of code that paints it (the post What is a shader?); below 16px an iPhone zooms in on a line that is typed */
.app-paint { display: block; width: 100%; aspect-ratio: 3 / 2; margin: 0 0 .6rem; border-radius: var(--sheet); }
.app-line { display: block; width: 100%; min-height: 44px; margin-top: .3rem; padding: .45rem .6rem; resize: none; font: 500 16px/1.45 var(--mono); color: var(--ink); background: var(--paper);
  border: 1px solid var(--neutral-5); border-radius: var(--sheet); }
.app-console { display: flex; flex-wrap: wrap; align-items: center; justify-content: center; gap: .8rem 1.2rem; }
.app-screen { flex: 1 1 280px; min-width: 0; max-width: 480px; width: 100%; height: auto; border: 6px solid var(--neutral-8); border-radius: var(--sheet); }
.app-crank { flex: 0 0 132px; width: 132px; touch-action: none; cursor: grab; }
.app-crank circle { fill: var(--surface); stroke: var(--line); stroke-width: 2; }
.app-crank path { stroke: var(--neutral-8); stroke-width: 9; stroke-linecap: round; }
.app-crank g circle { fill: var(--primary); stroke: none; }
.app-crank path + circle, .app-crank g + circle { fill: var(--primary); stroke: none; }
/* two drums (the post Two drums that sound the same): purple is up, blue is down, a wall is ink */
svg.drum { display: block; width: 100%; max-width: 560px; height: auto; margin: 0 auto; }
.drum-skin { fill: var(--surface); stroke: none; }
.drum-edge { fill: none; stroke: var(--ink); stroke-width: 1.8; stroke-linejoin: round; }
.drum-fold { fill: none; stroke: var(--neutral-5); stroke-width: 1; stroke-dasharray: 3 3; }
.drum-old, .drum-new { fill: var(--surface); stroke: var(--ink); stroke-width: 1.2; stroke-linejoin: round; } .drum-new { fill: color-mix(in oklab, var(--primary) 35%, var(--surface)); }
.drum-up { fill: var(--primary); } .drum-down { fill: var(--secondary); }
.drum-tile { fill: var(--primary); fill-opacity: 0; } .drum-tile.drum-below { fill: var(--secondary); }
.drum-pull { stroke: var(--secondary); stroke-width: 3; }
.drum-point { fill: var(--secondary); }
.drum text { fill: var(--ink); font: 500 11px var(--display); }
.drum .drum-name { font-weight: 600; font-size: 12px; }
.drum .drum-number { font: 600 14px var(--mono); }
.drum .drum-sum { font: 600 10.5px var(--mono); }
.drum .drum-index { font: 600 11px var(--mono); fill: var(--paper); }
.drum .drum-small { font-size: 10px; fill: var(--neutral-8); }
.drum-bar { fill: var(--neutral-8); } .drum-axis { stroke: var(--neutral-6); stroke-width: 1; }
.drum-mark { fill: none; stroke: var(--ink); stroke-width: 2; }
.drum-hit { cursor: pointer; touch-action: manipulation; }
.surface { stroke: var(--paper); stroke-width: .5; stroke-linejoin: round; }
.surface-floor { fill: color-mix(in oklab, var(--secondary) 30%, var(--surface)); }
.surface-0 { fill: color-mix(in oklab, var(--primary) 0%, var(--secondary)); }
.surface-1 { fill: color-mix(in oklab, var(--primary) 11%, var(--secondary)); }
.surface-2 { fill: color-mix(in oklab, var(--primary) 22%, var(--secondary)); }
.surface-3 { fill: color-mix(in oklab, var(--primary) 33%, var(--secondary)); }
.surface-4 { fill: color-mix(in oklab, var(--primary) 44%, var(--secondary)); }
.surface-5 { fill: color-mix(in oklab, var(--primary) 55%, var(--secondary)); }
.surface-6 { fill: color-mix(in oklab, var(--primary) 66%, var(--secondary)); }
.surface-7 { fill: color-mix(in oklab, var(--primary) 77%, var(--secondary)); }
.surface-8 { fill: color-mix(in oklab, var(--primary) 88%, var(--secondary)); }
.surface-9 { fill: color-mix(in oklab, var(--primary) 99%, var(--secondary)); }
/* snow crystals (the post How snow crystals grow): a round window on the night, the same in both modes, as a photograph */
svg.snow { display: block; width: 100%; max-width: 560px; height: auto; margin: 0 auto; }
.snow-sky { fill: var(--photo-dark); }
.snow-ice { stroke: var(--photo-light); }
.snow-ice1 { stroke: color-mix(in oklab, var(--photo-light) 52%, var(--photo-dark)); }
.snow-ice2 { stroke: color-mix(in oklab, var(--photo-light) 66%, var(--photo-dark)); }
.snow-ice3 { stroke: color-mix(in oklab, var(--photo-light) 83%, var(--photo-dark)); }
.snow-air1 { stroke: color-mix(in oklab, var(--photo-light) 7%, var(--photo-dark)); }
.snow-air2 { stroke: color-mix(in oklab, var(--photo-light) 14%, var(--photo-dark)); }
.snow-air3 { stroke: color-mix(in oklab, var(--photo-light) 21%, var(--photo-dark)); }
.snow-air4 { stroke: color-mix(in oklab, var(--photo-light) 28%, var(--photo-dark)); }
.snow text { fill: var(--ink); font: 500 11px var(--display); }
.snow.chart .band { fill: var(--secondary-soft); }
.snow.chart .band.other { fill: var(--primary-soft); }
.snow.chart .axis { fill: none; stroke: var(--neutral-7); stroke-width: 1; }
.snow.chart .curve { fill: none; stroke: var(--ink); stroke-width: 1.5; stroke-dasharray: 4 3; }
.snow.chart .kind { fill: var(--paper); stroke: var(--ink); stroke-width: 1.1; stroke-linejoin: round; stroke-linecap: round; }
.snow.chart .note { font-size: 10px; fill: var(--neutral-8); }
.snow.chart text { font-size: 10px; }
figure.maths { margin: 1.2rem 0; }
.maths-tex { overflow-x: auto; overflow-y: hidden; padding: .2rem 0; font-size: .95em; }
.maths-tex .katex-display { margin: 0; }
/* a small floor drawn tile by tile, as hexagons or as the array it is kept in (the same post) */
svg.floor { display: block; width: 100%; max-width: 480px; height: auto; margin: 0 auto; }
.floor .tile polygon { fill: var(--paper); stroke: var(--neutral-5); stroke-width: 1; }
.floor .tile text { fill: var(--ink); font: 500 10px var(--mono); }
.floor .tile-near polygon { fill: var(--secondary-soft); stroke: var(--secondary); }
.floor .tile-ice polygon { fill: var(--secondary); stroke: var(--secondary); }
.floor .tile-ice text { fill: var(--paper); font-weight: 600; }
.floor .tile-ghost polygon { stroke-dasharray: 3 2; }
.floor .floor-title { fill: var(--ink); font: 600 12px var(--display); }
.app[data-app="floor"] .tile { cursor: pointer; }
.floor-switch { justify-content: center; }
/* an orbit from above, a strip of sky and a row of sightings (the post A planet lost, and found) */
svg.orbit { display: block; width: 100%; max-width: 480px; height: auto; margin: 0 auto; }
.orbit text { fill: var(--ink); font: 500 11px var(--display); }
.orbit text.soft { fill: var(--neutral-8); }
.orbit .axis { stroke: var(--neutral-5); stroke-width: 1; }
.orbit .grid { stroke: var(--neutral-3); stroke-width: 1; }
.orbit .path { fill: none; stroke-width: 2; }
.orbit .thick { stroke-width: 6; stroke-linecap: round; }
.orbit .was { stroke: var(--neutral-6); stroke-dasharray: 4 3; stroke-width: 1.5; }
.orbit .ours { stroke: var(--secondary); } .orbit .his { stroke: var(--primary); } .orbit .round { stroke: var(--neutral-7); }
.orbit .fill-ours { fill: var(--secondary); } .orbit .fill-his { fill: var(--primary); } .orbit .fill-round { fill: var(--neutral-7); }
.orbit .fill-found { fill: var(--success); } .orbit .fill-seen { fill: var(--ink); } .orbit .fill-sun { fill: var(--warning); stroke: var(--ink); }
.orbit .fill-moved { fill: var(--warning); stroke: var(--ink); stroke-width: 1.5; }
.orbit .look { stroke: var(--success); stroke-width: 1.2; stroke-dasharray: 2 3; }
.orbit .moon { fill: var(--neutral-2); stroke: var(--neutral-6); }
.orbit .drag { touch-action: none; cursor: ns-resize; }
.app-sky { display: block; width: 100%; max-width: 420px; height: auto; aspect-ratio: 1; margin: 0 auto; border-radius: 50%; }
.app-globe { display: block; width: 100%; max-width: 440px; height: auto; aspect-ratio: 1; margin: 0 auto; touch-action: none; cursor: grab; }
.app-axes { display: grid; gap: .35rem; margin: .6rem 0; }
.app-axis, .app-axis.app-buttons { display: flex; flex-wrap: nowrap; align-items: center; gap: .35rem; margin-top: 0; }
.app-axis-name { flex: 1 1 5.5rem; min-width: 0; font: 600 .84rem/1.2 var(--display); color: var(--ink); }
.app-axis-name small { display: block; font-weight: 500; font-size: .76rem; color: var(--neutral-8); }
.app-axis .app-step { flex: 0 0 44px; padding: 0; font-size: 1.05rem; }
.app-axis .app-value { flex: 0 0 5.4rem; text-align: center; font: 500 .8rem/1.2 var(--mono); color: var(--ink); }
.app-axis button:disabled { opacity: .35; cursor: default; }
/* a picture painted pixel by pixel on a canvas, two of them side by side, and a slider between − and + */
.app-greys { margin: .5rem 0; }
.app-greys svg, .app-greys canvas { display: block; width: 100%; height: auto; image-rendering: pixelated; }
/* a photograph with its own colours, that turns under a finger (the post Rays through a glass ball) */
.app-photo { margin: .5rem 0; }
.app-photo svg, .app-photo canvas { display: block; width: 100%; height: auto; border-radius: var(--sheet); }
.app-photo canvas { touch-action: pan-y; cursor: grab; }
.app-pair { display: grid; grid-template-columns: 1fr 1fr; gap: .8rem; }
.app-pair .app-title { margin-top: .6rem; }
.app-slide { flex-wrap: nowrap; align-items: center; }
.app-slide button { flex: 0 0 44px; padding: 0; font-size: 1.05rem; }
.app-slide input { flex: 1 1 auto; min-width: 0; height: 44px; margin: 0; accent-color: var(--secondary); cursor: pointer; }
"""
  var town = ":root {"
  for (name, colours) in townColours: town.add " --town-" & name & ": " & colours & ";"
  result = result.replace("TOWN\n", town & " }\n")
  result = drawCss() & result   # the library's rules first: the page's own may add to them

func filterRules(): string =
  ## The filter of the devlog (nbKindFilter): a radio button per kind, and what the page hides while one is on.
  result = """
.only { position: fixed; top: 0; left: 0; width: 1px; height: 1px; margin: 0; opacity: 0; pointer-events: none; }
label.kind { cursor: pointer; min-height: 1.9rem; padding: .1rem .7rem; border: 1px solid transparent; }
.kind.all { --kind: var(--ink); }
body:has(#only-all:checked) label[for="only-all"] { border-color: var(--ink); }
body:has(#only-all:focus-visible) label[for="only-all"] { outline: 2px solid var(--secondary); outline-offset: 2px; }
"""
  for kind in ["research", "plan", "build", "tooling", "performance", "side", "release"]:
    let on = "body:has(#only-" & kind & ":checked) "
    result.add on & ".note.post:not(." & kind & ") { display: none; }\n" &
      on & ".kind-tile:not(." & kind & ") { opacity: .18; }\n" &
      on & "label[for=\"only-" & kind & "\"] { border-color: var(--ink); }\n" &
      "body:has(#only-" & kind & ":focus-visible) label[for=\"only-" & kind & "\"] { outline: 2px solid var(--secondary); outline-offset: 2px; }\n"

const css* = fonts & tokens & marks & rules & lookRules & arrayRules() & filterRules()
  ## All the CSS of a page.

const wordmarkSvg* = """<svg viewBox="0 0 32 32" aria-hidden="true"><rect class="bead" x="3" y="3" width="12" height="12" rx="1.6"/><rect class="bead one" x="17" y="3" width="12" height="12" rx="1.6"/><rect class="bead" x="3" y="17" width="12" height="12" rx="1.6"/><rect class="bead" x="17" y="17" width="12" height="12" rx="1.6"/></svg>"""
  ## narry's mark: four tiles, a 2 by 2 array, one of them in the reference's purple. The
  ## header puts it before the name; its colours come from the tokens.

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
