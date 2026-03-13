#!/bin/bash
# 02_run_cellcano_training.sh

# 1) Define Paths
# Specify the input preprocessed files, your metadata file, and where you want to save the model.
INPUT_DIR="./preproc_results/ArchR_genescore"
META_FILE="./overlap_full_epi_cellcano_train_meta.csv"
MODEL_PREFIX="Hu_pro_tumor"
MODEL_OUT_DIR="./trained_model/${MODEL_PREFIX}"

# 2) Activate environment
# source ~/miniconda3/etc/profile.d/conda.sh
conda activate cellcano

mkdir -p "$MODEL_OUT_DIR"

echo "Running Cellcano train..."
Cellcano train \
  -i "$INPUT_DIR" \
  -m "$META_FILE" \
  -o "$MODEL_OUT_DIR" \
  --prefix "$MODEL_PREFIX"

echo "Training complete. Model saved in $MODEL_OUT_DIR"
