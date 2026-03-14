#!/bin/bash
# 01_run_cellcano_preprocess.sh

# Run Cellcano preprocessing on a directory of fragment-like inputs and
# generate an ArchR genescore matrix for downstream training or prediction.

ENV_NAME="${ENV_NAME:-cellcano}"
INPUT_DIR="${INPUT_DIR:-./fragments}"
OUTPUT_DIR="${OUTPUT_DIR:-./preproc_results}"
THREADS="${THREADS:-16}"
GENOME_BUILD="${GENOME_BUILD:-hg38}"

# Load conda so the script can activate the Cellcano environment.
if command -v conda >/dev/null 2>&1; then
  conda_base="$(conda info --base)"
  # shellcheck disable=SC1091
  source "${conda_base}/etc/profile.d/conda.sh"
else
  echo "ERROR: 'conda' was not found. Run 00_install_cellcano.sh first and make sure conda is installed." >&2
  exit 1
fi

conda activate "${ENV_NAME}"

# Confirm that the Cellcano CLI is available inside the selected environment.
if ! command -v Cellcano >/dev/null 2>&1; then
  echo "ERROR: Cellcano CLI not found in environment '${ENV_NAME}'." >&2
  exit 1
fi

# The input directory should contain fragment TSVs or BAM files.
if [[ ! -d "${INPUT_DIR}" ]]; then
  echo "ERROR: Input directory not found: ${INPUT_DIR}" >&2
  exit 1
fi

# Check whether the input directory contains at least one supported file type.
shopt -s nullglob
fragment_candidates=(
  "${INPUT_DIR}"/*fragments.tsv.gz
  "${INPUT_DIR}"/*fragments.tsv
  "${INPUT_DIR}"/*.bam
)
shopt -u nullglob

if (( ${#fragment_candidates[@]} == 0 )); then
  echo "ERROR: No supported input files found in ${INPUT_DIR}." >&2
  echo "Expected files matching '*fragments.tsv.gz', '*fragments.tsv', or '*.bam'." >&2
  exit 1
fi

# Create the output directory before launching preprocessing.
mkdir -p "${OUTPUT_DIR}"

echo "Starting Cellcano preprocess"
echo "  env:      ${ENV_NAME}"
echo "  input:    ${INPUT_DIR}"
echo "  output:   ${OUTPUT_DIR}"
echo "  genome:   ${GENOME_BUILD}"
echo "  threads:  ${THREADS}"

# Run preprocessing and write the ArchR genescore outputs to OUTPUT_DIR.
Cellcano preprocess \
  -i "${INPUT_DIR}" \
  -o "${OUTPUT_DIR}" \
  -g "${GENOME_BUILD}" \
  --threads "${THREADS}"

echo "Preprocessing complete. Outputs in ${OUTPUT_DIR}"
