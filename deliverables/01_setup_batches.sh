#!/bin/bash

# One-time setup: group a large fragment file collection into smaller batch
# lists so the Slurm array preprocessing job can handle them incrementally.

# Define the source fragment directory and where the batch files will be written.
FRAG_DIR="/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/frag_file"
BATCH_DIR="/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/batches"

# Create the batch output directory if it does not already exist.
mkdir -p "${BATCH_DIR}"

# Save the full path of each fragment file into a single manifest file.
ls "${FRAG_DIR}"/*_fragments.tsv.gz > "${BATCH_DIR}/all_files.txt"

# Split the manifest into chunks of 20 samples per batch file.
split -d -a 2 -l 20 "${BATCH_DIR}/all_files.txt" "${BATCH_DIR}/batch_"

echo "Batch setup complete. Files are in ${BATCH_DIR}"
