#!/bin/bash
# 02_run_cellcano_training.sh

set -euo pipefail

ENV_NAME="${ENV_NAME:-cellcano}"
INPUT_DIR="${INPUT_DIR:-./preproc_results/ArchR_genescore}"
META_FILE="${META_FILE:-./overlap_full_epi_cellcano_train_meta.csv}"
MODEL_PREFIX="${MODEL_PREFIX:-Hu_pro_tumor}"
MODEL_ROOT="${MODEL_ROOT:-./trained_model}"
MODEL_OUT_DIR="${MODEL_ROOT}/${MODEL_PREFIX}"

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
  echo "ERROR: Training input directory not found: ${INPUT_DIR}" >&2
  exit 1
fi

if [[ ! -f "${META_FILE}" ]]; then
  echo "ERROR: Metadata file not found: ${META_FILE}" >&2
  exit 1
fi

required_files=(
  "${INPUT_DIR}/ArchR_genescore.mtx.gz"
  "${INPUT_DIR}/ArchR_genescore_barcodes.tsv"
  "${INPUT_DIR}/ArchR_genescore_genes.tsv"
)

for required_file in "${required_files[@]}"; do
  if [[ ! -f "${required_file}" ]]; then
    echo "ERROR: Missing required training input: ${required_file}" >&2
    exit 1
  fi
done

mkdir -p "${MODEL_OUT_DIR}"

echo "Running Cellcano train"
echo "  env:       ${ENV_NAME}"
echo "  input:     ${INPUT_DIR}"
echo "  metadata:  ${META_FILE}"
echo "  output:    ${MODEL_OUT_DIR}"
echo "  prefix:    ${MODEL_PREFIX}"

Cellcano train \
  -i "${INPUT_DIR}" \
  -m "${META_FILE}" \
  -o "${MODEL_OUT_DIR}" \
  --prefix "${MODEL_PREFIX}"

echo "Training complete. Model saved in ${MODEL_OUT_DIR}"
