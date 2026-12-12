# Checks the source study's deposited count matrix (GEO GSE208658,
# GSE208658_Ec_count_matrix.txt.gz) for duplicated sample columns.
# Usage: Rscript check_source_matrix.R source_data/GSE208658_Ec_count_matrix.txt.gz
args <- commandArgs(TRUE)
s <- read.delim(gzfile(args[1]), check.names = FALSE, row.names = 1)
cat(sprintf("matrix: %d genes x %d columns\n", nrow(s), ncol(s)))
for (kind in c("counts", "abundance")) {
  cols <- grep(paste0("^", kind, "\\."), colnames(s), value = TRUE)
  cat(sprintf("\n%s columns (%d): %s\n", kind, length(cols), paste(sub(paste0(kind, "."), "", cols), collapse = " ")))
  pairs <- combn(cols, 2)
  same <- apply(pairs, 2, function(p) identical(s[[p[1]]], s[[p[2]]]))
  if (!any(same)) cat("  no two columns are identical\n")
  for (k in which(same)) cat(sprintf("  identical(): %s == %s -> TRUE\n", pairs[1, k], pairs[2, k]))
}
# the pair the comparison depends on, stated explicitly
cat(sprintf("\nidentical(counts.Ec_Con_D1_R2, counts.Ec_Con_D1_R3) = %s\n",
            identical(s[["counts.Ec_Con_D1_R2"]], s[["counts.Ec_Con_D1_R3"]])))
cat(sprintf("identical(counts.Ec_Con_D1_R1, counts.Ec_Con_D1_R2) = %s\n",
            identical(s[["counts.Ec_Con_D1_R1"]], s[["counts.Ec_Con_D1_R2"]])))
