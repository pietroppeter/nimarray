## devlog: 24 Dec 2026 O side.5 | How NumPy started | Python had one array, then two that could not work together, then one again, because one person spent a year and a half joining them. The story from the words of the people in it, the arrays that came after, and what it teaches an array library that starts today.
## kind: side
import std/[strutils, strformat, json, os]
import nimib
import ../blocks
import data/how_numpy_started/draw

nbInit
nb.usePost()

# ------------------------------------------------------------------------------------- the data
# Every date and number of the text is read from the post's data folder: timeline.json (dated
# events, each with its source), commits.json (written by commits.py from NumPy's repository),
# libraries.json (the arrays that came after) and first_uploads.json (written by
# first_uploads.py from PyPI).
let dataDir = docsDir / "devlog" / "data" / "how_numpy_started"
let timeline = parseFile(dataDir / "timeline.json")
let commits = parseFile(dataDir / "commits.json")
let libraries = parseFile(dataDir / "libraries.json")["libraries"]
let uploads = parseFile(dataDir / "first_uploads.json")["packages"]

func human(date: string): string =
  ## "2005-02-03" as "3 February 2005", "2000-01" as "January 2000", "1994" as it is.
  const months = ["January", "February", "March", "April", "May", "June", "July", "August",
                  "September", "October", "November", "December"]
  let p = date.split('-')
  case p.len
  of 1: p[0]
  of 2: months[parseInt(p[1]) - 1] & " " & p[0]
  else: $parseInt(p[2]) & " " & months[parseInt(p[1]) - 1] & " " & p[0]

func year(date: string): int = parseInt(date[0 .. 3])

proc event(starts: string): JsonNode =
  ## The event of the timeline whose short text starts so.
  for e in timeline["events"]:
    if e["short"].getStr.startsWith(starts): return e
  for e in timeline["after"]:
    if e["what"].getStr.startsWith(starts): return e
  raiseAssert "timeline.json has no event that starts with " & starts

proc on(starts: string): string = event(starts)["date"].getStr.human
proc src(starts: string): string = event(starts)["source"].getStr

proc upload(package: string): string =
  for p in uploads:
    if p["package"].getStr == package: return p["first_upload"].getStr.human
  raiseAssert "first_uploads.json has no " & package

# the drawing of the three libraries
var events: seq[Event]
for e in timeline["events"]:
  events.add Event(label: e["label"].getStr, lane: parseEnum[Lane](e["lane"].getStr), short: e["short"].getStr)

# the months from the first commit of the new array to the end of 2006, and their sums up to 1.0
var months: seq[Month]
var allToOne, hisToOne, monthsToOne: int
for m in commits["months"]:
  let month = m["month"].getStr
  if month < "2005-09": continue
  months.add Month(month: month, all: m["all"].getInt, oliphant: m["oliphant"].getInt)
  if month <= "2006-10":
    allToOne += m["all"].getInt
    hisToOne += m["oliphant"].getInt
    inc monthsToOne
let share = (hisToOne * 100 + allToOne div 2) div allToOne
let his2006 = commits["oliphant_per_year"]["2006"].getInt
let his2010 = commits["oliphant_per_year"]["2010"].getInt

let proposalYear = event("Jim Hugunin's proposal")["date"].getStr.year
let atYear = event("PEP 465")["date"].getStr.year
let splitYears = event("NumPy 1.0")["date"].getStr.year - event("numarray is begun")["date"].getStr.year

nbText: &"""
Pietro asked for this side quest on the first day: how NumPy started, as Travis Oliphant
has told it, and a short history of the other Python arrays. It is the Python half of the
history; [the first arrays](../../roadmap/), Fortran and APL, are another quest's.

Nearly everything below is in the words of the people who were there: a mailing list post
of {proposalYear}, the manuals of two libraries nobody installs any more, the first chapter of
Oliphant's own book, his messages of 2005 and his letter of 2012.

## The findings, first

- **Python's array was designed in public, in {proposalYear}**, by Jim Hugunin, a graduate
  student, on a mailing list made for it. Views, elementwise operators, any number of
  dimensions, a list of number types and functions that work on whole arrays are all in his
  first proposal. That library was Numeric.
- **The second array, numarray, was written for a good reason.** The people who process the
  Hubble telescope's images needed things Numeric could not do, and Numeric's own maintainers
  agreed its code could not take them. Nobody meant to split anything.
- **The two could not be used together, for {splitYears} years.** numarray was fast on large arrays
  and slow on small ones; Numeric the reverse. SciPy was built on Numeric's C interface, which
  numarray never recreated. Tools written for one did not work with the other.
- **One person joined them.** In early 2005 Travis Oliphant, a young professor on the tenure
  track, started
  to put numarray's features into Numeric's code. Of the {allToOne} commits in NumPy's
  repository from the first of that work to version 1.0, {hisToOne} are his: {share} in a hundred.
  He has written what it cost him.
- **He has also written what he would do differently**, six points, in 2012. Three of them
  are about choices nimarray has made or is about to make.
- **The arrays that came after did not replace NumPy. They copied its interface** and put
  something else behind it: a GPU, a graph, a recording, many chunks. That is why a standard
  became possible in 2020, and why nimarray follows one.

## One array: Numeric

Python in the early 1990s had lists, and nothing for a million numbers. In 1994 Jim Fulton
released a matrix object for it. On {on("Jim Hugunin's proposal")} Jim Hugunin, a graduate
student at MIT, posted [The Matrix Object Proposal (very long)]({src("Jim Hugunin's proposal")})
to the Python list, and a new list, the Matrix-SIG, was made to discuss it. He gave his
reason in the second sentence:

> My own desire is to have as large a library of matrix based functions available as
> possible (linear algebra, eigenfunctions, signal processing, statistics, etc.). In order to
> ensure that all of these libraries interoperate, there needs to be agreement on a basic
> matrix object that can be used to represent arrays of numbers.

An array, then, was wanted as a common currency: one object that every numerical library
could take and give back. The post [Why arrays?](../why-arrays/) reached the same reason from
the other end.

Three months later he wrote [a paper]({src("Numeric, second alpha")}) for the December
{proposalYear} Python Workshop. It answers a question that is still asked of every new array
library, this one included. Why not use a language made for numbers, such as Matlab?

> I've used almost all of the available numerical languages at one time or another over the
> past 8 years. One thing I've noticed is that over time, the designers of these languages
> are steadily adding more of the features that one would expect to find in a
> general-purpose programming language. [...] it makes much more sense to attack the problem
> from the other direction and add the features of a powerful numerical programming language
> to Python.

What is striking, reading the proposal and the paper today, is how much of NumPy is already
there:

| In {proposalYear}, in Hugunin's words | Today |
|---|---|
| "All returned matrices are returned by reference rather than by value" | a slice is a view |
| "arrays of arbitrary dimensions": "Many existing numerical languages only support two-dimensional arrays. This sort of arbitrary restriction is ridiculous" | `ndim` |
| "chars, bytes, shorts, ints, longs, floats, doubles, complex floats, complex doubles" | dtypes |
| "Every arithmetic operator is implemented as a special ofunc object", which can also be applied "as a reduction or accumulation" | universal functions, `reduce`, `accumulate` |
| "If a matrix of fewer dimensions than that required is provided, then the matrix can be converted to more dimensions by making copies of itself" | broadcasting |
| "The jury is still out as to how best to implement matrix multiplication": a method, or the operator `%` | `@`, since Python 3.5 |

The last row took {atYear - proposalYear} years. Python got an operator for the matrix product
with [PEP 465]({src("PEP 465")}), written by Nathaniel Smith in {atYear}.

Hugunin thanked the list: Konrad Hinsen, Paul Dubois, Chris Chase, Thomas Schwaller,
Tser-Yuan Ya, David Ascher, Dong Gweon Oh and Guido van Rossum, and Jim Fulton for the first
structure. "I still would have made this object without any of them, but it wouldn't be
nearly so well designed." Two changes to Python itself came out of it, made by Konrad
Hinsen: `a**b` for a power, and `a[2, 3, 4]` for an index with commas.

Then Hugunin left, to write Jython and later IronPython. Paul Dubois, at the Lawrence
Livermore National Laboratory, became the maintainer, took the code to SourceForge, and his
laboratory paid for the writing of the manual. The roster has him as head of the developers
from {on("Paul Dubois leads Numeric")}. The file `DEVELOPERS` of the last Numeric release
keeps the roster, and the tone of that group:

> The set of developers for Numerical Python is called the Nummies. The chairperson of this
> group is called the NummieHead. [...] When first met at a International Python Conference,
> the NummieHead should be greeted with a salute using more than one finger and the cry,
> "Ni-Ni-Numpy"; the reply is "Num-Num-Ni".

The library was called Numeric, Numerical Python, Numerical and NumPy, all at once. That
will matter later.

## A second array: numarray

In 1998 the Space Telescope Science Institute, which runs the science of the Hubble
telescope, started to use Python. Its images are large. In 2000 it began a new array, numarray, "written almost entirely by Jay Todd
Miller, starting from a prototype developed by Perry Greenfield", as
[NumPy's own paper of 2020](https://arxiv.org/abs/2006.10256) puts it, with Richard White, J. C.
Hsu, Jochen Küpper and Phil Hodge.

The announcement kept in its last release says why, and it is a list of things an
array should do that Numeric did not:

1. "Avoiding promotion of array types in expressions involving Python scalars (e.g.,
   2.*<Float32 array> should not result in a Float64 array)."
2. "Ability to use memory mapped files."
3. "Ability to access data in fields of arrays of records as numeric arrays without copying
   the data to a new array."
4. "Ability to reference byteswapped data or non-aligned data (as might be found in record
   arrays) without producing new temporary arrays."
5. Reusing temporary arrays in expressions, and more convenient index arrays, the manual adds.

Why a new library, and not a change to Numeric? Perry Greenfield's design overview, sent to
the Numeric developers on {on("numarray's design overview")}, says it was not only their view:

> There was a general consensus amongst the recent Numeric maintainers that it should be
> rewritten if any significant changes are to be made. Furthermore, Guido has essentially
> mandated that it be rewritten if it is to be included into the core Python distribution.

The same overview is honest about the price. numarray was written mostly in Python, with C
only at the bottom, and so:

> performance for smaller arrays will be significantly slower than the current Numeric
> (though performance for large arrays should be competitive [...])

The two groups were not rivals. Todd Miller, the lead developer of numarray, was also the
second head of the Numeric developers, from {on("Todd Miller leads both")}. The
numarray manual is Numeric's manual, updated, with Numeric's authors on its cover.

## Two arrays that could not be used together

Travis Oliphant found Python and Numeric in 1998, as a graduate student in biomedical
imaging at the Mayo Clinic. He wrapped the C and Fortran he needed, one library after the
other, and in 2001 those modules, Eric Jones's and Pearu Peterson's became SciPy. SciPy
stood on Numeric, and on Numeric's interface for C code.

That is where the two arrays came apart. In the first chapter of his book,
[Guide to NumPy]({src("Jim Fulton's matrix object")}), Oliphant tells it so:

> Numarray used a very different implementation scheme as a mix of Python classes and C code
> (which led to slow downs in certain common uses). While improving some capabilities, it was
> slow to pick up on the more advanced features of Numeric's universal functions (ufuncs)
> --- never re-creating the C-API that SciPy depended on. This made it difficult for SciPy to
> convert to numarray.
>
> Many newcomers to scientific computing with Python were told that numarray was the future
> and started developing for it. Very useful tools were developed that could not be used with
> Numeric (because of numarray's change in C-API), and therefore could not be used easily in
> SciPy. This state of affairs was very discouraging for me personally as it left the
> community fragmented.

And then, a paragraph that every history of a split should have:

> It should be recognized that the split was not intentional, but simply an outgrowth of the
> different and exacting demands of scientific computing users. My describing these events
> should not be construed as assigning blame to anyone.
"""

nbSvg splitDrawing(events), """
Numeric, numarray and NumPy, one row for each event. The rows are in order and not to scale:
the date is written at the left of each. A square is on the line of the library the event
belongs to. Where NumPy starts, its line is joined to both of the others, because it took
Numeric's code and numarray's features.
"""

nbHowMade """
The events are data: a date, a library, a few words and the page each was read in, in `timeline.json`. The drawing gives each event a row and each library a line, from its first event to its last. Where NumPy has its first event, two curves join it to the others.
""" & codeOf("draw.nim", "splitDrawing") & """

**References**: every event's source is in the list below. The rows are in order and not to scale.
"""

var eventList = ""
for e in timeline["events"]:
  eventList.add &"""- **{e["date"].getStr.human}.** {e["what"].getStr}. Read in [{e["read_in"].getStr}]({e["source"].getStr}).""" & "\n"

nbFold "Every event of the drawing, and where it was read":
  nbText eventList

nbText: &"""
## One person, a year and a half

In early 2005 Oliphant was on the tenure track at Brigham Young University, in electrical
engineering. He looked at numarray first:

> I first looked at numarray to see what could be done to add the missing features to make
> SciPy work with it as a core array object. After a couple of days of studying numarray, I
> was not enthusiastic about this approach. My familiarity with the Numeric code base no
> doubt biased my opinion, but it seemed to me that the features of Numarray could be added
> back to Numeric with a few fundamental changes to the core object.

On {on("Numeric3 is announced")} he [told the mailing list]({src("Numeric3 is announced")}) that
something called Numeric3 compiled, and stated its goal in one sentence:

> Numeric 30.0 will have all the important new features of numarray as well as maintain or
> improve on the speed of Numeric for all array types.

Four days later Chris Barker asked the obvious question: why bring numarray into Numeric,
and not the other way around? [The answer](https://mail.python.org/pipermail/numpy-discussion/2005-February/004032.html)
has five points. numarray had thrown away Numeric's ufunc and still had no interface in C
to make one. Its array object in C was too big, which would cost on small arrays. Too much
of it was still in Python. Its C interface was too large. And it was built on fixed widths
(`Int16`, `Float32`), where some users need the type their C compiler has. It ends:

> I'm not looking to debate these issues, because I agree that other opinions may be valid, I
> could be wrong, and the debate will just distract me. But, fundamentally, my decision was
> based on a gut-feel influenced no doubt by my familiarity and appreciation of the Numeric
> code base. If I'm wrong it will be apparent in a couple of months.

He was not wrong. The work was first in Numeric's own repository on SourceForge. From
September 2005 it is in the history that NumPy's repository on GitHub still holds, under the
name *scipy core*, so from there it can be counted.
"""

nbSvg monthsDrawing(months, mark = "2006-10", markText = "1.0"), &"""
Commits in NumPy's repository, month by month, from September 2005 to December 2006: the
whole bar is everyone's, the coloured part Travis Oliphant's. The bar marked 1.0 is the
month of version 1.0. Up to it, {hisToOne} of {allToOne} commits are his. Counted by `commits.py`, without merge
commits; the months before September 2005 were in another repository and are not here.
"""

nbHowMade """
**1. Counting.** `commits.py` asks git for the author and the month of every commit in a copy of NumPy's repository, leaves the merges out (`--no-merges`), and writes a count for each month, all of them and Travis Oliphant's, in `commits.json`.

**2. Drawing.** A bar for each month, as high as its commits, with his part at the bottom in colour:
""" & codeOf("draw.nim", "monthsDrawing") & """

**References**: the commits are those of [NumPy's repository](https://github.com/numpy/numpy).
"""

nbText: &"""
A commit is a poor measure of work, and the others in that history did a great deal: Pearu
Peterson, David Cooke, Stefan van der Walt, Robert Kern, Ed Schofield, Charles Harris and
more. But the
shape is plain. In 2006 alone his name is on {his2006} commits. By 2010 it is on {his2010}.

The name changed on the way. Robert Kern [explained it](https://mail.python.org/pipermail/scipy-user/2006-May/007846.html)
to a confused user in May 2006: people thought that Numeric had been swallowed by SciPy and
that they would need all of SciPy to get an array.

> We had a long discussion about what to name the package, and the winner was numerix!
> Unfortunately, that name is trademarked by a company that does DSP. [...] We picked numpy.
>
> Moral: Don't let your software project acquire nicknames!

So in the first days of January 2006 the commits read "SciPy core -> NumPy", and the old
nickname of Numeric became the name of its successor. The last Numeric came out in
{on("Numeric 24.2, the last").split(' ', 1)[1]}, the last numarray in {on("numarray 1.5.2, the last").split(' ', 1)[1]}, and
NumPy 1.0 on {on("NumPy 1.0")}. Oliphant's book describes "the result of that
year-and-a-half-long effort".

He has said, in
[a post of 2012](https://technicaldiscovery.blogspot.com/2012/01/transition-to-continuum.html),
what the time cost: his wife "watched me sacrifice my tenure-track position by writing NumPy
instead of more papers". NumPy's paper of 2020, of which he is an author, gives the other
side of the ledger, and gives numarray its due:

> The Numeric/Numarray split divided the community, yet ultimately pushed progress much
> further and faster than would otherwise have been possible.

What NumPy kept from each is easy to list from the sources above. From Numeric: the code,
the speed on small arrays, the ufunc and the C interface that SciPy needed. From numarray:
memory-mapped files, record arrays, data that is byte-swapped or not aligned, index arrays,
types as objects in place of letters, and its first wish, that a plain Python number beside
an array does not change the array's type. The Guide says it of NumPy: "a scalar cannot
upcast an array unless the scalar is of a fundamentally different kind of data".

## What he would do differently

On {on("Oliphant steps down")} Oliphant [wrote to the NumPy list]({src("Oliphant steps down")})
that he was stepping down as its "head steward", "a term I prefer to BDF12 or anything
else", and leaving the project to its community. In the same letter he answered a question
Greg Wilson had asked him: what would you tell yourself five years ago? Six points. The
right column is where nimarray stands on each today.

| What he wrote in 2012 | In nimarray today |
|---|---|
| "Do not promise to not break the ABI of NumPy". It was designed to take new data types, "but not without breaking the ABI". | There is no C interface yet: the step `c-abi` is planned. It now has to say what it promises. |
| "Don't create array-scalars. Instead, make the data-type object a meta-type object whose instances are the items returned from NumPy arrays." | One element is a `Scalar`: one type, with its dtype as a value, not one type for each dtype ([decision 0022](../../decisions/)). |
| "Special-case small arrays to avoid the memory indirection" | An array is four allocations today. The step `faster-loops` has "cheap small arrays" on its list. |
| "Define missing-value data-types and labels on the dimensions and arrays" | No missing values, and labels are kept out of the array on purpose ([decision 0024](../../decisions/)). |
| "Define a standard 'dictionary of NumPy arrays' interface", a structure of arrays | Not in the library: that is a data frame, [nanuq](https://github.com/pietroppeter/nanuq)'s job. |
| "Start work on SQL interface to NumPy arrays *now*" | Not planned. |

To someone starting in 2012 he added one more, the one closest to this project: "Most of
NumPy should be written in Python with Numba used as the compiler". That is, write the array
in the language its users write, and let a compiler make it fast. nimarray is written in
Nim, and each function of the standard is written once, from a few requests to a backend.

## The arrays that came after

For about ten years NumPy was the only widely used array in Python. Then graphics cards
and deep learning arrived, and data larger than memory. Each of the libraries below was made
for something NumPy cannot do, and each one says in its own paper how it relates to NumPy.
"""

var libraryList = ""
for l in libraries:
  libraryList.add &"""- **{l["name"].getStr}, {l["year"].getStr}** ({l["who"].getStr}). {l["different"].getStr} On NumPy: {l["numpy"].getStr}. [{l["read_in"].getStr}]({l["source"].getStr})""" & "\n"
nbText libraryList

nbMermaid """
flowchart TD
  NU["Numeric, 1995"] --> NP["NumPy, 2005"]
  NA["numarray, 2000"] --> NP
  NP --> GPU["The numbers on a GPU: CuPy, PyTorch"]
  NP --> CH["The numbers in many chunks: Dask"]
  NP --> GR["Written first, computed later: Theano, TensorFlow, MXNet, JAX"]
  GPU --> ST["Array API standard, 2020"]
  CH --> ST
  GR --> ST
""", """
Two arrays became one, and the one became many. An arrow from NumPy means *took its
interface*, not its code. The three boxes under it are three things NumPy's own array cannot
be: somewhere else than main memory, in more than one piece, or not computed yet.
"""

nbText: &"""
Three things stand out, read together.

**They copied the interface, not the code.** CuPy's is "highly compatible with that of
NumPy"; Dask is "a parallel and out-of-core NumPy clone"; Theano's "mimics NumPy"; JAX has
"Numpy's numerical functions among its primitives". By then the names, the broadcasting and
the indexing of NumPy were what a Python programmer knew, and a new array that wanted users
kept them.

**Each changed what it had to.** A GPU array cannot hand a pointer to C code. A graph that
is compiled first cannot let you change one element in place. So every one of them is NumPy
with exceptions, and the exceptions differ.

**They often started inside something else.** CuPy was the back of Chainer until June 2017.
PyTorch came after Torch7, written in Lua. JAX was built on the tracing library of Autograd,
which wrapped NumPy to take derivatives ({upload("autograd")} on PyPI; JAX's first upload is
{upload("jax")}). An array library is rarely anyone's goal: it is what the goal turned out
to need.

So Python had a split again, a larger one. This time nobody could do what Oliphant did.
[The standard](../the-array-api-standard/) says so itself:

> It quickly became clear that any attempt to write a new "reference library" to fix the
> current fragmentation was infeasible - unlike in 2005, there are now too many different use
> cases and too many stakeholders, and the speed of innovation is too high.

In 2005 the fix was one library that could be both. In 2020 it was a document that many
libraries could each satisfy. NumPy had prepared the ground in 2018, with
[NEP 18]({src("NEP 18")}): a NumPy function called on another library's array hands the call
to that library. And Oliphant's own [PEP 3118]({src("PEP 3118")}), written in the summer of
NumPy 1.0, had already given every Python object a way to share a block of memory with its
shape and strides, so that arrays of different libraries could at least see each other's
numbers.

## What this taught nimarray

1. **A split is about what others built on, not about the array.** Numeric and numarray
   agreed on nearly every name. What kept them apart was the C interface under SciPy. For
   nimarray the equivalent is the step `c-abi`, and Oliphant's first regret is about exactly
   that interface. The step now says, on the [roadmap](../../roadmap/), that it must state
   what it promises about change, and carry a version number from its first day.
2. **Measure at both sizes.** numarray was right for a million numbers and lost SciPy over
   ten. Numeric was the reverse. Decision 0016 measured the cost of dispatch on tiny arrays
   once. The step `faster-loops`
   now says that every measurement it takes is taken at two sizes, a handful and a million.
3. **Three of our decisions have a precedent, and none needs to change.** A plain number
   beside an array takes the array's type (decision 0022): numarray's first reason of 2001,
   NumPy's rule since. One `Scalar` type with the dtype as a value: what Oliphant wished he
   had done. Labels outside the array (decision 0024): here he wished the opposite, labels
   on the dimensions, and xarray later did it as a layer. The side quest *Axes with names*
   is where that is weighed.
4. **The matrix product was the hard one from the first day.** In {proposalYear} the choices
   were a method or `%`; Python settled on `@` {atYear - proposalYear} years later. The question
   Pietro has open on operators (decision 0029, proposed) is the oldest one in the subject.
   Nothing to change: it is context for his answer.
5. **Nobody can be the one array now, and we should not try.** The standard gave up on a
   reference library in 2020. nimarray's choice to follow the standard, with NumPy as the
   referee for values and a closed set of backends behind one interface, is on the right
   side of that. Nothing to change.
6. **One name.** Numeric had four, and its successor inherited the nickname. nimarray is
   `nimarray` everywhere: the package, the import, the site.
7. **For side quests**: a historical quest can still count. The commits and the dates of
   this post come from scripts kept in its folder. The page [Side quests](../../side-quests/)
   says so now, in guideline 6.

Three side quests this one proposes, added to the pool:

- **The ufunc, from `ofunc` to today**: Hugunin's function object of {proposalYear}, with its
  reduction, accumulation and outer product, beside the requests a nimarray backend answers
  (`apply`, `reduce`, `scan`). What did thirty years add?
- **Missing values**: masked arrays (Paul Dubois's `MA`, in Numeric and numarray), NaN, and
  sentinels. Oliphant's fourth wish, and what each way costs.
- **Sharing memory between libraries**: the buffer protocol of PEP 3118, then DLPack. What a
  nimarray array would have to say about itself to be read by NumPy without a copy. The step
  `c-abi` needs the answer.

## Sources

Read for this post, on 24 December 2026:

- Jim Hugunin, [The Matrix Object Proposal (very long)](https://mail.python.org/pipermail/matrix-sig/1995-August/000002.html),
  18 August 1995, and [The Python Matrix Object: Extending Python for Numerical Computation](https://legacy.python.org/workshops/1995-12/papers/hugunin.html),
  13 November 1995.
- Numeric 24.2 and numarray 1.5.2, the last releases, from
  [SourceForge](https://sourceforge.net/projects/numpy/files/): Numeric's `README` and
  `DEVELOPERS`; numarray's `Doc/Announce.txt`, `Doc/Design.txt` (Perry Greenfield's overview
  of 12 November 2001) and its manual, release 1.5. NumPy's site links both from its
  [history page](https://numpy.org/history/).
- Travis Oliphant, *Guide to NumPy* (2006), section *Origins of NumPy*, from the book's
  source that NumPy's repository kept
  [at the tag `pre-removal-numpybook`](https://github.com/numpy/numpy/blob/pre-removal-numpybook/doc/numpybook/numpybook.lyx).
- Travis Oliphant on the mailing list: [Numeric3 status](https://mail.python.org/pipermail/numpy-discussion/2005-February/003958.html)
  (3 February 2005) and [Numeric3](https://mail.python.org/pipermail/numpy-discussion/2005-February/004032.html)
  (7 February 2005). Robert Kern, [Clarification sought on various Python numerical packages](https://mail.python.org/pipermail/scipy-user/2006-May/007846.html)
  (3 May 2006).
- Travis Oliphant's blog, Technical Discovery: [Transition to Continuum](https://technicaldiscovery.blogspot.com/2012/01/transition-to-continuum.html)
  (January 2012) and [Passing the torch of NumPy and moving on to Blaze](https://technicaldiscovery.blogspot.com/2012/12/passing-torch-of-numpy-and-moving-on-to.html)
  (December 2012).
- Harris et al., [Array programming with NumPy](https://arxiv.org/abs/2006.10256) (2020), and
  Virtanen et al., [SciPy 1.0](https://arxiv.org/abs/1907.10121) (2019), for their accounts
  of the same years and the names of the numarray developers.
- [NumPy's repository](https://github.com/numpy/numpy), for the commits, the tags and the
  NEPs; [PEP 465](https://peps.python.org/pep-0465/) and [PEP 3118](https://peps.python.org/pep-3118/),
  from the source of the PEPs.
- The papers of the other arrays, linked in the list above, the standard's
  [Purpose and scope](https://data-apis.org/array-api/latest/purpose_and_scope.html), and
  PyPI for first uploads.

Not read, and so not used: Greenfield, Miller, Hsu and White's paper on numarray (PyCon
2003); the Numeric manual of 2001; Oliphant's *Python for Scientific Computing* (2007) and
his many talks and interviews, which tell the same story aloud. The years given for the
other arrays are the ones their own papers give; what Oliphant's position at Brigham Young
University was called is from the address on his messages of 2005 and from his post of 2012.
"""

nbSave
