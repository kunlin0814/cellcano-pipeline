#!/usr/bin/env bash
# fragment_prep.swarm — one line per fragment file

# Adjust paths as needed:

cd /data/hok3/spatial_atac/scripts/Spatial/ATAC/cellcano
SRC_DIR=/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas
OUT_DIR=/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/arrow_file

for f in ${SRC_DIR}/*_fragments.bed.gz; do
  sample=$(basename "$f" _fragments.bed.gz)

  # Compose a single-line command for Swarm
  echo "\
    zcat ${f} \
      | sort -k1,1V -k2,2n \
      | bgzip -c > ${OUT_DIR}/${sample}_fragments.tsv.gz \
    && tabix -p bed ${OUT_DIR}/${sample}_fragments.tsv.gz \
  "
done > fragment_prep.swarm

mkdir -p swarm_logs
swarm \
  -f fragment_prep.swarm \
  -g 16 \
  -t 1 \
  --time 5:00:00 \
  --logdir swarm_logs \
  --module samtools/1.9