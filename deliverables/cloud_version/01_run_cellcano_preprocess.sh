#!/bin/bash
# 01_run_cellcano_preprocess.sh

set -euo pipefail

ENV_NAME="${ENV_NAME:-cellcano}"
INPUT_DIR="${INPUT_DIR:-./fragments}"
OUTPUT_DIR="${OUTPUT_DIR:-./preproc_results}"
THREADS="${THREADS:-16}"
GENOME_BUILD="${GENOME_BUILD:-hg38}"

initialize_conda() {
  if command -v conda >/dev/null 2>&1; then
    local conda_base
    conda_base="$(conda info --base)"
    # shellcheck disable=SC1091
    source "${conda_base}/etc/profile.d/conda.sh"
    return
  fi

  echo "ERROR: 'conda' was not found. Run 00_install_cellcano.sh first and make sure conda is installed." >&2
  exit 1
}

initialize_conda
conda activate "${ENV_NAME}"

if ! command -v Cellcano >/dev/null 2>&1; then
  echo "ERROR: Cellcano CLI not found in environment '${ENV_NAME}'." >&2
  exit 1
fi

if [[ ! -d "${INPUT_DIR}" ]]; then
  echo "ERROR: Input directory not found: ${INPUT_DIR}" >&2
  exit 1
fi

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

mkdir -p "${OUTPUT_DIR}"

echo "Starting Cellcano preprocess"
echo "  env:      ${ENV_NAME}"
echo "  input:    ${INPUT_DIR}"
echo "  output:   ${OUTPUT_DIR}"
echo "  genome:   ${GENOME_BUILD}"
echo "  threads:  ${THREADS}"

Cellcano preprocess \
  -i "${INPUT_DIR}" \
  -o "${OUTPUT_DIR}" \
  -g "${GENOME_BUILD}" \
  --threads "${THREADS}"

echo "Preprocessing complete. Outputs in ${OUTPUT_DIR}"
