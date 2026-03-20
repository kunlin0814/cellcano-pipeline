#!/bin/bash

# Create the Cellcano conda environment on the HPC system and install the
# pinned Python, R, and Bioconductor dependencies used by the pipeline.

# Move to the user data area and load the conda or mamba module first.
cd /data/$USER
ml mamba_install

# Initialize the shared conda and mamba shell hooks for this session.
source myconda
export MAMBA_NO_BANNER=1
conda activate base
source /data/$USER/conda/etc/profile.d/conda.sh  
source /data/$USER/conda/etc/profile.d/mamba.sh
conda deactivate

# Create the Cellcano environment with the Python version required by Cellcano.
conda create -n cellcano python=3.8 -y
mamba activate cellcano

# Strict channel priority: solver only checks lower-priority channels when a
# package is not found in a higher-priority one — significantly cuts solve time.
conda config --env --set channel_priority strict

# Pass 1: Python / ML stack.
# Solve tensorflow + its tightly-pinned numpy/protobuf/h5py constraints first,
# isolated from the R packages so the search space stays manageable.
mamba install -y \
  -c conda-forge \
  tensorflow=2.7.1 \
  numpy=1.19.2 \
  protobuf=3.20.3 \
  h5py=2.10.0 \
  anndata=0.7.4 \
  scanpy=1.8.2

# Pass 2: R / Bioconductor stack.
# Solved separately so tensorflow's constraints don't inflate the R solve.
mamba install -y \
  -c conda-forge \
  -c bioconda \
  r-base=4.0 \
  r-devtools \
  r-cairo \
  rpy2 \
  bioconductor-rhdf5 \
  r-archr

# Install the Cellcano Python package itself.
pip install Cellcano
pip install --upgrade Cellcano

# Clean caches so the finished environment uses less storage.
conda clean --all --yes
mamba clean --all --yes
