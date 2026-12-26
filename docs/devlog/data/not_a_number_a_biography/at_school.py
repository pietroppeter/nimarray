# /// script
# dependencies = ["numpy==2.5.5", "pandas==3.1.2", "polars", "duckdb"]
# ///
"""Asks twelve languages and libraries the same four questions about NaN, and writes at_school.json:
is it equal to itself, how is [2, NaN, 3, 1] sorted, what is the largest of [1, NaN, 3], how many different values has [NaN, NaN, 1].
    uv run at_school.py       (needs nim, node, java, rustc, go and PostgreSQL's server)"""
import glob, json, math, os, re, subprocess, sys, tempfile
import duckdb, numpy as np, pandas as pd, polars as pl

nan = float("nan")
rows = []

def text(x):
    x = float(x)
    return "NaN" if math.isnan(x) else f"{x:g}"

def add(who, version, equal, ordered, largest, kinds):
    rows.append({"who": who, "version": version, "equal": bool(equal), "sorted": [text(x) for x in ordered],
                 "largest": text(largest), "kinds": int(kinds)})

four, three, twins = [2.0, nan, 3.0, 1.0], [1.0, nan, 3.0], [float("nan"), float("nan"), 1.0]
add("Python", sys.version.split()[0], nan == nan, sorted(four), max(three), len(set(twins)))
a = np.array(four)
add("NumPy", np.__version__, (a == a)[1], np.sort(a), np.max(three), len(np.unique(twins)))
s = pd.Series(four)
add("pandas", pd.__version__, (s == s)[1], s.sort_values(), pd.Series(three).max(), len(pd.Series(twins).unique()))
s = pl.Series(four)
add("Polars", pl.__version__, (s == s)[1], s.sort(), pl.Series(three).max(), pl.Series(twins).n_unique())

QUESTIONS = """select 'NaN'::float8 = 'NaN'::float8;
select x from (values (2::float8),('NaN'),(3),(1)) t(x) order by x;
select max(x) from (values (1::float8),('NaN'),(3)) t(x);
select count(distinct x) from (values ('NaN'::float8),('NaN'),(1)) t(x);"""
got = [duckdb.sql(q).fetchall() for q in QUESTIONS.split(";")[:4]]
add("DuckDB", duckdb.__version__, got[0][0][0], [r[0] for r in got[1]], got[2][0][0], got[3][0][0])

def run(args, **more):
    return subprocess.run(args, check=True, capture_output=True, text=True, **more).stdout

def program(who, version, name, source, *commands):
    """A program prints four lines: true or false, the four numbers, the largest, how many."""
    with tempfile.TemporaryDirectory() as d:
        with open(os.path.join(d, name), "w") as f: f.write(source)
        for c in commands: out = run(c, cwd=d)
    lines = out.strip().splitlines()
    add(who, version, lines[0] == "true", lines[1].replace(",", " ").split(), lines[2], lines[3])

program("JavaScript", "Node " + run(["node", "--version"]).strip()[1:], "a.js", """
console.log(NaN === NaN);
console.log([2, NaN, 3, 1].sort((a, b) => a - b).join(" "));
console.log(Math.max(1, NaN, 3));
console.log(new Set([NaN, NaN, 1]).size);""", ["node", "a.js"])
program("Java", re.search(r'"([\d.]+)', subprocess.run(["java", "-version"], capture_output=True, text=True).stderr)[1], "A.java", """
import java.util.*;
class A { public static void main(String[] args) {
  double nan = Double.NaN;
  System.out.println(nan == nan);
  double[] a = {2, nan, 3, 1};
  Arrays.sort(a);
  for (double x : a) System.out.print(x + " ");
  System.out.println();
  System.out.println(Arrays.stream(new double[]{1, nan, 3}).max().getAsDouble());
  System.out.println(new HashSet<Double>(List.of(1.0)) {{ add(nan); add(0.0 / 0.0); }}.size());
}}""", ["java", "A.java"])
program("Rust", run(["rustc", "--version"]).split()[1], "a.rs", """
fn main() {
    let nan = f64::NAN;
    println!("{}", nan == nan);
    let mut a = [2.0, nan, 3.0, 1.0];
    a.sort_by(|x, y| x.total_cmp(y));
    println!("{} {} {} {}", a[0], a[1], a[2], a[3]);
    println!("{}", [1.0, nan, 3.0].into_iter().fold(nan, f64::max));
    println!("0");                    // a set of f64 does not compile, and neither does a.sort()
}""", ["rustc", "--edition=2021", "a.rs"], ["./a"])
program("Go", run(["go", "version"]).split()[2][2:], "a.go", """
package main
import ("fmt"; "math"; "slices")
func main() {
  nan := math.NaN()
  fmt.Println(nan == nan)
  a := []float64{2, nan, 3, 1}
  slices.Sort(a)
  fmt.Println(a[0], a[1], a[2], a[3])
  fmt.Println(slices.Max([]float64{1, nan, 3}))
  fmt.Println(len(map[float64]bool{nan: true, math.NaN(): true, 1: true}))
}""", ["go", "run", "a.go"])
program("Nim", run(["nim", "--version"]).split()[3], "a.nim", """
import std/[algorithm, sets, math, strutils]
let nan = NaN
echo nan == nan
echo sorted(@[2.0, nan, 3, 1]).join(" ")
echo max(@[1.0, nan, 3])
echo toHashSet(@[nan, nan, 1.0]).len""", ["nim", "r", "--hints:off", "--warnings:off", "a.nim"])
src = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../../../src"))
program("narry", re.search(r'"([\d.]+)"', open(src + "/narry/version.nim").read())[1], "a.nim", """
import narry
let a = asarray([2.0, NaN, 3, 1])
echo toBool((a == a)[1])
let s = sort(a)
echo s[0], " ", s[1], " ", s[2], " ", s[3]
echo max(asarray([1.0, NaN, 3]))
echo size(uniqueValues(asarray([NaN, NaN, 1.0])))""", ["nim", "r", "--hints:off", "--warnings:off", "--path:" + src, "a.nim"])

# PostgreSQL runs as a user of its own, on a socket in a folder that is thrown away
bin = sorted(glob.glob("/usr/lib/postgresql/*/bin"))[-1]
d = tempfile.mkdtemp()
os.chmod(d, 0o777)
def postgres(line): return run(["runuser", "-u", "postgres", "--", "sh", "-c", line], cwd="/")
postgres(f"{bin}/initdb -D {d}/db -A trust >/dev/null && {bin}/pg_ctl -D {d}/db -w -l {d}/log -o \"-k {d} -c listen_addresses=''\" start >/dev/null")
try:
    out = [postgres(f"psql -h {d} -AtF ' ' -c \"{q}\"").split() for q in QUESTIONS.split(";")[:4]]
    add("PostgreSQL", postgres(f"psql -h {d} -Atc 'show server_version'").split()[0], out[0][0] == "t", out[1], out[2][0], out[3][0])
finally: postgres(f"{bin}/pg_ctl -D {d}/db -m fast stop >/dev/null && rm -rf {d}/db {d}/log")

with open(os.path.join(os.path.dirname(__file__), "at_school.json"), "w") as f:
    f.write('{\n "about": "What twelve languages and libraries do with NaN, asked by at_school.py",\n "rows": [\n  ' +
            ",\n  ".join(json.dumps(r) for r in rows) + "\n ]\n}\n")
for r in rows: print(r)
