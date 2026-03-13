#!/bin/bash
# 00_install_cellcano.sh

# If you have mamba installed, we use that for speed. Otherwise, fallback to conda.
# Make sure your base environment is sourced so `conda` or `mamba` commands are available.
# e.g., source ~/miniconda3/etc/profile.d/conda.sh

conda create -n cellcano python=3.8 -y
conda activate cellcano

# Install system and R dependencies
conda install -y -c conda-forge -c bioconda \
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
  r-base=4.0

# Install ArchR
conda install -y -c bioconda r-archr

# Install Cellcano
pip install Cellcano
pip install --upgrade Cellcano

# Clean up
conda clean --all --yes
