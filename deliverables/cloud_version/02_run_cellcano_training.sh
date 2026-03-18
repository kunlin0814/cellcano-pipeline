#!/bin/bash
# 02_run_cellcano_training.sh
#
# Train a Cellcano model from a preprocessed ArchR genescore directory and
# the matching metadata CSV that contains the training labels.
#
# Usage:
#   INPUT_DIR=~/preproc_results META_FILE=~/overlap_full_epi_cellcano_train_meta.csv bash 02_run_cellcano_training.sh

# ── Print help if requested ─────────────────────────────────────────────────
if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  cat <<'HELP'
Usage: bash 02_run_cellcano_training.sh

Trains a Cellcano MLP model using preprocessed ArchR genescore data and
a metadata CSV with training labels.

Environment variable overrides:
  ENV_NAME       conda environment name                       (default: cellcano)
  INPUT_DIR      preprocessed results directory              (default: ~/preproc_results)
  META_FILE      metadata CSV with training labels            (default: ~/overlap_full_epi_cellcano_train_meta.csv)
  MODEL_PREFIX   prefix for output model files                (default: full_epi_curated_human_atlas)
  MODEL_ROOT     root directory for saving trained models     (default: ~/model)

Required files in INPUT_DIR:
  ArchR_genescore.mtx.gz
  ArchR_genescore_barcodes.tsv
  ArchR_genescore_genes.tsv

Example:
  INPUT_DIR=~/preproc_results \
  META_FILE=~/overlap_full_epi_cellcano_train_meta.csv \
  MODEL_PREFIX=full_epi_curated_human_atlas \
  MODEL_ROOT=~/model \
  bash 02_run_cellcano_training.sh
HELP
  exit 0
fi

# ── Configurable defaults ───────────────────────────────────────────────────
ENV_NAME="${ENV_NAME:-cellcano}"
INPUT_DIR="${INPUT_DIR:-~/preproc_results}"
META_FILE="${META_FILE:-~/overlap_full_epi_cellcano_train_meta.csv}"
MODEL_PREFIX="${MODEL_PREFIX:-full_epi_curated_human_atlas}"
MODEL_ROOT="${MODEL_ROOT:-~/model}"
MODEL_OUT_DIR="${MODEL_ROOT}/${MODEL_PREFIX}"

echo "============================================================"
echo "  Cellcano — Step 2: Train"
echo "============================================================"
echo "  Environment:  ${ENV_NAME}"
echo "  Input dir:    ${INPUT_DIR}"
echo "  Metadata:     ${META_FILE}"
echo "  Model output: ${MODEL_OUT_DIR}"
echo "  Prefix:       ${MODEL_PREFIX}"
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
  echo "ERROR: Training input directory not found: ${INPUT_DIR}" >&2
  exit 1
fi

if [[ ! -f "${META_FILE}" ]]; then
  echo "ERROR: Metadata file not found: ${META_FILE}" >&2
  exit 1
fi

# Training expects the three standard ArchR genescore output files.
missing=0
for required_file in \
  "${INPUT_DIR}/ArchR_genescore.mtx.gz" \
  "${INPUT_DIR}/ArchR_genescore_barcodes.tsv" \
  "${INPUT_DIR}/ArchR_genescore_genes.tsv"
do
  if [[ ! -f "${required_file}" ]]; then
    echo "ERROR: Missing required training input: ${required_file}" >&2
    missing=1
  fi
done
if [[ "${missing}" -eq 1 ]]; then
  echo "  Make sure Step 1 (preprocess) completed successfully." >&2
  exit 1
fi

echo "All required input files found."

# ── Run training ────────────────────────────────────────────────────────────
# Create the model output directory before writing training results.
mkdir -p "${MODEL_OUT_DIR}"

echo ""
echo "Starting Cellcano train..."
SECONDS=0

Cellcano train \
  -i "${INPUT_DIR}" \
  -m "${META_FILE}" \
  -o "${MODEL_OUT_DIR}" \
  --prefix "${MODEL_PREFIX}"

echo ""
echo "------------------------------------------------------------"
echo "Training finished in $((SECONDS / 60))m $((SECONDS % 60))s."

# ── Verify outputs ──────────────────────────────────────────────────────────
if [[ -e "${MODEL_OUT_DIR}/${MODEL_PREFIX}MLP_model" ]]; then
  echo "Output verified: ${MODEL_OUT_DIR}/${MODEL_PREFIX}MLP_model"
else
  echo "WARNING: Expected model file not found." >&2
  echo "  Check ${MODEL_OUT_DIR} for results and review log output above." >&2
fi

echo ""
echo "============================================================"
echo "  Training complete!"
echo "  Next step:  bash 03_run_cellcano_predict.sh --help"
echo "============================================================"
