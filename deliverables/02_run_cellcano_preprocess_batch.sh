#!/bin/bash
#SBATCH --job-name=cellcano_preproc_array
#SBATCH --partition=largemem
#SBATCH --cpus-per-task=32
#SBATCH --mem=500g
#SBATCH --gres=lscratch:450
#SBATCH --time=20:00:00
#SBATCH --array=0-3           # Update based on number of batches generated, e.g. 0-3 for 4 batches
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=kho@cpdr.org
#SBATCH --output=logs/preproc_%a.out
#SBATCH --error=logs/preproc_%a.err

# Run Cellcano preprocessing as a Slurm array job. Each array task reads one
# batch file, stages those fragment files into lscratch, runs preprocessing,
# and copies the results back to permanent storage.

##### 1) Activate environment and setup runtime dependencies
cd /data/$USER
ml mamba_install
source myconda
source /data/$USER/conda/etc/profile.d/conda.sh
conda activate cellcano

##### 2) Define source, batch, output, and scratch paths
SRC_DIR="/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/frag_file"
BATCH_DIR="/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/batches"
OUT_BASE="/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/preproc_batches"
SCRATCH_DIR="/lscratch/$SLURM_JOB_ID"

mkdir -p "$SCRATCH_DIR" "$OUT_BASE"

##### 3) Pick up the pre-computed batch file for this array task
BATCH_FILE="${BATCH_DIR}/batch_$(printf "%02d" $SLURM_ARRAY_TASK_ID)"
TASK_NAME=$(basename "$BATCH_FILE")
echo "[`date`] Task $SLURM_ARRAY_TASK_ID -> processing $TASK_NAME"

##### 4) Stage the fragment files for this batch into local scratch
LOCAL_IN="$SCRATCH_DIR/preproc_${TASK_NAME}"
LOCAL_OUT="$SCRATCH_DIR/out_${TASK_NAME}"
mkdir -p "$LOCAL_IN" "$LOCAL_OUT"

cd $LOCAL_OUT

while read -r TSV_FILE; do
  cp -- "$TSV_FILE"          "$LOCAL_IN"/
  cp -- "${TSV_FILE}.tbi"    "$LOCAL_IN"/
done < "$BATCH_FILE"

echo "Finish copying file to lscratch"
echo "[`date`] Task $TASK_NAME: starting Cellcano preprocess"

##### 5) Run Cellcano preprocess on the staged files
Cellcano preprocess \
  -i ${LOCAL_IN} \
  -o ${LOCAL_OUT} \
  -g hg38 \
  --threads $SLURM_CPUS_PER_TASK

##### 6) Copy the scratch outputs back to permanent storage
DEST="$OUT_BASE/$TASK_NAME"
mkdir -p "$DEST"
cp -r ${SCRATCH_DIR} "$DEST"

echo "[`date`] Task $TASK_NAME complete; outputs in $DEST"
