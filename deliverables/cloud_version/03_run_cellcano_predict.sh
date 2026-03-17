#!/bin/bash
# 03_run_cellcano_predict.sh
#
# Run Cellcano prediction on a preprocessed test dataset using an already
# trained model and write the predicted cell type labels to OUTPUT_DIR.
#
# Usage:
#   INPUT_DIR=./test_preproc_results/ArchR_genescore MODEL_DIR=./trained_model/Hu_pro_tumor bash 03_run_cellcano_predict.sh

# ── Print help if requested ─────────────────────────────────────────────────
if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  cat <<'HELP'
Usage: bash 03_run_cellcano_predict.sh

Predicts cell types on a preprocessed test dataset using a trained
Cellcano MLP model.

Environment variable overrides:
  ENV_NAME             conda environment name                     (default: cellcano)
  INPUT_DIR            path to test ArchR_genescore directory      (default: ./test_preproc_results/ArchR_genescore)
  MODEL_DIR            directory containing the trained model      (default: ./trained_model/Hu_pro_tumor)
  MODEL_PREFIX         prefix used during training                 (default: Hu_pro_tumor)
  OUTPUT_DIR           where to write prediction results           (default: ./predictions)
  TRAINED_MODEL_PATH   full path to model file (auto-derived if not set)

Required files in INPUT_DIR:
  ArchR_genescore.mtx.gz
  ArchR_genescore_barcodes.tsv
  ArchR_genescore_genes.tsv

Example:
  INPUT_DIR=./test_preproc_results/ArchR_genescore \
  MODEL_DIR=./trained_model/Hu_pro_tumor \
  MODEL_PREFIX=Hu_pro_tumor \
  OUTPUT_DIR=./predictions \
  bash 03_run_cellcano_predict.sh
HELP
  exit 0
fi

# ── Configurable defaults ───────────────────────────────────────────────────
ENV_NAME="${ENV_NAME:-cellcano}"
INPUT_DIR="${INPUT_DIR:-./root/preproc_results/ArchR_genescore}"
MODEL_DIR="${MODEL_DIR:-./root/model/full_epi_curated_human_atlas}"
MODEL_PREFIX="${MODEL_PREFIX:-full_epi_curated_human_atlas}"
OUTPUT_DIR="${OUTPUT_DIR:-./predictions}"
TRAINED_MODEL_PATH="${TRAINED_MODEL_PATH:-${MODEL_DIR}/${MODEL_PREFIX}MLP_model}"

echo "============================================================"
echo "  Cellcano — Step 3: Predict"
echo "============================================================"
echo "  Environment:  ${ENV_NAME}"
echo "  Input dir:    ${INPUT_DIR}"
echo "  Model:        ${TRAINED_MODEL_PATH}"
echo "  Output dir:   ${OUTPUT_DIR}"
echo "  Prefix:       ${MODEL_PREFIX}_predict"
echo "------------------------------------------------------------"

# ── Locate and initialise conda ─────────────────────────────────────────────
if command -v conda >/dev/null 2>&1; then
  conda_base="$(conda info --base)"
  # shellcheck disable=SC1091
  source "${conda_base}/etc/profile.d/conda.sh"
else
  echo "ERROR: 'conda' was not found. Run 00_install_cellcano.sh first and make sure conda is installed." >&2
  exit 1
fi

conda activate "${ENV_NAME}"

# ── Verify the Cellcano CLI is available ────────────────────────────────────
if ! command -v Cellcano >/dev/null 2>&1; then
  echo "ERROR: Cellcano CLI not found in environment '${ENV_NAME}'." >&2
  echo "  Run 00_install_cellcano.sh first." >&2
  exit 1
fi

# ── Validate inputs ─────────────────────────────────────────────────────────
if [[ ! -d "${INPUT_DIR}" ]]; then
  echo "ERROR: Prediction input directory not found: ${INPUT_DIR}" >&2
  exit 1
fi

# Prediction expects the same three ArchR genescore files as training.
missing=0
for required_file in \
  "${INPUT_DIR}/ArchR_genescore.mtx.gz" \
  "${INPUT_DIR}/ArchR_genescore_barcodes.tsv" \
  "${INPUT_DIR}/ArchR_genescore_genes.tsv"
do
  if [[ ! -f "${required_file}" ]]; then
    echo "ERROR: Missing required prediction input: ${required_file}" >&2
    missing=1
  fi
done
if [[ "${missing}" -eq 1 ]]; then
  echo "  Preprocess the test dataset first (Step 1)." >&2
  exit 1
fi

# Confirm that the trained model file exists before running prediction.
if [[ ! -e "${TRAINED_MODEL_PATH}" ]]; then
  echo "ERROR: Trained model not found: ${TRAINED_MODEL_PATH}" >&2
  echo "  Check MODEL_DIR and MODEL_PREFIX, or run Step 2 (training) first." >&2
  exit 1
fi

echo "All required input files and model found."

# ── Run prediction ──────────────────────────────────────────────────────────
# Create the prediction output directory before writing results.
mkdir -p "${OUTPUT_DIR}"

echo ""
echo "Starting Cellcano predict..."
SECONDS=0

Cellcano predict \
  -i "${INPUT_DIR}" \
  --trained_model "${TRAINED_MODEL_PATH}" \
  -o "${OUTPUT_DIR}" \
  --prefix "${MODEL_PREFIX}_predict"

echo ""
echo "------------------------------------------------------------"
echo "Prediction finished in $((SECONDS / 60))m $((SECONDS % 60))s."

# ── Verify outputs ──────────────────────────────────────────────────────────
expected_output="${OUTPUT_DIR}/${MODEL_PREFIX}_predictcelltypes.csv"
if [[ -f "${expected_output}" ]]; then
  row_count=$(wc -l < "${expected_output}")
  echo "Output verified: ${expected_output} (${row_count} lines)"
else
  echo "WARNING: Expected output file not found: ${expected_output}" >&2
  echo "  Check ${OUTPUT_DIR} for results and review log output above." >&2
fi

echo ""
echo "============================================================"
echo "  Prediction complete!"
echo "============================================================"
