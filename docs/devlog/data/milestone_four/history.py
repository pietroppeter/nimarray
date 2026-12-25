# How the usage phase went: reads every version of docs/data/roadmap.json on main and the merges since the
# phase opened, from git, and writes history.json beside this file.
# Run from the repository's root: python3 docs/devlog/data/milestone_four/history.py [the last merge]
import json, os, re, subprocess, sys

def git(*args):
    return subprocess.run(["git", *args], capture_output=True, text=True, check=True).stdout

path, here = "docs/data/roadmap.json", os.path.dirname(os.path.abspath(__file__))
opened = "a4e68e1"                    # the merge of the plan of the phase
last = sys.argv[1] if len(sys.argv) > 1 else "origin/main"
def steps_of(sha):
    # the phase changed its number an hour after it opened, so it is found by one of its steps
    for p in json.loads(git("show", f"{sha}:{path}"))["phases"]:
        if any(s["id"] == "scipy-piece" for s in p["steps"]): return p["steps"]
    return []

merges = []
for line in git("log", "--reverse", "--format=%h|%cI|%s", f"{opened}..{last}").splitlines():
    sha, when, title = line.split("|", 2)
    files = git("show", "--name-only", "--format=", sha).split()
    n = re.search(r"\(#(\d+)\)$", title)
    merges.append({"when": when, "title": re.sub(r" \(#\d+\)$", "", title), "pr": int(n[1]) if n else 0,
                   "claim": files == [path], "library": any(f.startswith("src/") for f in files), "files": len(files)})

# a step's time: from the merge of its claim to the merge that made it done
times = {}
for sha in git("log", "--reverse", "--format=%h", f"{opened}~1..{last}", "--", path).splitlines():
    when = git("show", "-s", "--format=%cI", sha).strip()
    for s in steps_of(sha):
        if s["status"] != "planned": times.setdefault(s["id"], {}).setdefault(s["status"], when)

def lines(folder): return sum(len(git("show", f"{last}:{f}").splitlines())
                              for f in git("ls-tree", "-r", "--name-only", last, folder).splitlines() if f.endswith(".nim"))
out = {"about": "The usage phase as git has it: its steps when it opened and when it ended, and every merge between. Written by history.py.",
       "at_the_start": [s["id"] for s in steps_of(opened)], "at_the_end": [s["id"] for s in steps_of(last)],
       "merges": merges,
       "steps": [{"id": i, "started": t.get("started", ""), "done": t.get("done", "")} for i, t in times.items() if not i.startswith(("milestone", "plan"))],
       "examples": lines("examples"),
       "library_changed": git("diff", "--shortstat", f"{opened}..{last}", "--", "src").strip()}
json.dump(out, open(os.path.join(here, "history.json"), "w"), indent=1, ensure_ascii=False)
print(len(merges), "merges,", sum(m["claim"] for m in merges), "claims,", sum(m["library"] for m in merges), "changed the library")
print(out["steps"], out["at_the_start"], out["at_the_end"], out["examples"], out["library_changed"])
