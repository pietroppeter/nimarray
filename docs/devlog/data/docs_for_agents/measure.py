# Measures what the built site gives a reader that is a program: for every page, the bytes of
# its HTML, the characters of its text once tags, scripts, styles and drawings are removed, and
# which of the files and links an agent looks for are there. Writes site.json.
#   nim r docs/all.nim && python3 docs/devlog/data/docs_for_agents/measure.py
import json, os, re, sys
from html.parser import HTMLParser

here = os.path.dirname(os.path.abspath(__file__))
docs = os.path.normpath(os.path.join(here, "..", "..", ".."))

class Text(HTMLParser):
    skip = ("script", "style", "svg", "template")
    def __init__(self):
        super().__init__()
        self.depth, self.out, self.links, self.metas = 0, [], [], {}
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag in self.skip: self.depth += 1
        if tag == "link": self.links.append(a)
        if tag == "meta" and "name" in a: self.metas[a["name"]] = a.get("content", "")
    def handle_endtag(self, tag):
        if tag in self.skip and self.depth: self.depth -= 1
    def handle_data(self, data):
        if not self.depth: self.out.append(data)

pages = []
for root, _, files in os.walk(docs):
    if "index.html" not in files: continue
    if root.endswith("docs-for-agents"): continue   # this post: it measures the site it was written about
    path = os.path.join(root, "index.html")
    html = open(path, encoding="utf-8").read()
    p = Text(); p.feed(html)
    text = re.sub(r"\s+", " ", " ".join(p.out)).strip()
    rel = os.path.relpath(root, docs).replace(os.sep, "/")
    pages.append({
        "page": "" if rel == "." else rel + "/",
        "html_bytes": len(html.encode("utf-8")),
        "text_chars": len(text),
        "description": bool(p.metas.get("description")),
        "markdown_link": any(l.get("rel") == "alternate" and l.get("type") == "text/markdown" for l in p.links),
        "llms_link": any(l.get("rel") == "describedby" for l in p.links),
    })
pages.sort(key=lambda r: -r["text_chars"])

def has(name): return os.path.exists(os.path.join(docs, name))
site = {
    "about": "What the built site of nimarray gives a program that reads it, measured by measure.py on the pages of 24 December 2026, this post left out.",
    "pages": pages,
    "count": len(pages),
    "html_bytes": sum(r["html_bytes"] for r in pages),
    "text_chars": sum(r["text_chars"] for r in pages),
    "files": {name: has(name) for name in
              ["llms.txt", "llms-full.txt", "sitemap.xml", "robots.txt", "api.md", "api.json",
               "skill.md", ".well-known/agent-skills/index.json", "search.json"]},
    "markdown_pages": sum(1 for root, _, fs in os.walk(docs) for f in fs
                          if f == "index.md" and "index.html" in fs),
}
json.dump(site, open(os.path.join(here, "site.json"), "w"), indent=1)
print(site["count"], "pages,", site["html_bytes"], "bytes of HTML,", site["text_chars"], "characters of text")
