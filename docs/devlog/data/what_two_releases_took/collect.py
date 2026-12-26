"""Counts what narry took, for the post *What two releases took*, and again for the next one.

    python3 docs/devlog/data/what_two_releases_took/collect.py [--until 2026-12-26T09:05] [--no-github]

It writes, beside itself:
  usage.json   what the sessions used, by kind of work and by model, from sessions.tsv
  repo.json    what is in the repository: commits, lines, posts, decisions, roadmap, coverage
  prs.json     the pull requests, from GitHub (needs `gh`; --no-github keeps the file there is)

A script can't ask for two things, so they are files, written first:

sessions.tsv, a line for each session, a thread's or the coordinator's. Claude reads it with its
tool `get_session`: `external_metadata.usage` is the running total of a session, with its cost at
list price. A session whose first turn is still running has none: read it after that turn. To
bring the file up to date, read again the sessions that worked since `last`, and add the new ones.
`was` holds the titles a thread had before: the roadmap may still name a step's owner by one.
`kind` is set by hand.

said.json, how much Pietro wrote, counted in the project's chat and in the threads it names. It has
counts only: his messages are private.
"""
import collections, datetime as dt, json, os, re, statistics, subprocess, sys

here = os.path.dirname(os.path.abspath(__file__))
os.chdir(os.path.join(here, "..", "..", "..", ".."))
until = sys.argv[sys.argv.index("--until") + 1] if "--until" in sys.argv else "9999"

# Dollars for a million tokens, at list price in December 2026; every cache write here lasts an hour.
PRICES = {"Fable 5.2": {"input": 8, "output": 40, "cache_read": 0.2, "cache_write": 16},
          "Opus 5.6": {"input": 4, "output": 20, "cache_read": 0.2, "cache_write": 8}}

def git(*args):
    return subprocess.run(["git", *args], capture_output=True, text=True, check=True).stdout

def save(name, data):
    with open(os.path.join(here, name), "w", encoding="utf8") as f:
        f.write(json.dumps(data, indent=1, ensure_ascii=False) + "\n")

# ---- usage

def fable_share(s):
    """How much of a session Fable did, from its cost. Fable costs twice what Opus does, for all but
    a cache read, so the cost of a session that used both lies between the two: 0 is all Opus."""
    opus = (s["input"] * 4 + s["cache_write"] * 8 + s["output"] * 20) / 1e6
    if opus == 0: return 0.0
    share = (s["cost_usd"] - s["cache_read"] * 0.2 / 1e6) / opus - 1
    return min(1.0, max(0.0, share))

lines = [l.rstrip("\n").split("\t") for l in open(os.path.join(here, "sessions.tsv"), encoding="utf8")
         if not l.startswith("#")]
sessions = []
for l in lines[1:]:
    s = dict(zip(lines[0], l))
    for key in ["input", "cache_read", "cache_write", "output"]: s[key] = int(s[key])
    s["cost_usd"] = float(s["cost_usd"])
    sessions.append(s)

kinds, models, parts = {}, collections.defaultdict(float), collections.defaultdict(float)
for s in sessions:
    k = kinds.setdefault(s["kind"], {"sessions": 0, "cost_usd": 0.0})
    k["sessions"] += 1
    k["cost_usd"] += s["cost_usd"]
    f = fable_share(s)
    for model, share in [("Fable 5.2", f), ("Opus 5.6", 1 - f)]:
        p = PRICES[model]
        for part in ["input", "cache_read", "cache_write", "output"]:
            usd = share * s[part] * p[part] / 1e6
            models[model] += usd
            parts[part] += usd
save("usage.json", {
    "about": "What the sessions used, from sessions.tsv. Written by collect.py. The cost is each session's own; the split by model and by part is worked out from it.",
    "prices": PRICES, "threads": sum(s["kind"] != "coordination" for s in sessions),
    "coordinators": sum(s["kind"] == "coordination" for s in sessions),
    "cost_usd": round(sum(s["cost_usd"] for s in sessions), 2),
    "tokens": {k: sum(s[k] for s in sessions) for k in ["input", "cache_read", "cache_write", "output"]},
    "kinds": {k: {"sessions": v["sessions"], "cost_usd": round(v["cost_usd"], 2)}
              for k, v in sorted(kinds.items(), key=lambda kv: -kv[1]["cost_usd"])},
    "models": {k: round(v, 2) for k, v in models.items()},
    "parts": {k: round(v, 2) for k, v in parts.items()},
    "largest": [{"title": s["title"], "cost_usd": round(s["cost_usd"], 2)}
                for s in sorted(sessions, key=lambda s: -s["cost_usd"])[:5]]})

# ---- the repository

def count(*paths, exts=(".nim", ".nims")):
    files = [f for f in git("ls-files", *paths).split("\n") if f.endswith(exts)]
    total = 0
    for f in files:
        with open(f, encoding="utf8", errors="replace") as h: total += sum(1 for _ in h)
    return {"files": len(files), "lines": total}

days, hours = collections.Counter(), collections.defaultdict(set)
for l in git("log", "--no-merges", "--format=%ct", "HEAD").split():
    t = dt.datetime.fromtimestamp(int(l), dt.timezone.utc)
    days[t.strftime("%Y-%m-%d")] += 1
    hours[t.strftime("%Y-%m-%d")].add(t.hour)

posts, posts_by_day = collections.Counter(), collections.Counter()
for f in sorted(os.listdir("docs/devlog")):
    if not f.endswith(".nim"): continue
    with open("docs/devlog/" + f, encoding="utf8") as h: first, second = h.readline(), h.readline()
    # the post that shows these numbers is not one of them
    if not first.startswith("## devlog:") or f == os.path.basename(here) + ".nim": continue
    posts[second.replace("## kind:", "").strip()] += 1
    day = dt.datetime.strptime(" ".join(first.split()[2:5]), "%d %b %Y")
    posts_by_day[day.strftime("%Y-%m-%d")] += 1

statuses = collections.Counter()
for f in os.listdir("docs/decisions"):
    if re.match(r"\d{4}-.*\.md$", f):
        with open("docs/decisions/" + f, encoding="utf8") as h:
            statuses[re.search(r"^status: *(\w+)", h.read(), re.M).group(1)] += 1

human = {k: collections.Counter() for k in ["kind", "weight", "about"]}
human_days, human_total, corrects, reverses = collections.Counter(), 0, 0, 0
for f in os.listdir("docs/data/human_decisions"):
    if not f.endswith(".yaml") or f == "classes.yaml": continue
    with open("docs/data/human_decisions/" + f, encoding="utf8") as h: text = h.read()
    for entry in re.split(r"^- ", text, flags=re.M)[1:]:
        at = re.match(r"at: *\"?([\d-]+)", entry)
        human_total += 1
        human_days[at.group(1)] += 1
        for k in human: human[k][re.search(rf"^  {k}: *\"?([\w ]+)", entry, re.M).group(1).strip()] += 1
        corrects += bool(re.search(r"^  corrects:", entry, re.M))
        reverses += bool(re.search(r"^  reverses:", entry, re.M))

road = json.load(open("docs/data/roadmap.json", encoding="utf8"))
steps = [s for p in road["phases"] for s in p["steps"]]
along = road["along"]["steps"]
by_old_title = collections.Counter(now["title"] for s in steps + along for now in sessions
                                   if s.get("owner") and s["owner"] in now["was"].split("; "))
coverage = json.load(open("docs/data/coverage.json", encoding="utf8"))["functions"]
save("repo.json", {
    "about": "What is in the repository at `head`. Written by collect.py.",
    "head": git("rev-parse", "--short", "HEAD").strip(),
    "commits": {"total": sum(days.values()), "by_day": dict(sorted(days.items())),
                "hours_by_day": {k: len(v) for k, v in sorted(hours.items())}},
    "nim": {d: count(d) for d in ["src", "tests", "tools", "docs", "examples", "guide", "formulas"]},
    "posts": {"total": sum(posts.values()), "kinds": dict(posts.most_common()),
              "by_day": dict(sorted(posts_by_day.items()))},
    "decisions": dict(statuses.most_common()),
    "human_decisions": {"total": human_total, "corrects": corrects, "reverses": reverses,
                        "by_day": dict(sorted(human_days.items())),
                        **{k: dict(v.most_common()) for k, v in human.items()}},
    "steps": {"done": sum(s["status"] == "done" for s in steps), "total": len(steps),
              "along_done": sum(s["status"] == "done" for s in along),
              "owned_by_an_old_title": dict(by_old_title.most_common())},
    "coverage": {"done": sum(f["status"] == "done" for f in coverage), "total": len(coverage)}})

# ---- the pull requests

if "--no-github" not in sys.argv:
    prs, page = [], 1
    while True:
        got = json.loads(subprocess.run(
            ["gh", "api", f"repos/pietroppeter/nimarray/pulls?state=all&per_page=100&page={page}"],
            capture_output=True, text=True, check=True).stdout)
        prs += [{"number": p["number"], "created": p["created_at"], "merged": p["merged_at"],
                 "closed": p["closed_at"]} for p in got if p["created_at"] < until]
        if len(got) < 100: break
        page += 1
    for p in prs:   # what happened after `until` is not in this count
        for key in ["merged", "closed"]:
            if p[key] and p[key] >= until: p[key] = None
    when = lambda s: dt.datetime.strptime(s, "%Y-%m-%dT%H:%M:%SZ")
    waits = [(when(p["merged"]) - when(p["created"])).total_seconds() / 60 for p in prs if p["merged"]]
    save("prs.json", {
        "about": "The pull requests of the repository. Written by collect.py.",
        "until": until, "total": len(prs), "merged": len(waits),
        "open": sorted(p["number"] for p in prs if not p["closed"]),
        "closed": sorted(p["number"] for p in prs if p["closed"] and not p["merged"]),
        "median_minutes_to_merge": round(statistics.median(waits)),
        "merged_by_day": dict(sorted(collections.Counter(p["merged"][:10] for p in prs if p["merged"]).items()))})
