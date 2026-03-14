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

# Install the core Python, R, and Bioconductor dependencies.
mamba install -y \
  -c conda-forge \
  -c bioconda \
  anndata=0.7.4 \
  scanpy=1.8.2 \
  h5py=2.10.0 \
  rpy2 \
  numpy=1.19.2 \
  protobuf=3.20.3 \
  r-devtools \
  r-cairo \
  bioconductor-rhdf5

# Install ArchR, TensorFlow, and the matching R runtime in separate steps.
mamba install bioconda::r-archr -y
conda install -c conda-forge tensorflow=2.7.1
conda install -c conda-forge r-base=4.0

# Install the Cellcano Python package itself.
pip install Cellcano
pip install --upgrade Cellcano

# Clean caches so the finished environment uses less storage.
conda clean --all --yes
mamba clean --all --yes
