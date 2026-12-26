# A piece of 60 by 60 of each of the tables, for the picture at the top: where the numbers are that are not zero. Run as corners.py <the folder of export.py>. Writes corners.json.
import json, os, sys
import numpy as np, scipy.sparse as sp
from system import table, whole
HERE = os.path.dirname(os.path.abspath(__file__)); FROM = sys.argv[1]
def read(name):
    size = np.fromfile(os.path.join(FROM, name + ".size"), "<i8"); get = lambda part, kind: np.fromfile(os.path.join(FROM, name + "." + part), kind)
    return sp.csr_array((get("numbers", "<f8"), get("places", "<i4"), get("starts", "<i4")), shape=tuple(size[:2]))
def spots(S): S = sp.coo_array(S); return sorted([int(i), int(j)] for i, j, v in zip(*S.coords, S.data) if v)
words = read("words"); stays = read("stays")
common = np.argsort(-np.diff(words.tocsc().indptr), kind="stable")          # from the commonest word to the rarest
out = {"about": "A piece of 60 by 60 of each table; written by corners.py",
       "words": spots(words.tocsc()[:, common[np.linspace(0, len(common) - 1, 60).astype(int)]].tocsr()[:60]),
       "stays": spots(stays[:60].tocsc()[:, :60]), "photo": spots(table(whole[:20, :20])[:60].tocsc()[:, :60])}
json.dump(out, open(os.path.join(HERE, "corners.json"), "w")); print({k: len(v) for k, v in out.items()})
