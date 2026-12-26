# How scikit-learn uses SciPy's sparse tables: what it mentions, and which models accept one. Writes sparse.json. Run with the pinned scikit-learn installed.
import json, os, warnings
from uses import scan
from sklearn.utils import get_tags
from sklearn.utils.discovery import all_estimators
warnings.filterwarnings("ignore")

mentions = scan("sklearn", "scipy")
total = sum(sum(files.values()) for files in mentions.values())
sparse = {name: files for name, files in mentions.items() if name.startswith("scipy.sparse")}
ask = sum(sum(files.values()) for name, files in sparse.items() if name.endswith(".issparse") or name.endswith(".isspmatrix"))
accept, refuse, unknown = [], [], []
for name, cls in all_estimators():
    try: tags = get_tags(cls())
    except Exception:           # it cannot be made without arguments
        unknown.append(name)
        continue
    (accept if tags.input_tags.sparse else refuse).append(name)
out = {"about": "scikit-learn's mentions of scipy.sparse, and the models that accept a sparse table; written by sparse.py",
       "mentions_of_scipy": total, "mentions_of_sparse": sum(sum(f.values()) for f in sparse.values()), "only_ask": ask,
       "accept": accept, "refuse": refuse, "not_made_by_default": unknown}
with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "sparse.json"), "w") as f: json.dump(out, f, indent=1)
print({k: (v if isinstance(v, int) else len(v)) for k, v in out.items() if k != "about"})
