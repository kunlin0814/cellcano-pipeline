cd /data/$USER
ml mamba_install
#mamba_install
source myconda
export MAMBA_NO_BANNER=1
conda activate base
source /data/$USER/conda/etc/profile.d/conda.sh  
source /data/$USER/conda/etc/profile.d/mamba.sh
conda deactivate
conda create -n cellcano python=3.8 -y
mamba activate cellcano
conda install -c conda-forge tensorflow==2.7.1
#mamba install -c conda-forge cudatoolkit=11.2 cudnn=8.1.0 -y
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
pip install Cellcano
pip install --upgrade Cellcano

# ml CUDA/11.2
# ml cuDNN/8.1.0.77
conda clean --all --yes
mamba clean --all --yes

congent
spatial_atac_env

conda install -c conda-forge tensorflow=2.7.1
conda install -c bioconda bioconductor-rhdf5 ## this will install R rhdf5 package which is another prerequisite for installing ArchR
conda install bioconda::r-archr
conda install -c conda-forge r-base=4.0
pip install Cellcano
conda install -c conda-forge r-devtools  ## this will install R devtools package which is a prerequisite for installing ArchR when directly installing devtools package fails
conda install -c conda-forge r-cairo ## this will install R cairo package which is a prerequisite for ArchR

# TensorFlow and Keras (CPU version, change if using GPU)
# pip install tensorflow==2.7.1 keras==2.7.0
# mamba install -c conda-forge -c bioconda r-archr r-chromvar r-chromvarmotifs r-ggplot2 r-ggrepel r-harmony r-matrix r-motifmatchr r-presto r-rhdf5 r-seurat r-seuratobject r-sparsematrixstats r-summarizedexperiment r-uwot
# mamba install -c conda-forge r-devtools  ## this will install R devtools package which is a prerequisite for installing ArchR when directly installing devtools package fails
# mamba install -c conda-forge r-cairo ## this will install R cairo package which is a prerequisite for ArchR
# mamba install -c bioconda bioconductor-rhdf5 ## this will install R rhdf5 package which is another prerequisite for installing ArchR
