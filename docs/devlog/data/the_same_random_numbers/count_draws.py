# Counts which methods of NumPy's RandomState scikit-learn calls, and how often.
#
#     python3 count_draws.py scikit_learn-1.10.0.tar.gz > sklearn_draws.json
#
# It reads every .py and .pyx file of the source archive and counts the calls of a method of
# RandomState on a name that is a generator by scikit-learn's own habits (rng, random_state,
# rnd, ... and np.random itself). A call is counted where it is written, not where it runs:
# the count says what the code asks for, not how many numbers are drawn. Files under a tests
# folder are counted apart, since scikit-learn's tests are what the port will be checked with.
import json
import re
import sys
import tarfile

METHODS = """beta binomial bytes chisquare choice dirichlet exponential f gamma geometric
get_state gumbel hypergeometric laplace logistic lognormal logseries multinomial
multivariate_normal negative_binomial noncentral_chisquare noncentral_f normal pareto
permutation poisson power rand randint randn random random_integers random_sample rayleigh
seed set_state shuffle standard_cauchy standard_exponential standard_gamma standard_normal
standard_t tomaxint triangular uniform vonmises wald weibull zipf""".split()
NAMES = r"(?:rng|rnd|rs|prng|random_state|random_state_|rand_state|generator|random_instance|rng_\w+|\w+_rng|np\.random|numpy\.random|RandomState\([^()]*\))"
CALL = re.compile(r"(?<![\w.])" + NAMES + r"\.(" + "|".join(METHODS) + r")\(")

counts = {"library": {}, "tests": {}}
files = 0
with tarfile.open(sys.argv[1]) as tar:
    for member in tar:
        name = member.name
        if not (name.endswith(".py") or name.endswith(".pyx")) or "/sklearn/" not in name:
            continue
        if "/externals/" in name:
            continue
        files += 1
        where = "tests" if "/tests/" in name else "library"
        text = tar.extractfile(member).read().decode("utf-8", errors="replace")
        for found in CALL.finditer(text):
            method = found.group(1)
            counts[where][method] = counts[where].get(method, 0) + 1

rows = []
for method in METHODS:
    lib = counts["library"].get(method, 0)
    tests = counts["tests"].get(method, 0)
    if lib + tests > 0:
        rows.append({"method": method, "library": lib, "tests": tests})
rows.sort(key=lambda r: -(r["library"] + r["tests"]))
json.dump({"about": "Calls of RandomState's methods written in scikit-learn 1.10.0, by count_draws.py",
           "source": "scikit_learn-1.10.0.tar.gz from pypi.org", "files": files, "rows": rows},
          sys.stdout, indent=1)
print()
