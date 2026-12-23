# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""Does NumPy return the same values on every machine? Asks the same NumPy the referee's cases
three times, each time allowed fewer of the processor's instruction sets, and counts the values
that change. Writes machines.json beside this file, for the post *The referee*.

    uv run docs/devlog/data/the_referee/machines.py

NumPy picks its loops when it is imported, from what the processor has; the environment
variable NPY_DISABLE_CPU_FEATURES takes features away, which is how one machine stands in for
three. It needs a processor with AVX-512 to show the three.
"""
import json
import os
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[3]

CHILD = """
import sys, json
sys.path.insert(0, sys.argv[1])
import numpy as np, reference
from numpy._core._multiarray_umath import __cpu_features__ as feats
cases = reference.build().by_function
print(json.dumps({"features": sorted(k for k, v in feats.items() if v), "cases": cases}))
"""

AVX512 = ["AVX512F", "AVX512CD", "AVX512VL", "AVX512BW", "AVX512DQ", "AVX512_SKX", "AVX512_CLX",
          "AVX512_CNL", "AVX512_ICL", "AVX512_SPR", "AVX512VNNI", "AVX512IFMA", "AVX512VBMI",
          "AVX512VBMI2", "AVX512BITALG", "AVX512VPOPCNTDQ", "AVX512FP16", "AVX512BF16",
          "X86_V4"]
AVX2 = ["AVX2", "FMA3", "X86_V3"]

MACHINES = [
    ("with AVX-512", []),
    ("with AVX2, no AVX-512", AVX512),
    ("with neither", AVX512 + AVX2),
]


def run(disabled):
    env = dict(os.environ)
    env["NPY_DISABLE_CPU_FEATURES"] = " ".join(disabled)
    out = subprocess.run([sys.executable, "-W", "ignore", "-c", CHILD, str(ROOT / "tools")],
                         env=env, capture_output=True, text=True, check=True).stdout
    return json.loads(out.strip().splitlines()[-1])


def outs(lines):
    """(label, dtype, tokens) of every `out` line."""
    label = ""
    for line in lines:
        if line.startswith("case "):
            label = line.split()[1]
        elif line.startswith("out "):
            words = line.split()
            yield label, words[1], words[4:]


def ordinal(token):
    """Where a float sits on the line of floats, from the hexadecimal of its bits."""
    bits = int(token, 16)
    sign = 1 << (len(token) * 4 - 1)
    return -(bits - sign) if bits & sign else bits


def is_nan(token):
    """A NaN: every bit of the exponent set, and a mantissa that is not zero. Its sign and its
    payload are bits too, and they do change between machines; the referee does not look at them."""
    bits = int(token, 16)
    width = len(token) * 4
    mant = 52 if width == 64 else 23
    return (bits >> mant) & ((1 << (width - mant - 1)) - 1) == (1 << (width - mant - 1)) - 1 and bits & ((1 << mant) - 1) != 0


def main():
    runs = [(name, run(disabled)) for name, disabled in MACHINES]
    base_name, base = runs[0]
    if not any(f.startswith("AVX512") for f in base["features"]):
        print("ERROR this processor has no AVX-512: the comparison needs one")
        return 1
    rows = []
    for function in sorted(base["cases"]):
        per_dtype = {}
        for name, other in runs[1:]:
            for (label, dtype, a), (_, _, b) in zip(outs(base["cases"][function]), outs(other["cases"][function])):
                key = (dtype, name)
                total, changed, far, nans = per_dtype.get(key, (0, 0, 0, 0))
                for x, y in zip(a, b):
                    total += 1
                    if x != y and not (is_nan(x) and is_nan(y)):
                        changed += 1
                        if dtype.startswith("float"):
                            far = max(far, abs(ordinal(x) - ordinal(y)))
                        else:
                            far = max(far, 1)
                    elif x != y:
                        nans += 1
                per_dtype[key] = (total, changed, far, nans)
        for (dtype, name), (total, changed, far, nans) in sorted(per_dtype.items()):
            rows.append({"function": function, "dtype": dtype, "machine": name, "values": total,
                         "changed": changed, "max_ulp": far, "nan_bits_changed": nans})
    import numpy as np
    result = {
        "about": "The referee's cases asked to one NumPy three times, with fewer instruction sets each time "
                 "(NPY_DISABLE_CPU_FEATURES); each row compares with the first. Written by machines.py.",
        "numpy": np.__version__,
        "baseline": base_name,
        "machines": [name for name, _ in MACHINES],
        "rows": rows,
    }
    (HERE / "machines.json").write_text(json.dumps(result, indent=1) + "\n")
    moved = [r for r in rows if r["changed"]]
    print("  NaNs whose sign or payload changes:", sum(r["nan_bits_changed"] for r in rows))
    print(f"machines: {len(rows)} rows, {len(moved)} with values that change")
    for r in moved:
        print(f"  {r['function']} {r['dtype']} {r['machine']}: {r['changed']} of {r['values']}, up to {r['max_ulp']} ulp")
    return 0


if __name__ == "__main__":
    sys.exit(main())
