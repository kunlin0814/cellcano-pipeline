#!/bin/bash
# 03_run_cellcano_predict.sh

# Run Cellcano prediction on a preprocessed test dataset using an already
# trained model and write the predicted cell type labels to OUTPUT_DIR.

ENV_NAME="${ENV_NAME:-cellcano}"
INPUT_DIR="${INPUT_DIR:-./test_preproc_results/ArchR_genescore}"
MODEL_DIR="${MODEL_DIR:-./trained_model/Hu_pro_tumor}"
MODEL_PREFIX="${MODEL_PREFIX:-Hu_pro_tumor}"
OUTPUT_DIR="${OUTPUT_DIR:-./predictions}"
TRAINED_MODEL_PATH="${TRAINED_MODEL_PATH:-${MODEL_DIR}/${MODEL_PREFIX}MLP_model}"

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

# Validate the preprocessed test input directory before prediction.
if [[ ! -d "${INPUT_DIR}" ]]; then
  echo "ERROR: Prediction input directory not found: ${INPUT_DIR}" >&2
  exit 1
fi

# Prediction expects the same three ArchR genescore files as training.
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

# Confirm that the trained model file exists before running prediction.
if [[ ! -e "${TRAINED_MODEL_PATH}" ]]; then
  echo "ERROR: Trained model not found: ${TRAINED_MODEL_PATH}" >&2
  exit 1
fi

# Create the prediction output directory before writing results.
mkdir -p "${OUTPUT_DIR}"

echo "Running Cellcano predict"
echo "  env:      ${ENV_NAME}"
echo "  input:    ${INPUT_DIR}"
echo "  model:    ${TRAINED_MODEL_PATH}"
echo "  output:   ${OUTPUT_DIR}"
echo "  prefix:   ${MODEL_PREFIX}_predict"

# Run prediction and write the output CSV files into OUTPUT_DIR.
Cellcano predict \
  -i "${INPUT_DIR}" \
  --trained_model "${TRAINED_MODEL_PATH}" \
  -o "${OUTPUT_DIR}" \
  --prefix "${MODEL_PREFIX}_predict"

echo "Prediction complete. Outputs in ${OUTPUT_DIR}"
