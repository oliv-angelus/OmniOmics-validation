# Demonstration run (manuscript Fig. 5 and Online Resource 2)

PRISM run on full-length 16S Oxford Nanopore reads of buffalo milk, deposited
by Chattogram Veterinary and Animal Sciences University (NCBI BioProject
PRJNA1518923; 12 runs from 11 animals). The FASTQ files are not re-hosted:
the run accessions and this script rebuild the input.

- Samples: 10 of the 12 runs, one run per animal and five animals per group
  (`metadata.tsv`). Healthy animal 4 was sequenced twice; its run
  SRR40353275 was kept and SRR40353283 left out. Subclinical-mastitis animal 3
  (SRR40353282) was left out so that both groups have five animals.
- Subsampling: each run reduced to a uniform random subset of 5,000 reads,
  without replacement and in the original order, with `subsample.py`
  (Python 3.13.5, standard library, `random.sample`, seed 42):

      python3 subsample.py SRR40353278.fastq.gz reads/Healthy_1/Healthy_1.fastq.gz 5000

  Re-running it on SRR40353278 reproduces the Healthy_1 input byte for byte.
- Run: OmniOmics v1.1.10 on a laptop (AMD Ryzen 7 5700U, 8 cores, 8 GB of
  RAM), installed from the .deb on a machine without conda; Nanopore
  platform, preset "16S full-length 27F/1492R", Emu default 16S database.
  73 jobs in 1 h 14 min, including the creation of the conda environments;
  no job used more than 2.3 GB of memory (NanoPlot).
- The between-group statistics shown in the Plots tab illustrate the
  application; they are not a biological result.
