## devlog: 25 Dec 2026 AY perf.13 | A table times a vector | The product a fit asks for most was twelve times slower than NumPy's when the table lay on its side. It is level now, with every bit of every answer as before, and thin products in a browser gained too.
## kind: performance
import std/[json, strformat, strutils]
import nimib
import nimarray, nimarray/draw
import ../blocks, ../benchmarks

nbInit
nb.usePost()
nb.builtWith("docs/devlog/data/what_a_backend_brings/thin.py", "The products of a fit, timed from Python: from the post What a backend brings.")
nb.builtWith("docs/devlog/data/what_a_backend_brings/same_path.py", "The fit of scikit-learn's, timed on NumPy and on nimarray: from the same post.")

const here = docsDir / "devlog" / "data" / "a_table_times_a_vector"
let
  measured = parseFile(here / "measured.json")["products"]
  columns = parseFile(here / "columns.json")["products"]
  fitBefore = parseFile(here / "fit_before.json")
  fitAfter = parseFile(here / "fit_after.json")

proc ns(dtype: string; rows, cols: int; product, way: string): float =
  ## Nanoseconds a multiplication of one product, one way: `before_gcc`, `after_js`, `numpy`...
  for p in measured:
    if p["dtype"].getStr == dtype and p["rows"].getInt == rows and p["columns"].getInt == cols and p["product"].getStr == product:
      return p[way].getFloat
  raiseAssert "not measured: " & dtype & " " & $rows & " " & $cols & " " & product
proc t(dtype: string; rows, cols: int; product, way: string): string = short(ns(dtype, rows, cols, product, way))
proc gain(dtype: string; rows, cols: int; product, compiler: string): string =
  short(ns(dtype, rows, cols, product, "before_" & compiler) / ns(dtype, rows, cols, product, "after_" & compiler))
proc beside(dtype: string; rows, cols: int; product, way: string): string =
  short(ns(dtype, rows, cols, product, way) / ns(dtype, rows, cols, product, "numpy"))
proc rows(dtype: string; n, k: int; compiler: string; products: openArray[string]; numpy = true): string =
  ## The lines of a table: a product, before, after, and NumPy.
  for product in products:
    result.add &"| `{product}` | " & t(dtype, n, k, product, "before_" & compiler) & " | " & t(dtype, n, k, product, "after_" & compiler) & " |"
    if numpy: result.add " " & t(dtype, n, k, product, "numpy") & " |"
    result.add "\n"
proc col(n, k, right: int; way: string): float =
  for p in columns:
    if p["rows"].getInt == n and p["columns"].getInt == k and p["right"].getInt == right: return p[way].getFloat
  raiseAssert "not measured: " & $n & " " & $k & " " & $right
proc columnRows(n, k: int; target: string): string =
  for right in [1, 2, 3, 4, 6, 8, 12, 16, 32, 128]:
    result.add &"| {right} | " & short(col(n, k, right, "before_" & target)) & " | " & short(col(n, k, right, "sums_" & target)) & " | " &
      short(col(n, k, right, "after_" & target)) & " | " & short(col(n, k, right, "numpy")) & " |\n"
proc fit(run: JsonNode; key: string): float = run["fits"][2][key].getFloat
proc inside(run: JsonNode; name: string): float =
  for e in run["fits"][2]["inside"]:
    if e["name"].getStr == name: return e["ms"].getFloat
proc product(run: JsonNode; name, who: string): float =
  for p in run["products"]:
    if p["name"].getStr == name: return p[who].getFloat
proc ms(x: float): string = (if x >= 10: $int(x + 0.5) else: formatFloat(x, ffDecimal, 1))
doAssert fitBefore["fits"][2]["rows"].getInt == 100_000

const all = ["X @ w", "X.T @ g", "F @ w", "F.T @ g", "g @ X", "X @ W, three columns", "X.T @ G, three columns"]

nbNote(&"""
- **A tall table on its side times a vector, `X.T ∙ g`, is {gain("float64", 100_000, 20, "X.T @ g", "gcc")} times faster**: {t("float64", 100_000, 20, "X.T @ g", "before_gcc")} ns for each multiplication before, {t("float64", 100_000, 20, "X.T @ g", "after_gcc")} now, and NumPy takes {t("float64", 100_000, 20, "X.T @ g", "numpy")}, on one thread, for 100,000 rows of 20.
- **Not one bit of an answer changed.** Each sum still takes its products from the first to the last. What changed is which sums are worked on together.
- **A fit of scikit-learn's on nimarray takes {ms(fit(fitAfter, "nimarray_ms"))} ms where it took {ms(fit(fitBefore, "nimarray_ms"))}**, at 100,000 rows; on NumPy, through the same path, it takes {ms(fit(fitAfter, "numpy_same_path_ms"))}.
- **There were two reasons, and they are different.** One loop walked the memory against the way it lies. The other could not be faster however the memory lay: a sum has to wait for itself.
- **A browser gained too**: `X.T ∙ g` takes {t("float64", 100_000, 20, "X.T @ g", "after_js")} ns a multiplication in JavaScript where it took {t("float64", 100_000, 20, "X.T @ g", "before_js")}. There the new loops are for `float64` and for a right side of up to 16 columns: the site's benchmark showed what they cost beyond that.
- **The wide product is another step**, the next one. This one is about products with a thin side.
""", nkDone, "What we found")

nbText: &"""
The post [What a backend brings](../what-a-backend-brings/) ran scikit-learn's logistic regression on nimarray and asked why it was two to three times slower than on NumPy. The answer was one line of the fit:
a tall table, turned on its side, times a vector. This step is that line, and the ones near it.

All times are nanoseconds for one multiplication and its addition, the best of many rounds, on one thread. The table has 100,000 rows of 20 numbers unless it says otherwise.

## What a thin product is

A fit has a table `X`, a row for each example and a column for each thing measured about it: 100,000 rows of 20. Each step of the fit asks two products of it.

- `X ∙ w`: each row times the 20 weights. One number for each row: what the model says about that example.
- `X.T ∙ g`: the table on its side times one number for each example, how wrong the model was there. One number for each column: how to change its weight.

Both have a thin side. A table times a table gives a table. These give a list.
"""

nbCode:
  let X = reshape(arange(12), @[4, 3])        # four examples, three things measured
  let w = asarray(@[1, 10, 100])
  let g = asarray(@[1, 0, 0, 1])
  echo X ∙ w
  echo X.T ∙ g

nbText: """
Each number of an answer is a sum of products: the first of `X ∙ w` is 0 × 1 + 1 × 10 + 2 × 100. In the order of the additions lies the whole story of this post, so here is the rule we keep:

> A sum takes its products from the first to the last, and that never changes.

Floats round after each addition, so another order can give another last digit. Keeping the order is what lets us say that no answer changed.

## The first reason: walking against the memory

`X.T` is not a new table. It is the same memory, read the other way: nothing is copied when a table is turned. Here is our small table on its side, with the memory over it, and the numbers that the first sum of `X.T ∙ g` reads:
"""

nbFigure "**The first row of the table on its side** is the first column of `X`: one number in three of the memory. With 20 columns it is one in twenty, and each is in another corner of the memory.":
  let table = reshape(arange(12), @[4, 3])
  draw(table.T, memory = true, mark = itemsReadBy(table.T, table.T[0]))

nbText: &"""
The old loop made one sum at a time. For the first, it read one number in twenty across the whole table, 16 megabytes of it. Then it went back to the start for the second sum, and so on twenty times. A processor reads memory
fast when the numbers follow each other, because it fetches them in lines of eight before they are asked for. A number in twenty is each time another line, and the table goes by twenty times.

The additions do not have to be made in that order. Only *each sum* has its order. So take a row of `X` as it lies in memory, 20 numbers side by side: they belong to 20 different sums, one each. Multiply them all by the `g` of
that row and add each to its own sum. Then the next row. The memory is read once, front to back, and every sum has received its products in the right order, since row 0 came before row 1.

""" & codeOf("src/nimarray/backends/cpu/product.nim", "add", "sumsTogether") & &"""

The innermost loop is over `c`, the sums, and all it reads lies side by side: `x[i + c]`, `z[at + c]`. That is a loop a C compiler writes with the wide instructions of a processor, four numbers at a time or more. Four rows are
taken in one walk, so that a sum is fetched and stored once for four products. And 1024 sums go together at most: a table may have a million columns, and its sums should stay near.

| table on its side | before | after | NumPy |
|---|---:|---:|---:|
| `X.T ∙ g`, 100,000 × 20 | {t("float64", 100_000, 20, "X.T @ g", "before_gcc")} | {t("float64", 100_000, 20, "X.T @ g", "after_gcc")} | {t("float64", 100_000, 20, "X.T @ g", "numpy")} |
| 10,000 × 200 | {t("float64", 10_000, 200, "X.T @ g", "before_gcc")} | {t("float64", 10_000, 200, "X.T @ g", "after_gcc")} | {t("float64", 10_000, 200, "X.T @ g", "numpy")} |
| 1,000 × 1,000 | {t("float64", 1000, 1000, "X.T @ g", "before_gcc")} | {t("float64", 1000, 1000, "X.T @ g", "after_gcc")} | {t("float64", 1000, 1000, "X.T @ g", "numpy")} |
| 100,000 × 3 | {t("float64", 100_000, 3, "X.T @ g", "before_gcc")} | {t("float64", 100_000, 3, "X.T @ g", "after_gcc")} | {t("float64", 100_000, 3, "X.T @ g", "numpy")} |

## The second reason: a sum waits for itself

`X ∙ w` read the memory in order all along, and was still {beside("float64", 100_000, 20, "X @ w", "before_gcc")} times NumPy's time, and {beside("float64", 1000, 1000, "X @ w", "before_gcc")} times for a square table of side 1,000. Why?

A processor does not finish one instruction before it starts the next. It has several in hand, and an addition of two floats takes it about four ticks of its clock from start to end. In those four ticks it could *start* eight
others. But a running sum cannot use that:

```nim
total = total + x[i] * y[j]
```

The next addition needs `total`, which is the answer of this one. So the additions of one sum go in single file, four ticks each, and the processor waits. The multiplications are not the problem: they need nothing from each
other, and are ready long before.

One sum cannot go faster without changing its order. But the table has many rows, and their sums have nothing to do with each other. So eight rows go together, each with a sum of its own:

```nim
add(s0, x[i], v)            # row r
add(s1, x[i + d1], v)       # row r + 1
...
add(s7, x[i + d7], v)       # row r + 7
```

While `s0` waits for its addition, the processor starts `s1`, then `s2`, and when it comes back to `s0` that one is ready. Eight sums take the time of one. Each still gets its products from the first to the last.
"""

nbMermaid("""
flowchart LR
  subgraph one["One sum: single file"]
    a1["+ product 1"] --> a2["+ product 2"] --> a3["+ product 3"]
  end
  subgraph eight["Eight rows: side by side"]
    b1["row 0: + product 1"] --> b2["row 0: + product 2"]
    c1["row 1: + product 1"] --> c2["row 1: + product 2"]
    d1["row 7: + product 1"] --> d2["row 7: + product 2"]
  end
""", "**An arrow is a wait.** An addition waits for the one before it in its own sum, and for nothing else. Rows do not wait for each other, so a processor works on eight of them in the time of one.")

nbText: &"""
When fewer than eight rows are left, four go together, then two, then one. A loop made for eight that finds five reads the first of them again in place of the three that are missing, and throws those answers away: the processor
had the time anyway.
"""

nbFold "The whole loop: sumsOfRows":
  nbText codeOf("src/nimarray/backends/cpu/product.nim", "sumsOfRows")

nbText: &"""
| table times a vector | before | after | NumPy |
|---|---:|---:|---:|
| `X ∙ w`, 100,000 × 20 | {t("float64", 100_000, 20, "X @ w", "before_gcc")} | {t("float64", 100_000, 20, "X @ w", "after_gcc")} | {t("float64", 100_000, 20, "X @ w", "numpy")} |
| 10,000 × 200 | {t("float64", 10_000, 200, "X @ w", "before_gcc")} | {t("float64", 10_000, 200, "X @ w", "after_gcc")} | {t("float64", 10_000, 200, "X @ w", "numpy")} |
| 1,000 × 1,000 | {t("float64", 1000, 1000, "X @ w", "before_gcc")} | {t("float64", 1000, 1000, "X @ w", "after_gcc")} | {t("float64", 1000, 1000, "X @ w", "numpy")} |
| 100,000 × 3 | {t("float64", 100_000, 3, "X @ w", "before_gcc")} | {t("float64", 100_000, 3, "X @ w", "after_gcc")} | {t("float64", 100_000, 3, "X @ w", "numpy")} |

The same two loops serve a table that lies the other way in memory, column after column, as Fortran and R keep theirs (`F` below): there `F ∙ w` is the one whose numbers side by side belong to different sums, and `F.T ∙ g`
the one with a sum for each row.

## A few columns, not one

A fit that tells ten kinds apart has ten vectors of weights, side by side: a table of 20 by 10, and `X ∙ W` in place of `X ∙ w`. The loop for tables takes a row of the answer and works along it, which pays when the row is
long. With three numbers in it, it does not. So up to a few columns on the right, each is taken as a vector by itself, eight rows together as above.

How many is a few? We built the library a third time, with a sum for each item whatever the columns, and timed all three. With gcc, 20,000 rows of 20:

| columns on the right | before | a sum for each item | after | NumPy |
|---:|---:|---:|---:|---:|
{columnRows(20_000, 20, "c")}
A sum for each item costs the same whatever the columns. The loop for tables gets better with each column, and passes it at about 8. So the choice is made at 6. From there on NumPy pulls away: that is the wide product, the
next step.

The table on its side times a few columns, `X.T ∙ G`, has the trouble of the first reason again. There the product is made the other way round. `(G.T ∙ X).T` is the same table of numbers: a product of two numbers is the same
either way, and each sum takes its products in the same order. But now the small table is on the left and `X` is read row after row.

""" & codeOf("src/nimarray/backends/cpu/product.nim", "turned") & &"""

| three columns on the right | before | after | NumPy |
|---|---:|---:|---:|
{rows("float64", 100_000, 20, "gcc", ["X @ W, three columns", "X.T @ G, three columns"])}
## Which loop, when

One procedure chooses, for each product, by its shape and by how the left side lies in memory. `xr` is how far apart two rows of the left side are in memory, and `xc` two numbers of one row: 1 means side by side.

""" & codeOf("src/nimarray/backends/cpu/product.nim", "fewColumns", "enoughRows", "rowsMultiplied") & """
"""

nbText: """
| the right side | the left side | the loop |
|---|---|---|
| one column | numbers side by side belong to different sums (a table on its side) | `sumsTogether`: all the sums, a row of memory at a time |
| one column | anything else | `sumsOfRows`: eight sums at a time |
| a few columns | row after row, and enough rows | `sumsOfRows` |
| a few columns | on its side, and enough rows | `turned`: the product the other way round |
| more columns, or few rows on the left | any | `rowsTogether`: the loop for tables, as before |

Four loops and one rule: whichever is chosen, each number of the answer gets its products in the same order.
"""

nbText: &"""
## Every bit, before and after

The tests of the library compare a product with NumPy's to the bit only on whole numbers, where every order gives the same answer; on other floats they allow a few units in the last place, which cannot tell one order from another. So this step has a program of its own, `bits.nim`: products of floats that are not whole, of 13 shapes around
the sizes where the loops change (8 rows, 4 columns, 1024 sums), on tables that lie four ways in memory, in `float64` and `float32`. It prints the bits of every answer. Built with the library before and after, with gcc and with
clang, and for JavaScript, it prints the same text: {parseFile(here / "measured.json")["bits"].getStr}.

And [the identities](../proofs-that-run/) have new ones, on every dtype and every backend: a product must be the same when it is made column by column, row by row, on a copy, with the rows backwards, and the other way round.

## Other compilers, other numbers

The same products with clang, the kind of compiler a Mac has, on the same Intel machine:

| clang | before | after | NumPy |
|---|---:|---:|---:|
{rows("float64", 100_000, 20, "clang", all)}
In `float32`, and in whole numbers of 32 bits, where NumPy has no library to hand the product to and is slower than we are:

| `float32`, gcc | before | after | NumPy |
|---|---:|---:|---:|
{rows("float32", 100_000, 20, "gcc", ["X @ w", "X.T @ g", "F @ w", "F.T @ g"])}
| `int32`, gcc | before | after | NumPy |
|---|---:|---:|---:|
{rows("int32", 100_000, 20, "gcc", ["X @ w", "X.T @ g", "F @ w", "F.T @ g"])}
## In a browser

A browser's engine does one number at a time, whatever the loop. So the first reason counts there as on C, and the second counts for more: a sum kept in a variable of its own is not fetched from memory and stored back for every
product, which is most of what the loop for tables did.

| JavaScript | before | after |
|---|---:|---:|
{rows("float64", 100_000, 20, "js", all, numpy = false)}
That made us try a sum for each item for *every* product there, tables times tables too. 1,000 rows of 500:

| columns on the right | before | a sum for each item | after | NumPy |
|---:|---:|---:|---:|---:|
{columnRows(1000, 500, "js")}
It wins for a few columns and is level with the loop for tables from about 16 on. Our first version used it up to 512 columns in a browser. Then the site's benchmark ran, and its first product, a table of side
100 times another, was ten times slower than before. Timed for longer it was not slower at all. The loop with eight sums is a long function, and a browser's engine runs a function slowly at first and takes
the time to make it fast only once it has run for a while: about 30 ms here, which is the whole product for many pages. The loop for tables is short and gets fast at once. So **in a browser the choice is made at 16 columns**:
below it the sums win even while the engine warms up, and above it nothing was gained. The left side must have 8 rows or more.

The same run of ours showed a second thing. In a browser only `float64` is a number of the engine's own: a `float32` or a whole number is rounded or wrapped after every operation. For those dtypes the new loops were
sometimes faster and sometimes twice as slow, depending on which product the engine had met first. In a browser they keep the loops they had.

## The fit, again

scikit-learn's `LogisticRegression` on 100,000 rows of 20, on one thread, with the scripts of [What a backend brings](../what-a-backend-brings/); milliseconds, the best of 18 fits:

| | before | after |
|---|---:|---:|
| the fit on nimarray | {ms(fit(fitBefore, "nimarray_ms"))} | {ms(fit(fitAfter, "nimarray_ms"))} |
| of which in the products | {ms(inside(fitBefore, "matmul"))} | {ms(inside(fitAfter, "matmul"))} |
| the fit on NumPy, through the same path | {ms(fit(fitBefore, "numpy_same_path_ms"))} | {ms(fit(fitAfter, "numpy_same_path_ms"))} |
| the fit on NumPy, as scikit-learn runs it | {ms(fit(fitBefore, "numpy_compiled_ms"))} | {ms(fit(fitAfter, "numpy_compiled_ms"))} |

The two lines of NumPy are the same program in both columns: they say how much the machine moved between the two runs. The products alone, called from Python, in milliseconds:

| | nimarray before | nimarray after | NumPy |
|---|---:|---:|---:|
| `X @ w` | {ms(product(fitBefore, "X @ w", "nimarray_ms"))} | {ms(product(fitAfter, "X @ w", "nimarray_ms"))} | {ms(product(fitAfter, "X @ w", "numpy_ms"))} |
| `X.T @ g` | {ms(product(fitBefore, "X.T @ g", "nimarray_ms"))} | {ms(product(fitAfter, "X.T @ g", "nimarray_ms"))} | {ms(product(fitAfter, "X.T @ g", "numpy_ms"))} |
| `X.T @ X` | {ms(product(fitBefore, "X.T @ X", "nimarray_ms"))} | {ms(product(fitAfter, "X.T @ X", "nimarray_ms"))} | {ms(product(fitAfter, "X.T @ X", "numpy_ms"))} |

What is left of the fit is no longer the products: the logarithms, `where`, and many small arrays made on the way.

## What is still slower, and why

- **A table of 100 by 100 times a vector** takes {t("float64", 100, 100, "X @ w", "after_gcc")} ns a multiplication, and NumPy {t("float64", 100, 100, "X @ w", "numpy")}. When the whole table fits near the processor, memory is no longer what
  limits, and NumPy's library adds the products of one row in several running sums at once. That is another order, and other last digits: our referee allows NumPy's products of floats 4 units in the last place for that reason.
  We keep one order.
- **Three sums of 100,000 products each**, `X.T ∙ g` for a table with three columns: {t("float64", 100_000, 3, "X.T @ g", "after_gcc")} against {t("float64", 100_000, 3, "X.T @ g", "numpy")}. Three sums are three files of additions, and there are no others to work on meanwhile.
- **One sum**, the product of two vectors, is the same case with one file. It is as it was.
- **Small tables** hardly moved: at 20 by 20 a product takes {t("float64", 20, 20, "X @ w", "after_gcc")} ns for each multiplication, and took {t("float64", 20, 20, "X @ w", "before_gcc")}. Nearly all of it is spent before the loop starts.
- **`X.T ∙ X`**, a table on its side times itself, is a product of two tables with a small answer: the wide product.

## Tried, and what it taught

- **A sum for each item, for a table on its side.** The first version sent `X.T ∙ G` to the loop of the second reason, and it was *slower* than before, nearly twice: eight sums went together, but each walk still read one number in
  twenty. Timing a product that the step was not about is what caught it. The roadmap asked that no shape be slower than before, and that is why it was timed.
- **One run of a thin product says little.** On this shared machine the same program gave times a third apart from one minute to the next. Every number here is the best of three passes, with before and after taking turns.

## The two steps, side by side

The roadmap has two steps about products. This one, *A table on its side, times a vector*, and *A matrix product as wide as the processor*, which comes next.

| | this step | the wide product |
|---|---|---|
| the product | a thin side: one column, or a few | two tables |
| what was wrong | the order of the walk, and one sum waiting for itself | two numbers at a time where a processor takes four or eight |
| how | plain loops, in another order | blocks, copies, and a kernel for each width of processor |
| JavaScript | gains, for `float64` and a thin side | keeps its loop |
| bits | the same | the same, unless we allow one rounding for a product and its sum |

They meet at the line that `fewColumns` draws. Left of it the loops of this post work; right of it, today's loop for tables, which the wide product replaces from some size up. The wide product was going to leave thin products
alone, and can: they are done.

## What this changes for nimarray

- **Four loops for a product where there was one**, in `src/nimarray/backends/cpu/product.nim`, and one procedure that chooses. The Arraymancer backend sends its thin and small products to the same procedure, and gains with it.
- **The tests have identities for thin products** at every size where a loop changes, and the step has a program that compares every bit before and after. The notes for agents say to run both after a change to a product.
- **The page [Benchmark](../../benchmark/) has a new run.** Its one thin product, `matmul(s, x)`, a square table times a vector, moved with it.
- **Decision 0096 was reserved for this step and is not used**: nothing here is a choice a user sees.
- **For the wide product**: where it starts is to be measured against these loops, not against the old one. And a loop is timed in a browser from its first call, not only once it is warm: the benchmark's short rounds found what our long ones had hidden.

## Sources

- The measurements are `measured.json`, `columns.json`, `fit_before.json` and `fit_after.json`, made by `measure.sh` and `columns.sh` on {parseFile(here / "measured.json")["cpu"].getStr}, with {parseFile(here / "measured.json")["gcc"].getStr}, {parseFile(here / "measured.json")["clang"].getStr} and Node {parseFile(here / "measured.json")["node"].getStr}, beside NumPy 2.5.5 on one thread.
  A Mac was not timed: the page Benchmark will say, at its next run there.
- [What a backend brings](../what-a-backend-brings/) found the slow product and why it mattered, and its scripts time the fit here.
- [A matrix product that fits the cache](../a-product-that-fits-the-cache/) explains the loop for tables, which this step leaves as it was.
- That an addition of floats takes about four ticks and that several can be under way at once is how the processors of the last ten years are built; Agner Fog's [instruction tables](https://www.agner.org/optimize/instruction_tables.pdf) list
  the numbers for each. We did not read them for this machine's processor: the eight comes from timing two, four, eight and sixteen sums.
"""
nbSave
