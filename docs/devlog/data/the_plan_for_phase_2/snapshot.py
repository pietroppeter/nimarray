#!/usr/bin/env python3
# The plan of phase 2 as it was when the post was written: a copy of what docs/data/roadmap.json
# and docs/data/coverage.json said that day, so that the post does not change when they do.
# Run from the root of the repository: python3 docs/devlog/data/the_plan_for_phase_2/snapshot.py
import collections, json, pathlib

road = json.load(open("docs/data/roadmap.json"))
phase = next(p for p in road["phases"] if p["id"] == "2")
step = lambda s: {k: s[k] for k in ("id", "kind", "title", "status", "done_when", "needs") if k in s}
beside = {i for o in phase["order"] for i in o["side"]}
cov = json.load(open("docs/data/coverage.json"))
out = {
    "about": "The plan of phase 2 on the day of the post, copied by snapshot.py from the roadmap and the coverage map.",
    "milestone": next(m for m in road["milestones"] if m["after"] == "2"),
    "order": phase["order"],
    "steps": [step(s) for s in phase["steps"]],
    "side": [step(s) for s in road["along"]["steps"] if s["id"] in beside],
}
rows = cov.get("functions") or cov.get("entries") or cov.get("rows")
core = [r for r in rows if r.get("extension", "") not in ("linalg", "fft") and r.get("section") not in ("linalg", "fft")]
out["core"] = dict(collections.Counter(r["status"] for r in core))
path = pathlib.Path(__file__).with_name("plan.json")
path.write_text(json.dumps(out, ensure_ascii=False, indent=1) + "\n")
print(len(out["steps"]), "steps,", len(out["side"]), "side quests, core rows", out["core"])
