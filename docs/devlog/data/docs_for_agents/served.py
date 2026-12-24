# Asks two sites built with Great Docs for the files they serve to agents, and writes their
# sizes to served.json: what a reader that is a program really gets, on the day of the post.
#   python3 docs/devlog/data/docs_for_agents/served.py
import json, os, urllib.request

here = os.path.dirname(os.path.abspath(__file__))
sites = {"Great Docs": "https://posit-dev.github.io/great-docs/",
         "Great Tables": "https://posit-dev.github.io/great-tables/"}
files = ["llms.txt", "llms-full.txt", "skill.md", ".well-known/agent-skills/index.json", "objects.inv"]

def get(url):
    with urllib.request.urlopen(url, timeout=60) as r: return r.read()

out = {"about": "Sizes in bytes of what two sites built with Great Docs serve to agents, fetched by served.py on 24 December 2026.", "sites": {}}
for name, base in sites.items():
    row = {"url": base}
    for f in files:
        try: row[f] = len(get(base + f))
        except Exception: row[f] = 0
    text = get(base + "llms.txt").decode("utf-8")
    row["llms_links"] = text.count("](")
    row["llms_links_md"] = text.count(".md)") + text.count(".md#")
    row["skills"] = len(json.loads(get(base + ".well-known/agent-skills/index.json"))["skills"])
    out["sites"][name] = row
page = "https://posit-dev.github.io/great-docs/user-guide/llms-txt"
html = get(page + ".html")
out["page"] = {"url": page + ".html", "html": len(html), "markdown": len(get(page + ".md")),
               "names_its_markdown": b'rel="alternate" type="text/markdown"' in html}
json.dump(out, open(os.path.join(here, "served.json"), "w"), indent=1)
print(json.dumps(out, indent=1))
