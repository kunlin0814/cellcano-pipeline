#!/bin/bash
#SBATCH --job-name=cellcano_predict
#SBATCH --cpus-per-task=32
#SBATCH --partition=largemem
#SBATCH --time=48:00:00
#SBATCH --mem=500G
#SBATCH --gres=lscratch:450
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=kho@cpdr.org
#SBATCH --output=logs/cellcano_predict.out
#SBATCH --error=logs/cellcano_predict.err

# Run Cellcano prediction on the HPC cluster. The script stages the
# preprocessed test dataset and trained model into lscratch, runs prediction,
# and then merges the prediction output with the reference metadata.

# 1) Define base paths, dataset name, and model prefix
dataset='full_ten'
model_prefix="full_epi_curated_human_atlas"
base="/data/hok3/spatial_atac/cellcano"

# Where the preprocessed test data and trained model are stored
train_source_dir="${base}/train_source"
results_dir="${base}/results/${dataset}"
model_out_dir="${train_source_dir}/model/${model_prefix}"

# Metadata used later to merge predicted labels with reference annotations
full_meta_file="${train_source_dir}/human_genome_atlas/preproc_batches/merged/Full_epi_GSE184462_cellcano_meta.csv"

# 2) Load modules and activate the Cellcano conda environment
cd /data/$USER
ml mamba_install
source myconda
source /data/$USER/conda/etc/profile.d/conda.sh
conda activate cellcano

# 3) Define the lscratch working directory for this Slurm job
WORKDIR=/lscratch/$SLURM_JOB_ID
cd "${WORKDIR}"
echo "Working directory: $WORKDIR"

# 4) Create scratch and permanent output directories
mkdir -p "${WORKDIR}/results/${dataset}"
mkdir -p "${WORKDIR}/model"
mkdir -p "$results_dir"
mkdir -p logs

# 5) Copy the preprocessed test data and trained model into lscratch
echo "Copying input data (ArchR genescores and trained model) to lscratch..."
# Note: Prediction requires that the test dataset is already preprocessed (ArchR_genescore generated)
cp  -r "$results_dir"     "${WORKDIR}/results"
cp  -r "$model_out_dir"   "${WORKDIR}/model"

# 6) Run Cellcano prediction inside lscratch
echo "Running Cellcano predict..."
cd "${WORKDIR}/results/${dataset}"

Cellcano predict -i "${WORKDIR}/results/${dataset}/ArchR_genescore" \
  --trained_model "${WORKDIR}/model/${model_prefix}/${model_prefix}MLP_model" \
  -o "${WORKDIR}/results/${dataset}" \
  --prefix "${model_prefix}_predict"

# 7) Copy prediction outputs back to permanent storage
echo "Copying prediction results back..."
cp -r "${WORKDIR}/results/${dataset}"/* "${results_dir}/"

# 8) Merge the prediction CSV with metadata for downstream analysis
echo "Merging predictions with metadata..."
ml R/4.4.1

Rscript /data/hok3/spatial_atac/scripts/Spatial/ATAC/cellcano/merge_pred_meta.R \
  "${results_dir}/${model_prefix}_predictcelltypes.csv" \
  "${full_meta_file}" \
  "${results_dir}/${model_prefix}_final_meta.csv"

echo "Prediction workflow completed!"
