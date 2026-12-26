# HDBSCAN on the words of models.py, sparse and full, with each way of searching: how many clusters it finds, and how many messages are in none. Writes clusters.json.
import json, os, warnings
from sklearn.cluster import HDBSCAN
from sklearn.datasets import fetch_20newsgroups
from sklearn.feature_extraction.text import TfidfVectorizer
warnings.filterwarnings("ignore")
HERE = os.path.dirname(os.path.abspath(__file__))
d = fetch_20newsgroups(subset="train", remove=("headers", "footers", "quotes"), categories=["sci.med", "sci.space", "rec.autos", "sci.crypt"])
S = TfidfVectorizer(max_features=4000).fit_transform(d.data[:1500]); F = S.toarray()
def found(X, way): l = HDBSCAN(algorithm=way, copy=True).fit(X).labels_; return {"clusters": len(set(l.tolist()) - {-1}), "in_none": int((l == -1).sum())}
out = {"about": "HDBSCAN on the same table, sparse and full; written by clusters.py", "sparse": found(S, "auto"), "full": found(F, "auto"), "full_by_brute_force": found(F, "brute")}
print(out); json.dump(out, open(os.path.join(HERE, "clusters.json"), "w"), indent=1)
