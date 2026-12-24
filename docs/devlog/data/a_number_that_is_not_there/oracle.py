# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5", "pandas", "polars"]
# ///
# Asks four libraries the same questions about a number that is not there, and writes
# semantics.json, the table of the post; and asks numpy.ma for the answers that check.nim
# compares the toy of masked.nim with, and writes expected.nim. SQLite comes with Python.
#   uv run docs/devlog/data/a_number_that_is_not_there/oracle.py
import json, os, sqlite3, sys
import numpy as np, pandas as pd, polars as pl

here = os.path.dirname(os.path.abspath(__file__))

def say(x):
    if x is np.ma.masked or x is pd.NA or x is None: return "missing"
    if isinstance(x, (bool, np.bool_)): return str(bool(x)).lower()
    return f"{float(x):g}"

# ---- the questions
db = sqlite3.connect(":memory:")
def sql(expression): return db.execute("select " + expression).fetchone()[0]
db.execute("create table t (x integer)")
db.executemany("insert into t values (?)", [(1,), (2,), (None,)])
def sqlbool(expression):
    v = sql(expression)
    return None if v is None else bool(v)

M = np.ma.array([1, 2, 3], mask=[0, 0, 1])
P = pd.Series([1, 2, None], dtype="Int64")
L = pl.DataFrame({"x": [1, 2, None]})
def mabool(mask, value): return np.ma.array([value], mask=[mask])
def lone(expression):
    return pl.DataFrame({"q": [None], "t": [True], "f": [False]}, schema={"q": pl.Boolean, "t": pl.Boolean, "f": pl.Boolean}).select(expression).item()

table = [
    ["1 + ?", (1 + M)[2], 1 + pd.NA, L.select(1 + pl.col("x")).to_series()[2], sql("1 + null")],
    ["sum of 1, 2, ?", M.sum(), P.sum(), L["x"].sum(), db.execute("select sum(x) from t").fetchone()[0]],
    ["mean of 1, 2, ?", M.mean(), P.mean(), L["x"].mean(), db.execute("select avg(x) from t").fetchone()[0]],
    ["? or true", (mabool(1, False) | mabool(0, True))[0], pd.NA | True, lone(pl.col("q") | pl.col("t")), sqlbool("null or 1")],
    ["? or false", (mabool(1, False) | mabool(0, False))[0], pd.NA | False, lone(pl.col("q") | pl.col("f")), sqlbool("null or 0")],
    ["? = ?", (M == M)[2], pd.NA == pd.NA, L.select(pl.col("x") == pl.col("x")).to_series()[2], sqlbool("null = null")],
]
out = {
    "about": "What four libraries answer when a number is missing, asked by oracle.py.",
    "versions": {"numpy.ma": np.__version__, "pandas": pd.__version__, "Polars": pl.__version__, "SQLite": sqlite3.sqlite_version},
    "columns": ["numpy.ma", "pandas", "Polars", "SQLite"],
    "rows": [[q] + [say(a) for a in answers] for q, *answers in table],
    "pandas_strict": say(P.sum(skipna=False)),
}
json.dump(out, open(os.path.join(here, "semantics.json"), "w"), indent=1)
print(json.dumps(out, indent=1))

# ---- the answers of numpy.ma, for the toy
rng = np.random.default_rng(7)
data = rng.integers(-40, 40, (6, 7)) / 4.0
gone = rng.random((6, 7)) < 0.3
gone[4, :] = True                               # a row with nothing in it
other = rng.integers(1, 20, (6, 7)) / 4.0
lost = rng.random((6, 7)) < 0.2
a, b = np.ma.array(data, mask=gone), np.ma.array(other, mask=lost)
lines = ["## What numpy.ma answers, NumPy " + np.__version__ + ", for check.nim. Written by oracle.py: do not edit.",
         "## A hole is written as `hole`.", "const", "  hole* = 1e300"]
def const(name, values, convert=float):
    lines.append(f"  {name}* = @[" + ", ".join(repr(convert(v)).lower() if convert is bool else repr(convert(v)) for v in np.ravel(values)) + "]")
def holes(m): return np.ma.filled(np.ma.asarray(m).astype(float), 1e300)
const("data", data); const("gone", gone, bool); const("other", other); const("lost", lost, bool)
const("plus", holes(a + b)); const("minus", holes(a - b)); const("times", holes(a * b))
for name in ["sum", "mean", "max", "min"]:
    const(name + "Rows", holes(getattr(a, name)(axis=1))); const(name + "Columns", holes(getattr(a, name)(axis=0)))
open(os.path.join(here, "expected.nim"), "w").write("\n".join(lines) + "\n")
