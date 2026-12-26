# Asks npm and ecosyste.ms about each array library of JavaScript: its last release, its
# downloads over the years, how many packages depend on it and which ones, and writes
# npm.json. Run with `python3 collect.py` (needs registry.npmjs.org, api.npmjs.org and
# packages.ecosyste.ms). A dependent is checked against the latest version of its own
# package.json, so that one that left years ago is told apart from one that depends today.
import json
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

HERE = Path(__file__).parent
AGENT = "array-library-survey/1.0 (research script)"

LIBRARIES = [
    "ndarray", "ndarray-ops", "cwise", "numjs", "@d4c/numjs", "numpy-ts", "@stdlib/ndarray",
    "@stdlib/stdlib", "mathjs", "ml-matrix", "numeric", "vectorious", "@tensorflow/tfjs",
    "@tensorflow/tfjs-core", "onnxruntime-web", "@huggingface/transformers", "@jax-js/jax",
    "gpu.js", "pyodide", "apache-arrow", "zarrita", "gl-matrix",
]
YEARS = list(range(2015, 2027))
TOP = 12


def get(url, tries=4):
    for attempt in range(tries):
        try:
            request = urllib.request.Request(url, headers={"User-Agent": AGENT})
            with urllib.request.urlopen(request, timeout=60) as answer:
                return json.load(answer)
        except Exception as error:  # a slow answer, or too many requests
            if attempt == tries - 1:
                print("ERROR", url, error, file=sys.stderr)
                return None
            time.sleep(3 * (attempt + 1))


def quoted(name):
    return urllib.parse.quote(name, safe="@")


def latest(name):
    return get(f"https://registry.npmjs.org/{quoted(name)}/latest") or {}


def how(dependent, library):
    "Where the latest version of `dependent` names `library`."
    manifest = latest(dependent)
    for kind in ["dependencies", "peerDependencies", "optionalDependencies", "devDependencies"]:
        if library in (manifest.get(kind) or {}):
            return kind
    return "not in its latest version"


def december(name, year):
    answer = get(f"https://api.npmjs.org/downloads/point/{year}-12-01:{year}-12-25/{quoted(name)}")
    return (answer or {}).get("downloads", 0)


def main():
    out = {"asked": time.strftime("%Y-%m-%d", time.gmtime()), "libraries": []}
    for name in LIBRARIES:
        manifest = latest(name)
        whole = get(f"https://registry.npmjs.org/{quoted(name)}") or {}
        times = whole.get("time", {})
        eco = get(f"https://packages.ecosyste.ms/api/v1/registries/npmjs.org/packages/{urllib.parse.quote(name, safe='')}") or {}
        found = get("https://packages.ecosyste.ms/api/v1/registries/npmjs.org/packages/"
                    f"{urllib.parse.quote(name, safe='')}/dependent_packages?per_page=40&sort=downloads&order=desc") or []
        dependents = []
        for package in found:
            if package["name"] == name or package["name"].startswith(name.split("/")[0] + "/") and "/" in name:
                continue  # a library's own family is not a user of it
            kind = how(package["name"], name)
            dependents.append({
                "name": package["name"],
                "monthly": package.get("downloads") or 0,
                "how": kind,
                "what": (package.get("description") or "").strip()[:140],
                "repository": package.get("repository_url") or "",
            })
            if len([d for d in dependents if d["how"] in ("dependencies", "peerDependencies")]) >= TOP:
                break
        entry = {
            "name": name,
            "version": manifest.get("version", ""),
            "released": times.get(manifest.get("version", ""), "")[:10],
            "first": times.get("created", "")[:10],
            "license": manifest.get("license", ""),
            "dependencies": sorted((manifest.get("dependencies") or {}).keys()),
            "repository": (eco.get("repository_url") or ""),
            "dependentPackages": eco.get("dependent_packages_count") or 0,
            "dependentRepositories": eco.get("dependent_repos_count") or 0,
            "decembers": {str(year): december(name, year) for year in YEARS},
            "dependents": dependents,
        }
        out["libraries"].append(entry)
        print(name, entry["version"], entry["released"], entry["dependentPackages"],
              entry["decembers"]["2026"], [d["name"] for d in dependents if d["how"] == "dependencies"][:6])
    (HERE / "npm.json").write_text(json.dumps(out, indent=1) + "\n")


main()
