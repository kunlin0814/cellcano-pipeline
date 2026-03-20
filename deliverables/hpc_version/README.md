# Cellcano Pipeline Execution Guide

This pipeline consists of environment setup, data preprocessing, and model training. The scripts are designed to execute on an HPC SLURM cluster, utilizing `lscratch` to optimize file I/O performance.

## Step 0: Environment Setup (`00_install_cellcano.sh`)
This script initializes the required Conda environment (`cellcano`) and installs all necessary dependencies, including TensorFlow, Scanpy, ArchR, and the Cellcano package.
* **Requirements**: You must be on the cluster with `conda`/`mamba` access.
* **To run**: 
  ```bash
  source 00_install_cellcano.sh
  ```
  *(Note: This only needs to be run once to configure your environment).*

## Step 1: Prepare Batches (`01_setup_batches.sh`)
Since preprocessing handles large ATAC fragment files, you need to chunk the files into smaller batches before running the array job.
* **To run**: 
  ```bash
  bash 01_setup_batches.sh
  ```
* **Post-step**: Check how many batches were created in the output directory.

## Step 2: Data Preprocessing (`02_run_cellcano_preprocess_batch.sh`)
This script converts and preprocesses raw ATAC fragment files across a SLURM array. 
* **Prerequisite**: Update the `#SBATCH --array=0-X` line in the script to match the number of batches generated in Step 1 (e.g., if you have 4 batches `batch_00` to `batch_03`, set the array to `0-3`).
* **To run**: 
  ```bash
  sbatch 02_run_cellcano_preprocess_batch.sh
  ```

## Step 3: Model Training (`03_run_cellcano_training.sh`)
Once preprocessing successfully completes, this job trains the Cellcano model using the output files and your provided metadata. It stages data iteratively in `lscratch` to prevent memory bottlenecks.
* **Prerequisite**: Ensure the paths (`base`, `model_prefix`, and `meta_file`) align with the outputs generated in Step 2.
* **To run**: 
  ```bash
  sbatch 03_run_cellcano_training.sh
  ```

## Step 4: Model Prediction (`04_run_cellcano_predict.sh`)
This script loads the trained model from Step 3 and runs predictions on a new target dataset that has already been preprocessed.
* **Prerequisite**: Ensure your test data target files (`dataset` variable) have passed through the initial `cellcano preprocess` command to generate test `ArchR_genescore` inputs. Set the `dataset`, `model_prefix`, and `full_meta_file` paths in the script before running.
* **To run**:
  ```bash
  sbatch 04_run_cellcano_predict.sh
  ```

---

## Citation

This pipeline uses the **Cellcano** tool. If you use this workflow, please cite the original paper:

Ma, W., Lu, J. & Wu, H. Cellcano: supervised cell type identification for single cell ATAC-seq data. *Nat Commun* **14**, 1864 (2023). [https://doi.org/10.1038/s41467-023-37439-3](https://doi.org/10.1038/s41467-023-37439-3)

---

## Appendix: Modifying Cellcano Parameters

If you need to change default Cellcano parameters (e.g., model hyperparameters, preprocessing thresholds), there are two options depending on how Cellcano is installed.

### Option 1: Locate scripts from a standard install

Use this to find and directly edit the installed package files:

```bash
conda activate cellcano
pip show cellcano
# Look for the "Location:" field, e.g.:
# Location: /opt/anaconda3/envs/cellcano/lib/python3.9/site-packages
```

The Cellcano source scripts are under `<Location>/cellcano/`.

### Option 2: Switch to an editable install (recommended)

Editable mode links the package directly to a local clone, so any edits take effect immediately without reinstalling:

```bash
conda activate cellcano
pip uninstall cellcano -y

git clone https://github.com/marvinquiet/Cellcano.git ~/tools/Cellcano
cd ~/tools/Cellcano
pip install -e .
```

After this, edit files directly under `~/tools/Cellcano/cellcano/` — changes are live immediately with no reinstall needed.
