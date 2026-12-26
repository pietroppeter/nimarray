#!/usr/bin/env python3
# The rename of nimarray to narry, as a program: run it on any commit that still says nimarray, and the
# same commit says narry. It needs only Python and git.
#
#   python3 rename.py                 rename the checkout in the current folder (nothing uncommitted), and write
#                                     counts.json beside this file
#   python3 rename.py --sync main     bring a branch across the rename: see `sync`
import json, os, re, subprocess, sys, tempfile
from collections import Counter

HERE = "docs/devlog/data/from_nimarray_to_narry/"
POST = "docs/devlog/from_nimarray_to_narry.nim"
NEW = {"nimarray": "narry", "Nimarray": "Narry", "NIMARRAY": "NARRY"}
NAME = re.compile("nimarray|Nimarray|NIMARRAY")

# History, which keeps the name it was written with: a file here is not opened.
HISTORY = [
    (r"docs/decisions/00\d\d-|docs/decisions/01(0\d|1[012])-", "decision records"),
    (r"docs/data/human_decisions/", "human decisions"),
    (r"docs/data/side_quests_gone\.json", "side quests that left"),
    (r".*\.(patch|diff)$", "patches for an old commit"),
    (re.escape(HERE) + "|" + re.escape(POST) + r"|docs/decisions/0113-", "this step"),
]
# Pieces of text that keep the old name wherever they are.
KEEP = re.compile("|".join([
    r"a[_-]gpu[_-]for[_-]nimarray|how[_-]small[_-]can[_-]nimarray[_-]get|nimarray[_-]for[_-]python",  # a post keeps its address
    r"\b0\d\d\d-[a-z0-9-]*nimarray[a-z0-9-]*",                                        # the address of a decision record
    r'"owner": "[^"]*"',                                                             # the title of a thread
    r'\["nimarray", "Nim"|name: "nimarray", dtype|grownTo\("nimarray"',                               # a snowflake: its name is its seed
    r"(?<=/blob/)[0-9a-f]{7,40}/[^ )\"]*",                                           # a file as it was at a commit
]))
# In what is dated, the versions that were released under the old name.
RELEASED = re.compile(KEEP.pattern + r"|nimarray 0\.1(\.\d)?\b")
DATED = re.compile(r"docs/devlog/|docs/data/roadmap\.json")


def git(*args, **kw):
    return subprocess.run(["git", *args], check=True, stdout=subprocess.PIPE, **kw).stdout.decode().rstrip("\n")


def renamed(text, keep):
    """The text with the new name, how many times it was written, and how many it was kept."""
    out, at, done = [], 0, 0
    def swap(piece):
        nonlocal done
        done += len(NAME.findall(piece))
        # the new name is three letters shorter: a column of text after it stays where it was
        piece = re.sub(r"((?:nimarray|Nimarray|NIMARRAY)[^ \n]*)(  +)(?=[^ \n])",
                       lambda m: m[1] + m[2] + "   " * len(NAME.findall(m[1])), piece)
        return NAME.sub(lambda m: NEW[m[0]], piece)
    for m in keep.finditer(text):
        out += [swap(text[at:m.start()]), m[0]]
        at = m.end()
    out.append(swap(text[at:]))
    result = "".join(out)
    return result, done, len(NAME.findall(result))


def rename():
    changed, lines, times, kept, areas, forms, links = [], 0, 0, Counter(), Counter(), Counter(), 0
    moved = []
    for path in git("ls-files").split("\n"):
        why = next((why for pattern, why in HISTORY if re.match(pattern, path)), None)
        with open(path, "rb") as f: raw = f.read()
        try: text = raw.decode()
        except UnicodeDecodeError: continue
        if why:
            if why != "this step": kept[why] += len(NAME.findall(text))
            continue
        # a released version's section of the changelog says what was released
        body, rest = text, ""
        if path == "CHANGELOG.md":
            cut = re.search(r"^## 0\.1\.2 ", text, re.M).start()
            body, rest = text[:cut], text[cut:]
            kept["releases"] += len(NAME.findall(rest))
        new, done, left = renamed(body, RELEASED if DATED.match(path) else KEEP)
        if left: kept["addresses of posts, titles of threads, releases, a snowflake"] += left
        if done:
            changed.append(path)
            times += done
            lines += sum(a != b for a, b in zip(body.split("\n"), new.split("\n")))
            links += len(re.findall(r"pietroppeter(?:\.github\.io)?/narry", new))
            forms.update(re.findall(r"\w*(?:nimarray|Nimarray|NIMARRAY)\w*", KEEP.sub("", body)))
            areas["/".join(path.split("/")[:2]) if path.startswith(("docs/", "reference/")) else path.split("/")[0]] += done
            with open(path, "wb") as f: f.write((new + rest).encode())
        # the file itself: the folders and the names, but for the address of a post
        to = renamed(path, KEEP)[0]
        if to != path: moved.append([path, to])
    for path, to in moved:
        os.makedirs(os.path.dirname(to) or ".", exist_ok=True)
        git("mv", path, to)
    git("add", "-A")
    return {"about": "What rename.py changed, and what it left.", "commit": git("rev-parse", "--short", "HEAD"),
            "files": len(changed), "allFiles": len(git("ls-files").split("\n")), "lines": lines, "times": times, "moved": len(moved), "links": links,
            "words": len(forms), "areas": dict(areas.most_common()), "kept": dict(kept.most_common())}


def tree(commit):
    """The files of a commit after the rename, as a git tree, made in a folder of its own. A commit that says narry stays as it is."""
    if subprocess.run(["git", "cat-file", "-e", commit + ":src/narry.nim"], stderr=subprocess.DEVNULL).returncode == 0:
        return git("rev-parse", commit + "^{tree}")
    script = os.path.abspath(__file__)
    with tempfile.TemporaryDirectory() as tmp:
        git("worktree", "add", "-q", "--detach", tmp + "/w", commit)
        try:
            subprocess.run([sys.executable, script, "--quiet"], cwd=tmp + "/w", check=True)
            return git("write-tree", cwd=tmp + "/w")
        finally:
            git("worktree", "remove", "--force", tmp + "/w")


def sync(main):
    """Merge `main`, which says narry, into a branch that says nimarray, or the other way round.

    A plain merge would meet the rename in every file. So both sides, and the commit they started from, are renamed
    first, and only then merged: what is left to solve is what the two really wrote in the same place."""
    base = git("merge-base", "HEAD", main)
    three = [tree(c) for c in (base, "HEAD", main)]
    commits = [git("commit-tree", t, "-m", "renamed") for t in three]
    p = subprocess.run(["git", "merge-tree", "--write-tree", "--merge-base", commits[0], commits[1], commits[2]],
                       stdout=subprocess.PIPE)
    out = p.stdout.decode().split("\n")
    head = git("commit-tree", out[0], "-p", "HEAD", "-p", main, "-m", "Merge main, across the rename to narry")
    git("reset", "-q", "--hard", head)
    if p.returncode: print("Merged with conflicts, marked in the files and committed so: solve them.\n" + "\n".join(out[1:]))
    else: print("Merged.")


if __name__ == "__main__":
    if git("status", "--porcelain", "-uno"): sys.exit("ERROR there are uncommitted changes")
    if "--sync" in sys.argv: sync(sys.argv[sys.argv.index("--sync") + 1])
    else:
        counts = rename()
        if "--quiet" not in sys.argv:
            with open(HERE + "counts.json", "w") as f: json.dump(counts, f, indent=1); f.write("\n")
            print(json.dumps(counts, indent=1))
