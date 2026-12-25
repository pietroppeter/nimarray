# Puts what measure.sh wrote in a folder into one small file, results.json, the numbers of the post.
import json, re, sys
from collections import Counter
from pathlib import Path

out = Path(sys.argv[1])
read = lambda name: json.loads((out / name).read_text())
message = lambda t: next((str(t[k]["crash"]["message"]) for k in ("call", "setup") if t.get(k, {}).get("crash")), "")
count = lambda report: {k: report["summary"].get(k, 0) for k in ("passed", "failed", "skipped")}


def learn(name):
    report, asks = read(f"sklearn-{name}.json"), Counter()
    for t in report["tests"]:
        if t["outcome"] == "failed":
            found = re.search(r"no attribute '(\w+)'", message(t))
            asks[found.group(1) if found else "something else"] += 1
    return count(report) | {"asks": [{"name": n, "tests": k} for n, k in asks.most_common()]}


def standard():
    report, groups = read("standard.json"), Counter()
    for t in report["tests"]:
        if t["outcome"] != "failed": continue
        name = t["nodeid"]
        groups["linalg" if "linalg" in name else "fft" if "fft" in name else "DLPack" if "dlpack" in name else
               "special cases" if "special_cases" in name else name.split("::", 1)[1]] += 1
    special = lambda r: {t["nodeid"] for t in r["tests"] if t["outcome"] == "failed" and "special_cases" in t["nodeid"]}
    ours, numpys = special(report), special(read("standard-numpy.json"))
    return count(report) | {"special_in_numpy_too": len(ours & numpys),
                            "special_ours": sorted(n.split("::")[1] for n in ours - numpys), "groups": [{"group": g, "tests": k} for g, k in groups.most_common()]}


json.dump({"about": "What checks/measure.sh measured: scikit-learn 1.10.0 and the standard's suite on nimarray in Python, and the time of a fit, a product and a call. Written by checks/collect.py.",
           "sklearn": {n: learn(n) for n in ("plain", "borrowed", "name")}, "estimators": read("estimators.json"),
           "standard": standard(), "speed": [read(f"speed-{w}.json") for w in ("ctypes-cpu", "ctypes-mancer", "nimpy-cpu")]},
          sys.stdout, indent=1)
print()
