#!/bin/bash
# 03_run_cellcano_predict.sh

set -euo pipefail

ENV_NAME="${ENV_NAME:-cellcano}"
INPUT_DIR="${INPUT_DIR:-./test_preproc_results/ArchR_genescore}"
MODEL_DIR="${MODEL_DIR:-./trained_model/Hu_pro_tumor}"
MODEL_PREFIX="${MODEL_PREFIX:-Hu_pro_tumor}"
OUTPUT_DIR="${OUTPUT_DIR:-./predictions}"
TRAINED_MODEL_PATH="${TRAINED_MODEL_PATH:-${MODEL_DIR}/${MODEL_PREFIX}MLP_model}"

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
  echo "ERROR: Prediction input directory not found: ${INPUT_DIR}" >&2
  exit 1
fi

required_files=(
  "${INPUT_DIR}/ArchR_genescore.mtx.gz"
  "${INPUT_DIR}/ArchR_genescore_barcodes.tsv"
  "${INPUT_DIR}/ArchR_genescore_genes.tsv"
)

for required_file in "${required_files[@]}"; do
  if [[ ! -f "${required_file}" ]]; then
    echo "ERROR: Missing required prediction input: ${required_file}" >&2
    exit 1
  fi
done

if [[ ! -e "${TRAINED_MODEL_PATH}" ]]; then
  echo "ERROR: Trained model not found: ${TRAINED_MODEL_PATH}" >&2
  exit 1
fi

mkdir -p "${OUTPUT_DIR}"

echo "Running Cellcano predict"
echo "  env:      ${ENV_NAME}"
echo "  input:    ${INPUT_DIR}"
echo "  model:    ${TRAINED_MODEL_PATH}"
echo "  output:   ${OUTPUT_DIR}"
echo "  prefix:   ${MODEL_PREFIX}_predict"

Cellcano predict \
  -i "${INPUT_DIR}" \
  --trained_model "${TRAINED_MODEL_PATH}" \
  -o "${OUTPUT_DIR}" \
  --prefix "${MODEL_PREFIX}_predict"

echo "Prediction complete. Outputs in ${OUTPUT_DIR}"
