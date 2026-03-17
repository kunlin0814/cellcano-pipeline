# Cellcano

Cellcano training from human atlas reference dataset (download bed files from GEO).

## Workflow Overview

Steps 1–3 create the full training data from the human atlas.
If you only need to subset some cell types for training, skip to steps 4–6.

1. Sort bed files with `swarm_prepare_frag.sh`
2. Run `run_cellcano_preprocess_batch.sh`
3. Use `merge_batch_cellcano.ipynb` to merge all results from step 2
4. Use `extract_cell_type_data.R` to prepare metadata for selecting target cell types
5. Use `cellcano_select_target_cell.ipynb` with the metatable from step 4 to select the target training dataset
6. Run `run_cellcano_training.sh`

## Repository Structure

```
cellcano/
├── deliverables/              # Production-ready pipeline scripts
│   ├── 00–04_*.sh             # HPC/SLURM step-by-step scripts
│   ├── README.md              # SLURM workflow docs
│   └── cloud_version/         # Cloud/VM scripts + run_pipeline.sh orchestrator
├── dev/                       # Development & data-preparation scripts
│   ├── data_prep/             # R/Python scripts for metadata, cell selection, merging
│   ├── hpc_scripts/           # SLURM shell scripts used during development
│   └── misc/                  # Diagram generator, ArchR test data prep
└── README.md
```

See `deliverables/README.md` and `deliverables/cloud_version/README.md` for detailed pipeline documentation.
