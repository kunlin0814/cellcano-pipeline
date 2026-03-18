#!/bin/bash
# 00_install_cellcano.sh
#
# Create the Cellcano conda environment and install the pinned dependencies
# needed for preprocessing, training, and prediction on a single machine.
#
# Usage:
#   bash 00_install_cellcano.sh
#   ENV_NAME=cellcano PYTHON_VERSION=3.8 bash 00_install_cellcano.sh

# ── Print help if requested ─────────────────────────────────────────────────
if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  cat <<'HELP'
Usage: bash 00_install_cellcano.sh

Creates a conda environment and installs the Cellcano package with all
Python, R, and Bioconductor dependencies.

Environment variable overrides:
  ENV_NAME         conda environment name        (default: cellcano)
  PYTHON_VERSION   Python version to install     (default: 3.8)

Examples:
  bash 00_install_cellcano.sh
  ENV_NAME=my_env PYTHON_VERSION=3.8 bash 00_install_cellcano.sh
HELP
  exit 0
fi

# ── Configurable defaults ───────────────────────────────────────────────────
ENV_NAME="${ENV_NAME:-cellcano}"
PYTHON_VERSION="${PYTHON_VERSION:-3.8}"

echo "============================================================"
echo "  Cellcano — Step 0: Install"
echo "============================================================"
echo "  Environment:      ${ENV_NAME}"
echo "  Python version:   ${PYTHON_VERSION}"
echo "------------------------------------------------------------"

# ── Locate and initialise conda ─────────────────────────────────────────────
# Make sure the current shell can use conda activation commands.
if command -v conda >/dev/null 2>&1; then
  conda_base="$(conda info --base)"
  # shellcheck disable=SC1091
  source "${conda_base}/etc/profile.d/conda.sh"
else
  conda_found=0
  for candidate in \
    "${HOME}/miniconda3/etc/profile.d/conda.sh" \
    "${HOME}/anaconda3/etc/profile.d/conda.sh" \
    "/opt/conda/etc/profile.d/conda.sh"
  do
    if [[ -f "${candidate}" ]]; then
      # shellcheck disable=SC1090
      source "${candidate}"
      conda_found=1
      break
    fi
  done

  if [[ "${conda_found}" -ne 1 ]]; then
    echo "ERROR: Could not find conda. Install Miniconda/Anaconda first, or set up conda in your shell." >&2
    exit 1
  fi
fi

# Use mamba when available because dependency solving is usually faster.
INSTALLER="conda"
if command -v mamba >/dev/null 2>&1; then
  INSTALLER="mamba"
  echo "Using mamba for faster dependency solving."
fi

# ── Create or reuse the conda environment ────────────────────────────────────
# Reuse the environment if it already exists; otherwise create it.
if conda env list | awk '{print $1}' | grep -qx "${ENV_NAME}"; then
  echo "Using existing conda environment: ${ENV_NAME}"
else
  echo "Creating conda environment: ${ENV_NAME} (python=${PYTHON_VERSION})..."
  conda create -n "${ENV_NAME}" python="${PYTHON_VERSION}" -y
fi

conda activate "${ENV_NAME}"

# Strict channel priority: solver only checks lower-priority channels when a
# package is not found in a higher-priority one — significantly cuts solve time.
conda config --env --set channel_priority strict

# ── Install dependencies ────────────────────────────────────────────────────
echo ""
echo "Installing Cellcano dependencies..."
SECONDS=0

# Pass 1: Python / ML stack.
# Solve tensorflow + its tightly-pinned numpy/protobuf/h5py constraints first,
# isolated from the R packages so the search space stays manageable.
#"${INSTALLER}" install -c conda-forge cudatoolkit=11.2 cudnn=8.1.0 -y
"${INSTALLER}" install -y \
  -c conda-forge \
  tensorflow=2.7.1 \
  numpy=1.19.2 \
  protobuf=3.20.3 \
  h5py=2.10.0 \
  anndata=0.7.4 \
  scanpy=1.8.2

# Pass 2: R / Bioconductor stack.
# Solved separately so tensorflow's constraints don't inflate the R solve.
"${INSTALLER}" install -y \
  -c conda-forge \
  -c bioconda \
  r-base=4.3 \
  r-devtools \
  r-cairo \
  rpy2 \
  bioconductor-rhdf5 \
  r-archr

pip install --upgrade Cellcano

# ── Install any remaining R packages not available through conda ─────────────
echo ""
echo "Installing R packages from r_packages.R..."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
R_BIN="$(conda run -n "${ENV_NAME}" which R)"
"${R_BIN}" --vanilla --quiet -f "${SCRIPT_DIR}/r_packages.R"

conda clean --all --yes
if command -v mamba >/dev/null 2>&1; then
  mamba clean --all --yes
fi

# ── Verify the installation ─────────────────────────────────────────────────
echo ""
echo "------------------------------------------------------------"
echo "Verifying installation..."

if command -v Cellcano >/dev/null 2>&1; then
  echo "  Cellcano CLI:  found"
else
  echo "ERROR: Cellcano CLI not found after installation." >&2
  echo "  Check the output above for errors and re-run this script." >&2
  exit 1
fi

python -c "import Cellcano; print('  cellcano version:', Cellcano.__version__)" 2>/dev/null \
  || echo "  (could not print version, but CLI is available)"

echo ""
echo "============================================================"
echo "  Installation complete in ${SECONDS}s!"
echo "  Next step:  bash 01_run_cellcano_preprocess.sh --help"
echo "============================================================"
