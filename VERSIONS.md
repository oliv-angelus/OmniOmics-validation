# Code versions behind each result

## Validation runs (Table 4)

All five pipelines were run on the tapajos cluster in November 2026 with
Snakemake 9.26.0, from one copy of the OmniOmics code:

| | |
|---|---|
| Commit | `2bbb15e` (2026-11-15, "Fix PRISM read orientation and SIGMA hybrid polishing; add benchmarks"), between v1.0.1 and v1.1.0 |
| Plus | four changes copied in before they were committed, all released in v1.1.0: eggNOG-mapper `--override` (`bcc2dbf`), dRep 3.7.1 environment (`74fa793`), Emu's prebuilt database as PRISM's Nanopore default (`6e5bb5e`), BBNorm before metaSPAdes in MAGMA (`5e2294b`) |
| Nearest release | v1.1.0 (tag `215c6b7`), version DOI [10.5281/zenodo.24365883](https://doi.org/10.5281/zenodo.24365883) |

| Pipeline | Code | Configuration |
|---|---|---|
| MAGMA | as above | written by hand; `active_tools` lacked GTDB-Tk, so the MAG catalog was first built from a GTDB-Tk summary left by an earlier attempt and rebuilt after GTDB-Tk finished (see `magma/README.md`) |
| SIGMA | as above | written or edited by hand (not in the form the application writes) |
| DOGMA | as above | written or edited by hand (not in the form the application writes) |
| DEFINE | as above | written or edited by hand (not in the form the application writes) |
| PRISM | as above | written or edited by hand (not in the form the application writes) |
| PRISM, repeated through the command line | `c4db70a` (2026-11-18, "Add a command line to run the pipelines locally or as one PBS job"; released in v1.1.0) | written by the application from a run file |

The DOGMA KO analysis used the application's Plots analysis
`dogma_functional_differential` in its pinned R environment (R 4.5.3,
DESeq2 1.50.2).

## Demonstration run (manuscript Figure 5 and Online Resource 2)

PRISM run `rapid-tundra-417`, 12 December 2026, OmniOmics v1.1.10 installed
from the .deb release on a clean machine (Ryzen 7 5700U, 8 cores, 7.1 GB RAM).
The run itself used the code of the first v1.1.10 build (`e453c24`; version
DOI [10.5281/zenodo.25112886](https://doi.org/10.5281/zenodo.25112886)). The
same version was then republished three times with changes that do not affect
this run (current tag `c3c50ef`): the run report keeps a downloaded database's
release after it is validated and the 16S 27F/1492R preset note was rewritten
(`f457bdc`; the screens of the Inputs tab and of the run report were taken after
this update), the package maintainer address (`495e987`), and DOGMA's functional
beta diversity dispersion test with English MIMAG tier labels in MAGMA's MAG
catalog (`f34fa88`, `c3c50ef`).

## This package

| Version | DOI |
|---|---|
| concept (latest) | [10.5281/zenodo.22780175](https://doi.org/10.5281/zenodo.22780175) |
| v2.0.3 | [10.5281/zenodo.25156792](https://doi.org/10.5281/zenodo.25156792) |
| v2.0.2 | [10.5281/zenodo.25117257](https://doi.org/10.5281/zenodo.25117257) |
| v2.0.1 | [10.5281/zenodo.24365548](https://doi.org/10.5281/zenodo.24365548) |
| v2.0.0 | [10.5281/zenodo.24364687](https://doi.org/10.5281/zenodo.24364687) |

## OmniOmics version DOIs

| Version | Commit | DOI |
|---|---|---|
| v1.0.1 | `ac2cbd8` | [10.5281/zenodo.23958932](https://doi.org/10.5281/zenodo.23958932) |
| v1.1.0 | `215c6b7` | [10.5281/zenodo.24365883](https://doi.org/10.5281/zenodo.24365883) |
| v1.1.1 | `2fe4b26` | [10.5281/zenodo.24365796](https://doi.org/10.5281/zenodo.24365796) |
| v1.1.2 | `f4b7932` | [10.5281/zenodo.24422545](https://doi.org/10.5281/zenodo.24422545) |
| v1.1.3 | `52c6bf7` | [10.5281/zenodo.24426307](https://doi.org/10.5281/zenodo.24426307) |
| v1.1.4 | `0e569e1` | [10.5281/zenodo.24463911](https://doi.org/10.5281/zenodo.24463911) |
| v1.1.5 | `c39bc66` | [10.5281/zenodo.24468107](https://doi.org/10.5281/zenodo.24468107) |
| v1.1.6 | `1c43e85` | [10.5281/zenodo.25110030](https://doi.org/10.5281/zenodo.25110030) |
| v1.1.7 | `3aae99b` | [10.5281/zenodo.25110587](https://doi.org/10.5281/zenodo.25110587) |
| v1.1.8 | `daa331d` | [10.5281/zenodo.25110950](https://doi.org/10.5281/zenodo.25110950) |
| v1.1.9 | `c49c22f` | [10.5281/zenodo.25112625](https://doi.org/10.5281/zenodo.25112625) |
| v1.1.10 | `e453c24` (republished; current tag `c3c50ef`) | [10.5281/zenodo.25112886](https://doi.org/10.5281/zenodo.25112886) |

The concept DOI [10.5281/zenodo.23958931](https://doi.org/10.5281/zenodo.23958931)
resolves to the latest version.
