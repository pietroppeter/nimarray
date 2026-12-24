# Which names of the ranking (../where_arrays_are_used/survey.json) nimarray has after this
# step: each name of the top of the ranking, the standard's name for it, and the status of that
# function in the coverage map (docs/data/coverage.json) before and after the step.
# Run: python3 list.py BEFORE.json   where BEFORE.json is the coverage map of main before the
# step (git show 387e3ff:docs/data/coverage.json). It writes list.json beside itself.
import json, os, sys

here = os.path.dirname(os.path.abspath(__file__))
root = os.path.join(here, "..", "..", "..", "..")
survey = json.load(open(os.path.join(here, "..", "where_arrays_are_used", "survey.json")))
after = json.load(open(os.path.join(root, "docs", "data", "coverage.json")))["functions"]
before = json.load(open(sys.argv[1]))["functions"]
TYPES = {"float64", "float32", "int64", "int32", "uint8", "int8", "uint32", "uint64", "int16", "bool"}


def status(rows, name):
    for f in rows:
        if f["name"] == name and not f["extension"]:
            return f["status"], f["nim"]
    return None, None


rows = []
for rank, n in enumerate(survey["names"][:75], start=1):
    std = n.get("standard_name")
    row = {"rank": rank, "numpy": n["name"], "libraries": n["libraries"], "standard": std or "", "nim": "", "state": ""}
    if n["class"] == "outside":
        row["state"] = "outside the standard"
    elif std in ("array object", "dtype object"):
        row["nim"] = "Array" if std == "array object" else "DType"
        row["state"] = "before"
    elif std in TYPES or std == "int64":
        row["nim"] = "dt" + std[0].upper() + std[1:]
        row["state"] = "before"
    else:
        names = [s.strip() for s in std.split("/")]
        got = []
        states = []
        for s in names:
            b, _ = status(before, s)
            a, nim = status(after, s)
            if a is None:
                states.append("not yet")
                continue
            if b in ("done", "started"):
                states.append("before"); got.append(nim)
            elif a == "done":
                states.append("this step"); got.append(nim)
            else:
                states.append("not yet")
        row["nim"] = ", ".join(got)
        row["state"] = "this step" if "this step" in states else ("before" if "before" in states else "not yet")
    rows.append(row)

count = lambda s: sum(1 for r in rows if r["state"] == s)
out = {"about": "The top 75 names of the ranking of Where arrays are used, and whether nimarray has each after the step The first thirty functions. Written by list.py.",
       "this_step": count("this step"), "before": count("before"), "not_yet": count("not yet"),
       "outside": count("outside the standard"),
       "new_functions": sorted(f["nim"] for f in after if f["status"] == "done" and not f["extension"]
                               and status(before, f["name"])[0] == "planned"),
       "rows": rows}
with open(os.path.join(here, "list.json"), "w") as f:
    json.dump(out, f, indent=1)
    f.write("\n")
print({k: out[k] for k in ("this_step", "before", "not_yet", "outside")}, len(out["new_functions"]))
