#!/bin/bash

# One-time setup: Group target fragment files into smaller batches

# Define paths
FRAG_DIR="/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/frag_file"
BATCH_DIR="/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/batches"

mkdir -p "${BATCH_DIR}"

# List only fragment TSVs
ls "${FRAG_DIR}"/*_fragments.tsv.gz > "${BATCH_DIR}/all_files.txt"

# Split into batches of 20 lines each
split -d -a 2 -l 20 "${BATCH_DIR}/all_files.txt" "${BATCH_DIR}/batch_"

echo "Batch setup complete. Files are in ${BATCH_DIR}"
