# Sketches what the site could serve an agent, from what the repository already has, to size the
# options: an llms.txt (llms-sketch.txt) and the Reference as Markdown (its first names are in
# api-excerpt.md, its size in sizes.json). Nothing here is published: it is a sketch for the post.
#   nim r tools/apidoc.nim > /tmp/api.json && python3 docs/devlog/data/docs_for_agents/sketch.py /tmp/api.json
import json, os, re, sys

here = os.path.dirname(os.path.abspath(__file__))
repo = os.path.normpath(os.path.join(here, "..", "..", "..", ".."))
api = json.load(open(sys.argv[1]))
site = "https://pietroppeter.github.io/nimarray/"

def first_sentence(doc):
    para = doc.split("\n\n")[0].replace("\n", " ").strip()
    m = re.match(r"(.+?[.:])(\s|$)", para)
    return (m.group(1) if m else para).rstrip(":")

# ---- the Reference as Markdown: an index of one line per name, then every name in full
index, body, names, examples, modules = [], [], 0, 0, {}
for mod in api:
    if not mod["symbols"]: continue
    start = len("".join(body))
    body.append(f"\n# {mod['name']}\n\n{mod['doc'].strip()}\n")
    index.append(f"\n## {mod['name']}\n")
    for s in mod["symbols"]:
        names += 1
        examples += len(s["examples"])
        index.append(f"- `{s['name']}` ({s['kind']}): {first_sentence(s['doc'])}")
        sigs = "\n".join(s["signatures"])
        body.append(f"\n## {s['name']}\n\n```nim\n{sigs}\n```\n\n{s['doc'].strip()}\n")
    modules[mod["name"]] = len("".join(body)) - start
api_md = "# nimarray: reference\n\nEvery exported name. An index first, one line per name; then each name with its signatures, its doc comment and an example with what it prints.\n" + "\n".join(index) + "\n" + "".join(body)
index_md = "\n".join(index)
fn = [m for m in api if m["name"] == "nimarray/functions"][0]
excerpt = "# nimarray: reference (an excerpt of the sketch: three names of nimarray/functions)\n" + "".join(
    f"\n## {s['name']}\n\n```nim\n" + "\n".join(s["signatures"]) + f"\n```\n\n{s['doc'].strip()}\n"
    for s in fn["symbols"] if s["name"] in ("add", "sum", "matmul"))
open(os.path.join(here, "api-excerpt.md"), "w").write(excerpt)

# ---- an llms.txt, in the format of the proposal's v2.1 (a Base URL line, relative links)
posts = []
for f in sorted(os.listdir(os.path.join(repo, "docs", "devlog"))):
    if not f.endswith(".nim") or f == "index.nim": continue
    lines = open(os.path.join(repo, "docs", "devlog", f)).read().splitlines()
    if not lines[0].startswith("## devlog:"): continue
    stamp, title, lede = [p.strip() for p in lines[0][len("## devlog:"):].split("|", 2)]
    kind = lines[1].split(":", 1)[1].strip()
    posts.append((stamp, kind, title, lede, f[:-4].replace("_", "-")))
pin = dict(l.split("=", 1) for l in open(os.path.join(repo, "reference", "PIN")).read().splitlines()
           if "=" in l and not l.startswith("#"))
llms = f"""# nimarray

> An array for Nim: one array type whose element type and backend are values, the functions of
> the Python Array API standard, and a reference implementation on a CPU. One source for Nim 2.4
> and for Nimony; it also runs on Nim's JavaScript backend. Early work: not released yet.

Base URL: {site}

Names are the standard's in camelCase (`unique_values` is `uniqueValues`). NumPy says the values:
where nimarray and NumPy disagree, nimarray is wrong. Brackets follow Nim (`a[1..2]` includes
both ends, `^1` is the last, `_` is a whole axis).

## Use it

Start here to write a program with nimarray.

- [Reference, Markdown](api.md): every exported name with its signatures, its doc comment and an example with what it prints; an index of one line per name at the top
- [Reference, JSON](api.json): the same as data
- [Coverage map, JSON](data/coverage.json): every function of the standard and whether nimarray has it

## How it is designed

- [Decisions](decisions/index.md): every choice a later session could make another way
- [Nim 2 and Nimony](two-compilers/index.md): what differs between the two compilers
- [Roadmap, JSON](data/roadmap.json): the phases and their steps, with who works on each

## Posts

Each step, explained, with the code and the reasons.

"""
for stamp, kind, title, lede, slug in posts:
    llms += f"- [{title}](devlog/{slug}/index.md): {kind}. {lede}\n"
llms += "\n## Build it\n\n- [For agents building nimarray](https://raw.githubusercontent.com/pietroppeter/nimarray/main/AGENTS.md): the working rules of the repository\n"
open(os.path.join(here, "llms-sketch.txt"), "w").write(llms)

sizes = {
    "about": "Sizes of the sketches written by sketch.py, in characters, from the source at 912cc33.",
    "names": names, "examples": examples,
    "api_md_chars": len(api_md), "api_index_chars": len(index_md),
    "api_md_modules": modules,
    "api_json_chars": os.path.getsize(sys.argv[1]),
    "llms_txt_chars": len(llms), "llms_txt_links": llms.count("]("),
    "posts": len(posts),
}
json.dump(sizes, open(os.path.join(here, "sizes.json"), "w"), indent=1)
print(sizes)
