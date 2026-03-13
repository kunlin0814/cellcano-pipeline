#!/bin/bash
#SBATCH --job-name=cellcano_training
#SBATCH --cpus-per-task=32
#SBATCH --partition=largemem
#SBATCH --time=10:00:00
#SBATCH --mem=500G
#SBATCH --gres=lscratch:350
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=kho@cpdr.org
#SBATCH --output=logs/cellcano_training.out
#SBATCH --error=logs/cellcano_training.err

# 1) Define base paths
base="/data/hok3/spatial_atac/cellcano"
model_prefix="Hu_pro_tumor"
meta_file="overlap_full_epi_cellcano_train_meta.csv"

train_source_dir="${base}/train_source"
input_file_dir="${train_source_dir}/Hu_pro_tumor/preproc_batches/out_single"
model_out_dir="${train_source_dir}/model/${model_prefix}"   

mkdir -p "${model_out_dir}"
mkdir -p logs

# 2) Load modules and activate env
cd /data/$USER
ml mamba_install
source myconda
source /data/$USER/conda/etc/profile.d/conda.sh
conda activate cellcano

# 3) Define lscratch work dir
WORKDIR=/lscratch/$SLURM_JOB_ID
cd "${WORKDIR}"

echo "Working directory: $WORKDIR"
mkdir -p $WORKDIR
mkdir -p "${WORKDIR}/model"
mkdir -p "${WORKDIR}/FragmentFiles"

# 4) Copy necessary input data to lscratch
echo "Copying input data to lscratch..."
cp -r "$input_file_dir" "${WORKDIR}"

# 5) Run Cellcano train
echo "Running Cellcano train..."
Cellcano train \
  -i "${WORKDIR}/${model_prefix}/ArchR_genescore" \
  -m "${WORKDIR}/${model_prefix}/${meta_file}" \
  -o "${WORKDIR}/model/${model_prefix}" \
  --prefix "${model_prefix}"

# 6) Copy trained model back to permanent storage
echo "Copying trained model back to permanent storage..."
cp -r "${WORKDIR}/model/${model_prefix}/"* "${model_out_dir}/"

echo "Training complete."
