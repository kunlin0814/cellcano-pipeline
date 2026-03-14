#!/bin/bash
# 00_install_cellcano.sh

# Create the Cellcano conda environment and install the pinned dependencies
# needed for preprocessing, training, and prediction on a single machine.

ENV_NAME="${ENV_NAME:-cellcano}"
PYTHON_VERSION="${PYTHON_VERSION:-3.8}"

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
fi

# Reuse the environment if it already exists; otherwise create it.
if conda env list | awk '{print $1}' | grep -qx "${ENV_NAME}"; then
  echo "Using existing conda environment: ${ENV_NAME}"
else
  echo "Creating conda environment: ${ENV_NAME}"
  conda create -n "${ENV_NAME}" "python=${PYTHON_VERSION}" -y
fi

conda activate "${ENV_NAME}"

# Install the core Python, R, and Bioconductor dependencies required by Cellcano.
echo "Installing Cellcano dependencies with ${INSTALLER}..."
"${INSTALLER}" install -y -c conda-forge -c bioconda \
  anndata=0.7.4 \
  scanpy=1.8.2 \
  h5py=2.10.0 \
  rpy2 \
  numpy=1.19.2 \
  protobuf=3.20.3 \
  r-devtools \
  r-cairo \
  bioconductor-rhdf5 \
  tensorflow=2.7.1 \
  r-base=4.0 \
  r-archr

# Upgrade pip first, then install the Cellcano Python package itself.
python -m pip install --upgrade pip
python -m pip install --upgrade Cellcano

# Remove cached package tarballs and index files to save disk space.
conda clean --all --yes
