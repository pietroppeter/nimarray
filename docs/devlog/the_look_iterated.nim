## devlog: 23 Dec 2026 F tool.3 | The look, iterated | Abaco was made in one sitting. Here it stands beside three other looks, in light and in dark, and any of them can be worn on the whole site before choosing.
## kind: tooling
import std/[os, strformat, strutils, tables]
import nimib
import tabelline, tabelline/nimib
import ../blocks
import data/the_look_iterated/contrast

nbInit
nb.usePost()

let here = currentSourcePath().parentDir / "data" / "the_look_iterated"
let looks = readLooks(readFile(here / "looks.json"))
let roles = ["paper", "ink", "primary", "secondary", "warning", "success"]

func value(l: Look, role: string): string =
  case role
  of "paper": l.paper
  of "ink": l.ink
  of "primary": l.primary
  of "secondary": l.secondary
  of "warning": l.warning
  else: l.success

nbLooks looks

nbNote """
On 24 December 2026 Pietro chose **Tessere**, as it is: its colours, its shapes and its
typefaces. The site wears it now ([decision 0010](../../decisions/#0010-the-look-is-tessere)).
The try-out this post describes was removed with the choice, so the buttons that put a look on
every page are gone; the four looks are still shown below as they were.
""", nkInfo, "Since then"

nbText: &"""
## The short version

- [The first post](../a-stage-for-an-array/#abaco-the-look) gave the site a look called Abaco
  and asked whether it was the right one. This post puts **{looks.len} looks** side by side:
  Abaco as it is, and three others made for the comparison, {looks[1].name}, {looks[2].name}
  and {looks[3].name}.
- Each look is a name and its picture, six colours for the light mode and six for the dark,
  a few shapes, and three typefaces. Each is shown as a small page in a frame, once in light
  and once in dark.
- A small page is not a real one. So **any look can be worn**: a button puts it on this page
  and on every other page of the site, in your browser only, until you take it off.
- The three parts come apart. The colours of one look can be worn with the shapes of another
  and the typefaces of a third.
- Every text colour of every look passes the reading test (level AA of WCAG) on its paper, in
  both modes. The numbers are computed on this page.
- Nothing changes for other readers. The site stays in Abaco until Pietro chooses.

## What a look is made of

A look has four parts, and each answers a different question.

| Part | What it is | The question |
| --- | --- | --- |
| The name | a word and the picture behind it | what is an array like? |
| The colours | six values per mode: paper, ink, primary, secondary, warning, success | does it read well, and does each colour say its role? |
| The shapes | the mark before a heading, the rule, the wordmark, the corners, the dots | does the picture show without getting in the way? |
| The typefaces | one for headings, one for text, one for code | is a long post pleasant on a phone, and are numbers clear? |

The roles of the colours do not change from look to look. The primary is the reference (the
Array API standard and NumPy) and the step being built now. The secondary is nimarray, Nim and
links. The warning is never text. The success says done. On 23 December Pietro found that a
red primary read as an error, so no look here has a red one: they are pinks and a purple.

Every other colour of a page (the greys, the soft backgrounds of notes, the colours of code)
is mixed from the six by the browser. That is why a look can be swapped by changing six values.

## Try a look on

While the choice was open, this section had three rows of buttons, one row each for the
colours, the shapes and the typefaces of the four looks. Pressing a name changed this page and
every other page of the site, in the reader's browser only, and a bar at the top of each page
said what was worn and had the way back. A choice could be told in three words, colours, shapes
and fonts, such as `tessere.abaco.abaco`.
"""

nbText: """
## The four looks

Each small page below has the same content: the wordmark, a heading with its mark, a sentence
with code and a link, a note about the reference and one about Nim, three steps, code, a small
table and a rule. Only the look changes.
"""

for c in looks:
  nbText: &"""
### {c.name}

*{c.name}* is Italian for {c.means}. {c.idea}

- **Colours**: {c.names["paper"]} for the paper and {c.names["ink"]} for the ink;
  {c.names["primary"]} for the reference, {c.names["secondary"]} for nimarray;
  {c.names["warning"]} warns and {c.names["success"]} says done. The dark mode is {c.night}.
- **Shapes**: {c.shapes}.
- **Typefaces**: {c.fontNames[0]} for headings, {c.fontNames[1]} for text, {c.fontNames[2]}
  for code.
"""
  nbLookSpecimen c

  nbFold &"The six colours of {c.name}, as values":
    block:
      type Row = object
        role, name, light, dark: string
      var rows: seq[Row]
      for r in roles:
        rows.add Row(role: r, name: c.names[r], light: c.light.value(r), dark: c.dark.value(r))
      let t = tabella(rows, rownameCol = "role"):
        tabHeader c.name, "six values per mode"
        colsLabel {"name": "called"}
        fmtSwatch ["light", "dark"]
        optCssTheme()
      nbTable t

nbText: """
## Side by side

The same four looks in one table, to compare one part at a time.
"""

block:
  type Row = object
    look, paper, primary, secondary, night, headings, text: string
  var rows: seq[Row]
  for c in looks:
    rows.add Row(look: c.name, paper: c.light.paper, primary: c.light.primary,
                 secondary: c.light.secondary, night: c.dark.paper,
                 headings: c.fontNames[0], text: c.fontNames[1])
  let t = tabella(rows, rownameCol = "look"):
    tabHeader "Four looks", "the colours are those of the light mode; night is the paper of the dark mode"
    fmtSwatch ["paper", "primary", "secondary", "night"]
    optCssTheme()
  nbTable t

nbText: """
What sets each apart, in a line:

- **Abaco** is the warmest: cream paper, brown ink, a brown night. Its text is a serif.
- **Telaio** is cooler and quieter: grey linen, blue-black ink, a navy night. Headings are a
  serif with character, so it reads most like a book.
- **Tessere** is the plainest and the sharpest: near-white paper, near-black ink, square
  corners, no serif anywhere. Its primary is the only purple.
- **Millimetrata** is the only one that draws on the paper: a grid, everywhere. Its night is
  the only one that is a colour, blue.

## Can it be read?

A colour has to be readable before it is pleasant. [WCAG](https://www.w3.org/TR/WCAG22/#contrast-minimum)
measures the contrast between a text and its background as a ratio, from 1 (the same colour)
to 21 (black on white), and asks for at least 4.5 for text (level AA); 7 is the stricter level
AAA.

The pages never use a pure role colour for text. Text in a role's colour is that colour mixed
with the ink (55 parts of the colour, 45 of the ink), and the muted grey is 65 parts of ink in
the paper. The browser makes these mixes in a colour space called
[Oklab](https://bottosson.github.io/posts/oklab/), where a mix of two colours looks halfway
between them. The module
[contrast.nim](https://github.com/pietroppeter/nimarray/blob/main/docs/devlog/data/the_look_iterated/contrast.nim)
makes the same mixes in Nim and measures them. One of them, by hand:
"""

nbCode:
  let abaco = looks[0].light
  let paper = rgb(abaco.paper)
  let pinkText = mix(rgb(abaco.primary), rgb(abaco.ink), 55)
  echo "peony pink on boxwood:          ", contrast(rgb(abaco.primary), paper).formatFloat(ffDecimal, 1)
  echo "its text colour, mixed with ink: ", contrast(pinkText, paper).formatFloat(ffDecimal, 1)

nbText: """
And all of them, for every look and both modes:
"""

type Reading = object
  look, mode: string
  ink, muted, primary, secondary, success: float

var readings: seq[Reading]
for c in looks:
  for (mode, l) in [("light", c.light), ("dark", c.dark)]:
    let (paper, ink) = (rgb(l.paper), rgb(l.ink))
    template text(colour: string): float = contrast(mix(rgb(colour), ink, textShare.float), paper)
    readings.add Reading(look: c.name, mode: mode, ink: contrast(ink, paper),
                         muted: contrast(mix(ink, paper, 65), paper), primary: text(l.primary),
                         secondary: text(l.secondary), success: text(l.success))

block:
  let t = tabella(readings, rownameCol = "mode", groupnameCol = "look"):
    tabHeader "Contrast of each text colour on its paper", "WCAG ratio; 4.5 is level AA, 7 is level AAA"
    colsLabel {"primary": "primary text", "secondary": "secondary text", "success": "success text"}
    fmtNumber ["ink", "muted", "primary", "secondary", "success"], decimals = 1
    optCssTheme()
  nbTable t

var lowest = readings[0].muted
var lowestWhere = ""
var belowAaa = 0
for r in readings:
  for (name, v) in [("ink", r.ink), ("muted", r.muted), ("primary text", r.primary),
                    ("secondary text", r.secondary), ("success text", r.success)]:
    if v <= lowest: (lowest, lowestWhere) = (v, &"the {name} of {r.look}, {r.mode}")
    if v < 7: inc belowAaa
doAssert lowest >= 4.5, "a text colour fails level AA: " & lowestWhere

nbNote &"""
Every text colour passes level AA. The lowest is {lowestWhere}, at
{lowest.formatFloat(ffDecimal, 1)}. {belowAaa} of the {readings.len * 5} are under 7: the
muted greys, which are for small labels, and some greens in the light mode. The build of this
page fails if a value falls under 4.5.
""", nkDone, "Checked"

nbText: """
What was not measured: the colours of code (they are mixed with more ink, so they are darker
than the text colours above), and how the looks read for people who see colours differently.
The roles never depend on colour alone: a note has a title, a step has its word.

## The typefaces

A post is read on a phone for ten minutes, and it is full of numbers and code. So the text
face has to be calm, and the code face has to tell `l` from `1` and `O` from `0`. Here are
the four sets on the same words, in the colours this page wears now.
"""

for c in looks: nbFontSample c

nbText: """
- **Abaco** has the faces of nimaki: Bricolage Grotesque, Source Serif 4, JetBrains Mono. They
  work, and they are not nimarray's own.
- **Telaio** has two serifs: Fraunces, soft and a little old, and Literata, made for reading
  books on screens. Commit Mono is plain and even.
- **Tessere** has no serif: Space Grotesk, whose figures are its most recognisable part, and
  the two Atkinson Hyperlegible faces, drawn so that similar letters cannot be mistaken.
- **Millimetrata** has one family for everything, IBM Plex: the sans, the serif and the mono
  were drawn together.

All of them are free to use and to ship (SIL Open Font License); the files are in the
repository, with their licences, and no page asks another site for anything.
"""

nbNote """
The new typefaces carry Latin letters only, not the Latin Extended set that Abaco's faces
have. A name such as Nāmaka would fall back to another face. The look that is chosen gets the
extended files.
""", nkWarning, "Not yet complete"

nbText: """
## What I would choose

I made all four, so this is one opinion, said to be argued with.

- **Colours: Tessere.** It is the one where the two main colours are furthest apart, a purple
  and a blue-green, so the reference and nimarray are never confused, and a pink no longer sits
  next to brass and looks like an alarm. Its paper is the most neutral, which is kind to tables
  and to diagrams.
- **Shapes: Abaco or Tessere.** Beads and tiles are both small and quiet. The grid of
  Millimetrata is the most striking idea, and the one I would tire of first: it is behind
  every paragraph.
- **Typefaces: Telaio's text with Abaco's code.** Literata is the most comfortable of the four
  text faces at phone size, and JetBrains Mono is the clearest code face.
- **The name** follows the shapes: the name is the picture, and the shapes draw it.

That is `tessere.tessere.telaio` in the picker, or `tessere.abaco.telaio` with the beads kept.
A mix is a real option: the parts were built to come apart.
"""

nbNote """
Which look should nimarray wear?

1. One of the four as it is, or a mix: its three words from [the picker](#try-a-look-on).
2. Or none: what is wrong with them, and a second round follows. A different picture for an
   array is welcome too.
3. The name. If the shapes are kept and the colours change, does the name stay?

Small things can be said in the review mode of this page, on the words they are about.

**Pietro's answer**, 24 December 2026: Tessere, chosen on a card that offered the four looks
whole. So the three parts are Tessere's (`tessere.tessere.tessere`), and the name is Tessere.
It is carried out in [decision 0010](../../decisions/#0010-the-look-is-tessere) and in
`docs/theme.nim`.
""", nkQuestion, "For Pietro"

nbText: """
## What this changes for nimarray

- Nothing yet for a reader: the site is in Abaco, and the looks are tried only by who presses
  a button.
- `docs/theme.nim` has two new tokens, `--dot` (how round a dot is) and `--paper-image` (what
  is drawn on the paper), so a look can change its dots and its paper without new rules.
- A look is now data: `LookCandidate` in `docs/theme.nim`, read from this post's
  [looks.json](https://github.com/pietroppeter/nimarray/blob/main/docs/devlog/data/the_look_iterated/looks.json).
  The three blocks of this post are in `docs/blocks.nim`: `nbLookPicker`, `nbLookSpecimen` and
  `nbFontSample`.
- When Pietro has chosen, a second pull request makes the choice the look of the site, removes
  the try-out (its rules, its script and the typefaces not kept), and records the answer in the
  note above. The step `look` of the [roadmap](../../roadmap/) is done then, not before.

## Sources

- The first post, [A stage for an array](../a-stage-for-an-array/), where Abaco is described
  and every component is shown.
- nimaki's post [Pomice, the look of nimaki](https://pietroppeter.github.io/nimaki/devlog/pomice/),
  whose way of building a look (six tokens per mode, contrast measured on the page) this post
  follows.
- [WCAG 2.2](https://www.w3.org/TR/WCAG22/#contrast-minimum), for the contrast ratio and its
  levels, and Björn Ottosson's [A perceptual color space for image
  processing](https://bottosson.github.io/posts/oklab/), for Oklab.
- The typefaces, each from its project through [Fontsource](https://fontsource.org):
  [Fraunces](https://github.com/undercasetype/Fraunces),
  [Literata](https://github.com/googlefonts/literata),
  [Commit Mono](https://github.com/eigilnikolajsen/commit-mono),
  [Space Grotesk](https://github.com/floriankarsten/space-grotesk),
  [Atkinson Hyperlegible Next and Mono](https://github.com/googlefonts/atkinson-hyperlegible-next),
  [IBM Plex](https://github.com/IBM/plex).
- Not read: anything on the history of looms, dyes, mosaics or graph paper. Wikipedia could not
  be reached from where this post was written, so the pictures behind the names are only
  pictures, and the colour names (madder, woad, weld, porphyry) are borrowed without a claim
  about them.
"""

nbSave
