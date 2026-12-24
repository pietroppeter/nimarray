# Asks PyPI for the first file ever uploaded of each array library the post names, and writes
# first_uploads.json. A first upload is not a first release: NumPy 1.0 came out on
# 25 October 2006 and reached PyPI on 2 December; PyTorch was public for almost two years
# before `torch` was on PyPI. The post uses these dates only where it says so.
#
#   python3 first_uploads.py > first_uploads.json
import json, urllib.request

packages = ["numpy", "Theano", "numba", "dask", "autograd", "chainer", "tensorflow", "cupy",
            "sparse", "mxnet", "torch", "jax", "array-api-compat", "mlx", "array-api-strict", "ndonnx"]
out = []
for name in packages:
    with urllib.request.urlopen(f"https://pypi.org/pypi/{name}/json") as r:
        data = json.load(r)
    uploads = [(min(f["upload_time"] for f in files), version)
               for version, files in data["releases"].items() if files]
    when, version = min(uploads)
    out.append({"package": name, "first_upload": when[:10], "version": version})
out.sort(key=lambda p: p["first_upload"])
print(json.dumps({
    "about": "The first upload to PyPI of each array library the post names, asked by "
             "first_uploads.py on 24 December 2026.",
    "source": "https://pypi.org/pypi/<package>/json",
    "packages": out}, indent=1))
