#!/bin/bash
cd /data/$USER
ml mamba_install

source myconda
export MAMBA_NO_BANNER=1
conda activate base
source /data/$USER/conda/etc/profile.d/conda.sh  
source /data/$USER/conda/etc/profile.d/mamba.sh
conda deactivate

conda create -n cellcano python=3.8 -y
mamba activate cellcano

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

mamba install bioconda::r-archr -y
conda install -c conda-forge tensorflow=2.7.1
conda install -c conda-forge r-base=4.0

pip install Cellcano
pip install --upgrade Cellcano

conda clean --all --yes
mamba clean --all --yes
