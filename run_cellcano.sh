#!/bin/bash
#SBATCH --job-name=cellcano_workflow
#SBATCH --cpus-per-task=32
#SBATCH --partition=largemem
#SBATCH --time=48:00:00
#SBATCH --mem=500G
#SBATCH --gres=lscratch:450
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=kho@cpdr.org
#SBATCH --output=cellcano_workflow.out
#SBATCH --error=cellcano_workflow.err

# 1) Define base paths
dataset='full_ten'
model_prefix="full_epi_curated_human_atlas"
base="/data/hok3/spatial_atac/cellcano"
train_source_dir="${base}/train_source"
results_dir="${base}/results/${dataset}"
fragment_folder="${base}/FragmentFiles"
#filtered_dir="${train_source_dir}/human_genome_atlas/preproc_batches/${model_prefix}"
model_out_dir="${train_source_dir}/model/${model_prefix}"
full_meta_file="${train_source_dir}/human_genome_atlas/preproc_batches/merged/Full_epi_GSE184462_cellcano_meta.csv"
merge_output=

# 2) Load modules and activate env
cd /data/$USER
ml mamba_install
source myconda
source /data/$USER/conda/etc/profile.d/conda.sh
conda activate cellcano
# mamba install -c conda-forge r-biocmanager
# mamba install -c bioconda bioconductor-bsgenome-hsapiens-ucsc-hg38
### cd /data/hok3/spatial_atac/scripts/Spatial/ATAC/cellcano ## script location
### cd /data/hok3/conda/envs/cellcano/lib/python3.8/site-packages/Cellcano ## if you want to change parameter

# 3) Define lscratch work dir
WORKDIR=/lscratch/$SLURM_JOB_ID
cd "${WORKDIR}"
echo $WORKDIR

mkdir -p $results_dir
# 5) Create output dirs on lscratch
mkdir -p "${WORKDIR}/results/${dataset}"
mkdir -p "${WORKDIR}/model"
mkdir -p "${WORKDIR}/FragmentFiles"
mkdir -p "${WORKDIR}/filtered"


echo "Copying input data to lscratch..."
# 4) Copy necessary input data to lscratch
cp  -r "$fragment_folder" "${WORKDIR}"
#cp  -r "$filtered_dir"    "${WORKDIR}"
cp  -r "$model_out_dir"   "${WORKDIR}/model"

# 6) Run preprocess inside lscratch
echo "Running Cellcano preprocess..."
cd "${WORKDIR}/results"

# Cellcano preprocess \
#   -i "${WORKDIR}/FragmentFiles" \
#   -o "${WORKDIR}/results/${dataset}" \
#   -g hg38 \
#   --threads 32

# # # # 7) Copy results back to permanent storage
# echo "Copying results back to permanent storage..."
# cp -r "${WORKDIR}/results"/* "${results_dir}/"

## if we already ran the preprocess, we can copy results to workdir
cp  -r "$results_dir"     "${WORKDIR}/results"
# 9) Run predict inside lscratch
echo "Running Cellcano predict..."
#### if we use csv directly, the memory might not be large enough
### Cellcano predict -i "${WORKDIR}/filtered/full_ten_cellcano_input.csv" \
###  Cellcano predict -i "${WORKDIR}/results/${dataset}/ArchR_genescore" \
cd ${WORKDIR}/results/${dataset}

Cellcano predict -i "${WORKDIR}/results/${dataset}/ArchR_genescore" \
--trained_model "${WORKDIR}/model/${model_prefix}/${model_prefix}MLP_model" \
-o "${WORKDIR}/results/${dataset}" \
--prefix "${model_prefix}_predict"

# Copy prediction results back
cp -r "${WORKDIR}/results/${dataset}"/* "${results_dir}/"

ml R/4.4.1
# pred_results <- args[1] # 'full_epi_curated_human_atlas_predictcelltypes.csv'
# cell_meta_file <- args[2] #'Full_epi_GSE184462_cellcano_meta.csv'
# merge_out <- args[3] #'curated_human_atlas_predictcelltypes_with_meta.csv'
Rscript /data/hok3/spatial_atac/scripts/Spatial/ATAC/cellcano/merge_pred_meta.R \
${results_dir}/${model_prefix}_predictcelltypes.csv \
${full_meta_file} \
${results_dir}/${model_prefix}_final_meta.csv

echo "Workflow completed!"