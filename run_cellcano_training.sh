#!/bin/bash
#SBATCH --job-name=cellcano_training
#SBATCH --cpus-per-task=32
#SBATCH --partition=largemem
#SBATCH --time=10:00:00
#SBATCH --mem=500G
#SBATCH --gres=lscratch:350
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=kho@cpdr.org
#SBATCH --output=cellcano_training.out
#SBATCH --error=cellcano_training.err

## before run this script, you need to create training data first with run_cellcano_preprocess

base="/data/hok3/spatial_atac/cellcano"
## if run the preprocess
#fragment_folder="${base}/FragmentFiles"
# 1) Define base paths
model_prefix="Hu_pro_tumor"
meta_file="overlap_full_epi_cellcano_train_meta.csv"
train_source_dir="${base}/train_source"
input_file_dir="${train_source_dir}/Hu_pro_tumor/preproc_batches/out_single"
model_out_dir="${train_source_dir}/model/${model_prefix}"   

mkdir -p "${model_out_dir}"

# 2) Load modules and activate env
cd /data/$USER
ml mamba_install
source myconda
source /data/$USER/conda/etc/profile.d/conda.sh
conda activate cellcano
#conda install -c conda-forge cudatoolkit=11.2 cudnn=8.1.0
# ml CUDA/11.2
# ml cuDNN/8.1.0.77
### cd /data/hok3/conda/envs/cellcano/lib/python3.8/site-packages/Cellcano ## if you want to change parameter

# 3) Define lscratch work dir
WORKDIR=/lscratch/$SLURM_JOB_ID
cd "${WORKDIR}"

echo $WORKDIR
mkdir -p $WORKDIR
# 5) Create output dirs on lscratch
mkdir -p "${WORKDIR}/model"
mkdir -p "${WORKDIR}/FragmentFiles"

echo "Copying input data to lscratch..."
# 4) Copy necessary input data to lscratch
## if run the preprocess, better to copy the preprocessed files to lscratch
## cp  -r "$fragment_folder" "${WORKDIR}"
## copy input_file_dir and metadata if training or full workflow
cp  -r "$input_file_dir"  "${WORKDIR}"
# 6) Run preprocess inside lscratch
# echo "Running Cellcano preprocess..."

# Cellcano preprocess \
#   -i "${WORKDIR}/FragmentFiles" \
#   -o "${WORKDIR}/results" \
#   -g hg38 \
#   --threads 24

# # 7) Copy results back to permanent storage
# echo "Copying results back to permanent storage..."
# cp -r "${WORKDIR}/results"/* "${results_dir}/"

# ## 8) Optionally run training (if you want, uncomment this block)
echo "Running Cellcano train..."
Cellcano train \
  -i "${WORKDIR}/${model_prefix}/ArchR_genescore" \
  -m "${WORKDIR}/${model_prefix}/${meta_file}" \
  -o "${WORKDIR}/model/${model_prefix}" \
  --prefix "${model_prefix}"

echo "Copying trained model back to permanent storage..."
cp -r "${WORKDIR}/model/${model_prefix}/"* "${model_out_dir}/"

