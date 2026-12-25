# How phase 2 went: reads every version of docs/data/roadmap.json on main and the merges since the
# phase opened, from git, and writes history.json beside this file.
# Run from the repository's root: python3 docs/devlog/data/milestone_three/history.py
import json, os, re, subprocess

def git(*args):
    return subprocess.run(["git", *args], capture_output=True, text=True, check=True).stdout

path, here = "docs/data/roadmap.json", os.path.dirname(os.path.abspath(__file__))
opened = "71abeed"                    # the merge of the plan of phase 2
last = "7466b1f"                      # the merge of its last build step
def phase2(sha):
    roadmap = json.loads(git("show", f"{sha}:{path}"))
    return [s["id"] for p in roadmap["phases"] if p["id"] == "2" for s in p["steps"]]

steps = {s["id"]: s for p in json.load(open(path))["phases"] if p["id"] == "2" for s in p["steps"]}
merges = []
for line in git("log", "--reverse", "--format=%h|%cI|%s", f"{opened}~1..{last}").splitlines():
    sha, when, title = line.split("|", 2)
    files = git("show", "--name-only", "--format=", sha).split()
    n = re.search(r"\(#(\d+)\)$", title)
    merges.append({"when": when, "title": re.sub(r" \(#\d+\)$", "", title), "pr": int(n[1]) if n else 0,
                   "claim": files == [path], "files": len(files)})
# a step's time: from the merge of its claim to the merge that made it done
def first(status, id):
    for sha in git("log", "--reverse", "--format=%h", last, "--", path).splitlines():
        try: roadmap = json.loads(git("show", f"{sha}:{path}"))
        except Exception: continue
        for p in roadmap["phases"]:
            for s in p["steps"]:
                if s["id"] == id and s["status"] == status: return git("show", "-s", "--format=%cI", sha).strip()
    return ""
functions = [f for f in json.load(open("docs/data/coverage.json"))["functions"] if not f["extension"]]
before = [f for f in json.loads(git("show", f"{opened}:docs/data/coverage.json"))["functions"] if not f["extension"]]
out = {"about": "Phase 2 as git has it: its steps when it opened and when it ended, and every merge between. Written by history.py.",
       "at_the_start": phase2(opened), "at_the_end": phase2(last),
       "merges": merges,
       "steps": [{"id": i, "started": first("started", i), "done": first("done", i)} for i in steps if i != "milestone-3"],
       "core_done_before": sum(f["status"] == "done" for f in before),
       "that_day": {"core": len(functions), "core_done": sum(f["status"] == "done" for f in functions),
                    "handed": sum(len(re.findall(r"phase: 2\n(?:(?!- at).*\n)*?  weight: handed", open("docs/data/human_decisions/" + f).read()))
                                  for f in os.listdir("docs/data/human_decisions") if f != "classes.yaml"),
                    "proposed": sum("status: proposed" in open("docs/decisions/" + f).read() for f in os.listdir("docs/decisions")),
                    "not_done": [f["name"] for f in functions if f["status"] != "done"]}}
json.dump(out, open(os.path.join(here, "history.json"), "w"), indent=1, ensure_ascii=False)
print(len(merges), "merges,", sum(m["claim"] for m in merges), "of them claims")
