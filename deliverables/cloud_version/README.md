# Cellcano Pipeline Execution Guide (Cloud / Single Instance Version)

This pipeline consists of environment setup, data preprocessing, model training, and model prediction. These scripts are modified to run on a standalone compute instance (like an AWS/GCP VM or a high-RAM workstation) rather than a Slurm HPC. Because you're processing on a single workspace, we've removed SLURM headers and `lscratch` data staging mechanics.

## Step 0: Environment Setup (`00_install_cellcano.sh`)
Initializes the required Conda environment (`cellcano`) and installs all necessary dependencies.
* **Requirements**: You must have `conda` installed. 
* **To run**: 
  ```bash
  source 00_install_cellcano.sh
  ```

## Step 1: Data Preprocessing (`01_run_cellcano_preprocess.sh`)
This script converts and preprocesses raw ATAC fragment files. 
* **Prerequisite**: Update the `INPUT_DIR` within the script to point to the directory containing your uncompressed or gzipped fragment .tsv files. You can also increase the `THREADS` variable depending on your machine size.
* **To run**: 
  ```bash
  bash 01_run_cellcano_preprocess.sh
  ```

## Step 2: Model Training (`02_run_cellcano_training.sh`)
Trains the Cellcano model using the preprocessed output files and your provided metadata. 
* **Prerequisite**: Ensure the paths (`INPUT_DIR`, `MODEL_PREFIX`, and `META_FILE`) align with the outputs generated in Step 1 and your target `.csv` layout.
* **To run**: 
  ```bash
  bash 02_run_cellcano_training.sh
  ```

## Step 3: Model Prediction (`03_run_cellcano_predict.sh`)
This script loads the trained model from Step 2 and runs predictions on a new target dataset.
* **Prerequisite**: Ensure your test dataset has already passed through the initial `cellcano preprocess` command to generate test `ArchR_genescore` inputs. Set the `INPUT_DIR` and `MODEL_DIR` pointers accordingly.
* **To run**:
  ```bash
  bash 03_run_cellcano_predict.sh
  ```
