#!/bin/bash
# 00_install_cellcano.sh

set -euo pipefail

ENV_NAME="${ENV_NAME:-cellcano}"
PYTHON_VERSION="${PYTHON_VERSION:-3.8}"

initialize_conda() {
  if command -v conda >/dev/null 2>&1; then
    local conda_base
    conda_base="$(conda info --base)"
    # shellcheck disable=SC1091
    source "${conda_base}/etc/profile.d/conda.sh"
    return
  fi

  local candidate
  for candidate in \
    "${HOME}/miniconda3/etc/profile.d/conda.sh" \
    "${HOME}/anaconda3/etc/profile.d/conda.sh" \
    "/opt/conda/etc/profile.d/conda.sh"
  do
    if [[ -f "${candidate}" ]]; then
      # shellcheck disable=SC1090
      source "${candidate}"
      return
    fi
  done

  echo "ERROR: Could not find conda. Install Miniconda/Anaconda first, or set up conda in your shell." >&2
  exit 1
}

initialize_conda

INSTALLER="conda"
if command -v mamba >/dev/null 2>&1; then
  INSTALLER="mamba"
fi

if conda env list | awk '{print $1}' | grep -qx "${ENV_NAME}"; then
  echo "Using existing conda environment: ${ENV_NAME}"
else
  echo "Creating conda environment: ${ENV_NAME}"
  conda create -n "${ENV_NAME}" "python=${PYTHON_VERSION}" -y
fi

conda activate "${ENV_NAME}"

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

python -m pip install --upgrade pip
python -m pip install --upgrade Cellcano

conda clean --all --yes
