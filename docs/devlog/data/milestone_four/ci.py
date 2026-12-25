# How long CI takes, and what failed: reads the finished runs of the workflow between two times with
# `gh api` and writes ci.json beside this file.
# Run: python3 docs/devlog/data/milestone_four/ci.py 2026-12-25T02:00 2026-12-25T08:25
# and, for the runs after CI was changed, by their commits: python3 docs/devlog/data/milestone_four/ci.py after COMMIT ...
import json, os, statistics, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime

since, until = sys.argv[1:3]
repo = "repos/pietroppeter/nimarray/actions/runs"
def api(path):
    for wait in (1, 4, 10, 0):                  # GitHub fails a call now and then
        r = subprocess.run(["gh", "api", path], capture_output=True, text=True)
        if r.returncode == 0: return json.loads(r.stdout)
        time.sleep(wait)
    raise SystemExit(r.stderr)
def at(s): return datetime.fromisoformat(s.replace("Z", "+00:00"))
def seconds(j): return (at(j["completed_at"]) - at(j["started_at"])).total_seconds()

here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "ci.json")
if since == "after":
    out = json.load(open(here))
    out["after"] = []
    for commit in sys.argv[2:]:
        run = next(r for r in api(f"{repo}?head_sha={commit}")["workflow_runs"] if r["name"] == "CI")
        out["after"].append({"commit": commit, "seconds": {j["name"]: seconds(j) for j in api(f"{repo}/{run['id']}/jobs")["jobs"]
                                                           if j["conclusion"] == "success"}})
    json.dump(out, open(here, "w"), indent=1)
    raise SystemExit(out["after"])

runs, page = [], 1
while True:
    batch = api(f"{repo}?per_page=100&page={page}")["workflow_runs"]
    runs += batch; page += 1
    if not batch or batch[-1]["created_at"] < since: break
runs = sorted((r for r in runs if since <= r["created_at"] < until), key=lambda r: r["created_at"])
finished = [r for r in runs if r["conclusion"] in ("success", "failure")]
with ThreadPoolExecutor(4) as pool: jobs = list(pool.map(lambda r: api(f"{repo}/{r['id']}/jobs")["jobs"], finished))

def medians(some):
    out = {}
    for name in ("nim", "nimony", "pages", "deploy"):
        good = [j for js in some for j in js if j["name"] == name and j["conclusion"] == "success"]
        steps = {}
        for j in good:
            for s in j["steps"]:
                if s["completed_at"] and s["started_at"]: steps.setdefault(s["name"], []).append(seconds(s))
        out[name] = {"median": statistics.median(map(seconds, good)), "longest": max(map(seconds, good)),
                     "steps": {n: statistics.median(v) for n, v in steps.items() if statistics.median(v) >= 5}}
    return out

out = {"about": "The runs of CI from the last check to the end of the usage phase, in seconds. Written by ci.py.",
       "since": since, "until": until, "runs": len(runs), "finished": len(finished),
       "cancelled": sum(r["conclusion"] == "cancelled" for r in runs),
       "run_again": sum(r["run_attempt"] > 1 for r in runs),
       "failed": [{"at": r["created_at"], "title": r["display_title"],
                   "jobs": [j["name"] for j in js if j["conclusion"] == "failure"]}
                  for r, js in zip(finished, jobs) if r["conclusion"] == "failure"],
       "first_twenty": medians(jobs[:20]), "last_twenty": medians(jobs[-20:])}
json.dump(out, open(here, "w"), indent=1)
print(out["runs"], out["finished"], out["cancelled"], out["run_again"], out["failed"])
for when in ("first_twenty", "last_twenty"): print(when, {n: (v["median"], v["longest"]) for n, v in out[when].items()})
