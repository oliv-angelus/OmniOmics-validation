# SIGMA results — validation (November 2026)

Run on the tapajos cluster (UFOPA; 128-core, ~264 GB node, openSUSE Leap 15.3) with Snakemake 9.26.0, from the configuration in `../config/ont/` and `../config/pacbio/`. `run_logs_summary_ont.txt` and `run_logs_summary_pacbio.txt` list every Snakemake invocation of the two runs (progress, errors, elapsed time).

**Status: met.**

QUAST against Zymo's reference genome for the isolate (4,875,441 bp); hybrid assemblies polished with Polypolish and Pypolca (`quast_vs_reference_report.tsv`, `observed_vs_expected.tsv`).

| Assembly | Contigs | NGA50 | Genome fraction | Misassemblies | Mismatches / indels per 100 kbp |
|---|---|---|---|---|---|
| Short-only | 87 | 116 kb | 97.78% | 0 | 6.06 / 0.36 |
| ONT hybrid | 2 (circular) | 4.77 Mb | 100.000% | 0 | 10.99 / 1.17 |
| PacBio hybrid | 2 (circular) | 4.77 Mb | 100.000% | 0 | 11.01 / 1.07 |

The first PacBio run used SRR8154675, which is *E. coli* K-12 MG1655, not the Zymo strain (NRRL B-1109): 21 misassemblies against the B-1109 reference (`quast_vs_reference_report_first_pacbio_K12.tsv`). The PacBio reads of the Zymo strain (SRR7498041, McIntyre et al. 2019) were used for the result above. Reference-guided scaffolding (RagTag) was not used.

## Before and after polishing (`quast_before_after_polishing_*.tsv`)

| Hybrid | Stage | Mismatches / 100 kbp | Indels / 100 kbp |
|---|---|---|---|
| ONT | Unicycler output | 10.99 | 1.21 |
| ONT | Polypolish → Pypolca | 10.99 | 1.17 |
| PacBio | Unicycler output | 11.01 | 1.07 |
| PacBio | Polypolish → Pypolca | 11.01 | 1.07 |

Contigs, genome fraction and misassemblies are unchanged by polishing. (`quast_before_after_polishing_ont.tsv` keeps only the ONT columns of a QUAST run that also held the first, wrong-strain PacBio assembly.)

## Where the mismatches are (`mismatch_locations.py`, `mismatch_locations.tsv`)

QUAST's per-position lists (`quast_mismatches/*.used_snps`, from the run in `quast_vs_reference_report.tsv`) compared across the three assemblies:

- The two hybrids share 535 of their 536 (ONT) and 537 (PacBio) mismatches, although their long reads come from different platforms.
- 271 of the short-only assembly's 289 mismatches are also in both hybrids.
- Of the 264 mismatches in both hybrids but not in the short-only assembly, 263 lie outside the reference regions the short-only assembly aligns to (it covers 97.78% of the reference).
- The shared mismatches are concentrated: 41% of those on the chromosome fall in 8 of its 477 10-kb windows.

The hybrids' excess mismatches therefore come from the part of the genome only they assemble; where both are present, they agree. Mismatches shared by assemblies from independent read sets are more likely differences between the sequenced isolate and the reference than assembly errors.

## Read identity (`read_identity.tsv`, `paf_identity.py`)

Reads aligned to the reference with minimap2 2.31 (`-c`, `map-ont` / `map-pb`); identity = (L − NM)/L of primary alignments, as in Nicholls et al. 2019.

| Reads | Primary alignments | Median | Mean | Length-weighted |
|---|---|---|---|---|
| ONT R9.5 (SRR7415634) | 38,337 | 88.1% | 86.7% | 86.3% |
| PacBio RS II CLR subreads (SRR7498041) | 186,891 | 85.0% | 83.4% | 84.3% |

VIBRANT was re-run with a complete database (see MAGMA): 6, 5 and 8 putative phages in the ONT hybrid, PacBio hybrid and short-only assemblies.
