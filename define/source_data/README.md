# Source study's deposited count matrix

`GSE208658_Ec_count_matrix.txt.gz` -- GEO supplementary file of GSE208658,
downloaded 2026-12-12 from
https://ftp.ncbi.nlm.nih.gov/geo/series/GSE208nnn/GSE208658/suppl/GSE208658_Ec_count_matrix.txt.gz
(md5 `7f3fece6d50581bde940752c93dd840d`; 4,566 genes x 90 columns: counts,
abundance and a third value per sample for 30 samples). Kept here so the
comparison in `../results/define_cmp2.R` runs from this package alone.

`../results/check_source_matrix.R` tests every pair of sample columns with
`identical()` (output in `../results/check_source_matrix.txt`):

- `Ec_Con_D1_R2` and `Ec_Con_D1_R3` are identical (counts and abundance).
  This pair is in the contrast used here (control vs Pu-239, day 1).
- `Ec_FeCl3Con_D1_R1` and `Ec_FeCl3Con_D1_R2` are identical too (not used here).
- The raw reads of control day-1 replicates 2 and 3 are different depositions
  (SRR20326900 and SRR20326899, different FASTQ md5 in
  `../ground_truth/all_30_samples_ena.tsv`), and DEFINE's own counts for them
  differ (`identical()` FALSE, Pearson r 0.98). The duplication is in the
  deposited matrix only; its cause is not known.

Sample correspondence used in the comparison (ENA sample titles):

| DEFINE sample | Run | Sample title | Matrix column |
|---|---|---|---|
| CTRL_D1_R1 | SRR20326901 | Day 1, Control, rep 1 | Ec_Con_D1_R1 |
| CTRL_D1_R2 | SRR20326900 | Day 1, Control, rep 2 | Ec_Con_D1_R2 |
| CTRL_D1_R3 | SRR20326899 | Day 1, Control, rep 3 | Ec_Con_D1_R3 |
| PU239_D1_R1 | SRR20326895 | Day 1, Pu-239, rep 1 | Ec_Pu239_D1_R1 |
| PU239_D1_R2 | SRR20326894 | Day 1, Pu-239, rep 2 | Ec_Pu239_D1_R2 |
| PU239_D1_R3 | SRR20326893 | Day 1, Pu-239, rep 3 | Ec_Pu239_D1_R3 |
