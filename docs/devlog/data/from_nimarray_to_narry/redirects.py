#!/usr/bin/env python3
# Pages for the old address of the site, each of which sends its reader to the new one. GitHub redirects a repository that
# changed its name, but not its site.
#
#   python3 redirects.py docs OUT     after building the pages: OUT is what the repository pietroppeter.github.io would
#                                     hold, a folder nimarray/ with a page for every page of the site, and a 404.html for the rest
import html, os, sys

site, out = sys.argv[1:]
new = "https://pietroppeter.github.io/narry/"
script = """<script>var p = location.pathname; if (p.indexOf("/nimarray/") === 0)
location.replace("/narry/" + p.slice(10) + location.search + location.hash);</script>"""


def page(address, refresh):
    a = html.escape(address)
    return f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>nimarray is now narry</title><link rel="canonical" href="{a}">
{script}
{f'<meta http-equiv="refresh" content="1; url={a}">' if refresh else ''}</head>
<body><p>nimarray is now called narry, and this page is at <a href="{a}">{a}</a>.</p></body></html>
"""


def write(path, text):
    path = os.path.join(out, path)
    os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
    with open(path, "w") as f: f.write(text)


n = 0
for folder, _, files in os.walk(site):
    for name in files:
        if name.endswith(".html"):
            path = os.path.relpath(os.path.join(folder, name), site)
            write("nimarray/" + path, page(new + path.removesuffix("index.html"), True))
            n += 1
write("404.html", page(new, False).replace("nimarray is now called narry, and this page is at", "There is no page here. If you came for nimarray, it is now called narry:"))
write(".nojekyll", "")
print(f"{n} pages, and 404.html")
