#!/bin/bash
#SBATCH --job-name=cellcano_preproc_all
#SBATCH --partition=largemem
#SBATCH --cpus-per-task=32
#SBATCH --mem=450g
#SBATCH --gres=lscratch:450
#SBATCH --time=20:00:00
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=kho@cpdr.org
#SBATCH --output=logs/all_frag.out
#SBATCH --error=logs/all_frag.err

## need to run the following command line first before submit the shell script
# # In one-time setup (outside the array) :
# mkdir -p /data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/batches

# # List only fragment TSVs
# ls /data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/frag_file/*_fragments.tsv.gz \
#   > /data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/batches/all_files

# # Split into batches of 20 lines each
# split -d -a 2 -l 20 \
#   /data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/batches/all_files \
#   /data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/batches/batch_

# set -euo pipefail
target_file=all_files

##### 3) Activate environment & preprocess
cd /data/$USER
ml mamba_install
source myconda
source /data/$USER/conda/etc/profile.d/conda.sh
#source /data/$USER/conda/etc/profile.d/mamba.sh 
conda activate cellcano

##### Paths
SRC_DIR="/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/frag_file"
BATCH_DIR="/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas"
OUT_BASE="/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/preproc_all"
SCRATCH_DIR="/lscratch/$SLURM_JOB_ID"

mkdir -p "$SCRATCH_DIR" "$OUT_BASE"

##### 1) Pick up the pre-computed batch file
BATCH_FILE=${BATCH_DIR}/${target_file}
echo "[`date`] processing $target_file"

##### 2) Stage fragment files into local scratch
LOCAL_IN="$SCRATCH_DIR/preproc_${target_file}"
LOCAL_OUT="$SCRATCH_DIR/out_${target_file}"
mkdir -p "$LOCAL_IN" "$LOCAL_OUT"

cd $LOCAL_OUT

while read -r TSV_FILE; do
  cp -- "$TSV_FILE"          "$LOCAL_IN"/
#   cp -- "${TSV_FILE}.tbi"    "$LOCAL_IN"/
done < "$BATCH_FILE"

echo "Finish copying file to lscratch"

echo "[`date`] Task $target_file: starting Cellcano preprocess"
Cellcano preprocess \
  -i "$LOCAL_IN" \
  -o "$LOCAL_OUT" \
  -g hg38 \
  --threads $SLURM_CPUS_PER_TASK

##### 4) Collect results
DEST="$OUT_BASE/$target_file"
mkdir -p "$DEST"
cd ${SCRATCH_DIR}
cp -r out_${target_file} "$DEST"

echo "[`date`] Task $target_file complete; outputs in $DEST"