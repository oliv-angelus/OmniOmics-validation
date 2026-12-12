"""Where are the SIGMA assemblies' mismatches against Zymo's E. coli reference?

Inputs (copied from the QUAST run in results/quast_vs_reference_report.tsv,
contigs_reports/minimap_output/): <assembly>.used_snps (one line per mismatch
or indel: reference, contig, reference position, reference base, assembly base,
contig position) and short_only.coords.filtered (aligned reference intervals of
the short-only assembly).
Usage: python3 mismatch_locations.py quast_mismatches > mismatch_locations.tsv
"""
import collections, os, sys

d = sys.argv[1]

def load(name):
    mm = set()
    for line in open(os.path.join(d, name + ".used_snps")):
        r = line.rstrip("\n").split("\t")
        if "." not in (r[3], r[4]):  # mismatches only; '.' marks an indel
            mm.add((r[0], int(r[2]), r[3], r[4]))
    return mm

intervals = []
for line in open(os.path.join(d, "short_only.coords.filtered")):
    f = line.split()
    ref = next(x for x in f if x.startswith("Escherichia"))
    a, b = int(f[0]), int(f[1])
    intervals.append((ref, min(a, b), max(a, b)))

def covered_by_short(ref, pos):
    return any(r == ref and a <= pos <= b for r, a, b in intervals)

ont, pb, sh = load("ont_hybrid"), load("pacbio_b1109"), load("short_only")
both = ont & pb
hyb_only = both - sh
rows = [
    ("mismatches_ont_hybrid", len(ont)),
    ("mismatches_pacbio_hybrid", len(pb)),
    ("mismatches_short_only", len(sh)),
    ("shared_by_both_hybrids", len(both)),
    ("only_ont_hybrid", len(ont - pb)),
    ("only_pacbio_hybrid", len(pb - ont)),
    ("short_only_also_in_both_hybrids", len(sh & both)),
    ("in_both_hybrids_not_in_short_only", len(hyb_only)),
    ("of_these_inside_short_only_aligned_regions",
     sum(covered_by_short(r, p) for r, p, _, _ in hyb_only)),
]
chrom = sorted(p for r, p, _, _ in both if "chromosome" in r)
win = collections.Counter(p // 10000 for p in chrom)
top = win.most_common(8)
rows += [
    ("shared_on_chromosome", len(chrom)),
    ("shared_on_plasmid", len(both) - len(chrom)),
    ("chromosome_10kb_windows_with_shared_mismatch", len(win)),
    ("share_in_8_densest_10kb_windows", round(sum(n for _, n in top) / len(chrom), 2)),
    ("8_densest_windows_start_kb:count",
     ";".join(f"{k * 10}:{n}" for k, n in top)),
]
print("metric\tvalue")
for k, v in rows:
    print(f"{k}\t{v}")
