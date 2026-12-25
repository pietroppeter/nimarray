# Counts, in the lecture as jsoftware.com serves it, how many lists of integers there are and how
# many of them are made to start from zero (`¯1+⍳`), and writes counts.json.
#   python3 count.py
import html, json, pathlib, re, urllib.request

url = "https://www.jsoftware.com/papers/tot1.htm"
page = urllib.request.urlopen(url).read().decode("utf-8")
text = html.unescape(re.sub(r"<[^>]+>", "", page)).replace("\xa0", " ")
counts = {
    "about": "How often the lecture of 1979 writes a list of integers, and how often it moves the list to start from zero. Written by count.py.",
    "source": url,
    "lists": text.count("⍳"),
    "from_zero": text.count("¯1+⍳"),
}
here = pathlib.Path(__file__).parent
(here / "counts.json").write_text(json.dumps(counts, ensure_ascii=False, indent=2) + "\n")
print(counts["from_zero"], "of", counts["lists"])
