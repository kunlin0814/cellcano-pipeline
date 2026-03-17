#!/bin/bash
#SBATCH --job-name=re_name_bed
#SBATCH --cpus-per-task=1
#SBATCH --partition=norm
#SBATCH --time=10:00:00
#SBATCH --mem=30g
#SBATCH --gres=lscratch:550
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=kho@cpdr.org
#SBATCH --output=re_name_bed.out
#SBATCH --error=re_name_bed.err

# Directories
run_dir="/lscratch/$SLURM_JOB_ID"
output_arrow_dir="/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/arrow_file"

# Copy all input BEDs into scratch
mkdir -p "$run_dir"
cp /data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/*_fragments.bed.gz "$run_dir"/

cd "$run_dir"

# Process each BED: sort, compress, index, then copy results back
for f in *_fragments.bed.gz; do
  sample=${f%_fragments.bed.gz}
  echo "Processing $f -> ${sample}_fragments.tsv.gz"

  # 1) Sort, compress, and index
  zcat "$f" \
    | sort -k1,1V -k2,2n \
    | bgzip -c > "${sample}_fragments.tsv.gz"
  tabix -p bed "${sample}_fragments.tsv.gz"

  # 2) Copy the TSV and its index back to your output directory
  mv "${sample}_fragments.tsv.gz"      "$output_arrow_dir"/
  mv "${sample}_fragments.tsv.gz.tbi"  "$output_arrow_dir"/
done

echo "All fragment files prepared and copied to $output_arrow_dir"
