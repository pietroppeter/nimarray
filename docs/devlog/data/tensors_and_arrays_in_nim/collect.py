#!/usr/bin/env python3
"""Collects the facts of the post *Tensors and arrays in Nim* from the git history of each
library: first and last commit, commits, people, tags, licence, lines of Nim.

    python3 collect.py DIR OUT.json

DIR holds one clone per repository, named owner_name (git clone --filter=blob:none is enough
for the history; the line count reads the checked out files). Only names are kept, no emails.
"""
import json, os, subprocess, sys, collections, re

REPOS = """mratsim/Arraymancer andreaferretti/linear-algebra andreaferretti/neo SciNim/nimblas
SciNim/nimlapack SciNim/nimcuda mratsim/laser mratsim/weave SciNim/flambeau sinkingsugar/nimtorch
SciNim/numericalnim SciNim/Datamancer SciNim/scinim SciNim/impulse SciNim/nimfftw3 SciNim/Unchained
Vindaar/ggplotnim planetis-m/manu SciNim/getting-started can-lehmann/exprgrad bitstormGER/ArrayFire-Nim
elcritch/platonic mratsim/tattletale""".split()

# Handles and names that the history shows are one person (same repositories, same work).
ALIASES = {"Sebastian Schmidt": "Vindaar", "Regis Caillaud": "Clonkk", "rf.clonk": "Clonkk", "clonkk": "Clonkk",
           "Hugo Granström": "HugoGranstrom", "Antonis": "Antonis Geralis", "Antonis G": "Antonis Geralis",
           "mratsim": "Mamy Ratsimbazafy", "Mamy André-Ratsimbazafy": "Mamy Ratsimbazafy", "Giovanni": "Giovanni Petrantoni"}

# Parts of a repository whose lines of Nim the post quotes on their own.
PARTS = {
    "mratsim/Arraymancer": {k: "src/arraymancer/" + k for k in
        "tensor laser autograd nn nn_primitives linear_algebra ml io stats spatial".split()},
    "mratsim/tattletale": {"tensorcery": "workspace/tensorcery", "crucible": "workspace/crucible", "ceramic": "workspace/ceramic"},
}

def git(d, *a):
    return subprocess.run(["git", "-C", d, *a], capture_output=True, text=True).stdout.strip()

def facts(root, repo):
    d = os.path.join(root, repo.replace("/", "_"))
    dates = git(d, "log", "--format=%ad", "--date=short").split("\n")
    # One person can commit under several names: commits that share a name or an email are one
    # person's, shown under the name used most. The emails are not kept.
    pairs = [x.split("\t") for x in git(d, "log", "--no-merges", "--format=%aN\t%aE").split("\n")]
    parent = {}
    def find(x):
        while parent.setdefault(x, x) != x: x = parent[x]
        return x
    pairs = [(ALIASES.get(n, n), e) for n, e in pairs]
    for n, e in pairs: parent[find("n:" + n)] = find("e:" + e.lower())
    groups = collections.defaultdict(collections.Counter)
    for n, e in pairs: groups[find("n:" + n)][n] += 1
    names = collections.Counter({max(c, key=lambda n: (len(n.split()), c[n])): sum(c.values()) for c in groups.values()})
    years = collections.Counter(x[:4] for x in dates)
    tags = git(d, "tag", "--sort=-creatordate", "--format=%(refname:short) %(creatordate:short)").split("\n")
    lic = ""
    for f in sorted(os.listdir(d)):
        if f.lower().startswith(("licen", "copying")):
            t = open(os.path.join(d, f), errors="replace").read(600)
            lic = ("Apache-2.0" if "Apache" in t else "MIT" if "MIT" in t or "Permission is hereby granted" in t
                   else "BSD" if "Redistribution" in t else "GPL" if "GNU" in t else "other")
            if lic: break
    lines = files = 0
    for base, dirs, fs in os.walk(d):
        dirs[:] = [x for x in dirs if x != ".git"]
        for f in fs:
            if f.endswith(".nim"):
                files += 1
                lines += sum(1 for _ in open(os.path.join(base, f), errors="replace"))
    version = ""
    for f in os.listdir(d):
        if f.endswith(".nimble"):
            m = re.search(r'version\s*=\s*"([^"]+)"', open(os.path.join(d, f)).read())
            if m: version = m.group(1)
            m = re.search(r'license\s*=\s*"([^"]+)"', open(os.path.join(d, f)).read())
            if m and not lic: lic = m.group(1).replace("Apache License 2.0", "Apache-2.0")
    if not lic:
        for f in os.listdir(d):
            if f.lower().endswith(".md") and "Dual-licensed under either of the MIT license or the Apache License" in open(os.path.join(d, f), errors="replace").read():
                lic = "MIT or Apache-2.0"
    def nimLines(sub):
        n = 0
        for base, dirs, fs in os.walk(os.path.join(d, sub)):
            for f in fs:
                if f.endswith(".nim"): n += sum(1 for _ in open(os.path.join(base, f), errors="replace"))
        return n
    parts = {name: nimLines(sub) for name, sub in PARTS.get(repo, {}).items()}
    perYear = collections.defaultdict(set)
    for line in git(d, "log", "--no-merges", "--format=%ad\t%aN\t%aE", "--date=format:%Y").split("\n"):
        y, n, e = line.split("\t")
        perYear[y].add(find("n:" + ALIASES.get(n, n)))
    return {
        "parts": parts, "peoplePerYear": {y: len(v) for y, v in sorted(perYear.items())},
        "repo": repo, "head": git(d, "rev-parse", "--short", "HEAD"),
        "first": dates[-1], "last": dates[0], "commits": len(dates), "people": len(names),
        "top": [{"name": n, "commits": c} for n, c in names.most_common(5)],
        "years": dict(sorted(years.items())),
        "lastTag": tags[0] if tags[0] else "", "tags": len([t for t in tags if t]),
        "nimble": version, "licence": lic, "nimFiles": files, "nimLines": lines,
    }

if __name__ == "__main__":
    root, out = sys.argv[1], sys.argv[2]
    data = {"about": "Facts read from the git history of each library by collect.py. No emails are kept.",
            "collected": subprocess.run(["date", "-u", "+%Y-%m-%d"], capture_output=True, text=True).stdout.strip(),
            "repos": [facts(root, r) for r in REPOS]}
    json.dump(data, open(out, "w"), indent=1, ensure_ascii=False)
    for r in data["repos"]:
        print(f'{r["repo"]:32} {r["first"]} .. {r["last"]} {r["commits"]:5} commits {r["people"]:3} people '
              f'{r["nimLines"]:7} lines {r["licence"]:10} {r["nimble"]:8} {r["lastTag"]}  ' + ", ".join(f'{t["name"]} {t["commits"]}' for t in r["top"][:3]))
