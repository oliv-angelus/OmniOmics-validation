#!/usr/bin/env Rscript
# DOGMA validation, sensitivity analysis asked by the reviewer (item 18):
# separates the two choices that differ between the KO analysis (the source's
# set-up; reported result) and the gene-name analysis (de_n4.R):
#   counting      KEGG ortholog (eggNOG KEGG_ko)  vs  eggNOG Preferred_name
#   size factors  DESeq2 default (median of ratios on that matrix)
#                 vs  each sample's total Salmon reads
# Everything else is held fixed in all four cells: Salmon NumReads summed per
# feature within each sample (a transcript with several KOs/names counts toward
# each), rounded; features with >= 60 reads in total kept; the three pooled
# NCycDB categories (Tu et al. 2019) added as rows; DESeq2 default dispersion
# fit; contrast t8 (C8) vs t0 (C0), n = 4 each; BH-adjusted P over every
# feature tested in that cell; FDR < 0.01 as in the source.
# Extra rows, scored separately from the 14 targets: the other responses at
# t8 the source's text reports as significant (FDR < 0.01) -- nirB and nirD
# up; glutamate dehydrogenase EC 1.4.1.4 (K00262) up and EC 1.4.1.3 (K00261)
# slightly down. Both GDH orthologs are named "gdhA" by eggNOG, so they are
# tested only under KO counting.
#
# Usage: Rscript de_2x2.R <folder with quant/, eggnog/, ncycdb/ per sample> <out.tsv>
suppressMessages(library(DESeq2))
args <- commandArgs(TRUE); base <- args[1]; out <- args[2]
samples <- c("C0R1","C0R2","C0R3","C0R4","C8R1","C8R2","C8R3","C8R4")
condition <- factor(rep(c("C0","C8"), each = 4), levels = c("C0","C8"))
strip <- function(x) sub("\\.p[0-9]+$", "", x)
fam <- list("nitrification (all)" = c("amoA_A","amoA_B","amoB_A","amoB_B","amoC_A","amoC_B","hao","nxrB"),
            "denitrification (most)" = c("narG","narH","narI","narJ","narY","narZ","napA","napB","napC",
                                         "nirK","nirS","norB","norC","nosZ"),
            "assimilatory nitrate reduction" = c("nasA","nasB","narB","NR","nirA"))

ko_cols <- list(); nm_cols <- list(); nc_cols <- list(); libsize <- c()
for (s in samples) {
  q <- read.delim(file.path(base, "quant", paste0(s, "_quant.sf")))
  reads <- setNames(q$NumReads, q$Name); libsize[s] <- sum(q$NumReads)
  e <- read.delim(file.path(base, "eggnog", paste0(s, "_eggnog.tsv")), header = FALSE,
                  comment.char = "#", quote = "", na.strings = "-", stringsAsFactors = FALSE)
  # KO: column 12, comma-separated "ko:Kxxxxx"
  k <- e[!is.na(e[[12]]), c(1, 12)]
  kl <- strsplit(gsub("ko:", "", k[[2]]), ",")
  d <- unique(data.frame(t = strip(rep(k[[1]], lengths(kl))), f = unlist(kl)))
  d$r <- reads[d$t]; d$r[is.na(d$r)] <- 0
  ko_cols[[s]] <- tapply(d$r, d$f, sum)
  # gene name: column 9 (Preferred_name); ntrC and glnG pooled as in de_n4.R
  n <- e[!is.na(e[[9]]), c(1, 9)]
  n[[2]][n[[2]] %in% c("ntrC", "glnG")] <- "NtrC-family"
  d <- unique(data.frame(t = strip(n[[1]]), f = n[[2]]))
  d$r <- reads[d$t]; d$r[is.na(d$r)] <- 0
  nm_cols[[s]] <- tapply(d$r, d$f, sum)
  # NCycDB pooled categories
  nc <- read.delim(file.path(base, "ncycdb", paste0(s, "_ncycdb.tsv")), header = FALSE, stringsAsFactors = FALSE)
  nc_cols[[s]] <- sapply(fam, function(f) { t <- unique(strip(nc[[1]][nc[[7]] %in% f])); v <- reads[t]; sum(v[!is.na(v)]) })
}
to_mat <- function(cols) {
  f <- sort(unique(unlist(lapply(cols, names))))
  m <- sapply(samples, function(s) { v <- cols[[s]][f]; v[is.na(v)] <- 0; v }); rownames(m) <- f
  m <- round(m); storage.mode(m) <- "integer"; m[rowSums(m) >= 60, ]
}
nc <- round(sapply(samples, function(s) nc_cols[[s]])); storage.mode(nc) <- "integer"
mats <- list(KO = to_mat(ko_cols), gene_name = to_mat(nm_cols))
cd <- data.frame(condition, row.names = samples)
total_sf <- libsize / exp(mean(log(libsize)))

targets <- list(  # target -> feature id under each counting
  amtB = c("K03320", "amtB"), glnA = c("K01915", "glnA"), gltB = c("K00265", "gltB"),
  gltD = c("K00266", "gltD"), gltS = c("K00284", "gltS"), glnD = c("K00990", "glnD"),
  glnB = c("K04751", "glnB"), glnK = c("K04752", "glnK"), `NtrC-family` = c("K07712", "NtrC-family"),
  `assimilatory nitrate reduction` = rep("assimilatory nitrate reduction", 2),
  `nitrification (all)` = rep("nitrification (all)", 2), `denitrification (most)` = rep("denitrification (most)", 2),
  crp = c("K10914", "crp"), rpoN = c("K03092", "rpoN"),
  nirB = c("K00362", "nirB"), nirD = c("K00363", "nirD"),
  `GDH EC 1.4.1.4` = c("K00262", NA), `GDH EC 1.4.1.3` = c("K00261", NA))
expected <- c(rep("up", 10), "down", "down", "down", "down", "up", "up", "up", "down")
extra <- c(rep(FALSE, 14), rep(TRUE, 4)); names(extra) <- names(targets)
names(expected) <- names(targets)

rows <- list()
for (counting in names(mats)) {
  m <- rbind(mats[[counting]], nc)
  default_sf <- sizeFactors(estimateSizeFactors(DESeqDataSetFromMatrix(mats[[counting]], cd, ~condition)))
  for (sf_kind in c("default", "total_reads")) {
    dds <- DESeqDataSetFromMatrix(m, cd, ~condition)
    sizeFactors(dds) <- if (sf_kind == "default") default_sf else total_sf
    r <- as.data.frame(results(DESeq(dds, quiet = TRUE), contrast = c("condition", "C8", "C0"), alpha = 0.01))
    cat(sprintf("%s counting, %s size factors: %d features tested\n", counting, sf_kind, nrow(r)))
    j <- if (counting == "KO") 1 else 2
    for (t in names(targets)) {
      id <- targets[[t]][j]
      x <- if (!is.na(id) && id %in% rownames(r)) r[id, ] else NULL
      lfc <- if (is.null(x)) NA else x$log2FoldChange; padj <- if (is.null(x)) NA else x$padj
      met <- if (is.na(expected[t]) || is.na(id)) NA else if (is.null(x) || is.na(padj)) FALSE else
        (padj < 0.01) && (if (expected[t] == "up") lfc > 0 else lfc < 0)
      rows[[length(rows) + 1]] <- data.frame(target = t, set = if (extra[t]) "other t8 response" else "14 targets",
        expected = expected[t], counting = counting,
        size_factors = sf_kind, feature = id, log2FC = round(lfc, 3),
        lfcSE = if (is.null(x)) NA else round(x$lfcSE, 3), padj = signif(padj, 3), met = met)
    }
  }
}
res <- do.call(rbind, rows)
write.table(res, out, sep = "\t", quote = FALSE, row.names = FALSE)
cat("\nsize factors (default, KO matrix):\n"); print(round(sizeFactors(estimateSizeFactors(DESeqDataSetFromMatrix(mats$KO, cd, ~condition))), 3))
cat("size factors (total reads):\n"); print(round(total_sf, 3))
cat("\ntargets met (of 14), per cell:\n")
print(with(res[res$set == "14 targets", ], tapply(met, list(counting, size_factors), sum)))
cat("\nother t8 responses met (of 4 under KO counting, of 2 under gene names):\n")
print(with(res[res$set != "14 targets", ], tapply(met, list(counting, size_factors), sum, na.rm = TRUE)))
