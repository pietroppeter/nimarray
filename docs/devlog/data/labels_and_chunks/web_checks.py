# Asks two web pages what the post Labels and chunks says about them, and writes web_checks.txt
# as lines `question | answer`: the implementations Zarr's site lists, and in which versions of
# PyTorch's documentation the page on named tensors exists, and whether its source still
# defines two of the methods that page describes. Run: python3 web_checks.py
import html, os, re, urllib.request

here = os.path.dirname(os.path.abspath(__file__))


def page(url):
    try:
        with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "curl/8"}), timeout=30) as r:
            return r.status, r.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as e:
        return e.code, ""


def text(body):
    body = re.sub(r"<script.*?</script>|<style.*?</style>", "", body, flags=re.S)
    return re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", " ", body)))


out = []
_, body = page("https://zarr.dev/implementations/")
t = text(body)
languages = re.search(r"libraries in (.*?)\. Pick", t).group(1)
out.append("zarr languages | " + languages)
out.append("zarr language count | %d" % len(re.split(r", and |, ", languages)))
listed = t[t.index("Learn more") + len("Learn more"):t.index("Contributing")]
listed = listed.replace("Community implementations", "")
entries = re.findall(r"(\S.*?)((?: v[23])+)(?= |$)", listed.strip())
v3 = [e for e in entries if "v3" in e[1]]
out.append("zarr implementations | %d" % len(entries))
out.append("zarr implementations reading v3 | %d" % len(v3))
out.append("zarr implementations list | " + "; ".join(e[0].strip() + e[1] for e in entries))

found = []
for version in ["1.2.0", "1.3.0", "2.5", "2.10", "2.11", "2.12", "2.13", "2.14", "stable", "main"]:
    status, body = page("https://docs.pytorch.org/docs/%s/named_tensor.html" % version)
    found.append("%s %s" % (version, "yes" if status == 200 else "no (%d)" % status))
    if status == 200:
        last, warning = version, re.search(r"The named tensor API is (.*?) and subject to change", text(body))
        lacks = re.search(r"We do not yet support the following that is not covered by the link: (.*?)\. ", text(body))
        modules = "NN modules are currently unsupported" in text(body)
out.append("pytorch named tensor page | " + ", ".join(found))
out.append("pytorch last version with the page | " + last)
out.append("pytorch says there it does not support | %s%s" % (lacks.group(1), "; NN modules" if modules else ""))
out.append("pytorch warning there | The named tensor API is %s and subject to change." % warning.group(1))

for tag in ["v2.5.0", "v2.12.0", "main"]:
    _, body = page("https://raw.githubusercontent.com/pytorch/pytorch/%s/torch/_tensor.py" % tag)
    assert body, tag
    out.append("pytorch %s torch/_tensor.py defines refine_names and align_to | %s"
               % (tag, "yes" if "def refine_names" in body and "def align_to" in body else "no"))

with open(os.path.join(here, "web_checks.txt"), "w") as fh:
    fh.write("\n".join(out) + "\n")
