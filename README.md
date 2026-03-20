# Cellcano Pipeline

This repository contains orchestration scripts for running [Cellcano](https://github.com/marvinquiet/Cellcano) — a supervised cell type annotation tool for scATAC-seq data — across two deployment targets: HPC/SLURM and cloud/single-machine VMs.

> **Note:** Cellcano is an external tool. This repository wraps it with preprocessing and job orchestration scripts. See [Citation](#citation) below.

## Which Version to Use

| Deployment | Use when... | Docs |
| --- | --- | --- |
| HPC/SLURM | Running on NIH Biowulf or any SLURM cluster with `lscratch` | [deliverables/hpc_version/README.md](deliverables/hpc_version/README.md) |
| Cloud/VM | Running on a cloud VM or workstation without SLURM | [deliverables/cloud_version/README.md](deliverables/cloud_version/README.md) |

## Pipeline Stages

Both versions implement the same four-stage workflow:

1. **Install** — conda environment with pinned dependencies (TF 2.7.1, scanpy, ArchR)
2. **Preprocess** — fragment files → ArchR gene score matrices → sparse matrix export
3. **Train** — `cellcano train` on gene score matrix + cell type metadata
4. **Predict** — `cellcano predict` on new sample matrices

## Training Data Workflow (Human Atlas Reference)

The training data is derived from the human chromatin accessibility atlas published in:

Zhang K, et al. A single-cell atlas of chromatin accessibility in the human genome. *Cell* **184**(24):5985–6001.e19 (2021). [https://doi.org/10.1016/j.cell.2021.10.024](https://doi.org/10.1016/j.cell.2021.10.024) PMID: 34774128

BED files were downloaded from GEO and processed through the steps below.
If you only need a subset of cell types, skip to steps 4–6.

1. Sort bed files with `swarm_prepare_frag.sh`
2. Run `run_cellcano_preprocess_batch.sh`
3. Use `merge_batch_cellcano.ipynb` to merge batch outputs from step 2
4. Use `extract_cell_type_data.R` to prepare metadata for target cell type selection
5. Use `cellcano_select_target_cell.ipynb` with the metatable from step 4 to subset the training dataset
6. Run `run_cellcano_training.sh`

## Repository Structure

```text
cellcano/
├── deliverables/
│   ├── hpc_version/       # SLURM array jobs with lscratch staging
│   │   └── README.md
│   └── cloud_version/     # Single-machine orchestrator (run_pipeline.sh)
│       └── README.md
├── dev/                   # Development and data-preparation scripts
│   ├── data_prep/         # R/Python scripts for metadata, cell selection, merging
│   ├── hpc_scripts/       # SLURM shell scripts used during development
│   └── misc/              # Diagram generator, ArchR test data prep
└── README.md
```

## Citation

**Cellcano tool** — please cite if you use this pipeline:

Ma, W., Lu, J. & Wu, H. Cellcano: supervised cell type identification for single cell ATAC-seq data. *Nat Commun* **14**, 1864 (2023). [https://doi.org/10.1038/s41467-023-37439-3](https://doi.org/10.1038/s41467-023-37439-3)

**Training data** — please cite if you use the human atlas reference dataset:

Zhang K, et al. A single-cell atlas of chromatin accessibility in the human genome. *Cell* **184**(24):5985–6001.e19 (2021). [https://doi.org/10.1016/j.cell.2021.10.024](https://doi.org/10.1016/j.cell.2021.10.024) PMID: 34774128
