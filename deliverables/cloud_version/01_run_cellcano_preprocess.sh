#!/bin/bash
# 01_run_cellcano_preprocess.sh

# 1) Activate environment
# source ~/miniconda3/etc/profile.d/conda.sh
conda activate cellcano

# 2) Define Paths
# Set this to the folder containing your uncompressed or gzipped fragment .tsv files
# Output folder will be created if it does not exist.
INPUT_DIR="./fragments"
OUTPUT_DIR="./preproc_results"
THREADS=16  # Change based on your machine's CPU cores

mkdir -p "$OUTPUT_DIR"

echo "Starting Cellcano preprocess on $INPUT_DIR..."

Cellcano preprocess \
  -i "$INPUT_DIR" \
  -o "$OUTPUT_DIR" \
  -g hg38 \
  --threads $THREADS

echo "Preprocessing complete. Outputs in $OUTPUT_DIR"
