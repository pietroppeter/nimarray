# How long CI takes, and what failed: reads the finished runs of the workflow between two times with `gh api` and writes ci.json beside this file.
# Run: python3 docs/devlog/data/milestone_five/ci.py 2026-12-25T09:11 2026-12-26T09:42
import json, os, statistics, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime

since, until = sys.argv[1:3]
repo = f"repos/{os.environ.get('REPO', 'pietroppeter/narry')}/actions/runs"
def api(path):
    for wait in (1, 4, 10, 0):                  # GitHub fails a call now and then
        r = subprocess.run(["gh", "api", path], capture_output=True, text=True)
        if r.returncode == 0: return json.loads(r.stdout)
        time.sleep(wait)
    raise SystemExit(r.stderr)
def at(s): return datetime.fromisoformat(s.replace("Z", "+00:00"))
def seconds(j): return (at(j["completed_at"]) - at(j["started_at"])).total_seconds()

runs, page = [], 1
while True:
    batch = api(f"{repo}?per_page=100&page={page}")["workflow_runs"]
    runs += batch; page += 1
    if not batch or batch[-1]["created_at"] < since: break
runs = sorted((r for r in runs if since <= r["created_at"] < until and r["name"] == "CI"), key=lambda r: r["created_at"])
finished = [r for r in runs if r["conclusion"] in ("success", "failure")]
good = [r for r in finished if r["conclusion"] == "success"]
wanted = {r["id"]: r for r in good[:20] + good[-20:] + [r for r in finished if r["conclusion"] == "failure"]}
with ThreadPoolExecutor(4) as pool: jobs = dict(zip(wanted, pool.map(lambda i: api(f"{repo}/{i}/jobs")["jobs"], wanted)))

def medians(some):
    times = {}
    for r in some:
        for j in jobs[r["id"]]:
            if j["conclusion"] == "success": times.setdefault(j["name"], []).append(seconds(j))
    return {n: {"median": statistics.median(v), "longest": max(v), "runs": len(v)} for n, v in sorted(times.items())}

out = {"about": "The runs of CI in the phase about linear algebra, in seconds. Written by ci.py.", "since": since, "until": until, "runs": len(runs),
       "finished": len(finished), "cancelled": sum(r["conclusion"] == "cancelled" for r in runs), "run_again": sum(r["run_attempt"] > 1 for r in runs),
       "failed": [{"at": r["created_at"], "title": r["display_title"], "on": r["head_branch"] == "main" and "main" or "a pull request",
                   "jobs": [j["name"] for j in jobs[r["id"]] if j["conclusion"] == "failure"],
                   "steps": sorted({s["name"] for j in jobs[r["id"]] for s in j["steps"] if s["conclusion"] == "failure"})}
                  for r in finished if r["conclusion"] == "failure"],
       "first_twenty": medians(good[:20]), "last_twenty": medians(good[-20:])}
json.dump(out, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "ci.json"), "w"), indent=1)
print({k: v for k, v in out.items() if k != "about"})
