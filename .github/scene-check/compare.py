from collections import Counter
from itertools import zip_longest
import math
from pathlib import Path
import sys
a, b = [Path(p) for p in sys.argv[1:]]
counts = Counter()
differences = Counter()
errors = {}
bad = []
for k, (p, q) in enumerate(zip_longest(a.open(), b.open()), 1):
    g, *x = p.split()
    h, *y = q.split()
    assert g == h and len(x) == len(y) and len(x) > 0, (k, p, q)
    values = [abs(float(m)-float(n)) for m,n in zip(x,y)]
    assert all(map(math.isfinite, values)), (k,p,q)
    counts[g] += 1
    diff = max(values)
    errors[g] = max(diff, errors.get(g, 0))
    differences[g] += bool(diff)
    if diff > (0 if g in ["face", "motion"] else 1e-4):
        if len(bad) < 4: print("out of tolerance", k, p, q)
        bad.append(k)
assert len(counts) == 7 and counts["face"] == 69168
print("row counts", dict(counts))
print("total", sum(counts.values()))
print("rows with any difference", dict(differences))
print("max absolute difference", errors)
assert not bad, len(bad)
