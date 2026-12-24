# /// script
# requires-python = ">=3.11"
# dependencies = ["zarr>=3.1", "numpy"]
# ///
# Checks the toy of the post Labels and chunks against zarr-python, the reference library:
# reads the store that zarrtoy.nim wrote (the folder given), and then asks zarr-python to
# write the same array its own way, to see what a reader of ordinary stores must decode.
# Writes check_zarr.txt as lines `question | answer`. Run: uv run check_zarr.py FOLDER
import json, os, sys, tempfile
import numpy as np
import zarr

here = os.path.dirname(os.path.abspath(__file__))
out = ["zarr-python version | " + zarr.__version__]

toy = zarr.open_array(sys.argv[1], mode="r")
expected = (np.arange(6)[:, None] * 10 + np.arange(4)[None, :]).astype("float32")
out.append("reads the toy's store | " + ("yes, every value as written" if np.array_equal(toy[:], expected) else "NO"))
out.append("shape, chunks, type it sees | %s, %s, %s" % (toy.shape, toy.chunks, toy.dtype))
out.append("dimension names it sees | " + ", ".join(toy.metadata.dimension_names))

own = os.path.join(tempfile.mkdtemp(), "own.zarr")
z = zarr.create_array(own, shape=(6, 4), chunks=(3, 2), dtype="float32", dimension_names=["time", "city"])
z[:] = expected
meta = json.load(open(os.path.join(own, "zarr.json")))
out.append("format zarr-python writes by default | %d" % meta["zarr_format"])
out.append("codecs zarr-python writes by default | " + ", ".join(c["name"] for c in meta["codecs"]))
out.append("its codecs in full | " + json.dumps(meta["codecs"]))

with open(os.path.join(here, "check_zarr.txt"), "w") as fh:
    fh.write("\n".join(out) + "\n")
