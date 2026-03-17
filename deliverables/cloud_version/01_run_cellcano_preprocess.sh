#!/bin/bash
# 01_run_cellcano_preprocess.sh
#
# Run Cellcano preprocessing on a directory of fragment-like inputs and
# generate an ArchR genescore matrix for downstream training or prediction.
#
# Usage:
#   INPUT_DIR=./fragments OUTPUT_DIR=./preproc_results bash 01_run_cellcano_preprocess.sh

# ── Print help if requested ─────────────────────────────────────────────────
if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  cat <<'HELP'
Usage: bash 01_run_cellcano_preprocess.sh

Runs Cellcano preprocessing on a directory of fragment files and produces
an ArchR genescore matrix (mtx.gz + barcodes + genes).

Environment variable overrides:
  ENV_NAME       conda environment name                  (default: cellcano)
  INPUT_DIR      directory containing fragment files      (default: ./fragments)
  OUTPUT_DIR     where to write preprocessing results     (default: ./preproc_results)
  THREADS        number of threads for processing         (default: 16)
  GENOME_BUILD   genome reference build                   (default: hg38)

Supported input file types in INPUT_DIR:
  *fragments.tsv.gz    *fragments.tsv    *.bam

Example:
  INPUT_DIR=./fragments \
  OUTPUT_DIR=./preproc_results \
  THREADS=8 \
  GENOME_BUILD=hg38 \
  bash 01_run_cellcano_preprocess.sh
HELP
  exit 0
fi

# ── Configurable defaults ───────────────────────────────────────────────────
ENV_NAME="${ENV_NAME:-cellcano}"
INPUT_DIR="${INPUT_DIR:-/root/fragments}"
OUTPUT_DIR="${OUTPUT_DIR:-/root/preproc_results}"
THREADS="${THREADS:-16}"
GENOME_BUILD="${GENOME_BUILD:-hg38}"


echo "============================================================"
echo "  Cellcano — Step 1: Preprocess"
echo "============================================================"
echo "  Environment:  ${ENV_NAME}"
echo "  Input dir:    ${INPUT_DIR}"
echo "  Output dir:   ${OUTPUT_DIR}"
echo "  Genome:       ${GENOME_BUILD}"
echo "  Threads:      ${THREADS}"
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
  echo "  Expected files matching '*fragments.tsv.gz', '*fragments.tsv', or '*.bam'." >&2
  exit 1
fi

echo "Found ${#fragment_candidates[@]} input file(s)."

# ── Run preprocessing ───────────────────────────────────────────────────────
# Create the output directory before launching preprocessing.
mkdir -p "${OUTPUT_DIR}"

echo ""
echo "Starting Cellcano preprocess..."
SECONDS=0

Cellcano preprocess \
  -i "${INPUT_DIR}" \
  -o "${OUTPUT_DIR}" \
  -g "${GENOME_BUILD}" \
  --threads "${THREADS}"

echo ""
echo "------------------------------------------------------------"
echo "Preprocessing finished in $((SECONDS / 60))m $((SECONDS % 60))s."

# ── Verify outputs ──────────────────────────────────────────────────────────
if [[ -f "${OUTPUT_DIR}/ArchR_genescore/ArchR_genescore.mtx.gz" ]]; then
  echo "Output verified: ${OUTPUT_DIR}/ArchR_genescore/"
else
  echo "WARNING: Expected output file not found." >&2
  echo "  Check ${OUTPUT_DIR} for results and review log output above." >&2
fi

echo ""
echo "============================================================"
echo "  Preprocessing complete!"
echo "  Next step:  bash 02_run_cellcano_training.sh --help"
echo "============================================================"
