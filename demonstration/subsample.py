"""Subsampling used to build this dataset (2026-11-20, Python 3.13.5, standard library only).

Keeps a uniform random subset of reads, without replacement, in the original order.

    python3 subsample.py SRRxxxxxxxx.fastq.gz reads/<sample>/<sample>.fastq.gz 5000
"""
import gzip, random, sys

src, dst, n = sys.argv[1], sys.argv[2], int(sys.argv[3])
recs = []
f = gzip.open(src, 'rt')
while True:
    h = f.readline()
    if not h:
        break
    recs.append(h + f.readline() + f.readline() + f.readline())
random.seed(42)
keep = sorted(random.sample(range(len(recs)), min(n, len(recs))))
with gzip.open(dst, 'wt', compresslevel=6) as o:
    for i in keep:
        o.write(recs[i])
print(dst.split('/')[-2], len(recs), '->', len(keep))
