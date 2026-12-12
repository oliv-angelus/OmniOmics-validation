"""Deviation of each base-standard bacterium from the manufacturer's
theoretical 16S composition, with and without renormalization.

The MSPlus community is the ZymoBIOMICS standard (8 bacteria) plus 4 added
species, so the 8 base bacteria sum to less than 100% of the classified reads
(about 80%). The theoretical 16S shares (ZymoBIOMICS Microbial Community
Standard D6300 manual, Ver. 1.1.5, Table 1, "16S Only" column) describe the 8
bacteria alone and sum to 100%. Two comparisons are reported:
  raw           share of all classified reads vs theoretical
  renormalized  the 8 bacteria rescaled to sum to 100% vs theoretical
deviation = observed / theoretical - 1; within 2-fold = 0.5 <= ratio <= 2.

Usage: python3 deviation_vs_theoretical.py   (run from prism/results/)"""
import csv
import statistics

THEO = {r["target"]: float(r["theoretical_16S_only_pct"])
        for r in csv.DictReader(open("../ground_truth/zymo_16s_theoretical_composition.tsv"), delimiter="\t")}
# genus/species prefixes per target; GTDB-style vendor names included
KEYS = {
    "B.subtilis": ["Bacillus"], "E.faecalis": ["Enterococcus"], "E.coli": ["Escherichia", "Shigella"],
    "L.fermentum": ["Lactobacillus fermentum", "Limosilactobacillus"], "L.monocytogenes": ["Listeria"],
    "P.aeruginosa": ["Pseudomonas"], "S.enterica": ["Salmonella"], "S.aureus": ["Staphylococcus"],
}


def shares(path):
    out = {t: 0.0 for t in KEYS}
    for row in csv.DictReader(open(path), delimiter="\t"):
        if row.get("tax_id") in ("unmapped", "mapped_unclassified") or not row.get("abundance"):
            continue
        sp = (row.get("species") or "").replace("_", " ")
        for t, keys in KEYS.items():
            if any(sp.startswith(k) for k in keys):
                out[t] += float(row["abundance"]) * 100
    return out


SETS = {
    "PRISM": [f"raw_tool_outputs/MSPLUS_REP{r}_rel-abundance.tsv" for r in (1, 2, 3)],
    "ONT vendor": [f"../ground_truth/ONT_official_emu_MSPlus_MAB114_rep{r}_rel-abundance.tsv" for r in (1, 2, 3)],
}
rows = []
for label, files in SETS.items():
    reps = [shares(f) for f in files]
    mean = {t: statistics.mean(r[t] for r in reps) for t in KEYS}
    base = sum(mean.values())
    print(f"{label}: the 8 base bacteria sum to {base:.1f}% of classified reads (mean of 3 replicates)")
    for t in THEO:
        raw = mean[t]
        ren = raw / base * 100
        for kind, obs in (("raw", raw), ("renormalized", ren)):
            ratio = obs / THEO[t]
            rows.append([label, t, kind, f"{THEO[t]:.1f}", f"{obs:.2f}", f"{(ratio - 1) * 100:+.0f}",
                         "yes" if 0.5 <= ratio <= 2 else "no"])

with open("deviation_vs_theoretical.tsv", "w") as fh:
    w = csv.writer(fh, delimiter="\t", lineterminator="\n")
    w.writerow(["classification", "target", "comparison", "theoretical_pct", "observed_pct", "deviation_pct",
                "within_2fold"])
    w.writerows(rows)
for r in rows:
    print("\t".join(r))
