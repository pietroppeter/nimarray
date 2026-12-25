## devlog: 24 Dec 2026 N side.4 | The first arrays | Fortran gave the array a place in memory in 1956. Iverson's notation gave it a meaning of its own in 1962. The words we use today, rank, shape, axis, stride, broadcast, were picked up on the way, and each has a date.
## kind: side
import std/[strutils, strformat, json, os, sequtils]
import nimib
import tabelline, tabelline/nimib
import ../blocks
import nimarray
import data/the_first_arrays/[fortran1956, timeline]

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "the_first_arrays"
let events = loadEvents(here / "timeline.json")
let wordsFile = parseFile(here / "words.json")
let sources = wordsFile["sources"]

proc src(key: string): string = sources[key].getStr

proc part(file, start: string): string =
  ## The declaration of `file` that starts with `start`, up to the next blank line: the code
  ## as it is in the repository.
  let lines = readFile(here / file).splitLines
  var i = 0
  while i < lines.len and not lines[i].startsWith(start): inc i
  doAssert i < lines.len, file & " has no line starting with " & start
  var j = i + 1
  while j < lines.len and lines[j].len > 0: inc j
  "```nim\n" & lines[i ..< j].join("\n") & "\n```\n"

proc subscripts(s: seq[int]): string =
  ## Subscripts as Fortran writes them: A(2,1).
  "A(" & s.mapIt($it).join(",") & ")"

var targetRows = ""
for line in readFile(here / "targets.txt").strip.splitLines:
  targetRows.add "| " & line & " |\n"
targetRows = targetRows.strip

let firstYear = events[0].year
var shapeYear = 0
for w in wordsFile["words"]:
  if w["word"].getStr == "shape": shapeYear = w["year"].getInt
doAssert shapeYear > 0

nbNote(&"""
- **The array has two beginnings, and we use both.** Fortran ({firstYear} to 1956) said where
  an array lives: a block of memory, a size declared once, a rule for finding `A(I,J)`. Iverson's
  notation (1962), which became APL (1967), said what an array means: a value that is added,
  summed and reshaped whole.
- **Most of our words are Iverson's.** *Rank*, *reduction*, *axis*, *shape*, and the rule
  that one number meets any array are all in his papers and manuals between 1962 and 1973. *Rank* he took
  from tensor analysis, and said so.
- **Fortran's words are about memory.** *Dimension*, storage by columns, and much later
  *stride*, which the Fortran 90 standard defines in 1991.
- **Fortran stopped at three subscripts, and not for the reason usually given.** John Backus
  wrote that the three index registers of the IBM 704 were "not a factor": the optimizer's
  cases grew too fast with each subscript.
- **The 1954 plan had a statement that turns the labels of an array without moving its
  numbers.** It was called Relabel and it was never built. Today we would call its result a
  view.
- **By 1967 both orders of storage had their names**: "columnwise" in the Fortran manual,
  "row major order" in the paper on APL\360.
- **Broadcasting came to Python from Livermore, in the autumn of 1995.** Paul Dubois wrote
  "Scalars broadcast" about his language Basis on 19 October, and three weeks later passed on
  David Munro's rule from Yorick: an axis of length one matches any length.
""", nkInfo, "What this post found")

nbText: """
This is a historical side quest. It reads the documents in which arrays first appear in
programming, in the order they were written, and looks for the words: who wrote *shape* first,
what *rank* meant, why Fortran counts from one. Everything quoted here was read in the
document it comes from; the last section says what was not found.

## Two beginnings

Each mark below is a document. The post walks down this line.
"""

nbSvg timeline(events), "The documents this post reads, in order. A square is Fortran's family, a diamond is APL's, an open square is another language. Under each name is what the document brought."

nbHowMade """
The documents are data: a year, a family, who, what and what it brought, in `timeline.json`. `timeline` gives each one a row and a mark. The rows are in order and not to scale.
""" & codeOf("timeline.nim", "loadEvents", "mark", "timeline") & """

**References**: each document is linked where the post reads it, and again in the sources at the end.
"""

nbText: &"""
## 1954 to 1956: Fortran gives the array a place

### A variable with subscripts

On 10 November 1954 a group at IBM led by John Backus wrote down what a "Mathematical
FORmula TRANslating System" for the IBM 704 would accept. The
[preliminary report]({src("fortran1954")}) has no statement that declares an array and does
not put the word in a heading. What it has is the *subscripted variable*: a variable
"followed by a left parenthesis followed by one, two, or three subscripts". The word *array*
appears in passing, where the report needs a name for the whole: "the rows or columns or
planes of a three dimensional array", "a 3 by 4 by 5 array".

Two years later the [Programmer's Reference Manual]({src("fortran1956")}) of 15 October
1956, signed by Backus and twelve others, says it in the words we still use:
"""

nbNote("""
"A variable can be made to represent any member of a 1, 2, or 3-dimensional array of
quantities by appending to it 1, 2, or 3 subscripts; the variable is then a subscripted
variable."

"For each variable that appears in subscripted form the size of the array (i.e. the maximum
values which its subscripts can attain) must be stated in a DIMENSION statement".

"The minimum value which a subscript may assume in the object program is +1."
""", nkReference, "The Fortran manual, 1956")

nbText: """
The manual's own example is this line, which sets aside ten, seventy-five and sixty
quantities:

```fortran
      DIMENSION A(10), B(5, 15), C(3, 4, 5)
```

That is all an array is in the first Fortran: a name, up to three sizes fixed when the
program is written, and subscripts that start at one. An array cannot be added to another, or
passed to a function as one value, or asked how big it is. Arithmetic is on elements, inside
`DO` loops.

### Where the numbers are

The manual then says where the elements are put, in a paragraph named *Arrangement of Arrays
in Storage*:
"""

nbNote("""
"A 2-dimensional array A will, in the object program, be stored sequentially in the order
A1,1, A2,1, ..., Am,1, A1,2, A2,2, ..., Am,2, ..., Am,n. Thus it is stored
"columnwise", with the first of its subscripts varying most rapidly, and the last varying
least rapidly. The same is true of 3-dimensional arrays. 1-dimensional arrays are of course
simply stored sequentially. All arrays are stored backwards in storage; i.e. the above
sequence is in the order of decreasing absolute location."

The manual writes the subscripts small and low, as mathematics does: A1,1 is `A(1,1)`.
""", nkReference, "The Fortran manual, 1956")

nbText: """
This paragraph is the origin of *column order*, which NumPy still calls Fortran order
(`order='F'`). The rule is small enough to write down. This toy follows the paragraph: `steps`
says how far the place moves when one subscript grows by one, and `place` adds them up.
""" & part("fortran1956.nim", "proc steps") & "\n" & part("fortran1956.nim", "proc place")

let dims = @[2, 3]
let inOrder = sequence(dims)

nbText: &"""
For `DIMENSION A(2, 3)`, two rows and three columns, the toy gives the order of storage:

{inOrder.mapIt(subscripts(it)).join(", ")}

The steps are {steps(dims).join(" and ")}: one place for the next row, {steps(dims)[1]} places for the
next column. For the manual's `C(3, 4, 5)` they are {steps(@[3, 4, 5]).join(", ")}. These numbers are what we
call **strides** today, though the word comes much later.

nimarray stores the other way, by rows, as C and NumPy do by default. So Fortran's order is
what nimarray reads when the array is turned on its side first. This runs when the page is
built, with the library as it is:
"""

nbCode:
  let a = reshape(arange(1, 7), @[2, 3])       # 1 2 3 / 4 5 6
  echo "by rows, as nimarray stores:    ", a.toInts
  echo "by columns, as Fortran stored:  ", permuteDims(a, @[1, 0]).toInts

doAssert permuteDims(a, @[1, 0]).toInts == inOrder.mapIt(a.toRows[it[0] - 1][it[1] - 1].int)

nbText: &"""
The toy is checked on the three targets, like every toy of a side quest:

| target | result |
| --- | --- |
{targetRows}

### Why three subscripts

A story often told is that Fortran had three subscripts because the IBM 704 had three index
registers. Backus, in [his own history](https://archive.org/details/history-of-fortran)
of 1978, says no. The part of the compiler written by Robert Nelson and Irving Ziller
did not compute the address of `A(I,J)` from scratch each time, with a multiplication. Inside
a `DO` loop it added "an appropriate constant to the address of the preceding reference", the
stride again, and to do that it had to study every way the subscripts could change:
"""

nbNote("""
"The number of such cases increased exponentially with the number of subscripts; this was a
prime factor in our decision to limit them to three; the fact that the 704 had only three
index registers was not a factor."
""", nkReference, "John Backus, The History of Fortran I, II, and III, 1978")

nbText: """
The limit was the price of a fast program. Backus also says that the idea of a subscript was
not theirs alone: Heinz Rutishauser's language of 1952 "had a for statement and
one-dimensional arrays", and the algebraic system of Laning and Zierler at MIT, which the
group saw in 1954, accepted a variable subscript.

### Relabel, the view that was not built

The report of 1954 has a statement that the manual of 1956 does not have. It is called
Relabel:
"""

nbNote("""
"Relabel formulas enable the programmer to cyclically relabel the elements of a vector, the
rows or columns of a matrix, the rows or columns or planes of a three dimensional array."

"Relabel a(3) has the following significance where a is a vector of 7 elements. A reference
to a(1) after the execution of this formula is equivalent to a reference to a(3) before the
execution of this formula."
""", nkReference, "Fortran, the preliminary report, 1954")

let turned = (1 .. 7).toSeq.mapIt(relabelled(7, 3, it))

nbText: &"""
Nothing moves in memory: the same seven numbers answer to new subscripts. The toy's
`relabelled` says which old element a new subscript means, and for the report's example it
gives {turned}, as the report lists them.

""" & part("fortran1956.nim", "proc relabelled") & """

The purpose was practical: to work on a matrix too big for memory a few rows at a time, with
the same formulas. Backus wrote in 1978 that Relabel was the one thing they dropped that might
have been a loss, "but this was one facility which we felt would have been really difficult to
implement". An array read through new labels, with its numbers left where they are, is what
nimarray and NumPy call a view. It took until the strides were kept beside the array, and
not inside the compiled loop, for that to be easy.

## 1960: Algol makes it a word

In Fortran `DIMENSION` is the word of the language and *array* a word of the manual. The
[report on Algol 60](https://www.masswerk.at/algol60/report.htm), written by thirteen people
from Europe and America, Backus among them, makes `array` a word of the language:

```text
array a, b, c [7:n, 2:m], s [-2:10]
real array q [-7:-1]
```

An array declaration, it says, declares identifiers "to represent multidimensional arrays of
subscripted variables and gives the dimensions of the arrays, the bound of the subscripts,
and the types of the variables". Three things are new against Fortran: a subscript starts
where the programmer says, here at 7 or at -7; the bounds may be computed when the program
runs (`n` and `m` above); and the number of subscripts has no limit in the report.

Nim's own `array` comes down this line, through Pascal. The Algol declaration of `q` is
legal Nim today:
"""

nbCode:
  var q: array[-7 .. -1, float]
  q[-7] = 1.5
  echo q.low, " to ", q.high, ": ", q.len, " numbers, the first is ", q[-7]

nbText: &"""
This is the array of [Why arrays?](../why-arrays/) that is not nimarray's: its size is part
of its type and it has no operations on the whole. Algol, like Fortran, gave the array a
place and left the arithmetic to loops.

## 1962 to 1967: Iverson gives the array a meaning

### A notation, before a language

Kenneth Iverson began his notation at Harvard in the late 1950s, as a way to write
algorithms down for people, before any machine ran it. His book [A Programming Language]({src("iverson1962")}) of 1962 has no
machine in its first chapter. It starts from the operations:
"""

nbNote("""
"Any operation defined on a single operand can be generalized to apply to each member of an
array of related operands. Similarly, any binary operation (defined on two operands) can be
generalized to apply to pairs of corresponding elements of two arrays."

"All elementary operations defined on individual variables are extended consistently to
vectors as component-by-component operations."

"An operation (such as summation) which is applied to all components of a vector to produce
a result of a simpler structure is called a reduction."
""", nkReference, "Kenneth Iverson, A Programming Language, 1962, sections 1.5 and 1.8")

nbText: """
Here are elementwise operations and *reduction*, under the names we still use: NumPy's
`add.reduce` is this word. Reduction is written with a slash, `+/x` for the sum of `x`, and it
is the sigma of mathematics made general: `×/x` is the product, and any operation with two
operands can stand before the slash.

The book works with vectors and matrices only, and says why, in a section named *Levels of
structure*:
"""

nbNote("""
"Although in certain fields, such as tensor analysis, it is convenient to define more general
arrays whose rank specifies the number of levels of structure (i.e., zero for a scalar, one
for a vector of scalars, two for a vector of vectors (matrix), three for a vector of matrices,
etc.), the notation will here be limited to the two levels provided by the matrix."
""", nkReference, "A Programming Language, 1962, section 1.20")

nbText: &"""
So **rank**, for the number of subscripts an array needs, enters programming here, borrowed
from tensor analysis, with the scalar already counted as rank zero. One trap for a reader of
today: in this book the *dimension* of a vector is its number of components, what we call its
length.

### APL\360: any rank

The notation became a language on a machine in 1965, when Larry Breed and Phil Abrams wrote
its first implementation at IBM, where Iverson and Adin Falkoff had worked on it since 1960.
The paper that describes it,
[The APL\360 Terminal System]({src("apl360")}) by Falkoff and Iverson (a research report of
October 1967), removes the limit to two levels:
"""

nbNote("""
"A vector has a "rank" of one, the term being used, as in tensor analysis, to mean the number
of indices required to identify a single element in an array. Hence, a scalar has rank zero
and a matrix has rank two."

"If one argument is a scalar the other may be any array, and the operation is defined as if
the scalar argument were a matching array comprised of identical elements. As a consequence
of this, many expressions composed with only a scalar in mind are nonetheless valid for
arrays of higher rank."

"The absence of an expression where one might appear in an index means the selection of all
components along the corresponding axis."
""", nkReference, "Falkoff and Iverson, The APL\\360 Terminal System, 1967")

nbText: """
Three things of today are in these lines. The second is the first case of what NumPy calls
broadcasting: one number stretched to match any array. The third is the empty place in an
index that takes a whole **axis**, which nimarray writes `_` and Python writes `:`; the same
paper mostly says *coordinate* for an axis, and uses both words.

The first is how an array describes itself. APL has one function for it, written `⍴`, which
the paper calls the *dimension function*: applied to an array it gives the vector of its
sizes, and applied twice it gives the rank. The paper shows it as a small table, *Dimensions
of Vectors and Ranks of Arrays*. Here is that table made again with nimarray, where `⍴` is
`shape` and `⍴⍴` is `ndim`:
"""

nbCode:
  let scalar = sum(arange(6))                    # one number: a reduction of a vector
  let vector = arange(6)
  let matrix = reshape(arange(6), @[2, 3])
  let block3 = reshape(arange(24), @[2, 3, 4])
  for (name, x) in [("scalar", scalar), ("vector", vector), ("matrix", matrix), ("3 levels", block3)]:
    echo name.alignLeft(9), " shape ", ($x.shape).alignLeft(12), " rank ", x.ndim

nbText: &"""
A scalar has an empty shape and rank zero, in 1967 and here. What we call the **shape** is
still the "dimension vector" in this paper, and in the
[APL\360 User's Manual]({src("apl360manual")}) of August 1968, which never says *shape* and
calls the number of indices "the dimensionality or rank of the array". Five years later the
word is there. The [APLSV User's Manual]({src("aplsv")}) of Falkoff and Iverson, of 1973,
writes that "the shape of the result is the same as the shape of the argument", and a manual
that Control Data printed the same year for its own APL defines it:
"""

nbNote("""
"The value of a particular dimension is the number of element positions within the array
along the corresponding coordinate axis, and is termed the LENGTH of the coordinate axis.
[...] The set of coordinate lengths is called the SHAPE of the array. For example, a 3 by 4
matrix is a rank 2 array. Its dimensions, or coordinate lengths, are 3 and 4, and its shape
is 3 4."
""", nkReference, "Control Data, APL Cyber Reference Manual, 1973")

nbText: &"""
Rank, axis, length and shape, in three sentences of 1973, mean what they mean in NumPy.
Iverson's [Operators and Functions]({src("opfns")}) of 1978 then
gives a rank to functions too: a function that works on matrices, applied to an array of
rank five, is applied to each matrix in it. NumPy's rule for which axes a function works on
is a descendant of that idea.

The paper of 1967 also names the order of the elements. Where Fortran stored "columnwise",
APL takes the elements of an array "in the sequence of "row major order"", which is
nimarray's order.

Looking back in 1978, in [The Evolution of APL](https://www.jsoftware.com/papers/APLEvol.htm),
Falkoff and Iverson named what Fortran had left out: "in FORTRAN and related languages the
size of an array is not a language concept". In APL an array carries its shape with it, and
that is the difference between the two beginnings in one sentence.

## The same sum, four times

A table of readings: two days, three times of day. The sum of each column, as each language
on the line would write it. Only the last one runs on this page; the others are written from
their manuals.

Fortran, 1956. The array is a place; the sum is two loops over its elements.

```fortran
      DIMENSION T(2,3), S(3)
      DO 20 J = 1, 3
      S(J) = 0.0
      DO 10 I = 1, 2
   10 S(J) = S(J) + T(I,J)
   20 CONTINUE
```

APL\360, 1967. The array is a value; the reduction takes the coordinate to work along in
brackets.

```text
      S ← +/[1] T
```

Fortran 90, 1991. Thirty-five years later Fortran has the whole array too.

```fortran
      S = SUM(T, DIM=1)
```

nimarray, today, with the names of the Array API standard.
"""

nbCode:
  let t = asarray(@[@[21.5, 20.0, 18.5],
                    @[23.0, 22.5, 19.0]])
  echo sum(t, axis = 0)

nbText: &"""
The [Fortran 90 standard]({src("fortran90")}) is where the two lines meet. It keeps the place
(storage by columns, declared sizes) and takes the meaning, in definitions that read like a
glossary of today:
"""

nbNote("""
"The rank of the array is the number of dimensions, and its size is the total number of
elements".

"The shape of an array is determined by its rank and its extent in each dimension, and may
be represented as a rank-one array whose elements are the extents."

"Two arrays are conformable if they have the same shape. A scalar is conformable with any
array."

"The third expression in the subscript triplet is the increment between the subscript values
and is called the stride."
""", nkReference, "ISO/IEC 1539:1991, Fortran 90")

nbText: """
It also raises the limit of 1956 from three dimensions to seven. Its *subscript triplet*,
`A(1:9:2)`, is the slice with a step that Python writes `a[0:9:2]`.

## The words, and when each appears

One row for each word: the oldest document, among those read for this post, where the word
has today's meaning, and what the same thing was called before. A date is a first sighting in
these sources. It does not prove that nobody wrote the word earlier.
"""

block:
  type Row = object
    word, found: string
  var rows: seq[Row]
  for w in wordsFile["words"]:
    let before = w["before"].getStr
    rows.add Row(word: "**" & w["word"].getStr & "**<br>" & $w["year"].getInt & "<br>" & w["today"].getStr,
                 found: "\"" & w["quote"].getStr & "\"<br>[" & w["where"].getStr & "](" & src(w["source"].getStr) & ")" &
                        (if before.len > 0: "<br>*Before, or elsewhere:* " & before else: ""))
  let t = tabella(rows):
    colsLabel:
      word: "word, year, and what it is today"
      found: "first found in these words"
    fmtMarkdown "word"
    fmtMarkdown "found"
    colsWidth:
      word: "34%"
    optCssTheme()
  nbTable t

nbText: &"""
## From there to Python

The line from these documents to NumPy is short, and its people said where they came from.

**MATLAB** stands on Fortran. Cleve Moler
[wrote]({src("moler")}) that in the late 1970s he "used Fortran and portions of LINPACK and
EISPACK to develop the first version of MATLAB. The only data type was "matrix."" The matrix
libraries it was built on were Fortran, and so stored by columns.

**Python's first array** was presented by Jim Hugunin in November 1995, in
[The Python Matrix Object]({src("hugunin1995")}), on top of an object by Jim Fulton and the
ideas of a mailing list he thanks by name. He lists the languages he had used: Matlab, S-PLUS,
IDL, Octave, RLaB, Yorick, Basis, Gnudl. He leaves the matrix behind ("Many existing
numerical languages only support two-dimensional arrays. This sort of arbitrary restriction
is ridiculous in the current era of modern programming languages and practice"), and his
vocabulary is Iverson's:
"""

nbNote("""
"These functions can be called with matrix or scalar arguments to return the normal result.
In addition, these functions can be subscripted to indicate that they should be applied at a
specific rank, and they can be modified to indicate that instead of a direct product, they
should be applied as a generalized outer, or inner product, or as a reduction or
accumulation."
""", nkReference, "Jim Hugunin, The Python Matrix Object, 1995")

nbText: &"""
Rank, outer and inner product, reduction: four words of APL in one sentence, in the paper
that became Numeric and then NumPy. The [manual of Numeric]({src("numericmanual")}), by David
Ascher, Paul Dubois, Konrad Hinsen, Hugunin and Travis Oliphant, names the family: "The
languages which were used to guide the development of NumPy include the infamous APL family
of languages, Basis, MATLAB, FORTRAN, S and S+, and others." The paper on NumPy of 2020 says
the same from further away: the design "was informed by other powerful interactive
programming languages for scientific computing such as Basis, Yorick, R, and APL, as well as
commercial languages and environments like IDL and MATLAB".

**Broadcasting** is a word Iverson does not have. APL's rule of 1967 stretches a scalar,
without a name for it. John Rice has the name in a [survey of January
1980](https://archive.org/details/DTIC_ADA083815), where constants "should be 'broadcast'", and
Fortran 90 uses it in its notes, again for a scalar. How the name came to Python, with the rule
we use today, can be followed week by week in the [archive of Python's matrix
list]({src("matrixsig1995oct")}), where the first array for Python was designed in the autumn of 1995. Both came from two
languages made at Lawrence Livermore National Laboratory: Basis, of Paul Dubois, and Yorick,
of David Munro.

On 19 October 1995 Dubois introduced himself to the list with the array rules of Basis, "an
array Fortran" that he had run for ten years, and used the word as one that needs no
explaining:
"""

nbNote("""
"They consist of a single block of storage with auxillary "shape" information. They can be
up to seven dimensional (the Fortran limit) [...] Scalars broadcast but we have an explicit
function for "dup'ing" something to make it match something higher dimensional, rather than
do this automagically".
""", nkReference, "Paul Dubois to the matrix list, 19 October 1995")

nbText: &"""
That is APL's rule of 1967 with a name, and Fortran's limit of seven beside it. On
[10 November]({src("matrixsig1995nov")}), after a tutorial on the new matrix object for
twenty people at Livermore, Dubois forwarded a suggestion from Munro, the author of Yorick:
"""

nbNote("""
"In order for this to work, you need to broaden the definition of when two arrays are
conformable; instead of requiring an exact match for the shape of the largest common cells
of the two operands, you need to treat 1-length dimensions as "wildcards" matching any
length. [...] Ordinary scalar broadcasting is just a specific case of this general
conformability rule."
""", nkReference, "David Munro, forwarded by Paul Dubois, 10 November 1995")

nbText: &"""
The same day Chris Chase answered that he had already tried it on Konrad Hinsen's prototype
of the array, and gave the rule its name on the list: "Yorick calls this broadcasting
because the lower ranked cell is "broadcasted" or replicated along the missing higher
dimensions. Yorick extends this one step further. Yorick will broadcast along any size 1
dimension". Three days later Hugunin dated the paper quoted above, with "Experimenting with
Yorick style indexing" in its list of work under way, and Dubois, Chase and Hinsen among the
people it thanks. [Yorick's manual]({src("yorick")}) still says it in the same words:
"""

nbNote("""
"The shapes of a and b are conformable as long as the dimensions which they have in common
all have the same lengths; the shorter operand simply repeats its values for every index of a
dimension it doesn't have. This repitition is called "broadcasting"."

"Yorick will broadcast any unit-length dimension in addition to a missing final dimension."
""", nkReference, "Yorick's manual, section 2.6, Broadcasting and conformability")

nbText: """
*Conformable* is Fortran 90's word, the wildcard of length one is NumPy's rule to this day,
and a scalar is its simplest case, as Munro wrote. The manual of Numeric kept both debts in
view: it teaches the word with a number added to an array ("This is called broadcasting"),
and says of its `NewAxis` that it was "originally developed in the Yorick language". The rule of the unit length runs in nimarray as it is:
"""

nbCode:
  let column = asarray(@[@[10.0], @[20.0]])      # shape 2, 1
  let row = asarray(@[1.0, 2.0, 3.0])            # shape 3
  echo column.shape, " + ", row.shape, " -> ", (column + row).shape
  echo column + row

nbMermaid """flowchart TD
  F[Fortran, 1956] --> M[MATLAB]
  M --> N[Python's array, 1995]
  I[APL, 1962 to 1967] --> N
  Y[Basis and Yorick] --> N
  N --> NP[NumPy, 2005]
  NP --> S[Array API standard]
  S --> NA[nimarray]
""", "Who the first Python array listened to, by its author's own list and words and by the list where it was designed: MATLAB, Basis and Yorick are on his list, APL is in his vocabulary, and broadcasting came from Basis and Yorick. Fortran 90 is not drawn: it shares its words with APL, and no document read for this post says who took them from whom."

nbText: """
## What was checked, and what was not

"""

nbNote("""
- Every quotation was read in the document it is from, and each document is linked in the
  sources. The Fortran documents are scans read through their text layer, so a quotation was
  compared with the page where the layer was unclear (the subscripts in the storage rule).
- The toy follows the storage rule and Relabel on Nim, on JavaScript and on Nimony, and the
  page asserts that Fortran's order of a 2 by 3 array is nimarray's order of its transpose.
- The Fortran and APL fragments in *The same sum, four times* were written from the manuals
  and were not run: there is no Fortran of 1956 and no APL\360 on this machine.
""", nkDone, "Checked")

nbNote(&"""
- **Who said *broadcast* first at Livermore.** In October 1995 Dubois uses the word for
  Basis as one already in use, and Chase says that Yorick calls it so. The manuals of Basis
  and of Yorick of those years were not read, so which of the two had it first, and whether
  either took it from somewhere else, is open.
- **Whether Fortran 90's committee took *rank* and *shape* from APL.** The words are the same
  and APL had them first. The minutes show that the committee looked at APL, and do not say that the
  words came from it: [Fortran 90, the array language in plain
  sight](../fortran-90-in-plain-sight/) read them.
- **Before 1954.** Rutishauser's arrays of 1952 and Laning and Zierler's subscripts are here
  only as Backus reports them. Konrad Zuse's Plankalkül, which is older, was not read.
- **Who wrote *shape* first.** It is absent from the APL\360 manual of August 1968 and at
  home in two manuals of {shapeYear}, one from IBM and one from Control Data. What was
  written in the five years between was not read.
""", nkQuestion, "Not checked")

nbText: """
## What this taught nimarray

1. **Our words come from two families, and a reader may know only one.** `shape`, `ndim`
   (rank), `axis` and reductions are APL's; column order, `strides` and *conformable* are
   Fortran's. The user guide should have a short glossary that gives each word its older
   names: someone who comes from Fortran looks for *rank* and *extent*, someone from MATLAB
   for *size*. Filed in the roadmap step `user-guide`.
2. **Storage by columns is seventy years old and will not go away.** Every Fortran library
   that nimarray may borrow for linear algebra expects it. With strides this costs nothing:
   the page shows that Fortran's order of an array is nimarray's order of its transpose, so a
   matrix can be handed to a Fortran routine as the transpose of a view, without a copy. Filed
   as an open question of the phase on linear algebra.
3. **A limit chosen for speed ages badly; a rule chosen for meaning does not.** Three
   subscripts became seven and then more, while "a scalar has rank zero" has not moved since
   1962. nimarray's interface is the meaning; its limits belong to backends. Nothing to
   change: decisions 0015 and 0018 already keep the two apart.
4. **Relabel is a reminder that views were wanted from the first year.** They became easy
   when the strides moved from the compiled loop to a record kept with the array. That record
   has a history of its own, and the step `c-abi` has to design one. Proposed as a side quest
   below.

### Side quests this one proposes

- **The record beside the array.** From the dope vectors of the Algol compilers to Fortran's
  descriptor, NumPy's array struct and DLPack: who decided what is written down next to the
  numbers. Its answer serves the step `c-abi`.
- **Iverson's examples, run again.** The paper of 1967 and the Turing lecture are full of
  one-line programs. Write them with nimarray's operators and see which ones are awkward.
- **Fortran 90, the array language in plain sight.** What its array features are, where the
  committee found them, and which ones the Array API standard still lacks.

## Sources

- IBM, Programming Research Group,
  [Preliminary Report: Specifications for the IBM Mathematical FORmula TRANslating System, FORTRAN](https://archive.computerhistory.org/resources/text/Fortran/102679231.05.01.acc.pdf),
  10 November 1954. Scan at the Computer History Museum.
- J. W. Backus and others,
  [The FORTRAN Automatic Coding System for the IBM 704: Programmer's Reference Manual](https://archive.computerhistory.org/resources/text/Fortran/102649787.05.01.acc.pdf),
  IBM, 15 October 1956. Scan at the Computer History Museum.
- John Backus, [The History of Fortran I, II, and III](https://archive.org/details/history-of-fortran),
  1978, as reprinted. Scan at the Internet Archive.
- J. W. Backus and twelve others, edited by Peter Naur,
  [Revised Report on the Algorithmic Language Algol 60](https://www.masswerk.at/algol60/report.htm).
- Kenneth E. Iverson, [A Programming Language](https://www.jsoftware.com/papers/APL.htm), Wiley, 1962.
- A. D. Falkoff and K. E. Iverson,
  [The APL\360 Terminal System](https://www.jsoftware.com/papers/APL360TerminalSystem.htm),
  IBM Research Report RC-1922, 16 October 1967.
- Adin Falkoff, [a talk on the history of APL\360](https://www.jsoftware.com/papers/apl360history.htm),
  1969, for the dates of the first implementations and their people.
- A. D. Falkoff and K. E. Iverson, [The Evolution of APL](https://www.jsoftware.com/papers/APLEvol.htm), 1978.
- A. D. Falkoff and K. E. Iverson,
  [APL\360 User's Manual](https://softwarepreservation.computerhistory.org/apl/book/196808_APL360%20Users%20Manual.pdf),
  IBM, August 1968, and [APLSV User's Manual](https://softwarepreservation.computerhistory.org/apl/manual/APLSVUsersManual.pdf),
  IBM, 1973. Scans at the Computer History Museum's software preservation group.
- Control Data Corporation,
  [APL Cyber Reference Manual](https://softwarepreservation.computerhistory.org/apl/book/197307_APL%20Cyber%20Reference%20Manual_19980400B.pdf),
  revision B, July 1973.
- Kenneth E. Iverson, [Operators and Functions](https://www.jsoftware.com/papers/opfns.htm),
  IBM Research Report RC 7091, 26 April 1978.
- Kenneth E. Iverson, [Notation as a Tool of Thought](https://www.jsoftware.com/papers/tot.htm),
  the Turing lecture of 1979.
- ISO/IEC 1539:1991, [Fortran 90](https://wg5-fortran.org/N001-N1100/N692.pdf), the final
  draft kept by the Fortran committee, WG5.
- Cleve Moler, [The Origins of MATLAB](https://www.mathworks.com/company/technical-articles/the-origins-of-matlab.html), 2004.
- Jim Hugunin,
  [The Python Matrix Object: Extending Python for Numerical Computation](https://github.com/python/historic-python-materials/blob/master/conferences/1995-12/papers/hugunin.html),
  Python Workshop, December 1995.
- The archive of Python's matrix list, [October 1995](https://mail.python.org/pipermail/matrix-sig/1995-October.txt)
  and [November 1995](https://mail.python.org/pipermail/matrix-sig/1995-November.txt): Paul
  Dubois, "a few thoughts", 19 October; David Munro's suggestion, forwarded by Dubois, and
  Chris Chase, "Yorick, Python and Array.py", both 10 November.
- David H. Munro, [Yorick's manual, 2.6 Broadcasting and conformability](https://yorick.sourceforge.net/manual/yorick_50.php).
- David Ascher, Paul F. Dubois, Konrad Hinsen, Jim Hugunin and Travis Oliphant,
  [Numerical Python](https://sethna.lassp.cornell.edu/DM/Documentation/numpy.pdf), the manual
  of Numeric, Lawrence Livermore National Laboratory, 1999 and later.
- Charles R. Harris and others, [Array programming with NumPy](https://arxiv.org/abs/2006.10256), Nature, 2020.
"""

nbSave
