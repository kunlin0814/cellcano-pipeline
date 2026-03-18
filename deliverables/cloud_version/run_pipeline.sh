#!/bin/bash
# run_pipeline.sh
#
# Run the full Cellcano pipeline end-to-end: install → preprocess → train → predict.
# This is a convenience wrapper that calls each step script in order.
# You can also run each step individually — see each script's --help for details.
#
# Usage:
#   bash run_pipeline.sh              # run all 4 steps
#   bash run_pipeline.sh --skip-install  # skip step 0 if already installed
#   bash run_pipeline.sh --help

# ── Print help if requested ─────────────────────────────────────────────────
if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  cat <<'HELP'
Usage: bash run_pipeline.sh [--skip-install]

Runs the full Cellcano pipeline in order:
  Step 0: Install         (00_install_cellcano.sh)
  Step 1: Preprocess      (01_run_cellcano_preprocess.sh)
  Step 2: Train           (02_run_cellcano_training.sh)
  Step 3: Predict         (03_run_cellcano_predict.sh)

Options:
  --skip-install   Skip the install step (use if Cellcano is already set up)
  -h, --help       Show this help message

All environment variable overrides are passed through to each step.
See each script's --help for the full list of variables.

Common variables:
  ENV_NAME         conda environment name        (default: cellcano)
  INPUT_DIR        fragment files for preprocess  (default: ~/fragments)
  META_FILE        training metadata CSV          (default: ~/overlap_full_epi_cellcano_train_meta.csv)
  MODEL_PREFIX     model name prefix              (default: full_epi_curated_human_atlas)
  THREADS          threads for preprocessing      (default: 16)
  GENOME_BUILD     genome reference               (default: hg38)

Example:
  INPUT_DIR=~/fragments \
  META_FILE=~/overlap_full_epi_cellcano_train_meta.csv \
  MODEL_PREFIX=full_epi_curated_human_atlas \
  bash run_pipeline.sh --skip-install
HELP
  exit 0
fi

# ── Parse options ────────────────────────────────────────────────────────────
SKIP_INSTALL=0
for arg in "$@"; do
  case "${arg}" in
    --skip-install) SKIP_INSTALL=1 ;;
    *) echo "Unknown option: ${arg}. Use --help for usage." >&2; exit 1 ;;
  esac
done

# Find the directory where this script lives so we can call sibling scripts.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

SECONDS=0

echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║           Cellcano — Full Pipeline                        ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# ── Step 0: Install ─────────────────────────────────────────────────────────
if [[ "${SKIP_INSTALL}" -eq 0 ]]; then
  bash "${SCRIPT_DIR}/00_install_cellcano.sh"
else
  echo "(Skipping install — --skip-install was set)"
  echo ""
fi

# ── Step 1: Preprocess ──────────────────────────────────────────────────────
bash "${SCRIPT_DIR}/01_run_cellcano_preprocess.sh"

# ── Step 2: Train ───────────────────────────────────────────────────────────
bash "${SCRIPT_DIR}/02_run_cellcano_training.sh"

# ── Step 3: Predict ─────────────────────────────────────────────────────────
bash "${SCRIPT_DIR}/03_run_cellcano_predict.sh"

# ── Summary ─────────────────────────────────────────────────────────────────
echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║  Pipeline complete!  Total time: $((SECONDS / 60))m $((SECONDS % 60))s"
printf "║%-59s║\n" ""
echo "╚════════════════════════════════════════════════════════════╝"
