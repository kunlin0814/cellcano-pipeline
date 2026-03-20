# Cellcano Pipeline Execution Guide (Cloud / Single Instance Version)

This folder is a standalone, single-machine version of the Cellcano workflow. It is intended for a cloud VM or a large workstation where you do not have Slurm or `lscratch`, but still want the same pipeline stages:

1. Install dependencies
2. Preprocess scATAC fragment files
3. Train a Cellcano model
4. Predict labels on a new dataset

## Quick Start

Run the entire pipeline with one command:

```bash
INPUT_DIR=~/fragments \
META_FILE=~/overlap_full_epi_cellcano_train_meta.csv \
MODEL_PREFIX=full_epi_curated_human_atlas \
bash run_pipeline.sh
```

Or skip the install step if Cellcano is already set up:

```bash
bash run_pipeline.sh --skip-install
```

Every script also supports `--help` for detailed usage:

```bash
bash 01_run_cellcano_preprocess.sh --help
```

## Before You Start

- Use a Linux machine or cloud VM with enough RAM and local disk for your fragment files and ArchR outputs.
- Install Miniconda or Anaconda first.
- Run all commands from this `cloud_version` directory.
- These scripts assume the default genome build is `hg38`. Override `GENOME_BUILD` if your data uses another supported reference.
- The scripts accept environment-variable overrides, so you do not have to edit paths inside the files.

## Expected Input Layout

The preprocessing step expects a directory of fragment-like inputs matching one of these patterns:

- `*fragments.tsv.gz`
- `*fragments.tsv`
- `*.bam`

A minimal working layout looks like this:

```text
cloud_version/
├── 00_install_cellcano.sh
├── 01_run_cellcano_preprocess.sh
├── 02_run_cellcano_training.sh
├── 03_run_cellcano_predict.sh
├── run_pipeline.sh
├── fragments/
│   ├── sample1_fragments.tsv.gz
│   └── sample2_fragments.tsv.gz
├── preproc_results/
│       ├── ArchR_genescore.mtx.gz
│       ├── ArchR_genescore_barcodes.tsv
│       └── ArchR_genescore_genes.tsv
├── overlap_full_epi_cellcano_train_meta.csv
└── test_preproc_results/
        ├── ArchR_genescore.mtx.gz
        ├── ArchR_genescore_barcodes.tsv
        └── ArchR_genescore_genes.tsv
```

The training script does not create metadata for you. You must provide a metadata CSV that already matches the `Cellcano train` input requirement for your dataset.

## Step 0: Install Cellcano

This script creates a conda environment named `cellcano` by default, installs the pinned Python/R/Bioconductor dependencies (including ArchR via bioconda), runs `r_packages.R` for any additional R packages, and installs the `Cellcano` Python package. It verifies the installation at the end.

```bash
bash 00_install_cellcano.sh
```

Optional overrides:

```bash
ENV_NAME=cellcano PYTHON_VERSION=3.8 bash 00_install_cellcano.sh
```

## Step 1: Preprocess Fragment Files

Run preprocessing on your raw fragment files directory:

```bash
INPUT_DIR=~/fragments \
OUTPUT_DIR=~/preproc_results \
THREADS=16 \
GENOME_BUILD=hg38 \
bash 01_run_cellcano_preprocess.sh
```

What this step requires:

- `INPUT_DIR` must exist.
- `INPUT_DIR` must contain fragment inputs matching the patterns listed above.
- `Cellcano` must already be installed in the selected conda environment.

Expected output:

- `OUTPUT_DIR/ArchR_genescore.mtx.gz`
- `OUTPUT_DIR/ArchR_genescore_barcodes.tsv`
- `OUTPUT_DIR/ArchR_genescore_genes.tsv`

## Step 2: Train a Model

Run training on the preprocessed results directory plus your metadata CSV:

```bash
INPUT_DIR=~/preproc_results \
META_FILE=~/overlap_full_epi_cellcano_train_meta.csv \
MODEL_PREFIX=full_epi_curated_human_atlas \
MODEL_ROOT=~/model \
bash 02_run_cellcano_training.sh
```

What this step requires:

- `INPUT_DIR` (the preprocessed results directory) must contain:
  - `ArchR_genescore.mtx.gz`
  - `ArchR_genescore_barcodes.tsv`
  - `ArchR_genescore_genes.tsv`
- `META_FILE` must exist and match the expected Cellcano training metadata schema.

Expected output:

- `~/model/<MODEL_PREFIX>/`

## Step 3: Predict on a New Dataset

Run prediction against a preprocessed dataset. By default `INPUT_DIR` points to `~/preproc_results` (the same directory produced by Step 1). Override it if you preprocessed a separate test dataset into a different directory (e.g., `~/test_preproc_results`).

```bash
INPUT_DIR=~/preproc_results \
MODEL_DIR=~/model/full_epi_curated_human_atlas \
MODEL_PREFIX=full_epi_curated_human_atlas \
OUTPUT_DIR=~/predictions \
bash 03_run_cellcano_predict.sh
```

What this step requires:

- `INPUT_DIR` must contain the three `ArchR_genescore` files directly (no subdirectory).
- `MODEL_DIR` must contain the trained model file named `<MODEL_PREFIX>MLP_model`.

Expected output:

- `OUTPUT_DIR/<MODEL_PREFIX>_predictcelltypes.csv`

## Environment Variable Reference

All scripts share these common variables:

| Variable | Default | Used by |
| --- | --- | --- |
| `ENV_NAME` | `cellcano` | All scripts |
| `PYTHON_VERSION` | `3.8` | Step 0 only |
| `INPUT_DIR` | `~/fragments` (Step 1), `~/preproc_results` (Steps 2, 3) | Steps 1, 2, 3 |
| `OUTPUT_DIR` | `~/preproc_results` (Step 1), `~/predictions` (Step 3) | Steps 1, 3 |
| `THREADS` | `16` | Step 1 |
| `GENOME_BUILD` | `hg38` | Step 1 |
| `META_FILE` | `~/overlap_full_epi_cellcano_train_meta.csv` | Step 2 |
| `MODEL_PREFIX` | `full_epi_curated_human_atlas` | Steps 2, 3 |
| `MODEL_ROOT` | `~/model` | Step 2 |
| `MODEL_DIR` | `~/model/full_epi_curated_human_atlas` | Step 3 |
| `TRAINED_MODEL_PATH` | auto-derived | Step 3 |

## Citation

This pipeline uses the **Cellcano** tool. If you use this workflow, please cite the original paper:

Ma, W., Lu, J. & Wu, H. Cellcano: supervised cell type identification for single cell ATAC-seq data. *Nat Commun* **14**, 1864 (2023). [https://doi.org/10.1038/s41467-023-37439-3](https://doi.org/10.1038/s41467-023-37439-3)

## Common Failure Modes

- `conda: command not found`
  Install Miniconda/Anaconda and rerun `bash 00_install_cellcano.sh`.

- `Cellcano CLI not found`
  The `cellcano` environment is missing the package, or installation did not complete successfully.

- `No supported input files found`
  Your fragment directory does not contain files matching `*fragments.tsv.gz`, `*fragments.tsv`, or `*.bam`.

- `Missing required training input`
  Preprocessing did not produce the expected `ArchR_genescore` output files, or `INPUT_DIR` is pointing to the wrong location.

- `Trained model not found`
  Check `MODEL_DIR`, `MODEL_PREFIX`, and whether the training step completed successfully.
