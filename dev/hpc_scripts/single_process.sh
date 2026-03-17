#!/bin/bash
#SBATCH --job-name=cellcano_preproc_array
#SBATCH --partition=largemem
#SBATCH --cpus-per-task=32
#SBATCH --mem=500g
#SBATCH --gres=lscratch:450
#SBATCH --time=20:00:00
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=kho@cpdr.org
#SBATCH --output=logs/preproc_single.out
#SBATCH --error=logs/preproc_single.err


## run cellcano preprocess into batch (separate into 4 batch, otherwise, the file size is too large to have output)
## need to run the following command line first before submit the shell script
# # In one-time setup (outside the array) :
mkdir -p /data/hok3/spatial_atac/cellcano/train_source/Hu_pro_tumor/batches

# # List only fragment TSVs
# ls /data/hok3/spatial_atac/cellcano/train_source/Hu_pro_tumor/frag_file/*_fragments.tsv.gz \
#   > /data/hok3/spatial_atac/cellcano/train_source/Hu_pro_tumor/batches/all_files.txt

##### 3) Activate environment & preprocess
cd /data/$USER
ml mamba_install
source myconda
source /data/$USER/conda/etc/profile.d/conda.sh
#source /data/$USER/conda/etc/profile.d/mamba.sh 
conda activate cellcano
# mamba install -c conda-forge r-biocmanager
# mamba install -c bioconda bioconductor-bsgenome-hsapiens-ucsc-hg38
##### Paths
SRC_DIR="/data/hok3/spatial_atac/cellcano/train_source/Hu_pro_tumor/frag_file"
OUT_BASE="/data/hok3/spatial_atac/cellcano/train_source/Hu_pro_tumor/preproc_batches"
mkdir -p "$OUT_BASE"


LOCAL_OUT="$OUT_BASE/out_single"
mkdir -p "$LOCAL_IN" "$LOCAL_OUT"

cd $LOCAL_OUT


echo "[`date`] starting Cellcano preprocess"

Cellcano preprocess \
  -i ${SRC_DIR} \
  -o ${LOCAL_OUT} \
  -g hg38 \
  --threads $SLURM_CPUS_PER_TASK

echo "[`date`] Cellcano preprocess completed"