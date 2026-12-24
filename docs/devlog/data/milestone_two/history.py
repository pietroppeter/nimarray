# How phase 1 grew: reads every version of docs/data/roadmap.json on main from git and writes
# history.json beside this file. Run from the repository's root: python3 docs/devlog/data/milestone_two/history.py
import json, subprocess, os

def git(*args):
    return subprocess.run(["git", *args], capture_output=True, text=True, check=True).stdout

path = "docs/data/roadmap.json"
revs = [line.split(" ", 1) for line in git("log", "--reverse", "--format=%H %cI", "origin/main", "--", path).splitlines()]
first_seen, first_phase, sizes = {}, {}, []
opening = None
for sha, when in revs:
    try:
        roadmap = json.loads(git("show", f"{sha}:{path}"))
    except Exception:
        continue                      # a version that did not parse (a conflict left in) is skipped
    for phase in roadmap["phases"]:
        for step in phase.get("steps", []):
            if step["id"] not in first_seen:
                first_seen[step["id"]] = when
                first_phase[step["id"]] = phase["id"]
    one = [p for p in roadmap["phases"] if p["id"] == "1"]
    if one:
        ids = [s["id"] for s in one[0].get("steps", [])]
        if opening is None: opening = ids
        if not sizes or sizes[-1]["steps"] != len(ids):
            sizes.append({"when": when, "steps": len(ids)})

now = json.loads(open(path).read())
where = {s["id"]: (p["id"], s) for p in now["phases"] for s in p["steps"]}
ever = sorted((i for i in first_seen if first_phase[i] == "1"), key=lambda i: first_seen[i])
steps = [{"id": i, "added": first_seen[i], "opening": i in opening,
          "phase_now": where[i][0] if i in where else "",
          "status": where[i][1]["status"] if i in where else "dropped",
          "title": where[i][1]["title"] if i in where else ""} for i in ever]
functions = [f for f in json.load(open("docs/data/coverage.json"))["functions"] if not f["extension"]]
records = sorted(f for f in os.listdir("docs/decisions") if f.endswith(".md"))
that_day = {  # what stood on main on the day of the post
    "core": len(functions),
    "core_done": sum(f["status"] == "done" for f in functions),
    "core_started": sum(f["status"] == "started" for f in functions),
    "records": len(records),
    "last_record": records[-1][:4],
    "posts": len([f for f in os.listdir("docs/devlog") if f.endswith(".nim") and f != "index.nim"]),
}
out = {
    "about": "How phase 1 grew, read from the history of docs/data/roadmap.json on main by history.py.",
    "read_at": revs[-1][1],
    "roadmap_versions": len(revs),
    "opening": opening,
    "steps": steps,
    "sizes": sizes,
    "that_day": that_day,
}
here = os.path.dirname(__file__)
open(os.path.join(here, "history.json"), "w").write(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print(len(revs), "versions,", len(steps), "steps were ever in phase 1,", len(opening), "at the start")
