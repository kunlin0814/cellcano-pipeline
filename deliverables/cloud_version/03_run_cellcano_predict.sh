#!/bin/bash
# 03_run_cellcano_predict.sh

# 1) Define Paths
# Note: The test dataset must be pre-processed into an ArchR genescore
INPUT_DIR="./test_preproc_results/ArchR_genescore"
MODEL_DIR="./trained_model/Hu_pro_tumor"
MODEL_PREFIX="Hu_pro_tumor"
OUTPUT_DIR="./predictions"

# Used if merging back into original metadata in downstream R steps:
FULL_META_FILE="./overlap_full_epi_cellcano_predict_meta.csv"

# 2) Activate environment
# source ~/miniconda3/etc/profile.d/conda.sh
conda activate cellcano

mkdir -p "$OUTPUT_DIR"

echo "Running Cellcano predict..."
Cellcano predict \
  -i "$INPUT_DIR" \
  --trained_model "${MODEL_DIR}/${MODEL_PREFIX}MLP_model" \
  -o "$OUTPUT_DIR" \
  --prefix "${MODEL_PREFIX}_predict"

# If you have an R environment configured and want to merge predictions back:
# echo "Merging predictions with metadata..."
# Rscript ./merge_pred_meta.R "${OUTPUT_DIR}/${MODEL_PREFIX}_predictcelltypes.csv" "$FULL_META_FILE" "${OUTPUT_DIR}/${MODEL_PREFIX}_final_meta.csv"

echo "Prediction complete. Outputs in $OUTPUT_DIR"
