#!/usr/bin/env bash
#SBATCH --job-name=cellcano_predict
#SBATCH --cpus-per-task=16
#SBATCH --partition=largemem
#SBATCH --time=48:00:00
#SBATCH --mem=400g
#SBATCH --gres=lscratch:450
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=kho@cpdr.org
#SBATCH --output=cellcano_predict.out
#SBATCH --error=cellcano_predict.err

#set -euo pipefail

## 1) Define your fragment folder and make sure you're in a safe working dir
fragment_folder="/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/arrow_file"
work_dir="$PWD"
cd "$work_dir"

## 2) List and split into batches of 25
ls "${fragment_folder}"/*_fragments.tsv.gz > all_files.txt
split -l 25 all_files.txt batch_

## 3) Loop through each batch
for batch in batch_*; do
  name=$(basename "$batch")                # e.g. batch_aa
  in_dir="preprocess_${name}"
  out_dir="output_${name}"

  mkdir -p "${in_dir}" "${out_dir}"

  # 4) Copy each fragment file into its batch‐specific preprocess dir
  while read -r frag_path; do
    # frag_path is the full path to one .tsv.gz file
    cp -- "$frag_path" "${in_dir}/"
  done < "$batch"

  # 5) Run Cellcano preprocess on this chunk
  Cellcano preprocess \
    -i "${in_dir}" \
    -o "${out_dir}" \
    -g hg38 \
    --threads 8
done