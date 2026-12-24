# Counts the commits of NumPy's own history, month by month, for 2005 and 2006: all of them,
# and those whose author is Travis Oliphant. Writes commits.json, which the post reads.
#
#   git clone --filter=blob:none --no-checkout https://github.com/numpy/numpy.git
#   python3 commits.py path/to/numpy > commits.json
#
# NumPy's repository holds the history of the Subversion repository it came from, so the
# commits of 2005, when the package was still called scipy core, are in it.
import json, subprocess, sys
from collections import Counter

repo = sys.argv[1]

def git(*args):
    return subprocess.run(["git", "-C", repo, *args], capture_output=True, text=True, check=True).stdout

head = git("rev-parse", "HEAD").strip()
everyone, oliphant, per_year = Counter(), Counter(), Counter()
for line in git("log", "--no-merges", "--format=%ad|%an", "--date=format:%Y-%m").splitlines():
    month, author = line.split("|", 1)
    if "Oliphant" in author:
        per_year[month[:4]] += 1
    if month[:4] in ("2005", "2006"):
        everyone[month] += 1
        if "Oliphant" in author:
            oliphant[month] += 1

months = [f"{y}-{m:02d}" for y in (2005, 2006) for m in range(1, 13)]
print(json.dumps({
    "about": "Commits in NumPy's repository per month of 2005 and 2006 (all authors, and Travis "
             "Oliphant), and his commits per year, counted by commits.py without merge commits.",
    "repository": "https://github.com/numpy/numpy",
    "head": head,
    "months": [{"month": m, "all": everyone[m], "oliphant": oliphant[m]} for m in months],
    "oliphant_per_year": dict(sorted(per_year.items())),
}, indent=1))
